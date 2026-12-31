-- Círculos de los puestos: se encienden al entrar y publican en el jugador el atributo
-- `Station` con la clave del puesto. Los menús solo tienen que escuchar ese atributo.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HEIGHT = 9 -- Altura sobre el círculo en la que cuenta como dentro.
local fade = TweenInfo.new(0.2)

return function()
	local player = Players.LocalPlayer
	local current
	local function standing()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then
			return nil
		end
		for _, ring in CollectionService:GetTagged("Station") do
			local offset = root.Position - ring.Position
			local flat = Vector3.new(offset.X, 0, offset.Z).Magnitude
			if flat <= ring.Size.Z / 2 and offset.Y > 0 and offset.Y < HEIGHT then
				return ring
			end
		end
		return nil
	end
	while true do
		local ring = standing()
		if ring ~= current then
			-- Encendido sobresale del centro claro y tiñe todo el círculo.
			for part, height in { [current or false] = 0.45, [ring or false] = 0.9 } do
				if part then
					local alpha = height > 0.5 and 0.55 or 0.25
					local size = Vector3.new(height, part.Size.Y, part.Size.Z)
					TweenService:Create(part, fade, { Transparency = alpha, Size = size }):Play()
				end
			end
			current = ring
			player:SetAttribute("Station", ring and ring:GetAttribute("Station"))
		end
		task.wait(0.1)
	end
end
