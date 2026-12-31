-- Animación local del Molotov. El servidor conserva las zonas, su vida y su daño.
local Players = game:GetService("Players")
local Art = require(script.Parent.CelArt)
local Pool = require(script.Parent.EffectPool)
local spec = require(game.ReplicatedStorage.Shared.Config.Effects).Molotov
local up = Vector3.yAxis
local cf = CFrame.new
local rot = CFrame.Angles
local Fire = { prepare = Art.prepare }

-- Alterna cuatro siluetas orientadas hacia el espectador con el pie en la mecha.
function Fire.wick(state, frame, parent)
	if not state.frames then
		if not Art.prepare() then
			return
		end
		state.frames = {}
		for i = 0, 3 do
			state.frames[i] = Art.take(i, parent)
		end
	end
	local index = math.floor(os.clock() * spec.FPS) % 4
	if state.last and state.last ~= index then
		state.frames[state.last].part.Transparency = 1
	end
	state.last = index
	local camera = workspace.CurrentCamera.CFrame
	local drift = camera:VectorToObjectSpace(frame.ZVector)
	local tilt = -math.atan2(drift.X, 0.36 + drift.Y)
	Art.pose(
		state.frames[index],
		cf(frame * spec.Wick) * camera.Rotation * rot(0, 0, tilt),
		Vector3.new(0.76, 1.38, 1)
	)
end

function Fire.clear(slot)
	if slot.cels and slot.celsVisible then
		slot.celsVisible = false
		for _, item in slot.cels do
			item.part.Transparency = 1
		end
	end
end

-- Tres tiempos independientes para el golpe, la expansión y la caída del vidrio.
function Fire.impact(slot, age)
	if not slot.cels then
		if not Art.prepare() then
			return
		end
		slot.cels = { star = Art.take("Star", slot.part), ring = Art.take("Wave", slot.part) }
	end
	slot.celsVisible = true
	local items = slot.cels
	local camera = workspace.CurrentCamera.CFrame
	local pos = slot.flash.Position
	local r = slot.radius
	local near = math.clamp(1 - (camera.Position - pos).Magnitude / r, 0, 1)
	local face = cf(pos) * camera.Rotation
	local t = math.min(1, age / spec.StarTime)
	local size = r * (1 - 0.74 * (1 - t) ^ 4)
	Art.pose(
		items.star,
		face * cf(0, size * 0.29, 0) * rot(0, 0, 0.12 + slot.angle * 0.08),
		Vector3.new(size, size * (1.2 - 0.53 * t), 1),
		math.max(near, math.clamp((t - 0.49) * 2, 0, 1))
	)
	t = math.min(1, age / spec.RingTime)
	size = r * (1 - 0.85 * (1 - t) ^ 3)
	Art.pose(items.ring, slot.part.CFrame, Vector3.new(size, 1, size), math.max(near, t ^ 3))
	if slot.tier == 1 then
		if not items.glass then
			items.glass = Art.take("Glass", slot.part)
		end
		t = math.min(1, age / slot.profile.Wave.Time)
		size = r * (0.23 + 1.05 * (1 - (1 - t) ^ 2))
		Art.pose(
			items.glass,
			face * cf(0, r * (0.23 + t - 1.42 * t * t), 0.18) * rot(0, 0, 0.08 * t),
			Vector3.new(size, size, 1),
			math.max(near, t ^ 5)
		)
	end
end

-- Muestreo por sectores para seguir los bordes y la destrucción parcial del piso.
local function floor(zone)
	local params = RaycastParams.new()
	local ignore = { workspace.Projectiles, workspace.Zones }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	params.RespectCanCollide = true
	for _, spot in zone.spots do
		local hit = workspace:Raycast(zone.center + spot.offset + up * 1.5, -up * 3, params)
		spot.point = hit and hit.Position + up * 0.055
	end
end

local zones = {}
-- Cada dibujo pasa al siguiente punto de su grupo. Así ocho llamas animadas
-- solo requieren ocho piezas y ninguna operación de malla durante la partida.
local function animate(zone, now)
	local tier = Pool.detail(nil, zone.center, zone.radius)
	local age = now - zone.start
	local tick = math.floor(age * spec.FPS / (2 ^ (tier - 1)))
	if tick == zone.tick and tier == zone.tier then
		return
	end
	zone.tick = tick
	zone.tier = tier
	if now >= zone.nextFloor then
		floor(zone)
		zone.nextFloor = now + spec.Resample * tier
	end
	local r = zone.radius
	local rotation = workspace.CurrentCamera.CFrame.Rotation
	local growth = math.min(1, age / spec.Spread)
	-- En una columna estrecha el centro sigue avisando aunque no quede periferia.
	if zone.last then
		zone.last.part.Transparency = 1
	end
	local plume = math.clamp((age - 0.09) / spec.PlumeTime, 0, 1)
	local pulse = math.sin(math.pi * plume) ^ 2 * (1 - plume)
	local height = r * (0.19 + 1.14 * pulse)
	local heart = zone.heart[tick % 4]
	Art.pose(heart, cf(zone.center + up * 0.04) * rotation, Vector3.new(height, height, 1))
	zone.last = heart
	for i, spot in zone.spots do
		local first = (i - 1) - (i - 1) % 4
		local source = zone.spots[first + 1 + (i - 1 + tick + first / 4) % 4].flame
		if spot.point then
			local ground = spot.point - spot.offset
			local scale = r * (0.62 + 0.38 * growth)
			Art.pose(spot.arc, cf(ground) * spot.heading, Vector3.new(scale, 1, scale))
			local h = r
				* spot.size
				* (0.25 + 0.75 * growth)
				* (1 + 0.11 * math.sin(age * 6 + i * 2))
			local frame = cf(ground + spot.offset * (scale / r)) * rotation
			Art.pose(
				source,
				frame,
				Vector3.new(h * 1.25, h, 1),
				if tier == 3 and i % 2 == 0 then 1 else 0
			)
		else
			spot.arc.part.Transparency = 1
			source.part.Transparency = 1
		end
	end
end

function Fire.place(center, radius, model)
	if not Art.prepare() then
		return false
	end
	local zone = {
		heart = {},
		center = center,
		radius = radius,
		spots = {},
		start = os.clock(),
		nextUpdate = 0,
		nextFloor = 0,
	}
	for i = 0, 3 do
		zone.heart[i] = Art.take(i, model)
	end
	for i = 1, spec.Sectors do
		local heading = rot(0, 2 * math.pi * i / spec.Sectors, 0)
		zone.spots[i] = {
			heading = heading,
			offset = heading.ZVector * radius * 0.88,
			arc = Art.take("Arc", model),
			flame = Art.take(i % 4, model),
			size = 0.32 + 0.12 * math.sin(i * 4),
		}
	end
	zones[model] = zone
	animate(zone, zone.start)
	return true
end

function Fire.remove(model)
	if zones[model] then
		zones[model] = nil
		model:Destroy()
		return true
	end
	return false
end

function Fire.step(now)
	for model, zone in zones do
		if not model.Parent then
			zones[model] = nil
		elseif now >= zone.nextUpdate then
			animate(zone, now)
			zone.nextUpdate = zone.start + (zone.tick + 1) * 2 ^ (zone.tier - 1) / spec.FPS
		end
	end
end
return Fire
