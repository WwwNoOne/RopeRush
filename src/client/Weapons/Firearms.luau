-- Armas de fuego. Las piezas móviles se agrupan por movimiento, no por tornillo.
local P = require(script.Parent.Kit).paint
local v = Vector3.new
local F = {}

function F.Uzi(g)
	g:housing(0.47, 0, 0, 1.84, 0.51, 0.44, P.navy)
	g:grip(0, -0.21, P.slate)
	g:box(0.4, 0.27, 0, 1.4, 0.09, 0.33, P.ink)
	g:box(-0.2, 0.36, 0, 0.14, 0.16, 0.2, P.steel)
	g:box(1.18, 0.32, 0, 0.09, 0.17, 0.12, P.slate)
	g:box(0.8, -0.55, 0, 0.31, 0.84, 0.31, P.gold, 12)
	g:box(0.96, -1.07, 0, 0.32, 0.41, 0.31, P.gold, 25)
	g:box(1.05, -1.25, 0, 0.42, 0.09, 0.38, P.brass, 25)
	for _, i in { -1, 1 } do
		g:box(0.82 + i * 0.063, -0.61, 0, 0.032, 0.68, 0.32, P.brass, 12)
		g:box(0.73, 0.057 * i, 0, 0.68, 0.038, 0.46, P.steel)
		g.mesh:prism(
			{ { -0.09, 0.16 }, { 0.16, 0.16 }, { -0.01, -0.04 } },
			0.025,
			P.coral,
			CFrame.new(0, 0, 0.224 * i)
		)
		g.mesh:prism(
			{ { 0.01, 0.05 }, { 0.23, 0.05 }, { -0.018, -0.19 } },
			0.025,
			P.red,
			CFrame.new(0, 0, 0.225 * i)
		)
	end
	g:housing(1.32, -0.065, 0, 0.54, 0.41, 0.49, P.slate)
	for i = 0, 3 do
		g:box(1.15 + i * 0.113, -0.127, 0, 0.038, 0.184, 0.5, P.ink, 8)
	end
	g:barrel(1.56, 2.1, 0.114, P.steel, 0, 0, P.navy)
	for i = 1, 3 do
		g:disc(1.61 + i * 0.105, 0, 0, 0.036, 0.24, P.ink, 6)
	end
	g:line(
		{ v(-0.41, 0.1, 0), v(-1.19, 0.1, 0), v(-1.19, -0.42, 0), v(-0.42, 0, 0) },
		0.048,
		P.steel
	)
	g:box(-1.22, -0.16, 0, 0.14, 0.72, 0.22, P.navy)
end

function F.Gatling(g)
	g:profile({
		{ -0.62, 0 },
		{ -0.62, 0.46, P.navy },
		{ -0.49, 0.57, P.slate },
		{ -0.36, 0.57, P.navy },
		{ -0.36, 0.55, P.coral },
		{ 0.85, 0.55, P.red },
		{ 0.93, 0.49, P.wine },
		{ 1, 0.49, P.navy },
		{ 1, 0, P.ink },
	}, 12)
	g:grip(0, -0.48, P.navy)
	g:handle(0.52, 0.51, 0.68, P.steel)
	g:line(
		{ v(-0.6, -0.16, 0), v(-0.95, -0.42, 0), v(-1.14, 0.39, 0), v(-0.64, 0.44, 0) },
		0.085,
		P.navy
	)
	g:box(-1.04, 0.04, 0, 0.2, 0.59, 0.23, P.slate, 14)
	g:box(-0.94, 0.46, 0, 0.43, 0.11, 0.22, P.red)
	g:dial(0.14, 0.12, 0.54, 0.235, P.gold)
	g:housing(0.29, -0.39, 0, 0.78, 0.53, 1.41, P.gold)
	for _, side in { -1, 1 } do
		for i = -1, 1 do
			for j = 0, 1 do
				g:disc(0.29 + i * 0.226, -0.49 + j * 0.21, side * 0.71, 0.075, 0.055, P.brass, 7)
			end
		end
	end
end

function F.Rotor(g)
	for i = 0, 5 do
		local a = math.pi * i / 3
		g:barrel(0.94, 3.47, 0.129, P.slate, 0.316 * math.cos(a), 0.316 * math.sin(a), P.navy)
	end
	for _, x in { 1.88, 3.04 } do
		g:profile({
			{ x, 0 },
			{ x, 0.494, P.brass },
			{ x + 0.19, 0.494, P.gold },
			{ x + 0.19, 0, P.brass },
		}, 12)
	end
end

function F.Shotgun(g)
	g.mesh:prism(
		{ { -1.79, 0.22 }, { -1.33, 0.22 }, { -0.78, 0.04 }, { -0.78, -0.31 }, { -1.79, -0.63 } },
		0.36,
		P.wood
	)
	g:box(-1.77, -0.19, 0, 0.15, 0.93, 0.41, P.navy, 6)
	g:box(-0.63, -0.11, 0, 0.76, 0.33, 0.31, P.wood, 8)
	g:box(-0.65, -0.26, 0, 0.41, 0.2, 0.3, P.wood, -23)
	g:box(-1.29, 0.02, 0, 0.72, 0.051, 0.37, P.oak, -8)
	g:housing(0.19, -0.04, 0, 1.06, 0.58, 0.64, P.navy)
	g:grip(0, -0.28, P.wood, P.leather)
	for _, s in { -1, 1 } do
		g:barrel(0.67, 2.94, 0.16, P.slate, 0.04, 0.18 * s, P.steel)
		for i = 0, 3 do
			g:upright({
				{ -0.248, 0 },
				{ -0.248, 0.097, P.brass },
				{ -0.175, 0.097, P.gold },
				{ 0.132, 0.094, P.red },
				{ 0.187, 0.1, P.gold },
				{ 0.187, 0, P.brass },
			}, 7, -0.145 + 0.214 * i, 0.361 * s)
		end
	end
	g:box(2.8, 0.224, 0, 0.094, 0.118, 0.095, P.gold)
	g:tube(v(0.56, -0.247, 0), v(2.52, -0.247, 0), 0.111, P.steel)
end

function F.Pump(g)
	g:housing(1.7, -0.266, 0, 1.16, 0.33, 0.43, P.wood)
	for i = 1, 7 do
		g:housing(1.13 + i * 0.14, -0.27, 0, 0.046, 0.345, 0.45, P.leather)
	end
end

function F.HandCannon(g)
	g:grip(0, -0.198, P.brass, P.wood)
	g:box(-0.18, -0.72, 0, 0.349, 0.57, 0.4, P.wood, -24)
	g:box(-0.31, -0.99, 0, 0.44, 0.16, 0.44, P.gold, -22)
	g:disc(-0.11, -0.54, 0, 0.054, 0.43, P.gold)
	g:box(0.22, 0, 0, 0.98, 0.69, 0.45, P.brass)
	g:box(0.27, 0.32, 0, 1.05, 0.109, 0.41, P.gold)
	g:box(-0.183, 0.39, 0, 0.127, 0.39, 0.23, P.gold, -31)
	g:coil(-0.93, 0, 0, 0.72, 0.14, 4, P.gold)
	g:tube(v(-1, 0, 0), v(-0.14, 0, 0), 0.073, P.navy)
	g:profile(
		{ { -1.06, 0 }, { -1.06, 0.21, P.brass }, { -0.96, 0.21, P.gold }, { -0.96, 0, P.brass } },
		9
	)
	g:profile({
		{ 0.65, 0.29 },
		{ 1.59, 0.29, P.navy },
		{ 2.08, 0.423, P.slate },
		{ 2.12, 0.47, P.navy },
		{ 2.27, 0.47, P.slate },
		{ 2.29, 0.37, P.steel },
		{ 2.19, 0.32, P.navy },
		{ 2.19, 0, P.ink },
	}, 12)
	for _, x in { 0.75, 1.51, 1.96 } do
		local r = x > 1.9 and 0.43 or 0.34
		g:profile({
			{ x, r - 0.07 },
			{ x, r, P.brass },
			{ x + 0.11, r, P.gold },
			{ x + 0.11, r - 0.07, P.brass },
		}, 12)
	end
	g:box(1.23, -0.27, 0, 0.69, 0.16, 0.41, P.wood)
	g:box(2, 0.46, 0, 0.13, 0.18, 0.12, P.gold, -12)
end

function F.Drum(g)
	g:profile({
		{ -0.102, 0 },
		{ -0.102, 0.326, P.brass },
		{ 0.03, 0.36, P.gold },
		{ 0.592, 0.36, P.gold },
		{ 0.66, 0.316, P.brass },
		{ 0.66, 0, P.brass },
	}, 12)
	for i = 0, 5 do
		local a = i * math.pi / 3
		local y, z = math.sin(a) * 0.355, math.cos(a) * 0.355
		g:tube(v(0.08, y, z), v(0.48, y, z), 0.05, P.brass, 6)
	end
end

function F.Sniper(g)
	g:grip(0, -0.18, P.navy)
	g:box(-0.92, 0.09, 0, 1.62, 0.21, 0.36, P.white)
	g:box(-1.06, -0.39, 0, 1.26, 0.14, 0.31, P.cream, 10)
	g:box(-0.64, -0.19, 0, 0.15, 0.64, 0.31, P.white, 32)
	g:box(-1.33, 0.215, 0, 0.73, 0.14, 0.41, P.green)
	g:box(-1.73, -0.19, 0, 0.16, 0.88, 0.45, P.navy)
	g:housing(1.125, 0, 0, 2.66, 0.49, 0.462, P.white)
	g:box(1.72, -0.112, 0, 1.26, 0.18, 0.47, P.green)
	g:housing(0.727, -0.365, 0, 0.52, 0.36, 0.38, P.slate)
	for i = 0, 12 do
		g:box(0.7 + i * 0.126, 0.27, 0, 0.084, 0.089, 0.26, P.navy)
	end
	for _, x in { 0.27, 0.88 } do
		g:box(x, 0.4, 0, 0.125, 0.396, 0.21, P.navy)
	end
	g:profile({
		{ -0.39, 0 },
		{ -0.39, 0.18, P.navy },
		{ 0.06, 0.18, P.slate },
		{ 0.08, 0.125, P.navy },
		{ 0.91, 0.125, P.navy },
		{ 1.27, 0.22, P.slate },
		{ 1.47, 0.22, P.navy },
		{ 1.5, 0.165, P.navy },
		{ 1.5, 0.12, P.teal },
		{ 1.528, 0, P.cyan },
	}, 10, 0.611)
	g:disc(0.55, 0.6, 0, 0.155, 0.43, P.slate)
	g:box(0.56, 0.79, 0, 0.24, 0.13, 0.23, P.navy)
	g:barrel(2.297, 3.92, 0.101, P.navy)
	g:housing(3.723, 0, 0, 0.58, 0.35, 0.36, P.slate)
	for _, x in { 3.599, 3.85 } do
		g:box(x, 0, 0, 0.126, 0.19, 0.38, P.ink)
	end
	g:barrel(3.975, 4.075, 0.099, P.navy)
	g:barrel(1.03, 1.63, 0.105, P.slate, -0.336, 0, P.red)
	for _, s in { -1, 1 } do
		g:tube(v(1.99, -0.2, 0.13 * s), v(2.88, -0.37, 0.16 * s), 0.055, P.slate)
		g:box(2.87, -0.366, 0.16 * s, 0.088, 0.16, 0.17, P.ink)
	end
end

function F.Bolt(g)
	g:box(0.42, 0.05, 0, 0.61, 0.13, 0.48, P.steel)
	for _, s in { -1, 1 } do
		g:tube(v(0.21, 0.05, s * 0.21), v(0.11, -0.08, s * 0.4), 0.047, P.navy)
		g:disc(0.11, -0.08, s * 0.42, 0.088, 0.091, P.slate, 8)
	end
end

function F.Flamethrower(g)
	g:grip(0, -0.185, P.wood, P.leather)
	g:housing(0.12, 0, 0, 0.67, 0.53, 0.58, P.slate)
	g:box(0.1, 0.295, 0, 0.245, 0.12, 0.232, P.coral)
	g:barrel(0.35, 2.85, 0.159, P.navy)
	g:handle(2.06, 0.15, 0.55, P.steel)
	g:profile({
		{ 0.49, 0 },
		{ 0.54, 0.21, P.wine },
		{ 0.69, 0.345, P.coral },
		{ 1.889, 0.345, P.red },
		{ 2.06, 0.228, P.coral },
		{ 2.1, 0, P.brass },
	}, 12, -0.626)
	g:line(
		{ v(-0.2, -0.91, 0), v(0.053, -1.123, 0), v(0.32, -1.08, 0), v(0.623, -0.63, 0) },
		0.074,
		P.ink
	)
	for _, x in { 0.79, 1.657 } do
		g:box(x, -0.18, 0, 0.137, 0.68, 0.34, P.gold)
		g:profile({
			{ x - 0.07, 0.33 },
			{ x - 0.07, 0.375, P.brass },
			{ x + 0.07, 0.375, P.gold },
			{
				x + 0.07,
				0.33,
				P.brass,
			},
		}, 12, -0.626)
	end
	g:dial(0.78, 0, 0.21, 0.211, P.silver)
	g:fire(1.23, -0.68, 0.339, 0.33)
	g:housing(3.01, 0.076, 0, 0.73, 0.35, 0.52, P.steel)
	for i = 0, 3 do
		g:box(2.78 + 0.146 * i, 0.094, 0, 0.066, 0.166, 0.54, P.navy, -33)
		g.mesh:prism(
			{ { 2.73 + i * 0.16, -0.09 }, { 2.81 + i * 0.16, -0.21 }, { 2.89 + i * 0.16, -0.09 } },
			0.47,
			P.silver
		)
	end
	g:line({
		v(1.66, -0.21, 0),
		v(2.26, -0.21, 0),
		v(2.58, -0.394, 0),
		v(3.33, -0.394, 0),
		v(3.47, -0.27, 0),
	}, 0.047, P.slate)
end

function F.Pilot(g)
	g:upright({
		{ -0.321, 0 },
		{ -0.22, 0.09, P.orange },
		{ -0.12, 0.069, P.gold },
		{ 0.054, 0, P.yellow },
	}, 7, 3.49)
end

return F
