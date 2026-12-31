-- Formas compartidas. X apunta al frente, Y hacia el asa y Z hacia el lateral.
local Geometry = require(script.Parent.Geometry)
local Kit = {}
Kit.__index = Kit
local v = Vector3.new
local cf = CFrame.new
local rad = math.rad
local rgb = Color3.fromRGB
Kit.paint = {
	ink = rgb(18, 25, 45),
	navy = rgb(43, 57, 85),
	slate = rgb(73, 90, 121),
	steel = rgb(129, 151, 177),
	silver = rgb(188, 208, 222),
	white = rgb(255, 246, 222),
	cream = rgb(218, 203, 170),
	gold = rgb(255, 186, 35),
	yellow = rgb(255, 226, 80),
	brass = rgb(190, 110, 23),
	red = rgb(220, 54, 49),
	coral = rgb(255, 93, 73),
	wine = rgb(139, 38, 48),
	orange = rgb(255, 119, 27),
	mint = rgb(46, 231, 207),
	teal = rgb(15, 144, 151),
	cyan = rgb(104, 249, 255),
	blue = rgb(46, 118, 189),
	violet = rgb(145, 79, 195),
	lilac = rgb(202, 138, 249),
	plum = rgb(78, 47, 123),
	wood = rgb(163, 86, 48),
	leather = rgb(89, 47, 33),
	oak = rgb(215, 133, 74),
	olive = rgb(104, 134, 52),
	green = rgb(54, 155, 105),
	lime = rgb(162, 244, 41),
	glass = rgb(156, 230, 225),
}
local P = Kit.paint
local vertical = CFrame.Angles(0, 0, math.pi / 2)

function Kit.new()
	local mesh = Geometry.new()
	return mesh and setmetatable({ mesh = mesh }, Kit)
end

function Kit:box(x, y, z, w, h, d, color, angle)
	self.mesh:prism(
		{ { -w / 2, -h / 2 }, { w / 2, -h / 2 }, { w / 2, h / 2 }, { -w / 2, h / 2 } },
		d,
		color,
		cf(x, y, z) * CFrame.Angles(0, 0, rad(angle or 0))
	)
end

-- Sección octogonal para las carcasas rectangulares con esquinas recortadas.
function Kit:housing(x, y, z, w, h, d, c, b)
	local a = h / 2
	local t = d / 2
	b = b or math.min(a, t) * 0.38
	self.mesh:prism({
		{ -a + b, -t },
		{ a - b, -t },
		{ a, -t + b },
		{ a, t - b },
		{ a - b, t },
		{ -a + b, t },
		{
			-a,
			t - b,
		},
		{
			-a,
			-t + b,
		},
	}, w, c, CFrame.fromMatrix(v(x, y, z), Vector3.yAxis, Vector3.zAxis))
end

function Kit:profile(rows, sides, y, z)
	self.mesh:turn(rows, sides or 10, cf(0, y or 0, z or 0))
end

function Kit:upright(rows, sides, x, z)
	self.mesh:turn(rows, sides or 10, cf(x or 0, 0, z or 0) * vertical)
end

-- Un tubo une dos puntos. Los cables finos usan cuatro o cinco lados.
function Kit:tube(a, b, r, c, n, r2)
	local delta = b - a
	if delta.Magnitude < 0.001 then
		return
	end
	local dir = delta.Unit
	local cross = math.abs(dir.Y) > 0.95 and Vector3.zAxis or Vector3.yAxis
	local frame = CFrame.fromMatrix(a, dir, dir:Cross(cross).Unit)
	self.mesh:turn(
		{ { 0, 0 }, { 0, r, c }, { delta.Magnitude, r2 or r, c }, { delta.Magnitude, 0, c } },
		n or 8,
		frame
	)
end

function Kit:line(points, r, c, n)
	for i = 2, #points do
		self:tube(points[i - 1], points[i], r, c, n or 5)
	end
end

function Kit:disc(x, y, z, r, d, c, n)
	self:tube(v(x, y, z - d / 2), v(x, y, z + d / 2), r, c, n or 10)
end

-- Boquilla con borde biselado y ánima oscura.
function Kit:barrel(x, last, r, c, y, z, ring)
	self:profile({
		{ x, 0 },
		{ x, r, c },
		{ last - 0.09, r, c },
		{ last - 0.08, r * 1.12, ring or P.steel },
		{ last - 0.02, r * 1.12, ring or P.steel },
		{ last, r, ring or P.steel },
		{ last, r * 0.72, P.navy },
		{ last - 0.11, r * 0.72, P.ink },
		{ last - 0.11, 0, P.ink },
	}, 10, y, z)
end

function Kit:grip(x, y, c, edge)
	self:box(x - 0.09, y - 0.38, 0, 0.37, 0.82, 0.32, c, -16)
	self:box(x - 0.1, y - 0.42, 0, 0.22, 0.52, 0.345, edge or P.ink, -16)
	self:box(x - 0.2, y - 0.78, 0, 0.44, 0.12, 0.37, c, -12)
	self:box(x + 0.34, y - 0.33, 0, 0.53, 0.065, 0.12, P.navy)
	self:box(x + 0.61, y - 0.17, 0, 0.07, 0.38, 0.12, P.navy, -10)
	self:box(x + 0.34, y - 0.12, 0, 0.08, 0.22, 0.11, P.red, 15)
end

function Kit:handle(x, y, w, c)
	for _, s in { -1, 1 } do
		self:box(x + s * w * 0.45, y + 0.17, 0, 0.105, 0.48, 0.16, c, s * 17)
	end
	self:box(x, y + 0.38, 0, w * 0.9, 0.17, 0.21, P.navy)
end

-- El manómetro se lee en ambas caras, con aguja, escala y bisel.
function Kit:dial(x, y, z, r, trim)
	for _, s in { -1, 1 } do
		self:disc(x, y, s * z, r, 0.09, trim, 12)
		self:disc(x, y, s * (z + 0.05), r * 0.81, 0.04, P.white, 12)
		for i = -2, 2 do
			local a = i * 0.6
			self:box(
				x + r * 0.64 * math.sin(a),
				y + r * 0.64 * math.cos(a),
				s * (z + 0.075),
				r * 0.075,
				r * 0.19,
				0.015,
				P.navy,
				-math.deg(a)
			)
		end
		self:box(x + 0.17 * r, y + 0.22 * r, s * (z + 0.085), r * 0.12, r * 0.74, 0.017, P.red, -42)
		self:disc(x, y, s * (z + 0.1), r * 0.145, 0.025, P.ink, 6)
	end
end

-- Espiral continua de sección triangular. No crea una pieza de física por vuelta.
function Kit:coil(x, y, z, length, r, loops, color)
	local previous
	for i = 0, loops * 7 do
		local a = i * math.pi * 2 / 7
		local t = x + length * i / (loops * 7)
		local section = {}
		for j = 0, 2 do
			local b = j * math.pi * 2 / 3
			local radius = r + 0.038 * math.cos(b)
			section[j + 1] =
				v(t + 0.038 * math.sin(b), y + radius * math.cos(a), z + radius * math.sin(a))
		end
		if previous then
			for j = 1, 3 do
				local nextIndex = j % 3 + 1
				self.mesh:quad(
					previous[j],
					section[j],
					section[nextIndex],
					previous[nextIndex],
					color
				)
			end
		end
		previous = section
	end
end

function Kit:fire(x, y, z, size)
	for _, s in { -1, 1 } do
		local base = cf(x, y, s * z)
		local function flame(w, h, c, d, tilt)
			self.mesh:prism({ { -w, 0 }, { tilt, h }, { w, 0 }, { 0, -h * 0.35 } }, d, c, base)
		end
		flame(size * 0.57, size, P.red, 0.04, size * 0.3)
		flame(size * 0.44, size * 0.71, P.orange, 0.06, -size * 0.15)
		flame(size * 0.27, size * 0.47, P.yellow, 0.08, size * 0.1)
	end
end

return Kit
