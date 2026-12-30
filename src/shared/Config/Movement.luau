-- Distancias en studs, velocidades en studs/s y tiempos en segundos.
return {
	RunSpeed = 26,
	FlightGravity = 144, -- Al subir. También fija la altura del impulso en pared.
	FallGravity = 230, -- Al bajar. La gravedad normal del lugar es 196.
	FallSpeed = 150,
	LaunchGravity = 92, -- Tras soltar el gancho, solo mientras sube deprisa.
	LaunchRise = 32,
	Glide = { RiseGravity = 92, Gravity = 54, FallSpeed = 19 }, -- Solo con el botón de planear.
	Hook = {
		-- El tirón al enganchar se recarga con el tiempo: repetir clics no suma impulso.
		BurstRecharge = 0.9,
		EarnTime = 0.35, -- Sujeción necesaria para el impulso completo al soltar.
		TautTime = 0.2, -- El cable tarda esto en recoger con toda su fuerza.
		LiftGravity = 92, -- Limita el tirón vertical a la altura del ancla.
		ReleaseRise = 95, -- Tope de velocidad vertical al soltar el cable.
		ReelSpeed = 82, -- Recoger cable manteniendo el salto.
		ReelGravity = 30,
		ReelDamping = 1.6, -- Apaga el vaivén para subir recto hacia el ancla.
		HangLength = 8, -- Bajo un techo deja al jugador colgado.
		HangResponse = 9,
		CatchRange = 14, -- Cerca del ancla se agarra a su pared.
		SteepRange = 40, -- Con el ancla casi encima, el tirón es vertical.
	},
	Wall = {
		Reach = 2.8,
		HookReach = 5, -- Al recoger cable hacia esa misma pared.
		MaxNormalY = 0.12,
		MinInput = 0.42,
		ApproachDot = 0.68, -- Acepta diagonales deliberadas.
		ClimbInput = 0.5,
		SideInput = 0.35,
		DropInput = -0.42,
		AirDelay = 0.1, -- Separa el salto desde el suelo del salto de pared.
		MaxRetreat = 5,
		MaxSideSpeed = 38,
		HookGrace = 0.12,
		RegrabDelay = 0.3, -- Solo para la cara que se acaba de soltar.
		CoyoteTime = 0.25, -- Margen para saltar justo después de soltarse.
		ClimbSpeed = 22,
		SideSpeed = 18,
		LeapSpeed = 58, -- Salto hacia arriba sin separarse de la pared.
		LeapDelay = 0.35,
		MaxRise = 70,
		RiseDrag = 120,
		ImpactRise = 0.5, -- Parte del choque frontal que se convierte en subida.
		KickUp = 62,
		KickOut = 42,
		KickSide = 30,
		DropOut = 9,
		DropDown = 6,
		SideCarry = 0.7,
		MaxCarry = 22,
		CarryDuration = 0.55,
	},
	Mantle = {
		ReachAbove = 2.35,
		ReachBelow = 2.1,
		Depth = 1.65,
		LipInset = 0.12,
		Duration = 0.22,
		LiftFraction = 0.58,
		Clearance = 0.18,
		BodyWidth = 2.1,
		BodyDepth = 1.6,
		Headroom = 2.55,
		MinTopNormal = 0.95,
	},
}
