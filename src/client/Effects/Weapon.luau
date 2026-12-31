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

local function streak(origin, endpoint, hit)
	local distance = (endpoint - origin).Magnitude
	if distance < 0.05 then
		return
	end
	local line = visual("ShotTrace")
	line.Size = Vector3.new(0.06, 0.06, distance)
	line.CFrame = CFrame.lookAt(origin, endpoint) * CFrame.new(0, 0, -distance / 2)
	line.Parent = workspace
	Debris:AddItem(line, Config.Feedback.TraceDuration)
	if hit then
		local spark = visual("ShotSpark")
		spark.Shape = Enum.PartType.Ball
		spark.Size = Vector3.one * 0.45
		spark.Position = endpoint
		spark.Parent = workspace
		Debris:AddItem(spark, Config.Feedback.TraceDuration * 1.6)
	end
end

-- Llama continua que llega hasta el primer obstáculo. Se apaga si no llega otro disparo.
local FLAME_SPEED = 70
local flares = setmetatable({}, { __mode = "k" }) -- origen -> último disparo
local function flare(muzzle, direction, distance, weapon)
	local host = if typeof(muzzle) == "Instance" then muzzle else muzzle.body
	local source = host:FindFirstChild("Flare")
	if not source then
		source = Instance.new("Attachment")
		source.Name = "Flare"
		local fire = Instance.new("ParticleEmitter")
		fire.Name = "Fire"
		fire.Enabled = false
		fire.Texture = "rbxasset://textures/particles/fire_main.dds"
		fire.LightEmission = 0.7
		fire.LightInfluence = 0
		fire.EmissionDirection = Enum.NormalId.Front
		fire.SpreadAngle = Vector2.new(weapon.Spread, weapon.Spread)
		fire.Speed = NumberRange.new(FLAME_SPEED * 0.8, FLAME_SPEED)
		fire.Rotation = NumberRange.new(0, 360)
		fire.RotSpeed = NumberRange.new(-120, 120)
		fire.Rate = 110
		fire.Size = NumberSequence.new(1.2, 6.5)
		fire.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.7, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
		fire.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(214, 48, 14))
		fire.Parent = source
		source.Parent = host
	end
	source.WorldCFrame = CFrame.lookAlong(muzzle.Position, direction)
	local life = math.max(0.05, distance / FLAME_SPEED)
	source.Fire.Lifetime = NumberRange.new(life * 0.8, life)
	source.Fire.Enabled = true
	local stamp = os.clock()
	flares[source] = stamp
	task.delay(weapon.FireInterval * 1.8, function()
		if source.Parent and flares[source] == stamp then
			source.Fire.Enabled = false
		end
	end)
end

-- Trazas de los disparos instantáneos, las mismas que resuelve el servidor. El jugador
-- local las ve al predecir su disparo. Nunca deciden el daño.
local function showShot(character)
	local weapon = Config.Weapons[character:GetAttribute("WeaponId")]
	local direction = character:GetAttribute("WeaponShotDirection")
	local muzzle = WeaponModel.muzzle(character)
	local head = character:FindFirstChild("Head")
	if not weapon or weapon.Speed or not direction or not muzzle or not head then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.IgnoreWater = true
	if weapon.Flame then
		local _, endpoint = WeaponPath.cast(head.Position, direction, weapon, params)
		flare(muzzle, direction, (endpoint - head.Position).Magnitude, weapon)
	else
		local shot = character:GetAttribute("WeaponShots")
		for _, pellet in WeaponPath.pellets(direction, weapon, shot) do
			local hit, endpoint = WeaponPath.cast(head.Position, pellet, weapon, params)
			streak(muzzle.Position, endpoint, hit)
		end
	end
	if weapon.Sound then
		local sound = Instance.new("Sound")
		sound.SoundId = weapon.Sound.Id
		sound.PlaybackSpeed = weapon.Sound.Speed * (0.95 + math.random() * 0.1)
		sound.Volume = weapon.Sound.Volume
		sound.RollOffMinDistance = 15
		sound.RollOffMaxDistance = 220
		sound.Parent = head
		sound:Play()
		Debris:AddItem(sound, 2)
	end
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
		-- En las automáticas las propias balas marcan el camino: solo queda el anillo.
		if weapon.Auto then
			table.clear(points)
		end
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
		-- Con dispersión, el anillo mide el círculo donde caen los perdigones.
		local size = 19
		if weapon.Spread then
			local view = math.tan(math.rad(camera.FieldOfView / 2))
			size = math.tan(math.rad(weapon.Spread)) / view * camera.ViewportSize.Y
		end
		ring.Size = UDim2.fromOffset(size, size)
		ring.Visible = visible and (hit ~= nil or weapon.Spread ~= nil)
		ring.Position = UDim2.fromOffset(screen.X, screen.Y)
		outline.Color = color
		folder.Parent = workspace
		return target
	end
end

local function watchCharacter(character)
	-- Una corrección puede repetir la cuenta: cada disparo se muestra una sola vez.
	local shown = character:GetAttribute("WeaponShots") or 0
	character:GetAttributeChangedSignal("WeaponShots"):Connect(function()
		local shot = character:GetAttribute("WeaponShots") or 0
		if shot > shown then
			shown = shot
			showShot(character)
		end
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
		updateBar(character)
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
		-- La mira se apaga durante la recarga y hasta que el arma se estabiliza. En una
		-- ráfaga no parpadea entre balas.
		local wait = (root.Parent:GetAttribute("WeaponNextFire") or 0) - now
		local loaded = wait <= (weapon.Auto and weapon.FireInterval or 0)
			and not (
				preparing
				and weapon.Steady
				and now - (root.Parent:GetAttribute("WeaponPreparedAt") or 0) < weapon.Steady
			)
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
