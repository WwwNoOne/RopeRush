-- Marcador, tiempo y avisos de la ronda. Solo lee lo que publica el servidor.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Round)
local ink = Color3.fromRGB(18, 31, 54)
local white = Color3.new(1, 1, 1)
local gold = Color3.fromRGB(255, 185, 69)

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
	local scores, own = {}, {}
	scores.Blue, own.Blue = box("Blue", 1, Config.Teams.Blue.Color)
	local timer = box("Time", 2, ink)
	scores.Red, own.Red = box("Red", 3, Config.Teams.Red.Color)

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
				label.Text = tostring(math.floor(state:GetAttribute(key) or 0))
				own[key].Enabled = player.Team ~= nil and player.Team.Name == Config.Teams[key].Name
			end
		end

		local respawnAt = player:GetAttribute("RespawnAt")
		local message, big, color = "", "", white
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
		end
		hint.Position = UDim2.fromOffset(0, active and 58 or 14)
		hint.Text = message
		title.Text = big
		title.TextColor3 = color
	end)
end
