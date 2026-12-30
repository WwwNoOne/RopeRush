local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)

-- Prototipo de muñeca sin Tool, masa, colisión ni interferencia con los rayos.
local function mount(hand, name, size, offset, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CFrame = hand.CFrame * CFrame.new(offset)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hand
	weld.Part1 = part
	weld.Parent = part
	part.Parent = hand
	return part
end

-- La elección y la persistencia del arma pertenecen al servidor en cada vida.
local function equip(character)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local hand = character:WaitForChild("RightHand", 5) or character:FindFirstChild("Right Arm")
	if not root or not hand or not character.Parent or root:GetAttribute("WeaponId") then
		return
	end
	local weaponId = Config.DefaultWeapon
	if weaponId == "Pulse" then
		mount(
			hand,
			"Pulse",
			Vector3.new(0.52, 1.32, 0.52),
			Vector3.new(0.31, 0.09, 0),
			Color3.fromRGB(36, 48, 76)
		)
		local muzzle = mount(
			hand,
			"Muzzle",
			Vector3.new(0.39, 0.23, 0.39),
			Vector3.new(0.31, -0.66, 0),
			Color3.fromRGB(255, 163, 56)
		)
		muzzle.Material = Enum.Material.Neon
	end
	root:SetAttribute("WeaponId", weaponId)
end

-- Busca el humanoide incluso si el primer impacto fue un accesorio.
local function victimOf(part)
	local current = part.Parent
	while current and current ~= workspace do
		if current:IsA("Model") then
			local humanoid = current:FindFirstChildOfClass("Humanoid")
			if humanoid then
				return humanoid
			end
		end
		current = current.Parent
	end
	return nil
end

-- TakeDamage respeta la protección de reaparición y el resto de fuentes de salud.
local function damage(player, humanoid, weapon)
	if not humanoid or humanoid.Health <= 0 or humanoid.Parent == player.Character then
		return false
	end
	local target = Players:GetPlayerFromCharacter(humanoid.Parent)
	if
		target
		and not weapon.FriendlyFire
		and not player.Neutral
		and not target.Neutral
		and player.Team == target.Team
	then
		return false
	end
	local before = humanoid.Health
	humanoid:TakeDamage(weapon.Damage)
	return humanoid.Health < before
end

-- El rayo físico sale del personaje en el servidor. Nunca se recibe una víctima.
local function resolveShot(player, character, root, shotAt)
	local weapon = Config.Weapons[root:GetAttribute("WeaponId")]
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	local direction = root:GetAttribute("WeaponShotDirection")
	if not weapon or not humanoid or humanoid.Health <= 0 or not head or not direction then
		return
	end
	if not (math.abs(direction.Magnitude - 1) < 0.01) then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.IgnoreWater = true
	local origin = head.Position
	local ray = direction.Unit * weapon.Range
	local hit = workspace:Raycast(origin, ray, params)
	if hit and damage(player, victimOf(hit.Instance), weapon) then
		root:SetAttribute("WeaponHitAt", shotAt)
	end
	return hit and hit.Position or origin + ray
end

-- Consume una vez cada disparo aceptado por la simulación autoritativa.
-- Las predicciones y resimulaciones del cliente nunca aplican daño.
local function resolveShots()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local shotAt = root and root:GetAttribute("WeaponShotAt")
		if shotAt and shotAt ~= root:GetAttribute("WeaponResolvedAt") then
			-- Consume también los rechazos para no repetirlos tras un cambio de estado.
			local impact = resolveShot(player, character, root, shotAt)
			root:SetAttribute("WeaponImpact", impact)
			root:SetAttribute("WeaponResolvedAt", shotAt)
		end
	end
end

local function watch(player)
	player.CharacterAdded:Connect(equip)
	if player.Character then
		task.spawn(equip, player.Character)
	end
end

return function()
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	RunService.PostSimulation:Connect(resolveShots)
end
