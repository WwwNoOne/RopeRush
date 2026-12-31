-- Marcador, tiempo y avisos de la ronda. Solo lee lo que publica el servidor.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Round)
local Theme = require(script.Parent.Theme)
local Liquid = require(script.Parent.Liquid)
local white = Theme.White
local gold = Theme.Gold
local TANK = Vector2.new(250, 54)
local TIMER = Vector2.new(142, 62)
local OVERLAP = 12 -- El reloj pisa el borde de los dos depósitos.
local WIDTH = TANK.X * 2 + TIMER.X - OVERLAP * 2

local function clock(seconds)
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- Depósito de un equipo: se llena hacia el reloj a medida que suma puntos.
local function createTank(bar, key, team, right)
	local card, stroke = Theme.card("Frame", bar, TANK.Y / 2, {
		Name = key,
		AnchorPoint = Vector2.new(right and 1 or 0, 0.5),
		Position = UDim2.fromScale(right and 1 or 0, 0.5),
		Size = UDim2.fromOffset(TANK.X, TANK.Y),
		BackgroundColor3 = team.Color:Lerp(Theme.Ink, 0.75),
	})
	local liquid = Liquid.new(card, {
		Width = TANK.X,
		Height = TANK.Y,
		Radius = TANK.Y / 2,
		Color = team.Color,
		Mirror = right,
	})
	local name = Theme.text(card, 22, {
		Name = "Team",
		Position = UDim2.fromOffset(right and 118 or 22, 0),
		Size = UDim2.new(0, 110, 1, 0),
		Text = team.Name:upper(),
		TextColor3 = white,
		TextXAlignment = right and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left,
		ZIndex = 2,
	})
	Theme.outline(name)
	local points = Theme.text(card, 36, {
		Name = "Points",
		Position = UDim2.fromOffset(right and 22 or TANK.X - 112, 0),
		Size = UDim2.new(0, 90, 1, 0),
		TextColor3 = white,
		TextXAlignment = right and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right,
		ZIndex = 2,
	})
	Theme.outline(points, 3)
	return { stroke = stroke, liquid = liquid, points = points }
end

return function(gui, menu)
	local player = Players.LocalPlayer
	local state = game.ReplicatedStorage:WaitForChild("RoundState")
	local bar = Theme.make("Frame", gui, {
		Name = "Round",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.fromOffset(WIDTH, TIMER.Y),
		BackgroundTransparency = 1,
	})
	local barScale = Theme.fit(bar, gui, 1200, 620)
	local tanks = {
		Blue = createTank(bar, "Blue", Config.Teams.Blue, false),
		Red = createTank(bar, "Red", Config.Teams.Red, true),
	}
	local timer = Theme.card("TextLabel", bar, 18, {
		Name = "Time",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(TIMER.X, TIMER.Y),
		Font = Theme.Font,
		TextSize = 34,
		ZIndex = 3,
	})

	-- Aviso en una píldora que se ajusta al texto.
	local hint = Theme.card("TextLabel", gui, 16, {
		Name = "RoundHint",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		Font = Theme.Font,
		TextSize = 18,
	})
	Theme.make("UIPadding", hint, {
		PaddingLeft = UDim.new(0, 18),
		PaddingRight = UDim.new(0, 18),
	})
	Theme.fit(hint, gui, 1000, 560)
	local title = Theme.text(gui, 52, {
		Name = "RoundTitle",
		Position = UDim2.fromScale(0, 0.22),
		Size = UDim2.new(1, 0, 0, 70),
	})
	Theme.outline(title, 4)
	local wasActive = false

	local function result()
		local winner = state:GetAttribute("Winner")
		local team = Config.Teams[winner]
		if not team then
			return "Empate", white
		end
		return `¡Gana el equipo {team.Name}!`, team.Color
	end

	-- Estado de la colina visto desde el equipo del jugador.
	local function hill()
		local owner = state:GetAttribute("Hill")
		if owner == "Contested" then
			return "Colina en disputa: nadie suma", gold
		end
		local team = Config.Teams[owner]
		if not team then
			return `Toma la colina. Gana quien llegue a {Config.Goal}`, Theme.Cream
		elseif player.Team and player.Team.Name == team.Name then
			return "Tu equipo controla la colina", team.Color
		end
		return `El equipo {team.Name} controla la colina`, team.Color
	end

	RunService.RenderStepped:Connect(function(dt)
		local phase = state:GetAttribute("Phase")
		local now = workspace:GetServerTimeNow()
		local left = math.max(0, math.ceil((state:GetAttribute("EndsAt") or now) - now))
		local joined = player:GetAttribute("Joined")
		local active = phase == "Playing" or phase == "Results"
		bar.Visible = active
		if active then
			timer.Text = phase == "Playing" and clock(left) or "Fin"
			timer.TextColor3 = phase == "Playing" and left <= 30 and Theme.Coral or Theme.Ink
			for key, tank in tanks do
				local points = state:GetAttribute(key) or 0
				local mine = player.Team ~= nil and player.Team.Name == Config.Teams[key].Name
				tank.points.Text = tostring(points)
				tank.stroke.Color = mine and white or Theme.Ink
				tank.stroke.Thickness = mine and 4 or 3
				if not wasActive then
					tank.liquid:snap(points / Config.Goal)
				end
				-- El equipo que controla la colina agita su depósito.
				local owner = state:GetAttribute("Hill") == key
				tank.liquid:step(dt, points / Config.Goal, owner and 0.7 or 0)
			end
		end
		wasActive = active

		local respawnAt = player:GetAttribute("RespawnAt")
		local message, messageColor = "", Theme.Cream
		local big, color = "", white
		if phase == "Results" and joined then
			big, color = result()
		elseif respawnAt then
			big = `Reapareces en {math.max(0, math.ceil(respawnAt - now))}`
		elseif phase == "Countdown" and joined then
			big = `La ronda empieza en {left}`
		end
		if not joined then
			message = active and "Ronda en curso. Pisa JUGAR para entrar"
				or "Pisa JUGAR para entrar en la partida"
		elseif phase == "Waiting" then
			local queued, needed = state:GetAttribute("Queued"), state:GetAttribute("Needed")
			message = `Esperando jugadores ({queued}/{needed})`
		elseif phase == "Playing" then
			message, messageColor = hill()
		elseif phase == "Countdown" then
			message = `Mapa: {state:GetAttribute("Map")}`
		end
		hint.Position = UDim2.new(0.5, 0, 0, active and 24 + TIMER.Y * barScale.Scale or 16)
		hint.Visible = message ~= "" and not menu.isOpen()
		hint.Text = message
		hint.BackgroundColor3 = messageColor
		title.Text = big
		title.TextColor3 = color
	end)
end
