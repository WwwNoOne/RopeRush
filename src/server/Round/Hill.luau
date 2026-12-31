-- Colina: quién la ocupa y cuántos puntos da. RoundService llama a `step` en cada paso.
local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage.Shared.Config.Round)
local Stats = require(script.Parent.Parent.Lobby.Stats)
local Arena = require(script.Parent.Arena)

local Hill = {}
local held = {} -- clave del equipo -> segundos de control aún sin convertir en punto

-- El volumen es un cilindro tumbado: su eje X es la altura.
local function inside(zone, position)
	local offset = zone.CFrame:PointToObjectSpace(position)
	return math.abs(offset.X) <= zone.Size.X / 2
		and Vector2.new(offset.Y, offset.Z).Magnitude <= zone.Size.Z / 2
end

local function occupied(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		return false
	end
	for _, zone in Arena.tagged("HillZone") do
		if inside(zone, root.Position) then
			return true
		end
	end
	return false
end

-- "" si está libre, la clave del equipo que la controla o "Contested".
local function controller(teams)
	local owner = ""
	for _, player in Players:GetPlayers() do
		for key, team in teams do
			if player.Team == team and owner ~= key and occupied(player) then
				if owner ~= "" then
					return "Contested"
				end
				owner = key
			end
		end
	end
	return owner
end

function Hill.reset(state)
	table.clear(held)
	state:SetAttribute("Hill", "")
	for _, key in Config.Order do
		state:SetAttribute(key, 0)
	end
end

-- Devuelve true cuando el equipo que controla llega a la meta.
function Hill.step(state, teams, elapsed)
	local owner = controller(teams)
	state:SetAttribute("Hill", owner)
	if not teams[owner] then
		return false
	end
	held[owner] = (held[owner] or 0) + elapsed
	local points = math.floor(held[owner] / Config.PointTime)
	if points > 0 then
		held[owner] -= points * Config.PointTime
		state:SetAttribute(owner, math.min(state:GetAttribute(owner) + points, Config.Goal))
		for _, player in teams[owner]:GetPlayers() do
			if occupied(player) then
				Stats.add(player, "Points", points)
			end
		end
	end
	return state:GetAttribute(owner) >= Config.Goal
end

return Hill
