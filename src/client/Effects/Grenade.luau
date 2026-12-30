-- La granada parpadea cada vez más deprisa hasta explotar. Solo cambia su aspecto local.
local RunService = game:GetService("RunService")
local calm = Color3.fromRGB(74, 112, 66)
local alert = Color3.fromRGB(255, 70, 50)

return function()
	local folder = workspace:WaitForChild("Projectiles")
	RunService.RenderStepped:Connect(function()
		for _, item in folder:GetChildren() do
			local explodeAt = item:GetAttribute("ExplodeAt")
			if explodeAt then
				local left = math.max(0, explodeAt - time())
				local lit = left < 0.25 or math.sin(28 / (left + 0.35)) > 0.35
				item.Color = lit and alert or calm
				item.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
			end
		end
	end)
end
