-- Dibujos planos de todos los efectos. Cada tinta ocupa caras completas, sin texturas ni
-- luces extra. Un molde se identifica por dibujo, paleta y variante, y se comparte.
-- Paleta: Coral es el contorno, Orange el cuerpo, Sun la luz, Core el centro y Ember la sombra.
local Weapons = script.Parent.Parent.Weapons
local Geometry = require(Weapons.Geometry)
local Cache = require(Weapons.MeshCache)
local tints = require(game.ReplicatedStorage.Shared.Config.Effects).Tints
local v = Vector3.new
local front = Vector3.zAxis
local up = Vector3.yAxis
local pi = math.pi
local sin, cos = math.sin, math.cos

local function radial(angle, radius)
	return v(cos(angle), sin(angle), 0) * radius
end

-- Valor estable entre 0 y 1: un molde sale siempre igual.
local function hash(n)
	return (sin(n * 127.1 + 11.7) * 43758.5453) % 1
end

local function disc(g, center, radius, z, color, sides)
	local o = center + front * z
	sides = sides or 14
	for i = 0, sides - 1 do
		g:triangle(
			o,
			o + radial(2 * pi * i / sides, radius),
			o + radial(2 * pi * (i + 1) / sides, radius),
			color,
			front
		)
	end
end

local function square(g, center, size, angle, color)
	local x, y = radial(angle, size), radial(angle + pi / 2, size)
	g:quad(center - x - y, center + x - y, center + x + y, center - x + y, color, front)
end

-- Destello de cuatro puntas.
local function glint(g, center, size, color)
	for j = 0, 3 do
		local side = radial(j * pi / 2 + pi / 2, size * 0.2)
		g:triangle(center + radial(j * pi / 2, size), center + side, center - side, color, front)
	end
end

-- Contorno rellenado desde su centro. Vale para cualquier figura visible desde él.
local function shape(g, frame, outline, scale, z, color)
	local o = frame * v(0, 0, z)
	for i, p in outline do
		local q = outline[i % #outline + 1]
		g:triangle(
			o,
			frame * v(p[1] * scale, p[2] * scale, z),
			frame * v(q[1] * scale, q[2] * scale, z),
			color,
			front
		)
	end
end

----------------------------------------------------------------------
-- Fuego
----------------------------------------------------------------------
-- Un fotograma tiene tres lenguas curvas y una brasa que se desprende.
-- La punta sigue a la base con retraso para dar el latigazo del fuego.
local function flame(g, c, frame)
	local phase = frame * pi / 2
	local function tongue(x, y, width, height, lean, angle, z, detached)
		local function point(t, side, scale)
			local u = t * scale
			local wave = sin(7 * u - angle) * 0.48 + sin(4 * u + angle) * 0.23
			local w = sin(pi * t ^ 0.48) * (1 - 0.28 * t)
			local bend = u * (lean + wave) + 0.16 * sin(9 * u - angle) * w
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
	tongue(-0.22, 0.008, 0.21, 0.48 + 0.12 * sin(phase), -0.56, phase + 1, 0, false)
	tongue(0.23, 0.008, 0.2, 0.52 - 0.13 * sin(phase), 0.48, phase - 1, 0.02, false)
	tongue(0, 0, 0.36, 0.94 + 0.12 * cos(phase), 0.2, phase, 0.04, false)
	tongue(
		-0.25 + 0.1 * sin(phase),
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
		square(
			g,
			v(0.35 - 0.31 * j + 0.09 * cos(phase + j), 0.67 + j * 0.16 + f * 0.185, 0.07),
			0.042 - 0.006 * f,
			phase * 0.45 + j,
			if j == 1 then c.Orange elseif j == 2 then c.Coral else c.Sun
		)
	end
end

----------------------------------------------------------------------
-- Suelo. Un molde por sector permite omitir las secciones sin apoyo.
----------------------------------------------------------------------
local function sector(sectors)
	local steps = if sectors == 1 then 48 else 64 / sectors
	return steps,
		function(i, r, h)
			local a = (i / steps - 0.5) * 2 * pi / sectors
			return v(sin(a) * r, h, cos(a) * r)
		end
end

local function arc(g, c, sectors)
	local steps, p = sector(sectors)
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
			return p(j, 0.863 + 0.039 * cos(j * pi / 4), -0.001)
		end
		g:quad(edge(i), p(i, 0.925, -0.001), p(i + 1, 0.925, -0.001), edge(i + 1), c.Ember, up)
		if i % 8 < 5 then
			band(i, 0.78, 0.795, c.Orange, 0)
		end
	end
end

-- Charco de borde ondulado. El contorno coincide al juntar los sectores.
local function pool(g, c, sectors)
	local steps, p = sector(sectors)
	local function edge(j, radius, wave, turn, height)
		return p(j, radius + wave * cos(j * pi / 4 + turn), height)
	end
	local function band(i, inner, outer, wave, turn, height, color)
		local center = v(0, height, 0)
		local a, b = edge(i, outer, wave, turn, height), edge(i + 1, outer, wave, turn, height)
		if inner == 0 then
			g:triangle(center, a, b, color, up)
		else
			g:quad(
				edge(i, inner, wave, turn, height),
				a,
				b,
				edge(i + 1, inner, wave, turn, height),
				color,
				up
			)
		end
	end
	for i = 0, steps - 1 do
		band(i, 0, 0.955, 0.045, 0, 0, c.Coral)
		band(i, 0, 0.9, 0.045, 0, 0.002, c.Orange)
		band(i, 0.74, 0.79, 0.05, 1.4, 0.004, c.Sun)
		band(i, 0, 0.5, 0.06, 2.6, 0.004, c.Ember)
		band(i, 0.4, 0.43, 0.05, 0.6, 0.006, c.Orange)
		if i % 8 < 3 then
			band(i, 0.84, 0.87, 0.045, 0, 0.006, c.Core)
		end
	end
end

-- La burbuja crece, brilla y revienta en gotas.
local function bubble(g, c, frame)
	if frame == 3 then
		for j = 0, 6 do
			local a = pi * (0.06 + 0.88 * j / 6)
			local size = 0.055 + 0.05 * hash(j)
			local p = radial(a, 0.62 + 0.2 * hash(j + 9))
			disc(g, p, size * 1.45, 0, c.Coral, 8)
			disc(g, p, size, 0.02, if j % 2 == 0 then c.Sun else c.Core, 8)
		end
		return
	end
	local r = ({ 0.24, 0.42, 0.52 })[frame + 1]
	local o = v(0, r * 0.62, 0)
	disc(g, o, r * 1.16, 0, c.Coral, 18)
	disc(g, o, r, 0.02, c.Orange, 18)
	disc(g, o + v(-0.06, 0.08, 0) * r, r * 0.76, 0.03, c.Sun, 18)
	disc(g, o + v(0.12, -0.14, 0) * r, r * 0.66, 0.04, c.Orange, 18)
	disc(g, o + v(-0.42, 0.42, 0) * r, r * 0.17, 0.05, c.Core, 8)
	-- Dos burbujas pequeñas en fases distintas.
	for j = 0, 1 do
		local f = (frame + j * 2) % 3
		local p = v(0.62 * (j * 2 - 1), 0.12 + f * 0.24, 0.05)
		disc(g, p, 0.13 - f * 0.025, 0, c.Coral, 9)
		disc(g, p, 0.09 - f * 0.02, 0.02, c.Sun, 9)
	end
end

----------------------------------------------------------------------
-- Golpe
----------------------------------------------------------------------
-- La estrella interior y los rayos salen de una sola malla orientada a cámara.
local function star(g, c, points)
	for i = 1, points do
		local step = 2 * pi / points
		local a = (i - 1) * step
		local len = (if i % 2 == 1 then 0.78 else 0.5) + 0.3 * (hash(i + points) - 0.35)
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

-- Salpicadura redondeada para lo líquido y el gas.
local function splat(g, c, points)
	local function layer(scale, z, color)
		disc(g, Vector3.zero, 0.34 * scale, z, color, 18)
		for i = 1, points do
			local a = i * 2 * pi / points + 0.25 * hash(i)
			local len = 0.52 + 0.38 * hash(i + points)
			local size = (0.075 + 0.06 * hash(i * 3)) * scale
			local o, tip = v(0, 0, z), radial(a, len) + front * z
			local wide = radial(a + pi / 2, 0.15 * scale)
			local thin = radial(a + pi / 2, size * 0.5)
			local root = o + radial(a, 0.25)
			g:quad(root - wide, root + wide, tip + thin, tip - thin, color, front)
			disc(g, radial(a, len), size, z, color, 9)
		end
	end
	layer(1.18, 0, c.Coral)
	layer(1, 0.012, c.Orange)
	layer(0.66, 0.024, c.Sun)
	disc(g, v(-0.05, 0.05, 0), 0.15, 0.036, c.Core, 12)
end

-- Nube de cómic en cinco tiempos: fogonazo, bola, jirones, restos y motas.
-- El centro se abre pronto para no tapar la jugada. Cada jirón conserva su sitio al encoger.
local blooms = {
	{ Lobes = 5, Reach = 0.26, Size = 0.24, Heart = 0.34 },
	{ Lobes = 8, Reach = 0.58, Size = 0.3, Heart = 0.5 },
	{ Tufts = 5, Reach = 0.66, Size = 0.25, Span = 0.27 },
	{ Tufts = 5, Reach = 0.8, Size = 0.15, Span = 0.2 },
	{ Tufts = 5, Reach = 0.92, Size = 0.07, Span = 0.13 },
}
local tuft = { 0.5, 0.95, 1.1, 0.8, 0.42 } -- Grosor a lo largo del jirón.
local function boom(g, c, frame)
	local bloom = blooms[frame + 1]
	local list = {}
	for i = 1, bloom.Lobes or 0 do
		local a = (i + 0.55 * hash(i + frame * 3)) * 2 * pi / bloom.Lobes
		table.insert(list, {
			at = radial(a, bloom.Reach * (0.78 + 0.36 * hash(i * 5 + frame))),
			size = bloom.Size * (0.66 + 0.7 * hash(i * 7 + frame)),
		})
	end
	for i = 1, bloom.Tufts or 0 do
		local a = (i + 0.4 * hash(i)) * 2 * pi / bloom.Tufts
		local big = 0.72 + 0.5 * hash(i * 3)
		for j, thick in tuft do
			-- El borde interior queda liso y el exterior abombado.
			local size = bloom.Size * big * thick
			table.insert(list, {
				at = radial(a + (j - 3) * bloom.Span * big, bloom.Reach + size * 0.55),
				size = size,
			})
		end
	end
	local function layer(grow, scale, shift, z, color)
		for _, lobe in list do
			disc(g, lobe.at + shift * lobe.size, lobe.size * scale + grow, z, color)
		end
		if bloom.Heart then
			disc(g, Vector3.zero, bloom.Heart * scale + grow, z, color, 20)
		end
	end
	if bloom.Heart then
		layer(0.05, 1, Vector3.zero, 0, c.Coral)
		layer(0, 1, Vector3.zero, 0.02, c.Orange)
		layer(0, 0.66, v(-0.14, 0.2, 0), 0.04, c.Sun)
		disc(g, v(-0.02, 0.03, 0), bloom.Heart * 0.6, 0.06, c.Core, 20)
		return
	end
	layer(0.03, 1, Vector3.zero, 0, c.Coral)
	layer(0, 1, Vector3.zero, 0.02, if frame == 2 then c.Orange else c.Ember)
	if frame == 2 then
		layer(0, 0.62, v(-0.1, 0.22, 0), 0.04, c.Sun)
	elseif frame == 3 then
		layer(0, 0.55, v(-0.12, 0.28, 0), 0.04, c.Orange)
	end
end

-- Bocanada suelta. Sirve para el humo de los cohetes y para el gas.
local function puff(g, c, frame)
	local function layer(scale, grow, shift, z, color)
		disc(g, shift, 0.46 * scale + grow, z, color, 18)
		for i = 0, 5 do
			local a = i * pi / 3 + frame * 0.35
			local size = 0.27 + 0.1 * hash(i + frame * 7)
			disc(g, radial(a, 0.5) * v(1, 0.8, 0) + shift, size * scale + grow, z, color)
		end
	end
	layer(1, 0.05, Vector3.zero, 0, c.Coral)
	layer(1, 0, Vector3.zero, 0.02, c.Orange)
	layer(0.74, 0, v(-0.05, 0.1, 0), 0.04, c.Sun)
	disc(g, v(-0.24, 0.32, 0), 0.13, 0.06, c.Core, 10)
end

----------------------------------------------------------------------
-- Piezas que salen despedidas. Cada familia tiene su silueta.
----------------------------------------------------------------------
local function gear(teeth, inner)
	local list = {}
	for i = 0, teeth * 4 - 1 do
		local p = radial((i + 0.5) * pi / teeth / 2, if i % 4 < 2 then 1 else inner)
		list[i + 1] = { p.X, p.Y }
	end
	return list
end
local drop = {}
for i = 0, 13 do
	local a = i * 2 * pi / 14
	drop[i + 1] = { sin(a) * (0.62 - 0.3 * cos(a)), cos(a) * (if cos(a) > 0 then 1.15 else 0.72) }
end
local round = {}
for i = 0, 11 do
	local p = radial(i * pi / 6, 0.85)
	round[i + 1] = { p.X, p.Y }
end
local outlines = {
	Fin = { { -0.9, -0.7 }, { 0.9, -0.7 }, { 0.45, 0.15 }, { 0.1, 1 }, { -0.5, 0.5 } },
	Chevron = { { -1, -0.8 }, { 0, -0.25 }, { 1, -0.8 }, { 1, 0.15 }, { 0, 0.95 }, { -1, 0.15 } },
	Dart = { { -0.42, -0.8 }, { 0.42, -0.8 }, { 0.5, 0.1 }, { 0, 1.25 }, { -0.5, 0.1 } },
	Plate = { { -0.85, -0.75 }, { 0.75, -0.85 }, { 0.85, 0.75 }, { -0.75, 0.85 } },
	Split = { { 0, -1 }, { 0.72, 0 }, { 0, 1 }, { -0.72, 0 } },
	Sensor = gear(6, 0.68),
	Sight = gear(4, 0.42),
	Drop = drop,
	Flame = drop,
	Vapor = round,
	Glass = { { -1, 0 }, { 0, -0.52 }, { 1, -0.24 }, { 0.56, 0.52 } },
}

-- Rayo y piel de plátano no se ven enteros desde su centro: se dibujan por tramos.
local strips = {
	Bolt = function(t)
		local side = ({ 0.1, 0.62, -0.42, 0.18 })[t * 3 + 1]
		return side, t * 2.3 - 1.1, 0.42 * (1 - t) + 0.06
	end,
	Peel = function(t)
		local a = (t - 0.5) * 2.5
		return sin(a) * 1.05, cos(a) * 1.05 - 0.62, 0.36 * sin(pi * (0.08 + 0.84 * t))
	end,
}
strips.Crack = strips.Bolt

-- El ancho de la piel sigue la normal del arco. El del rayo, la horizontal.
local function strip(g, frame, kind, size, width, grow, z, color)
	local steps = if kind == "Peel" then 8 else 3
	local l, r
	for i = 0, steps do
		local t = i / steps
		local x, y, w = strips[kind](t)
		local n = if kind == "Peel" then radial(pi / 2 - (t - 0.5) * 2.5, 1) else Vector3.xAxis
		local o = v(x * size, y * size, z)
		local reach = n * (w * size * width + grow)
		local a, b = frame * (o - reach), frame * (o + reach)
		if l then
			g:quad(l, r, b, a, color, front)
		end
		l, r = a, b
	end
end

local function pieces(g, c, kind)
	for i = 0, 6 do
		local a = i * 2 * pi / 7 - 0.065
		local at = radial(a, 0.74 + 0.13 * sin(4 * i))
		local frame = CFrame.new(at)
			* CFrame.Angles(0, 0, a - pi / 2 + 0.7 * (hash(i) - 0.5))
			* CFrame.new(0, 0, i * 0.004)
		local s = 0.105 + 0.045 * hash(i + 3)
		if strips[kind] then
			strip(g, frame, kind, s, 1, 0.02, 0, c.Ink)
			strip(g, frame, kind, s, 1, 0, 0.01, i % 2 == 0 and c.Piece or c.Sun)
			strip(g, frame, kind, s, 0.4, 0, 0.02, c.Shine)
		elseif kind == "Loop" then
			disc(g, at, s * 1.2, 0, c.Ink, 14)
			disc(g, at, s, 0.01, i % 2 == 0 and c.Piece or c.Orange, 14)
			disc(g, at, s * 0.55, 0.02, c.Ink, 12)
			disc(g, at, s * 0.36, 0.03, c.Core, 10)
		else
			local outline = outlines[kind] or outlines.Fin
			local body = if i % 2 == 0 or kind == "Glass" then c.Piece else c.Orange
			shape(g, frame, outline, s * 1.24, 0, c.Ink)
			shape(g, frame, outline, s, 0.01, body)
			if kind == "Sensor" or kind == "Sight" then
				disc(g, at, s * 0.3, 0.02, c.Ink, 10)
			else
				shape(
					g,
					frame * CFrame.new(-s * 0.16, s * 0.14, 0),
					outline,
					s * 0.5,
					0.02,
					c.Shine
				)
			end
		end
		glint(g, radial(a + 0.28, 0.62 + 0.33 * cos(i * 7)) + front * 0.04, 0.08, c.Core)
		for j = 1, 3 do
			local b = a + j * 0.2
			square(
				g,
				radial(b, 0.61 + 0.31 * sin(i * 4 + j)) + front * 0.06,
				0.018 * j ^ 0.5,
				b * 3,
				({ c.Coral, c.Orange, c.Sun })[j]
			)
		end
	end
end

----------------------------------------------------------------------
-- Disparos. +Y apunta hacia donde sale la bala.
----------------------------------------------------------------------
local function flash(g, c)
	local spikes = {
		{ 0, 1, 0.2 },
		{ 0.62, 0.62, 0.15 },
		{ -0.55, 0.66, 0.15 },
		{ 1.25, 0.42, 0.13 },
		{ -1.3, 0.4, 0.13 },
	}
	local function layer(scale, z, color)
		disc(g, v(0, 0.1, 0), 0.2 * scale, z, color, 12)
		for _, s in spikes do
			local a = pi / 2 - s[1]
			local base = v(0, 0.1, z)
			local side = radial(a + pi / 2, s[3] * scale)
			g:quad(
				base,
				base + radial(a, s[2] * 0.3 * scale) - side,
				base + radial(a, s[2] * scale),
				base + radial(a, s[2] * 0.3 * scale) + side,
				color,
				front
			)
		end
	end
	layer(1, 0, c.Coral)
	layer(0.84, 0.012, c.Orange)
	layer(0.62, 0.024, c.Sun)
	layer(0.38, 0.036, c.Core)
end

local function hit(g, c)
	star(g, c, 7)
	for i = 0, 5 do
		local a = i * pi / 3 + 0.4
		square(
			g,
			radial(a, 0.8 + 0.3 * hash(i)) + front * 0.05,
			0.055 + 0.03 * hash(i + 4),
			a * 2,
			if i % 2 == 0 then c.Orange else c.Sun
		)
	end
end

-- Trazo afilado de longitud 1 hacia -Z, con la cara hacia +Y.
local function trace(g, c)
	local function band(width, first, last, height, color)
		local shoulder = first + (last - first) * 0.88
		local function p(x, z)
			return v(x * width / 2, height, -z)
		end
		g:triangle(p(0, first), p(-1, shoulder), p(1, shoulder), color, up)
		g:triangle(p(0, last), p(-1, shoulder), p(1, shoulder), color, up)
	end
	band(1, 0, 1, 0, c.Coral)
	band(0.72, 0.12, 0.985, 0.02, c.Orange)
	band(0.36, 0.3, 0.96, 0.04, c.Core)
end

local drawings = {
	Flame = flame,
	Arc = arc,
	Pool = pool,
	Bubble = bubble,
	Star = star,
	Splat = splat,
	Boom = boom,
	Puff = puff,
	Pieces = pieces,
	Flash = flash,
	Hit = hit,
	Trace = trace,
}

local function build(key)
	local g = Geometry.new()
	if not g then
		return nil
	end
	drawings[key.kind](g, key.colors, key.variant)
	local item = g:finish("Cel" .. key.kind)
	if item then
		item.part.Material = Enum.Material.Neon
		item.part.Color = tints[key.kind] or tints.Default
	end
	return item
end

local Art = {}
local keys = {}

-- La misma combinación devuelve siempre la misma clave, que es la del molde.
function Art.key(kind, colors, variant)
	local group = keys[colors]
	if not group then
		group = {}
		keys[colors] = group
	end
	local id = kind .. tostring(variant)
	if not group[id] then
		group[id] = setmetatable({ kind = kind, colors = colors, variant = variant }, {
			__tostring = function()
				return id
			end,
		})
	end
	return group[id]
end

function Art.frames(kind, colors, last)
	local list = {}
	for i = 0, last do
		list[i] = Art.key(kind, colors, i)
	end
	return list
end

-- Encola lo que falte e indica si todo está listo.
function Art.ready(...)
	local ready = true
	for _, key in { ... } do
		if key.kind then
			ready = Cache.ready(key, build) and ready
		else
			for _, frame in key do
				ready = Cache.ready(frame, build) and ready
			end
		end
	end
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

function Art.hide(item)
	if item.part.Transparency < 1 then
		item.part.Transparency = 1
	end
end

-- Mira a la cámara con +Y en la dirección dada. El segundo valor es cuánto se ve de lado.
function Art.along(position, direction)
	local rotation = workspace.CurrentCamera.CFrame.Rotation
	local flat = rotation:VectorToObjectSpace(direction)
	return CFrame.new(position) * rotation * CFrame.Angles(0, 0, math.atan2(-flat.X, flat.Y)),
		math.min(1, math.sqrt(flat.X ^ 2 + flat.Y ^ 2))
end
return Art
