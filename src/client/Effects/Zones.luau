-- Aspecto del fuego, el ácido y el gas. Las zonas las crea y las retira el servidor.
local TweenService = game:GetService("TweenService")
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)
local TEXTURES = "rbxasset://textures/particles/"
local Pool = require(script.Parent.EffectPool)
local Fire = require(script.Parent.CelFire)
local rates = require(game.ReplicatedStorage.Shared.Config.Effects).ZoneRates
local UP = Vector3.yAxis
local rgb = Color3.fromRGB
local FADE = 1.6 -- Segundos que tarda en deshacerse al terminar.

local function visual(name, size, frame, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = frame
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = parent
	return part
end

-- Las zonas comparten el presupuesto con las ráfagas. Al quedar sin partículas
-- siguen visibles el suelo encendido, los charcos y el volumen del gas.
local sources = {}
local waiting = {}
local function emitter(parent, properties)
	local rate = properties.Rate
	properties.Rate = nil
	local channel = Pool.emitter(parent, "Zone", properties)
	sources[channel.object] = { channel = channel, credit = math.random(), rate = rate }
	return channel
end

local function update(dt)
	local now = os.clock()
	-- Si el jugador entra con una zona ya activa, mostrar el fuego básico
	-- hasta que el cliente termine de preparar los dibujos.
	if next(waiting) and Fire.prepare() then
		for model, zone in waiting do
			model:ClearAllChildren()
			Fire.place(zone.center, zone.radius, model)
			waiting[model] = nil
		end
	end
	for object, state in sources do
		local channel = state.channel
		Pool.expire(channel, now, false)
		if not object:IsDescendantOf(workspace) then
			Pool.expire(channel, now, true)
			sources[object] = nil
		elseif not state.ending then
			local parent = object.Parent
			local host = if parent:IsA("Attachment") then parent.Parent else parent
			local tier, priority = Pool.detail(nil, host.Position, host.Size.Y * 0.5)
			state.credit += state.rate * math.min(0.25, dt) * (if tier == 1
				then 1
				elseif tier == 2 then 0.46
				else 0.16)
			if state.credit >= 1 then
				Pool.emit(channel, now, math.floor(state.credit), priority)
				state.credit %= 1
			end
		elseif channel.live == 0 then
			sources[object] = nil
		end
	end
end

-- Puntos repartidos por el círculo que tienen suelo debajo: nada cuelga de un borde.
local function spots(center, radius, count)
	local params = RaycastParams.new()
	params.RespectCanCollide = true
	params.FilterDescendantsInstances = { workspace:FindFirstChild("Projectiles") }
	local list = {}
	for index = 0, count - 1 do
		local distance = radius * 0.85 * math.sqrt(index / math.max(1, count - 1))
		local turn = index * 2.39996 + center.X
		local offset = Vector3.new(math.cos(turn), 0, math.sin(turn)) * distance
		local hit = workspace:Raycast(center + offset + UP * 2, UP * -3.5, params)
		if hit then
			table.insert(list, hit.Position)
		end
	end
	return list
end

-- El eje X del cilindro es su grosor.
local function disc(name, point, radius, height, parent)
	local frame = CFrame.new(point) * CFrame.Angles(0, 0, math.pi / 2)
	local part = visual(name, Vector3.new(height, radius * 2, radius * 2), frame, parent)
	part.Shape = Enum.PartType.Cylinder
	return part
end

local build = {}

function build.Fire(center, zone, model)
	for index, point in spots(center, zone.Radius, math.ceil(zone.Radius * 1.1)) do
		local base = disc("Scorch", point, zone.Radius * 0.36, 0.1 + index * 0.004, model)
		base.Color = rgb(192, 64, 20)
		base.Material = Enum.Material.Slate
		local source = Instance.new("Attachment")
		source.Position = Vector3.new(0.2, 0, 0)
		source.Parent = base
		emitter(source, {
			Texture = TEXTURES .. "fire_main.dds",
			LightEmission = 0.28,
			LightInfluence = 0,
			Rate = rates.Fire,
			Lifetime = NumberRange.new(0.45, 0.85),
			Speed = NumberRange.new(6, 12),
			EmissionDirection = Enum.NormalId.Right,
			SpreadAngle = Vector2.new(14, 14),
			RotSpeed = NumberRange.new(-60, 60),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 2.8),
				NumberSequenceKeypoint.new(0.3, 4.6),
				NumberSequenceKeypoint.new(1, 0.6),
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Color = ColorSequence.new(rgb(255, 160, 58), rgb(214, 48, 14)),
		})
	end
end

function build.Acid(center, zone, model)
	for index, point in spots(center, zone.Radius, 9) do
		-- Alturas algo distintas para que los charcos solapados no parpadeen.
		local pool = disc("Pool", point, zone.Radius * 0.44, 0.14 + index * 0.012, model)
		pool.Color = rgb(72, 168, 18)
		pool.Material = Enum.Material.Neon
		pool.Transparency = 0.25
		if index % 2 == 1 then
			emitter(pool, {
				Texture = TEXTURES .. "smoke_main.dds",
				LightEmission = 0.4,
				Rate = rates.Acid,
				Lifetime = NumberRange.new(0.6, 1.2),
				Speed = NumberRange.new(1, 3),
				EmissionDirection = Enum.NormalId.Right,
				Size = NumberSequence.new(0.8, 2.4),
				Transparency = NumberSequence.new(0.55, 1),
				Color = ColorSequence.new(rgb(190, 255, 90)),
			})
		end
	end
end

function build.Gas(center, zone, model)
	local cloud = visual("Cloud", Vector3.one * zone.Radius * 1.4, CFrame.new(center), model)
	cloud.Shape = Enum.PartType.Ball
	cloud.Color = rgb(160, 218, 58)
	cloud.Transparency = 0.92
	local smoke = emitter(cloud, {
		Texture = TEXTURES .. "smoke_main.dds",
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Rate = rates.Gas,
		Lifetime = NumberRange.new(1.6, 2.6),
		Speed = NumberRange.new(0.5, 2),
		RotSpeed = NumberRange.new(-25, 25),
		Size = NumberSequence.new(zone.Radius * 0.45, zone.Radius * 0.8),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.3),
			NumberSequenceKeypoint.new(0.7, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(rgb(150, 214, 74), rgb(96, 150, 52)),
	})
	local _, priority = Pool.detail(nil, center, zone.Radius)
	Pool.emit(smoke, os.clock(), rates.InitialGas, priority)
end

local function dissolve(model)
	waiting[model] = nil
	if Fire.remove(model) then
		return
	end
	for _, item in model:GetDescendants() do
		if sources[item] then
			sources[item].ending = true
		elseif item:IsA("BasePart") and item.Transparency < 1 then
			TweenService:Create(item, TweenInfo.new(FADE * 0.7), { Transparency = 1 }):Play()
		end
	end
	task.delay(FADE, model.Destroy, model)
end

return function()
	local zones = workspace:WaitForChild("Zones")
	local folder = Instance.new("Folder")
	folder.Name = "ZoneEffects"
	folder.Parent = workspace
	local elapsed = 0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		Fire.step(os.clock())
		elapsed += dt
		if elapsed >= rates.Interval then
			update(elapsed)
			elapsed = 0
		end
	end)
	local shown = {} -- zona -> modelo

	local function show(part)
		local weapon = Config.Weapons[part:GetAttribute("Weapon")]
		if not weapon then
			return
		end
		if shown[part] then
			dissolve(shown[part])
		end
		local model = Instance.new("Model")
		model.Name = part.Name
		if part:GetAttribute("Weapon") == "Molotov" then
			if not Fire.place(part.Position, weapon.Zone.Radius, model) then
				waiting[model] = { center = part.Position, radius = weapon.Zone.Radius }
				build.Fire(part.Position, weapon.Zone, model)
			end
		else
			build[weapon.Zone.Kind](part.Position, weapon.Zone, model)
		end
		model.Parent = folder
		shown[part] = model
	end
	local function add(part)
		show(part)
		-- Cayó al romperse su suelo.
		part:GetPropertyChangedSignal("CFrame"):Connect(function()
			show(part)
		end)
	end
	zones.ChildAdded:Connect(add)
	zones.ChildRemoved:Connect(function(part)
		if shown[part] then
			dissolve(shown[part])
			shown[part] = nil
		end
	end)
	for _, part in zones:GetChildren() do
		add(part)
	end
end
