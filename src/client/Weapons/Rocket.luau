-- Misil de VAIVÉN. La carcasa y el proyectil comparten el origen de la recámara.
local Geometry = require(script.Parent.Geometry)
local rgb = Color3.fromRGB
local ivory, cream, gold = rgb(255, 243, 209), rgb(216, 200, 168), rgb(255, 182, 24)
local coral, red, wine = rgb(255, 89, 72), rgb(225, 49, 48), rgb(131, 31, 46)
local navy, ink, steel = rgb(40, 54, 83), rgb(16, 24, 43), rgb(105, 128, 154)
local mint, teal = rgb(36, 228, 203), rgb(9, 143, 151)
local white = rgb(255, 255, 245)
local Rocket = {}

local function frame(x, y, z, roll)
	return CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(roll or 0))
end

-- Cuatro estabilizadores de canto biselado, visibles también de espaldas.
local function fins(g, x, r, height, length, width)
	for i = 0, 3 do
		local base = CFrame.Angles(i * math.pi / 2, 0, 0) * CFrame.new(x, r, 0)
		g:prism(
			{ { 0, 0 }, { -0.05, height }, { length * 0.46, height }, { length, 0 } },
			width,
			teal,
			base
		)
		g:prism({
			{ 0.02, 0 },
			{ -0.01, height * 0.92 },
			{ length * 0.44, height * 0.92 },
			{
				length * 0.9,
				0,
			},
		}, width + 0.012, mint, base)
	end
end

-- Franja que gira alrededor del tubo antes de la abrazadera frontal.
local function stripe(g, side)
	local function point(x, t)
		return Vector3.new(x, 0.51 * math.sin(t), side * 0.51 * math.cos(t))
	end
	-- Cada fila da los dos cantos de la cinta (posición longitudinal y ángulo).
	local path = {
		{ -0.58, -0.07, -0.58, 0.24 },
		{ 0.77, -0.07, 0.77, 0.24 },
		{ 1.09, -0.01, 0.94, 0.275 },
		{ 1.24, 0.23, 1.03, 0.42 },
		{ 1.29, 0.54, 1.05, 0.54 },
		{ 1.29, 0.86, 1.05, 0.86 },
		{ 1.29, 1.19, 1.05, 1.19 },
		{ 1.29, math.pi / 2, 1.05, math.pi / 2 },
	}
	local function edge(i)
		local p = path[i]
		return point(p[1], p[2]), point(p[3], p[4])
	end
	for i = 2, #path do
		local a, b = edge(i - 1)
		local c, d = edge(i)
		g:quad(a, c, d, b, gold, a - Vector3.xAxis * a.X)
	end
end

function Rocket.launcher()
	local g = Geometry.new()
	if not g then
		return nil
	end
	-- Escape oscuro, boquilla roja, camisa marfil y ánima hueca.
	g:turn({
		{ -1.52, 0 },
		{ -1.52, 0.25, ink },
		{ -1.64, 0.3, wine },
		{ -1.64, 0.37, coral },
		{ -1.6, 0.415, red },
		{ -1.43, 0.415, coral },
		{ -1.4, 0.38, wine },
		{ -0.7, 0.49, ivory },
		{ -0.7, 0.52, navy },
		{ -0.665, 0.55, steel },
		{ -0.55, 0.55, steel },
		{ -0.52, 0.5, navy },
		{ 1.38, 0.5, ivory },
		{ 1.38, 0.54, wine },
		{ 1.43, 0.6, coral },
		{ 1.66, 0.6, red },
		{ 1.71, 0.55, coral },
		{ 1.71, 0.44, red },
		{ 1.65, 0.394, wine },
		{ 1.32, 0.394, ink },
		{ 1.32, 0, navy },
	}, 16)
	fins(g, -1.39, 0.39, 0.36, 0.63, 0.085)
	stripe(g, 1)
	stripe(g, -1)
	-- Asa superior y riel inferior.
	local bar = { { -0.5, -0.5 }, { 0.5, -0.5 }, { 0.5, 0.5 }, { -0.5, 0.5 } }
	local function box(x, y, w, h, d, color, angle)
		local points = {}
		for i, p in bar do
			points[i] = { p[1] * w, p[2] * h }
		end
		g:prism(points, d, color, frame(x, y, 0, angle))
	end
	box(-0.02, 0.62, 0.13, 0.41, 0.17, steel, -22)
	box(0.86, 0.62, 0.13, 0.41, 0.17, steel, 22)
	box(0.42, 0.79, 0.79, 0.13, 0.18, steel)
	box(0.42, 0.8, 0.62, 0.19, 0.23, navy)
	box(0.24, -0.53, 1.18, 0.16, 0.34, ink)
	g:prism({ { -0.23, -0.54 }, { 0.23, -0.54 }, { -0.015, -1.3 }, { -0.39, -1.22 } }, 0.34, navy)
	box(-0.095, -0.91, 0.22, 0.53, 0.355, ink, -16)
	box(-0.21, -1.28, 0.47, 0.12, 0.39, navy, -13)
	box(0.35, -0.92, 0.53, 0.065, 0.14, navy)
	box(0.62, -0.75, 0.065, 0.39, 0.14, navy, -14)
	box(0.36, -0.71, 0.08, 0.23, 0.1, coral, 16)
	box(1.1, -0.38, 0.39, 0.24, 0.73, cream)
	box(1.1, -0.54, 0.38, 0.15, 0.36, navy)
	box(1.1, -0.88, 0.25, 0.66, 0.26, ink)
	for i = 0, 3 do
		box(1.1, -0.69 - i * 0.16, 0.3, 0.115, 0.31, navy)
	end
	return g:finish("Lanzador")
end

-- Ojos y dientes son superficies de color sobre la ojiva, sin decals ni GUI.
local function grin(g, side)
	local function p(x, y, h)
		local radius = 0.374 - (x - 1.70) * 0.26 - math.max(0, x - 2.13) * 0.26
		return Vector3.new(x, y, side * (math.sqrt(math.max(0, radius ^ 2 - y ^ 2)) + h))
	end
	local normal = Vector3.zAxis * side
	local function polygon(points, tint, depth)
		for i = 2, #points - 1 do
			local a, b, c = points[1], points[i], points[i + 1]
			g:triangle(
				p(a[1], a[2], depth),
				p(b[1], b[2], depth),
				p(c[1], c[2], depth),
				tint,
				normal
			)
		end
	end
	polygon(
		{ { 1.79, 0.227 }, { 2.17, 0.081 }, { 2.064, 0.011 }, { 1.96, 0.01 }, { 1.86, 0.066 } },
		ink,
		0.022
	)
	polygon(
		{ { 1.843, 0.174 }, { 2.12, 0.075 }, { 2.04, 0.03 }, { 1.957, 0.035 }, { 1.886, 0.08 } },
		white,
		0.035
	)
	polygon({ { 1.985, 0.13 }, { 2.09, 0.091 }, { 2.062, 0.061 }, { 2.019, 0.062 } }, ink, 0.043)
	local xs = { 1.775, 1.86, 1.965, 2.065, 2.16, 2.246, 2.33 }
	local upper = { -0.016, -0.067, -0.106, -0.119, -0.118, -0.093, -0.045 }
	local lower = { -0.016, -0.184, -0.237, -0.232, -0.201, -0.144, -0.045 }
	for i = 1, #xs - 1 do
		local j = i + 1
		g:quad(
			p(xs[i], upper[i], 0.02),
			p(xs[j], upper[j], 0.02),
			p(xs[j], lower[j], 0.02),
			p(xs[i], lower[i], 0.02),
			ink,
			normal
		)
		if i > 1 and i < 6 then
			local a, b = xs[i], xs[j]
			polygon({
				{ a + 0.006, upper[i] - 0.012 },
				{ b - 0.006, upper[j] - 0.012 },
				{ (a + b) / 2, (lower[i] + lower[j]) / 2 + 0.019 },
			}, white, 0.034)
		end
		if i > 2 and i < 6 then
			polygon({
				{ xs[i] - 0.036, lower[i] + 0.03 },
				{ xs[i] + 0.034, lower[i] + 0.023 },
				{
					xs[i],
					upper[i] - 0.021,
				},
			}, ivory, 0.04)
		end
	end
end

function Rocket.missile()
	local g = Geometry.new()
	if not g then
		return nil
	end
	g:turn({
		{ -0.22, 0 },
		{ -0.22, 0.19, ink },
		{ -0.18, 0.22, steel },
		{ 0.11, 0.22, navy },
		{ 0.18, 0.29, gold },
		{ 1.27, 0.29, ivory },
		{ 1.27, 0.34, navy },
		{ 1.5, 0.34, gold },
		{ 1.5, 0.37, wine },
		{ 1.7, 0.374, red },
		{ 2.13, 0.262, coral },
		{ 2.39, 0.127, coral },
		{ 2.5, 0, red },
	}, 16)
	fins(g, -0.11, 0.2, 0.17, 0.48, 0.055)
	grin(g, 1)
	grin(g, -1)
	return g:finish("Misil")
end

return Rocket
