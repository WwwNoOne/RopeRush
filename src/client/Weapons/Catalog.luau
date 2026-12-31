-- Las recetas se consultan al equipar o disparar. El índice 1 siempre es el cuerpo.
local Kit = require(script.Parent.Kit)
local Rocket = require(script.Parent.Rocket)
local L = require(script.Parent.Launchers)
local F = require(script.Parent.Firearms)
local E = require(script.Parent.Explosives)
local C = require(script.Parent.Chemicals)
local P = Kit.paint
local Catalog = {}

-- Escala, altura del eje sobre el puño y posición de salida en el eje X.
Catalog.held = {
	Rocket = {
		scale = 0.82,
		height = 0.91,
		muzzle = 1.71,
		parts = { "Rocket", "RocketTip" },
		feed = 1.1,
	},
	Bazooka = {
		scale = 0.99,
		height = 0.99,
		muzzle = 1.68,
		parts = { "Bazooka", "BazookaTip" },
		feed = 0.98,
	},
	Broken = {
		scale = 0.85,
		height = 0.92,
		muzzle = 1.68,
		parts = { "Broken", "BrokenTip" },
		feed = 0.82,
	},
	Seeker = {
		scale = 0.87,
		height = 0.89,
		muzzle = 1.68,
		parts = { "Seeker", "SeekerTip", "Dish" },
		feed = 0.84,
	},
	MiniRockets = {
		scale = 0.79,
		height = 0.83,
		muzzle = 1.72,
		parts = { "MiniRockets", "MiniTip" },
		feed = 0.48,
	},
	BounceRockets = {
		scale = 0.8,
		height = 0.75,
		muzzle = 1.92,
		parts = {
			"BounceRockets",
			"BounceTip",
		},
	},
	Shotgun = { scale = 0.85, height = 0.64, muzzle = 2.94, parts = { "Shotgun", "Pump" } },
	HandCannon = { scale = 0.78, height = 0.63, muzzle = 2.29, parts = { "HandCannon", "Drum" } },
	Sniper = { scale = 0.79, height = 0.58, muzzle = 4.07, parts = { "Sniper", "Bolt" } },
	Uzi = { scale = 0.73, height = 0.64, muzzle = 2.1, parts = { "Uzi" } },
	Gatling = { scale = 0.83, height = 0.89, muzzle = 3.47, parts = { "Gatling", "Rotor" } },
	Flamethrower = {
		scale = 0.83,
		height = 0.61,
		muzzle = 3.52,
		parts = { "Flamethrower", "Pilot" },
	},
}

local recipes = {
	MiniTip = L.DoubleTip,
	BounceTip = function(g)
		L.DoubleTip(g, true)
	end,
	BazookaFlight = function(g)
		L.flight(g, P.coral, 3.6, 0.51, P.gold)
	end,
	BrokenFlight = function(g)
		L.flight(g, P.red, 1.9, 0.241, P.gold)
	end,
	SeekerFlight = function(g)
		L.flight(g, P.violet, 2, 0.27, P.mint)
	end,
	BounceFlight = function(g)
		L.flight(g, P.white, 1.4, 0.177, P.coral)
	end,
	MiniFlight = function(g)
		L.flight(g, P.gold, 1.4, 0.15, P.mint)
	end,
}
Catalog.flying = {
	Rocket = "RocketTip",
	Bazooka = "BazookaFlight",
	Broken = "BrokenFlight",
	Seeker = "SeekerFlight",
	MiniRockets = "MiniFlight",
	BounceRockets = "BounceFlight",
	ClusterShard = "ClusterShard",
	NapalmDrop = "NapalmDrop",
	Banana = "Banana",
}

-- Los objetos arrojados comparten la misma geometría en la mano y en el mapa.
for id, scale in
	{
		Grenade = 0.85,
		Cluster = 0.91,
		Chiquita = 0.96,
		Dynamite = 0.82,
		Mine = 0.85,
		FloatMine = 0.74,
		Molotov = 0.92,
		Napalm = 0.94,
		Gas = 0.86,
		Acid = 0.86,
	}
do
	Catalog.held[id] =
		{ scale = scale, height = 0.18, muzzle = 0.31, parts = { id }, thrown = true }
	Catalog.flying[id] = id
end

function Catalog.build(key)
	if key == "Rocket" then
		return Rocket.launcher()
	end
	if key == "RocketTip" then
		return Rocket.missile()
	end
	local build = assert(recipes[key] or F[key] or E[key] or C[key] or L[key], key)
	local g = Kit.new()
	if not g then
		return nil
	end
	build(g)
	return g.mesh:finish(key)
end

return Catalog
