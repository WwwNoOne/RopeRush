-- 06 · Templo de la jungla. Zigurat de 125 studs en un pantano rodeado de árboles gigantes.
return function(kit)
	local at, v3, turn, color = kit.at, kit.v3, kit.turn, kit.color
	local stone, moss = kit.rgb(150, 156, 160), kit.rgb(116, 146, 84)
	local grass, dirt, sand = kit.rgb(84, 168, 74), kit.rgb(126, 82, 54), kit.rgb(226, 192, 126)
	local wood = { kit.rgb(148, 92, 54), kit.rgb(128, 78, 46) }
	local BANK = 72

	kit.liquid(
		v3(360, 1, 300),
		kit.rgb(22, 104, 92),
		{ depth = 3, alpha = 0.25, floor = kit.rgb(26, 70, 58) }
	)
	kit.group("Banks")
	kit.ring(
		v3(520, 0, 420),
		v3(340, 0, 276),
		{ { 44, dirt }, { 30, kit.rgb(142, 96, 62) }, { 6, grass } }
	)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			kit.solid(at(x * 150, -8, z * 116), v3(46, 62, 48), dirt)
			kit.solid(at(x * 150, 54, z * 116), v3(46, 5, 48), grass)
			kit.solid(at(x * 118, -8, z * 128), v3(26, 38, 24), dirt)
			kit.solid(at(x * 118, 30, z * 128), v3(26, 4, 24), grass)
		end
	end

	kit.group("Temple")
	local tiers = { { 172, 25 }, { 144, 50 }, { 116, 75 }, { 88, 100 }, { 60, 125 } }
	for index, tier in tiers do
		local width, top = tier[1], tier[2]
		kit.solid(at(0, -4, 0), v3(width, top + 4, width), index % 2 == 0 and stone or color.Stone)
		for quarter = 0, 3 do
			local side = turn(quarter * 90)
			local shift = (index * 37 + quarter * 23) % 50 - 25
			kit.decor(side * at(shift, top - 13, 0), v3(12, 6, width + 0.4), moss)
			kit.solid(side * at(width / 2 - 4, top, width / 2 - 4), v3(8, 7, 8), color.Stone)
		end
	end
	for quarter = 0, 1 do
		-- Escalinata continua desde el pantano hasta la cima.
		local side = turn(quarter * 180)
		kit.ramp(side * at(0, 0, -84), 18, 125, 108, color.Pale)
		for _, x in { -11.5, 11.5 } do
			kit.ramp(side * at(x, 3, -84), 5, 125, 108, color.Stone)
		end
	end
	kit.hill(at(0, 125, 0), 42)

	kit.sides(function(side, team, tint)
		kit.group(team)
		-- Templo del equipo en tres alturas.
		local home = side * at(-212, BANK, 0)
		kit.solid(home, v3(84, 26, 116), color.Stone)
		kit.solid(home * at(-12, 26, 0), v3(56, 24, 84), stone)
		kit.solid(home * at(-24, 50, 0), v3(32, 54, 48), color.Stone)
		kit.solid(home * at(-24, 104, 0), v3(22, 40, 34), stone)
		kit.solid(home * at(-24, 144, 0), v3(12, 26, 18), tint)
		kit.socket(home * at(-24, 175, 0), 10)
		for _, z in { -56, 56 } do
			kit.solid(home * at(0, 26, z), v3(84, 6, 4), tint, { studs = "all" })
			kit.solid(home * at(-12, 50, z * 0.71), v3(56, 6, 4), tint, { studs = "all" })
			kit.solid(home * at(-24, 98, z * 0.4), v3(34, 7, 5), tint, { studs = "all" })
			kit.ramp(home * at(24, 26, z * 0.5) * turn(-90), 16, 24, 16, color.Pale)
			kit.decor(home * at(z * 0.3, 8, 0), v3(16, 7, 116.4), moss)
		end
		kit.spawns(home * at(4, 50, 0) * turn(-90), team)
		-- A un lado: la salida al puente queda despejada.
		kit.cover(home * at(34, 26, 24) * turn(-90), sand)

		-- Puentes de tablones hacia la cuarta terraza.
		kit.bridge(
			(side * at(-170, BANK + 26, 0)).Position,
			(side * at(-43, 100, 0)).Position,
			14,
			9,
			{ tints = wood, gap = 1.6, thick = 2 }
		)
		for _, z in { -7.6, 7.6 } do
			kit.beam(
				(side * at(-170, BANK + 32, z)).Position,
				(side * at(-44, 106, z)).Position,
				1,
				wood[1]
			)
		end

		-- Monolitos con anclaje dorado, a alturas opuestas.
		for _, spot in { { -112, -84, 232 }, { -108, 88, 158 } } do
			local base = side * at(spot[1], -4, spot[2])
			kit.solid(base, v3(36, 24, 36), stone)
			kit.solid(base * at(0, 24, 0), v3(27, 30, 27), color.Stone)
			kit.solid(base * at(0, 54, 0), v3(18, spot[3] - 54, 18), stone)
			kit.decor(base * at(0, spot[3] * 0.6, 0), v3(18.4, 22, 18.4), moss)
			kit.socket(base * at(0, spot[3] + 8, 0), 17)
			kit.socket(base * at(0, spot[3] * 0.62, 0), 21)
		end
		kit.beam(
			(side * at(-112, 222, -84)).Position,
			(side * at(108, 150, -88)).Position,
			2,
			wood[1]
		)
		kit.pickup(side * at(-138, 59, -112))

		-- Ruina de arenisca con un arco enorme.
		local ruin = side * at(0, BANK, -172)
		kit.solid(ruin, v3(96, 22, 56), sand)
		kit.arch(ruin * at(0, 22, -12), 62, 96, 13, sand)
		kit.crown(ruin * at(0, 118, -12), 16)
		kit.wall(ruin * at(-30, 22, 24), 5, 4, v3(6, 5, 3), function(column, row)
			return row > 6 - column
		end, sand:Lerp(color.White, 0.2))
		kit.brick(ruin * at(30, 22, 22), v3(18, 7, 3), sand:Lerp(color.White, 0.2))
		kit.pickup(ruin * at(0, 22, 10))
		kit.bridge(
			(side * at(24, BANK + 22, -145)).Position,
			(side * at(24, 75, -57)).Position,
			12,
			6,
			{ tints = wood, gap = 1.6, thick = 2, skip = { [4] = true } }
		)

		-- Árboles gigantes: sus copas son plataformas.
		kit.tree(side * at(-228, BANK, -150), 152, 86)
		kit.tree(side * at(-160, BANK, -178), 96, 62)
		kit.tree(side * at(-226, BANK, 150), 104, 70)
		kit.tree(side * at(-148, BANK, 176), 176, 80)
		kit.tree(side * at(-80, BANK, 172), 72, 48)
		kit.tree(side * at(-150, 59, 118), 58, 42)
		for index, spot in
			{ { -140, -34 }, { -128, 36 }, { -60, -112 }, { 48, -116 }, { -100, 122 } }
		do
			local pad = 12 + index % 3 * 4
			kit.solid(
				side * at(spot[1], -0.4, spot[2]) * turn(index * 31),
				v3(pad, 1.4, pad),
				kit.rgb(88, 200, 74)
			)
		end
	end)
	kit.horizon(kit.rgb(214, 234, 210))
	kit.sky(10, 520, 150, 330)
end
