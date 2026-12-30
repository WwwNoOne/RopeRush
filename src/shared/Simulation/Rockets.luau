-- Vuelo, impacto y empuje de los misiles. Daño, destrucción y efectos van fuera.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(script.Parent.Parent.Config.Combat)
local WeaponPath = require(script.Parent.Parent.WeaponPath)
local WallGrip = require(script.Parent.WallGrip)
local Rockets = {}
local FOLDER = "Rockets"
local MUZZLE = Vector3.new(0, 1.5, 0) -- Altura de la cabeza sin depender de la animación.
local UP = Vector3.yAxis
-- Un rayo no detecta la superficie donde termina o empieza justo. Cada tramo pisa el
-- anterior para que ningún misil la atraviese.
local OVERLAP = 0.2

-- El cliente puede registrar aquí el efecto de los impactos que predice.
Rockets.onImpact = nil

local function template()
	local part = Instance.new("Part")
	part.Name = "Rocket"
	part.Size = Vector3.new(0.8, 0.8, 2.6)
	part.Color = Color3.fromRGB(235, 90, 60)
	part.Material = Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Name, bottom.Name = "Top", "Bottom"
	top.Position, bottom.Position = Vector3.new(0, 0.3, 1.3), Vector3.new(0, -0.3, 1.3)
	top.Parent, bottom.Parent = part, part
	local flame = Instance.new("Trail")
	flame.Name = "Flame"
	flame.Attachment0, flame.Attachment1 = top, bottom
	flame.Lifetime = 0.16
	flame.FaceCamera = true
	flame.LightEmission = 1
	flame.Color = ColorSequence.new(Color3.fromRGB(255, 220, 140), Color3.fromRGB(255, 90, 30))
	flame.Transparency = NumberSequence.new(0, 1)
	flame.Parent = part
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
local model = template()

-- La cuenta de disparos identifica el mismo misil en el cliente y en el servidor.
function Rockets.launch(player, character, root, weaponId, direction)
	local folder = workspace:FindFirstChild(FOLDER)
	if not folder then
		return
	end
	local shot = (character:GetAttribute("WeaponShots") or 0) + 1
	character:SetAttribute("WeaponShots", shot)
	local rocket = model:Clone()
	rocket.CFrame = CFrame.lookAlong(root.Position + MUZZLE, direction)
	rocket:SetAttribute("Owner", player.UserId)
	rocket:SetAttribute("Shot", shot)
	rocket:SetAttribute("Weapon", weaponId)
	rocket:SetAttribute("Left", Config.Weapons[weaponId].Range)
	rocket.Parent = folder
end

-- Lanza al personaje por el aire y cede el control al vuelo existente.
local function push(owner, weapon, position)
	local blast = weapon.Explosion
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
		local velocity = root.AssemblyLinearVelocity + (away + UP * 0.35).Unit * strength
		WallGrip.release(humanoid)
		humanoid:SetAttribute("WallAfterHook", time() + 0.2)
		root:SetAttribute("RushFlying", true)
		root:SetAttribute("RushGrace", 0)
		root:SetAttribute("AimBallistic", nil)
		root:SetAttribute("RushMomentum", Vector3.new(velocity.X, 0, velocity.Z))
		root.AssemblyLinearVelocity = velocity
	end
end

local function step(rocket, folder, dt)
	local weapon = Config.Weapons[rocket:GetAttribute("Weapon")]
	local left = rocket:GetAttribute("Left")
	if not weapon or not left then
		return
	end
	local owner = Players:GetPlayerByUserId(rocket:GetAttribute("Owner"))
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder, owner and owner.Character }
	params.IgnoreWater = true
	local direction = rocket.CFrame.LookVector
	local distance = math.min(weapon.Speed * dt, left)
	local start = rocket.Position - direction * OVERLAP
	local hit = workspace:Raycast(start, direction * (distance + OVERLAP), params)
	if hit then
		rocket.CFrame = CFrame.lookAlong(hit.Position, direction)
		rocket:SetAttribute("Impact", hit.Position)
		rocket:SetAttribute("Normal", hit.Normal)
		rocket:SetAttribute("Removed", true)
		push(owner, weapon, hit.Position)
		if Rockets.onImpact and not RunService:IsResimulating() then
			task.defer(
				Rockets.onImpact,
				rocket:GetAttribute("Owner"),
				rocket:GetAttribute("Shot"),
				rocket:GetAttribute("Weapon"),
				hit.Position,
				hit.Normal
			)
		end
		return
	end
	rocket.CFrame += direction * distance
	rocket:SetAttribute("Left", left - distance)
	if left - distance <= 0 then
		rocket:SetAttribute("Removed", true)
	end
end

function Rockets.Simulate(dt)
	local folder = workspace:FindFirstChild(FOLDER)
	if not folder then
		return
	end
	for _, rocket in folder:GetChildren() do
		if
			not rocket:GetAttribute("Removed")
			and RunService:GetPredictionStatus(rocket) ~= Enum.PredictionStatus.None
		then
			step(rocket, folder, dt)
		end
	end
end

-- Fuera de la simulación. El cliente predice todos los misiles: su vuelo no depende
-- de ninguna entrada y así también se ven fluidos los de los demás.
function Rockets.Start()
	if RunService:IsServer() then
		local folder = Instance.new("Folder")
		folder.Name = FOLDER
		folder.Parent = workspace
		return
	end
	local folder = workspace:WaitForChild(FOLDER)
	local function predict(rocket)
		task.defer(function()
			if rocket.Parent then
				RunService:SetPredictionMode(rocket, Enum.PredictionMode.On)
			end
		end)
	end
	folder.ChildAdded:Connect(predict)
	for _, rocket in folder:GetChildren() do
		predict(rocket)
	end
end

return Rockets
