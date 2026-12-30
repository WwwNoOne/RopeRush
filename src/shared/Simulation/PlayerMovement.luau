local Targeting = require(script.Parent.Parent.Grapple.Targeting)
local WallGrip = require(script.Parent.WallGrip)
local Config = require(script.Parent.Parent.Config.Movement)
local Combat = require(script.Parent.Combat)
local Hook = Config.Hook
local Movement = {}
Movement.Actions = {
	{
		Name = "RushHook",
		Type = Enum.InputActionType.Bool,
		Keys = { Enum.KeyCode.E, Enum.KeyCode.MouseRightButton, Enum.KeyCode.ButtonR2 },
	},
	{
		Name = "RushFloat",
		Type = Enum.InputActionType.Bool,
		Keys = { Enum.KeyCode.Space, Enum.KeyCode.ButtonA },
	},
	{ Name = "RushAim", Type = Enum.InputActionType.Direction3D, Keys = {}, Scriptable = true },
	{
		Name = "RushCursor",
		Type = Enum.InputActionType.Bool,
		Keys = { Enum.KeyCode.LeftAlt, Enum.KeyCode.RightAlt },
	},
}

local up = Vector3.yAxis
local function flat(v)
	return Vector3.new(v.X, 0, v.Z)
end
local function limit(v, max)
	return v.Magnitude > max and v.Unit * max or v
end

-- El Humanoid frena en el aire incluso sin entrada. Solo compensa ese pequeño
-- cambio de cada paso, respetando la respuesta física ante paredes e impactos.
local function applyFlight(root, velocity, dt)
	local heading = flat(velocity)
	if heading.Magnitude > 18 then
		local facing = CFrame.lookAt(root.Position, root.Position + heading)
		root.CFrame = root.CFrame:Lerp(facing, 1 - math.exp(-dt * 10))
	end
	root:SetAttribute("RushMomentum", heading)
	root.AssemblyLinearVelocity = velocity
end

-- Parte del impulso que se ganó con el tiempo, de 0 a 1. Crece al cuadrado: muchos
-- toques cortos suman menos que uno bien sujeto.
local function earned(root, duration)
	return math.clamp((time() - (root:GetAttribute("RushAt") or 0)) / duration, 0, 1) ^ 2
end

local function connect(root, point, velocity, grounded)
	-- El suelo y las paredes lo recargan del todo: ahí se borra RushAt.
	local charge = earned(root, Hook.BurstRecharge)
	root:SetAttribute("RushAt", time())
	root:SetAttribute("AimBallistic", nil)
	local offset = point - root.Position
	local toward = flat(offset)
	local heading = toward.Magnitude > 1 and toward.Unit or flat(root.CFrame.LookVector)
	local horizontal = flat(velocity)
	-- El primer tirón eleva al jugador para dejar espacio debajo del arco.
	local pull = 88 * math.clamp(toward.Magnitude / Hook.SteepRange, 0.1, 1)
	horizontal += heading * math.clamp(pull - horizontal:Dot(heading), 0, 102) * charge
	local lift = math.clamp(offset.Y * 0.55 + 30, 38, 70)
	if not grounded then
		-- En el aire el tirón nunca lleva por encima del ancla.
		lift = math.min(lift, math.sqrt(2 * Hook.LiftGravity * math.max(0, offset.Y)))
	end
	root:SetAttribute("RushAnchor", point)
	root:SetAttribute("RushNormal", -offset.Unit)
	root:SetAttribute("RushLength", offset.Magnitude)
	root:SetAttribute("RushRadius", math.max(14, offset.Y - 14))
	root:SetAttribute("RushFlying", true)
	root:SetAttribute("RushGrace", 0)
	return horizontal + up * (velocity.Y + math.max(0, lift - velocity.Y) * charge)
end

local function detach(humanoid, root)
	humanoid:SetAttribute("WallAfterHook", time() + Config.Wall.HookGrace)
	root:SetAttribute("RushAnchor", nil)
	root:SetAttribute("RushNormal", nil)
	root:SetAttribute("RushLength", nil)
	root:SetAttribute("RushRadius", nil)
	root:SetAttribute("RushGrace", 1.05 * earned(root, Hook.EarnTime))
end

local function swing(root, velocity, offset, steer, dt)
	local distance = offset.Magnitude
	local inward = offset.Unit
	local length = root:GetAttribute("RushLength")
	-- Recoge el cable durante la aproximación. Al tensarse conserva la velocidad tangencial.
	length = math.min(
		length,
		math.max(13, distance + 0.15),
		math.max(root:GetAttribute("RushRadius"), length - 98 * dt)
	)
	root:SetAttribute("RushLength", length)
	local gravity = workspace.Gravity
	velocity += (up * (gravity - 112) + steer * 88) * dt
	local radial = velocity:Dot(inward)
	local tangent = velocity - inward * radial
	local nextRadius = math.sqrt(math.max(0, length * length - (tangent.Magnitude * dt) ^ 2))
	local minimum = math.clamp((distance - nextRadius) / dt, -150, 42 * earned(root, Hook.TautTime))
	if radial < minimum then
		velocity += inward * (minimum - radial)
	end
	return limit(velocity, 148)
end

-- Recoge el cable hacia el ancla. Soltarlo a mitad de camino lanza al jugador.
local function reelIn(root, velocity, offset, steer, hanging, dt)
	local distance = offset.Magnitude
	local inward = offset.Unit
	local stop = hanging and Hook.HangLength or 1.5
	local length = math.min(root:GetAttribute("RushLength"), distance + 0.15)
	-- Un obstáculo no acumula tirón: el cable nunca se adelanta más de unos studs.
	length = math.max(stop, distance - 3, length - Hook.ReelSpeed * dt)
	root:SetAttribute("RushLength", length)
	velocity += (up * (workspace.Gravity - Hook.ReelGravity) + steer * 40) * dt
	local radial = velocity:Dot(inward)
	local tangent = (velocity - inward * radial) * math.exp(-Hook.ReelDamping * dt)
	local pull = math.clamp((distance - length) / dt, 0, Hook.ReelSpeed)
		* earned(root, Hook.TautTime)
	radial = math.max(radial, pull)
	if hanging then
		-- Frena antes del techo para quedar colgado sin golpearlo.
		radial = math.min(radial, (distance - stop) * Hook.HangResponse)
	end
	return limit(tangent + inward * radial, 148)
end

-- Mantiene el control horizontal tras soltar el gancho, también después de apuntar.
local function glide(root, velocity, steer, slow, dt)
	local horizontal = flat(velocity)
	local drive = steer * 68
	if horizontal.Magnitude > 85 then
		drive -= horizontal.Unit * math.max(0, drive:Dot(horizontal.Unit))
	end
	local nextHorizontal = limit(horizontal + drive * dt, 148)
	-- La gravedad real del motor vuelve a actuar salvo que se pida planeo manual.
	if root:GetAttribute("AimBallistic") and not slow then
		return nextHorizontal + up * velocity.Y
	end
	local remaining = math.max(0, (root:GetAttribute("RushGrace") or 0) - dt)
	root:SetAttribute("RushGrace", remaining)
	-- Sin planeo, la subida conserva el impulso y la bajada es rápida.
	local rising = velocity.Y > Config.LaunchRise
	local gravity = velocity.Y > 0 and Config.FlightGravity or Config.FallGravity
	if slow then
		gravity = rising and Config.Glide.RiseGravity or Config.Glide.Gravity
	elseif rising and remaining > 0 then
		gravity = Config.LaunchGravity
	end
	local terminal = slow and Config.Glide.FallSpeed or Config.FallSpeed
	local vertical = velocity.Y - gravity * dt
	if vertical < -terminal then
		vertical = math.min(-terminal, velocity.Y + 210 * dt)
	end
	return nextHorizontal + up * (vertical + workspace.Gravity * dt)
end

function Movement.SimulatePlayer(player, humanoid, root, context, dt)
	local hook = context:FindFirstChild("RushHook")
	local aim = context:FindFirstChild("RushAim")
	local float = context:FindFirstChild("RushFloat")
	if not hook or not aim or not float then
		return
	end
	local held = hook:GetState()
	local pressed = held and not root:GetAttribute("RushHeld")
	root:SetAttribute("RushHeld", held)
	local anchor = root:GetAttribute("RushAnchor")
	local state = humanoid:GetState()
	if
		humanoid.Health <= 0
		or humanoid.Sit
		or root.Anchored
		or state == Enum.HumanoidStateType.Swimming
		or state == Enum.HumanoidStateType.Climbing
	then
		if anchor then
			detach(humanoid, root)
		end
		WallGrip.release(humanoid)
		Combat.endAim(root)
		root:SetAttribute("AimBallistic", nil)
		root:SetAttribute("RushMomentum", nil)
		root:SetAttribute("RushFlying", false)
		return
	end
	local velocity = root.AssemblyLinearVelocity
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air and velocity.Y < 5
	local momentum = root:GetAttribute("RushMomentum")
	local aiming = root.Parent:GetAttribute("AirAimUntil") ~= nil
	if (root:GetAttribute("RushFlying") or aiming) and momentum and not grounded then
		local drag = momentum - flat(velocity)
		if drag.Magnitude < 220 * dt then
			velocity += drag
		end
	end
	local steer = limit(flat(humanoid.MoveDirection), 1)
	if (grounded or humanoid:GetAttribute("WallContact")) and root:GetAttribute("RushAt") then
		root:SetAttribute("RushAt", nil)
	end
	if pressed and not anchor and aim:GetState() ~= Vector3.zero then
		local point =
			Targeting.resolve(root.Position, aim:GetState(), Targeting.params(root.Parent))
		if point then
			velocity = connect(root, point, velocity, grounded)
			anchor = point
		end
	end
	if WallGrip.step(player, humanoid, root, grounded, anchor, steer, dt) then
		Combat.endAim(root)
		root:SetAttribute("AimBallistic", nil)
		return
	end
	if anchor then
		local offset = anchor - root.Position
		local normal = root:GetAttribute("RushNormal")
		local support =
			workspace:Raycast(anchor + normal * 0.45, -normal * 0.9, Targeting.params(root.Parent))
		-- El mismo botón que planea recoge el cable mientras hay gancho.
		local reel = float:GetState()
		local sideways = support and math.abs(support.Normal.Y) < Config.Wall.MaxNormalY
		if
			held
			and support
			and support.Instance.Anchored
			and not support.Instance:GetAttribute("NoGrapple")
			and offset.Magnitude > (reel and 3 or 7)
			and offset.Magnitude < Targeting.Range + 6
		then
			Combat.endAim(root)
			if sideways and offset.Magnitude < Hook.CatchRange then
				local toward = -flat(support.Normal).Unit
				if
					(reel or steer:Dot(toward) > Config.Wall.ApproachDot)
					and WallGrip.catch(humanoid, root, toward)
				then
					detach(humanoid, root)
					root:SetAttribute("RushGrace", 0)
					root:SetAttribute("AimBallistic", nil)
					return
				end
			end
			if reel then
				velocity = reelIn(root, velocity, offset, steer, not sideways, dt)
			else
				velocity = swing(root, velocity, offset, steer, dt)
			end
			applyFlight(root, velocity, dt)
			return
		end
		detach(humanoid, root)
		if not held then
			local boosted = flat(velocity) * 1.065
				+ up * math.clamp(velocity.Y + 19, 18, Hook.ReleaseRise)
			velocity = velocity:Lerp(boosted, earned(root, Hook.EarnTime))
		end
	elseif grounded then
		if momentum then
			root:SetAttribute("RushMomentum", nil)
		end
		if root:GetAttribute("RushFlying") then
			root:SetAttribute("AimBallistic", nil)
			root:SetAttribute("RushFlying", false)
		end
		if not root:GetAttribute("RushReady") then
			root:SetAttribute("RushReady", true)
			humanoid.WalkSpeed = Config.RunSpeed
		end
		return
	end
	-- Un solo escritor de velocidad por paso. El gancho y la pared tienen prioridad.
	if aiming then
		if root:GetAttribute("RushFlying") and not root:GetAttribute("AimBallistic") then
			root:SetAttribute("AimBallistic", true)
			root:SetAttribute("RushGrace", 0)
		end
		applyFlight(root, Combat.aimVelocity(velocity, dt), dt)
		return
	end
	if not root:GetAttribute("RushFlying") then
		if momentum then
			root:SetAttribute("RushMomentum", nil)
		end
		if humanoid:GetAttribute("WallJumpHeld") or not float:GetState() or velocity.Y > -6 then
			return
		end
		root:SetAttribute("RushFlying", true)
		root:SetAttribute("RushGrace", 0)
	end
	-- Mantener el mismo salto que impulsó la salida no activa el planeo.
	local slow = float:GetState() and not humanoid:GetAttribute("WallJumpHeld")
	applyFlight(root, glide(root, velocity, steer, slow, dt), dt)
end
return Movement
