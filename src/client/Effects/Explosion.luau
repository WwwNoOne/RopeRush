-- Destello, humo, sonido, temblor y escombros. Todo es local y reutiliza piezas.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game.ReplicatedStorage.Shared
local Combat = require(Shared.Config.Combat)
local Config = require(Shared.Config.Destruction)
local Projectiles = require(Shared.Simulation.Projectiles)
local TEXTURES = "rbxasset://textures/particles/"
local BOOM = "rbxasset://sounds/impact_explosion_03.mp3"
local AWAY = CFrame.new(0, 5000, 0)
local UP = Vector3.yAxis
local rgb = Color3.fromRGB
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

local function curve(...)
	local keys = {}
	for index, pair in { ... } do
		keys[index] = NumberSequenceKeypoint.new(pair[1], pair[2])
	end
	return NumberSequence.new(keys)
end

local function emitter(parent, properties)
	local item = Instance.new("ParticleEmitter")
	item.Enabled = false
	item.SpreadAngle = Vector2.new(180, 180)
	item.Rotation = NumberRange.new(0, 360)
	for name, value in properties do
		item[name] = value
	end
	item.Parent = parent
	return item
end

----------------------------------------------------------------------
-- Focos de explosión
----------------------------------------------------------------------
local function createBurst()
	local part = visual("Burst")
	part.Transparency = 1
	part.Size = Vector3.one
	local flash = visual("Flash")
	flash.Shape = Enum.PartType.Ball
	flash.Material = Enum.Material.Neon
	flash.Color = rgb(255, 190, 110)
	flash.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 176, 92)
	light.Range = 30
	light.Enabled = false
	light.Parent = part
	local sound = Instance.new("Sound")
	sound.SoundId = BOOM
	sound.Volume = 0.9
	sound.RollOffMinDistance = 22
	sound.RollOffMaxDistance = 320
	sound.Parent = part
	return {
		part = part,
		flash = flash,
		light = light,
		sound = sound,
		age = 1,
		size = 1,
		fire = emitter(part, {
			Texture = TEXTURES .. "explosion01_core_main.dds",
			LightEmission = 1,
			LightInfluence = 0,
			Lifetime = NumberRange.new(0.18, 0.38),
			Speed = NumberRange.new(6, 26),
			Drag = 6,
			Size = curve({ 0, 3 }, { 0.35, 8 }, { 1, 5 }),
			Transparency = curve({ 0, 0 }, { 0.5, 0.3 }, { 1, 1 }),
			Color = ColorSequence.new(rgb(255, 214, 150), rgb(180, 50, 20)),
		}),
		smoke = emitter(part, {
			Texture = TEXTURES .. "smoke_main.dds",
			Lifetime = NumberRange.new(0.9, 1.9),
			Speed = NumberRange.new(8, 24),
			Drag = 4.5,
			Acceleration = Vector3.new(0, 4, 0),
			Size = curve({ 0, 3 }, { 0.3, 8 }, { 1, 12 }),
			Transparency = curve({ 0, 0.35 }, { 0.4, 0.6 }, { 1, 1 }),
			Color = ColorSequence.new(rgb(92, 84, 78)),
		}),
		dust = emitter(part, {
			Texture = TEXTURES .. "smoke_main.dds",
			Lifetime = NumberRange.new(0.7, 1.4),
			Speed = NumberRange.new(18, 40),
			Drag = 5,
			SpreadAngle = Vector2.new(65, 65),
			Size = curve({ 0, 2 }, { 1, 9 }),
			Transparency = curve({ 0, 0.4 }, { 1, 1 }),
		}),
		sparks = emitter(part, {
			Texture = TEXTURES .. "fire_sparks_main.dds",
			LightEmission = 1,
			LightInfluence = 0,
			Lifetime = NumberRange.new(0.35, 0.8),
			Speed = NumberRange.new(40, 85),
			Drag = 2,
			Acceleration = Vector3.new(0, -70, 0),
			Orientation = Enum.ParticleOrientation.VelocityParallel,
			Size = curve({ 0, 0.7 }, { 1, 0 }),
			Color = ColorSequence.new(rgb(255, 200, 110)),
		}),
	}
end

----------------------------------------------------------------------
-- Escombros: movimiento propio con un rayo por pieza. No entran en la física
-- predicha, así que no pueden desviar al jugador ni provocar correcciones.
----------------------------------------------------------------------
local debris, cursor = {}, 0
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Exclude
ground.RespectCanCollide = true

local function throw(position, color, material, center, normal)
	cursor = cursor % Config.Debris.Max + 1
	local item = debris[cursor]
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
local function shatter(center, normal, radius)
	local parts = {}
	for _, part in workspace:GetPartBoundsInRadius(center, radius) do
		if CollectionService:HasTag(part, Config.Tag) then
			table.insert(parts, part)
		end
	end
	local color
	local count = 0
	for _ = 1, Config.Debris.PerExplosion * 5 do
		if #parts == 0 or count >= Config.Debris.PerExplosion then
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
				throw(point, part.Color, part.Material, center, normal)
				color = part.Color
				count += 1
				break
			end
		end
	end
	return color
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
	local bursts, turn = {}, 0
	for index = 1, 16 do
		bursts[index] = createBurst()
	end
	for index = 1, Config.Debris.Max do
		debris[index] = { part = visual("Debris"), life = 0 }
	end

	local function explode(weaponId, position, normal)
		local weapon = Combat.Weapons[weaponId]
		if not weapon then
			return
		end
		turn = turn % #bursts + 1
		local burst = bursts[turn]
		local radius = weapon.Explosion.Radius * 0.65
		burst.age = 0
		burst.size = radius
		-- El polvo sale hacia arriba del emisor, alineado con la superficie.
		burst.part.CFrame = CFrame.lookAlong(position + normal, normal)
			* CFrame.Angles(-math.pi / 2, 0, 0)
		burst.flash.CFrame = CFrame.new(position)
		local color = weapon.Explosion.Crater and shatter(position, normal, radius)
		burst.dust.Color =
			ColorSequence.new((color or rgb(150, 145, 138)):Lerp(rgb(205, 200, 190), 0.4))
		-- Los trozos pequeños llegan en grupo: menos partículas, volumen y temblor.
		local power = math.clamp(weapon.Explosion.Radius / 11, 0.3, 1)
		burst.fire:Emit(math.ceil(16 * power))
		burst.smoke:Emit(math.ceil(14 * power))
		burst.dust:Emit(math.ceil(12 * power))
		burst.sparks:Emit(math.ceil(26 * power))
		burst.sound.Volume = 0.9 * power
		-- Cuanto mayor es la explosión, más grave suena.
		burst.sound.PlaybackSpeed = (0.85 + math.random() * 0.3)
			* math.sqrt(11 / weapon.Explosion.Radius)
		burst.sound:Play()
		local distance = (workspace.CurrentCamera.CFrame.Position - position).Magnitude
		shake = math.min(1, shake + 0.75 * power * math.clamp(1 - distance / 110, 0, 1))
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
		explode(weaponId, position, normal)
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
		for _, burst in bursts do
			if burst.age < 0.5 then
				burst.age += dt
				local t = math.clamp(burst.age / 0.16, 0, 1)
				burst.flash.Size = Vector3.one * burst.size * (0.4 + 0.9 * (1 - (1 - t) ^ 3))
				burst.flash.Transparency = t >= 1 and 1 or 0.35 + 0.65 * t
				burst.light.Enabled = burst.age < 0.4
				burst.light.Brightness = 2.5 * math.max(0, 1 - burst.age / 0.4)
			end
		end
		moveDebris(dt)
		shakeCamera(dt)
	end)
end
