-- Distancias en studs. El corte se encaja en una cuadrícula alineada con cada pieza.
return {
	Tag = "Destructible",
	Grid = 2,
	-- Cada cráter es la unión de estas cajas: una esfera escalonada.
	-- Las mitades de sus lados son impares para que las caras caigan en la cuadrícula.
	Craters = {
		Small = {
			Reach = 7.5,
			Boxes = {
				Vector3.new(10, 6, 6),
				Vector3.new(6, 10, 6),
				Vector3.new(6, 6, 10),
			},
			Simple = Vector3.new(6, 6, 6),
		},
		Large = {
			Reach = 11,
			Boxes = {
				Vector3.new(18, 6, 6),
				Vector3.new(6, 18, 6),
				Vector3.new(6, 6, 18),
				Vector3.new(14, 10, 10),
				Vector3.new(10, 14, 10),
				Vector3.new(10, 10, 14),
				Vector3.new(14, 14, 2),
				Vector3.new(14, 2, 14),
				Vector3.new(2, 14, 14),
			},
			Simple = Vector3.new(14, 14, 14),
		},
		Medium = {
			Reach = 9, -- Radio de búsqueda; cubre la esquina más lejana ya encajada.
			Boxes = {
				Vector3.new(14, 6, 6),
				Vector3.new(6, 14, 6),
				Vector3.new(6, 6, 14),
				Vector3.new(10, 10, 6),
				Vector3.new(10, 6, 10),
				Vector3.new(6, 10, 10),
			},
			Simple = Vector3.new(10, 10, 10), -- Para piezas que ya acumulan demasiado detalle.
		},
	},
	MaxTriangles = 1200,
	MinVolume = 16, -- Los restos sueltos más pequeños se eliminan.
	Scorch = Color3.fromRGB(38, 32, 30),
	ScorchAmount = 0.4,
	Debris = {
		Max = 120, -- Tope de escombros locales a la vez.
		PerExplosion = 20,
		Gravity = 150,
	},
}
