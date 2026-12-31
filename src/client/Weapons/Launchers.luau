-- Lanzadores originales de VAIVÉN. Las puntas van en una segunda malla móvil.
local P = require(script.Parent.Kit).paint
local v = Vector3.new
local rgb = Color3.fromRGB
local L = {}

-- Alojamiento con una pestaña de color en la parte posterior y la boca hueca.
local function shell(g, case, trim, ring, r)
	g:profile({
		{ -1.63, 0 },
		{ -1.63, r * 0.62, P.ink },
		{ -1.67, r * 0.75, trim },
		{ -1.67, r, P.navy },
		{ -1.6, r * 1.07, trim },
		{ -1.38, r * 1.07, trim },
		{ -1.35, r, P.ink },
		{ 1.28, r, case },
		{ 1.28, r * 1.14, ring },
		{ 1.36, r * 1.2, ring },
		{ 1.63, r * 1.2, trim },
		{ 1.68, r * 1.1, ring },
		{ 1.68, r * 0.87, trim },
		{ 1.53, r * 0.83, P.ink },
		{ 1.53, 0, P.ink },
	}, 12)
end

local function band(g, x, w, r, c)
	g:profile({ { x, r - 0.06 }, { x, r, c }, { x + w, r, c }, { x + w, r - 0.06, c } }, 12)
end

function L.Bazooka(g)
	local green = rgb(66, 126, 116)
	local pale = rgb(123, 182, 147)
	shell(g, green, P.navy, pale, 0.64)
	g:grip(0, -0.59, green)
	g:box(1, -0.97, 0, 0.29, 0.79, 0.31, P.navy)
	for i = 0, 3 do
		g:box(1, -0.8 - i * 0.16, 0, 0.33, 0.09, 0.34, green)
	end
	g:handle(0.22, 0.62, 1.22, pale)
	band(g, -1.19, 0.12, 0.68, P.gold)
	band(g, 1.02, 0.11, 0.68, P.gold)
	band(g, -0.93, 0.54, 0.67, P.ink)
	for i = 0, 11, 2 do
		local function p(x, j)
			local t = j * math.pi / 6
			return v(x, 0.678 * math.sin(t), 0.678 * math.cos(t))
		end
		g.mesh:quad(
			p(-0.92, i),
			p(-0.4, i + 1),
			p(-0.4, i + 2),
			p(-0.92, i + 1),
			P.gold,
			p(0, i + 1)
		)
	end
	g:dial(0.31, 0, 0.66, 0.32, P.silver)
end

function L.BazookaTip(g)
	g:profile({
		{ 1.47, 0 },
		{ 1.47, 0.5, P.wine },
		{ 1.73, 0.5, P.gold },
		{ 2.04, 0.465, P.coral },
		{ 2.28, 0.32, P.red },
		{ 2.36, 0.23, P.red },
		{ 2.5, 0.16, P.gold },
		{ 2.54, 0, P.yellow },
	}, 12)
	for _, s in { -1, 1 } do
		g:disc(1.92, 0.044, s * 0.48, 0.114, 0.034, P.white)
		g:disc(1.96, 0.025, s * 0.503, 0.057, 0.03, P.ink)
		g:box(1.925, 0.139, s * 0.51, 0.35, 0.082, 0.032, P.ink, -20)
		g:box(1.94, -0.159, s * 0.462, 0.21, 0.043, 0.052, P.wine, 18)
	end
end

function L.Broken(g)
	local rust = rgb(181, 78, 52)
	local sand = rgb(192, 139, 106)
	shell(g, sand, rust, P.cream, 0.59)
	band(g, -1.17, 0.09, 0.62, P.slate)
	band(g, -0.35, 0.48, 0.64, rust)
	band(g, 0.23, 0.24, 0.63, P.gold)
	g:grip(0, -0.54, P.navy)
	g:box(-0.1, -0.97, 0, 0.425, 0.24, 0.38, P.gold, 9)
	g:box(1.14, -0.89, 0, 0.32, 0.78, 0.3, P.leather, -12)
	for i = 1, 4 do
		g:box(1.23 - 0.03 * i, -0.61 - i * 0.15, 0, 0.36, 0.085, 0.36, P.wood, 7)
	end
	for _, s in { -1, 1 } do
		g.mesh:prism(
			{ { -1.077, -0.17 }, { -0.76, 0.29 }, { -0.45, -0.17 } },
			0.055,
			P.gold,
			CFrame.new(0, 0, 0.59 * s)
		)
		g:box(-0.76, 0.035, 0.625 * s, 0.052, 0.16, 0.05, P.ink)
		g:box(-0.76, -0.105, 0.625 * s, 0.052, 0.052, 0.05, P.ink)
		for _, x in { -0.18, 0.84 } do
			g:disc(x, 0.05, s * 0.63, 0.092, 0.085, P.slate, 6)
			g:box(x, 0.05, s * 0.68, 0.11, 0.022, 0.012, P.ink, 45)
		end
		g:box(0.58, 0, s * 0.59, 0.19, 1.04, 0.07, P.gold, -26)
	end
	g:coil(-0.42, 0.68, 0, 0.67, 0.135, 3, P.gold)
	g:box(0.88, 0.65, 0, 0.09, 0.32, 0.1, P.steel, 22)
	g:box(0.82, 0.8, 0, 0.22, 0.09, 0.19, P.slate, 22)
end

function L.BrokenTip(g)
	for i, c in { P.red, P.gold, P.blue, P.mint } do
		local y, z = (i <= 2 and 1 or -1) * 0.2, (i % 2 == 0 and 1 or -1) * 0.2
		local x = 1.88 + i * 0.065
		g:profile({
			{ 1.48, 0.15 },
			{ 1.71, 0.16, P.white },
			{ 1.79, 0.16, P.gold },
			{ x, 0.155, c },
			{
				x + 0.29,
				0,
				c,
			},
		}, 7, y, z)
	end
end

function L.Seeker(g)
	shell(g, P.slate, P.plum, P.lilac, 0.53)
	g:grip(0, -0.5, P.slate, P.violet)
	g:box(1, -0.86, 0, 0.25, 0.78, 0.28, P.plum)
	g:box(1, -1.23, 0, 0.36, 0.13, 0.35, P.lilac)
	band(g, -1.19, 0.12, 0.56, P.violet)
	band(g, 0.05, 1.21, 0.544, P.white)
	g:box(-0.6, 0, 0, 0.85, 0.5, 1.13, P.steel)
	g:box(1.02, 0.53, 0, 0.35, 0.19, 0.29, P.plum)
	for _, s in { -1, 1 } do
		g:disc(0.55, 0, s * 0.55, 0.37, 0.09, P.navy, 12)
		g:disc(0.55, 0, s * 0.61, 0.31, 0.055, P.gold, 12)
		g:disc(0.55, 0, s * 0.66, 0.23, 0.06, P.teal, 12)
		g:disc(0.55, 0, s * 0.7, 0.18, 0.04, P.mint, 12)
		g:disc(0.49, 0.07, s * 0.73, 0.055, 0.02, P.white, 6)
		g:tube(v(1 + s * 0.1, 0.6, 0), v(1 + s * 0.16, 0.99, 0), 0.026, P.navy, 5)
	end
	g:box(-1.11, 0.76, 0, 0.05, 0.61, 0.05, P.steel, 17)
	g:box(-0.55, 0.57, 0, 0.51, 0.19, 0.41, P.violet)
end

function L.Dish(g)
	g:box(-0.55, 0.72, 0, 0.13, 0.32, 0.14, P.slate)
	g.mesh:turn({
		{ -0.14, 0 },
		{ -0.07, 0.25, P.steel },
		{ 0.1, 0.425, P.silver },
		{ 0.17, 0.425, P.navy },
		{ 0.17, 0.385, P.steel },
		{ 0.02, 0.21, P.white },
		{ -0.02, 0, P.silver },
	}, 10, CFrame.new(-0.54, 1.08, 0) * CFrame.Angles(0, 0, 0.52))
	g:tube(v(-0.54, 1.08, 0), v(-0.2, 1.27, 0), 0.035, P.navy, 6)
	g:disc(-0.2, 1.27, 0, 0.075, 0.13, P.mint, 7)
end

function L.SeekerTip(g)
	g:profile({
		{ 1.45, 0.3 },
		{ 1.83, 0.33, P.white },
		{ 1.92, 0.33, P.gold },
		{ 2.29, 0.09, P.violet },
		{
			2.35,
			0,
			P.lilac,
		},
	}, 10)
	g:box(1.77, 0, 0, 0.34, 0.082, 0.78, P.plum)
end

function L.MiniRockets(g)
	g:housing(0, 0, 0, 3.2, 0.89, 0.78, P.white)
	for _, s in { -1, 1 } do
		g:housing(s * 1.59, 0, 0, 0.21, 1, 0.9, P.mint)
		g:housing(s * 1.7, 0, 0, 0.04, 0.81, 0.7, P.navy)
		g:box(-0.78, 0.08, 0.394 * s, 1.01, 0.23, 0.025, P.teal)
		for i = 0, 2 do
			for _, j in { -1, 1 } do
				g:box(1.32 - i * 0.29, 0.12 * j, 0.398 * s, 0.13, 0.31, 0.02, P.teal, 36 * j)
			end
		end
	end
	g:grip(0, -0.42, P.teal)
	g:box(1.27, -0.75, 0, 0.27, 0.76, 0.33, P.teal, 9)
	g:box(1.28, -0.76, 0, 0.18, 0.52, 0.35, P.navy, 9)
	g:housing(0.11, 0, 0, 0.88, 1.02, 0.95, P.navy)
	for i = -1, 1 do
		g:upright(
			{ { 0.5, 0.092 }, { 0.59, 0.092, P.slate }, { 0.59, 0, P.slate } },
			7,
			0.12 + i * 0.24
		)
	end
	g:disc(0.1, -0.23, 0, 0.41, 1.38, P.gold, 12)
	for _, s in { -1, 1 } do
		g:disc(0.1, -0.23, 0.7 * s, 0.31, 0.05, P.brass, 10)
	end
end

function L.BounceRockets(g)
	g:profile({
		{ -1.53, 0 },
		{ -1.53, 0.47, P.red },
		{ -1.31, 0.47, P.coral },
		{ -1.29, 0.39, P.teal },
		{ -0.57, 0.39, P.white },
		{ -0.56, 0.44, P.red },
		{ -0.4, 0.44, P.coral },
		{ -0.4, 0.38, P.teal },
		{ 0.61, 0.38, P.mint },
	}, 10)
	g:grip(0, -0.36, P.white, P.slate)
	g:box(0.85, -0.69, 0, 0.27, 0.76, 0.31, P.coral)
	g:box(0.85, -0.72, 0, 0.15, 0.56, 0.33, P.navy)
	g:housing(0.73, 0, 0, 0.59, 0.98, 0.78, P.teal)
	g:box(0.81, 0.53, 0, 0.22, 0.14, 0.21, P.coral)
	g:box(0.08, 0, 0, 0.79, 0.15, 0.8, P.white)
	g:disc(0.74, 0, 0, 0.126, 0.84, P.red, 9)
	for _, y in { -0.229, 0.229 } do
		g:coil(1, y, 0, 0.81, 0.186, 4, P.gold)
		g:tube(v(0.91, y, 0), v(1.8, y, 0), 0.105, P.slate, 7)
	end
end

function L.DoubleTip(g, bounce)
	if bounce then
		g:housing(1.81, 0, 0, 0.21, 1, 0.48, P.coral)
	end
	for _, y in { -0.222, 0.222 } do
		if bounce then
			g:profile({
				{ 1.8, 0.178 },
				{ 1.97, 0.178, P.teal },
				{ 2.13, 0.178, P.white },
				{ 2.24, 0.141, P.coral },
				{ 2.32, 0, P.red },
			}, 8, y)
		else
			g:profile({
				{ 1.6, 0.149 },
				{ 1.87, 0.149, P.brass },
				{ 1.93, 0.145, P.red },
				{
					2.12,
					0,
					P.yellow,
				},
			}, 8, y)
		end
	end
end

-- Una sola ojiva ligera por proyectil, incluso en salvas.
function L.flight(g, color, length, r, accent)
	local a = length / 2
	g:profile({
		{ -a, 0 },
		{ -a, r * 0.77, P.ink },
		{ -a * 0.76, r, P.slate },
		{ a * 0.27, r, color },
		{ a * 0.4, r, accent },
		{ a * 0.8, r * 0.68, color },
		{ a, 0, accent },
	}, 8)
	for i = 0, 3 do
		g.mesh:prism({
			{ -a * 0.9, r * 0.6 },
			{ -a, r * 1.58 },
			{ -a * 0.53, r * 1.58 },
			{ -a * 0.2, r * 0.6 },
		}, r * 0.19, accent, CFrame.Angles(i * math.pi / 2, 0, 0))
	end
end

return L
