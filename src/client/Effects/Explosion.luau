-- Destello, humo, sonido, temblor y escombros. Todo es local y reutiliza piezas.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Combat = require(Shared.Config.Combat)
local Config = require(Shared.Config.Destruction)
local Projectiles = require(Shared.Simulation.Projectiles)
local Sounds = require(Shared.Config.Sounds)
local Mixer = require(script.Parent.Parent.Audio.Mixer)
local AWAY = CFrame.new(0, 5000, 0)
local UP = Vector3.yAxis
local studio = RunService:IsStudio()
local Pool = require(script.Parent.EffectPool)
local Burst = require(script.Parent.CelBurst)
local profileFor = require(script.Parent.BurstProfiles)
local folder = Instance.new("Folder")
folder.Name = "ExplosionEffects"

local function visual(name)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.CFrame = AWAY
	part.Parent = folder
	return part
end

local function createBurst(profile)
	local part = visual("Burst")
	part.Transparency = 1
	part.Size = Vector3.one
	local flash = visual("Flash")
	flash.Shape = Enum.PartType.Ball
	flash.Material = Enum.Material.Neon
	flash.Color = profile.Flash
	flash.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color = profile.Light
	light.Range = profile.Range
	light.Shadows = false
	light.Enabled = false
	light.Parent = part

	return { part = part, flash = flash, light = light, layers = {} }
end

local function resetBurst(slot)
	Burst.clear(slot)
	slot.flash.Transparency = 1
	if slot.light.Enabled then
		slot.light.Enabled = false
		Pool.light(false)
	end
	for _, channel in slot.layers do
		Pool.expire(channel, os.clock(), true)
	end
end
local bursts = Pool.new(Pool.limits.BurstSlots, createBurst, resetBurst)

-- Las capas arrancan en distintos momentos. Cada foco guarda su propio reloj,
-- incluso si otras explosiones llegan entre dos fotogramas.
local function updateBurst(slot, now)
	local age = now - slot.start
	-- En Studio, el atributo Congelar fija la edad para revisar un dibujo con calma.
	local frozen = studio and folder:GetAttribute("Congelar")
	if frozen then
		age = math.min(age, frozen)
	end
	local profile = slot.profile
	local whole = Burst.time(profile)
	if slot.drawn then
		if age < whole then
			Burst.draw(slot, age)
		else
			Burst.clear(slot)
		end
	end
	if slot.flash.Transparency < 1 then
		local t = math.min(1, age / profile.FlashTime)
		slot.flash.Size = Vector3.one * slot.size * (1 - 0.7 * (1 - t) ^ 3)
		slot.flash.Transparency = 0.38 + 0.62 * t
	end
	if slot.light.Enabled then
		if age >= profile.LightTime then
			Pool.light(false)
			slot.light.Enabled = false
		else
			slot.light.Brightness = profile.Brightness * (1 - age / profile.LightTime) ^ 2
		end
	end
	local active = false
	for i, channel in slot.layers do
		local layer = profile.Layers[i]
		Pool.expire(channel, now, false)
		if not channel.sent and age >= layer.Delay then
			channel.sent = true
			Pool.emit(
				channel,
				now,
				math.ceil(layer.Count[slot.tier] * (profile.Amount or slot.power)),
				slot.priority
			)
		end
		if not channel.sent or channel.live > 0 then
			active = true
		end
	end
	return active or age < whole or age < profile.LightTime
end
local debris, cursor = {}, 0
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Exclude
ground.RespectCanCollide = true

local function throw(position, color, material, center, normal, priority)
	for _ = 1, Pool.limits.Debris do
		cursor = cursor % Pool.limits.Debris + 1
		local current = debris[cursor]
		if priority or current.life <= 0 or not current.priority then
			break
		end
	end
	local item = debris[cursor]
	if not priority and item.life > 0 and item.priority then
		return
	end
	item.priority = priority
	local side = 0.45 + math.random() ^ 2 * 1.5
	item.size =
		Vector3.new(side, side * (0.6 + math.random() * 0.6), side * (0.6 + math.random() * 0.6))
	item.life = 1.6 + math.random() * 1.2
	item.resting = false
	item.frame = CFrame.new(position)
		* CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
	local out = position - center
	out = out.Magnitude > 0.1 and out.Unit or normal
	item.velocity = (out * 0.5 + normal * 0.9 + UP * 0.55) * (22 + math.random() * 34)
	item.spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 26
	local part = item.part
	part.Size = item.size
	part.Color = color:Lerp(Config.Scorch, math.random() * 0.35)
	part.Material = material
	part.CFrame = item.frame
end

local function moveDebris(dt)
	for _, item in debris do
		if item.life <= 0 then
			continue
		end
		item.life -= dt
		if item.life <= 0 then
			item.part.CFrame = AWAY
			continue
		elseif item.life < 0.35 then
			item.part.Size = item.size * math.max(0.05, item.life / 0.35)
		end
		if item.resting then
			continue
		end
		item.velocity -= UP * (Config.Debris.Gravity * dt)
		local move = item.velocity * dt
		local hit = workspace:Raycast(item.frame.Position, move, ground)
		if hit then
			local into = item.velocity:Dot(hit.Normal)
			item.velocity = (item.velocity - hit.Normal * into * 1.35) * 0.6
			item.spin *= 0.5
			item.frame = item.frame.Rotation + hit.Position + hit.Normal * item.size.Y * 0.4
			item.resting = hit.Normal.Y > 0.6 and item.velocity.Magnitude < 9
		else
			item.frame += move
		end
		local spin = item.spin * dt
		item.frame *= CFrame.Angles(spin.X, spin.Y, spin.Z)
		item.part.CFrame = item.frame
	end
end

-- La pared sigue entera en este cliente cuando empieza el efecto: el corte del
-- servidor llega después. De ella salen el color y la posición de los escombros.
local function shatter(center, normal, radius, maxCount, priority)
	local parts = {}
	for _, part in workspace:GetPartBoundsInRadius(center, radius) do
		if CollectionService:HasTag(part, Config.Tag) then
			table.insert(parts, part)
		end
	end
	local count = 0
	for _ = 1, maxCount * 5 do
		if #parts == 0 or count >= maxCount then
			break
		end
		local offset = Vector3.new(math.random(), math.random(), math.random()) * 2 - Vector3.one
		if offset.Magnitude > 1 then
			continue
		end
		local point = center + offset * radius
		for _, part in parts do
			local position, half = part.CFrame:PointToObjectSpace(point), part.Size / 2
			if
				math.abs(position.X) <= half.X
				and math.abs(position.Y) <= half.Y
				and math.abs(position.Z) <= half.Z
			then
				throw(point, part.Color, part.Material, center, normal, priority)

				count += 1
				break
			end
		end
	end
end

----------------------------------------------------------------------
-- Temblor. Se deshace antes de que la cámara calcule el siguiente fotograma,
-- para que no desvíe la puntería.
----------------------------------------------------------------------
local shake = 0
local clean

local function restoreCamera()
	if clean then
		workspace.CurrentCamera.CFrame = clean
		clean = nil
	end
end

local function shakeCamera(dt)
	if shake <= 0 then
		return
	end
	shake = math.max(0, shake - dt * 1.9)
	local camera = workspace.CurrentCamera
	local power, t = shake * shake, os.clock() * 24
	clean = camera.CFrame
	camera.CFrame *= CFrame.Angles(
		math.noise(t, 1) * 0.05 * power,
		math.noise(t, 2) * 0.05 * power,
		math.noise(t, 3) * 0.08 * power
	)
end

return function()
	folder.Parent = workspace
	ground.FilterDescendantsInstances = { folder }
	for i = 1, Pool.limits.Debris do
		debris[i] = { part = visual("Debris"), life = 0 }
	end
	local function explode(owner, weaponId, position, normal)
		local weapon = Combat.Weapons[weaponId]
		if not weapon or not weapon.Explosion then
			return
		end
		-- Suena aunque no quede un foco libre para dibujarla.
		local sounds = Sounds.Weapons[weaponId]
		Mixer.list(sounds and sounds.Boom, position, owner == Players.LocalPlayer.UserId)
		if weapon.Explosion.Crater then
			Mixer.play("Debris", position)
		end
		local profile = profileFor(weaponId, weapon.Explosion)
		local radius = weapon.Explosion.Radius
		local tier, priority = Pool.detail(owner, position, radius)
		local now = os.clock()
		local burst = bursts:take(profile, priority, now)
		if not burst then
			return
		end
		burst.tier = tier
		burst.radius = radius
		burst.angle = math.random() * math.pi
		burst.spin = (math.random() - 0.5) * 0.5
		burst.normal = normal
		-- Mientras faltan los moldes, o si no hay permiso de mallas, quedan las partículas.
		burst.drawn = Burst.ready(profile)
		if not burst.drawn and #burst.layers == 0 then
			for i, layer in profile.Layers do
				burst.layers[i] = Pool.emitter(burst.part, layer.Name, layer.Props)
			end
		end
		burst.power = math.clamp(radius / 11, 0.3, 1)
		burst.size = radius * profile.FlashScale * profile.Scale
		burst.part.CFrame = CFrame.lookAlong(
			position + normal * math.min(0.34, radius * 0.045),
			normal
		) * CFrame.Angles(-math.pi / 2, 0, 0)
		burst.flash.CFrame = CFrame.new(position)
		burst.flash.Transparency = burst.drawn and 1 or 0.38
		if tier == 1 and profile.Brightness > 0 then
			burst.light.Enabled = Pool.light(true, priority)
		end
		for _, channel in burst.layers do
			channel.sent = burst.drawn
		end
		updateBurst(burst, now)
		if weapon.Explosion.Crater and tier < 3 then
			local count = math.min(profile.Debris, Config.Debris.PerExplosion)
			shatter(
				position,
				normal,
				radius * 0.65,
				if tier == 1 then count else math.ceil(count * 0.33),
				priority
			)
		end
		local distance = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
		shake = math.min(1, shake + 0.75 * burst.power * math.clamp(1 - distance / 110, 0, 1))
	end
	-- El impacto predicho se ve al instante. El aviso del servidor cubre los demás.
	local shown = {}
	local function show(owner, shot, weaponId, position, normal)
		local key = `{owner}:{shot}`
		if shown[key] then
			return
		end
		shown[key] = true
		task.delay(5, function()
			shown[key] = nil
		end)
		explode(owner, weaponId, position, normal)
	end
	Projectiles.onImpact = show
	game.ReplicatedStorage:WaitForChild("ExplosionEffect").OnClientEvent:Connect(show)

	-- Las reapariciones cambian los personajes que los escombros deben ignorar.
	local function ignore()
		local list = { folder }
		for _, player in Players:GetPlayers() do
			table.insert(list, player.Character)
		end
		ground.FilterDescendantsInstances = list
	end
	local function watch(player)
		player.CharacterAdded:Connect(ignore)
		ignore()
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end

	RunService:BindToRenderStep("ShakeEnd", Enum.RenderPriority.Camera.Value - 1, restoreCamera)
	RunService:BindToRenderStep("Explosions", Enum.RenderPriority.Camera.Value + 2, function(dt)
		bursts:step(os.clock(), dt, updateBurst)
		moveDebris(dt)
		shakeCamera(dt)
	end)
end
