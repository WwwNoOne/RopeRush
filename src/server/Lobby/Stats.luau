-- Totales de cada jugador para las tablas. Se acumulan aquí y se suman al almacén cada
-- cierto tiempo: así no hace falta leer nada al entrar y no se pisan dos servidores.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Lobby)
-- Las pruebas de Studio no deben tocar la clasificación real.
local PREFIX = RunService:IsStudio() and "Prueba_" or ""

local Stats = {}
local stores = {}
local pending = {} -- estadística -> { [userId] = cantidad por guardar }
local saving = 0

for _, board in Config.Boards do
	pending[board.Stat] = {}
end

local function store(stat)
	if not stores[stat] then
		-- Falla si el lugar no está publicado: las tablas se quedan vacías.
		stores[stat] = DataStoreService:GetOrderedDataStore(PREFIX .. "Ranking_" .. stat)
	end
	return stores[stat]
end

function Stats.add(player, stat, amount)
	local list = pending[stat]
	list[player.UserId] = (list[player.UserId] or 0) + amount
end

-- Solo cuentan las eliminaciones a rivales dentro de la ronda.
function Stats.kill(player, humanoid)
	local victim = Players:GetPlayerFromCharacter(humanoid.Parent)
	if
		player
		and victim
		and not player.Neutral
		and not victim.Neutral
		and player.Team ~= victim.Team
	then
		Stats.add(player, "Kills", 1)
	end
end

local function save(stat, userId)
	local amount = pending[stat][userId]
	if not amount then
		return
	end
	pending[stat][userId] = nil
	saving += 1
	local ok, message = pcall(function()
		-- La clave lleva el UserId para poder borrar los datos de quien lo pida.
		store(stat):IncrementAsync("User_" .. userId, amount)
	end)
	saving -= 1
	if not ok then
		pending[stat][userId] = (pending[stat][userId] or 0) + amount
		warn(`No se guardó {stat} de {userId}: {message}`)
	end
end

function Stats.flush()
	for stat, list in pending do
		-- Copia: guardar cambia la lista mientras se recorre.
		for userId in table.clone(list) do
			save(stat, userId)
		end
	end
end

-- Los mejores, de mayor a menor, o nil si no se pudo leer.
function Stats.top(stat)
	local ok, result = pcall(function()
		return store(stat):GetSortedAsync(false, Config.BoardRows, 1):GetCurrentPage()
	end)
	if not ok then
		return nil
	end
	local list = {}
	for _, entry in result do
		table.insert(list, { Id = tonumber(entry.key:match("%-?%d+$")), Value = entry.value })
	end
	return list
end

function Stats.start()
	Players.PlayerRemoving:Connect(function(player)
		for stat in pending do
			task.spawn(save, stat, player.UserId)
		end
	end)
	game:BindToClose(function()
		Stats.flush()
		local limit = os.clock() + 20
		while saving > 0 and os.clock() < limit do
			task.wait(0.1)
		end
	end)
end

return Stats
