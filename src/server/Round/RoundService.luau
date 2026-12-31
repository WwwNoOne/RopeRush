-- Equipos, fases de la ronda y reaparición. El servidor publica el estado en los
-- atributos de ReplicatedStorage.RoundState, así quien entra tarde también lo recibe.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")
local Config = require(game.ReplicatedStorage.Shared.Config.Round)
local Destruction = require(script.Parent.Parent.Destruction.Destruction)
local Zones = require(script.Parent.Parent.Weapons.Zones)
local Lobby = require(script.Parent.Parent.Lobby.Lobby)
local Stats = require(script.Parent.Parent.Lobby.Stats)
local Arena = require(script.Parent.Arena)
local Hill = require(script.Parent.Hill)
local Pickups = require(script.Parent.Pickups)
local TICK = 0.2
local PAD_HEIGHT = 9 -- Altura sobre la plataforma en la que cuenta como pisada.

local state = Instance.new("Folder")
state.Name = "RoundState"
local teams = {} -- clave del mapa -> Team
local spawns = {} -- clave del mapa -> puntos de aparición
local turn = {} -- clave del mapa -> último punto usado
local loading = {} -- jugador -> aparición en curso
local again = {} -- jugador -> pidió otra aparición mientras cargaba
local deadSince = {}
local mapReady = false -- El mapa cargado aún no se ha jugado.
local needed = RunService:IsStudio() and Config.StudioMinPlayers or Config.MinPlayers

local function setPhase(phase, duration)
	state:SetAttribute("EndsAt", workspace:GetServerTimeNow() + (duration or 0))
	state:SetAttribute("Phase", phase)
end

local function remaining()
	return state:GetAttribute("EndsAt") - workspace:GetServerTimeNow()
end

local function queue()
	local list = {}
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("Joined") then
			table.insert(list, player)
		end
	end
	return list
end

----------------------------------------------------------------------
-- Aparición
----------------------------------------------------------------------
local function pickSpawn(player)
	for key, team in teams do
		if player.Team == team and #spawns[key] > 0 then
			turn[key] = (turn[key] or 0) % #spawns[key] + 1
			return spawns[key][turn[key]]
		end
	end
	return Lobby.spawn()
end

local function spawnPlayer(player)
	if loading[player] then
		again[player] = true
		return
	end
	loading[player] = true
	repeat
		again[player] = nil
		player.RespawnLocation = pickSpawn(player)
		local ok, message = pcall(player.LoadCharacterAsync, player)
		if not ok and player.Parent then
			warn(`No se pudo cargar a {player.Name}: {message}`)
			task.wait(1)
		end
	until not again[player] or not player.Parent
	loading[player] = nil
	deadSince[player] = nil
	if player.Parent then
		player:SetAttribute("RespawnAt", nil)
	end
end

local function alive(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil
		and humanoid.Health > 0
		and character:FindFirstChild("HumanoidRootPart") ~= nil
end

-- Cubre la primera aparición, las muertes y las caídas al vacío.
local function reviveAll()
	for _, player in Players:GetPlayers() do
		local died = deadSince[player]
		if loading[player] then
			continue
		elseif not player.Character or (died and os.clock() - died >= Config.RespawnTime) then
			task.spawn(spawnPlayer, player)
		elseif alive(player) then
			deadSince[player] = nil
		elseif not died then
			deadSince[player] = os.clock()
			player:SetAttribute("RespawnAt", workspace:GetServerTimeNow() + Config.RespawnTime)
		end
	end
end

----------------------------------------------------------------------
-- Equipos
----------------------------------------------------------------------
local function setTeam(player, team)
	player.Team = team
	player.Neutral = team == nil
end

local function smallest()
	local blue, red = teams.Blue, teams.Red
	local difference = #blue:GetPlayers() - #red:GetPlayers()
	if difference == 0 then
		return math.random() < 0.5 and blue or red
	end
	return difference < 0 and blue or red
end

-- Los grupos de amigos van juntos salvo que ocupen más de la mitad de la partida.
local function assign(list)
	local groups, order = {}, {}
	for _, player in list do
		setTeam(player, nil)
		local party = player.PartyId
		local key = party ~= "" and party or player
		if not groups[key] then
			groups[key] = {}
			table.insert(order, groups[key])
		end
		table.insert(groups[key], player)
	end
	table.sort(order, function(a, b)
		return #a > #b
	end)
	for _, group in order do
		local together = #group <= math.ceil(#list / 2)
		local team = smallest()
		for _, player in group do
			setTeam(player, together and team or smallest())
		end
	end
end

----------------------------------------------------------------------
-- Plataforma de entrada
----------------------------------------------------------------------
local function standing(player, pad)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	local offset = pad.CFrame:PointToObjectSpace(root.Position)
	return math.abs(offset.X) <= pad.Size.X / 2
		and math.abs(offset.Z) <= pad.Size.Z / 2
		and offset.Y > 0
		and offset.Y < PAD_HEIGHT
end

local function checkPads()
	for _, pad in CollectionService:GetTagged("JoinPad") do
		for _, player in Players:GetPlayers() do
			if player:GetAttribute("Joined") or not alive(player) or not standing(player, pad) then
				continue
			end
			player:SetAttribute("Joined", true)
			if state:GetAttribute("Phase") == "Playing" then
				setTeam(player, smallest())
				task.spawn(spawnPlayer, player)
			end
		end
	end
end

----------------------------------------------------------------------
-- Ronda
----------------------------------------------------------------------
local function cleanMap()
	workspace.Projectiles:ClearAllChildren()
	Zones.clear()
	Destruction.reset()
end

-- El mapa anterior se destruye con sus restos, así que antes hay que limpiarlo.
local function loadMap()
	cleanMap()
	local entry = Arena.load(RunService:IsStudio() and state:GetAttribute("NextMap"))
	for _, key in Config.Order do
		spawns[key] = {}
	end
	for _, point in Arena.tagged("TeamSpawn") do
		local key = point:GetAttribute("Team")
		point.TeamColor = teams[key].TeamColor
		table.insert(spawns[key], point)
	end
	state:SetAttribute("MapId", entry.Id)
	state:SetAttribute("Map", entry.Name)
	mapReady = true
end

local function begin()
	mapReady = false
	state:SetAttribute("Winner", "")
	Hill.reset(state)
	cleanMap()
	local list = queue()
	assign(list)
	setPhase("Playing", Config.Duration)
	Pickups.start()
	for _, player in list do
		task.spawn(spawnPlayer, player)
	end
end

-- Gana quien tenga más puntos, o quien quede si el rival abandona.
local function finish(survivor)
	local blue, red = state:GetAttribute("Blue"), state:GetAttribute("Red")
	local winner = survivor or (blue > red and "Blue") or (red > blue and "Red") or "Draw"
	state:SetAttribute("Winner", winner)
	state:SetAttribute("Hill", "")
	for _, player in teams[winner] and teams[winner]:GetPlayers() or {} do
		Stats.add(player, "Wins", 1)
	end
	Pickups.stop()
	setPhase("Results", Config.Results)
end

local function play()
	local versus = false
	local elapsed = 0
	while remaining() > 0 do
		local blue, red = #teams.Blue:GetPlayers(), #teams.Red:GetPlayers()
		if blue + red == 0 then
			return nil
		end
		versus = versus or (blue > 0 and red > 0)
		if versus and (blue == 0 or red == 0) then
			return blue > 0 and "Blue" or "Red"
		end
		if Hill.step(state, teams, elapsed) then
			return nil
		end
		elapsed = task.wait(TICK)
	end
	return nil
end

local function waitWhile(condition)
	while remaining() > 0 and condition() do
		task.wait(TICK)
	end
end

local function ready()
	local count = #queue()
	state:SetAttribute("Queued", count)
	return count >= needed
end

local function run()
	while true do
		setPhase("Waiting")
		while not ready() do
			task.wait(TICK)
		end
		-- Se carga al empezar la cuenta atrás para que llegue a los clientes a tiempo.
		if not mapReady then
			loadMap()
		end
		setPhase("Countdown", Config.Countdown)
		waitWhile(ready)
		if not ready() then
			continue
		end
		begin()
		finish(play())
		waitWhile(function()
			return true
		end)
		for _, player in queue() do
			setTeam(player, nil)
			task.spawn(spawnPlayer, player)
		end
		cleanMap()
	end
end

return function()
	for _, key in Config.Order do
		local team = Instance.new("Team")
		team.Name = Config.Teams[key].Name
		team.TeamColor = BrickColor.new(Config.Teams[key].Color)
		team.AutoAssignable = false
		team.Parent = Teams
		teams[key] = team
		spawns[key] = {}
	end
	Lobby.start()
	Arena.start()
	state:SetAttribute("Needed", needed)
	state:SetAttribute("Queued", 0)
	state:SetAttribute("Winner", "")
	Hill.reset(state)
	setPhase("Waiting")
	state.Parent = game.ReplicatedStorage
	Players.PlayerRemoving:Connect(function(player)
		deadSince[player], again[player] = nil, nil
	end)
	task.spawn(run)
	task.spawn(function()
		while true do
			reviveAll()
			checkPads()
			task.wait(TICK)
		end
	end)
end
