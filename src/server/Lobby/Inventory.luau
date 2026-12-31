-- Arma equipada por cada jugador. El cliente solo pide una clave: el servidor la valida,
-- la publica en el atributo `Equipped` del jugador y la guarda al salir.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Combat = require(game.ReplicatedStorage.Shared.Config.Combat)
local Starter = require(game.ReplicatedStorage.Shared.Config.Inventory).Starter
local Arsenal = require(game.ReplicatedStorage.Shared.Arsenal)
-- Las pruebas de Studio no deben tocar los datos reales.
local STORE = (RunService:IsStudio() and "Prueba_" or "") .. "Inventory"

local Inventory = {}
local changed = {} -- jugador -> true si eligió algo que falta guardar
local saving = 0

-- Un arma que ya no se tiene no vale, aunque esté guardada.
local function valid(player, id)
	return type(id) == "string"
		and table.find(Combat.Loadout, id) ~= nil
		and Arsenal.owned(player, id)
end

local function key(player)
	-- La clave lleva el UserId para poder borrar los datos de quien lo pida.
	return "User_" .. player.UserId
end

function Inventory.equipped(player)
	return player:GetAttribute("Equipped") or Starter[1]
end

-- Cambia el arma en la mano sin esperar a la siguiente aparición.
local function apply(player)
	local character = player.Character
	local current = character and character:GetAttribute("WeaponId")
	if not current then
		return -- Aún no ha aparecido: WeaponService leerá la elección.
	end
	local id, old = Inventory.equipped(player), Arsenal.base(character)
	character:SetAttribute("WeaponBase", id)
	if current == old and current ~= id then
		character:SetAttribute("WeaponId", id)
		character:SetAttribute(
			"WeaponNextFire",
			math.max(character:GetAttribute("WeaponNextFire") or 0, time() + Combat.SwitchDelay)
		)
	end
end

local function load(player)
	local ok, data = pcall(function()
		return DataStoreService:GetDataStore(STORE):GetAsync(key(player))
	end)
	if not ok then
		warn(`No se leyó el inventario de {player.UserId}: {data}`)
	end
	-- Si ya eligió mientras cargaba, vale lo último que pidió.
	if changed[player] or not player.Parent then
		return
	end
	local id = ok and type(data) == "table" and data.Equipped
	player:SetAttribute("Equipped", valid(player, id) and id or Starter[1])
	-- Durante una ronda no se cambia: valdrá en la siguiente aparición.
	if player.Team == nil then
		apply(player)
	end
end

local function save(player)
	if not changed[player] then
		return
	end
	changed[player] = nil
	saving += 1
	local ok, message = pcall(function()
		DataStoreService:GetDataStore(STORE)
			:SetAsync(key(player), { Equipped = Inventory.equipped(player) }, { player.UserId })
	end)
	saving -= 1
	if not ok then
		warn(`No se guardó el inventario de {player.UserId}: {message}`)
	end
end

function Inventory.start()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "EquipWeapon"
	remote.OnServerEvent:Connect(function(player, id)
		if not valid(player, id) or player.Team ~= nil or id == player:GetAttribute("Equipped") then
			return
		end
		changed[player] = true
		player:SetAttribute("Equipped", id)
		apply(player)
	end)
	remote.Parent = game.ReplicatedStorage
	Players.PlayerAdded:Connect(load)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
	Players.PlayerRemoving:Connect(save)
	game:BindToClose(function()
		for player in table.clone(changed) do
			task.spawn(save, player)
		end
		local limit = os.clock() + 20
		while saving > 0 and os.clock() < limit do
			task.wait(0.1)
		end
	end)
end

return Inventory
