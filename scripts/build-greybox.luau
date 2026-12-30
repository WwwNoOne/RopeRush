-- Genera maps/Greybox.rbxm, el mapa de pruebas.
--   lune run scripts/build-greybox.luau
--
-- Código visual y etiquetas (CollectionService) que usarán los sistemas:
--   Permanent     azul / gris   nunca se destruye
--   Destructible  rojo          sección que el sistema de destrucción puede eliminar
--   SwingTarget   amarillo      anclaje con asistencia de puntería del gancho
--   PickupSpawn   verde         punto de aparición de paquetes
--   HillZone      cian          volumen de captura
--   TeamSpawn     color equipo  atributo Team = "Blue" | "Red"
--   WeaponTarget  naranja       diana
--   JoinPad       verde claro   plataforma para entrar en la partida
-- Morado: atributo NoGrapple, el gancho no se engancha.

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Instance, Vector3, CFrame = roblox.Instance, roblox.Vector3, roblox.CFrame
local Color3, UDim2, Enum = roblox.Color3, roblox.UDim2, roblox.Enum

local rgb = Color3.fromRGB
local INK, STONE, FLOOR = rgb(44, 58, 104), rgb(146, 152, 176), rgb(188, 194, 212)
local RED, YELLOW, GREEN = rgb(214, 84, 72), rgb(250, 200, 50), rgb(70, 200, 110)
local CYAN, ORANGE, PURPLE = rgb(40, 215, 215), rgb(255, 130, 45), rgb(130, 90, 180)
local WOOD, RED_DARK = rgb(170, 125, 80), rgb(184, 62, 54)
local TEAM = { Blue = rgb(40, 180, 200), Red = rgb(235, 90, 95) }

local at, turn = CFrame.new, function(degrees)
	return CFrame.Angles(0, math.rad(degrees), 0)
end

local map = Instance.new("Model")
map.Name = "Greybox"
-- Los rayos del gancho necesitan que el mapa exista siempre en el cliente.
map.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

local function group(name)
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = map
	return folder
end

local function part(parent, name, frame, size, color, tag, class)
	local p = Instance.new(class or "Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = frame
	p.Color = color
	p.Material = Enum.Material.Plastic
	p.TopSurface = Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Smooth
	if tag then
		p:AddTag(tag)
	end
	p.Parent = parent
	return p
end

-- `frame` es el centro de la base: las alturas se leen directamente desde el suelo.
local function solid(parent, name, frame, size, color, class)
	return part(parent, name, frame * at(0, size.Y / 2, 0), size, color, "Permanent", class)
end

-- Dos tonos alternos para distinguir las piezas vecinas.
local dark = false
local function brick(parent, frame, size)
	dark = not dark
	local color = dark and RED_DARK or RED
	return part(parent, "Brick", frame * at(0, size.Y / 2, 0), size, color, "Destructible")
end

local function ghost(p)
	p.CanCollide = false
	p.CanQuery = false
	return p
end

local function socket(parent, frame)
	return part(parent, "Socket", frame, Vector3.new(9, 9, 9), YELLOW, "SwingTarget")
end

-- Sube desde el frente (-Z) hasta `rise` en el fondo (+Z). `frame` es el centro de la base.
local function ramp(parent, frame, width, rise, run)
	return solid(parent, "Ramp", frame, Vector3.new(width, rise, run), YELLOW, "WedgePart")
end

local function label(parent, frame, text, height)
	local holder = part(parent, "Label", frame, Vector3.new(1, 1, 1), INK)
	holder.Transparency = 1
	holder.CanTouch = false
	ghost(holder)
	local lines = #string.split(text, "\n")
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.new((height or 2) * 14, 0, (height or 2) * lines, 0)
	gui.LightInfluence = 0
	gui.MaxDistance = (height or 2) * 110
	local box = Instance.new("TextLabel")
	box.Size = UDim2.new(1, 0, 1, 0)
	box.BackgroundTransparency = 1
	box.Text = text
	box.TextScaled = true
	box.FontFace = roblox.Font.fromEnum(Enum.Font.GothamBold)
	box.TextColor3 = rgb(255, 255, 255)
	box.TextStrokeTransparency = 0
	box.TextStrokeColor3 = rgb(18, 31, 54)
	box.Parent = gui
	gui.Parent = holder
end

-- Muro destruible a lo largo de X. `skip(columna, fila)` deja huecos.
-- Une las celdas en los rectángulos más grandes posibles: el motor resuelve más o
-- menos un corte por fotograma, así que conviene que cada impacto toque pocas piezas.
local function wall(parent, frame, columns, rows, size, skip)
	local used = {}
	local function free(column, row)
		return column <= columns
			and row <= rows
			and not used[column + row * 1000]
			and not (skip and skip(column, row))
	end
	for row = 1, rows do
		for column = 1, columns do
			if free(column, row) then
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
				brick(
					parent,
					frame * at(x, (row - 1) * size.Y, 0),
					Vector3.new(width * size.X, height * size.Y, size.Z)
				)
			end
		end
	end
end

-- Casa 30 x 15 x 24 con puertas al frente y al fondo, ventanas y techo destruible.
local function house(parent, frame)
	local size = Vector3.new(6, 5, 3)
	local function door(column, row)
		return column == 3 and row <= 2
	end
	local function window(column, row)
		return column == 2 and row == 2
	end
	wall(parent, frame * at(0, 0, -10.5), 5, 3, size, door)
	wall(parent, frame * at(0, 0, 10.5), 5, 3, size, door)
	wall(parent, frame * at(-13.5, 0, 0) * turn(90), 3, 3, size, window)
	wall(parent, frame * at(13.5, 0, 0) * turn(90), 3, 3, size, window)
	brick(parent, frame * at(0, 15, 0), Vector3.new(30, 2, 24))
end

local function pickup(parent, frame)
	local size = Vector3.new(8, 0.4, 8)
	return part(parent, "PickupSpawn", frame * at(0, 0.2, 0), size, GREEN, "PickupSpawn")
end

-- Poste con brazo hacia -X y anclaje en la punta.
local function gantry(parent, frame, height, reach)
	solid(parent, "Post", frame, Vector3.new(8, height, 8), INK)
	local length = reach - 4
	solid(parent, "Arm", frame * at(-4 - length / 2, height - 6, 0), Vector3.new(length, 6, 6), INK)
	socket(parent, frame * at(-reach, height - 7, 0))
end

----------------------------------------------------------------------
-- Centro: caminos de color desde la aparición hacia cada zona
----------------------------------------------------------------------
do
	local hub = group("Hub")
	local roads = {
		{ 0, 150, CYAN, "ARENA" },
		{ 90, 60, PURPLE, "MOVIMIENTO" },
		{ -90, 60, ORANGE, "ARMAS" },
		{ 180, 50, RED, "DESTRUCCIÓN Y FÍSICA" },
	}
	for _, road in roads do
		local degrees, length, color, name = table.unpack(road)
		local axis = turn(degrees)
		local strip = Vector3.new(8, 0.1, length)
		solid(hub, "Road", axis * at(0, 0, -10 - length / 2), strip, color)
		label(hub, axis * at(0, 13, -46), name, 4)
	end
	local pad = Vector3.new(14, 0.4, 14)
	part(hub, "JoinPad", at(20, 0.2, -20), pad, rgb(120, 235, 130), "JoinPad")
	label(hub, at(20, 8, -20), "JUGAR", 3)
	gantry(hub, at(30, 0, -75), 54, 30)
	gantry(hub, at(-30, 0, -130) * turn(180), 62, 30)
end

----------------------------------------------------------------------
-- Norte: arena simétrica por rotación con la colina en el centro
----------------------------------------------------------------------
do
	local arena = group("Arena")
	local center = at(0, 0, -270)
	solid(arena, "Floor", center, Vector3.new(260, 1, 220), FLOOR)
	local ground = center * at(0, 1, 0)

	-- Colina: cubierta a 15 studs con paso por debajo.
	solid(arena, "HillDeck", ground * at(0, 11, 0), Vector3.new(48, 3, 48), STONE)
	local zone = part(
		arena,
		"HillZone",
		ground * at(0, 20, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Vector3.new(12, 34, 34),
		CYAN,
		"HillZone"
	)
	zone.Shape = Enum.PartType.Cylinder
	zone.Transparency = 0.75
	zone.CastShadow = false
	ghost(zone)
	label(arena, ground * at(0, 32, 0), "COLINA", 4)
	pickup(arena, ground)

	for index, team in { "Blue", "Red" } do
		-- Cada equipo mira al centro desde su lado; el segundo es el primero girado 180 grados.
		local side = ground * turn(index == 1 and 0 or 180)

		for _, z in { -18, 18 } do
			solid(arena, "HillLeg", side * at(-18, 0, z), Vector3.new(12, 11, 12), STONE)
		end
		ramp(arena, side * at(0, 0, -38), 14, 14, 28)

		-- Marco de anclajes alrededor de la colina.
		for _, z in { -48, 48 } do
			solid(arena, "FramePost", side * at(-48, 0, z), Vector3.new(8, 66, 8), INK)
			socket(arena, side * at(-48, 70.5, z))
		end
		solid(arena, "FrameBeam", side * at(-48, 60, 0), Vector3.new(6, 6, 88), INK)
		solid(arena, "FrameBeam", side * at(0, 60, -48), Vector3.new(88, 6, 6), INK)
		socket(arena, side * at(-48, 55.5, 0))
		socket(arena, side * at(0, 55.5, -48))

		-- Base del equipo, al nivel de la colina.
		solid(arena, "TeamBase", side * at(-108, 0, 0), Vector3.new(36, 14, 50), STONE)
		solid(arena, "BaseShield", side * at(-124, 14, 0), Vector3.new(4, 12, 50), INK)
		ramp(arena, side * at(-108, 0, 39) * turn(180), 16, 14, 28)
		for _, z in { -14, 0, 14 } do
			local size = Vector3.new(6, 0.4, 6)
			local frame = side * at(-116, 14.2, z) * turn(-90)
			local point =
				part(arena, "TeamSpawn", frame, size, TEAM[team], "TeamSpawn", "SpawnLocation")
			point:SetAttribute("Team", team)
			point.Neutral = false -- El servidor le pone el color del equipo.
			point.Duration = 3 -- Segundos de protección al aparecer.
		end
		for _, z in { -16, 16 } do
			wall(arena, side * at(-93, 14, z) * turn(90), 2, 1, Vector3.new(6, 5, 3))
		end

		-- Puente destruible sobre pilares permanentes.
		brick(arena, side * at(-57, 12, 0), Vector3.new(66, 2, 10))
		for _, x in { -46, -68 } do
			solid(arena, "BridgePillar", side * at(x, 0, 0), Vector3.new(4, 12, 8), STONE)
		end

		-- Casa con paquete, ruina con roca permanente y coberturas bajas.
		house(arena, side * at(-76, 0, -68))
		pickup(arena, side * at(-76, 0, -68))
		solid(arena, "Rock", side * at(-76, 0, 72), Vector3.new(14, 10, 14), STONE)
		wall(arena, side * at(-76, 0, 58), 6, 4, Vector3.new(6, 5, 3), function(column, row)
			return row > column
		end)
		for _, x in { -30, 30 } do
			wall(arena, side * at(x, 0, -76), 3, 1, Vector3.new(6, 5, 3))
		end

		-- Torre con paquete: arriba solo se llega con el gancho.
		solid(arena, "PickupTower", side * at(0, 0, -96), Vector3.new(16, 38, 16), INK)
		pickup(arena, side * at(0, 38, -96))
		gantry(arena, side * at(-104, 0, -96) * turn(180), 56, 38)
		gantry(arena, side * at(-104, 0, 96) * turn(180), 56, 38)
	end
end

----------------------------------------------------------------------
-- Oeste: movimiento. En esta zona -Z local apunta hacia -X del mundo.
----------------------------------------------------------------------
do
	local zone = group("Movement")
	-- 1. Balanceo con separaciones y alturas crecientes.
	local lane = at(-80, 0, -45) * turn(90)
	label(zone, lane * at(0, 9, -4), "BALANCEO\nseparación creciente", 2)
	local distance = 0
	for index, gap in { 50, 60, 75, 90, 110, 130, 150 } do
		distance += gap
		local height = 46 + index * 6
		local flip = index % 2 == 0 and 180 or 0
		gantry(zone, lane * at(0, 0, -distance) * turn(flip) * at(34, 0, 0), height, 28)
		solid(zone, "Mark", lane * at(0, 0, -distance), Vector3.new(24, 0.1, 1), YELLOW)
		if index > 1 then
			label(zone, lane * at(0, 5, -distance + gap / 2), `{gap} studs`, 2)
		end
	end

	-- 2. Agarre y salto desde pared, sin gancho.
	local grip = at(-150, 0, 60) * turn(90)
	for index, height in { 12, 17, 22 } do
		local block = Vector3.new(24, height, 14)
		solid(zone, "GripWall", grip * at(0, 0, -(index - 1) * 50), block, PURPLE):SetAttribute(
			"NoGrapple",
			true
		)
		label(
			zone,
			grip * at(0, height + 4, -(index - 1) * 50),
			`PARED {height} studs\nsin gancho`,
			2
		)
	end

	-- 3. Saltos a pie: el salto normal cubre unos 14 studs.
	local hop = at(-150, 0, 110) * turn(90)
	ramp(zone, hop * at(0, 0, 18) * turn(180), 16, 10, 20)
	solid(zone, "JumpPad", hop, Vector3.new(16, 10, 16), STONE)
	local offset = 0
	for _, gap in { 8, 11, 14, 18, 24 } do
		offset += gap + 16
		solid(zone, "JumpPad", hop * at(0, 0, -offset), Vector3.new(16, 10, 16), STONE)
		label(zone, hop * at(0, 15, -offset + 8 + gap / 2), `{gap}`, 3)
	end

	-- 4. Torre de planeo con marcas de distancia.
	local glide = at(-130, 0, 175) * turn(90)
	solid(zone, "GlideTower", glide, Vector3.new(24, 100, 24), INK)
	for level = 0, 1 do
		solid(
			zone,
			"Ladder",
			glide * at(0, level * 50, 13),
			Vector3.new(2, 50, 2),
			YELLOW,
			"TrussPart"
		)
	end
	label(zone, glide * at(0, 8, 18), "PLANEO\nsube por la escalera", 2)
	for mark = 50, 400, 50 do
		solid(zone, "Mark", glide * at(0, 0, -12 - mark), Vector3.new(30, 0.1, 1), YELLOW)
		label(zone, glide * at(18, 3, -12 - mark), `{mark}`, 2)
	end
end

----------------------------------------------------------------------
-- Este: armas. En esta zona -Z local apunta hacia +X del mundo.
----------------------------------------------------------------------
do
	local range = group("Weapons")
	local line = at(90, 0, 0) * turn(-90)
	solid(range, "FiringLine", line * at(0, 0, 0), Vector3.new(150, 0.2, 4), ORANGE)
	label(range, line * at(0, 7, 0), "LÍNEA DE TIRO", 2)

	-- 1. Puntería a distancias conocidas.
	for index, distance in { 25, 50, 100, 150, 200 } do
		local frame = line * at(-70 + index * 9, 0, -distance)
		solid(range, "TargetPost", frame, Vector3.new(1, 4, 1), INK)
		part(range, "Target", frame * at(0, 7, 0), Vector3.new(6, 6, 1), ORANGE, "WeaponTarget")
		label(range, frame * at(0, 12, 0), `{distance}`, 2)
	end

	-- 2. Efecto de área: dianas en anillos de 5, 10 y 15 studs.
	local blast = line * at(0, 0, -70)
	label(range, blast * at(0, 11, 0), "ÁREA\n5 / 10 / 15 studs", 2)
	part(range, "Target", blast * at(0, 2.5, 0), Vector3.new(2, 5, 2), YELLOW, "WeaponTarget")
	for ring = 1, 3 do
		for step = 0, 5 do
			local frame = blast * turn(step * 60 + ring * 30) * at(0, 2.5, -ring * 5)
			part(range, "Target", frame, Vector3.new(2, 5, 2), ORANGE, "WeaponTarget")
		end
	end

	-- 3. Penetración: muros destruibles de 1, 2 y 3 capas.
	for layers = 1, 3 do
		local frame = line * at(8 + layers * 20, 0, -50)
		brick(range, frame * at(0, 0, -(layers - 1) * 1.5), Vector3.new(16, 16, layers * 3))
		label(range, frame * at(0, 20, 0), `{layers} capa{layers > 1 and "s" or ""}`, 2)
	end

	-- 4. Coberturas permanentes de 3, 5 y 7 studs.
	for index, height in { 3, 5, 7 } do
		local frame = line * at(8 + index * 20, 0, -95)
		solid(range, "Cover", frame, Vector3.new(12, height, 3), STONE)
		label(range, frame * at(0, height + 3, 0), `{height}`, 2)
	end

	-- 5. Empuje: cajas sueltas sobre una plataforma estrecha.
	local push = line * at(0, 0, -140)
	solid(range, "PushPlatform", push, Vector3.new(44, 12, 8), STONE)
	label(range, push * at(0, 20, 0), "EMPUJE", 2)
	for index = -2, 2 do
		local crate = Vector3.new(4, 4, 4)
		part(range, "Crate", push * at(index * 8, 14.05, 0), crate, WOOD).Anchored = false
	end

	-- 6. Rebotes: recinto abierto hacia la línea con paneles a 45 grados.
	local bounce = line * at(54, 0, -150)
	label(range, bounce * at(0, 22, 24), "REBOTES", 2)
	solid(range, "BounceWall", bounce * at(0, 0, -25), Vector3.new(54, 16, 4), INK)
	solid(range, "BounceWall", bounce * at(-25, 0, 0), Vector3.new(4, 16, 46), INK)
	solid(range, "BounceWall", bounce * at(25, 0, 0), Vector3.new(4, 16, 46), INK)
	solid(range, "BouncePanel", bounce * at(-13, 0, -12) * turn(45), Vector3.new(14, 16, 2), STONE)
	solid(range, "BouncePanel", bounce * at(13, 0, -12) * turn(-45), Vector3.new(14, 16, 2), STONE)
	part(range, "Target", bounce * at(0, 5, 14), Vector3.new(4, 6, 1), ORANGE, "WeaponTarget")
end

----------------------------------------------------------------------
-- Sur: destrucción y física. En esta zona -Z local apunta hacia +Z del mundo.
----------------------------------------------------------------------
do
	local lab = group("Destruction")
	local base = at(0, 0, 60) * turn(180)

	-- 1. Casa completa.
	house(lab, base * at(-60, 0, -40))
	label(lab, base * at(-60, 24, -40), "CASA DESTRUIBLE", 2)

	-- 2. Techo destruible: comprueba el gancho cuando desaparece el anclaje.
	local roof = base * at(50, 0, -50)
	for _, x in { -34, 34 } do
		for _, z in { -22, 22 } do
			solid(lab, "RoofPost", roof * at(x, 0, z), Vector3.new(6, 58, 6), INK)
		end
		solid(lab, "RoofBeam", roof * at(x, 52, 0), Vector3.new(6, 6, 38), INK)
	end
	brick(lab, roof * at(0, 52, 0), Vector3.new(60, 3, 36))
	label(lab, roof * at(0, 12, 26), "TECHO DESTRUIBLE\nel anclaje desaparece", 2)

	-- 3. Torre maciza.
	for level = 0, 2 do
		brick(lab, base * at(-60, level * 16, -110), Vector3.new(16, 16, 16))
	end
	label(lab, base * at(-60, 54, -110), "TORRE", 2)

	-- 4. Pendientes.
	for index, degrees in { 15, 30, 45, 60 } do
		local rise = 24 * math.tan(math.rad(degrees))
		local frame = base * at(index * 22 - 16, 0, -120)
		ramp(lab, frame * turn(180), 16, rise, 24)
		label(lab, frame * at(0, 6, 18), `{degrees}°`, 2)
	end

	-- 5. Pila de cajas con física real; el gancho las rechaza por no estar ancladas.
	for row = 0, 3 do
		for column = 1, 4 - row do
			local frame = base * at(-112 + (column - (5 - row) / 2) * 5.1, 2.5 + row * 5, -60)
			part(lab, "Crate", frame, Vector3.new(5, 5, 5), WOOD).Anchored = false
		end
	end
	label(lab, base * at(-112, 26, -60), "CAJAS SUELTAS", 2)
end

fs.writeFile("maps/Greybox.rbxm", roblox.serializeModel({ map }))

local counts = { total = 0 }
for _, item in map:GetDescendants() do
	if item:IsA("BasePart") then
		counts.total += 1
		for _, tag in item:GetTags() do
			counts[tag] = (counts[tag] or 0) + 1
		end
	end
end
for tag, count in counts do
	print(tag, count)
end
