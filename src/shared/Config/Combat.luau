-- Segundos, studs y puntos de salud. El servidor elige la definición equipada.
return {
	DefaultWeapon = "Pulse",
	AirAim = {
		Duration = 0.8,
		GravityScale = 0.15,
		Cooldown = 2, -- Desde la salida de la ventana, incluso si se interrumpe.
	},
	Weapons = {
		Pulse = {
			Damage = 25,
			Range = 350,
			FireInterval = 0.24,
			FriendlyFire = false,
		},
	},
	Controls = {
		Aim = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL2 },
		Fire = { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR1 },
	},
	Feedback = {
		TraceDuration = 0.085,
		HitDuration = 0.16,
		ArmHold = 0.18,
	},
}
