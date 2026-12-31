-- 08 · Bastiones gemelos. Dos castillos separados por un cañón de 120 studs.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local stone, rock = kit.rgb(172, 176, 192), kit.rgb(118, 122, 142)
	local sand, gold = kit.rgb(230, 204, 148), kit.rgb(250, 196, 46)
	local TOP = 120

	kit.liquid(
		v3(124, 1, 390),
		kit.rgb(38, 132, 224),
		{ depth = 3, alpha = 0.25, floor = kit.rgb(30, 90, 150) }
	)

	kit.group("Bridge")
	kit.solid(at(0, TOP - 10, 0), v3(112, 10, 50), stone)
	for _, x in { -1, 1 } do
		kit.solid(at(x * 34, -4, 0), v3(16, TOP - 6, 34), rock)
		kit.solid(at(x * 27, TOP - 26, 0), v3(20, 16, 32), rock)
		kit.solid(at(x * 17, TOP - 17, 0), v3(20, 7, 30), rock)
		for _, z in { -23.5, 23.5 } do
			kit.solid(at(x * 40, TOP, z), v3(26, 5, 3), color.Pale)
		end
	end
	kit.solid(at(0, TOP, 0), v3(48, 2, 48), color.Pale)
	kit.hill(at(0, TOP + 2, 0), 42)
	kit.arch(at(0, TOP + 2, 0) * turn(90), 54, 74, 10, gold)
	kit.crown(at(0, TOP + 76, 0) * turn(90), 26)
	kit.socket(at(0, TOP + 64, 0), 8)

	-- Fin del cañón: farallones con cascada.
	kit.group("Canyon")
	for _, s in { -1, 1 } do
		kit.solid(at(0, -8, s * 188), v3(130, 178, 22), rock)
		kit.solid(at(s * 30, 170, s * 188), v3(50, 34, 20), rock)
		kit.decor(
			at(0, 0, s * 176.4),
			v3(34, 170, 1.4),
			kit.rgb(110, 196, 250),
			{ alpha = 0.15, studs = "none" }
		)
		kit.decor(
			at(-6, 0, s * 175.4),
			v3(8, 170, 1),
			color.White,
			{ alpha = 0.25, studs = "none" }
		)
		kit.decor(at(0, 0, s * 170), v3(42, 5, 12), color.White, { alpha = 0.35, studs = "none" })
	end

	-- Torre con almenas; `mast` añade un mástil con anclaje.
	local function keep(frame, width, height, tint, mast)
		kit.solid(frame, v3(width, height, width), tint, { studs = "all" })
		for index = 0, 3 do
			local edge = frame * turn(index * 90) * at(0, height, -(width / 2 - 2))
			kit.battlements(edge, width - 2, 4, tint:Lerp(color.White, 0.12))
			kit.decor(
				frame * turn(index * 90) * at(0, height * 0.5, -width / 2),
				v3(6, 12, 0.6),
				color.Dark
			)
		end
		if mast then
			kit.solid(frame * at(0, height, 0), v3(8, mast, 8), color.Ink, { studs = "all" })
			kit.socket(frame * at(0, height + mast + 5, 0), 12)
			kit.socket(frame * at(0, height + mast * 0.45, 0), 10)
		end
	end

	kit.sides(function(side, team, tint)
		kit.group(team)
		local pale = tint:Lerp(color.White, 0.3)
		-- Meseta y paredes del cañón con repisas.
		kit.solid(side * at(-152, -8, 0), v3(192, 104, 400), rock)
		kit.solid(side * at(-152, 96, 0), v3(192, TOP - 96, 400), stone)
		for _, ledge in
			{
				{ -48, -120, 34, 46 },
				{ -50, -78, 70, 30 },
				{ -49, 66, 26, 52 },
				{ -51, 124, 82, 40 },
			}
		do
			kit.solid(side * at(ledge[1], -8, ledge[2]), v3(18, ledge[3] + 8, ledge[4]), rock)
		end
		kit.pickup(side * at(-47, 34, -120))
		-- Aguja de piedra que cruza todo el cañón.
		kit.solid(side * at(-14, -8, -76) * turn(18), v3(24, 62, 24), rock)
		kit.solid(side * at(-14, 54, -76) * turn(30), v3(15, 150, 15), rock)
		kit.socket(side * at(-14, 209, -76), 11)

		-- Puentes laterales rompibles.
		kit.bridge(
			(side * at(-57, TOP, 112)).Position,
			(side * at(57, TOP, 112)).Position,
			18,
			4,
			{ tints = { sand, color.Red } }
		)
		for _, z in { 104, 120 } do
			kit.brick(side * at(-24, TOP, z), v3(26, 5, 2), sand)
		end

		-- Muralla frontal con puerta y almenas.
		for _, z in { -56, 56 } do
			local face = side * at(-96, TOP, z) * turn(90)
			kit.brick(face * at(-17, 0, 0), v3(34, 36, 9), stone)
			kit.brick(face * at(17, 0, 0), v3(34, 36, 9), pale)
			kit.brick(face * at(0, 36, -2.5), v3(68, 5, 4), tint)
		end
		kit.solid(side * at(-96, TOP + 26, 0), v3(12, 14, 46), color.Ink)
		kit.battlements(side * at(-96, TOP + 40, 0) * turn(90), 46, 10, tint)
		keep(side * at(-92, TOP, -108), 38, 68, tint, 74)
		keep(side * at(-92, TOP, 108), 38, 44, tint, 48)

		-- Muros laterales permanentes con adarve.
		for _, z in { -142, 142 } do
			kit.solid(side * at(-164, TOP, z), v3(122, 38, 12), stone)
			kit.battlements(side * at(-164, TOP + 38, z + (z > 0 and 4 or -4)), 122, 4, tint)
			kit.solid(side * at(-164, TOP + 12, z), v3(30, 6, 12.6), pale)
		end
		keep(side * at(-228, TOP, -142), 42, 118, color.Ink)
		keep(side * at(-228, TOP, 142), 42, 150, color.Ink)

		-- Torre del homenaje detrás de la aparición.
		kit.solid(side * at(-216, TOP, 0), v3(56, 22, 92), stone)
		kit.solid(side * at(-216, TOP + 22, 0), v3(56, 2, 92), color.Pale)
		keep(side * at(-232, TOP + 24, 0), 30, 124, tint, 40)
		kit.spawns(side * at(-206, TOP + 24, 0) * turn(-90), team)
		for _, z in { -40, 40 } do
			kit.brick(side * at(-190, TOP + 24, z * 0.6), v3(4, 8, 20), pale)
			kit.flag(side * at(-192, TOP + 24, z), 30, tint)
		end
		kit.ramp(side * at(-174, TOP, 0) * turn(-90), 26, 24, 30, color.Pale)

		-- Patio.
		kit.house(side * at(-150, TOP, -92), sand)
		kit.pickup(side * at(-150, TOP, -92))
		kit.cover(side * at(-132, TOP, 34) * turn(90), tint)
		kit.cover(side * at(-128, TOP, -30) * turn(90), pale)
		kit.wall(side * at(-146, TOP, 88), 7, 5, v3(6, 5, 3), function(column, row)
			return row > column or column == 4 and row <= 2
		end, sand)
		kit.pickup(side * at(-150, TOP, 112))
	end)
	kit.horizon(kit.rgb(214, 226, 246))
	kit.sky(12, 480, 90, 320)
end
