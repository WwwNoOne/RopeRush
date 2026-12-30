local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local WeaponPath = require(game.ReplicatedStorage.Shared.WeaponPath)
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
	if not root or not hand or not character.Parent or character:GetAttribute("WeaponId") then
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
	elseif weaponId == "Rocket" then
		mount(
			hand,
			"Rocket",
			Vector3.new(0.95, 2.7, 0.95),
			Vector3.new(0.4, -0.25, 0),
			Color3.fromRGB(52, 60, 78)
		)
		local muzzle = mount(
			hand,
			"Muzzle",
			Vector3.new(1.15, 0.35, 1.15),
			Vector3.new(0.4, -1.65, 0),
			Color3.fromRGB(235, 90, 60)
		)
		muzzle.Material = Enum.Material.SmoothPlastic
	end
	character:SetAttribute("WeaponId", weaponId)
end

-- El rayo físico sale del personaje en el servidor. Nunca se recibe una víctima.
local function resolveShot(player, character, shotAt)
	local weapon = Config.Weapons[character:GetAttribute("WeaponId")]
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	local direction = character:GetAttribute("WeaponShotDirection")
	-- Los misiles vuelan en la simulación y los resuelve ExplosionService.
	if
		not weapon
		or weapon.Speed
		or not humanoid
		or humanoid.Health <= 0
		or not head
		or not direction
	then
		return
	end
	if not (math.abs(direction.Magnitude - 1) < 0.01) then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.IgnoreWater = true
	local hit, endpoint = WeaponPath.cast(head.Position, direction.Unit, weapon, params)
	local victim = hit and WeaponPath.enemy(player, hit.Instance, weapon)
	if victim then
		-- Solo el servidor aplica daño y comprueba la protección de reaparición.
		local before = victim.Health
		victim:TakeDamage(weapon.Damage)
		if victim.Health < before then
			character:SetAttribute("WeaponHitAt", shotAt)
		end
	end
	return endpoint
end

-- Consume una vez cada disparo aceptado por la simulación autoritativa.
-- Las predicciones y resimulaciones del cliente nunca aplican daño.
local function resolveShots()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local shotAt = root and character:GetAttribute("WeaponShotAt")
		if shotAt and shotAt ~= character:GetAttribute("WeaponResolvedAt") then
			-- Consume también los rechazos para no repetirlos tras un cambio de estado.
			local impact = resolveShot(player, character, shotAt)
			character:SetAttribute("WeaponImpact", impact)
			character:SetAttribute("WeaponResolvedAt", shotAt)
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
