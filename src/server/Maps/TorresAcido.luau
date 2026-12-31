-- 01 · Torres de ácido. Torres de alturas muy distintas dentro de una cuba amurallada.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local wall, moss = kit.rgb(150, 154, 170), kit.rgb(168, 240, 60)

	kit.liquid(v3(440, 1, 330), kit.rgb(110, 225, 40), {
		damage = 45,
		glow = true,
		alpha = 0.2,
		floor = kit.rgb(52, 120, 40),
	})
	for index = 0, 13 do
		local x, z = (index * 67) % 380 - 190, (index * 113) % 270 - 135
		local s = 5 + index % 4 * 2
		kit.decor(
			at(x, -s * 0.4, z) * turn(index * 23),
			v3(s, s, s),
			moss,
			{ glow = true, alpha = 0.15 }
		)
	end

	kit.group("Walls")
	for _, s in { -1, 1 } do
		kit.solid(at(0, -8, s * 165), v3(450, 146, 10), wall)
		kit.solid(at(s * 225, -8, 0), v3(10, 146, 340), wall)
		for _, x in { -225, -112, 0, 112, 225 } do
			local corner = math.abs(x) == 225
			local height = corner and 200 or 158
			kit.solid(at(x, -8, s * 165), v3(16, height + 8, 16), color.Ink, { studs = "all" })
			if corner then
				kit.socket(at(x, height + 5, s * 165), 10)
			end
		end
	end

	kit.group("Center")
	kit.tower(at(0, -8, 0), 70, 128)
	kit.hill(at(0, 120, 0), 40)
	kit.arch(at(0, 120, 0) * turn(90), 58, 66, 9, color.Ink)
	kit.crown(at(0, 186, 0) * turn(90), 24)
	for index = 0, 3 do
		kit.brick(at(0, 120, 0) * turn(index * 90 + 45) * at(0, 0, -34), v3(14, 5, 3))
	end

	kit.sides(function(side, team, tint)
		kit.group(team)
		-- Base sobre un bloque macizo, unida a su torre por un paso que no se rompe.
		kit.solid(side * at(-184, -8, 0), v3(62, 126, 96), wall)
		kit.solid(side * at(-184, 118, 0), v3(62, 4, 96), color.Pale)
		kit.solid(side * at(-213, 122, 0), v3(4, 16, 96), tint, { studs = "all" })
		for _, z in { -46, 46 } do
			kit.solid(side * at(-196, 122, z), v3(34, 9, 4), tint, { studs = "all" })
			kit.brick(side * at(-156, 122, z * 0.68), v3(4, 8, 24), tint)
			kit.flag(side * at(-209, 138, z), 26, tint)
		end
		kit.spawns(side * at(-200, 122, 0) * turn(-90), team)
		kit.bridge(
			(side * at(-153, 122, 0)).Position,
			(side * at(-110, 114, 0)).Position,
			16,
			1,
			{ solid = true, tint = color.Pale }
		)
		kit.tower(side * at(-92, -8, 0), 36, 122)
		kit.bridge((side * at(-74, 114, 0)).Position, (side * at(-35, 120, 0)).Position, 16, 2)

		-- Esquinas: una torre altísima y otra hundida cerca del ácido.
		kit.tower(side * at(-96, -8, -108), 32, 218)
		kit.pickup(side * at(-96, 210, -108))
		kit.bridge((side * at(-94, 114, -18)).Position, (side * at(-94, 114, -92)).Position, 14, 3)
		for _, x in { -100.5, -87.5 } do
			kit.brick(side * at(x, 114, -46), v3(2, 5, 22))
		end
		kit.tower(side * at(-96, -8, 108), 32, 70)
		kit.pickup(side * at(-96, 62, 108))
		kit.bridge(
			(side * at(-94, 114, 18)).Position,
			(side * at(-95, 62, 92)).Position,
			14,
			4,
			{ skip = { [3] = true } }
		)

		-- Torre norte o sur, más alta que la colina.
		kit.tower(side * at(0, -8, -118), 38, 168)
		kit.pickup(side * at(0, 160, -118))
		kit.bridge((side * at(0, 120, -35)).Position, (side * at(0, 120, -99)).Position, 16, 3)

		-- Agujas finas para balancearse por encima de todo.
		kit.pole(side * at(-52, -8, -66), 9, 250, { 170 })
		kit.pole(side * at(-50, -8, 70), 9, 206, { 120 })
		kit.pole(side * at(-146, -8, 74), 9, 226, { 150 })
		kit.beam(
			(side * at(-52, 228, -66)).Position,
			(side * at(-96, 200, -98)).Position,
			4,
			color.Ink
		)
	end)
	kit.horizon(kit.rgb(206, 232, 214))
	kit.sky(12, 420, -30, 220)
end
