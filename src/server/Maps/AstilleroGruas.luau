-- 05 · Astillero de grúas. Muelles altos, grúas de 250 studs y contenedores colgados.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local concrete, wet = kit.rgb(178, 184, 200), kit.rgb(120, 134, 160)
	local paint = {
		kit.rgb(214, 74, 66),
		kit.rgb(240, 138, 44),
		kit.rgb(120, 182, 52),
		kit.rgb(44, 128, 200),
	}
	local QUAY = 66
	local BOX = v3(30, 13, 13)

	local next = 0
	local function container(frame)
		next += 1
		kit.brick(frame, BOX, paint[next % #paint + 1])
	end
	local function stack(frame, levels)
		for level = 0, levels - 1 do
			container(frame * at(level % 2 * 3, level * 13, 0) * turn(level % 3 * 3))
		end
	end

	kit.liquid(
		v3(1700, 1, 1700),
		kit.rgb(36, 160, 196),
		{ depth = 3, alpha = 0.3, floor = kit.rgb(28, 120, 160) }
	)

	kit.group("Center")
	for index, tier in { { 124, 52 }, { 88, 76 }, { 52, 100 } } do
		local width, top = tier[1], tier[2]
		kit.solid(at(0, -4, 0), v3(width, top + 4, width), index % 2 == 1 and concrete or wet)
		for quarter = 0, 3 do
			local side = turn(quarter * 90)
			if index < 3 then
				kit.ramp(side * at(0, top, -(width / 2 - 9)), 16, 24, 18, color.Yellow)
			end
			local corner = side * at(width / 2 - 2.5, -4, width / 2 - 2.5)
			kit.solid(corner, v3(6, top + 5, 6), color.Ink, { studs = "all" })
		end
	end
	kit.hill(at(0, 100, 0), 42)

	-- Grúa con la pluma hacia -Z. `drop` es lo que cuelga el contenedor.
	local function crane(frame, drop)
		local legs = 128
		for _, x in { -14, 14 } do
			for _, z in { -13, 13 } do
				kit.solid(frame * at(x, 0, z), v3(14, 7, 14), color.Yellow, { studs = "all" })
				kit.solid(frame * at(x, 7, z), v3(7, legs, 7), color.Ink, { studs = "all" })
			end
			kit.solid(frame * at(x, 46, 0), v3(6, 6, 22), color.Ink)
			kit.solid(frame * at(x, 92, 0), v3(6, 6, 22), color.Ink)
			-- Pluma doble y mástil.
			kit.solid(
				frame * at(x * 0.55, legs + 7, -32),
				v3(6, 8, 178),
				color.Ink,
				{ studs = "all" }
			)
			kit.solid(
				frame * at(x * 0.55, legs + 15, 0),
				v3(6, 52, 7),
				color.Ink,
				{ studs = "all" }
			)
			kit.socket(frame * at(x * 0.55, legs + 70, 0), 9)
			kit.beam(
				(frame * at(x * 0.55, legs + 66, 0)).Position,
				(frame * at(x * 0.55, legs + 15, -86)).Position,
				2.4,
				color.Ink
			)
			kit.beam(
				(frame * at(x * 0.55, legs + 66, 0)).Position,
				(frame * at(x * 0.55, legs + 15, 50)).Position,
				2.4,
				color.Ink
			)
		end
		kit.solid(frame * at(0, 52, 13), v3(22, 6, 6), color.Yellow)
		kit.solid(frame * at(0, legs - 6, 52), v3(26, 26, 22), color.Yellow, { studs = "all" })
		for _, z in { -46, -86, -118 } do
			kit.socket(frame * at(0, legs + 11, z), 10)
		end
		-- Contenedor colgado: plataforma, cobertura y ancla que se puede romper.
		local hook = frame * at(0, legs + 6, -86)
		kit.beam(hook.Position, (hook * at(0, -drop, 0)).Position, 1.6, color.Dark)
		container(hook * at(0, -drop - 13, 0))
	end

	kit.sides(function(side, team, tint)
		kit.group(team)
		-- Muelle del equipo con dos brazos hacia el centro.
		kit.solid(side * at(-196, -4, 0), v3(92, QUAY + 4, 330), concrete)
		for _, z in { -108, 108 } do
			kit.solid(side * at(-118, -4, z), v3(64, QUAY + 4, 78), concrete)
			for _, x in { -148, -90 } do
				kit.solid(
					side * at(x, -4, z + (z > 0 and -39 or 39)),
					v3(9, QUAY + 8, 5),
					color.Dark
				)
			end
		end
		crane(side * at(-118, QUAY, -108) * turn(-128), 62)
		crane(side * at(-118, QUAY, 108) * turn(-52), 34)

		-- Puente de piedra sobre arcos.
		kit.bridge(
			(side * at(-150, QUAY, 0)).Position,
			(side * at(-43, 76, 0)).Position,
			26,
			1,
			{ solid = true, tint = concrete, thick = 6 }
		)
		for _, x in { -128, -96 } do
			kit.solid(side * at(x, -4, 0), v3(10, QUAY + 1, 20), wet)
			kit.solid(side * at(x, 46, 0), v3(20, 10, 18), wet)
		end
		stack(side * at(-112, 69.5, 7) * turn(6), 1)

		-- Nave del equipo y zona de aparición.
		kit.solid(side * at(-224, QUAY, 0), v3(34, 16, 66), tint)
		kit.solid(side * at(-238, QUAY + 16, 0), v3(6, 24, 66), tint, { studs = "all" })
		kit.spawns(side * at(-224, QUAY + 16, 0) * turn(-90), team)
		kit.ramp(side * at(-196, QUAY, 0) * turn(-90), 24, 16, 22, color.Yellow)
		for _, z in { -36, 36 } do
			kit.flag(side * at(-206, QUAY, z), 40, tint)
			kit.house(side * at(-222, QUAY, z * 1.75) * turn(90), tint)
		end

		-- Torres de contenedores.
		stack(side * at(-172, QUAY, -58) * turn(90), 3)
		stack(side * at(-172, QUAY, 60) * turn(80), 5)
		stack(side * at(-196, QUAY, -112), 6)
		stack(side * at(-196, QUAY, -128), 2)
		stack(side * at(-104, QUAY, 138) * turn(8), 4)
		stack(side * at(-46, 52, -46) * turn(45), 1)
		kit.pickup(side * at(-168, QUAY, 124))
		kit.pickup(side * at(-168, QUAY, -24))

		-- Faro altísimo en la esquina.
		local light = side * at(-214, QUAY, 142)
		for index, tier in { { 32, 50 }, { 26, 60 }, { 20, 60 } } do
			local width, height = tier[1], tier[2]
			kit.solid(light, v3(width, height, width), index == 2 and tint or color.White)
			light *= at(0, height, 0)
		end
		kit.solid(light, v3(26, 3, 26), color.Ink)
		kit.solid(light * at(0, 3, 0), v3(12, 14, 12), kit.rgb(255, 232, 140), { glow = true })
		kit.solid(light * at(0, 17, 0), v3(18, 6, 18), color.Ink)
		kit.socket(light * at(0, 27, 0), 9)

		-- Carguero al norte o al sur, con puente de mando y chimenea.
		local ship = side * at(0, -4, -150)
		kit.solid(ship, v3(150, 16, 46), kit.rgb(172, 58, 52))
		kit.solid(ship * at(0, 16, 0), v3(158, 26, 50), color.Ink)
		kit.solid(ship * at(0, 42, 0), v3(158, 2, 50), color.Pale)
		for _, s in { -1, 1 } do
			local bow = ship * at(-79, 14, s * 12.5) * turn(90) * at(0, 0, -13)
			kit.solid(bow, v3(25, 38 + s, 26), color.Ink, { class = "WedgePart" })
		end
		kit.solid(ship * at(56, 44, 0), v3(30, 52, 40), color.White)
		kit.solid(ship * at(54, 96, 0), v3(38, 14, 48), color.Pale)
		kit.solid(ship * at(60, 110, 0), v3(15, 46, 15), tint)
		kit.solid(ship * at(60, 156, 0), v3(17, 8, 17), color.Dark)
		kit.socket(ship * at(43, 114.5, 0), 9)
		stack(ship * at(-34, 44, -12), 3)
		stack(ship * at(-34, 44, 6), 1)
		stack(ship * at(6, 44, 10), 4)
		kit.pickup(ship * at(-62, 44, 0))
	end)
	kit.sky(12, 520, 130, 330)
end
