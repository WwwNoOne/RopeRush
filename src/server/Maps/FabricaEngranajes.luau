-- 07 · Fábrica de engranajes. Un engranaje gigante sobre un pozo de máquinas.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local plate, machine = kit.rgb(184, 188, 204), kit.rgb(58, 66, 92)
	local orange, teal, brass = kit.rgb(242, 142, 60), kit.rgb(42, 168, 150), kit.rgb(238, 166, 66)
	local TOP = 112
	local upright = kit.upright

	kit.group("Pit")
	kit.solid(at(0, -8, 0), v3(260, 8, 230), kit.rgb(40, 46, 66))
	-- Metal fundido alrededor de la columna. El resto del fondo es seguro.
	for quarter = 0, 3 do
		local side = turn(quarter * 90)
		local pool = kit.decor(
			side * at(0, 0, -34),
			v3(quarter % 2 == 0 and 84 or 52, 1.2, 16),
			kit.rgb(255, 120, 30),
			{ glow = true }
		)
		pool:AddTag("Hazard")
		pool:SetAttribute("Damage", 45)
		kit.decor(side * at(0, 0, -44), v3(92, 1.6, 3), color.Yellow)
	end
	kit.ring(
		v3(480, 0, 380),
		v3(232, 0, 196),
		{ { 60, machine }, { 44, kit.rgb(84, 94, 124) }, { 16, plate } }
	)
	for quarter = 0, 3 do
		local side = turn(quarter * 90)
		local reach = quarter % 2 == 0 and 97.6 or 115.6
		for step = -3, 3 do
			local tint = step % 2 == 0 and color.Yellow or color.Dark
			kit.decor(side * at(step * 24, TOP - 14, -reach), v3(24, 7, 0.8), tint)
		end
	end

	kit.group("Center")
	kit.solid(at(0, 0, 0), v3(34, TOP - 6, 34), color.Ink, { studs = "all" })
	for index = 0, 3 do
		local arm = turn(index * 90 + 45)
		kit.beam(
			(arm * at(0, 62, -14)).Position,
			(arm * at(0, TOP - 8, -44)).Position,
			9,
			color.Ink
		)
	end
	kit.gear(at(0, 34, 0) * turn(8), 34, 9, brass, 10)
	kit.gear(at(0, TOP - 8, 0), 56, 16, plate, 12)
	kit.disc(at(0, TOP + 8, 0), 34, 2, color.Ink, 12)
	kit.hill(at(0, TOP + 10, 0), 42)
	for index = 0, 3 do
		local lamp = turn(index * 90 + 45) * at(0, TOP + 8, -46)
		kit.solid(lamp, v3(8, 4, 8), color.Yellow)
		kit.solid(lamp * at(0, 4, 0), v3(5, 16, 5), kit.rgb(255, 236, 130), { glow = true })
	end

	-- Retícula de vigas a gran altura.
	kit.group("Grid")
	for _, z in { -72, 72 } do
		kit.solid(at(0, 240, z), v3(420, 9, 9), color.Ink, { studs = "all" })
	end
	for _, x in { -196, -84, 84, 196 } do
		kit.solid(at(x, 240.3, 0), v3(9, 9, 300), color.Ink, { studs = "all" })
		for _, z in { -72, 72 } do
			local floor = math.abs(x) == 84 and -8 or TOP
			kit.solid(at(x, floor, z), v3(12, 240 - floor, 12), color.Ink, { studs = "all" })
			kit.socket(at(x, 245, z), 15)
		end
	end
	for _, x in { -40, 40 } do
		-- Ganchos de carga con un bloque colgado.
		local z = x > 0 and 72 or -72
		kit.beam(v3(x, 240, z), v3(x, 178, z), 2, color.Dark)
		kit.brick(at(x, 162, z), v3(20, 16, 20), orange)
	end

	kit.sides(function(side, team, tint)
		kit.group(team)
		-- Edificio del equipo.
		kit.solid(side * at(-214, TOP, 0), v3(52, 18, 104), kit.rgb(98, 108, 138))
		kit.solid(side * at(-230, TOP + 18, 0), v3(20, 46, 104), tint)
		kit.solid(side * at(-226, TOP + 64, 0), v3(34, 6, 112), color.Ink)
		for _, z in { -42, 42 } do
			kit.solid(side * at(-206, TOP + 18, z), v3(30, 30, 20), tint)
			kit.ramp(side * at(-176, TOP, z * 0.6) * turn(-90), 22, 18, 26, tint)
			kit.brick(side * at(-190, TOP + 18, z * 0.24), v3(3, 7, 12), teal)
		end
		kit.spawns(side * at(-206, TOP + 18, 0) * turn(-90), team)

		-- Puentes naranjas.
		kit.bridge(
			(side * at(-116, TOP, 0)).Position,
			(side * at(-60, TOP + 7, 0)).Position,
			22,
			2,
			{ tints = { orange, orange:Lerp(color.Red, 0.3) } }
		)
		kit.bridge(
			(side * at(0, TOP, -98)).Position,
			(side * at(0, TOP + 7, -60)).Position,
			22,
			1,
			{ tints = { orange } }
		)

		-- Engranajes verticales enormes, medio hundidos en el borde del pozo.
		kit.gear(side * at(-62, 134, -116) * upright, 58, 14, brass, 14)
		kit.solid(
			side * at(-62, 134, -118.5) * upright,
			v3(24, 20, 24),
			color.Ink,
			{ studs = "all" }
		)
		kit.gear(side * at(36, 178, -112.5) * upright * turn(9), 40, 11, orange, 12)
		kit.solid(side * at(36, 178, -116) * upright, v3(16, 16, 16), color.Ink, { studs = "all" })
		kit.solid(side * at(36, TOP, -130), v3(14, 74, 12), machine)

		-- Chimeneas.
		for index, spot in { { -196, -150, 196 }, { -148, 158, 150 } } do
			local width = 30 - index * 2
			local base = side * at(spot[1], TOP, spot[2])
			kit.solid(base, v3(width + 10, 14, width + 10), machine)
			kit.solid(base * at(0, 14, 0), v3(width, spot[3] - 14, width), plate)
			for level = 0.45, 0.95, 0.25 do
				kit.decor(base * at(0, spot[3] * level, 0), v3(width + 0.6, 12, width + 0.6), tint)
			end
			kit.socket(base * at(0, spot[3] + 5, 0), 10)
		end

		-- Pozo: tuberías, cajas y botín.
		kit.solid(side * at(-88, 34, 0), v3(12, 12, 180), teal)
		kit.solid(side * at(-88, 0, -40), v3(8, 34, 8), machine)
		kit.solid(side * at(-88, 0, 40), v3(8, 34, 8), machine)
		kit.solid(side * at(-70, 68, 84), v3(92, 10, 14), orange)
		kit.pickup(side * at(-96, 0, 74))
		kit.pickup(side * at(-88, 46, 0))
		kit.brick(side * at(-70, 0, 66), v3(16, 16, 16), orange)
		kit.brick(side * at(-104, 0, -72), v3(18, 10, 14), brass)

		-- Superficie.
		kit.cover(side * at(-146, TOP, 34) * turn(90), tint)
		kit.cover(side * at(-146, TOP, -34) * turn(90), teal)
		kit.wall(side * at(-150, TOP, -112), 6, 4, v3(6, 5, 3), function(column, row)
			return (column == 3 or column == 4) and row == 2 or row > 2 and column > 4
		end)
		kit.cover(side * at(-40, TOP, 128))
		kit.pickup(side * at(-168, TOP, 112))
		kit.pickup(side * at(20, TOP, -160))
	end)
	kit.horizon(kit.rgb(228, 216, 206))
	kit.sky(12, 480, 60, 320)
end
