-- Paquetes de armas. Tiempos en segundos. Punto de partida del GDD, por validar jugando.
return {
	First = 6, -- Desde el inicio de la ronda.
	Interval = { 12, 20 },
	MaxActive = 3,
	Radius = 6, -- Distancia a la que se recoge.
	Height = 3.2, -- Altura del paquete sobre su plataforma.
	-- Arma -> munición. El contenido se sortea al abrirlo.
	Contents = {
		Grenade = 3,
		Shotgun = 6,
		Broken = 3,
		Bazooka = 2,
		HandCannon = 6,
		Mine = 3,
		FloatMine = 3,
		Cluster = 2,
		Chiquita = 1,
		Sniper = 3,
		Molotov = 3,
		Napalm = 2,
		Gas = 2,
		Acid = 3,
		Uzi = 60,
		Gatling = 90,
		Flamethrower = 50,
		MiniRockets = 8,
		Seeker = 3,
		BounceRockets = 6,
		Dynamite = 3,
	},
}
