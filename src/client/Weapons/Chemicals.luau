-- La silueta y el color distinguen las cargas incluso sin partículas ni texturas.
local P = require(script.Parent.Kit).paint
local v = Vector3.new
local cf = CFrame.new
local pi = math.pi
local C = {}

-- Ocho anillos con radio variable a lo largo de la curva de una banana.
local function banana(g, frame)
	local previous
	for _, row in
		{
			{ -0.76, 0.025, 0.052, P.leather },
			{ -0.69, 0.115, 0.057, P.wood },
			{ -0.605, 0.185, 0.148, P.gold },
			{ -0.34, 0.294, 0.202, P.yellow },
			{ 0, 0.356, 0.207, P.yellow },
			{ 0.31, 0.294, 0.171, P.gold },
			{ 0.571, 0.155, 0.092, P.gold },
			{ 0.699, 0.111, 0.059, P.olive },
			{ 0.76, 0.107, 0, P.leather },
		}
	do
		local ring = {}
		for i = 1, 6 do
			local a = i * pi / 3
			ring[i] = frame * v(math.cos(a) * row[3], row[1], row[2] + math.sin(a) * row[3])
		end
		if previous then
			for i = 1, 6 do
				local j = i % 6 + 1
				g.mesh:quad(
					previous[i],
					ring[i],
					ring[j],
					previous[j],
					row[4],
					ring[i] + ring[j] - frame * v(0, 2 * row[1], 2 * row[2])
				)
			end
		end
		previous = ring
	end
end

function C.Banana(g)
	banana(g, cf(0.18, 0, 0) * CFrame.Angles(0, -pi / 2, 0))
end

function C.Chiquita(g)
	for i = 0, 4 do
		banana(g, CFrame.Angles(0, i * 2 * pi / 5, 0))
	end
	g:upright({
		{ -0.207, 0.464 },
		{ -0.207, 0.563, P.wine },
		{ -0.158, 0.586, P.coral },
		{ 0.073, 0.586, P.red },
		{ 0.095, 0.49, P.wine },
	}, 12)
	g:upright({
		{ 0.53, 0.19 },
		{ 0.568, 0.244, P.wood },
		{ 0.637, 0.244, P.oak },
		{ 0.651, 0.24, P.leather },
		{ 0.716, 0.238, P.oak },
		{ 0.775, 0.15, P.wood },
		{ 0.775, 0, P.leather },
	}, 9)
	g:line({ v(0, 0.76, 0), v(0.075, 0.927, 0), v(0.246, 1.027, 0) }, 0.042, P.oak)
	for _, s in { -1, 1 } do
		g:disc(0, -0.052, 0.581 * s, 0.196, 0.042, P.gold, 10)
		g:disc(0, -0.052, 0.61 * s, 0.158, 0.031, P.navy, 10)
		g:box(0, -0.02, 0.641 * s, 0.051, 0.14, 0.018, P.yellow, -14)
		g:disc(-0.02, -0.14, 0.641 * s, 0.03, 0.02, P.yellow, 6)
	end
end

function C.Molotov(g)
	g:upright({
		{ -0.689, 0 },
		{ -0.689, 0.254, P.teal },
		{ -0.626, 0.347, P.glass },
		{ -0.57, 0.347, P.brass },
		{ 0.109, 0.347, P.orange },
		{ 0.181, 0.347, P.gold },
		{ 0.246, 0.303, P.glass },
		{ 0.354, 0.146, P.glass },
		{ 0.585, 0.146, P.teal },
		{ 0.585, 0.182, P.glass },
		{ 0.695, 0.182, P.glass },
		{ 0.695, 0, P.teal },
	}, 12)
	g:fire(0, -0.266, 0.345, 0.299)
	g:line({
		v(0, 0.63, 0),
		v(0.03, 0.826, 0),
		v(0.194, 0.89, 0),
		v(0.356, 0.782, 0),
		v(0.456, 0.596, 0),
	}, 0.093, P.white, 6)
	g:box(0.434, 0.644, 0, 0.211, 0.066, 0.207, P.red, 25)
	g:fire(0.534, 0.815, 0.01, 0.244)
end

function C.Napalm(g)
	g:upright({
		{ -0.632, 0 },
		{ -0.632, 0.32, P.wine },
		{ -0.55, 0.436, P.red },
		{ -0.356, 0.436, P.coral },
		{ -0.306, 0.395, P.ink },
		{ -0.29, 0.353, P.slate },
		{ 0.248, 0.353, P.orange },
		{ 0.294, 0.425, P.slate },
		{ 0.498, 0.425, P.coral },
		{ 0.596, 0.323, P.red },
		{ 0.596, 0.16, P.navy },
		{ 0.738, 0.155, P.slate },
		{ 0.744, 0.28, P.ink },
		{ 0.825, 0.28, P.steel },
		{ 0.825, 0.143, P.silver },
		{ 0.77, 0, P.ink },
	}, 12)
	for i = 0, 5 do
		local a = i * pi / 3
		local frame = CFrame.Angles(0, a, 0) * cf(0, 0, 0.419)
		g.mesh:prism(
			{ { -0.059, -0.583 }, { 0.059, -0.583 }, { 0.059, 0.541 }, { -0.059, 0.541 } },
			0.145,
			P.navy,
			frame
		)
		for j = -1, 1 do
			g.mesh:prism(
				{ { -0.059, -0.066 }, { 0.059, 0.022 }, { 0.059, 0.098 }, { -0.059, 0.009 } },
				0.02,
				P.gold,
				frame * cf(0, j * 0.184, 0.079)
			)
		end
	end
end

function C.NapalmDrop(g)
	g:upright(
		{ { -0.34, 0 }, { -0.21, 0.236, P.red }, { -0.04, 0.26, P.orange }, { 0.396, 0, P.yellow } },
		7
	)
end

function C.Gas(g)
	g:upright({
		{ -0.658, 0 },
		{ -0.658, 0.32, P.olive },
		{ -0.56, 0.389, P.olive },
		{ -0.55, 0.426, P.brass },
		{ -0.426, 0.426, P.gold },
		{ -0.42, 0.386, P.brass },
		{ 0.302, 0.386, P.olive },
		{ 0.305, 0.426, P.brass },
		{ 0.433, 0.426, P.gold },
		{ 0.44, 0.373, P.brass },
		{ 0.55, 0.25, P.olive },
		{ 0.552, 0.156, P.slate },
		{ 0.833, 0.156, P.steel },
		{ 0.833, 0.185, P.navy },
		{ 0.894, 0.185, P.silver },
		{ 0.894, 0, P.steel },
	}, 10)
	g:line(
		{ v(0, 0.57, 0), v(0.32, 0.57, 0), v(0.47, 0.39, 0), v(0.47, -0.04, 0) },
		0.068,
		P.steel,
		4
	)
	for _, s in { -1, 1 } do
		for i = -1, 1 do
			g:disc(i * 0.093, 0.689, s * 0.148, 0.028, 0.023, P.ink, 5)
		end
		g:box(0, -0.071, s * 0.36, 0.476, 0.55, 0.078, P.navy)
		g:disc(0, 0.006, s * 0.406, 0.146, 0.034, P.yellow, 9)
		g:box(0, -0.106, s * 0.413, 0.175, 0.105, 0.03, P.yellow)
		for _, j in { -1, 1 } do
			g:disc(j * 0.061, 0.021, s * 0.433, 0.039, 0.026, P.ink, 6)
			g:box(0, -0.226, s * 0.421, 0.329, 0.037, 0.027, P.yellow, j * 25)
		end
	end
end

function C.Acid(g)
	g:upright({
		{ -0.615, 0 },
		{ -0.603, 0.23, P.teal },
		{ -0.491, 0.401, P.glass },
		{ -0.26, 0.53, P.green },
		{ 0.007, 0.507, P.lime },
		{ 0.108, 0.46, P.yellow },
		{ 0.236, 0.384, P.glass },
		{ 0.357, 0.174, P.glass },
		{ 0.56, 0.174, P.teal },
		{ 0.573, 0.253, P.glass },
		{ 0.668, 0.253, P.glass },
		{ 0.676, 0.206, P.lime },
		{ 0.83, 0.206, P.navy },
		{ 0.83, 0, P.slate },
	}, 12)
	for i = 0, 9 do
		local a = i * pi / 5
		local p = v(math.sin(a), 0, math.cos(a))
		if i % 2 == 0 then
			g:tube(
				p * 0.209 + v(0, 0.698, 0),
				p * 0.216 + v(0, 0.454 + i * 0.014, 0),
				0.04,
				P.lime,
				6,
				0.025
			)
		else
			g:tube(p * 0.209 + v(0, 0.697, 0), p * 0.203 + v(0, 0.824, 0), 0.032, P.gold, 5)
		end
	end
	for _, s in { -1, 1 } do
		g:disc(-0.15, -0.142, 0.483 * s, 0.063, 0.035, P.yellow, 7)
		g:disc(0.081, -0.262, 0.519 * s, 0.036, 0.039, P.white, 6)
		g:disc(0.224, -0.058, 0.46 * s, 0.05, 0.03, P.yellow, 7)
	end
end
return C
