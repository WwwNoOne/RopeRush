local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local WeaponPath = require(game.ReplicatedStorage.Shared.WeaponPath)
local WeaponModel = require(game.ReplicatedStorage.Shared.WeaponModel)
local createBar = require(script.Parent.Parent.UI.WeaponBar)
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)
local gold = Color3.fromRGB(255, 185, 69)
local white = Color3.new(1, 1, 1)
local targetColor = Color3.fromRGB(255, 94, 72)

-- Piezas locales reutilizables; no participan en los rayos del arma ni del gancho.
local function visual(name)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Color = gold
	part.Material = Enum.Material.Neon
	return part
end

-- Una línea corta muestra el trayecto confirmado por el servidor a todos los jugadores.
local function showShot(character)
	local endpoint = character:GetAttribute("WeaponImpact")
	local muzzle = WeaponModel.muzzle(character)
	if not endpoint or not muzzle then
		return
	end
	local origin = muzzle.Position
	local distance = (endpoint - origin).Magnitude
	if distance < 0.05 then
		return
	end
	local line = visual("PulseTrace")
	line.Size = Vector3.new(0.06, 0.06, distance)
	line.CFrame = CFrame.lookAt(origin, endpoint) * CFrame.new(0, 0, -distance / 2)
	line.Parent = workspace
	Debris:AddItem(line, Config.Feedback.TraceDuration)
end

-- Dibuja solo hasta el primer impacto. El primer tramo sale del cañón visible.
local function createGuide(gui, crosshair)
	local points, segments = {}, {}
	local folder = Instance.new("Folder")
	folder.Name = "WeaponGuide"
	-- El anillo conserva el tamaño en pantalla incluso en las dianas lejanas.
	local ring = crosshair:Clone()
	ring.Name = "Impact"
	ring.BackgroundTransparency = 1
	ring.Size = UDim2.fromOffset(19, 19)
	ring.Parent = gui
	local outline = ring:FindFirstChildOfClass("UIStroke")
	local used = 0
	return function(camera, head, direction, weapon, params)
		if not head then
			folder.Parent = nil
			ring.Visible = false
			return false
		end
		table.clear(points)
		local hit, endpoint = WeaponPath.cast(head.Position, direction, weapon, params, points)
		local target = hit
			and (
				CollectionService:HasTag(hit.Instance, "WeaponTarget")
				or WeaponPath.enemy(Players.LocalPlayer, hit.Instance, weapon)
			)
		local color = target and targetColor or gold
		local muzzle = WeaponModel.muzzle(head.Parent)
		local origin = muzzle and muzzle.Position or head.Position
		local width = Config.Feedback.GuideWidth
		for i, point in points do
			local segment = segments[i]
			if not segment then
				segment = visual("Guide")
				segment.Transparency = 0.09
				segments[i] = segment
			end
			local distance = (point - origin).Magnitude
			if distance > 0.01 then
				segment.Color = color
				segment.Size = Vector3.new(width, width, distance)
				segment.CFrame = CFrame.lookAt(origin, point) * CFrame.new(0, 0, -distance / 2)
				segment.Parent = folder
			else
				segment.Parent = nil
			end
			origin = point
		end
		for i = #points + 1, used do
			segments[i].Parent = nil
		end
		used = #points
		local screen, visible = camera:WorldToViewportPoint(endpoint)
		ring.Visible = hit ~= nil and visible
		ring.Position = UDim2.fromOffset(screen.X, screen.Y)
		outline.Color = color
		folder.Parent = workspace
		return target
	end
end

local function watchCharacter(character)
	character:GetAttributeChangedSignal("WeaponResolvedAt"):Connect(function()
		showShot(character)
	end)
end

local function watchPlayer(player)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
end

-- Solo se envía la dirección desde la cabeza a la mira, sin la asistencia del gancho.
local function directionAtCenter(camera, head, weapon, params)
	local ray = camera.CFrame.LookVector
	local origin = camera.CFrame.Position
	local length = weapon.Range + (head.Position - origin).Magnitude
	local result = workspace:Raycast(origin, ray * length, params)
	local target = result and result.Position or origin + ray * length
	local offset = target - head.Position
	if offset.Magnitude < 0.01 or offset:Dot(ray) <= 0 then
		return ray
	end
	return offset.Unit
end

-- Indicador pequeño junto a la mira. Ámbar durante la ventana, gris al recargar.
return function(gui, crosshair, context)
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	local direction = context:WaitForChild("WeaponDirection"):WaitForChild("Computed")
	local guide = createGuide(gui, crosshair)
	local updateBar = createBar(gui, context)
	local shownId
	local meter = Instance.new("Frame")
	meter.Name = "AirAim"
	meter.Size = UDim2.fromOffset(54, 4)
	meter.Position = UDim2.new(0.5, 0, 0.5, 16)
	meter.AnchorPoint = Vector2.new(0.5, 0.5)
	meter.BackgroundColor3 = Color3.fromRGB(18, 31, 54)
	meter.BorderSizePixel = 0
	meter.Visible = false
	meter.Parent = gui
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.Parent = meter
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	local character
	local lastZoom = 0
	return function(camera, root, baseColor)
		local weapon = root and Config.Weapons[root.Parent:GetAttribute("WeaponId")]
		local head = root and root.Parent:FindFirstChild("Head")
		if not weapon or not head then
			guide()
			lastZoom = 0
			direction:Fire(Vector3.zero)
			meter.Visible = false
			crosshair.Visible = false
			updateBar(nil)
			return 0
		end
		if character ~= root.Parent then
			character = root.Parent
			params.FilterDescendantsInstances = { character }
			shownId = nil
		end
		-- El modelo cambia con la predicción local, sin esperar al servidor.
		local weaponId = character:GetAttribute("WeaponId")
		updateBar(weaponId)
		if weaponId ~= shownId then
			shownId = weaponId
			WeaponModel.show(character)
		end
		local unit = directionAtCenter(camera, head, weapon, params)
		direction:Fire(unit)
		local now = time()
		local preparing = root.Parent:GetAttribute("WeaponPrepared") ~= nil
		if preparing then
			local onTarget = guide(camera, head, unit, weapon, params)
			lastZoom = onTarget and weapon.TargetZoom or weapon.Zoom
		else
			guide()
			if
				now - (root.Parent:GetAttribute("WeaponShotAt") or -1) >= Config.Feedback.ArmHold
			then
				lastZoom = 0
			end
		end
		local deadline = root.Parent:GetAttribute("AirAimUntil")
		local ready = root.Parent:GetAttribute("AirAimReady") or 0
		local hit = now - (root.Parent:GetAttribute("WeaponHitAt") or -1)
			< Config.Feedback.HitDuration
		crosshair.Visible = true
		-- La mira se apaga durante la recarga.
		local loaded = now >= (root.Parent:GetAttribute("WeaponNextFire") or 0)
		crosshair.BackgroundTransparency = loaded and 0 or 0.65
		crosshair.BackgroundColor3 = hit and Color3.fromRGB(255, 84, 85)
			or preparing and gold
			or baseColor
			or white
		meter.Visible = deadline ~= nil or ready > now
		if meter.Visible then
			local fraction = deadline and (deadline - now) / Config.AirAim.Duration
				or 1 - (ready - now) / Config.AirAim.Cooldown
			fill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
			fill.BackgroundColor3 = deadline and gold or Color3.fromRGB(160, 178, 191)
		end
		return lastZoom
	end
end
