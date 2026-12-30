require(script.SwingCourse)()
require(script.Weapons.WeaponService)()
require(game.ReplicatedStorage.Shared.Simulation).Start()
-- Después de la simulación, que crea la carpeta de proyectiles.
require(script.Weapons.ExplosionService)()
