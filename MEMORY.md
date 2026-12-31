# Memoria del proyecto

Contexto vigente para retomar el trabajo. El historial está en `BITACORA.md`.

**Última actualización:** 31/12/2026

## Dónde estamos

Fases 1 (movimiento) y 2 (destrucción y combate) con base jugable. Fase 3 (primera partida) empezada.

| Sistema | Estado | Dónde |
| --- | --- | --- |
| Gancho, planeo y paredes | Escalada libre, impulsos, bordes y recogida de cable probados en Studio con teclado. Falta validar la sensación con el usuario, táctil y mando | `src/shared/Simulation/PlayerMovement.luau`, `WallGrip.luau`, `WallSurface.luau`, `src/shared/Config/Movement.luau`, `src/shared/Grapple` |
| Animación de vuelo | Implementada por Codex | `src/shared/Simulation/FlightAnimation.luau`, `src/shared/FlightPoses.luau` |
| Efectos de armas | Todo el arsenal con el estilo dibujado de la Molotov: 20 explosiones, fuego, ácido, gas, estelas, fogonazos, trazas, impactos y lanzallamas. Probado en Studio con un jugador. Falta el visto bueno del usuario | `src/shared/Config/Effects.luau`, `src/client/Effects/{CelArt,CelBurst,CelZone,Explosion,EffectPool,BurstProfiles,ProjectileTrails,Contact,Shot,Zones}.luau` |
| Armas | Veintidós: `Rocket`, `Grenade`, `Shotgun`, `Broken`, `Bazooka`, `HandCannon`, `Mine`, `FloatMine`, `Cluster`, `Chiquita`, `Sniper`, `Molotov`, `Napalm`, `Gas`, `Acid`, `Uzi`, `Gatling`, `Flamethrower`, `MiniRockets`, `Seeker`, `BounceRockets` y `Dynamite`, con cambio de arma, zoom y guía. Probadas en Studio en PC. `Pulse` queda en la configuración | `src/shared/Simulation/Combat.luau`, `Projectiles.luau`, `src/shared/Config/Combat.luau`, `src/shared/WeaponPath.luau`, `WeaponModel.luau`, `src/server/Weapons`, `src/client/Effects`, `src/client/UI/WeaponBar.luau` |
| Modelos y animaciones | Misil aprobado. Las 22 armas de `Loadout` tienen modelo, poses R15 y gestos de disparo o lanzamiento. De 1 a 3 mallas por arma, entre 384 y 2.044 triángulos. Equipado y disparo de las 22 en Studio. Visibilidad remota y cambio de detalle comprobados con dos clientes | `src/client/Weapons`, `src/client/Effects/Launcher.luau`, `src/shared/Config/WeaponPoses.luau`, `src/shared/Simulation/LauncherPose.luau` |
| Sonido | Más de 50 sonidos de la toolbox conectados y probados en Studio con un jugador. El usuario los escuchó, eligió los de muerte, reaparición, victoria, inicio, puntos de colina y eliminación y tres pistas de música, y dio por buenos los demás | `src/shared/Config/Sounds.luau`, `src/client/Audio/{Mixer,Characters,Projectiles,World,Music,Panel}.luau` |
| Sala de espera | Isla con parkour, tres tablas de clasificación que guardan datos y puestos de armas y tienda con círculo. Probada en Studio; falta el visto bueno del usuario | `src/server/Lobby`, `src/shared/Config/Lobby.luau`, `src/client/Effects/Stations.luau` |
| Interfaz y menús | Inventario con tres armas de inicio y las demás con candado, tienda en obras, marcador y vida líquidos y tarjetas con el modelo del arma. Probado en Studio con ratón y con un móvil simulado. Falta el visto bueno del usuario, mando y móvil real | `src/client/UI`, `src/server/Lobby/Inventory.luau`, `src/shared/Config/Inventory.luau` |
| Mapa de pruebas | Listo. Se entra desde el círculo naranja de la sala, solo en Studio | `scripts/build-greybox.luau` → `maps/Greybox.rbxm` → `Workspace.Greybox` |
| Mapas de ronda | Ocho, con rotación, ambiente y líquidos que dañan. Recorridos en Studio con un jugador. De momento, al usuario le parecen bien. Faltan varios jugadores y móvil | `src/server/Maps`, `src/server/Round/Arena.luau`, `src/shared/Config/Maps.luau`, `src/client/Effects/Ambience.luau` |
| Subida de assets | Script listo y clave con permiso `asset` de lectura y escritura. Ninguna subida real hecha | `scripts/upload-asset.sh` |
| Destrucción | Corte recto y reinicio del mapa, probados en Studio con un jugador | `src/server/Destruction/Destruction.luau`, `src/shared/Config/Destruction.luau` |
| Equipos y ronda | Ciclo completo, reparto, entrada tardía, abandono y daño entre equipos probados en Studio con hasta cuatro clientes locales | `src/server/Round/RoundService.luau`, `src/shared/Config/Round.luau`, `src/client/UI/RoundHud.luau`, `src/client/Effects/TeamOutline.luau` |
| Colina y puntuación | Control, disputa y meta probados con dos clientes locales. Falta validar los valores jugando | `src/server/Round/Hill.luau`, `src/client/Effects/Hill.luau` |
| Paquetes de armas | Aparición, sorteo, munición y pérdida al morir probados con dos clientes locales | `src/server/Round/Pickups.luau`, `src/shared/Config/Pickups.luau`, `src/shared/Arsenal.luau`, `src/client/Effects/Pickup.luau` |

## Controles actuales

| Acción | Teclado y ratón | Mando |
| --- | --- | --- |
| Gancho (mantener) | E o clic derecho | R2 |
| Recoger cable y subir al ancla | Mantener Espacio con el gancho | Mantener A con el gancho |
| Impulsarse desde una pared (con o sin agarre) | Espacio sin avanzar hacia ella | A |
| Saltar hacia arriba por la pared | Avanzar + Espacio | Stick + A |
| Moverse de lado por la pared | A / D | Stick lateral |
| Planear | Mantener Espacio en vuelo | Mantener A en vuelo |
| Agarrarse, trepar y superar un borde | Moverse hacia la pared | Stick hacia la pared |
| Pausar la escalada o soltarse | Dejar de avanzar o retroceder | Centrar el stick o alejarlo de la pared |
| Preparar el tiro y soltar para disparar. Las automáticas disparan al mantener | Clic izquierdo | R1 |
| Cambiar de arma | 1 a 9, 0, -, T, F, G, H, Z, X, C, V, B, N, M o Q (siguiente) | L1 (siguiente) |
| Liberar el cursor | Alt | — |

En táctil se mantiene **Disparar** y se suelta para tirar. Un toque dispara rápido. Las ranuras de arma son botones. L2 queda libre.
El joystick táctil controla el agarre y la escalada. Usar el salto nativo para impulsarse desde la pared. Mantener el mismo salto de salida no activa el planeo.

## Datos útiles

- Place `74659026007805`, universo `10797116446`. `AuthorityMode` está en `Server`.
- El usuario configuró el autoguardado del place en la nube de Roblox.
- Git: el trabajo está en la rama `desarrollo`, subida a GitHub (`origin/desarrollo`). El repositorio es público.
- Rojo: `localhost:34872`. Si cambias `default.project.json`, reinicia `rojo serve`.
- Alcance del gancho: 195 studs. Carrera: 26 studs/s. Un salto normal cubre unos 14 studs.
- Escalada sin límite a 22 studs/s, lateral a 18, salto vertical a 58. Borde en 0,22 s. La cara soltada se bloquea 0,3 s. Recogida de cable a 82 studs/s.
- **Atributos:** máximo 1024 bytes por instancia (nombre + 6 + valor); al pasarse, el motor corta el paso de simulación. Movimiento en la raíz, pared y pose en `Humanoid`, arma en el modelo del personaje. No añadir estado nuevo a la raíz sin medir: Roblox ya usa unos 400 bytes.
- El impulso del gancho se gana con el tiempo: tirón completo cada 0,9 s (o tras suelo o pared) e impulso al soltar tras 0,35 s sujeto. Repetir clics no debe ser mejor que balancearse.
- Gravedad en vuelo: 144 al subir y 230 al bajar. Solo el botón de planear da caída suave (19 studs/s).
- `Rocket`: 150 studs/s, alcance 400, recarga 1,2 s, radio 11, 70 de daño en el centro, 30 % a uno mismo, empuje 92. El cráter mide 14 studs.
- `Weapons/Catalog` define geometría, escala y salida visual de las armas y sus proyectiles. `MeshCache` construye los moldes locales bajo demanda, uno a la vez. `Geometry` libera cada `EditableMesh` al convertirla en contenido fijo. Las piezas simples del servidor quedan de respaldo durante la carga, a distancia o si faltan memoria o permisos. No se han subido assets.
- `Grenade`: 115 studs/s, mecha de 3 s, recarga 1,4 s, radio 12, 75 de daño en el centro, 50 % a uno mismo. Ranuras en `Loadout`; añadir un arma requiere su entrada en `Weapons`, en `MODELS` de `WeaponService` y, si vuela, en `models` de `Projectiles`.
- `Shotgun`: instantánea, 9 perdigones de 10 de daño, dispersión de 5°, alcance 90, recarga 1 s. No rompe el escenario.
- Destrucción: el motor resuelve más o menos un corte por fotograma. Usar piezas destruibles grandes, una por pared. En Studio, `ServerStorage.ResetMap:Fire()` reconstruye el mapa.
- `Broken`: 4 misiles en un cono de 35°, radio 9, 45 de daño cada uno. `Bazooka`: radio 18, 95 de daño, recarga 2,4 s. `HandCannon`: 60 de daño, retroceso 80. `Mine`: radio 12, 85 de daño, máximo 3 por jugador.
- `Cluster`: 55 de daño y ocho trozos de 24 sin cráter. `Chiquita`: seis bananas de 75 con cráter y radio 16. `FloatMine`: se detiene a 28 studs. `Sniper`: 120 de daño, apuntar 0,5 s, recarga 3 s.
- Trozos con `Fragments`; el arma del trozo va en `Weapons` y en `models` de `Projectiles`, pero no en `Loadout`.
- Zonas de daño: `Zone` en el arma y `src/server/Weapons/Zones.luau`. `Kind` elige el aspecto en `Effects/Zones.luau`. `Molotov` 20 por segundo, `Acid` 25, `Gas` 12 en radio 18 (llamarada de radio 20) y `Napalm` 20 en nueve fuegos. `Ignites` indica qué explota al prenderse el gas.
- `Auto` dispara al mantener el botón: `Uzi`, `Gatling` (gira 0,7 s con `Steady`), `Flamethrower` y `MiniRockets`. `Spread` sin `Pellets` desvía cada bala al azar.
- `Homing` persigue: el servidor publica `Aim` y ambos lados giran. `Bounces` hace rebotar un cohete antes de explotar.
- `MaxLaunch` limita a 150 studs/s los empujones. Usar `Projectiles.shove` para cualquier empujón nuevo.
- `Pulse`: 25 de daño, alcance 350, un disparo cada 0,24 s, sin fuego amigo.
- Pulse usa una guía recta. El zoom reduce el campo visual 6° y llega a 9° sobre enemigos o dianas `WeaponTarget`. El cálculo compartido admite arcos con `GravityScale` y `Speed`. La resolución sigue siendo instantánea.
- Pulsar disparo en vuelo activa la ventana aérea de 0,8 s al 15 % de gravedad. Enfriamiento de 2 s desde que termina.
- Ronda: se entra pisando `JoinPad`. En Studio basta un jugador. Para adelantar una prueba, cambiar `EndsAt` de `ReplicatedStorage.RoundState` en el servidor.
- En la partida se lleva el arma equipada, sin límite, y una de paquete. En la sala, solo la equipada. En la zona de pruebas, todo `Loadout` (atributo `WeaponAll`). Para que un arma salga en paquetes, añadirla a `Contents` en `Config/Pickups.luau`.
- Colina: un punto por segundo de control sin rivales, meta de 100. `RoundState.Hill` indica quién la tiene.
- Prueba con varios jugadores desde Edit con `StudioTestService:ExecuteMultiplayerTestAsync(2, {})` dentro de `task.spawn`. Esta versión requiere el segundo argumento. Servidor y clientes aparecen en `list_roblox_studios` sin nombre, pero responden a `execute_luau`. `AddPlayers` añade más y `EndTest` lo cierra todo. Ambos se llaman desde el servidor. Con cuatro clientes la memoria del equipo queda justa.
- Sonido: para cambiar uno, editar `Config/Sounds.luau`. Un arma nueva necesita su entrada en `Weapons` de ese archivo. Los emisores usan el grupo `Vaiven`, que solo oye el oyente de `Mixer`. En Studio, Alt y el botón **Sonidos** abren el panel de escucha. `Stack` baja las repeticiones muy seguidas. La música de la partida está en `Music`, con un volumen por pista y uno general.
- Tras editar, confirmar en Edit que Rojo ya sincronizó antes de pulsar Play: la partida puede arrancar con el código anterior.
- `require` desde `execute_luau` crea otra copia de los módulos del cliente: para medir el sonido real, observar `SoundService.Mixer`.
- `CharacterAutoLoads` está desactivado por código: solo `RoundService` crea personajes.
- Mapas de ronda: cada uno es un módulo de `src/server/Maps` que usa `Kit`. El servidor lo construye en `Config.Origin` al empezar la cuenta atrás. Uno nuevo necesita su módulo y su entrada en `List` de `Config/Maps.luau`. En cada mapa, y = 0 es el líquido y `kit.sides` repite la mitad azul para el rojo.
- Sala de espera: se construye en `Config/Lobby.Origin` al arrancar el servidor. Sus etiquetas son `LobbySpawn`, `Checkpoint`, `Station` y `RankingBoard`. `UI/Menu.luau` abre el panel según el atributo `Station` del jugador (`Weapons` o `Shop`), que pone el cliente: el servidor no debe fiarse de él.
- Interfaz: usar `UI/Theme` para colores, letra y tarjetas, `UI/Liquid` para barras y `UI/WeaponIcon` para dibujar un arma. Un arma nueva necesita su texto en `Config/Inventory.luau`.
- Arma equipada: atributo `Equipped` en el jugador (servidor) y `WeaponBase` en el personaje. Leerla con `Arsenal.base`, no con `Loadout[1]`. `Arsenal.owned` dice qué armas tiene un jugador: ahora solo las de `Starter` en `Config/Inventory.luau`; la tienda deberá añadir ahí las compradas.
- Al probar con `user_mouse_input`, restar 58 px a la altura que se ve en la captura.
- Clasificación: sumar con `Stats.add` o `Stats.kill`. En Studio usa almacenes con prefijo `Prueba_`, así que las pruebas no tocan la real.
- En Studio, el atributo `NextMap` de `ReplicatedStorage.RoundState` (en el servidor, con el `Id`) fuerza el mapa de la siguiente ronda.
- Buscar piezas de la ronda con `Arena.tagged(etiqueta)`: el greybox usa las mismas etiquetas.
- No sincronizar `.rbxm` de miles de piezas con Rojo en vivo: se desconecta el plugin.
- Etiquetas del mapa: `Hazard` (daño por segundo en el atributo `Damage`), `JoinPad`, `Permanent`, `Destructible`, `SwingTarget`, `PickupSpawn`, `HillZone`, `TeamSpawn`, `WeaponTarget`. Atributo `NoGrapple`.
- El aviso de consola del asset `203785492` viene del plugin de Rojo, no del juego. Se puede ignorar.
- Efectos dibujados: `CelArt` construye cada dibujo con `EditableMesh` y paleta (`Art.key(dibujo, paleta, variante)`), sin subir assets. `Coral` es el contorno, `Orange` el cuerpo, `Sun` la luz y `Core` el centro. Los colores de cada explosión están en `Variants` y su estela usa las mismas tintas. Mientras faltan los moldes se ven las partículas antiguas de `BurstProfiles` y `Zones`.
- Un arma nueva necesita su entrada en `Weapons` de `Config/Effects.luau`: `Explosion`, `Trail`, `Muzzle`, `Impact` y, si es instantánea, `Trace`. Las piezas de `Projectiles` ya no llevan estela.
- Para revisar una explosión quieta en Studio, poner el atributo `Congelar` (segundos) en `Workspace.ExplosionEffects` del cliente.
- No crear piezas en `Workspace.Projectiles` desde el cliente: la simulación intenta predecirlas y se bloquea. Usar `Projectiles.create` en el servidor.
- Banco de efectos en Play local. Ejecutar `scripts/vfx-relay.luau` en Server y luego `scripts/vfx-bench.luau` en Client. Leer el JSON de `Players.LocalPlayer:GetAttribute("Ensayo")` al terminar. Prueba diez explosiones distintas y dos Gatling con `Effects/Shot`.
- `assets/images/VAIVÉN_ Arena de ganchos.png` es la referencia visual y de HUD.
- `assets/images/weapons/` contiene 5 hojas de referencia visual para modelado 3D (vistas 3/4 y perfiles ortográficos) de las 22 armas implementadas.
- `assets/images/maps/` contiene las 8 referencias de los mapas de ronda, ya implementadas con más altura.
- `assets/images/vfx/` contiene la lámina y la escena de la Molotov, que son la referencia de estilo de todos los efectos.

## Decisiones vigentes del usuario

- El código se sincroniza con Rojo.
- Server Authority para el movimiento y el gancho.
- Las paredes y bordes usan la dirección y el salto existentes. El gancho sigue siendo el desplazamiento principal.
- Destrucción por corte recto: `SubtractAsync` en el servidor con un cortador escalonado, encajado en una cuadrícula de 2 studs alineada con cada pared. Solo se rompe lo etiquetado `Destructible`; lo que se queda sin apoyo sigue flotando.
- Arsenal con las armas de Annelids como referencia de mecánicas. El catálogo y la mecánica de cada una están en `GDD.md` 5.1. Fuera: Dirtball, Bat, Sickle y Teleport Orb.
- Hay armas equipables fuera de la partida y armas que solo salen en paquetes. Las que matan de un golpe entran en el juego.
- La sala de espera lleva parkour, tablas de más victorias, eliminaciones y puntos en zona, y puestos con círculos para abrir los menús de armas y tienda.
- Todos empiezan con el misil, la Uzi y la granada. Las demás se compran en la tienda para equiparlas; de momento es un hueco negro de «work in progress» con una interrogación.
- La barra de la partida parece un líquido que se va llenando.
- Los mapas de ronda siguen las referencias con formas exageradas y mucha verticalidad: pilares muy altos y grandes caídas.
- Las pruebas de física, armas y mecánicas iniciales se hacen en un mapa greybox.
- El arma controla el zoom y la guía de trayectoria sin botón de apuntado independiente.
- Codex y Claude Code trabajan sobre el mismo repositorio, con bitácora y memoria compartidas.
- El estilo de la Molotov es la referencia visual de los efectos. El usuario pidió a Claude Code extenderlo al resto. El sistema de sonido también lo hizo Claude Code. Los modelos de armas los hizo otro agente.

## Por decidir

- **Reparto del arsenal:** si alguna de las 19 armas de compra debe salir solo en paquetes. Provisional: todas menos el misil salen en paquetes.
- **Tienda:** con qué se compran las armas y cuánto cuestan. El GDD pide que las compras no den ventajas decisivas.
- **Papel de `Pulse`:** no está en `Loadout`, así que no se puede equipar. Falta decidir si el disparo instantáneo sigue en el juego.

## Pendiente

### Tareas pedidas por el usuario (31/12/2026)

Falta que el usuario elija el orden y dé los detalles.

1. **Economía de la tienda.** Moneda, cómo se gana y precio de las 19 armas de compra. Después, sustituir el hueco en obras (`UI/Shop.luau`) y añadir las compradas en `Arsenal.owned` y en los datos de `Lobby/Inventory.luau`. Propuesta de Claude Code sin aprobar: monedas ganadas jugando.
2. **Mejoras al gancho.** El usuario no ha dicho cuáles. Relacionado: validar la sensación con latencia, en táctil y en mando, recorrer el circuito completo de balanceo y decidir si se doblan esquinas trepando (ahora el jugador se detiene en el canto).
3. **Probar y ajustar los mapas.** Los ocho, con varios jugadores y en móvil: rutas, equilibrio y daño de los líquidos.
4. **Plantear otros modos de juego.** Proponer ideas antes de programar nada. Hoy solo existe Rey de la colina.
5. **Sistema de votación en el lobby.** Falta concretar si se vota el mapa, el modo o ambos. Hoy el mapa sale al azar sin repetir (`Arena.load`).
6. **Pulir el combate y el sistema de armas.** Probar las 22 armas y ajustar daño, cadencia y munición en `src/shared/Config`, sobre todo las fuertes equipadas sin límite. Hacer que las dianas `WeaponTarget` reaccionen.

### Otras tareas

- Visto bueno del usuario a los efectos dibujados, la sala, el inventario y la interfaz. Después, skins (fase 4).
- Probar los menús con mando y en un móvil real.
- Botón para salir de la partida.
- Dieciséis armas del catálogo por hacer, incluido el misil guiado, que el usuario dejó fuera de la quinta tanda.
- Verificar el permiso de mallas e imágenes en la experiencia publicada y medir el rendimiento y la memoria del arsenal en móviles reales.
- Probar los sonidos con varios jugadores y en móvil.

### Antes de publicar

- Revisar la licencia de los audios subidos por usuarios. El de victoria (`Win`) probablemente es de Minecraft, el de inicio (`Go`), de Deltarune, y el de eliminación (`Kill`), de Arsenal.
- Registrar la plantilla `User_{UserId}` en Creator Hub para el borrado de datos y comprobar las tablas y el inventario en el juego publicado.

**Siguiente paso propuesto.** Que el usuario elija por cuál de las seis tareas empezar.
