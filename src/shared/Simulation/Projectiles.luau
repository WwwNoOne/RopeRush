-- Vuelo, rebotes, impacto y empuje de misiles, granadas y minas. Daño, destrucción
-- y efectos van fuera.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(script.Parent.Parent.Config.Combat)
local WeaponPath = require(script.Parent.Parent.WeaponPath)
local WallGrip = require(script.Parent.WallGrip)
local Projectiles = {}
local FOLDER = "Projectiles"
local MUZZLE = Vector3.new(0, 1.5, 0) -- Altura de la cabeza sin depender de la animación.
local UP = Vector3.yAxis
-- Un rayo no detecta la superficie donde termina o empieza justo. Cada tramo pisa el
-- anterior para que ningún misil la atraviese.
local OVERLAP = 0.2
local RADIUS = 0.55 -- De la granada.
local FLAT = 0.25 -- Medio grosor de la mina.
local FUZE = 0.15 -- Del aviso a la explosión: también escalona las minas en cadena.
local SKIN = 0.03 -- Separación con la superficie: un barrido no ve lo que ya toca.

-- El cliente puede registrar aquí el efecto de los impactos que predice.
Projectiles.onImpact = nil

local function body(name, size, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	return part
end

local function trail(part, offset, height, lifetime, from, to)
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Name, bottom.Name = "Top", "Bottom"
	top.Position = offset + UP * height
	bottom.Position = offset - UP * height
	top.Parent, bottom.Parent = part, part
	local item = Instance.new("Trail")
	item.Name = "Flame"
	item.Attachment0, item.Attachment1 = top, bottom
	item.Lifetime = lifetime
	item.FaceCamera = true
	item.LightEmission = 1
	item.Color = ColorSequence.new(from, to)
	item.Transparency = NumberSequence.new(0, 1)
	item.Parent = part
end

local function rocketModel(size, color)
	local part = body("Rocket", size, color)
	trail(
		part,
		Vector3.new(0, 0, size.Z / 2),
		size.Y * 0.38,
		0.16,
		Color3.fromRGB(255, 220, 140),
		Color3.fromRGB(255, 90, 30)
	)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Name = "Smoke"
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Rate = 60
	smoke.Lifetime = NumberRange.new(0.3, 0.6)
	smoke.Speed = NumberRange.new(0, 2)
	smoke.SpreadAngle = Vector2.new(180, 180)
	smoke.Rotation = NumberRange.new(0, 360)
	smoke.Size = NumberSequence.new(0.8, 2.6)
	smoke.Transparency = NumberSequence.new(0.45, 1)
	smoke.Color = ColorSequence.new(Color3.fromRGB(190, 186, 180))
	smoke.Parent = part
	return part
end

local function grenadeModel()
	local part = body("Grenade", Vector3.one * RADIUS * 2, Color3.fromRGB(74, 112, 66))
	part.Shape = Enum.PartType.Ball
	trail(part, Vector3.zero, 0.2, 0.25, Color3.fromRGB(210, 255, 170), Color3.fromRGB(90, 150, 70))
	return part
end

local function ballModel(name, size, color)
	local part = body(name, Vector3.one * size, color)
	part.Shape = Enum.PartType.Ball
	trail(part, Vector3.zero, size * 0.3, 0.2, color:Lerp(Color3.new(1, 1, 1), 0.5), color)
	return part
end

local function mineModel()
	local part = body("Mine", Vector3.new(FLAT * 2, 2.2, 2.2), Color3.fromRGB(58, 62, 74))
	part.Shape = Enum.PartType.Cylinder
	return part
end

-- La llamarada del gas no se ve hasta que explota.
local function sparkModel()
	local part = body("GasFire", Vector3.one * 0.2, Color3.new(1, 1, 1))
	part.Transparency = 1
	return part
end

local models = {
	Rocket = body("Rocket", Vector3.new(0.8, 0.8, 2.6), Color3.fromRGB(235, 90, 60)),
	Broken = rocketModel(Vector3.new(0.6, 0.6, 1.9), Color3.fromRGB(240, 170, 60)),
	Bazooka = rocketModel(Vector3.new(1.3, 1.3, 3.6), Color3.fromRGB(78, 104, 66)),
	MiniRockets = rocketModel(Vector3.new(0.45, 0.45, 1.4), Color3.fromRGB(90, 150, 210)),
	Seeker = rocketModel(Vector3.new(0.7, 0.7, 2), Color3.fromRGB(170, 90, 200)),
	BounceRockets = rocketModel(Vector3.new(0.5, 0.5, 1.4), Color3.fromRGB(90, 200, 130)),
	Dynamite = ballModel("Dynamite", RADIUS * 2, Color3.fromRGB(200, 50, 45)),
	Grenade = grenadeModel(),
	Mine = mineModel(),
	FloatMine = ballModel("FloatMine", 2.4, Color3.fromRGB(58, 62, 74)),
	Cluster = ballModel("Cluster", RADIUS * 2, Color3.fromRGB(120, 78, 150)),
	ClusterShard = ballModel("ClusterShard", 0.6, Color3.fromRGB(255, 190, 90)),
	Chiquita = ballModel("Chiquita", RADIUS * 2.4, Color3.fromRGB(240, 205, 60)),
	Molotov = ballModel("Molotov", 1, Color3.fromRGB(205, 110, 45)),
	Napalm = ballModel("Napalm", RADIUS * 2, Color3.fromRGB(190, 60, 40)),
	NapalmDrop = ballModel("NapalmDrop", 0.8, Color3.fromRGB(255, 150, 50)),
	Gas = ballModel("Gas", RADIUS * 2, Color3.fromRGB(96, 128, 62)),
	GasFire = sparkModel(),
	Acid = ballModel("Acid", 1, Color3.fromRGB(150, 226, 40)),
	Banana = rocketModel(Vector3.new(0.6, 0.6, 1.8), Color3.fromRGB(250, 215, 60)),
}

-- Cada jugador mantiene un número limitado de minas: la nueva retira la más antigua.
local function makeRoom(folder, player, weaponId, weapon)
	local oldest
	local count = 0
	for _, item in folder:GetChildren() do
		if
			item:GetAttribute("Weapon") == weaponId
			and item:GetAttribute("Owner") == player.UserId
			and not item:GetAttribute("Removed")
		then
			count += 1
			if not oldest or item:GetAttribute("ExpireAt") < oldest:GetAttribute("ExpireAt") then
				oldest = item
			end
		end
	end
	if count >= weapon.Mine.Max then
		oldest:SetAttribute("Removed", true)
	end
end

-- Zones también la usa en el servidor para la llamarada del gas.
function Projectiles.create(player, weaponId, origin, velocity, shot)
	local folder = workspace:FindFirstChild(FOLDER)
	local model = models[weaponId]
	if not folder or not model then
		return
	end
	local weapon = Config.Weapons[weaponId]
	if weapon.Mine then
		makeRoom(folder, player, weaponId, weapon)
	end
	local item = model:Clone()
	item.CFrame = CFrame.lookAlong(origin, velocity.Unit)
	item:SetAttribute("Owner", player.UserId)
	item:SetAttribute("Shot", shot)
	item:SetAttribute("Weapon", weaponId)
	item:SetAttribute("Velocity", velocity)
	if weapon.Fuse then
		item:SetAttribute("Normal", UP)
		item:SetAttribute("ExplodeAt", time() + weapon.Fuse)
	elseif weapon.Mine then
		item:SetAttribute("ExpireAt", time() + weapon.Mine.Life)
	end
	if not weapon.Fuse then
		item:SetAttribute("Left", weapon.Range)
	end
	if weapon.Bounces then
		item:SetAttribute("Bounces", weapon.Bounces)
	elseif weapon.Homing then
		item:SetAttribute("SeekAt", time() + weapon.Homing.Delay)
	end
	item.Parent = folder
end

-- La cuenta de disparos y el orden identifican el mismo proyectil en el cliente y en
-- el servidor.
function Projectiles.launch(player, character, root, weaponId, direction)
	local weapon = Config.Weapons[weaponId]
	local shot = character:GetAttribute("WeaponShots")
	for index, aim in WeaponPath.scatter(direction, weapon, player.UserId + shot) do
		local velocity = aim * weapon.Speed
		Projectiles.create(player, weaponId, root.Position + MUZZLE, velocity, shot * 10 + index)
	end
end

-- Trozos que suelta una explosión. La semilla los repite en el cliente y el servidor.
local function split(owner, weapon, position, normal, shot)
	local fragments = weapon.Fragments
	local speed = Config.Weapons[fragments.Weapon].Speed
	local random = Random.new(owner.UserId + shot)
	for index = 1, fragments.Count do
		local aim = random:NextUnitVector() + normal * 0.9 + UP * 0.5
		aim = aim.Magnitude > 0.1 and aim.Unit or UP
		local velocity = aim * speed * random:NextNumber(0.6, 1.1)
		Projectiles.create(
			owner,
			fragments.Weapon,
			position + normal * 0.8,
			velocity,
			shot + index / 100
		)
	end
end

-- Lanza al personaje por el aire y cede el control al vuelo existente.
-- Varias explosiones juntas no pasan de MaxLaunch, salvo que ya fuera más rápido.
function Projectiles.shove(root, humanoid, push)
	local before = root.AssemblyLinearVelocity
	local velocity = before + push
	local limit = math.max(Config.MaxLaunch, before.Magnitude)
	if velocity.Magnitude > limit then
		velocity = velocity.Unit * limit
	end
	WallGrip.release(humanoid)
	humanoid:SetAttribute("WallAfterHook", time() + 0.2)
	root:SetAttribute("RushFlying", true)
	root:SetAttribute("RushGrace", 0)
	root:SetAttribute("AimBallistic", nil)
	root:SetAttribute("RushMomentum", Vector3.new(velocity.X, 0, velocity.Z))
	root.AssemblyLinearVelocity = velocity
end

local function push(owner, weapon, position)
	local blast = weapon.Explosion
	if blast.Push == 0 then
		return
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if
			not root
			or not humanoid
			or humanoid.Health <= 0
			or root.Anchored
			or RunService:GetPredictionStatus(root) == Enum.PredictionStatus.None
			or not (player == owner or WeaponPath.hostile(owner, player, weapon))
		then
			continue
		end
		local offset = root.Position - position
		if offset.Magnitude >= blast.Radius then
			continue
		end
		local away = offset.Magnitude > 0.1 and offset.Unit or UP
		local strength = blast.Push * (1 - 0.5 * offset.Magnitude / blast.Radius)
		Projectiles.shove(root, humanoid, (away + UP * 0.35).Unit * strength)
	end
end

-- Las minas que alcanza una explosión también saltan.
local function chain(folder, weapon, position)
	for _, item in folder:GetChildren() do
		if
			item:GetAttribute("ArmAt")
			and not item:GetAttribute("Removed")
			and not item:GetAttribute("ExplodeAt")
			and (item.Position - position).Magnitude < weapon.Explosion.Radius
		then
			item:SetAttribute("ExplodeAt", time() + FUZE)
		end
	end
end

local function detonate(item, owner, weapon, position, normal)
	item:SetAttribute("Impact", position)
	item:SetAttribute("Normal", normal)
	item:SetAttribute("Removed", true)
	push(owner, weapon, position)
	if RunService:IsServer() then
		chain(item.Parent, weapon, position)
	end
	if weapon.Fragments and owner then
		split(owner, weapon, position, normal, item:GetAttribute("Shot"))
	end
	if Projectiles.onImpact and not RunService:IsResimulating() then
		task.defer(
			Projectiles.onImpact,
			item:GetAttribute("Owner"),
			item:GetAttribute("Shot"),
			item:GetAttribute("Weapon"),
			position,
			normal
		)
	end
end

-- El rival vivo más cercano a la vista. Fuera de la ronda también valen las dianas, para
-- poder probarlo a solas.
local function nearest(rocket, owner, weapon, params)
	local origin = rocket.Position
	local best, closest = nil, weapon.Homing.Range
	local function consider(position, holder)
		local offset = position - origin
		if offset.Magnitude < closest then
			local hit = workspace:Raycast(origin, offset, params)
			if not hit or hit.Instance:IsDescendantOf(holder) or hit.Instance == holder then
				best, closest = position, offset.Magnitude
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if
			player ~= owner
			and root
			and humanoid
			and humanoid.Health > 0
			and WeaponPath.hostile(owner, player, weapon)
		then
			consider(root.Position, character)
		end
	end
	if not best and owner and owner.Neutral then
		for _, target in CollectionService:GetTagged("WeaponTarget") do
			consider(target.Position, target)
		end
	end
	return best
end

-- Solo el servidor busca, porque depende de otros jugadores. Publica un punto y los dos
-- lados giran hacia él con la misma cuenta.
local function steer(rocket, owner, weapon, params, dt)
	local homing = weapon.Homing
	local now = time()
	if RunService:IsServer() and now >= rocket:GetAttribute("SeekAt") then
		rocket:SetAttribute("SeekAt", now + homing.Refresh)
		rocket:SetAttribute("Aim", nearest(rocket, owner, weapon, params))
	end
	local aim = rocket:GetAttribute("Aim")
	local offset = aim and aim - rocket.Position
	if not offset or offset.Magnitude < 0.5 then
		return
	end
	local heading = rocket:GetAttribute("Velocity").Unit
	local angle = math.acos(math.clamp(heading:Dot(offset.Unit), -1, 1))
	if angle < 0.001 then
		return
	end
	local axis = heading:Cross(offset.Unit)
	axis = axis.Magnitude > 0.001 and axis.Unit or UP
	local turn = math.min(angle, math.rad(homing.Turn) * dt)
	local turned = CFrame.fromAxisAngle(axis, turn) * heading
	rocket:SetAttribute("Velocity", turned.Unit * weapon.Speed)
end

-- Devuelve true si rebota en vez de explotar. Los personajes no hacen rebotar.
local function bounce(rocket, hit, direction)
	local bounces = rocket:GetAttribute("Bounces") or 0
	local model = hit.Instance:FindFirstAncestorOfClass("Model")
	if bounces <= 0 or (model and model:FindFirstChildOfClass("Humanoid")) then
		return false
	end
	local reflected = direction - hit.Normal * (2 * direction:Dot(hit.Normal))
	-- Más separado que OVERLAP: el siguiente rayo no puede empezar dentro de la pared.
	rocket.CFrame = CFrame.lookAlong(hit.Position + hit.Normal * (OVERLAP + 0.05), reflected)
	rocket:SetAttribute("Velocity", reflected * rocket:GetAttribute("Velocity").Magnitude)
	rocket:SetAttribute("Bounces", bounces - 1)
	return true
end

local function fly(rocket, owner, weapon, params, dt)
	if weapon.Homing then
		steer(rocket, owner, weapon, params, dt)
	end
	local left = rocket:GetAttribute("Left")
	-- La misma parábola que dibuja la guía de WeaponPath. Sin gravedad, una recta.
	local gravity = UP * -(workspace.Gravity * weapon.GravityScale)
	local velocity = rocket:GetAttribute("Velocity")
	local move = velocity * dt + gravity * (dt * dt / 2)
	local direction = move.Unit
	local distance = math.min(move.Magnitude, left)
	local start = rocket.Position - direction * OVERLAP
	local hit = workspace:Raycast(start, direction * (distance + OVERLAP), params)
	if hit and bounce(rocket, hit, direction) then
		return
	elseif hit then
		rocket.CFrame = CFrame.lookAlong(hit.Position, direction)
		detonate(rocket, owner, weapon, hit.Position, hit.Normal)
		return
	end
	rocket.CFrame = CFrame.lookAlong(rocket.Position + direction * distance, direction)
	if weapon.GravityScale ~= 0 then
		rocket:SetAttribute("Velocity", velocity + gravity * dt)
	end
	rocket:SetAttribute("Left", left - distance)
	if left - distance <= 0 then
		rocket:SetAttribute("Removed", true)
	end
end

-- Centro de la granada al tocar algo. El rayo cubre el caso en que la superficie ya
-- está dentro de su radio y el barrido no la detecta.
local function touch(position, move, params)
	local hit = workspace:Spherecast(position, RADIUS, move, params)
	if hit then
		return hit, position + move.Unit * hit.Distance + hit.Normal * SKIN, hit.Distance
	end
	hit = workspace:Raycast(position, move + move.Unit * RADIUS, params)
	if hit then
		return hit, hit.Position + hit.Normal * (RADIUS + SKIN), 0
	end
	return nil
end

local function roll(grenade, owner, weapon, params, dt)
	local position = grenade.Position
	if time() >= grenade:GetAttribute("ExplodeAt") then
		-- El cráter parte de la superficie donde se apoya, si todavía existe.
		local normal = grenade:GetAttribute("Normal")
		local floor = workspace:Raycast(position, normal * -2.5, params)
		detonate(
			grenade,
			owner,
			weapon,
			floor and floor.Position or position,
			floor and floor.Normal or normal
		)
		return
	end
	-- La misma parábola que dibuja la guía de WeaponPath.
	local gravity = UP * -(workspace.Gravity * weapon.GravityScale)
	local velocity = grenade:GetAttribute("Velocity")
	local move = velocity * dt + gravity * (dt * dt / 2)
	velocity += gravity * dt
	local left = 1
	for _ = 1, 3 do
		local length = move.Magnitude
		if length < 0.0001 then
			break
		end
		local hit, center, travelled = touch(position, move, params)
		if not hit then
			position += move
			break
		end
		position = center
		local into = velocity:Dot(hit.Normal)
		if into < 0 then
			local side = velocity - hit.Normal * into
			local back = -into > weapon.RestSpeed and -into * weapon.Bounce or 0
			velocity = side * weapon.Friction + hit.Normal * back
		end
		grenade:SetAttribute("Normal", hit.Normal)
		left *= 1 - math.clamp(travelled / length, 0, 1)
		move = velocity * (dt * left)
	end
	local rotation = grenade.CFrame.Rotation
	local axis = UP:Cross(velocity)
	if axis.Magnitude > 0.5 then
		rotation = CFrame.fromAxisAngle(axis.Unit, axis.Magnitude * dt / RADIUS) * rotation
	end
	grenade.CFrame = rotation + position
	grenade:SetAttribute("Velocity", velocity)
end

-- Quien la pisa: un rival vivo. Fuera de la ronda también quien la puso, para probarla.
local function stepped(owner, weapon, position)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local valid = player == owner and owner.Neutral
			or player ~= owner and WeaponPath.hostile(owner, player, weapon)
		if
			valid
			and root
			and humanoid
			and humanoid.Health > 0
			and (root.Position - position).Magnitude <= weapon.Mine.Trigger
		then
			return true
		end
	end
	return false
end

-- Mina pegada a una superficie o flotando. Solo decide el servidor: depende de otros jugadores.
local function watch(mine, owner, weapon, params)
	local now, position = time(), mine.Position
	local normal = mine:GetAttribute("Normal")
	local explodeAt = mine:GetAttribute("ExplodeAt")
	if explodeAt then
		if now >= explodeAt then
			detonate(mine, owner, weapon, position - normal * FLAT, normal)
		end
	elseif
		not weapon.Mine.Float
		and not workspace:Raycast(position + normal * FLAT, normal * -1.2, params)
	then
		-- Se rompió su apoyo: vuelve a caer.
		mine:SetAttribute("ArmAt", nil)
		mine:SetAttribute("Velocity", Vector3.zero)
	elseif now >= mine:GetAttribute("ArmAt") and stepped(owner, weapon, position) then
		mine:SetAttribute("ExplodeAt", now + FUZE)
	end
end

local function lay(mine, owner, weapon, params, dt)
	if not owner or time() >= mine:GetAttribute("ExpireAt") then
		mine:SetAttribute("Removed", true)
		return
	elseif mine:GetAttribute("ArmAt") then
		if RunService:IsServer() then
			watch(mine, owner, weapon, params)
		end
		return
	end
	local gravity = UP * -(workspace.Gravity * weapon.GravityScale)
	local velocity = mine:GetAttribute("Velocity")
	local move = velocity * dt + gravity * (dt * dt / 2)
	local left = mine:GetAttribute("Left") - move.Magnitude
	local hit = move.Magnitude > 0.0001 and touch(mine.Position, move, params)
	local model = hit and hit.Instance:FindFirstAncestorOfClass("Model")
	if hit and WeaponPath.enemy(owner, hit.Instance, weapon) then
		detonate(mine, owner, weapon, hit.Position, hit.Normal)
	elseif hit and not (model and model:FindFirstChildOfClass("Humanoid")) then
		-- El eje X del cilindro es su grosor.
		mine.CFrame = CFrame.lookAlong(hit.Position + hit.Normal * FLAT, hit.Normal)
			* CFrame.Angles(0, math.pi / 2, 0)
		mine:SetAttribute("Normal", hit.Normal)
		mine:SetAttribute("ArmAt", time() + weapon.Mine.Arm)
	elseif left <= 0 and weapon.Mine.Float then
		-- Fin del recorrido: se queda en el aire.
		mine:SetAttribute("Normal", UP)
		mine:SetAttribute("ArmAt", time() + weapon.Mine.Arm)
	else
		mine.CFrame = mine.CFrame.Rotation * CFrame.Angles(0, 0, 9 * dt) + mine.Position + move
		mine:SetAttribute("Velocity", velocity + gravity * dt)
		mine:SetAttribute("Left", left)
	end
end

local function step(item, folder, dt)
	local weapon = Config.Weapons[item:GetAttribute("Weapon")]
	if not weapon then
		return
	end
	local owner = Players:GetPlayerByUserId(item:GetAttribute("Owner"))
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- Tras rebotar, un cohete también choca con quien lo disparó.
	local bounced = (item:GetAttribute("Bounces") or 0) < (weapon.Bounces or 0)
	params.FilterDescendantsInstances = { folder, not bounced and owner and owner.Character or nil }
	params.IgnoreWater = true
	if weapon.Fuse then
		roll(item, owner, weapon, params, dt)
	elseif weapon.Mine then
		lay(item, owner, weapon, params, dt)
	else
		fly(item, owner, weapon, params, dt)
	end
end

function Projectiles.Simulate(dt)
	local folder = workspace:FindFirstChild(FOLDER)
	if not folder then
		return
	end
	for _, item in folder:GetChildren() do
		if
			not item:GetAttribute("Removed")
			and RunService:GetPredictionStatus(item) ~= Enum.PredictionStatus.None
		then
			step(item, folder, dt)
		end
	end
end

-- Fuera de la simulación. El cliente predice todos los proyectiles: su vuelo no depende
-- de ninguna entrada y así también se ven fluidos los de los demás.
function Projectiles.Start()
	if RunService:IsServer() then
		local folder = Instance.new("Folder")
		folder.Name = FOLDER
		folder.Parent = workspace
		return
	end
	local folder = workspace:WaitForChild(FOLDER)
	local function predict(item)
		task.defer(function()
			if item.Parent then
				RunService:SetPredictionMode(item, Enum.PredictionMode.On)
			end
		end)
	end
	folder.ChildAdded:Connect(predict)
	for _, item in folder:GetChildren() do
		predict(item)
	end
end

return Projectiles
