-- Contorno del color del equipo en los demás jugadores. No se ve a través de paredes.
local Players = game:GetService("Players")
local Config = require(game.ReplicatedStorage.Shared.Config.Round)

local function colorOf(player)
	for _, team in Config.Teams do
		if player.Team and player.Team.Name == team.Name then
			return team.Color
		end
	end
	return nil
end

local function refresh(player)
	local character = player.Character
	if not character then
		return
	end
	local outline = character:FindFirstChild("TeamOutline")
	local color = colorOf(player)
	if not color then
		if outline then
			outline:Destroy()
		end
		return
	end
	if not outline then
		outline = Instance.new("Highlight")
		outline.Name = "TeamOutline"
		outline.FillTransparency = 1
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.Parent = character
	end
	outline.OutlineColor = color
end

return function()
	local function watch(player)
		if player == Players.LocalPlayer then
			return
		end
		player:GetPropertyChangedSignal("Team"):Connect(function()
			refresh(player)
		end)
		player.CharacterAdded:Connect(function()
			refresh(player)
		end)
		refresh(player)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end
