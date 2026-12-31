-- 02 · Cráter de magma. Un pozo de 110 studs con una columna de basalto en medio.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local basalt, scorched, rock = kit.rgb(66, 64, 76), kit.rgb(96, 72, 70), kit.rgb(158, 156, 168)
	local lava, hot = kit.rgb(255, 98, 20), kit.rgb(255, 178, 40)
	local TOP = 110

	kit.liquid(v3(300, 1, 250), lava, { damage = 90, glow = true, alpha = 0, floor = scorched })
	for column = 0, 8 do
		for row = 0, 6 do
			if (column + row) % 2 == 0 then
				local x, z = (column - 4) * 32, (row - 3) * 34
				kit.decor(at(x, -0.4, z), v3(30, 0.6, 32), hot, { glow = true })
			end
		end
	end

	kit.group("Rim")
	kit.ring(v3(470, 0, 370), v3(290, 0, 236), { { 66, scorched }, { 40, basalt }, { 12, rock } })
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			-- El borde baja en escalones irregulares hacia el pozo.
			kit.solid(at(x * 126, -8, z * 98), v3(38, 114, 40), basalt)
			kit.solid(at(x * 98, -8, z * 108), v3(20, 96, 20), scorched)
			kit.solid(at(x * 136, -8, z * 68), v3(18, 84, 22), scorched)
			kit.spire(at(x * 206, TOP, z * 158) * turn(x * z * 12), 46, 128, basalt, lava)
			kit.spire(at(x * 128, TOP, z * 166) * turn(30), 30, 84, basalt)
		end
	end
	for _, s in { -1, 1 } do
		for _, x in { -62, 58 } do
			local fall = at(x * s, 0, s * 117.4)
			kit.decor(fall, v3(18, TOP, 1.6), lava, { glow = true })
			kit.decor(fall * at(3, 0, -s * 0.4), v3(6, TOP, 1.6), hot, { glow = true })
			kit.decor(at(x * s, TOP, s * 150), v3(18, 0.4, 66), lava, { glow = true })
		end
	end

	kit.group("Center")
	kit.disc(at(0, -8, 0), 60, 40, scorched, 8)
	kit.disc(at(0, -8, 0) * turn(15), 51, 92, basalt, 8)
	kit.disc(at(0, -8, 0), 46, 128, basalt, 12)
	kit.disc(at(0, 120, 0), 46, 2, color.Dark, 12)
	kit.hill(at(0, 122, 0), 40)
	for index = 0, 7 do
		-- En diagonal: los cuatro puentes llegan despejados.
		local base = at(0, 122, 0) * turn(index * 45 + 22.5) * at(0, 0, -35)
		kit.solid(base, v3(9, 6, 9), color.Dark)
		kit.solid(base * at(0, 6, 0), v3(7, 34, 7), basalt)
		kit.solid(base * at(0, 40, 0), v3(5, 9, 5), basalt)
		kit.solid(base * at(0, 49, 0), v3(2.6, 5, 2.6), hot, { glow = true })
	end

	-- Marco gigante sobre el cráter.
	kit.group("Frame")
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local foot = at(x * 78, -8, z * 66)
			kit.solid(foot, v3(34, 38, 34), basalt)
			kit.solid(foot * turn(10), v3(25, 84, 25), basalt)
			kit.solid(foot, v3(13, 240, 13), color.Ink, { studs = "all" })
			kit.socket(at(x * 78, 238, z * 66), 17)
			kit.socket(at(x * 78, 160, z * 66), 15)
		end
		kit.solid(at(x * 78, 233, 0), v3(8, 8, 116), color.Ink, { studs = "all" })
		kit.solid(at(0, 233, x * 66), v3(140, 8, 8), color.Ink, { studs = "all" })
		kit.socket(at(0, 237, x * 66), 11)
	end
	kit.solid(at(0, 234, 0), v3(148, 7, 8), color.Ink, { studs = "all" })
	kit.beam(v3(0, 236, 0), v3(0, 200, 0), 3, color.Ink)
	kit.socket(at(0, 196, 0), 11)

	kit.sides(function(side, team, tint)
		kit.group(team)
		kit.solid(side * at(-205, TOP, 0), v3(50, 14, 92), basalt)
		kit.solid(side * at(-205, TOP + 14, 0), v3(50, 2, 92), tint)
		kit.solid(side * at(-229, TOP + 16, 0), v3(4, 22, 92), basalt)
		kit.spawns(side * at(-214, TOP + 16, 0) * turn(-90), team)
		for _, z in { -34, 34 } do
			kit.ramp(side * at(-166, TOP, z) * turn(-90), 20, 16, 28, rock)
			kit.flag(side * at(-184, TOP + 16, z * 1.25), 28, tint)
			kit.brick(side * at(-182, TOP + 16, z * 0.32), v3(3, 7, 16), tint)
		end

		-- Puentes largos apoyados en agujas que salen de la lava.
		kit.bridge((side * at(-145, TOP, 0)).Position, (side * at(-44, 121, 0)).Position, 18, 4)
		kit.solid(side * at(-94, -8, 0) * turn(20), v3(14, 119, 14), basalt)
		kit.brick(side * at(-120, 112.7, -8), v3(16, 6, 2))
		kit.brick(side * at(-70, 118.2, 8), v3(16, 6, 2))
		kit.bridge(
			(side * at(0, TOP, -118)).Position,
			(side * at(0, 121, -44)).Position,
			18,
			3,
			{ skip = { [2] = true } }
		)
		kit.solid(side * at(0, -8, -82), v3(10, 108, 10), basalt)

		-- Repisas bajas: el mejor botín queda a un resbalón del magma.
		kit.solid(side * at(-52, 28, -106), v3(30, 6, 24), rock)
		kit.pickup(side * at(-52, 34, -106))
		kit.solid(side * at(58, 62, -108), v3(24, 5, 20), rock)

		kit.solid(side * at(-160, TOP, -96), v3(22, 48, 22), basalt)
		kit.pickup(side * at(-160, TOP + 48, -96))
		kit.cover(side * at(-164, TOP, 62) * turn(90))
		kit.cover(side * at(-70, TOP, -140))
		kit.cover(side * at(84, TOP, -146) * turn(180))
		kit.wall(side * at(-166, TOP, 118), 5, 4, v3(6, 5, 3), function(column, row)
			return row > column
		end)
		kit.pickup(side * at(-150, TOP, 140))
	end)
	kit.horizon(kit.rgb(236, 206, 190))
	kit.sky(10, 460, 20, 260)
end
