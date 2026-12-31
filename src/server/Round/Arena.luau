-- Mapa de la ronda: lo construye, lo cambia y busca sus piezas por etiqueta.
-- El greybox usa las mismas etiquetas, así que solo cuenta lo que hay dentro del mapa actual.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Maps)
local Maps = script.Parent.Parent.Maps
local Kit = require(Maps.Kit)

local Arena = {}
local current
local found = {} -- etiqueta -> piezas del mapa actual
local queue = {} -- mapas que faltan por salir en esta vuelta
local last

-- Baraja todos los mapas y no repite hasta que han salido. Tampoco entre dos vueltas.
local function draw()
	if #queue == 0 then
		queue = table.clone(Config.List)
		Random.new():Shuffle(queue)
		if queue[#queue].Id == last then
			table.insert(queue, 1, table.remove(queue))
		end
	end
	return table.remove(queue)
end

local function pick(wanted)
	for _, entry in Config.List do
		if entry.Id == wanted then
			return entry
		end
	end
	return draw()
end

-- `wanted` fuerza un mapa concreto en las pruebas.
function Arena.load(wanted)
	local entry = pick(wanted)
	last = entry.Id
	if current then
		current:Destroy()
	end
	current = Kit.build(entry.Id, require(Maps[entry.Id]))
	current:TranslateBy(Config.Origin)
	table.clear(found)
	current.Parent = workspace
	return entry
end

function Arena.tagged(tag)
	if not current then
		return {}
	end
	if not found[tag] then
		found[tag] = {}
		for _, part in CollectionService:GetTagged(tag) do
			if part:IsDescendantOf(current) then
				table.insert(found[tag], part)
			end
		end
	end
	return found[tag]
end

-- Líquidos y vacío. No hay límite por debajo: se puede caer muy deprisa.
local function hurt(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return
	end
	local worst = 0
	for _, part in Arena.tagged("Hazard") do
		local offset = part.CFrame:PointToObjectSpace(root.Position)
		if
			offset.Y - 3 < part.Size.Y / 2
			and math.abs(offset.X) <= part.Size.X / 2
			and math.abs(offset.Z) <= part.Size.Z / 2
		then
			worst = math.max(worst, part:GetAttribute("Damage"))
		end
	end
	if worst > 0 then
		humanoid:TakeDamage(worst * Config.HazardTick)
	end
end

function Arena.start()
	local elapsed = 0
	RunService.PostSimulation:Connect(function(dt)
		elapsed += dt
		if elapsed >= Config.HazardTick then
			elapsed %= Config.HazardTick
			for _, player in Players:GetPlayers() do
				hurt(player)
			end
		end
	end)
end

return Arena
