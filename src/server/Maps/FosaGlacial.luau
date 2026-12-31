-- 04 · Fosa glacial. Meseta de nieve partida por una fosa de 140 studs.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local snow, ice = kit.rgb(236, 243, 252), kit.rgb(128, 204, 240)
	local deep, cliff = kit.rgb(92, 160, 212), kit.rgb(126, 138, 164)
	local TOP = 140
	local flip = kit.flip

	-- Cristal: prisma con punta a dos aguas. Boca abajo sirve de carámbano.
	local function crystal(frame, width, height, tint, options)
		local body = height * 0.78
		kit.solid(frame, v3(width, body, width), tint, options)
		for _, s in { 0, 180 } do
			local half = frame * at(0, body, 0) * turn(s) * at(0, 0, width / 4)
			kit.solid(
				half * turn(180),
				v3(width, height - body, width / 2),
				tint,
				{ class = "WedgePart" }
			)
		end
	end

	kit.liquid(
		v3(320, 1, 280),
		kit.rgb(30, 84, 128),
		{ damage = 20, alpha = 0.15, floor = kit.rgb(20, 44, 78) }
	)

	kit.group("Plateau")
	kit.ring(v3(480, 0, 380), v3(264, 0, 220), { { 78, cliff }, { 56, deep }, { 14, snow } })
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			kit.solid(at(x * 118, -8, z * 98), v3(30, 128, 26), deep)
			kit.solid(at(x * 120, 120, z * 100), v3(26, 12, 22), snow)
			-- Picos nevados en las esquinas.
			local peak = at(x * 200, TOP, z * 160) * turn(x * z * 14)
			kit.spire(peak, 62, 120, cliff, snow)
			kit.spire(at(x * 146, TOP, z * 172) * turn(24), 36, 70, cliff, snow)
			-- Cristales gigantes que salen del agua.
			crystal(at(x * 74, -8, z * 86) * turn(x * 24), 17, 186, ice, { alpha = 0.12 })
			crystal(at(x * 94, -8, z * 74) * turn(x * 50), 12, 120, ice, { alpha = 0.12 })
		end
	end

	kit.group("Center")
	kit.solid(at(0, -8, 0) * turn(45), v3(76, 30, 76), snow)
	kit.solid(at(0, -8, 0), v3(80, 58, 80), cliff)
	kit.solid(at(0, 50, 0), v3(80, 5, 80), snow)
	kit.solid(at(0, -8, 0), v3(64, 140, 64), cliff)
	kit.solid(at(0, 132, 0), v3(64, 8, 64), snow)
	for index = 0, 3 do
		local corner = at(0, -8, 0) * turn(index * 90) * at(30.5, 0, 30.5)
		kit.solid(corner, v3(9, 146, 9), color.Ink, { studs = "all" })
		kit.ramp(turn(index * 90) * at(0, TOP, -26.5), 16, 8, 12, color.Pale)
	end
	kit.disc(at(0, TOP, 0), 29, 4, color.Ink, 8)
	kit.disc(at(0, TOP + 4, 0), 24, 4, color.Ink, 8)
	kit.hill(at(0, TOP + 8, 0), 40)

	-- Anillo de pilares unido por vigas.
	kit.group("Ring")
	local points = {
		{ -106, -50 },
		{ -50, -92 },
		{ 50, -92 },
		{ 106, -50 },
		{ 106, 50 },
		{ 50, 92 },
		{ -50, 92 },
		{ -106, 50 },
	}
	for index, point in points do
		local following = points[index % #points + 1]
		local tall = index % 2 == 0 and 256 or 232
		local nextTall = index % 2 == 0 and 232 or 256
		kit.solid(at(point[1], -8, point[2]), v3(13, tall, 13), color.Ink, { studs = "all" })
		kit.socket(at(point[1], tall - 1, point[2]), 16)
		kit.beam(
			v3(point[1], tall - 2, point[2]),
			v3(following[1], nextTall - 2, following[2]),
			7,
			color.Ink
		)
		local middle = v3((point[1] + following[1]) / 2, 230, (point[2] + following[2]) / 2)
		crystal(at(middle) * flip, 6, 34 + index % 3 * 10, ice, { alpha = 0.1 })
	end

	kit.sides(function(side, team, tint)
		kit.group(team)
		kit.solid(side * at(-206, TOP, 0), v3(56, 12, 78), color.Ink)
		kit.solid(side * at(-206, TOP + 12, 0), v3(56, 2, 78), color.Pale)
		kit.solid(side * at(-232, TOP + 14, 0), v3(4, 20, 78), tint, { studs = "all" })
		kit.spawns(side * at(-216, TOP + 14, 0) * turn(-90), team)
		for _, z in { -37, 37 } do
			kit.solid(side * at(-206, TOP + 14, z), v3(48, 8, 4), tint, { studs = "all" })
			kit.flag(side * at(-184, TOP + 14, z), 26, tint)
		end
		kit.ramp(side * at(-166, TOP, 0) * turn(-90), 40, 14, 24, snow)

		-- Puente de hielo completo por el lado del equipo y partido por el otro.
		local tints = { ice, ice:Lerp(color.White, 0.25) }
		kit.bridge(
			(side * at(-132, TOP, 0)).Position,
			(side * at(-32, TOP, 0)).Position,
			20,
			4,
			{ tints = tints, thick = 5 }
		)
		kit.bridge((side * at(0, TOP, -110)).Position, (side * at(0, TOP, -32)).Position, 20, 4, {
			tints = tints,
			thick = 5,
			skip = { [2] = true },
		})

		-- Láminas de hielo rompibles y repisas en la pared de la fosa.
		for index, z in { -42, 42 } do
			kit.brick(side * at(-128, 40, z), v3(8, 92, 34), index == 1 and ice or tints[2])
		end
		kit.solid(side * at(-60, 62, -102), v3(44, 6, 18), snow)
		kit.pickup(side * at(-60, 68, -102))
		kit.solid(side * at(56, 98, -103), v3(30, 6, 16), snow)
		kit.pickup(side * at(0, 55, -36))
		for index, spot in { { -84, 28, 24 }, { -52, -62, 18 }, { -96, -34, 14 }, { -18, 78, 26 } } do
			local floe = side * at(spot[1], -4, spot[2]) * turn(index * 19)
			kit.solid(floe, v3(spot[3], 7, spot[3]), snow)
		end

		-- Superficie: ruinas, coberturas de nieve y arcos.
		kit.arch(side * at(-70, TOP, -146), 44, 46, 10, cliff)
		kit.solid(side * at(-70, TOP + 46, -146), v3(30, 4, 14), snow)
		kit.pickup(side * at(-156, TOP, -76))
		kit.cover(side * at(-154, TOP, 58) * turn(90), ice)
		kit.cover(side * at(-150, TOP, -44) * turn(90), ice)
		kit.cover(side * at(34, TOP, -138), ice)
		kit.wall(side * at(-40, TOP, 142), 6, 4, v3(6, 5, 4), function(column, row)
			return row > 5 - math.abs(column - 3)
		end, ice)
	end)
	kit.horizon(kit.rgb(222, 236, 250))
	kit.sky(10, 460, 40, 280)
end
