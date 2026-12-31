-- Poses R15 aditivas al vuelo. Solo se mueve el brazo derecho, sin tocar la física.
local Combat = require(script.Parent.Parent.Config.Combat)
local poses = require(script.Parent.Parent.Config.WeaponPoses)
local rad = math.rad

local function ease(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- La mano apunta por su eje -Y. Mantiene vertical el asa incluso al girar la cámara.
local function orient(torso, direction)
	local look = torso.CFrame:VectorToObjectSpace(direction)
	local up = math.abs(look.Y) > 0.995 and Vector3.zAxis or Vector3.yAxis
	return CFrame.fromMatrix(Vector3.zero, look:Cross(up).Unit, -look)
end

-- El gesto de lanzar acompaña la salida inmediata del proyectil. No retrasa el tiro.
local function toss(spec, age, raise, shoulder, elbow, wrist)
	-- Arma el brazo al mantener el botón y completa el gesto incluso en un toque.
	local wind = math.max(raise, 1 - ease(age / 0.095))
	local follow = ease(age / 0.09) * (1 - ease((age - 0.11) / 0.32))
	local pull = spec.Throw * wind
	local lift = spec.Low and -49 * pull or 87 * pull
	shoulder.Transform =
		CFrame.Angles(rad(11 + lift + 66 * follow), rad(-12 * pull), rad(17 + 18 * pull))
	elbow.Transform = CFrame.Angles(rad(48 + (spec.Low and -28 or 35) * pull - 42 * follow), 0, 0)
	wrist.Transform = CFrame.Angles(rad(-17 * pull - 19 * follow), rad(17 * pull), 0)
end

return function(character, humanoid, context, id)
	local spec = poses[id]
	local weapon = Combat.Weapons[id]
	local interval = weapon.FireInterval
	local torso = character:FindFirstChild("UpperTorso")
	local upper = character:FindFirstChild("RightUpperArm")
	local lower = character:FindFirstChild("RightLowerArm")
	local hand = character:FindFirstChild("RightHand")
	local shoulder = upper and upper:FindFirstChild("RightShoulder")
	local elbow = lower and lower:FindFirstChild("RightElbow")
	local wrist = hand and hand:FindFirstChild("RightWrist")
	local aim = context:FindFirstChild("WeaponDirection")
	if not (torso and shoulder and elbow and wrist and aim) then
		return
	end
	local now = time()
	local shot = character:GetAttribute("WeaponShotId") == id
		and character:GetAttribute("WeaponShotAt")
	local age = shot and now - shot or math.huge
	local preparing = character:GetAttribute("WeaponPrepared") == id
	if humanoid:GetAttribute("RushClip") and not preparing and age >= interval then
		return
	end
	local raise = 0
	if preparing then
		raise = ease((now - (character:GetAttribute("WeaponPreparedAt") or now)) / 0.135)
	end
	-- Golpe corto, basculación para cargar y vuelta al encare.
	if spec.Throw then
		toss(spec, age, raise, shoulder, elbow, wrist)
		return
	end
	local peak = math.min(0.055, interval * 0.31)
	local kick = spec.Kick
		* ease(age / peak)
		* (1 - ease((age - peak) / math.min(0.19, interval - peak)))
	local phase = age / interval
	local load = (spec.Load or 0) * ease((phase - 0.16) / 0.25) * (1 - ease((phase - 0.67) / 0.23))
	if weapon.Auto then
		raise = math.max(raise, 1 - ease((age - interval) / 0.16))
	else
		raise = math.max(raise, 1 - ease((phase - 0.16) / 0.27))
	end
	local direction = preparing and aim:GetState() or character:GetAttribute("WeaponShotDirection")
	local rest = CFrame.Angles(rad(spec.Heavy and 24 or 16), 0, rad(15))
	local target = rest
	if raise > 0 and direction and math.abs(direction.Magnitude - 1) < 0.01 then
		target = rest:Lerp(orient(torso, direction) * CFrame.Angles(rad(-26), 0, 0), raise)
	end
	-- Abre el codo para despejar la cabeza y compensa el ángulo al apuntar.
	local spread = CFrame.Angles(0, 0, rad(11 * raise))
	shoulder.Transform = target
		* CFrame.Angles(rad(5 * kick - 12 * load), 0, rad(14 * load))
		* spread
	elbow.Transform = spread:Inverse()
		* CFrame.Angles(rad(47 - 21 * raise + 16 * kick + 36 * load), 0, 0)
	wrist.Transform = CFrame.Angles(rad(-7 * (1 - raise) - 7 * kick), rad(-27 * load), 0)
end
