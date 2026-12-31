-- Marcador, tiempo y avisos de la ronda. Solo lee lo que publica el servidor.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Round)
local ink = Color3.fromRGB(18, 31, 54)
local white = Color3.new(1, 1, 1)
local gold = Color3.fromRGB(255, 185, 69)
local dim = Color3.fromRGB(205, 212, 226)

local function text(parent, name, size, textSize)
	local item = Instance.new("TextLabel")
	item.Name = name
	item.Size = size
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.GothamBold
	item.TextSize = textSize
	item.TextColor3 = white
	item.Text = ""
	item.Parent = parent
	return item
end

local function outlined(item)
	local stroke = Instance.new("UIStroke")
	stroke.Color = ink
	stroke.Thickness = 2
	stroke.Parent = item
	return item
end

local function clock(seconds)
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return function(gui)
	local player = Players.LocalPlayer
	local state = game.ReplicatedStorage:WaitForChild("RoundState")
	local bar = Instance.new("Frame")
	bar.Name = "Round"
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.5, 0, 0, 10)
	bar.Size = UDim2.fromOffset(276, 42)
	bar.BackgroundTransparency = 1
	bar.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = bar

	local function box(name, order, color)
		local item = text(bar, name, UDim2.fromOffset(88, 42), 20)
		item.LayoutOrder = order
		item.BackgroundTransparency = 0.15
		item.BackgroundColor3 = color
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = item
		local stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = white
		stroke.Thickness = 2
		stroke.Enabled = false
		stroke.Parent = item
		return item, stroke
	end
	-- Barra al pie del marcador: cuánto falta para la meta.
	local function progress(item)
		local track = Instance.new("Frame")
		track.Name = "Progress"
		track.Position = UDim2.new(0, 8, 1, -9)
		track.Size = UDim2.new(1, -16, 0, 4)
		track.BackgroundColor3 = ink
		track.BackgroundTransparency = 0.5
		track.BorderSizePixel = 0
		track.Parent = item
		local fill = Instance.new("Frame")
		fill.BackgroundColor3 = white
		fill.BorderSizePixel = 0
		fill.Parent = track
		return fill
	end
	local scores, own, fills = {}, {}, {}
	scores.Blue, own.Blue = box("Blue", 1, Config.Teams.Blue.Color)
	local timer = box("Time", 2, ink)
	scores.Red, own.Red = box("Red", 3, Config.Teams.Red.Color)
	for key, label in scores do
		fills[key] = progress(label)
	end

	local hint = outlined(text(gui, "RoundHint", UDim2.new(1, 0, 0, 24), 17))
	hint.Position = UDim2.fromOffset(0, 58)
	local title = outlined(text(gui, "RoundTitle", UDim2.new(1, 0, 0, 60), 40))
	title.Position = UDim2.fromScale(0, 0.22)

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
			return `Toma la colina. Gana quien llegue a {Config.Goal}`, dim
		elseif player.Team and player.Team.Name == team.Name then
			return "Tu equipo controla la colina", team.Color
		end
		return `El equipo {team.Name} controla la colina`, team.Color
	end

	RunService.RenderStepped:Connect(function()
		local phase = state:GetAttribute("Phase")
		local now = workspace:GetServerTimeNow()
		local left = math.max(0, math.ceil((state:GetAttribute("EndsAt") or now) - now))
		local joined = player:GetAttribute("Joined")
		local active = phase == "Playing" or phase == "Results"
		bar.Visible = active
		if active then
			timer.Text = phase == "Playing" and clock(left) or "Fin"
			timer.TextColor3 = phase == "Playing" and left <= 30 and gold or white
			for key, label in scores do
				local points = state:GetAttribute(key) or 0
				label.Text = tostring(points)
				fills[key].Size = UDim2.fromScale(points / Config.Goal, 1)
				own[key].Enabled = player.Team ~= nil and player.Team.Name == Config.Teams[key].Name
			end
		end

		local respawnAt = player:GetAttribute("RespawnAt")
		local message, messageColor = "", white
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
		hint.Position = UDim2.fromOffset(0, active and 58 or 14)
		hint.Text = message
		hint.TextColor3 = messageColor
		title.Text = big
		title.TextColor3 = color
	end)
end
