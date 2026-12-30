-- Tiempos en segundos. Punto de partida del GDD, por validar jugando.
return {
	MinPlayers = 2,
	StudioMinPlayers = 1, -- Permite probar la ronda en solitario.
	Countdown = 10,
	Duration = 240,
	Results = 8,
	RespawnTime = 4,
	-- La clave coincide con el atributo Team de los puntos TeamSpawn del mapa.
	Order = { "Blue", "Red" },
	Teams = {
		Blue = { Name = "Azul", Color = Color3.fromRGB(40, 180, 200) },
		Red = { Name = "Rojo", Color = Color3.fromRGB(235, 90, 95) },
	},
}
