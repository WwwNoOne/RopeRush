-- 03 · Archipiélago celeste. Islas a alturas muy distintas sobre el vacío.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local grass, dirt, rock = kit.rgb(92, 184, 78), kit.rgb(168, 110, 66), kit.rgb(140, 146, 164)
	local wood = kit.rgb(214, 160, 100)

	-- `frame` es el centro de la hierba. Por debajo cuelga una raíz de roca escalonada.
	local function island(frame, width, depth, root)
		local shapes = {
			{ v3(width, 0, depth * 0.72), 0 },
			{ v3(width * 0.7, 0, depth), -0.25 },
			{ v3(width * 0.86, 0, depth * 0.87), -0.5 },
		}
		for _, shape in shapes do
			local size = shape[1]
			kit.solid(frame * at(0, shape[2] - 4, 0), v3(size.X, 4, size.Z), grass)
			local under = v3(size.X - 3, 12, size.Z - 3)
			kit.solid(frame * at(0, shape[2] - 16, 0), under, dirt)
		end
		local top = -16
		for index, share in { 0.24, 0.26, 0.24, 0.26 } do
			local height = root * share
			local scale = 0.86 - index * 0.18
			local shift = (index % 2 == 0 and 1 or -1) * width * 0.05
			local place = frame * at(shift, top - height, -shift) * turn(index * 9)
			kit.solid(
				place,
				v3(width * scale, height + 1, depth * scale),
				rock:Lerp(color.Ink, index * 0.1)
			)
			top -= height
		end
	end

	-- Pórtico de vigas con anclajes, a lo largo de X.
	local function gantry(frame, span, height)
		for _, x in { -1, 1 } do
			kit.solid(
				frame * at(x * span / 2, 0, 0),
				v3(7, height, 7),
				color.Ink,
				{ studs = "all" }
			)
			kit.socket(frame * at(x * span / 2, height + 4, 0), 10)
		end
		kit.solid(frame * at(0, height, 0), v3(span - 10, 6, 6), color.Ink, { studs = "all" })
	end

	-- Monolito flotante: se puede enganchar, trepar y rodear.
	local function monolith(frame, width, height)
		kit.solid(frame, v3(width, height, width), rock)
		kit.solid(frame * at(0, height, 0), v3(width, 3, width), grass)
		kit.solid(
			frame * at(0, -height * 0.25, 0) * turn(30),
			v3(width * 0.6, height * 0.25, width * 0.6),
			rock
		)
		kit.socket(frame * at(0, height + 6, 0), 7)
	end

	kit.group("Center")
	island(at(0, 130, 0), 112, 112, 170)
	kit.solid(at(0, 130, 0), v3(74, 5, 74), color.Pale)
	kit.solid(at(0, 135, 0), v3(62, 5, 62), color.Pale)
	kit.hill(at(0, 140, 0), 38)
	for index = 0, 3 do
		local quarter = at(0, 130, 0) * turn(index * 90)
		kit.ramp(quarter * at(0, 0, -41), 16, 10, 20, color.Stone)
		local foot = quarter * at(27, 10, 27)
		kit.solid(foot, v3(6, 56, 6), color.Ink, { studs = "all" })
		kit.socket(foot * at(0, 59, 0), 8)
		kit.beam((foot * at(0, 60, 0)).Position, v3(0, 226, 0), 5, color.Ink)
		kit.tree(quarter * at(44, 0, -34), 12, 12)
	end
	kit.socket(at(0, 228, 0), 14)
	kit.crown(at(0, 235, 0), 22)

	kit.sides(function(side, team, tint)
		kit.group(team)
		local base = side * at(-190, 104, 0)
		island(base, 104, 124, 130)
		kit.solid(base * at(4, 0, 0), v3(58, 0.5, 58), color.Pale)
		kit.house(base * at(-28, 0, -40) * turn(90), tint)
		kit.house(base * at(-28, 0, 40) * turn(90), tint)
		kit.house(base * at(-28, 17, -40) * turn(90), tint)
		kit.spawns(base * at(-18, 0.4, 0) * turn(-90), team)
		kit.flag(base * at(-46, 0, 0), 34, tint)
		gantry(base * at(40, 0, 0) * turn(90), 64, 78)
		kit.cover(base * at(30, 0, 24) * turn(-90), tint)
		kit.cover(base * at(30, 0, -24) * turn(-90), tint)

		-- Puente roto en medio y escalones flotantes hacia la isla alta.
		kit.bridge(
			(side * at(-139, 104, 0)).Position,
			(side * at(-55, 130, 0)).Position,
			16,
			9,
			-- El hueco se cruza de un salto normal (14 studs).
			{ skip = { [5] = true } }
		)
		for index = 1, 7 do
			local step = side * at(index % 2 * 6 - 3, 130 + index * 6.5 - 3, -56 - index * 7.2)
			kit.brick(step, v3(16, 3, 7))
		end
		local high = side * at(0, 182, -140)
		island(high, 74, 58, 120)
		gantry(high * at(0, 0, 16), 46, 58)
		kit.pickup(high * at(0, 0, -10))

		-- Isla hundida y mirador altísimo a cada lado.
		local low = side * at(-104, 56, -118)
		island(low, 52, 52, 76)
		kit.house(low, wood)
		kit.pickup(low)
		kit.bridge(
			(side * at(-160, 104, -56)).Position,
			(side * at(-124, 56, -108)).Position,
			12,
			5,
			{ skip = { [4] = true } }
		)
		local peak = side * at(-96, 232, 112)
		island(peak, 44, 44, 108)
		kit.pickup(peak)
		kit.tree(peak * at(-13, 0, 11), 18, 20)

		monolith(side * at(-98, 116, -48), 13, 92)
		monolith(side * at(-104, 70, 58), 13, 110)
		monolith(side * at(-58, 150, -96), 11, 96)
		monolith(side * at(-46, 54, 92), 15, 84)
	end)
	kit.horizon(kit.rgb(204, 228, 250))
	kit.sky(14, 300, -40, 60)
	kit.sky(10, 430, 90, 300)
end
