-- Fogonazos y contactos de disparos instantáneos. La pieza luminosa es pequeña
-- y direccional. Los restos quedan en el mundo cuando la mano sigue moviéndose.
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Effects)
local Pool = require(script.Parent.EffectPool)
local Contact = {}
local folder = workspace:FindFirstChild("ShotEffects") or Instance.new("Folder")
folder.Name = "ShotEffects"
folder.Parent = workspace
local textures = "rbxasset://textures/particles/"
local recipes = {}
local flameRecipes = {}
local studio = RunService:IsStudio()
local Weapons = script.Parent.Parent.Weapons
local Cache = require(Weapons.MeshCache)
local Geometry = require(Weapons.Geometry)

-- Un molde compartido de 24 caras. Las puntas cortas rodean el eje de salida
-- (-Z). El color de la pieza multiplica los tonos del molde.
local function flashMesh()
	local g = Geometry.new()
	if not g then
		return nil
	end
	local front, back = Vector3.new(0, 0, -0.72), Vector3.new(0, 0, 0.28)
	local function point(i)
		local a = i * math.pi / 6
		local r = if i % 2 == 0 then 0.5 else 0.138
		return Vector3.new(math.cos(a) * r, math.sin(a) * r, if i % 2 == 0 then -0.08 else 0.12)
	end
	for i = 0, 11 do
		local a, b = point(i), point(i + 1)
		g:triangle(
			a,
			b,
			front,
			if i % 2 == 0 then Color3.new(1, 1, 1) else Color3.new(1, 0.76, 0.55),
			-Vector3.zAxis
		)
		g:triangle(a, b, back, Color3.new(1, 0.5, 0.3), Vector3.zAxis)
	end
	return g:finish("Muzzle")
end
Cache.ready("FlashMesh", flashMesh)

-- Prepara la forma y el emisor al primer uso. Las capas se lanzan con Emit.
local function recipe(style, impact)
	if recipes[style] then
		return recipes[style]
	end
	local size = style.Size
	local spread = style.Spread or (impact and 65 or 27)
	local duration = style.Time
	local profile = {
		Limit = Config.ShotLimit,
		Name = impact and "Impact" or (style.Release and "Release" or "Muzzle"),
		Size = (if impact then Vector3.new(0.51, 0.51, 0.62) else Vector3.new(1.08, 1.08, 1.46))
			* size,
		Color = style.Color,
		Count = style.Count,
		Time = duration,
		Offset = impact and 0.06 or size * 0.46,
		Props = {
			Texture = textures .. "sparkles_main.dds",
			Color = ColorSequence.new(style.Color, style.Tip),
			Speed = NumberRange.new(7, impact and 20 or 15),
			Lifetime = NumberRange.new(duration * 0.85, duration * 1.55),
			Drag = 5,
			Size = NumberSequence.new(size * (impact and 1.25 or 0.46), 0.04),
			Transparency = NumberSequence.new(0.02, 1),
			Acceleration = Vector3.yAxis * (impact and -16 or 1),
			SpreadAngle = Vector2.new(spread, spread),
			EmissionDirection = Enum.NormalId.Front,
			LightEmission = 0.17,
		},
	}
	recipes[style] = profile
	return profile
end

-- Escalones de alcance para no reconfigurar Lifetime durante la ráfaga.
-- El último tramo termina antes de la primera superficie del rayo.
local function flameProfile(distance, spread)
	local flame = Config.Flame
	local reach
	for _, length in flame.Steps do
		if length > distance then
			break
		end
		reach = length
	end
	if not reach then
		return nil
	end
	if flameRecipes[reach] then
		return flameRecipes[reach]
	end
	local life = reach / flame.Speed
	local profile = {
		Limit = Config.ShotLimit,
		Name = "Jet",
		Time = 0,
		Offset = 0,
		Count = flame.Count,
		Props = {
			Texture = textures .. "fire_main.dds",
			LightEmission = 0.28,
			Color = ColorSequence.new(Color3.fromRGB(255, 199, 65), Color3.fromRGB(230, 53, 18)),
			Speed = NumberRange.new(flame.Speed * 0.84, flame.Speed),
			Lifetime = NumberRange.new(life * 0.87, life),
			EmissionDirection = Enum.NormalId.Front,
			SpreadAngle = Vector2.new(spread, spread),
			RotSpeed = NumberRange.new(-110, 110),
			Size = NumberSequence.new(1.27, math.min(5.2, 1 + reach * 0.22)),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.13),
				NumberSequenceKeypoint.new(0.7, 0.19),
				NumberSequenceKeypoint.new(1, 1),
			}),
		},
	}
	flameRecipes[reach] = profile
	return profile
end

local function create(profile)
	local part
	if profile.Name == "Muzzle" and Cache.ready("FlashMesh", flashMesh) then
		part = Cache.take("FlashMesh", 1).part
	else
		part = Instance.new("Part")
		part.Shape = Enum.PartType.Ball
	end
	part.Name = profile.Name
	part.Anchored = true
	part.CastShadow = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Size = Vector3.one * 0.05
	part.Material = if part:IsA("MeshPart") then Enum.Material.SmoothPlastic else Enum.Material.Neon
	part.Transparency = 1
	part.Color = profile.Color or Color3.new(1, 1, 1)
	local channel = Pool.emitter(part, "Pulse", profile.Props)
	part.Parent = folder
	return { part = part, channel = channel }
end

local function reset(slot)
	Pool.expire(slot.channel, os.clock(), true)
	slot.part.Transparency = 1
	slot.muzzle = nil
end
local pool = Pool.new(Pool.limits.ShotSlots, create, reset)

local function update(slot, now)
	if studio and slot.channel.object.TimeScale == 0 then
		return true
	end
	local profile = slot.profile
	local age = now - slot.start
	Pool.expire(slot.channel, now, false)
	if age >= profile.Time then
		slot.part.Transparency = 1
		return slot.channel.live > 0
	end
	local t = age / profile.Time
	if slot.muzzle then
		slot.part.CFrame = CFrame.lookAlong(slot.muzzle.Position, slot.direction) * slot.offset
	end
	slot.part.Size = profile.Size * (1 - 0.87 * t * t) * slot.scale
	slot.part.Transparency = 0.16 + 0.84 * t
	return true
end

local function play(profile, owner, position, direction, muzzle)
	local tier, priority = Pool.detail(owner, position, 0)
	local now = os.clock()
	local slot = pool:take(profile, priority, now)
	if not slot then
		return
	end
	slot.offset = CFrame.new(0, 0, -profile.Offset)
	slot.direction = direction
	slot.muzzle = muzzle
	slot.scale = if tier == 1 then 1 else 0.78
	slot.part.CFrame = CFrame.lookAlong(position, direction) * slot.offset
	local count = if tier == 1
		then profile.Count
		elseif tier == 2 then math.ceil(profile.Count * 0.5)
		else 0
	Pool.emit(slot.channel, now, count, priority)
	update(slot, now)
end

function Contact.muzzle(spec, owner, muzzle, direction)
	local style = Config.Muzzles[spec.Muzzle]
	if style then
		play(
			recipe(style, false),
			owner,
			muzzle.Position,
			direction,
			if style.Release then nil else muzzle
		)
	end
end

function Contact.impact(spec, owner, hit)
	local style = Config.Impacts[spec.Impact]
	if style and hit then
		play(recipe(style, true), owner, hit.Position, hit.Normal)
	end
end

function Contact.flame(owner, origin, endpoint, spread)
	local delta = endpoint - origin
	local profile = flameProfile(delta.Magnitude, spread)
	if profile then
		play(profile, owner, origin, delta.Unit)
	end
end

RunService.RenderStepped:Connect(function(dt)
	if pool.size > 0 then
		pool:step(os.clock(), dt, update)
	end
end)
return Contact
