-- Sala de espera: la construye, reparte las apariciones y recoge a quien se cae.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage.Shared.Config.Lobby)
local Kit = require(script.Parent.Parent.Maps.Kit)
local Boards = require(script.Parent.Boards)
local Inventory = require(script.Parent.Inventory)
local Layout = require(script.Parent.Layout)
local Stats = require(script.Parent.Stats)
local TICK = 0.1
local SHIELD = "LobbyShield"

local Lobby = {}
local spawns, checkpoints = {}, {}
local practice
local turn = 0
local reached = setmetatable({}, { __mode = "k" }) -- jugador -> último punto de control

function Lobby.spawn()
	turn = turn % #spawns + 1
	return spawns[turn]
end

local function above(part, position)
	local offset = part.CFrame:PointToObjectSpace(position)
	return math.abs(offset.X) <= part.Size.X / 2
		and math.abs(offset.Z) <= part.Size.Z / 2
		and offset.Y > 0
		and offset.Y < 7
end

-- En la sala nadie puede hacerse daño. No se ve y desaparece al salir.
local function protect(character, active)
	local shield = character:FindFirstChild(SHIELD)
	if active and not shield then
		shield = Instance.new("ForceField")
		shield.Name = SHIELD
		shield.Visible = false
		shield.Parent = character
	elseif shield and not active then
		shield:Destroy()
	end
end

local function send(character, root, frame)
	-- Con el gancho puesto, el cable tiraría de vuelta hacia el ancla.
	root:SetAttribute("RushAnchor", nil)
	character:PivotTo(frame + Vector3.yAxis * 4)
	root.AssemblyLinearVelocity = Vector3.zero
end

local function check(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return
	end
	local offset = root.Position - Config.Origin
	local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
	-- Sin límite inferior: se puede caer muy deprisa.
	local inside = flat < Config.Reach and offset.Y < 1000 and offset.Y > -1000
	protect(character, inside)
	if not inside then
		return
	end
	if offset.Y < Config.Deck - Config.FallDepth then
		send(character, root, (reached[player] or Lobby.spawn()).CFrame)
	elseif flat < Config.PlazaRadius and offset.Y < Config.Deck + 12 then
		reached[player] = nil -- De vuelta en la plaza, el recorrido empieza de nuevo.
	end
	for _, point in checkpoints do
		if above(point, root.Position) then
			reached[player] = point
		end
	end
	if practice and (root.Position - practice.Position).Magnitude < practice.Size.Z / 2 then
		character:SetAttribute("WeaponAll", true)
		send(character, root, workspace.SpawnLocation.CFrame)
	end
end

function Lobby.start()
	local model = Kit.build("Lobby", Layout)
	model:TranslateBy(Config.Origin)
	model.Parent = workspace
	local panels = {}
	for tag, list in { LobbySpawn = spawns, Checkpoint = checkpoints, RankingBoard = panels } do
		for _, part in CollectionService:GetTagged(tag) do
			table.insert(list, part)
		end
	end
	for _, part in CollectionService:GetTagged("Station") do
		if part:GetAttribute("Station") == "Practice" then
			practice = part
		end
	end
	Stats.start()
	Inventory.start()
	Boards.start(panels)
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				check(player)
			end
			task.wait(TICK)
		end
	end)
end

return Lobby
