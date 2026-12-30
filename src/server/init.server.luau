-- Lo primero: RoundService decide cuándo y dónde aparece cada jugador.
game:GetService("Players").CharacterAutoLoads = false
require(script.SwingCourse)()
require(script.Weapons.WeaponService)()
require(game.ReplicatedStorage.Shared.Simulation).Start()
-- Después de la simulación, que crea la carpeta de proyectiles.
require(script.Weapons.ExplosionService)()
require(script.Round.RoundService)()
