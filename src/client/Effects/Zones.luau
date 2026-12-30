-- Aspecto del fuego, el ácido y el gas. Las zonas las crea y las retira el servidor.
local TweenService = game:GetService("TweenService")
local Config = require(game.ReplicatedStorage.Shared.Config.Combat)
local TEXTURES = "rbxasset://textures/particles/"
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

local function emitter(parent, properties)
	local item = Instance.new("ParticleEmitter")
	item.Rotation = NumberRange.new(0, 360)
	for name, value in properties do
		item[name] = value
	end
	item.Parent = parent
	return item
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
		base.Color = rgb(52, 34, 28)
		base.Material = Enum.Material.Slate
		local source = Instance.new("Attachment")
		source.Position = Vector3.new(0.2, 0, 0)
		source.Parent = base
		emitter(source, {
			Texture = TEXTURES .. "fire_main.dds",
			LightEmission = 0.7,
			LightInfluence = 0,
			Rate = 18,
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
	local lamp = visual("Lamp", Vector3.one, CFrame.new(center + UP * 3), model)
	lamp.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 140, 60)
	light.Range = zone.Radius * 2.2
	light.Brightness = 1.6
	light.Parent = lamp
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
				Rate = 5,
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
	cloud.Transparency = 1
	local smoke = emitter(cloud, {
		Texture = TEXTURES .. "smoke_main.dds",
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume,
		Rate = 44,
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
	smoke:Emit(30)
end

local function dissolve(model)
	for _, item in model:GetDescendants() do
		if item:IsA("ParticleEmitter") then
			item.Enabled = false
		elseif item:IsA("PointLight") then
			TweenService:Create(item, TweenInfo.new(0.5), { Brightness = 0 }):Play()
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
		build[weapon.Zone.Kind](part.Position, weapon.Zone, model)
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
