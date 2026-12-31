local P = require(script.Parent.Kit).paint
local E = {}
local v = Vector3.new
local cf = CFrame.new
local pi = math.pi

-- Los gajos dejan visible el núcleo. Cada placa y cada remache se hornean en el cuerpo.
local function plates(g, n, levels, color, edge)
	for i = 1, n do
		local a = 2 * pi * i / n
		local axis = v(math.sin(a), 0, math.cos(a))
		local function p(level, side, inset)
			local t = a + side * pi / n * 0.9
			return v(math.sin(t) * (level[2] - inset), level[1], math.cos(t) * (level[2] - inset))
		end
		for j = 2, #levels do
			local row, last = levels[j], levels[j - 1]
			local low = { last[1] + 0.018, last[2] }
			local high = { row[1] - 0.018, row[2] }
			local l, r, t, b = p(low, -1, 0), p(low, 1, 0), p(high, 1, 0), p(high, -1, 0)
			g.mesh:quad(l, r, t, b, color, axis)
			g.mesh:quad(l, b, p(high, -1, 0.095), p(low, -1, 0.095), edge, -v(axis.Z, 0, -axis.X))
			g.mesh:quad(r, t, p(high, 1, 0.095), p(low, 1, 0.095), edge, v(axis.Z, 0, -axis.X))
			g.mesh:quad(b, t, p(high, 1, 0.095), p(high, -1, 0.095), edge, Vector3.yAxis)
			g.mesh:quad(l, r, p(low, 1, 0.095), p(low, -1, 0.095), edge, -Vector3.yAxis)
		end
	end
end

local function cap(g, x, y, r, c)
	g:upright({
		{ y, 0 },
		{ y, r, P.ink },
		{ y + 0.06, r, P.steel },
		{ y + 0.06, r * 0.76, c },
		{
			y + 0.15,
			r * 0.67,
			c,
		},
		{
			y + 0.205,
			0,
			c,
		},
	}, 10, x)
end

function E.Grenade(g)
	g:upright({
		{ -0.6, 0 },
		{ -0.58, 0.262, P.navy },
		{ -0.09, 0.51, P.ink },
		{ 0.39, 0.32, P.navy },
		{ 0.44, 0.24, P.navy },
		{ 0.54, 0.247, P.gold },
		{ 0.55, 0.19, P.brass },
		{ 0.724, 0.19, P.slate },
		{ 0.724, 0, P.steel },
	}, 10)
	plates(g, 10, { { -0.57, 0.33 }, { -0.095, 0.545 }, { 0.402, 0.369 } }, P.slate, P.navy)
	for i = 0, 9 do
		local a = i * pi * 0.2
		local dir = v(math.sin(a), 0, math.cos(a))
		local pos = dir * 0.382 + v(0, 0.273, 0)
		g:tube(pos, pos + dir * 0.042, 0.04, P.steel, 6)
	end
	g:box(0.03, 0.729, 0, 0.58, 0.089, 0.31, P.steel)
	g:box(0.427, 0.462, 0, 0.094, 0.657, 0.17, P.steel, 27)
	g:box(0.57, -0.037, 0, 0.086, 0.44, 0.169, P.steel)
	cap(g, -0.04, 0.768, 0.173, P.coral)
	g.mesh:turn({
		{ -0.02, 0.127 },
		{ -0.02, 0.164, P.brass },
		{ 0.02, 0.164, P.gold },
		{ 0.02, 0.127, P.yellow },
		{ -0.02, 0.127, P.brass },
	}, 10, cf(0.294, 0.518, 0.195) * CFrame.Angles(0, pi / 2, 0))
end

function E.Cluster(g)
	g:upright({
		{ -0.61, 0 },
		{ -0.56, 0.264, P.orange },
		{ -0.17, 0.5, P.gold },
		{ 0.19, 0.5, P.orange },
		{ 0.556, 0.279, P.gold },
		{ 0.56, 0.14, P.brass },
		{ 0.7, 0.14, P.slate },
		{ 0.7, 0.241, P.ink },
		{ 0.806, 0.241, P.silver },
		{ 0.806, 0, P.steel },
	}, 9)
	plates(
		g,
		8,
		{ { -0.56, 0.334 }, { -0.191, 0.557 }, { 0.185, 0.557 }, { 0.545, 0.337 } },
		P.violet,
		P.plum
	)
end

function E.ClusterShard(g)
	g:upright({
		{ -0.34, 0 },
		{ -0.25, 0.23, P.plum },
		{ -0.11, 0.259, P.violet },
		{ 0.1, 0.259, P.orange },
		{ 0.226, 0.222, P.violet },
		{ 0.27, 0.12, P.plum },
		{ 0.36, 0.09, P.gold },
		{ 0.36, 0, P.gold },
	}, 7)
end

function E.Mine(g)
	g:upright({
		{ -0.25, 0 },
		{ -0.25, 0.796, P.ink },
		{ -0.178, 0.93, P.navy },
		{ 0.091, 0.93, P.slate },
		{ 0.263, 0.52, P.steel },
		{ 0.263, 0, P.navy },
	}, 12)
	for i = 0, 5 do
		local a = pi * i / 3
		local x, z = math.sin(a), math.cos(a)
		local frame = cf(x * 0.706, 0.178, z * 0.706)
			* CFrame.Angles(0, a, 0)
			* CFrame.Angles(0.36, 0, 0)
		g.mesh:prism(
			{ { -0.205, -0.036 }, { 0.205, -0.036 }, { 0.205, 0.038 }, { -0.205, 0.038 } },
			0.46,
			P.navy,
			frame
		)
		g.mesh:prism(
			{ { -0.123, -0.093 }, { 0.123, -0.093 }, { 0, 0.131 } },
			0.02,
			P.gold,
			frame * cf(0, 0.05, 0) * CFrame.Angles(-pi / 2, 0, 0)
		)
		g:upright(
			{ { -0.22, 0.18 }, { -0.119, 0.18, P.gold }, { -0.119, 0, P.yellow } },
			7,
			x * 0.929,
			z * 0.929
		)
		cap(g, math.sin(a + pi / 6) * 0.638, 0.142, 0.089, P.mint)
	end
	cap(g, 0, 0.257, 0.374, P.coral)
end

function E.FloatMine(g)
	g:upright({
		{ -0.877, 0.23 },
		{ -0.877, 0.49, P.navy },
		{ -0.772, 0.49, P.mint },
		{ -0.737, 0.28, P.steel },
		{ -0.65, 0.103, P.cyan },
		{ -0.53, 0.37, P.navy },
		{ -0.25, 0.602, P.navy },
		{ 0.18, 0.654, P.slate },
		{ 0.498, 0.424, P.navy },
		{ 0.61, 0.21, P.slate },
		{ 0.649, 0, P.slate },
	}, 12)
	for i = 0, 7 do
		local a = i * pi / 4
		local axis = v(math.cos(a), math.sin(a), 0)
		g:tube(axis * 0.54, axis * 0.688, 0.133, P.ink, 7)
		g:tube(axis * 0.63, axis * 0.941, 0.088, P.gold, 7, 0.065)
	end
	for _, s in { -1, 1 } do
		g:disc(0, 0, s * 0.603, 0.29, 0.15, P.steel, 12)
		g:disc(0, 0, s * 0.689, 0.224, 0.052, P.coral, 10)
		g:disc(0, 0, s * 0.73, 0.161, 0.072, P.mint, 10)
		g:disc(-0.045, 0.056, s * 0.773, 0.049, 0.027, P.cyan, 7)
	end
end

function E.Dynamite(g)
	for i = 0, 4 do
		local a = i * pi * 0.4
		local x, z = 0.298 * math.sin(a), 0.298 * math.cos(a)
		g:upright({
			{ -0.631, 0 },
			{ -0.631, 0.19, P.wine },
			{ -0.574, 0.212, P.red },
			{ 0.58, 0.212, P.coral },
			{ 0.633, 0.172, P.red },
			{ 0.633, 0, P.wine },
		}, 8, x, z)
		g:tube(v(x, 0.619, z), v(0.017, 0.82, 0), 0.022, P.wood, 4)
	end
	for _, y in { -0.38, 0.38 } do
		g:upright({
			{ y - 0.086, 0.465 },
			{ y - 0.086, 0.534, P.ink },
			{ y + 0.086, 0.534, P.navy },
			{
				y + 0.086,
				0.465,
				P.ink,
			},
		}, 12)
		for i = 0, 10, 2 do
			local function point(j, h)
				return v(math.sin(j * pi / 6) * 0.54, h, math.cos(j * pi / 6) * 0.54)
			end
			g.mesh:quad(
				point(i, y - 0.083),
				point(i + 1, y - 0.083),
				point(i + 2, y + 0.083),
				point(i + 1, y + 0.083),
				P.gold,
				point(i + 1, 0)
			)
		end
	end
	g:dial(0, 0, 0.519, 0.324, P.steel)
	for _, s in { -1, 1 } do
		g:disc(s * 0.234, 0.278, 0.532, 0.085, 0.13, P.gold, 8)
	end
	g:line({ v(0, 0.801, 0), v(0.125, 0.939, 0), v(0.238, 0.927, 0) }, 0.041, P.brass)
	g:disc(0.239, 0.952, 0, 0.061, 0.097, P.yellow, 6)
end
return E
