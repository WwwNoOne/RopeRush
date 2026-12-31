-- Sala de espera. Se construye con las mismas piezas que los mapas de ronda.
-- Etiquetas propias:
--   LobbySpawn   aparición neutral
--   Checkpoint   punto de control del parkour
--   Station      círculo de un puesto, atributo Station con su clave en Config.Lobby
--   RankingBoard panel de una tabla, atributo Stat
local RunService = game:GetService("RunService")
local Config = require(game.ReplicatedStorage.Shared.Config.Lobby)
local T, R = Config.Deck, Config.PlazaRadius
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

return function(kit)
	local at, v3, turn, color, rgb = kit.at, kit.v3, kit.turn, kit.color, kit.rgb
	local rock, grass, purple = rgb(118, 122, 142), rgb(92, 184, 78), rgb(130, 90, 180)

	-- Cilindro plano que solo se ve. `frame` es el centro de la base.
	local function plate(frame, radius, height, tint, options)
		options = options or {}
		options.ghost, options.studs = true, "none"
		local place = frame * at(0, height / 2, 0) * UPRIGHT
		local part = kit.box("Circle", place, v3(height, radius * 2, radius * 2), tint, options)
		part.Shape = Enum.PartType.Cylinder
		return part
	end

	-- Texto sobre la cara frontal (-Z) de una pieza.
	local function sign(part, text, tint)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 24
		gui.LightInfluence = 0
		local item = Instance.new("TextLabel")
		item.Size = UDim2.fromScale(1, 1)
		item.BackgroundTransparency = 1
		item.Text = text
		item.TextScaled = true
		item.Font = Enum.Font.FredokaOne
		item.TextColor3 = tint or color.White
		item.Parent = gui
		gui.Parent = part
	end

	-- Círculo luminoso en el suelo con aro del color del puesto.
	local function circle(frame, radius, tint, station)
		plate(frame, radius + 1, 0.3, color.Ink)
		local ring = plate(frame, radius, 0.45, tint, { glow = true, alpha = 0.25 })
		plate(frame, radius - 1.2, 0.6, color.Pale)
		if station then
			ring:AddTag("Station")
			ring:SetAttribute("Station", station)
		end
		return ring
	end

	------------------------------------------------------------------
	kit.group("Plaza")
	kit.disc(at(0, T - 6, 0), R, 6, color.Pale, 12)
	kit.disc(at(0, T - 12, 0), R + 4, 6, grass, 12)
	local bottom = T - 12
	for index, layer in { { 0.9, 14 }, { 0.68, 18 }, { 0.42, 22 }, { 0.2, 24 } } do
		bottom -= layer[2]
		local place = at(0, bottom, 0) * turn(index * 11)
		kit.disc(place, R * layer[1], layer[2] + 1, rock:Lerp(color.Ink, index * 0.12), 8)
	end
	for index = 0, 5 do
		kit.tree(at(0, T, 0) * turn(index * 60 + 30) * at(0, 0, -88), 14, 15)
	end
	for index = 0, 2 do
		local point = kit.box(
			"LobbySpawn",
			at((index - 1) * 14, T + 0.2, 70),
			v3(8, 0.4, 8),
			color.Cyan,
			{ class = "SpawnLocation", tag = "LobbySpawn" }
		)
		point.Neutral = true
		point.Duration = 0
	end

	------------------------------------------------------------------
	-- Entrada a la partida: la pieza etiquetada es cuadrada, como espera RoundService.
	kit.group("Play")
	local gate = at(0, T, 4)
	circle(gate, 12, rgb(120, 235, 130))
	kit.box("JoinPad", gate * at(0, 0.3, 0), v3(17, 0.6, 17), color.Green, {
		tag = "JoinPad",
		ghost = true,
		alpha = 1,
	})
	kit.arch(gate, 40, 32, 7, color.Ink)
	kit.crown(gate * at(0, 32, 0), 16)
	local plaque = gate * turn(180) * at(0, 23, -4)
	sign(kit.solid(plaque, v3(20, 7, 1.5), color.Green), "JUGAR")

	------------------------------------------------------------------
	-- Puestos. El mostrador mira hacia -Z de `frame`, con el círculo delante.
	local function stall(frame, station, tint, build)
		local info = Config.Stations[station]
		kit.group(station)
		kit.solid(frame, v3(34, 1, 20), color.Stone)
		kit.solid(frame * at(0, 1, -5), v3(28, 4, 4), tint)
		kit.solid(frame * at(0, 5, -5), v3(30, 1, 6), color.White)
		kit.solid(frame * at(0, 1, 8), v3(30, 17, 2), color.Ink)
		for _, x in { -15, 15 } do
			for _, z in { -8, 8 } do
				kit.solid(frame * at(x, 1, z), v3(2, 17, 2), color.Ink)
			end
		end
		-- Toldo de rayas inclinado hacia delante.
		for index = 0, 7 do
			local stripe = index % 2 == 0 and tint or color.White
			local place = frame * at(-15.75 + index * 4.5, 18, -1.5) * CFrame.Angles(-0.16, 0, 0)
			kit.solid(place, v3(4.5, 1.2, 24), stripe)
		end
		local board = kit.solid(frame * at(0, 21, -6), v3(26, 7, 1.5), color.Ink)
		sign(board, string.upper(info.Name))
		build(frame)
		circle(frame * at(0, 0, -22), 9, tint, station)
	end

	local function shelf(frame, width)
		kit.solid(frame, v3(width, 0.8, 4), color.Yellow)
	end

	stall(at(-72, T, 6) * turn(-90), "Weapons", color.Coral, function(frame)
		-- Misil grande de muestra sobre el mostrador y estantes con cajas.
		local rocket = frame * at(0, 8.4, -5) * turn(90)
		local body = kit.solid(rocket, v3(4, 4, 4), color.White, { studs = "none" })
		body.Shape = Enum.PartType.Cylinder
		body.Size = v3(12, 4, 4)
		body.CFrame = frame * at(0, 8.4, -5)
		local nose = kit.solid(rocket, v3(4, 4, 4), color.Coral, { studs = "none" })
		nose.Shape = Enum.PartType.Ball
		nose.CFrame = frame * at(6, 8.4, -5)
		for _, spin in { 0, 90 } do
			local fin = kit.solid(rocket, v3(3, 7, 0.6), color.Ink, { studs = "none" })
			fin.CFrame = frame * at(-5.4, 8.4, -5) * CFrame.Angles(math.rad(spin + 45), 0, 0)
		end
		shelf(frame * at(0, 9, 5), 26)
		for index = -1, 1 do
			kit.solid(frame * at(index * 8, 9.8, 5), v3(4, 3, 3), color.Red, { studs = "all" })
		end
	end)

	stall(at(72, T, 6) * turn(90), "Shop", color.Yellow, function(frame)
		-- Cofre abierto de muestra y monedas en el estante.
		kit.solid(frame * at(0, 6, -5), v3(8, 3.4, 4.4), color.Yellow, { studs = "all" })
		kit.solid(
			frame * at(0, 9.2, -3.4) * CFrame.Angles(0.7, 0, 0),
			v3(8, 1.6, 4.4),
			color.Yellow
		)
		kit.solid(frame * at(0, 7.4, -7.3), v3(1.6, 1.6, 0.4), color.Ink, { studs = "none" })
		shelf(frame * at(0, 9, 5), 26)
		for index = -2, 2 do
			local coin = kit.solid(frame, v3(3, 3, 3), color.Yellow, { studs = "none" })
			coin.Shape = Enum.PartType.Cylinder
			coin.Size = v3(0.6, 3.4, 3.4)
			coin.CFrame = frame * at(index * 5, 11.6, 5) * turn(90)
		end
	end)

	if RunService:IsStudio() then
		-- Acceso al mapa de pruebas. Solo existe en Studio.
		kit.group("Practice")
		local practice = at(-48, T, 58)
		circle(practice, 6, rgb(255, 130, 45), "Practice")
		kit.label(practice * at(0, 9, 0), "PRUEBAS (STUDIO)", 2)
	end

	------------------------------------------------------------------
	-- Tablas: marco del modelo gratuito 5352156968 («Time Played Leaderboard», de RenanMSV)
	-- a 2,3 veces su tamaño y sin sus scripts. Las medidas son las del original.
	kit.group("Boards")
	local navy, metal, S = rgb(27, 42, 53), rgb(99, 95, 98), 2.3
	local function ranking(frame, info)
		local function piece(x, y, z, size, tint, options)
			options = options or { studs = "none" }
			options.tag = "Permanent"
			options.studs = "none"
			return kit.box("Board", frame * at(x * S, y * S, z * S), size * S, tint, options)
		end
		piece(0, 0.25, 0, v3(17, 0.5, 3), navy)
		local strip = piece(0, 0.9, -0.55, v3(15.7, 1.9, 0.5), navy)
		strip.CFrame *= CFrame.Angles(math.rad(45), 0, 0)
		sign(strip, `Se actualiza cada {Config.BoardRefresh} segundos`, rgb(188, 188, 188))
		sign(piece(0, 11.75, 0.15, v3(17, 1.5, 1.7), navy), info.Title)
		piece(0, 10.95, 0.1, v3(15.7, 0.1, 0.6), color.White, { glow = true, alpha = 0.2 })
		for _, x in { -8.1, 8.1 } do
			for index, part in
				{ { 1.8, 2.7 }, { 3.9, 1.5 }, { 6, 2.7 }, { 7.95, 1.2 }, { 10, 2.9 } }
			do
				local wide = index % 2 == 1
				local size = v3(part[2], wide and 0.4 or 0.3, wide and 0.4 or 0.3)
				local pole = piece(x, part[1], 0, size, wide and navy or metal)
				pole.Shape = Enum.PartType.Cylinder
				pole.CFrame *= UPRIGHT
			end
		end
		local panel = piece(0, 6.2, 0, v3(15.7, 9.4, 0.3), navy)
		panel.Name = "RankingBoard"
		panel:AddTag("RankingBoard")
		panel:SetAttribute("Stat", info.Stat)
	end
	for index, info in Config.Boards do
		-- En arco al norte de la plaza, mirando a la aparición.
		local place = at(0, T, 20) * turn((2 - index) * 42) * at(0, 0, -92)
		ranking(place * turn(180), info)
	end

	------------------------------------------------------------------
	-- Parkour en espiral alrededor de la isla. `polar` gira desde la aparición (+Z) hacia el
	-- este; la pieza mira en el sentido de la marcha.
	kit.group("Parkour")
	local function polar(degrees, radius, height)
		local a = math.rad(degrees)
		local ahead = CFrame.lookAt(Vector3.zero, v3(math.cos(a), 0, -math.sin(a)))
		return at(math.sin(a) * radius, height, math.cos(a) * radius) * ahead
	end
	local function slab(frame, size, tint)
		local part = kit.solid(frame * at(0, -size.Y, 0), size, tint)
		part:SetAttribute("NoGrapple", true) -- Aquí se salta: el gancho es del tramo 3.
		return part
	end
	local function checkpoint(frame, width, text)
		kit.solid(frame * at(0, -4, 0), v3(width, 4, width), color.Stone)
		local pad = kit.solid(frame, v3(width - 6, 0.4, width - 6), color.Green)
		pad:AddTag("Checkpoint")
		for _, x in { -1, 1 } do
			kit.flag(frame * at(x * (width / 2 - 1), 0, width / 2 - 1), 12, color.Green)
		end
		kit.label(frame * at(0, 13, 0), text, 2.4)
	end

	local start = polar(38, R - 16, T)
	kit.solid(start * at(0, 0, 0), v3(18, 0.4, 14), purple)
	kit.label(start * at(0, 12, 0), "PARKOUR", 4)
	-- 1. Saltos.
	local tints = { color.Red, color.Yellow, color.Cyan, purple }
	for index = 1, 7 do
		local frame = polar(38 + index * 10.4, 112 + math.min(index, 3) * 3, T + index * 3)
		slab(frame, v3(11, 3, 11), tints[index % #tints + 1])
	end
	checkpoint(polar(123, 122, T + 24), 24, "1 · TREPA")
	-- 2. Paredes: se salta a la cara y se trepa hasta arriba.
	for index = 1, 3 do
		local top = T + 24 + index * 20
		slab(
			polar(123 + index * 13, 122, top),
			v3(14, 34, 12),
			index % 2 == 0 and color.Ink or purple
		)
	end
	checkpoint(polar(177, 122, T + 86), 24, "2 · GANCHO")
	-- 3. Balanceo entre anclajes colgados de postes exteriores.
	for index = 0, 2 do
		local anchor = polar(196 + index * 23, 122, T + 134)
		local out = polar(196 + index * 23, 150, T + 40)
		kit.solid(out, v3(7, 100, 7), color.Ink, { studs = "all" })
		kit.beam((out * at(0, 97, 0)).Position, (anchor * at(0, 3, 0)).Position, 5, color.Ink)
		kit.socket(anchor, 9)
	end
	checkpoint(polar(266, 122, T + 92), 32, "3 · LA CIMA")
	-- 4. Torre final: trepar o recoger cable, y planear hasta la plaza.
	local peak = polar(292, 122, T + 24)
	kit.tower(peak, 24, 136, { tint = purple:Lerp(color.White, 0.25) })
	local summit = peak * at(0, 136, 0)
	kit.crown(summit * at(0, 0.6, 7), 12)
	local goal = kit.solid(summit, v3(12, 0.7, 10), color.Yellow)
	goal:AddTag("Checkpoint")
	kit.label(summit * at(0, 16, 0), "¡META! Planea hasta la plaza", 3)

	kit.horizon(rgb(204, 228, 250))
	kit.sky(10, 330, -30, 40)
	kit.sky(8, 420, 110, 260)
end
