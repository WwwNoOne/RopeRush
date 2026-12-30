-- Segundos, studs y puntos de salud. El servidor elige la definición equipada.
return {
	-- La primera es el arma básica de la partida. Fuera de ella se llevan todas, en
	-- este orden de ranuras. Las de los paquetes están en Config/Pickups.
	Loadout = { "Rocket", "Grenade", "Shotgun" },
	SwitchDelay = 0.25, -- Cambiar de arma no salta la recarga pendiente.
	AirAim = {
		Duration = 0.8,
		GravityScale = 0.15,
		Cooldown = 2, -- Desde la salida de la ventana, incluso si se interrumpe.
	},
	Weapons = {
		-- Misil visible: vuela recto y explota al primer contacto.
		Rocket = {
			Label = "Misil",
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
		-- Rebota en el escenario y explota al acabar la mecha.
		Grenade = {
			Label = "Granada",
			Speed = 115,
			Range = 400,
			FireInterval = 1.4,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 3,
			GravityScale = 0.55,
			Fuse = 3,
			Bounce = 0.42, -- Velocidad que conserva contra la superficie.
			Friction = 0.68, -- Velocidad lateral que conserva en cada contacto.
			RestSpeed = 9, -- Por debajo deja de rebotar.
			Explosion = {
				Radius = 12,
				Damage = 75,
				MinFactor = 0.25,
				SelfFactor = 0.5,
				Push = 80,
				Crater = "Medium",
			},
		},
		-- Impacto instantáneo. Mata casi de un tiro pegado al rival y apenas araña de lejos.
		Shotgun = {
			Label = "Escopeta",
			Pellets = 9,
			Spread = 5, -- Grados desde el centro hasta el perdigón más abierto.
			Damage = 10, -- Por perdigón, hasta Falloff.Near.
			Falloff = { Near = 14, Far = 60, MinFactor = 0.25 },
			Range = 90,
			FireInterval = 1,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 5,
			GravityScale = 0,
			-- Provisional: la explosión incluida en Roblox, más aguda.
			Sound = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Speed = 2.3, Volume = 0.5 },
		},
		Pulse = {
			Label = "Pulso",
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
		NextWeapon = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 },
		Slots = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four },
	},
	Feedback = {
		TraceDuration = 0.085,
		HitDuration = 0.16,
		ArmHold = 0.18,
		ZoomResponse = 14,
		GuideWidth = 0.095,
	},
}
