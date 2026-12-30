-- Segundos, studs y puntos de salud. El servidor elige la definición equipada.
return {
	DefaultWeapon = "Rocket",
	AirAim = {
		Duration = 0.8,
		GravityScale = 0.15,
		Cooldown = 2, -- Desde la salida de la ventana, incluso si se interrumpe.
	},
	Weapons = {
		-- Misil visible: vuela recto y explota al primer contacto.
		Rocket = {
			Speed = 150,
			Range = 400,
			FireInterval = 1.2,
			FriendlyFire = false,
			Zoom = 6,
			TargetZoom = 9,
			GravityScale = 0,
			Explosion = {
				Radius = 11,
				Damage = 70, -- En el centro. Baja hasta MinFactor en el borde.
				MinFactor = 0.25,
				SelfFactor = 0.3, -- Permite saltar con los propios misiles.
				Push = 92,
				Crater = "Medium",
			},
		},
		Pulse = {
			Damage = 25,
			Range = 350,
			FireInterval = 0.24,
			FriendlyFire = false,
			Zoom = 6, -- Grados que se restan al campo visual.
			TargetZoom = 9, -- Enemigo visible o diana del greybox.
			GravityScale = 0, -- Trayectoria recta. Para un arco, definir también Speed en studs/s.
		},
	},
	Controls = {
		Fire = { Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR1 },
	},
	Feedback = {
		TraceDuration = 0.085,
		HitDuration = 0.16,
		ArmHold = 0.18,
		ZoomResponse = 14,
		GuideWidth = 0.095,
	},
}
