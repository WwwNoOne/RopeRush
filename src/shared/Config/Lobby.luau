-- Sala de espera: posición, puestos y tablas de clasificación.
return {
	Origin = Vector3.new(0, 1500, -4000), -- Lejos del greybox y de los mapas de ronda.
	Deck = 60, -- Altura de la plaza sobre el origen.
	PlazaRadius = 100,
	Reach = 420, -- Distancia al centro que cuenta como sala.
	FallDepth = 26, -- Por debajo de la plaza se vuelve al último punto de control.
	-- Al entrar en el círculo, el jugador recibe el atributo `Station` con esta clave.
	Stations = {
		Weapons = { Name = "Armas" },
		Shop = { Name = "Tienda" },
		Practice = { Name = "Zona de pruebas" },
	},
	-- La clave es también el nombre del almacén de datos.
	Boards = {
		{ Stat = "Wins", Title = "MÁS VICTORIAS" },
		{ Stat = "Kills", Title = "MÁS ELIMINACIONES" },
		{ Stat = "Points", Title = "MÁS PUNTOS EN ZONA" },
	},
	BoardRows = 10,
	BoardRefresh = 60, -- Segundos entre guardar y volver a leer las tablas.
}
