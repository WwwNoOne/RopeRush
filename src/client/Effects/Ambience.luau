-- Ambiente propio de cada mapa. Solo cambia la iluminación de quien está dentro.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Config = require(game.ReplicatedStorage.Shared.Config.Maps)
local fade = TweenInfo.new(0.8)

return function()
	local state = game.ReplicatedStorage:WaitForChild("RoundState")
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	local base = {
		Ambient = Lighting.Ambient,
		ClockTime = Lighting.ClockTime,
		Color = air and air.Color,
		Decay = air and air.Decay,
		Density = air and air.Density,
	}
	local lights = {}
	for _, entry in Config.List do
		lights[entry.Id] = entry.Light
	end
	local shown = base
	while true do
		local camera = workspace.CurrentCamera
		local inside = camera and (camera.CFrame.Position - Config.Origin).Magnitude < Config.Reach
		local light = inside and lights[state:GetAttribute("MapId")] or base
		if light ~= shown then
			shown = light
			TweenService:Create(Lighting, fade, {
				Ambient = light.Ambient,
				OutdoorAmbient = light.Ambient,
				ClockTime = light.ClockTime,
			}):Play()
			if air then
				TweenService:Create(air, fade, {
					Color = light.Color,
					Decay = light.Decay,
					Density = light.Density,
				}):Play()
			end
		end
		task.wait(0.4)
	end
end
