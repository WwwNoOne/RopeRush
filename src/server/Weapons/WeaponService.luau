local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local WeaponPath = require(game.ReplicatedStorage.Shared.WeaponPath)
local WeaponModel = require(game.ReplicatedStorage.Shared.WeaponModel)
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)
local Inventory = require(script.Parent.Parent.Lobby.Inventory)
local Stats = require(script.Parent.Parent.Lobby.Stats)
local Zones = require(script.Parent.Zones)

-- Modelos provisionales. Todos se montan al aparecer y solo se ve el equipado.
local MODELS = {
	Rocket = {
		Body = {
			Size = Vector3.new(0.95, 2.7, 0.95),
			Offset = Vector3.new(0.4, -0.25, 0),
			Color = Color3.fromRGB(52, 60, 78),
		},
		Muzzle = {
			Size = Vector3.new(1.15, 0.35, 1.15),
			Offset = Vector3.new(0.4, -1.65, 0),
			Color = Color3.fromRGB(235, 90, 60),
		},
	},
	Grenade = {
		Body = {
			Size = Vector3.one * 1.1,
			Offset = Vector3.new(0, -0.6, 0),
			Color = Color3.fromRGB(74, 112, 66),
			Shape = Enum.PartType.Ball,
		},
		Muzzle = {
			Size = Vector3.new(0.35, 0.3, 0.35),
			Offset = Vector3.new(0, -1.2, 0),
			Color = Color3.fromRGB(215, 230, 242),
		},
	},
	Shotgun = {
		Body = {
			Size = Vector3.new(0.6, 2.3, 0.6),
			Offset = Vector3.new(0.2, -0.3, 0),
			Color = Color3.fromRGB(110, 72, 46),
		},
		Muzzle = {
			Size = Vector3.new(0.75, 1.1, 0.4),
			Offset = Vector3.new(0.2, -1.95, 0),
			Color = Color3.fromRGB(44, 48, 58),
		},
	},
	Broken = {
		Body = {
			Size = Vector3.new(1.15, 2.1, 1.15),
			Offset = Vector3.new(0.4, -0.15, 0),
			Color = Color3.fromRGB(92, 78, 70),
		},
		Muzzle = {
			Size = Vector3.new(1.4, 0.45, 1.4),
			Offset = Vector3.new(0.4, -1.35, 0),
			Color = Color3.fromRGB(240, 170, 60),
		},
	},
	Bazooka = {
		Body = {
			Size = Vector3.new(1.2, 3.6, 1.2),
			Offset = Vector3.new(0.45, -0.2, 0),
			Color = Color3.fromRGB(78, 104, 66),
		},
		Muzzle = {
			Size = Vector3.new(1.55, 0.5, 1.55),
			Offset = Vector3.new(0.45, -2.2, 0),
			Color = Color3.fromRGB(44, 52, 42),
		},
	},
	HandCannon = {
		Body = {
			Size = Vector3.new(0.6, 1.1, 0.75),
			Offset = Vector3.new(0.1, -0.3, 0),
			Color = Color3.fromRGB(196, 150, 72),
		},
		Muzzle = {
			Size = Vector3.new(0.9, 0.8, 0.9),
			Offset = Vector3.new(0.1, -1.2, 0),
			Color = Color3.fromRGB(52, 54, 62),
		},
	},
	Mine = {
		Body = {
			Size = Vector3.new(1.7, 0.4, 1.7),
			Offset = Vector3.new(0, -0.5, 0),
			Color = Color3.fromRGB(58, 62, 74),
		},
		Muzzle = {
			Size = Vector3.new(0.6, 0.25, 0.6),
			Offset = Vector3.new(0, -0.8, 0),
			Color = Color3.fromRGB(255, 70, 50),
		},
	},
	FloatMine = {
		Body = {
			Size = Vector3.new(1.4, 1.4, 1.4),
			Offset = Vector3.new(0, -0.8, 0),
			Color = Color3.fromRGB(58, 62, 74),
		},
		Muzzle = {
			Size = Vector3.new(0.5, 0.35, 0.5),
			Offset = Vector3.new(0, -1.6, 0),
			Color = Color3.fromRGB(255, 70, 50),
		},
	},
	Cluster = {
		Body = {
			Size = Vector3.new(1.1, 1.1, 1.1),
			Offset = Vector3.new(0, -0.6, 0),
			Color = Color3.fromRGB(120, 78, 150),
		},
		Muzzle = {
			Size = Vector3.new(0.4, 0.3, 0.4),
			Offset = Vector3.new(0, -1.2, 0),
			Color = Color3.fromRGB(255, 190, 90),
		},
	},
	Chiquita = {
		Body = {
			Size = Vector3.new(1.2, 1.3, 0.8),
			Offset = Vector3.new(0, -0.7, 0),
			Color = Color3.fromRGB(240, 205, 60),
		},
		Muzzle = {
			Size = Vector3.new(0.35, 0.4, 0.35),
			Offset = Vector3.new(0, -1.4, 0),
			Color = Color3.fromRGB(110, 80, 40),
		},
	},
	Sniper = {
		Body = {
			Size = Vector3.new(0.45, 3.4, 0.6),
			Offset = Vector3.new(0.2, -0.4, 0),
			Color = Color3.fromRGB(60, 74, 62),
		},
		Muzzle = {
			Size = Vector3.new(0.3, 1.4, 0.3),
			Offset = Vector3.new(0.2, -2.7, 0),
			Color = Color3.fromRGB(36, 40, 48),
		},
	},
	Molotov = {
		Body = {
			Size = Vector3.new(0.8, 1.3, 0.8),
			Offset = Vector3.new(0, -0.7, 0),
			Color = Color3.fromRGB(205, 110, 45),
		},
		Muzzle = {
			Size = Vector3.new(0.3, 0.7, 0.3),
			Offset = Vector3.new(0, -1.6, 0),
			Color = Color3.fromRGB(240, 230, 200),
		},
	},
	Napalm = {
		Body = {
			Size = Vector3.new(0.9, 1.5, 0.9),
			Offset = Vector3.new(0, -0.7, 0),
			Color = Color3.fromRGB(190, 60, 40),
		},
		Muzzle = {
			Size = Vector3.new(0.4, 0.3, 0.4),
			Offset = Vector3.new(0, -1.6, 0),
			Color = Color3.fromRGB(60, 60, 66),
		},
	},
	Gas = {
		Body = {
			Size = Vector3.new(0.9, 1.5, 0.9),
			Offset = Vector3.new(0, -0.7, 0),
			Color = Color3.fromRGB(96, 128, 62),
		},
		Muzzle = {
			Size = Vector3.new(0.4, 0.3, 0.4),
			Offset = Vector3.new(0, -1.6, 0),
			Color = Color3.fromRGB(220, 210, 80),
		},
	},
	Acid = {
		Body = {
			Size = Vector3.new(1.1, 1.1, 1.1),
			Offset = Vector3.new(0, -0.6, 0),
			Color = Color3.fromRGB(150, 226, 40),
		},
		Muzzle = {
			Size = Vector3.new(0.35, 0.6, 0.35),
			Offset = Vector3.new(0, -1.4, 0),
			Color = Color3.fromRGB(200, 226, 232),
		},
	},
	Uzi = {
		Body = {
			Size = Vector3.new(0.45, 1.4, 0.7),
			Offset = Vector3.new(0, -0.5, 0),
			Color = Color3.fromRGB(62, 66, 78),
		},
		Muzzle = {
			Size = Vector3.new(0.25, 0.6, 0.25),
			Offset = Vector3.new(0, -1.5, 0),
			Color = Color3.fromRGB(30, 32, 38),
		},
	},
	Gatling = {
		Body = {
			Size = Vector3.new(1.1, 1.8, 1.1),
			Offset = Vector3.new(0.3, -0.3, 0),
			Color = Color3.fromRGB(92, 98, 112),
		},
		Muzzle = {
			Size = Vector3.new(0.7, 1.7, 0.7),
			Offset = Vector3.new(0.3, -2, 0),
			Color = Color3.fromRGB(40, 44, 52),
		},
	},
	Flamethrower = {
		Body = {
			Size = Vector3.new(0.8, 2, 0.9),
			Offset = Vector3.new(0.2, -0.3, 0),
			Color = Color3.fromRGB(176, 60, 40),
		},
		Muzzle = {
			Size = Vector3.new(0.35, 1, 0.35),
			Offset = Vector3.new(0.2, -1.8, 0),
			Color = Color3.fromRGB(50, 50, 56),
		},
	},
	MiniRockets = {
		Body = {
			Size = Vector3.new(1.2, 1.9, 0.8),
			Offset = Vector3.new(0.3, -0.3, 0),
			Color = Color3.fromRGB(90, 150, 210),
		},
		Muzzle = {
			Size = Vector3.new(1, 0.4, 0.6),
			Offset = Vector3.new(0.3, -1.4, 0),
			Color = Color3.fromRGB(36, 40, 48),
		},
	},
	Seeker = {
		Body = {
			Size = Vector3.new(0.9, 2.5, 0.9),
			Offset = Vector3.new(0.4, -0.25, 0),
			Color = Color3.fromRGB(170, 90, 200),
		},
		Muzzle = {
			Size = Vector3.new(1.05, 0.35, 1.05),
			Offset = Vector3.new(0.4, -1.55, 0),
			Color = Color3.fromRGB(240, 230, 120),
		},
	},
	BounceRockets = {
		Body = {
			Size = Vector3.new(1.2, 1.9, 0.8),
			Offset = Vector3.new(0.3, -0.3, 0),
			Color = Color3.fromRGB(90, 200, 130),
		},
		Muzzle = {
			Size = Vector3.new(1, 0.4, 0.6),
			Offset = Vector3.new(0.3, -1.4, 0),
			Color = Color3.fromRGB(36, 40, 48),
		},
	},
	Dynamite = {
		Body = {
			Size = Vector3.new(0.7, 1.6, 0.7),
			Offset = Vector3.new(0, -0.7, 0),
			Color = Color3.fromRGB(200, 50, 45),
		},
		Muzzle = {
			Size = Vector3.new(0.15, 0.5, 0.15),
			Offset = Vector3.new(0, -1.7, 0),
			Color = Color3.fromRGB(230, 220, 190),
		},
	},
	Pulse = {
		Body = {
			Size = Vector3.new(0.52, 1.32, 0.52),
			Offset = Vector3.new(0.31, 0.09, 0),
			Color = Color3.fromRGB(36, 48, 76),
		},
		Muzzle = {
			Size = Vector3.new(0.39, 0.23, 0.39),
			Offset = Vector3.new(0.31, -0.66, 0),
			Color = Color3.fromRGB(255, 163, 56),
			Material = Enum.Material.Neon,
		},
	},
}

-- Prototipo de muñeca sin Tool, masa, colisión ni interferencia con los rayos.
local function mount(hand, parent, name, model)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = model.Shape or Enum.PartType.Block
	part.Size = model.Size
	part.Color = model.Color
	part.Material = model.Material or Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
	part.CFrame = hand.CFrame * CFrame.new(model.Offset)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hand
	weld.Part1 = part
	weld.Parent = part
	part.Parent = parent
	return part
end

-- El servidor entrega las armas en cada vida. Cambiar entre ellas es de la simulación.
local function equip(player, character)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local hand = character:WaitForChild("RightHand", 5) or character:FindFirstChild("Right Arm")
	if not root or not hand or not character.Parent or character:GetAttribute("WeaponId") then
		return
	end
	for _, id in Config.Loadout do
		local model = MODELS[id]
		local body = mount(hand, hand, id, model.Body)
		mount(hand, body, "Muzzle", model.Muzzle)
	end
	-- Se aparece con el arma del inventario. El resto sale de los paquetes.
	local id = Inventory.equipped(player)
	character:SetAttribute("WeaponMatch", player.Team ~= nil or nil)
	character:SetAttribute("WeaponBase", id)
	character:SetAttribute("WeaponId", id)
	WeaponModel.show(character)
end

-- La llama prende el gas que toca hasta el primer obstáculo.
local FLAME_STEP = 6
local function kindle(origin, direction, weapon, params)
	local _, endpoint = WeaponPath.cast(origin, direction, weapon, params)
	local length = (endpoint - origin).Magnitude
	for distance = 0, length, FLAME_STEP do
		Zones.ignite(origin + direction * distance, 1)
	end
end

-- Los rayos salen del personaje en el servidor. Nunca se recibe una víctima.
local function resolveShot(player, character, shotAt)
	local weapon = Config.Weapons[character:GetAttribute("WeaponId")]
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	local direction = character:GetAttribute("WeaponShotDirection")
	-- Los proyectiles vuelan en la simulación y los resuelve ExplosionService.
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
	if weapon.Flame then
		kindle(head.Position, direction.Unit, weapon, params)
	end
	-- Suma los perdigones de cada víctima y aplica el daño de una vez.
	local damage = {}
	local shot = character:GetAttribute("WeaponShots") or 0
	for _, pellet in WeaponPath.pellets(direction.Unit, weapon, shot) do
		local hit = WeaponPath.cast(head.Position, pellet, weapon, params)
		local victim = hit and WeaponPath.enemy(player, hit.Instance, weapon)
		if victim then
			damage[victim] = (damage[victim] or 0) + WeaponPath.damage(weapon, hit.Distance)
		end
	end
	for victim, amount in damage do
		-- Solo el servidor aplica daño y comprueba la protección de reaparición.
		local before = victim.Health
		victim:TakeDamage(amount)
		if victim.Health < before then
			character:SetAttribute("WeaponHitAt", shotAt)
			if victim.Health <= 0 then
				character:SetAttribute("WeaponKillAt", shotAt)
				Stats.kill(player, victim)
			end
		end
	end
end

-- Arma visible de cada personaje.
local visible = setmetatable({}, { __mode = "k" })

-- El láser del francotirador lo ven los demás. Su dirección solo la conoce el servidor.
local AIM_RATE = 0.05
local aimedAt = setmetatable({}, { __mode = "k" })
local function publishAim(player, character)
	local weapon = Config.Weapons[character:GetAttribute("WeaponPrepared")]
	if not weapon or not weapon.Laser then
		if character:GetAttribute("WeaponAim") then
			character:SetAttribute("WeaponAim", nil)
		end
		return
	end
	local now = time()
	local context = player:FindFirstChild("GameplayContext")
	local sight = context and context:FindFirstChild("WeaponDirection")
	if sight and now - (aimedAt[character] or 0) >= AIM_RATE then
		aimedAt[character] = now
		character:SetAttribute("WeaponAim", sight:GetState())
	end
end

-- Consume una vez cada disparo aceptado por la simulación autoritativa.
-- Las predicciones y resimulaciones del cliente nunca aplican daño.
local function resolveShots()
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local weaponId = root and character:GetAttribute("WeaponId")
		if weaponId and visible[character] ~= weaponId then
			visible[character] = weaponId
			WeaponModel.show(character)
		end
		if weaponId then
			publishAim(player, character)
		end
		local shotAt = root and character:GetAttribute("WeaponShotAt")
		if shotAt and shotAt ~= character:GetAttribute("WeaponResolvedAt") then
			-- Consume también los rechazos para no repetirlos tras un cambio de estado.
			resolveShot(player, character, shotAt)
			character:SetAttribute("WeaponResolvedAt", shotAt)
		end
	end
end

local function watch(player)
	player.CharacterAdded:Connect(function(character)
		equip(player, character)
	end)
	if player.Character then
		task.spawn(equip, player, player.Character)
	end
end

return function()
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	RunService.PostSimulation:Connect(resolveShots)
end
