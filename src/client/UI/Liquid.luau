-- Barra que se llena como un líquido: el frente ondula, se pasa un poco al subir y lleva
-- burbujas. Se dibuja con franjas finas, sin imágenes ni permisos especiales.
local Theme = require(script.Parent.Theme)
local ROW = 1 -- Alto de cada franja, en píxeles.
local TUCK = 2 -- Las franjas empiezan bajo el cuerpo redondeado, que sí tiene bordes suaves.
local STIFFNESS = 55 -- Muelle que lleva el nivel hasta su valor.
local DAMPING = 7
local BUBBLES = 6
local random = Random.new()

local Liquid = {}
Liquid.__index = Liquid

local function strip(parent, color)
	return Theme.make("Frame", parent, { BackgroundColor3 = color, Visible = false })
end

-- `Mirror` llena de derecha a izquierda.
function Liquid.new(parent, spec)
	local self = setmetatable({}, Liquid)
	self.width, self.height, self.mirror = spec.Width, spec.Height, spec.Mirror
	self.target, self.level, self.speed, self.stir = 0, 0, 0, 0
	self.clock = random:NextNumber(0, 10)
	local holder = Theme.make("Frame", parent, {
		Name = "Liquid",
		Size = UDim2.fromOffset(spec.Width, spec.Height),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	})
	self.rows = {}
	local radius = math.min(spec.Radius, spec.Height / 2)
	for y = 0, spec.Height - 1, ROW do
		local middle = y + ROW / 2
		local depth = math.min(middle, spec.Height - middle)
		local inset = 0
		if depth < radius then
			inset = radius - math.sqrt(radius ^ 2 - (radius - depth) ^ 2)
		end
		table.insert(
			self.rows,
			{ y = y, inset = inset, crest = strip(holder), body = strip(holder) }
		)
	end
	for _, row in self.rows do
		row.crest.ZIndex, row.body.ZIndex = 1, 2
	end
	self.base = strip(holder)
	self.base.ZIndex = 2
	Theme.round(self.base, radius)
	self.bubbles = {}
	for i = 1, BUBBLES do
		local size = random:NextInteger(3, math.max(4, spec.Height // 6))
		local bubble = strip(holder, Theme.White)
		bubble.BackgroundTransparency = 0.5
		bubble.ZIndex = 3
		Theme.round(bubble, size)
		self.bubbles[i] = {
			item = bubble,
			size = size,
			along = random:NextNumber(),
			rise = random:NextNumber(),
			rate = random:NextNumber(0.25, 0.6),
		}
	end
	self.shine = strip(holder, Theme.White)
	self.shine.BackgroundTransparency = 0.6
	self.shine.ZIndex = 4
	self.radius = radius
	Theme.round(self.shine, 3)
	self:color(spec.Color)
	return self
end

function Liquid:color(color)
	if color == self.tint then
		return
	end
	self.tint = color
	local crest = color:Lerp(Theme.White, 0.45)
	self.base.BackgroundColor3 = color
	for _, row in self.rows do
		row.body.BackgroundColor3 = color
		row.crest.BackgroundColor3 = crest
	end
end

-- Coloca una pieza midiendo desde el lado por el que entra el líquido.
function Liquid:place(item, from, to, y, height)
	from, to = math.round(from), math.round(to)
	item.Visible = to > from
	if to > from then
		local x = self.mirror and self.width - to or from
		item.Position = UDim2.fromOffset(x, y)
		item.Size = UDim2.fromOffset(to - from, height)
	end
end

-- Sin pasar por el muelle: para aparecer ya con su nivel.
function Liquid:snap(fraction)
	self.target, self.level, self.speed = fraction, fraction, 0
end

-- `stir` (0 a 1) agita el líquido aunque el nivel no cambie.
function Liquid:step(dt, fraction, stir)
	dt = math.min(dt, 1 / 30)
	self.target = math.clamp(fraction, 0, 1)
	self.speed += ((self.target - self.level) * STIFFNESS - self.speed * DAMPING) * dt
	self.level += self.speed * dt
	local agitation = math.max(stir or 0, math.min(1, math.abs(self.speed) * 6))
	self.stir += (agitation - self.stir) * math.min(1, dt * 4)
	self.clock += dt * (1 + self.stir)

	local length = math.clamp(self.level, 0, 1) * self.width
	-- Vacío o lleno, el frente se aplana.
	local room = math.clamp(math.min(length, self.width - length) / 14, 0, 1)
	local height = (2.5 + self.stir * 4) * room
	local t = self.clock
	local solid = length >= self.radius * 2 + 8
	local full = length >= self.width - 1
	self:place(self.base, 0, solid and (full and self.width or length - 8) or 0, 0, self.height)
	for _, row in self.rows do
		local y = row.y * 0.14
		local wave = math.sin(y + t * 3.1) * 0.65 + math.sin(y * 1.9 - t * 4.3) * 0.35
		local swell = math.sin(y * 1.2 - t * 2.6 + 1.7)
		local from = row.inset + (solid and TUCK or 0)
		local limit = self.width - row.inset - (full and TUCK or 0)
		local front = length + wave * height
		self:place(row.body, from, math.min(limit, front), row.y, ROW + 1)
		self:place(
			row.crest,
			from,
			math.min(limit, front + (5 + swell * height) * room),
			row.y,
			ROW + 1
		)
	end
	for _, bubble in self.bubbles do
		bubble.rise += bubble.rate * dt * (1 + self.stir * 2)
		if bubble.rise > 1 then
			bubble.rise = 0
			bubble.along = random:NextNumber()
		end
		local x = self.radius * 0.5
			+ bubble.along * (length - self.radius - 14)
			+ math.sin(t * 3 + bubble.along * 9) * 2
		local y = (self.height - bubble.size) * (1 - bubble.rise)
		local shown = length > self.radius + 24
		self:place(bubble.item, x, shown and x + bubble.size or x, y, bubble.size)
	end
	self:place(
		self.shine,
		self.radius * 0.7,
		math.min(length - 8, self.width - self.radius * 0.7),
		math.round(self.height * 0.14),
		math.max(2, math.round(self.height * 0.09))
	)
end

return Liquid
