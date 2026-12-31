-- Dibujos del Molotov. Cada color ocupa caras completas, sin texturas ni luces extra.
local Weapons = script.Parent.Parent.Weapons
local Geometry = require(Weapons.Geometry)
local Cache = require(Weapons.MeshCache)
local spec = require(game.ReplicatedStorage.Shared.Config.Effects).Molotov
local v = Vector3.new
local front = Vector3.zAxis
local up = Vector3.yAxis
local pi = math.pi
local c = spec.Colors

local function radial(angle, radius)
	return v(math.cos(angle), math.sin(angle), 0) * radius
end

-- Un fotograma tiene tres lenguas curvas y una brasa que se desprende.
-- La punta sigue a la base con retraso para dar el latigazo del fuego.
local function flame(g, frame)
	local phase = frame * pi / 2
	local function tongue(x, y, width, height, lean, angle, z, detached)
		local function point(t, side, scale)
			local u = t * scale
			local wave = math.sin(7 * u - angle) * 0.48 + math.sin(4 * u + angle) * 0.23
			local w = math.sin(pi * t ^ 0.48) * (1 - 0.28 * t)
			local bend = u * (lean + wave) + 0.16 * math.sin(9 * u - angle) * w
			return v(x + width * (bend + side * w * scale), y + height * u, z + (1 - scale) * 0.04)
		end
		local function band(scale, color)
			local l, r = point(0, -1, scale), point(0, 1, scale)
			for j = 1, 10 do
				local a, b = point(j / 10, -1, scale), point(j / 10, 1, scale)
				g:quad(l, r, b, a, color, front)
				l, r = a, b
			end
		end
		band(1, c.Coral)
		band(0.87, c.Orange)
		if not detached then
			band(0.59, c.Sun)
			band(0.29, c.Core)
		end
	end
	tongue(-0.22, 0.008, 0.21, 0.48 + 0.12 * math.sin(phase), -0.56, phase + 1, 0, false)
	tongue(0.23, 0.008, 0.2, 0.52 - 0.13 * math.sin(phase), 0.48, phase - 1, 0.02, false)
	tongue(0, 0, 0.36, 0.94 + 0.12 * math.cos(phase), 0.2, phase, 0.04, false)
	tongue(
		-0.25 + 0.1 * math.sin(phase),
		0.65 + frame * 0.105,
		0.059,
		0.19 - frame * 0.03,
		-0.6,
		phase,
		0.06,
		true
	)
	-- Tres chispas en fases distintas suben al ritmo del dibujo.
	for j = 0, 2 do
		local f = (frame + j) % 4
		local p = v(0.35 - 0.31 * j + 0.09 * math.cos(phase + j), 0.67 + j * 0.16 + f * 0.185, 0.07)
		local size = 0.042 - 0.006 * f
		local x, y = radial(phase * 0.45 + j, size), radial(phase * 0.45 + j + pi / 2, size)
		g:quad(
			p - x - y,
			p + x - y,
			p + x + y,
			p - x + y,
			if j == 1 then c.Orange elseif j == 2 then c.Coral else c.Sun,
			front
		)
	end
end

-- Una franja por sector permite omitir las secciones sin suelo.
local function arc(g, sectors)
	local steps = if sectors == 1 then 48 else 8
	local function p(i, r, h)
		local a = (i / steps - 0.5) * 2 * pi / sectors
		return v(math.sin(a) * r, h, math.cos(a) * r)
	end
	local function band(i, inner, outer, color, height)
		g:quad(
			p(i, inner, height),
			p(i, outer, height),
			p(i + 1, outer, height),
			p(i + 1, inner, height),
			color,
			up
		)
	end
	for i = 0, steps - 1 do
		band(i, 0.978, 1, c.Coral, 0)
		band(i, 0.956, 0.978, c.Sun, 0.001)
		band(i, 0.925, 0.956, c.Orange, 0)
		local function edge(j)
			return p(j, 0.863 + 0.039 * math.cos(j * pi / 4), -0.001)
		end
		g:quad(edge(i), p(i, 0.925, -0.001), p(i + 1, 0.925, -0.001), edge(i + 1), c.Ember, up)
		if i % 8 < 5 then
			band(i, 0.78, 0.795, c.Orange, 0)
		end
	end
end

-- La estrella interior y los rayos salen de una sola malla orientada a cámara.
local function star(g)
	local lengths = { 0.83, 0.55, 1.06, 0.61, 0.78, 0.51, 0.9, 0.52, 0.64, 0.38, 0.53, 0.34, 0.61 }
	for i, len in lengths do
		local step = 2 * pi / #lengths
		local a = (i - 1) * step
		local function layer(scale, z, color)
			local o = v(0, 0, z)
			local l = o + radial(a - step / 2, 0.285 * scale)
			local r = o + radial(a + step / 2, 0.285 * scale)
			g:quad(o, l, o + radial(a, len * scale), r, color, front)
		end
		layer(1, 0, c.Coral)
		layer(0.87, 0.012, c.Orange)
		layer(0.69, 0.024, c.Sun)
		layer(0.47, 0.036, c.Core)
		g:triangle(
			radial(a + 0.14, 0.65),
			radial(a + 0.2, 0.63),
			radial(a + 0.14, 0.96),
			c.Sun,
			front
		)
	end
end

-- Cortes de vidrio turquesa con bisel, cuadrados y reflejos de cuatro puntas.
local function glass(g)
	for i = 0, 6 do
		local a = i * 0.54 - 0.065
		local p = radial(a, 0.74 + 0.13 * math.sin(4 * i))
		local x = radial(a + 0.23, 0.147)
		local y = radial(a + pi / 2 + 0.23, 0.076)
		local function shard(s, z, tint)
			local o = p + front * z
			g:quad(
				o - x * s,
				o - y * s,
				o + (x - y * 0.45) * s,
				o + (x * 0.56 + y) * s,
				tint,
				front
			)
		end
		shard(1.18, 0, c.Ink)
		shard(1, 0.01, c.Glass)
		g:triangle(
			p + front * 0.02 - x,
			p + front * 0.02 + y * 0.5,
			p + front * 0.02 + x * 0.7,
			c.Shine,
			front
		)
		local o = radial(a + 0.28, 0.62 + 0.33 * math.cos(i * 7)) + front * 0.04
		for j = 0, 3 do
			g:triangle(
				o + radial(j * pi / 2, 0.08),
				o + radial(j * pi / 2 + pi / 2, 0.016),
				o - radial(j * pi / 2 + pi / 2, 0.016),
				c.Core,
				front
			)
		end
		for j = 1, 3 do
			local b = a + j * 0.14
			local q = radial(b, 0.61 + 0.31 * math.sin(i * 4 + j)) + front * 0.06
			local u, w = radial(b * 3, 0.018 * j ^ 0.5), radial(b * 3 + pi / 2, 0.018 * j ^ 0.5)
			g:quad(
				q - u - w,
				q + u - w,
				q + u + w,
				q - u + w,
				({ c.Coral, c.Orange, c.Sun })[j],
				front
			)
		end
	end
end

local drawings = {
	Arc = arc,
	Star = star,
	Glass = glass,
	Wave = function(g)
		arc(g, 1)
	end,
}
local function build(key)
	local g = Geometry.new()
	if not g then
		return nil
	end
	if type(key) == "number" then
		flame(g, key)
	else
		drawings[key](g, spec.Sectors)
	end
	local item = g:finish("Cel" .. tostring(key))
	if item then
		item.part.Material = Enum.Material.Neon
		item.part.Color = if key == "Glass" then spec.GlintTint else spec.FireTint
	end
	return item
end

local Art = {}
local loaded = false
function Art.prepare()
	if loaded then
		return true
	end
	local ready = true
	for _, key in { "Star", "Glass", "Wave", "Arc", 0, 1, 2, 3 } do
		if not Cache.ready(key, build) then
			ready = false
		end
	end
	loaded = ready
	return ready
end

-- El pivote se mantiene en el pie de cada dibujo aunque cambie su silueta.
function Art.take(key, parent)
	local item = Cache.take(key, 1)
	item.size = item.part.Size
	item.part.Transparency = 1
	item.part.Parent = parent
	return item
end

function Art.pose(item, frame, scale, fade)
	item.part.Size = item.size * scale
	item.part.CFrame = frame + frame:VectorToWorldSpace(item.offset.Position * scale)
	item.part.Transparency = fade or 0
end
return Art
