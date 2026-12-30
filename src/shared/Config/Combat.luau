-- Segundos, studs y puntos de salud. El servidor elige la definición equipada.
return {
	-- La primera es el arma básica de la partida. Fuera de ella se llevan todas, en
	-- este orden de ranuras. Las de los paquetes están en Config/Pickups.
	Loadout = {
		"Rocket",
		"Grenade",
		"Shotgun",
		"Broken",
		"Bazooka",
		"HandCannon",
		"Mine",
		"FloatMine",
		"Cluster",
		"Chiquita",
		"Sniper",
		"Molotov",
		"Napalm",
		"Gas",
		"Acid",
	},
	SwitchDelay = 0.25, -- Cambiar de arma no salta la recarga pendiente.
	MaxLaunch = 150, -- Studs/s. Tope al empujón de explosiones y retroceso.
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
		-- Cuatro misiles que salen en direcciones al azar.
		Broken = {
			Label = "Misil roto",
			Speed = 120,
			Range = 300,
			Count = 4,
			Scatter = 35, -- Grados desde el centro hasta el más desviado.
			FireInterval = 1.6,
			FriendlyFire = false,
			Zoom = 0,
			TargetZoom = 0,
			GravityScale = 0,
			Explosion = {
				Radius = 9,
				Damage = 45,
				MinFactor = 0.25,
				SelfFactor = 0.3,
				Push = 70,
				Crater = "Small",
			},
		},
		-- Lento y con caída, pero su explosión es la mayor del arsenal actual.
		Bazooka = {
			Label = "Bazuca",
			Speed = 105,
			Range = 400,
			FireInterval = 2.4,
			FriendlyFire = false,
			Zoom = 6,
			TargetZoom = 9,
			GravityScale = 0.18,
			Explosion = {
				Radius = 18,
				Damage = 95,
				MinFactor = 0.2,
				SelfFactor = 0.4,
				Push = 120,
				Crater = "Large",
			},
		},
		-- Una bala fuerte. El retroceso empuja al tirador: hacia abajo sirve para saltar.
		HandCannon = {
			Label = "Cañón de mano",
			Damage = 60,
			Falloff = { Near = 40, Far = 160, MinFactor = 0.4 },
			Range = 260,
			Recoil = 80, -- Studs/s.
			FireInterval = 1.3,
			FriendlyFire = false,
			Zoom = 6,
			TargetZoom = 9,
			GravityScale = 0,
			-- Provisional: la explosión incluida en Roblox, más aguda.
			Sound = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Speed = 1.6, Volume = 0.7 },
		},
		-- Se pega a la primera superficie y salta cuando un rival se acerca.
		Mine = {
			Label = "Mina",
			Speed = 75,
			Range = 300,
			FireInterval = 0.9,
			FriendlyFire = false,
			Zoom = 0,
			TargetZoom = 0,
			GravityScale = 0.7,
			Mine = {
				Arm = 0.8, -- Desde que se pega hasta que puede saltar.
				Trigger = 5.5, -- Hasta el centro del cuerpo, que va a unos 3 studs del suelo.
				Life = 60,
				Max = 3, -- Por jugador. La siguiente retira la más antigua.
			},
			Explosion = {
				Radius = 12,
				Damage = 85,
				MinFactor = 0.25,
				SelfFactor = 0.5,
				Push = 95,
				Crater = "Medium",
			},
		},
		-- Avanza un tramo corto y se queda flotando.
		FloatMine = {
			Label = "Mina flotante",
			Speed = 60,
			Range = 28, -- Distancia a la que se detiene.
			FireInterval = 0.9,
			FriendlyFire = false,
			Zoom = 0,
			TargetZoom = 0,
			GravityScale = 0,
			Mine = { Arm = 0.6, Trigger = 8, Life = 45, Max = 3, Float = true },
			Explosion = {
				Radius = 13,
				Damage = 85,
				MinFactor = 0.25,
				SelfFactor = 0.5,
				Push = 95,
				Crater = "Medium",
			},
		},
		-- Solo la explosión inicial rompe el mapa. Los trozos dañan a los jugadores.
		Cluster = {
			Label = "Racimo",
			Speed = 110,
			Range = 400,
			FireInterval = 1.8,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 3,
			GravityScale = 0.55,
			Fuse = 2.2,
			Bounce = 0.35,
			Friction = 0.6,
			RestSpeed = 9,
			Fragments = { Weapon = "ClusterShard", Count = 8 },
			Explosion = {
				Radius = 11,
				Damage = 55,
				MinFactor = 0.25,
				SelfFactor = 0.5,
				Push = 80,
				Crater = "Medium",
			},
		},
		ClusterShard = {
			Speed = 45, -- Se abren unos 17 studs.
			Range = 120,
			FriendlyFire = false,
			GravityScale = 0.6,
			Explosion = { Radius = 6, Damage = 24, MinFactor = 0.4, SelfFactor = 0.5, Push = 35 },
		},
		-- Al revés: abrirse no hace nada y cada banana daña mucho y rompe el mapa.
		Chiquita = {
			Label = "Bananas",
			Speed = 105,
			Range = 400,
			FireInterval = 2,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 3,
			GravityScale = 0.55,
			Fuse = 2,
			Bounce = 0.35,
			Friction = 0.6,
			RestSpeed = 9,
			Fragments = { Weapon = "Banana", Count = 5 },
			Explosion = { Radius = 4, Damage = 0, MinFactor = 0, SelfFactor = 0, Push = 0 },
		},
		Banana = {
			Speed = 52, -- Se abren unos 23 studs.
			Range = 200,
			FriendlyFire = false,
			GravityScale = 0.6,
			Explosion = {
				Radius = 12,
				Damage = 75,
				MinFactor = 0.25,
				SelfFactor = 0.5,
				Push = 95,
				Crater = "Medium",
			},
		},
		-- Mata de un tiro. A cambio, hay que apuntar un momento y el láser delata al tirador.
		Sniper = {
			Label = "Francotirador",
			Damage = 120,
			Range = 700,
			Steady = 0.5, -- Segundos apuntando antes de poder disparar. Soltar antes cancela.
			Laser = true,
			FireInterval = 3,
			FriendlyFire = false,
			Zoom = 45,
			TargetZoom = 45,
			GravityScale = 0,
			-- Provisional: la explosión incluida en Roblox, más aguda.
			Sound = { Id = "rbxasset://sounds/impact_explosion_03.mp3", Speed = 3, Volume = 0.8 },
		},
		-- Zone deja una zona que daña mientras dura. Damage es por segundo y dos zonas del
		-- mismo tipo no suman. Height se mide desde el suelo hasta el centro del cuerpo.
		Molotov = {
			Label = "Molotov",
			Speed = 95,
			Range = 400,
			FireInterval = 1.6,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 3,
			GravityScale = 0.55,
			Zone = {
				Kind = "Fire",
				Radius = 9,
				Height = 7,
				Life = 6,
				Damage = 20,
				SelfFactor = 0.5,
			},
			Explosion = { Radius = 5, Damage = 15, MinFactor = 0.5, SelfFactor = 0.5, Push = 0 },
		},
		-- Se abre al poco de lanzarlo y reparte llamas pequeñas.
		Napalm = {
			Label = "Napalm",
			Speed = 95,
			Range = 400,
			FireInterval = 2.2,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 3,
			GravityScale = 0.55,
			Fuse = 0.9,
			Bounce = 0.35,
			Friction = 0.6,
			RestSpeed = 9,
			Fragments = { Weapon = "NapalmDrop", Count = 8 },
			-- Las gotas caen alrededor: esta zona cubre el centro.
			Zone = {
				Kind = "Fire",
				Radius = 5,
				Height = 6,
				Life = 5,
				Damage = 20,
				SelfFactor = 0.5,
			},
			Explosion = { Radius = 4, Damage = 0, MinFactor = 0, SelfFactor = 0, Push = 0 },
		},
		NapalmDrop = {
			Speed = 42,
			Range = 200,
			FriendlyFire = false,
			GravityScale = 0.6,
			Zone = {
				Kind = "Fire",
				Radius = 5,
				Height = 6,
				Life = 5,
				Damage = 20,
				SelfFactor = 0.5,
			},
			Explosion = { Radius = 3, Damage = 6, MinFactor = 1, SelfFactor = 0.5, Push = 0 },
		},
		-- Nube que daña poco. El fuego y las explosiones la prenden.
		Gas = {
			Label = "Gas venenoso",
			Speed = 105,
			Range = 400,
			FireInterval = 2,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 3,
			GravityScale = 0.55,
			Fuse = 1.5,
			Bounce = 0.35,
			Friction = 0.6,
			RestSpeed = 9,
			Zone = {
				Kind = "Gas",
				Cloud = true, -- Esfera en el aire, no un charco.
				Radius = 13,
				Life = 8,
				Damage = 12,
				SelfFactor = 0.5,
				Ignites = "GasFire",
			},
			Explosion = { Radius = 4, Damage = 0, MinFactor = 0, SelfFactor = 0, Push = 0 },
		},
		GasFire = {
			Speed = 0,
			Range = 1,
			FriendlyFire = false,
			GravityScale = 0,
			Fuse = 0.12, -- Escalona las nubes que se prenden en cadena.
			Bounce = 0,
			Friction = 0,
			RestSpeed = 0,
			Explosion = { Radius = 15, Damage = 55, MinFactor = 0.4, SelfFactor = 0.5, Push = 75 },
		},
		-- Charco bajo: se evita saltando o trepando.
		Acid = {
			Label = "Ácido",
			Speed = 95,
			Range = 400,
			FireInterval = 1.8,
			FriendlyFire = false,
			Zoom = 3,
			TargetZoom = 3,
			GravityScale = 0.55,
			Zone = {
				Kind = "Acid",
				Radius = 9,
				Height = 4.5,
				Life = 6,
				Damage = 25,
				SelfFactor = 0.5,
			},
			Explosion = { Radius = 4, Damage = 10, MinFactor = 0.5, SelfFactor = 0.5, Push = 0 },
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
		Slots = {
			Enum.KeyCode.One,
			Enum.KeyCode.Two,
			Enum.KeyCode.Three,
			Enum.KeyCode.Four,
			Enum.KeyCode.Five,
			Enum.KeyCode.Six,
			Enum.KeyCode.Seven,
			Enum.KeyCode.Eight,
			Enum.KeyCode.Nine,
			Enum.KeyCode.Zero,
			Enum.KeyCode.Minus,
			Enum.KeyCode.T,
			Enum.KeyCode.F,
			Enum.KeyCode.G,
			Enum.KeyCode.H,
		},
	},
	Feedback = {
		TraceDuration = 0.085,
		HitDuration = 0.16,
		ArmHold = 0.18,
		ZoomResponse = 14,
		GuideWidth = 0.095,
	},
}
