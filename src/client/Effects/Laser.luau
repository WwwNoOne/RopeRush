-- Láser de puntería de los demás jugadores. El propio ya lo dibuja la guía del arma.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)
local WeaponModel = require(game.ReplicatedStorage.Shared.WeaponModel)
local WIDTH = 0.12

local function createLine()
	local line = Instance.new("Part")
	line.Name = "Laser"
	line.Anchored = true
	line.CanCollide = false
	line.CanQuery = false
	line.CanTouch = false
	line.CastShadow = false
	line.Material = Enum.Material.Neon
	line.Color = Color3.fromRGB(255, 60, 50)
	line.Transparency = 0.25
	return line
end

return function()
	local lines = {} -- jugador -> pieza y dirección suavizada
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true

	local function draw(player, dt)
		local character = player.Character
		local aim = character and character:GetAttribute("WeaponAim")
		local head = character and character:FindFirstChild("Head")
		local weapon = character and Config.Weapons[character:GetAttribute("WeaponId")]
		local item = lines[player]
		if not aim or aim.Magnitude < 0.9 or not head or not weapon then
			if item then
				item.line:Destroy()
				lines[player] = nil
			end
			return
		end
		if not item then
			item = { line = createLine(), aim = aim }
			lines[player] = item
		end
		-- La dirección llega 20 veces por segundo.
		local blended = item.aim:Lerp(aim, 1 - math.exp(-dt * 25))
		item.aim = blended.Magnitude > 0.1 and blended.Unit or aim
		params.FilterDescendantsInstances = { character }
		local ray = item.aim * weapon.Range
		local hit = workspace:Raycast(head.Position, ray, params)
		local finish = hit and hit.Position or head.Position + ray
		local muzzle = WeaponModel.muzzle(character)
		local start = muzzle and muzzle.Position or head.Position
		local length = math.max(0.1, (finish - start).Magnitude)
		item.line.Size = Vector3.new(WIDTH, WIDTH, length)
		item.line.CFrame = CFrame.lookAt(start, finish) * CFrame.new(0, 0, -length / 2)
		item.line.Parent = workspace
	end

	RunService.RenderStepped:Connect(function(dt)
		for _, player in Players:GetPlayers() do
			if player ~= Players.LocalPlayer then
				draw(player, dt)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		if lines[player] then
			lines[player].line:Destroy()
			lines[player] = nil
		end
	end)
end
