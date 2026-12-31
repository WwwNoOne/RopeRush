-- Mapas de las rondas. `Id` es el nombre del módulo en src/server/Maps.
-- `Light` cambia el ambiente solo para quien está dentro del mapa.
local rgb = Color3.fromRGB
return {
	Origin = Vector3.new(0, 1500, 4000), -- Lejos de la sala de espera, para que no se vean.
	Reach = 1100, -- Distancia al origen a la que se aplica el ambiente del mapa.
	HazardTick = 0.25, -- Segundos entre daños de los líquidos.
	List = {
		{
			Id = "TorresAcido",
			Name = "Torres de ácido",
			Light = {
				Ambient = rgb(84, 100, 78),
				Color = rgb(206, 232, 196),
				Decay = rgb(120, 170, 96),
				Density = 0.26,
				ClockTime = 13.6,
			},
		},
		{
			Id = "CraterMagma",
			Name = "Cráter de magma",
			Light = {
				Ambient = rgb(112, 82, 78),
				Color = rgb(255, 214, 184),
				Decay = rgb(214, 112, 74),
				Density = 0.3,
				ClockTime = 16.6,
			},
		},
		{
			Id = "ArchipielagoCeleste",
			Name = "Archipiélago celeste",
			Light = {
				Ambient = rgb(96, 102, 118),
				Color = rgb(214, 234, 255),
				Decay = rgb(136, 186, 236),
				Density = 0.22,
				ClockTime = 13,
			},
		},
		{
			Id = "FosaGlacial",
			Name = "Fosa glacial",
			Light = {
				Ambient = rgb(92, 104, 128),
				Color = rgb(218, 238, 255),
				Decay = rgb(150, 196, 236),
				Density = 0.3,
				ClockTime = 10.4,
			},
		},
		{
			Id = "AstilleroGruas",
			Name = "Astillero de grúas",
			Light = {
				Ambient = rgb(92, 98, 108),
				Color = rgb(214, 236, 246),
				Decay = rgb(120, 190, 214),
				Density = 0.28,
				ClockTime = 14.6,
			},
		},
		{
			Id = "TemploJungla",
			Name = "Templo de la jungla",
			Light = {
				Ambient = rgb(88, 100, 82),
				Color = rgb(222, 240, 206),
				Decay = rgb(126, 176, 120),
				Density = 0.3,
				ClockTime = 9.8,
			},
		},
		{
			Id = "FabricaEngranajes",
			Name = "Fábrica de engranajes",
			Light = {
				Ambient = rgb(104, 98, 96),
				Color = rgb(248, 228, 204),
				Decay = rgb(204, 156, 116),
				Density = 0.27,
				ClockTime = 15.8,
			},
		},
		{
			Id = "BastionesGemelos",
			Name = "Bastiones gemelos",
			Light = {
				Ambient = rgb(94, 96, 110),
				Color = rgb(226, 234, 250),
				Decay = rgb(150, 176, 220),
				Density = 0.24,
				ClockTime = 14,
			},
		},
	},
}
