-- Piezas comunes de los mapas, que se construyen por código al cargar cada ronda.
-- Alturas en studs desde el líquido del fondo (y = 0).
-- Etiquetas de CollectionService que usa el juego:
--   Permanent     nunca se destruye
--   Destructible  sección que se puede romper
--   SwingTarget   anclaje con asistencia de puntería
--   PickupSpawn   punto de aparición de paquetes
--   HillZone      volumen de captura
--   TeamSpawn     aparición de equipo, atributo Team = "Blue" | "Red"
--   Hazard        líquido o vacío que daña, atributo Damage por segundo
local rgb, v3, at = Color3.fromRGB, Vector3.new, CFrame.new
local STUDS, SMOOTH = Enum.SurfaceType.Studs, Enum.SurfaceType.Smooth
local SIDES = { "FrontSurface", "BackSurface", "LeftSurface", "RightSurface", "BottomSurface" }

local kit = { rgb = rgb, v3 = v3, at = at }
local color = {
	Ink = rgb(44, 58, 104),
	Stone = rgb(160, 165, 184),
	Pale = rgb(196, 201, 216),
	Dark = rgb(72, 74, 88),
	Yellow = rgb(250, 200, 50),
	Red = rgb(214, 84, 72),
	RedDark = rgb(190, 66, 58),
	Cyan = rgb(40, 215, 215),
	Green = rgb(70, 200, 110),
	White = rgb(245, 248, 255),
	Blue = rgb(40, 150, 215),
	Coral = rgb(228, 78, 82),
}
kit.color = color
kit.team = { Blue = color.Blue, Red = color.Coral }

local map, parent, random

function kit.turn(degrees)
	return CFrame.Angles(0, math.rad(degrees), 0)
end
local turn = kit.turn
kit.flip = CFrame.Angles(math.pi, 0, 0) -- Boca abajo.
kit.upright = CFrame.Angles(math.pi / 2, 0, 0) -- De canto, con el eje a lo largo de Z.

function kit.group(name)
	parent = Instance.new("Folder")
	parent.Name = name
	parent.Parent = map
end

-- `frame` es el centro de la pieza. Opciones: tag, class, studs = "all" | "none", glow,
-- alpha, ghost (solo se ve: no choca ni recibe el gancho), shadow = false.
function kit.box(name, frame, size, tint, options)
	options = options or {}
	local p = Instance.new(options.class or "Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = frame
	p.Color = tint
	p.Material = options.glow and Enum.Material.Neon or Enum.Material.Plastic
	p.TopSurface = (options.studs == "none" or options.glow) and SMOOTH or STUDS
	p.BottomSurface = SMOOTH
	if options.studs == "all" then
		for _, side in SIDES do
			p[side] = STUDS
		end
	end
	p.Transparency = options.alpha or 0
	if options.ghost then
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
	end
	if options.shadow == false or options.ghost then
		p.CastShadow = false
	end
	if options.tag then
		p:AddTag(options.tag)
	end
	p.Parent = parent
	return p
end
local box = kit.box

local function merge(options, tag)
	local result = { tag = tag }
	for key, value in options or {} do
		result[key] = value
	end
	return result
end

-- En adelante `frame` es el centro de la base: las alturas se leen desde el suelo.
function kit.solid(frame, size, tint, options)
	return box("Solid", frame * at(0, size.Y / 2, 0), size, tint, merge(options, "Permanent"))
end
local solid = kit.solid

function kit.decor(frame, size, tint, options)
	options = merge(options)
	options.ghost = true
	return box("Decor", frame * at(0, size.Y / 2, 0), size, tint, options)
end
local decor = kit.decor

-- Dos tonos alternos para distinguir las piezas vecinas.
local dark = false
function kit.brick(frame, size, tint, options)
	dark = not dark
	tint = tint or (dark and color.RedDark or color.Red)
	return box("Brick", frame * at(0, size.Y / 2, 0), size, tint, merge(options, "Destructible"))
end
local brick = kit.brick

-- Sube desde el frente (-Z) hasta `rise` en el fondo (+Z).
function kit.ramp(frame, width, rise, run, tint)
	return solid(frame, v3(width, rise, run), tint, { class = "WedgePart" })
end

-- Prisma recto entre dos puntos.
function kit.beam(a, b, width, tint, options)
	local delta = b - a
	local up = math.abs(delta.Unit.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
	local frame = CFrame.lookAt((a + b) / 2, b, up)
	return box("Beam", frame, v3(width, width, delta.Magnitude), tint, merge(options, "Permanent"))
end

-- Puente entre dos bordes. `a` y `b` están en la cara superior. `skip` deja huecos.
function kit.bridge(a, b, width, pieces, options)
	options = options or {}
	local thick = options.thick or 3
	local gap = options.gap or 0
	local delta = b - a
	local frame = CFrame.lookAt(a, b)
	local length = delta.Magnitude / pieces
	for index = 1, pieces do
		if not (options.skip and options.skip[index]) then
			-- Un pelo por debajo del borde: así no parpadea donde se apoya.
			local place = frame * at(0, -thick - 0.12, -(index - 0.5) * length)
			local size = v3(width, thick, length - gap)
			if options.solid then
				solid(place, size, options.tint)
			else
				local tints = options.tints
				brick(place, size, tints and tints[index % #tints + 1])
			end
		end
	end
end

function kit.socket(frame, size)
	local s = size or 9
	return box("Socket", frame, v3(s, s, s), color.Yellow, { tag = "SwingTarget", studs = "all" })
end
local socket = kit.socket

function kit.label(frame, text, height)
	local holder = box("Label", frame, v3(1, 1, 1), color.Ink, { ghost = true, alpha = 1 })
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(height * 14, height)
	gui.LightInfluence = 0
	gui.MaxDistance = height * 110
	local item = Instance.new("TextLabel")
	item.Size = UDim2.fromScale(1, 1)
	item.BackgroundTransparency = 1
	item.Text = text
	item.TextScaled = true
	item.FontFace = Font.fromEnum(Enum.Font.GothamBold)
	item.TextColor3 = color.White
	item.TextStrokeTransparency = 0
	item.TextStrokeColor3 = rgb(18, 31, 54)
	item.Parent = gui
	gui.Parent = holder
end

function kit.pickup(frame)
	solid(frame, v3(10, 0.6, 10), color.Yellow)
	local size = v3(7, 0.4, 7)
	return box("PickupSpawn", frame * at(0, 0.8, 0), size, color.Green, { tag = "PickupSpawn" })
end

-- Corona grande y visible desde lejos.
function kit.crown(frame, width)
	local w = width
	solid(frame, v3(w, w * 0.25, w * 0.4), color.Yellow, { studs = "all" })
	for _, x in { -0.38, 0, 0.38 } do
		local h = x == 0 and w * 0.55 or w * 0.4
		local spike = frame * at(x * w, w * 0.25, 0)
		solid(spike, v3(w * 0.22, h * 0.6, w * 0.4), color.Yellow)
		solid(spike * at(0, h * 0.6, 0), v3(w * 0.12, h * 0.4, w * 0.3), color.Yellow)
	end
end

-- Colina sobre una cubierta ya hecha. `frame` es el centro de esa cubierta.
function kit.hill(frame, diameter)
	local zone = box(
		"HillZone",
		frame * at(0, 6.2, 0) * CFrame.Angles(0, 0, math.rad(90)),
		v3(13, diameter, diameter),
		color.Cyan,
		{ tag = "HillZone", ghost = true, alpha = 0.72, studs = "none" }
	)
	zone.Shape = Enum.PartType.Cylinder
	kit.label(frame * at(0, 22, 0), "COLINA", 5)
end

-- Tres apariciones de equipo mirando hacia -Z de `frame`.
function kit.spawns(frame, team)
	for index = -1, 1 do
		local point = box(
			"TeamSpawn",
			frame * at(index * 12, 0.2, 0),
			v3(7, 0.4, 7),
			kit.team[team],
			{ class = "SpawnLocation", tag = "TeamSpawn" }
		)
		point:SetAttribute("Team", team)
		point.Neutral = false -- El servidor le pone el color del equipo.
		point.Duration = 3 -- Segundos de protección al aparecer.
	end
end

-- Repite lo mismo para cada equipo, girado 180 grados. En `side`, el equipo está en -X.
function kit.sides(build)
	build(at(0, 0, 0), "Blue", kit.team.Blue)
	build(turn(180), "Red", kit.team.Red)
end

-- Líquido del fondo. Con `damage` hiere a quien lo toca; sin él se puede vadear.
function kit.liquid(size, tint, options)
	local depth = options.depth or 4
	solid(at(0, -depth - 4, 0), v3(size.X, 4, size.Z), options.floor or tint)
	local plate = box("Liquid", at(0, -0.5, 0), v3(size.X, 1, size.Z), tint, {
		ghost = true,
		glow = options.glow,
		alpha = options.alpha or 0.25,
		studs = "none",
	})
	if options.damage then
		plate:AddTag("Hazard")
		plate:SetAttribute("Damage", options.damage)
	end
	return plate
end

-- Torre de piedra con aristas azules y anclajes en las esquinas superiores.
-- Sin cornisa: al trepar se debe poder superar el borde.
function kit.tower(frame, width, height, options)
	options = options or {}
	local depth = options.depth or width
	solid(frame, v3(width, height, depth), options.tint or color.Stone)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local corner = frame * at(x * (width / 2 - 1.5), 0, z * (depth / 2 - 1.5))
			solid(corner, v3(5, height + 0.6, 5), options.trim or color.Ink, { studs = "all" })
			if options.sockets ~= false then
				socket(corner * at(0, height + 3.1, 0), 5)
			end
		end
	end
	-- Ladrillos sueltos dibujados en las caras. No chocan, así que no cortan la escalada.
	if options.accents ~= false then
		for level = 14, height - 10, 26 do
			local shift = (level * 7) % 13 - 6
			local tint = options.accent or color.Dark:Lerp(options.tint or color.Stone, 0.72)
			decor(frame * at(shift * width / 26, level, 0), v3(6, 2.4, depth + 0.3), tint)
			decor(frame * at(0, level + 11, -shift * depth / 26), v3(width + 0.3, 2.4, 6), tint)
		end
	end
end

-- Poste muy alto con anclaje en la punta y otros a media altura.
function kit.pole(frame, width, height, marks)
	solid(frame, v3(width, height, width), color.Ink, { studs = "all" })
	socket(frame * at(0, height + width / 2, 0), width + 2)
	for _, mark in marks or {} do
		socket(frame * at(0, mark, 0), width + 2)
	end
end

-- Polígono de `sides` lados (par) hecho con cajas cruzadas, escalonadas una décima
-- para que sus caras superiores no parpadeen.
function kit.disc(frame, radius, height, tint, sides, options)
	sides = sides or 8
	local across = 2 * radius * math.cos(math.pi / sides)
	local edge = 2 * radius * math.sin(math.pi / sides)
	for index = 0, sides / 2 - 1 do
		local place = frame * turn(index * 360 / sides)
		solid(place, v3(across, height - index * 0.12, edge), tint, options)
	end
end

function kit.gear(frame, radius, height, tint, teeth, options)
	kit.disc(frame, radius, height, tint, 12, options)
	for index = 0, teeth - 1 do
		local place = frame * turn(index * 360 / teeth) * at(0, height * 0.08, -radius)
		local size = v3(radius * 0.3, height * 0.84, radius * 0.36)
		solid(place, size, tint, options)
	end
end

-- Arco escalonado en el plano XY de `frame`.
function kit.arch(frame, span, height, depth, tint)
	local leg = math.max(6, span * 0.14)
	local steps = 3
	local rise = height * 0.12
	local straight = height - rise * steps
	for _, x in { -1, 1 } do
		solid(frame * at(x * span / 2, 0, 0), v3(leg, straight, depth), tint, { studs = "all" })
		for index = 1, steps do
			local offset = span / 2 - index * leg * 0.72
			local place = frame * at(x * offset, straight + (index - 1) * rise - rise * 0.4, 0)
			solid(place, v3(leg, rise * 1.4, depth), tint, { studs = "all" })
		end
	end
	local gap = span - steps * leg * 1.44 + leg
	solid(frame * at(0, height - rise * 0.6, 0), v3(gap, rise, depth), tint, { studs = "all" })
end

-- Aguja de roca: bloques cada vez más estrechos y algo girados.
function kit.spire(frame, width, height, tint, cap)
	local shares = { 0.42, 0.3, 0.18, 0.1 }
	local base = 0
	for index, share in shares do
		local w = width * (1.18 - index * 0.22)
		local last = index == #shares
		local place = frame * at(0, base, 0) * turn((index - 1) * 17)
		solid(place, v3(w, height * share, w), last and cap or tint)
		base += height * share
	end
end

-- Anillo de terreno alrededor de un hueco central. `layers` va de abajo arriba:
-- { grosor, color }. La suma de los grosores es la altura del terreno.
function kit.ring(outer, inner, layers, from)
	local base = from or -8
	for _, layer in layers do
		local height = layer[1]
		local wide = (outer.X - inner.X) / 2
		local deep = (outer.Z - inner.Z) / 2
		for _, s in { -1, 1 } do
			local x, z = s * (inner.X + wide) / 2, s * (inner.Z + deep) / 2
			solid(at(x, base, 0), v3(wide, height, outer.Z), layer[2])
			solid(at(0, base, z), v3(inner.X, height, deep), layer[2])
		end
		base += height
	end
end

function kit.tree(frame, height, canopy)
	local trunk, leaf = rgb(122, 78, 48), rgb(74, 160, 78)
	local w = canopy * 0.2
	solid(frame, v3(w, height, w), trunk)
	solid(frame * turn(45), v3(w * 1.5, height * 0.12, w * 1.5), trunk)
	solid(frame * at(0, height, 0), v3(canopy, canopy * 0.16, canopy), leaf)
	local upper = frame * at(0, height + canopy * 0.16, 0)
	solid(upper, v3(canopy * 0.74, canopy * 0.16, canopy * 0.74), leaf:Lerp(color.White, 0.08))
	local crown = v3(canopy * 0.42, canopy * 0.14, canopy * 0.42)
	solid(upper * at(0, canopy * 0.16, 0), crown, leaf:Lerp(color.White, 0.16))
	for index = 0, 3 do
		local vine = frame * turn(index * 90 + 20) * at(canopy * 0.42, 0, canopy * 0.3)
		local length = height * (0.18 + index * 0.05)
		decor(vine * at(0, height - length, 0), v3(1.2, length, 1.2), rgb(58, 128, 62))
	end
end

function kit.cloud(position, scale)
	local options = { studs = "none", alpha = 0.05 }
	local base = at(position)
	decor(base, v3(60, 9, 30) * scale, color.White, options)
	decor(base * at(-6 * scale, 5 * scale, 2 * scale), v3(34, 12, 24) * scale, color.White, options)
	decor(
		base * at(20 * scale, -3 * scale, -8 * scale),
		v3(30, 8, 26) * scale,
		color.White,
		options
	)
end

-- Manto de nubes que tapa el vacío hasta el horizonte. Recoge los cuerpos: si siguieran
-- cayendo, la cámara esperaría la reaparición viendo un cielo vacío.
function kit.horizon(tint)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			decor(at(x * 1000, -62, z * 1000), v3(2000, 2, 2000), tint, { studs = "none" }).CanCollide =
				true
		end
	end
end

-- Nubes alrededor del mapa, siempre en el mismo sitio.
function kit.sky(count, radius, low, high)
	kit.group("Sky")
	for index = 1, count do
		local angle = (index + random:unit() * 0.6) * 2 * math.pi / count
		local distance = radius * (1 + random:unit() * 0.5)
		local y = low + (high - low) * random:unit()
		local position = v3(math.cos(angle) * distance, y, math.sin(angle) * distance)
		kit.cloud(position, 1 + random:unit() * 1.4)
	end
end

function kit.flag(frame, height, tint)
	solid(frame, v3(1.6, height, 1.6), rgb(110, 76, 52))
	decor(frame * at(6, height - 9, 0), v3(11, 8, 0.6), tint, { studs = "none" })
end

-- Muro a lo largo de X en celdas; las une en los rectángulos más grandes posibles para
-- que cada impacto corte pocas piezas. `skip(columna, fila)` deja huecos.
function kit.wall(frame, columns, rows, size, skip, tint)
	local used = {}
	local function free(column, row)
		return column <= columns
			and row <= rows
			and not used[column + row * 1000]
			and not (skip and skip(column, row))
	end
	for row = 1, rows do
		for column = 1, columns do
			if not free(column, row) then
				continue
			end
			local right, top = column, row
			while free(right + 1, row) do
				right += 1
			end
			local grows = true
			while grows do
				for c = column, right do
					grows = grows and free(c, top + 1)
				end
				if grows then
					top += 1
				end
			end
			for c = column, right do
				for r = row, top do
					used[c + r * 1000] = true
				end
			end
			local x = ((column + right) / 2 - (columns + 1) / 2) * size.X
			local width, height = right - column + 1, top - row + 1
			local place = frame * at(x, (row - 1) * size.Y, 0)
			brick(place, v3(width * size.X, height * size.Y, size.Z), tint)
		end
	end
end

-- Cobertura baja en L.
function kit.cover(frame, tint)
	brick(frame, v3(14, 6, 3), tint)
	brick(frame * at(-5.5, 0, 5), v3(3, 9, 7), tint)
end

-- Casa rompible de 30 x 17 x 24 con puertas y ventanas.
function kit.house(frame, tint)
	local size = v3(6, 5, 3)
	local function door(column, row)
		return column == 3 and row <= 2
	end
	local function window(column, row)
		return column == 2 and row == 2
	end
	kit.wall(frame * at(0, 0, -10.5), 5, 3, size, door, tint)
	kit.wall(frame * at(0, 0, 10.5), 5, 3, size, door, tint)
	kit.wall(frame * at(-13.5, 0, 0) * turn(90), 3, 3, size, window, tint)
	kit.wall(frame * at(13.5, 0, 0) * turn(90), 3, 3, size, window, tint)
	brick(frame * at(0, 15, 0), v3(30, 2, 24), tint and tint:Lerp(color.White, 0.15))
end

-- Almenas sobre el borde superior de un muro a lo largo de X.
function kit.battlements(frame, length, depth, tint)
	local count = math.floor(length / 10)
	for index = 1, count do
		solid(frame * at((index - (count + 1) / 2) * length / count, 0, 0), v3(5, 5, depth), tint)
	end
end

function kit.build(name, make)
	map = Instance.new("Model")
	map.Name = name
	-- Los rayos del gancho necesitan que el mapa exista siempre en el cliente.
	map.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local seed = 7
	random = {
		unit = function()
			seed = (seed * 16807) % 2147483647
			return seed / 2147483647
		end,
	}
	dark = false
	kit.group("Base")
	-- Red de seguridad: quien se sale del mapa muere enseguida en vez de caer sin fin.
	local net = box("Void", at(0, -45, 0), v3(2000, 10, 2000), color.Ink, {
		tag = "Hazard",
		ghost = true,
		alpha = 1,
	})
	net:SetAttribute("Damage", 1000)
	make(kit)
	return map
end

return kit
