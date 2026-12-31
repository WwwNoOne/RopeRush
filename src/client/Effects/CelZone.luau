-- Zonas dibujadas: fuego, ácido y gas. El servidor conserva su vida y su daño.
local Players = game:GetService("Players")
local Art = require(script.Parent.CelArt)
local Pool = require(script.Parent.EffectPool)
local Config = require(game.ReplicatedStorage.Shared.Config.Effects)
local up = Vector3.yAxis
local v = Vector3.new
local cf = CFrame.new
local rot = CFrame.Angles
local Zone = {}
local CLOSE = 0.3 -- Segundos que tarda en apagarse.
local flames = Art.frames("Flame", Config.Palettes.Fire, 3)

-- Alterna cuatro siluetas orientadas hacia el espectador con el pie en la mecha.
function Zone.wick(state, frame, parent)
	if not state.frames then
		if not Art.ready(flames) then
			return
		end
		state.frames = {}
		for i, key in flames do
			state.frames[i] = Art.take(key, parent)
		end
	end
	local spec = Config.Zones.Fire
	local index = math.floor(os.clock() * spec.FPS) % 4
	if state.last and state.last ~= index then
		Art.hide(state.frames[state.last])
	end
	state.last = index
	local camera = workspace.CurrentCamera.CFrame
	local drift = camera:VectorToObjectSpace(frame.ZVector)
	local tilt = -math.atan2(drift.X, 0.36 + drift.Y)
	Art.pose(
		state.frames[index],
		cf(frame * Config.Wick) * camera.Rotation * rot(0, 0, tilt),
		v(0.76, 1.38, 1)
	)
end

local function keysFor(kind, radius)
	local spec = Config.Zones[kind]
	local colors = Config.Palettes[kind]
	if spec.Puffs then
		return { puffs = Art.frames("Puff", colors, 2) }
	end
	local sectors = if radius < spec.Narrow then 4 else 8
	return {
		sectors = sectors,
		ground = Art.key(spec.Ground, colors, sectors),
		frames = Art.frames(spec.Frames, colors, 3),
	}
end

function Zone.ready(kind, radius)
	local keys = keysFor(kind, radius)
	if keys.puffs then
		return Art.ready(keys.puffs)
	end
	return Art.ready(keys.ground, keys.frames)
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
local function ground(zone, age, tick, tier, now, close)
	local spec = zone.spec
	if now >= zone.nextFloor then
		floor(zone)
		zone.nextFloor = now + spec.Resample * tier
	end
	local r = zone.radius
	local rotation = workspace.CurrentCamera.CFrame.Rotation
	local growth = math.min(1, age / spec.Spread)
	if zone.last then
		Art.hide(zone.last)
	end
	-- En una columna estrecha el centro sigue avisando aunque no quede periferia.
	local plume = math.clamp((age - 0.09) / spec.PlumeTime, 0, 1)
	local pulse = math.sin(math.pi * plume) ^ 2 * (1 - plume)
	local height = r * (spec.Heart + spec.Plume * pulse) * close
	local heart = zone.heart[tick % 4]
	Art.pose(heart, cf(zone.center + up * 0.04) * rotation, v(height, height, 1))
	zone.last = heart
	for i, spot in zone.spots do
		local first = (i - 1) - (i - 1) % 4
		local source = zone.spots[first + 1 + (i - 1 + tick + first / 4) % 4].cel
		if spot.point then
			local base = spot.point - spot.offset
			local scale = r * (0.62 + 0.38 * growth) * (0.55 + 0.45 * close)
			Art.pose(spot.ground, cf(base) * spot.heading, v(scale, 1, scale), 1 - close)
			local h = r
				* spot.size
				* (0.25 + 0.75 * growth)
				* (1 + 0.11 * math.sin(age * 6 + i * 2))
				* close
			Art.pose(
				source,
				cf(base + spot.offset * (scale / r)) * rotation,
				v(h * spec.Wide, h, 1),
				if tier == 3 and i % 2 == 0 then 1 else 0
			)
		else
			Art.hide(spot.ground)
			Art.hide(source)
		end
	end
end

-- Las bocanadas ocupan la esfera de daño y giran despacio a golpes. Con la cámara dentro
-- se aclaran para que se pueda seguir jugando.
local function cloud(zone, age, _, tier, _, close)
	local spec = zone.spec
	local r = zone.radius
	local camera = workspace.CurrentCamera.CFrame
	local growth = 1 - (1 - math.min(1, age / spec.Spread)) ^ 3
	for i, item in zone.puffs do
		if tier == 3 and i % 2 == 0 then
			Art.hide(item.cel)
			continue
		end
		local turn = CFrame.Angles(0, age * 0.22 * item.way, 0)
		local at = zone.center + turn * item.offset * r * growth
		at += up * math.sin(age * 1.3 + i * 2) * r * 0.04
		local size = r * item.size * (0.3 + 0.7 * growth) * close
		local gap = (camera.Position - at).Magnitude / (size * 1.6)
		Art.pose(
			item.cel,
			cf(at) * camera.Rotation * rot(0, 0, math.sin(age * 1.1 + i) * 0.16),
			v(size * (1 + 0.05 * math.sin(age * 4 + i)), size, 1),
			math.clamp(1.7 - gap, spec.Clear, 0.9)
		)
	end
end

function Zone.place(kind, center, radius, model)
	if not Zone.ready(kind, radius) then
		return false
	end
	local spec = Config.Zones[kind]
	local keys = keysFor(kind, radius)
	local zone = {
		spec = spec,
		center = center,
		radius = radius,
		start = os.clock(),
		nextUpdate = 0,
		nextFloor = 0,
		draw = if keys.puffs then cloud else ground,
	}
	if keys.puffs then
		zone.puffs = {}
		for i = 1, spec.Puffs do
			-- Reparto uniforme en la esfera, algo más bajo que ancho.
			local y = 1 - 2 * (i - 0.5) / spec.Puffs
			local a = i * 2.39996
			local flat = math.sqrt(1 - y * y)
			zone.puffs[i] = {
				offset = v(math.cos(a) * flat, y * 0.8, math.sin(a) * flat)
					* (if i % 4 == 0 then 0.3 else 0.68),
				size = 0.36 + 0.1 * math.sin(i * 5),
				way = if i % 2 == 0 then 1 else -1,
				cel = Art.take(keys.puffs[i % 3], model),
			}
		end
	else
		zone.heart = {}
		zone.spots = {}
		for i, key in keys.frames do
			zone.heart[i] = Art.take(key, model)
		end
		for i = 1, keys.sectors do
			local heading = rot(0, 2 * math.pi * i / keys.sectors, 0)
			local reach = if i % 2 == 0 then spec.Reach[1] else spec.Reach[2]
			zone.spots[i] = {
				heading = heading,
				offset = heading.ZVector * radius * reach,
				ground = Art.take(keys.ground, model),
				cel = Art.take(keys.frames[i % 4], model),
				size = spec.Size * (1 + 0.38 * math.sin(i * 4)),
			}
		end
	end
	zones[model] = zone
	return true
end

function Zone.remove(model)
	if zones[model] then
		zones[model].ending = os.clock()
		return true
	end
	return false
end

function Zone.step(now)
	for model, zone in zones do
		local close = if zone.ending then 1 - (now - zone.ending) / CLOSE else 1
		if not model.Parent and now > zone.start + 1 then
			zones[model] = nil
		elseif close <= 0 then
			zones[model] = nil
			model:Destroy()
		elseif now >= zone.nextUpdate then
			local tier = Pool.detail(nil, zone.center, zone.radius)
			local rate = zone.spec.FPS / 2 ^ (tier - 1)
			local age = now - zone.start
			zone.draw(zone, age, math.floor(age * rate), tier, now, close)
			zone.nextUpdate = zone.start + (math.floor(age * rate) + 1) / rate
		end
	end
end
return Zone
