-- Paquetes de armas: aparecen durante la ronda y los abre el primero que llega.
-- El servidor sortea el contenido. El cliente solo dibuja lo que tiene la etiqueta Pickup.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Pickups)
local Combat = require(game.ReplicatedStorage.Shared.Config.Combat)
local Arsenal = require(game.ReplicatedStorage.Shared.Arsenal)
local Arena = require(script.Parent.Arena)

local Pickups = {}
local folder = Instance.new("Folder")
folder.Name = "Pickups"
folder.Parent = workspace
local random = Random.new()
local contents = {}
for id in Config.Contents do
	table.insert(contents, id)
end
local crates = {} -- plataforma -> paquete
local running = false
local nextAt = 0
local lastPad -- No se repite: nadie puede quedarse esperando en el mismo sitio.

local function spawnCrate()
	local free, count = {}, 0
	for _, pad in Arena.tagged("PickupSpawn") do
		if crates[pad] then
			count += 1
		elseif pad ~= lastPad then
			table.insert(free, pad)
		end
	end
	if count >= Config.MaxActive or #free == 0 then
		return
	end
	local pad = free[random:NextInteger(1, #free)]
	local crate = Instance.new("Part")
	crate.Name = "Pickup"
	crate.Size = Vector3.one * 3
	crate.Position = pad.Position + Vector3.yAxis * Config.Height
	crate.Anchored = true
	crate.CanCollide = false
	crate.CanQuery = false
	crate.CanTouch = false
	crate.Transparency = 1
	crate:AddTag("Pickup")
	crate.Parent = folder
	crates[pad] = crate
	lastPad = pad
end

local function give(character)
	-- El arma equipada no sale: ya la lleva sin límite.
	local options = table.clone(contents)
	local base = table.find(options, Arsenal.base(character))
	if base then
		table.remove(options, base)
	end
	local id = options[random:NextInteger(1, #options)]
	local old = character:GetAttribute("WeaponBox")
	character:SetAttribute("WeaponBox", id)
	character:SetAttribute("WeaponAmmo", Config.Contents[id])
	-- Se saca al momento, salvo que interrumpa un tiro ya preparado con otra arma.
	local current = character:GetAttribute("WeaponId")
	if current ~= id and (current == old or not character:GetAttribute("WeaponPrepared")) then
		character:SetAttribute("WeaponId", id)
		character:SetAttribute(
			"WeaponNextFire",
			math.max(character:GetAttribute("WeaponNextFire") or 0, time() + Combat.SwitchDelay)
		)
	end
end

-- Solo recoge quien juega la ronda y sigue vivo.
local function collector(crate)
	local best, nearest = nil, Config.Radius
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if
			root
			and humanoid
			and humanoid.Health > 0
			and character:GetAttribute("WeaponMatch")
			and character:GetAttribute("WeaponId")
		then
			local distance = (root.Position - crate.Position).Magnitude
			if distance <= nearest then
				best, nearest = character, distance
			end
		end
	end
	return best
end

-- En cada paso: con el gancho se cruza una plataforma en décimas de segundo.
RunService.PostSimulation:Connect(function()
	if not running then
		return
	end
	if os.clock() >= nextAt then
		nextAt = os.clock() + random:NextNumber(Config.Interval[1], Config.Interval[2])
		spawnCrate()
	end
	for pad, crate in crates do
		local character = collector(crate)
		if character then
			crates[pad] = nil
			crate:Destroy()
			give(character)
		end
	end
end)

function Pickups.stop()
	running = false
	table.clear(crates)
	folder:ClearAllChildren()
end

function Pickups.start()
	Pickups.stop()
	lastPad = nil
	nextAt = os.clock() + Config.First
	running = true
end

return Pickups
