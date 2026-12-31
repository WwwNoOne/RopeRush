# Bitácora de implementaciones

Historial del proyecto, con lo más reciente arriba. No se reescriben entradas antiguas: si algo cambia, se añade otra.

## Plantilla

```md
## DD/MM/AAAA — Título (agente)

**Implementado:** qué se hizo y en qué archivos.
**Decisiones del usuario:** qué eligió o pidió.
**Errores y soluciones:** qué falló → causa → cómo se resolvió.
**Probado:** qué se comprobó y qué no.
**Pendiente:** qué queda abierto.
```

---

## 31/12/2026 — Lista de tareas pendientes (Claude Code)

**Pedido por el usuario:** anotar la economía de la tienda, mejoras al gancho, probar y ajustar los mapas, plantear otros modos de juego, un sistema de votación en el lobby y pulir el combate y las armas. Están en `MEMORY.md` y en `GDD.md`, sección 11. No se ha programado ninguna.

## 31/12/2026 — Tres armas de inicio (Claude Code)

**Decisión del usuario:** por defecto solo se pueden equipar el misil, la Uzi y la granada. Las demás se compran.

**Implementado:** lista `Starter` en `Config/Inventory.luau` y `Arsenal.owned`, que usan el servidor y el menú. Las otras 19 salen oscurecidas, con candado y «Se compra en la tienda». Si la elección guardada está bloqueada, se vuelve al misil. Los paquetes siguen dando cualquier arma de su lista.

**Probado:** en Studio con un jugador. Se equipan las tres de inicio, el servidor rechaza las bloqueadas y una elección antigua bloqueada vuelve al misil. StyLua, Selene y Rojo pasan.

**Pendiente:** decidir la moneda y los precios para hacer la tienda. Mientras no exista, las 19 solo se consiguen en paquetes.

## 31/12/2026 — Inventario, tienda en obras e interfaz nueva (Claude Code)

**Implementado:**
- `src/server/Lobby/Inventory.luau`: arma equipada de cada jugador. Valida la petición del cliente (`EquipWeapon`), la publica en el atributo `Equipped`, la cambia en la mano y la guarda en `Inventory` con clave `User_<id>`. En plena ronda no se puede cambiar.
- `Arsenal.base`: la partida usa el arma equipada en vez del misil fijo, sin límite de munición. Los paquetes no dan la que ya se lleva. En la sala se lleva solo la equipada; todas a la vez, en la zona de pruebas (`WeaponAll`).
- Cliente, en `src/client/UI`: `Theme` (estilo común), `Liquid` (barra líquida), `WeaponIcon` (modelo 3D del arma), `Menu` (abre y cierra según el puesto), `Inventory`, `Shop`, `CloseButton` y `Vitals` (vida y teclas). `RoundHud` y `WeaponBar` rehechos.
- `src/shared/Config/Inventory.luau`: descripción de cada arma. Los números de la ficha salen de `Config/Combat`.

**Decisiones del usuario:** menú de inventario para equipar cada arma, tienda como hueco negro de «work in progress» con una interrogación, donde más adelante se comprarán armas, barra de la partida que parezca un líquido llenándose y mejora del resto de la interfaz. Las decisiones siguientes son de Claude Code: una sola arma equipada, todas disponibles hasta que haya tienda, guardar la elección, llevar solo la equipada en la sala y seguir el estilo de `VAIVÉN_ Arena de ganchos.png`.

**Errores y soluciones:**
- `rojo serve` estaba parado y Studio tenía el código anterior → se arrancó y se reconectó el plugin.
- El borde del líquido se veía escalonado → franjas de 1 px sobre un cuerpo con esquinas suaves.
- El «?» salía pequeño porque el motor limita la letra a 100 → `UIScale`.
- Clics de prueba que no acertaban: `user_mouse_input` mide desde debajo de la barra superior (58 px), y con un móvil simulado se desvía en horizontal.

**Probado:** en Studio con un jugador. Con ratón: elegir, equipar, cerrar y jugar la ronda con esa arma. Vaciar el arma de un paquete puesta a mano y volver a la equipada. El servidor rechaza cambios en ronda y claves falsas. La elección se conserva al volver a entrar. En un Galaxy A06 simulado (800×360): menús, toques y HUD. El menú se cierra al salir andando. 16,7 ms de media y 19,4 ms el peor fotograma. StyLua, Selene y Rojo pasan.

**Pendiente:** visto bueno del usuario, mando, móvil real, varios jugadores y equilibrio de las armas fuertes sin límite de munición.

## 31/12/2026 — Sala de espera con parkour, tablas y puestos (Claude Code)

**Implementado:**
- `src/server/Lobby/Layout.luau`: isla flotante hecha con `Maps/Kit`. Plaza con la entrada `JUGAR`, tres tablas, puestos de armas y de tienda con círculo, y parkour en espiral de cuatro tramos (saltos, paredes, gancho y torre con planeo).
- `Lobby.luau`: apariciones, puntos de control, regreso al caer y protección contra el daño dentro de la sala.
- `Stats.luau` y `Boards.luau`: victorias, eliminaciones a rivales y puntos en zona, guardados en tres almacenes ordenados (`Ranking_Wins`, `Ranking_Kills`, `Ranking_Points`) con clave `User_<id>`. Diez puestos por tabla, renovados cada 60 s. En Studio se usan almacenes aparte con el prefijo `Prueba_`.
- `src/client/Effects/Stations.luau`: enciende el círculo y publica el atributo `Station` en el jugador. `RoundHud` avisa de «próximamente».
- `src/shared/Config/Lobby.luau`: valores. `RoundService` hace aparecer en la sala a quien no tiene equipo.
- El greybox queda solo para pruebas: se entra desde un círculo naranja que solo existe en Studio.

**Decisiones del usuario:** pidió la sala con parkour para la espera, tablas de más victorias, más eliminaciones y más puntos en zona con un modelo de la toolbox, y puestos con círculos para los menús de armas y tienda, sin hacer aún los menús. El diseño, el guardado, la protección contra el daño y los puntos de control los decidió Claude Code.

**Modelo de la toolbox:** `5352156968`, «Time Played Leaderboard», de RenanMSV, gratuito. Se reconstruyen sus piezas por código, sin sus scripts y sin la estatua del primer puesto.

**Errores y soluciones:**
- El arco tapaba las tablas laterales y el texto se pisaba con la del centro → tablas más abiertas y cartel en el arco.
- El círculo encendido deslumbraba → más transparente.

**Probado:** en Studio con un jugador, por tramos: parkour completo con teclado, caída con regreso al punto de control, planeo hasta la plaza, los dos puestos, el paso a la zona de pruebas y una ronda con victoria y puntos guardados. Con dos clientes: un cohete no daña en la sala y una eliminación en la ronda se guarda una vez. 16,7 ms de media y 20 ms el peor fotograma. StyLua, Selene y Rojo pasan. El fondo redondo de las fotos se añadió después y no se ha vuelto a mirar.

**Pendiente:** visto bueno del usuario, menús de armas y tienda, táctil, mando y las tablas en el juego publicado.

## 31/12/2026 — Sonidos de puntos de colina y de eliminación (Claude Code)

**Implementado:** en `src/shared/Config/Sounds.luau`, `HillPoint` (nuevo) usa el audio `puntoszona` y `Kill`, el audio `kill`. `HillPoint` suena cada 10 puntos del equipo del jugador y sube de tono. `Point` queda para entrar en la partida y para el empate.

**Decisiones del usuario:** eligió los dos audios y los dejó en Workspace. Dijo que, de momento, los mapas se sienten bien. Mantener el aviso cada 10 puntos lo decidió Claude Code.

**Errores y soluciones:** `Kill` tenía el pico más alto de la prueba (0,85) → volumen de 1,18 a 1.

**Probado:** en Studio con un jugador. `HillPoint` sonó a los 10 y a los 20 puntos en la colina de la Fosa. `Kill` se comprobó activando la señal de eliminación en el servidor, no matando a otro jugador. La bajada final de volumen no se repitió en partida. StyLua, Selene y Rojo pasan.

**Pendiente:** eliminación real entre dos jugadores. En la toolbox, `kill` se llama «killsound arsenal» y probablemente viene de otro juego: revisar la licencia antes de publicar.

## 31/12/2026 — Ocho mapas de ronda (Claude Code)

**Implementado:**
- `src/server/Maps/`: un módulo por mapa (`TorresAcido`, `CraterMagma`, `ArchipielagoCeleste`, `FosaGlacial`, `AstilleroGruas`, `TemploJungla`, `FabricaEngranajes`, `BastionesGemelos`) y `Kit.luau` con las piezas comunes. Colina a 100-150 studs del fondo y pilares de hasta 200-320.
- `src/server/Round/Arena.luau`: construye el mapa al empezar la cuenta atrás, destruye el anterior y no repite hasta que han salido todos. También aplica el daño de los líquidos y del vacío (etiqueta `Hazard`).
- `RoundService`, `Hill` y `Pickups` usan solo las piezas del mapa cargado. La cuenta atrás muestra su nombre.
- `src/shared/Config/Maps.luau` y `src/client/Effects/Ambience.luau`: lista de mapas, luz y niebla de cada uno.
- El greybox queda como sala de espera y pruebas.

**Decisiones del usuario:** pidió hacer los mapas de las referencias, con formas más exageradas y más verticalidad: pilares muy altos y grandes caídas. Los líquidos que dañan, la rotación aleatoria, las medidas y la luz los decidió Claude Code.

**Errores y soluciones:**
- Los mapas en `.rbxm` desbordaban la conexión de Rojo al sincronizar en vivo → se construyen por código en el servidor.
- Un pilar tapaba la llegada a la colina del Cráter y un muro, la salida del Templo → se movieron.
- La colina de la Fosa no se podía subir andando → rampas en sus cuatro lados.
- El hueco del puente del Archipiélago no se cruzaba de un salto → tramos más cortos.
- Al caer al vacío, la cámara esperaba la reaparición viendo un cielo vacío → el vacío está más arriba y las nubes recogen el cuerpo.

**Probado:** en Studio con un jugador. Los ocho mapas recorridos con teclado desde la aparición hasta la colina, que se controla en todos (en el Templo, trepando el último tramo). Gancho, ácido, vacío, reaparición y corte de un puente. Nueve rondas seguidas sin repetir hasta la novena, con un solo mapa cargado y memoria estable. 16,7 ms por fotograma en Torres. StyLua, Selene y Rojo pasan.

**Pendiente:** varios jugadores, móvil, equilibrio de rutas y daño del magma, el agua helada y el metal en partida.

## 31/12/2026 — Bananas y gas venenoso más grandes (Claude Code)

**Implementado:** en `src/shared/Config/Combat.luau`, `Chiquita` suelta 6 bananas (antes 5), el radio de explosión de `Banana` pasa de 12 a 16 el de la nube de `Gas`, de 13 a 18, y el de su llamarada (`GasFire`), de 15 a 20. Los efectos leen esos valores y crecen con ellos.

**Decisiones del usuario:** pidió una banana más, más radio de explosión y un gas más grande. Los valores 16 y 18 los eligió Claude Code. Aprobó subir la llamarada a unos 20 para que cubra la nube.

**Errores y soluciones:** ninguno.

**Probado:** en Studio con un jugador. Salen 6 bananas. El gas daña a 16 studs y no a 20, y la nube dibujada mide 19,2. Una banana daña a 14 studs y no a 20. La llamarada, prendida con un cohete, daña a 18,2 y no a 23,2. Pasaron StyLua, Selene y Rojo.

**Pendiente:** validar el equilibrio jugando. El cráter de la banana sigue siendo `Medium`.

## 31/12/2026 — Efectos dibujados en todo el arsenal (Claude Code)

**Implementado:**
- `src/client/Effects/CelArt.luau`: dibujos planos por código con paleta: llama, anillo, charco, burbuja, estrella, salpicadura, nube de cómic en cinco tiempos, bocanada, piezas sueltas, fogonazo, impacto y traza. Sin texturas ni assets subidos.
- `CelBurst.luau` (sustituye a `Shockwave`): las 20 explosiones con estrella, nube, anillo y piezas propias de cada arma. El anillo llega al radio de daño. Las aperturas sin daño no lo llevan.
- `CelZone.luau` (sustituye a `CelFire`): fuego, charco de ácido con burbujas y nube de gas. El napalm usa cuatro sectores en lugar de ocho.
- `ProjectileTrails.luau`: estela en todo lo que explota al volar, salvo las minas de pared, con llama y bocanadas en los cohetes. `Contact.luau` y `Shot.luau`: fogonazos, trazas, impactos y lanzallamas con dibujos reutilizados.
- `src/shared/Simulation/Projectiles.luau`: se quitaron las estelas y el humo antiguos de las piezas. El vuelo, el daño y los radios no cambian.
- `scripts/vfx-bench.luau`: cuenta los disparos visibles, porque ya no se crea una pieza por bala.

**Decisiones del usuario:** pidió hacer los efectos con el ejemplo de la Molotov como estilo visual. Los colores, las siluetas y el alcance (explosiones, zonas, estelas y disparos) los decidió Claude Code.

**Errores y soluciones:**
- La nube al disolverse parecía un collar de cuentas → se cambió por jirones que se rompen y encogen.
- La primera bocanada de la bazuca tapaba la mira → no se suelta humo a menos de 24 studs de la cámara (`PuffClear`).
- El cliente se bloqueaba en una prueba → las piezas de muestra se creaban en el cliente sin velocidad y la simulación intentaba predecirlas → se crean en el servidor. No afecta al juego.

**Probado:** en Studio con un jugador. Las 20 explosiones lanzadas sin errores y 16 revisadas en capturas, sobre fondo claro u oscuro. Sin captura: aperturas de Bananas, Napalm y Gas, y el trozo de napalm. Fuego, ácido y gas en el suelo; la nube de gas mide 13,9 studs para un radio de daño de 13. Disparos reales con Lanzallamas, Gatling, Bananas, Ácido y Bazuca. Banco: 16,67 ms por fotograma, peor de 19,4 ms, y mismo recuento de efectos tras 100 explosiones. Pasaron StyLua, Selene y Rojo.

**Pendiente:** visto bueno del usuario, varios jugadores y móvil. La primera tanda de explosiones suma unos 130 MB a la memoria total de Studio, de los que las categorías de Roblox explican unos 11. No vuelve a crecer, pero la causa no está confirmada: medir en un móvil real.

## 31/12/2026 — Música de partida y sonido de inicio (Claude Code)

**Implementado:**
- `src/client/Audio/Music.luau`: música de fondo durante la ronda. Encadena las pistas en orden aleatorio sin repetir la última, entra en 2 s y sale en 0,6 s al terminar. Cada jugador oye su propio orden.
- `src/shared/Config/Sounds.luau`: bloque `Music` con las pistas `V1` (`119845713947098`), `V2` (`9039704032`) y `V3` (`9044545570`). Nuevo sonido de inicio en `Go` (`119775628916101`).
- `Mixer.attach` conecta la música al limitador. `Panel` tiene un botón de 10 s por pista. Se retiraron de `Workspace` los cuatro `Sound` del usuario.

**Decisiones del usuario:** eligió los cuatro audios y pidió bajarles el volumen para que no saturen. El orden aleatorio y los fundidos los decidió Claude Code.

**Errores y soluciones:** `V1` venía a más del doble de volumen que las otras → cada pista tiene su volumen para igualarlas.

**Probado:** en Studio con un jugador, ronda real con las tres pistas encadenadas y parada al ganar. La música queda entre 0,03 y 0,05 de volumen medio (RMS), frente a 0,2 o más de disparos y explosiones. Botón `Music V1` del panel con clic real. Después de esa ronda se subió `Go` de 2,5 a 3,2, sin repetirla. Pasaron StyLua, Selene y Rojo.

**Pendiente:** varios jugadores y móvil. El audio de inicio se titula «Deltarune Innocent» en la toolbox, probablemente del juego Deltarune: sustituirlo o confirmar la licencia antes de publicar.

## 31/12/2026 — Muerte, reaparición y victoria elegidos por el usuario (Claude Code)

**Implementado:** `Death` (`72074299035823`), `Respawn` (`86850632846358`) y `Win` (`99856221174802`) en `src/shared/Config/Sounds.luau`, con tramo y volumen ajustados. Se retiraron de `Workspace` los tres `Sound` que dejó el usuario (`Deadsound`, `spawnplayer` y `vistoria`).

**Decisiones del usuario:** eligió esos tres audios y dio por buenos los demás sonidos.

**Errores y soluciones:** `Death` y `Respawn` tocaban el limitador → se bajó su volumen.

**Probado:** en Studio con un jugador, ronda real con muerte, reaparición y victoria. Los tres suenan una vez en su momento. Pasaron StyLua, Selene y Rojo.

**Pendiente:** el audio de victoria se titula «Mine craft Battle Minigame Victory Sound» en la toolbox. Probablemente es de Minecraft: sustituirlo o confirmar la licencia antes de publicar.

## 31/12/2026 — Cambio de sonidos tras escucharlos (Claude Code)

**Implementado:**
- `src/shared/Config/Sounds.luau`: sonidos nuevos para `Shotgun` (dos variantes), `Hurt` (dos golpes), `Respawn`, `AcidLoop`, `AcidSplash` (impacto del ácido, antes cristal y splat) y `BoomSoft` (explosión del Misil roto).
- `src/client/Audio/Mixer.luau`: campo opcional `Stack`. Cada repetición muy seguida del mismo sonido suena más baja, para que los cuatro misiles no se sumen. Solo lo usa `BoomSoft`.

**Decisiones del usuario:** pidió cambiar el Misil roto y la escopeta por saturados, el de aparición, y los de recibir golpes y ácido por demasiado retro. Los sustitutos concretos los eligió Claude Code.

**Errores y soluciones:** la primera prueba reprodujo los audios antiguos → la partida empezó antes de que Rojo terminara de sincronizar → se comprueba el código en Edit antes de pulsar Play.

**Probado:** en Studio con un jugador, los seis suenan en su situación real, sin errores nuevos. Cuatro explosiones del Misil roto con 0,05 s de separación pasan de 0,35 a 0,28 de volumen medio (RMS), aunque el pico aún toca el limitador (0,89). La escopeta queda en 0,82 como máximo. Pasaron StyLua, Selene y Rojo.

**Pendiente:** que el usuario los escuche. `BoomSmall`, el retro que usaba el Misil roto, sigue en `ClusterShard`, `Napalm`, `MiniRockets`, `Seeker` y `BounceRockets`.

## 31/12/2026 — Sistema de sonido arcade (Claude Code)

**Implementado:**
- `src/shared/Config/Sounds.luau`: 53 sonidos de la toolbox con volumen, tramo útil, tono, alcance, voces y prioridad, y qué suena con cada arma y zona. Es el único archivo con identificadores de audio.
- `src/client/Audio/Mixer.luau`: reproductor con la API de audio actual (`AudioPlayer`, `AudioEmitter`, oyente propio y limitador). Reutiliza voces, con un máximo de 28 en escritorio y 14 en táctil. Prioriza lo propio y lo cercano, y da los bucles solo a las fuentes más próximas.
- `Characters.luau` (paredes, aciertos, daño, recarga, cajas, Gatling y lanzallamas), `Projectiles.luau` (rebotes, mechas y minas) y `World.luau` (zonas, paquetes, colina y ronda) leen el estado ya publicado. Sin cambios de simulación ni de balance.
- `Panel.luau`: panel de escucha solo en Studio, con un botón por sonido.
- `Explosion`, `Shot` y `Flight` usan el reproductor. Se quitó `Sound` de `Config/Combat`. El servidor publica `WeaponKillAt` en el modelo del tirador.

**Decisiones del usuario:** pidió sonidos arcade, divertidos y satisfactorios de la toolbox. Aprobó la propuesta, permitió tocar los archivos de Codex y pidió poder escucharlos en Studio. La selección concreta, los volúmenes y dejar fuera la música son propuestas de Claude Code por validar.

**Errores y soluciones:**
- El enganche anterior se llamaba «LBP» en la toolbox, probablemente de LittleBigPlanet → se sustituyó por uno de Pro Sound Effects.
- En una prueba, abrir una caja no sonó → el personaje se teletransportó en el mismo fotograma y la cámara seguía a 246 studs, así que se descartó por lejano → los sonidos propios ya no se descartan por distancia. Repetida la prueba, de 3 de 6 a 6 de 6.

**Probado:** 322 candidatos medidos con `GetWaveformAsync`. En Studio con un jugador, los 53 emiten señal (`AudioAnalyzer`). Con teclado y ratón: Misil, Granada, Uzi, Gatling, Lanzallamas, Molotov, Minicohetes y Mina, gancho y recogida de cable, aciertos y eliminación contra un muñeco. Ronda completa con cuenta atrás, colina, caja, muerte y victoria. 60 explosiones en 3 s: 20 voces, pico 0,89 y peor fotograma de 18 ms. Pasaron StyLua, Selene y Rojo.

**Pendiente:** nadie ha juzgado de oído la mezcla. Sin probar varios clientes, móvil, latencia, derrota, colina disputada y perdida, saltos de pared y el resto de armas una a una. Muchos audios los subieron usuarios y su licencia no se puede confirmar. Revisar antes de publicar.

## 31/12/2026 — Molotov con sombreado por bloques (Codex)

**Implementado:** `CelArt` dibuja ocho moldes locales de color por cara para el fuego, el golpe, el vidrio y los arcos. `CelFire` alterna cuatro siluetas en la mecha y el suelo a 12, 6 o 3 fotogramas por segundo según distancia. `Launcher`, `Shockwave`, `BurstProfiles`, `Explosion` y `Zones` los integran con el presupuesto y la caché existentes. Paleta y tiempos en `Config/Effects`. Sin cambios de simulación, daño, radio ni duración. Sin subidas.

**Decisiones del usuario:** pidió probar el estilo anime animado tras jugar con los efectos de la fase 2. Se tomó la Molotov como muestra a partir de las dos referencias de `assets/images/vfx/`. No hay aprobación para extender esta versión al resto.

**Errores y soluciones:** en frío la zona podía conservar el fuego anterior al terminar la carga. Ahora la representación básica se sustituye cuando están disponibles las mallas. Se moderó el brillo para distinguir las cuatro tintas a calidad alta y se corrigió el borde escalonado. Se comprueba el soporte de cada sector cuando cambia el escenario.

**Probado:** en Studio, impacto congelado en dos fondos y tres tiempos con calidad 1 y 21. Al retirar el suelo de un lado se ocultaron sus ocho arcos y quedaron los otros ocho. En el simulador se eliminaron los 42 objetos de dos zonas. En una partida con dos clientes se lanzaron dos botellas y se repitieron ambos avisos. Cada cliente registró cuatro avisos, dos mechas, dos destellos y dos zonas, sin objetos de zona al terminar. Tres pasadas de diez explosiones variadas y dos Gatling, sin zonas persistentes. Escritorio de 16,66 a 16,68 ms y de +0,54 a +0,57 MB hasta el pico medio. A06 simulado de 16,67 a 16,67 ms y de +0,57 a +0,58 MB. Tras 100 explosiones se recuperaron los recuentos iniciales en ambos entornos. Pasaron StyLua, Selene, Rojo y git diff --check.

**Pendiente:** validar la muestra de `build/cel/Informe.html` y `build/cel/Molotov.mp4` (vista por fotogramas en Studio), teléfono físico y permisos de mallas en producción. Continúa abierta la revisión de la fase 2.

## 31/12/2026 — Prueba de dirección artística VFX para Molotov (Antigravity)

**Implementado:**
- Dos referencias visuales de VFX en estilo cartoon ligero y colores saturados para la `Molotov` en `assets/images/vfx/`:
  - `01_molotov_vfx_sheet.jpg`: hoja de diseño sobre fondo oscuro con fases (`Vuelo`, `Impacto`, `Zona de fuego 6s`) y desglose de sprites/frames ligeros (`Destello 4 puntas`, `Anillo de impacto`, `Llama cartoon 4 frames`, `Chispas cubo` y paleta saturada).
  - `01_molotov_vfx_dia.jpg`: prueba de legibilidad del efecto en escenario soleado de studs.

**Decisiones del usuario:** pidió VFX animados cartoon ligeros y de colores saturados (aportando 4 referencias de chispas cúbicas luminosas, destellos en estrella y fuego estilizado) empezando únicamente por la Molotov para validar el estilo antes de hacer el resto. Pendiente de aprobación del usuario.

**Errores y soluciones:** ninguno en las imágenes entregadas (un segundo pase opcional de refinamiento de la prueba de día devolvió límite de cuota, pero el primer pase quedó completo y limpio).

**Probado:** inspección visual de ambas láminas (contraste en fondo oscuro y en escenario de día, coherencia con el modelo de Molotov y ortografía en español). Sin cambios en código; no requiere pruebas en Studio.

**Pendiente:** confirmación del usuario sobre este estilo de VFX para continuar con el resto del arsenal (explosiones, ácido, gas, napalm, lanzallamas, disparos y trazas).

## 31/12/2026 — Efectos del arsenal, fase 2 (Codex)

**Implementado.** `Config/Effects` y `BurstProfiles` cubren 20 variantes, incluidos los fragmentos y la ignición del gas. `Shockwave` adapta la silueta a cada familia y deja abiertas las ondas sin daño inmediato. `Launcher` prepara los moldes visibles. `Weapon` delega los disparos en `Shot`. `Contact` reutiliza fogonazos, chispas y ráfagas de lanzallamas. `Zones` comparte el presupuesto de partículas y conserva la señal de peligro cuando se alcanza el límite. Sin cambios de simulación ni de balance en esta fase.

**Decisiones del usuario.** Aprobó la fase del Misil y pidió continuar. Se mantiene la pausa por fases. Las formas, paletas y secuencia mixta del ensayo son decisiones de implementación.

**Errores y soluciones.** Un perfil podía reemplazar una explosión activa aunque otras familias tuvieran objetos libres. Se ajustó la asignación de `EffectPool`. La primera onda podía aparecer tarde y ahora se prepara al equipar o detectar el proyectil. La textura de chispas oscurecía la boca. Se sustituyó por destellos y un molde compartido de 24 triángulos.

**Probado.** Renderizado de las 22 armas y 20 variantes de explosión a tres tiempos con fondos claro y oscuro en calidad 1 y 21. Diez explosiones mixtas y dos Gatling en tres pasadas de escritorio. Fotograma de 16,67 a 16,66 ms, GPU de 3,94 a 4,16 ms y aumento hasta el pico de memoria de 1,00 a 0,54 MB. Tras 100 explosiones volvió al recuento inicial, también en el simulador Galaxy A06. Dos clientes mostraron dos explosiones al duplicar dos avisos, dos fogonazos y diez impactos de escopeta y francotirador. Coincidieron en ácido, fuego, gas y los nueve fuegos de napalm. Limpieza verificada. Pasaron StyLua, Selene y Rojo. Capturas y medidas en `build/vfx2`.

**Pendiente.** Aprobación antes de la fase 3. Quedan las demás estelas y la reutilización de trazas y sonidos por disparo. Las skins corresponden a la fase 4. Pendientes móvil físico, latencia real y acceso a mallas en producción. Sin subidas.

## 31/12/2026 — Efectos del Misil, fase 1 (Codex)

**Implementado.** `Config/Effects` contiene datos de perfil, niveles de detalle y límites. `Effects/EffectPool` comparte los presupuestos de partículas y luces, da prioridad a disparos propios y amenazas cercanas, recicla focos por antigüedad y libera reservas ociosas. `Explosion` mantiene el evento y el filtro por dueño y disparo. `Shockwave` genera una onda hueca mediante la cola de `Weapons/MeshCache`. `ProjectileTrails` sigue al Misil desde el cliente y deja decaer la estela tras el impacto. Solo se retiraron los objetos de estela y humo de la plantilla simulada de Rocket. Cada foco reutiliza su sonido. Sin subidas.

**Decisiones del usuario.** Separar el trabajo en cuatro fases y detenerse después de cada entrega. La primera cubre las medidas, la base común y el Misil. El aro geométrico y los límites concretos son propuestas de implementación.

**Errores y soluciones.** El anillo integrado apenas se veía en claro. Se añadió una malla de color por vértice con centro abierto que respeta el radio. Las capas integradas siguen disponibles si no se puede crear. Se descartó un ensayo donde faltaba la mano de los dos modelos de prueba y no se dibujaban trazas. El banco corregido reprodujo 30 disparos por segundo en total, incluidas chispas y sonidos.

**Probado.** Tres pasadas de un segundo tras calentar en Studio, calidad 21, con 10 explosiones y dos Gatling. Fotograma medio de 16,67 a 16,66 ms, GPU de renderizado de 5,65 a 3,70 ms, incremento medio de memoria total hasta el pico de 0,39 a 0,58 MB. Instancias en ExplosionEffects en reposo de 248 a 72. Tras 100 explosiones volvieron a 72 en escritorio y 36 en el simulador Galaxy A06. Dos clientes vieron dos estelas y dos impactos al repetir los dos avisos. Prueba local de Removed y reversión, perfiles anteriores, ráfaga de 23 impactos y capturas congeladas sobre dos fondos en calidad 1 y 21. Pasaron StyLua, Selene y Rojo.

**Pendiente.** Aprobación del usuario para la fase 2. Falta móvil físico, latencia real y permiso de mallas en producción. Las demás estelas, trazas y sonidos por disparo corresponden a la fase 3 y las skins a la 4.

## 31/12/2026 — Referencias visuales de 8 mapas sencillos en studs (Antigravity)

**Implementado:**
- Ocho referencias visuales de arenas en estilo Roblox clásico de studs en `assets/images/maps/`, cada una con vista 3/4 completa, anclajes amarillos de gancho, contraste entre capa permanente y destruible, centro/Colina destacado y minimapa 2D en esquina:
  - `01_torres_acido.jpg` («Torres de Ácido»): torres de piedra sobre suelo de ácido con puentes de ladrillo destruibles.
  - `02_crater_magma.jpg` («Cráter de Magma»): pórticos altos sobre lago de lava y ciudadela central con 4 obeliscos.
  - `03_archipielago_celeste.jpg` («Archipiélago Celeste»): islas flotantes sobre vacío con pórticos de gancho y plaza central elevada.
  - `04_fosa_glacial.jpg` («Fosa Glacial»): anillo perimetral de vigas sobre agua helada y puentes de hielo destruibles.
  - `05_astillero_gruas.jpg` («Astillero de Grúas»): cuatro grúas pórtico altas sobre el mar y pilas de contenedores destruibles.
  - `06_templo_jungla.jpg` («Templo de la Jungla»): obeliscos en pantano, puentes de madera y pirámide central escalonada.
  - `07_fabrica_engranajes.jpg` («Fábrica de Engranajes»): retícula superior de vigas sobre foso industrial y plataforma-engranaje central.
  - `08_bastiones_gemelos.jpg` («Bastiones Gemelos»): dos castillos enfrentados separados por barranco con puente-torreón central.

**Decisiones del usuario:** pidió 8 referencias visuales de mapas sencillos en studs pensados para navegar con gancho (poniendo como ejemplo torres de piedra con suelo de ácido) y donde se distinga claramente el centro del mapa. Los 8 diseños quedan pendientes de selección o ajuste por el usuario.

**Errores y soluciones:** ninguno.

**Probado:** inspección visual de las 8 imágenes (estilo studs coherente con `VAIVÉN_ Arena de ganchos.png`, legibilidad del centro, anclajes visibles y ortografía en español). Sin cambios en código ni en `.rbxm`; no requiere pruebas en Studio.

**Pendiente:** que el usuario elija qué mapas priorizar para construir en Lune (`scripts/build-*.luau`) o Studio, y definir si el suelo peligroso (ácido, lava, vacío, agua) mata al instante o daña por segundo.

## 30/12/2026 — Modelos y animaciones R15 del arsenal completo (Codex)

**Implementado.** Se completaron las otras 21 armas de las cinco hojas de referencia. `src/client/Weapons` reúne formas compartidas, cuatro familias de modelos, catálogo y caché. `Effects/Launcher` dibuja el arma y los proyectiles, incluidos los fragmentos. Anima la bomba de la escopeta, el cerrojo, los cañones de la Gatling, el tambor, la antena y las recargas. `Config/WeaponPoses` y `Simulation/LauncherPose` ajustan el gesto R15 por arma, con lanzamientos altos y bajos, y ceden la mano al gancho. La trayectoria y el lanzallamas usan la boca visible. Sin cambios de daño, cadencia, munición ni física.

**Decisiones del usuario.** Aprobó el prototipo de Misil y pidió continuar con el resto, con prioridad al rendimiento. Se eligieron colores por vértice, de una a tres mallas por modelo detallado y las piezas simples de respaldo a distancia.

**Errores y soluciones.** Alternar armas con proyectiles en vuelo agotaba la memoria de mallas editables. Ahora se construye una sola a la vez, se convierte en contenido fijo y se libera la copia editable. Se corrigió la preparación del brazo antes de soltar una granada y se conserva el seguimiento si la predicción revierte un impacto.

**Probado.** Un cliente en Studio recorrió las 22 ranuras, comprobó mallas sin colisión ni consultas, ocultación del modelo simple y disparo de cada arma. Se verificó el gesto alto de los explosivos y el bajo de las dos minas. Con dos clientes locales se comprobó que ambos veían los cambios de arma, el giro remoto de la Gatling, el láser del rival, el lanzallamas y los proyectiles de granada y mina. Al alejar y acercar la cámara se alternaron el modelo simple y el detallado. El servidor conservó únicamente las piezas simples. Pasaron StyLua, Selene y Rojo. En `build` quedan la galería de Studio, una muestra de poses y el ZIP de 22 modelos GLB estáticos más ocho geometrías adicionales de proyectiles. Las animaciones se ejecutan en Luau. Ninguna subida.

**Pendiente.** Probar móviles físicos, latencia y acceso a las API de mallas en la experiencia publicada.

## 30/12/2026 — Primer modelo y animaciones de Misil (Codex)

**Implementado.** Lanzador y proyectil de `Rocket` basados en la primera hoja de referencias. `Weapons/Geometry` y `Weapons/Rocket` crean dos mallas de 948 y 498 triángulos con colores por vértice. `Effects/Launcher` comparte las mallas entre copias locales, usa la geometría simple para personajes lejanos y sincroniza la recarga con `FireInterval`. `LauncherPose` anima el brazo derecho en reposo, encare, retroceso y recarga. El arma pasa a la espalda con el gancho. `WeaponModel` aporta la salida visual de la guía. `Combat` identifica el arma del último disparo para evitar recargas falsas al cambiar de ranura.

**Decisiones del usuario.** Priorizar la optimización y revisar un modelo antes de seguir. Se eligió Misil por ser el arma inicial. Diseño y escala pendientes de aprobación.

**Errores y soluciones.** Se corrigieron el contorno de la sonrisa y la separación del lanzador respecto a la cabeza. El modelo se quedaba unido a la mano al morir y ahora se retira de inmediato. El grabador de Studio devolvió `NoDeviceSupport`. Se montó la muestra con capturas de Studio a partir de las poses registradas en Play, con repetición lenta.

**Probado.** En Studio con un jugador, alineación al apuntar, salida del misil, recarga, cambio a granada y vuelta, gancho, muerte sin mallas restantes y reaparición con una copia de cada malla. Pasaron StyLua, Selene y Rojo. Se verificaron estructura y recuento de triángulos del GLB estático. Muestras locales `build/VAIVEN-Misil.jpg`, `.mp4` y `.glb`.

**Pendiente.** Revisión del usuario antes de las otras 21 armas. Comprobar rendimiento en móvil, visualización remota y permiso de `EditableMesh` en la experiencia publicada. Se mantienen las piezas originales como respaldo. Sin subidas.

## 30/12/2026 — Hojas de referencia 3D para las 22 armas (Antigravity)

**Implementado:**
- Cinco hojas de concepto y referencia para modelado 3D (vistas 3/4 y perfiles ortográficos) en `assets/images/weapons/`, cubriendo las 22 armas implementadas en `Config/Combat.luau`:
  - `01_lanzadores_pesados.jpg`: Misil, Bazuca, Misil roto y Teledirigido.
  - `02_automaticas_cohetes.jpg`: Minicohetes, Rebotadores, Uzi y Gatling.
  - `03_fuego_precision.jpg`: Escopeta, Cañón de mano, Francotirador y Lanzallamas.
  - `04_explosivos_minas.jpg`: Granada, Dinamita, Mina, Mina flotante y Racimo (con mini-bomba).
  - `05_bananas_quimicos.jpg`: Bananas (con banana individual), Molotov, Napalm (con gota), Gas venenoso y Ácido.
- Diseño basado en la paleta y estética de `assets/images/VAIVÉN_ Arena de ganchos.png` con caracterización propia inspirada en las mecánicas de Annelids.

**Decisiones del usuario:** pidió material visual con caracterización propia para poder modelar las armas inspiradas en Annelids. Los diseños propuestos en las hojas quedan pendientes de validación o ajuste por parte del usuario.

**Errores y soluciones:** ninguno.

**Probado:** inspección visual de las 5 hojas generadas (alineación de vistas, ortografía en español y coherencia de paleta). Sin cambios en código ni en el mapa; no requiere pruebas en Studio.

**Pendiente:** aprobación de diseños por el usuario, posibles vistas ortográficas individuales de 4 ángulos para Blender y hojas para las armas futuras del GDD que aún no están implementadas.

## 30/12/2026 — Teledirigido, rebotadores, dinamita y prueba general de armas (Claude Code)

**Implementado:**
- `Seeker` («Teledirigido»): 80 studs/s, gira 240° por segundo hacia el rival más cercano a la vista, hasta 100 studs. Solo el servidor busca y publica el punto (`Aim`) cada 0,15 s; el giro se calcula igual en ambos lados. Fuera de la ronda también persigue las dianas.
- `BounceRockets` («Rebotadores»): dos cohetes cada 0,5 s con tres rebotes. Contra un personaje explotan siempre y, tras rebotar, también hieren a quien los lanzó.
- `Dynamite` («Dinamita»): llega a unos 30 studs, explota a los 1,8 s y hace 90 de daño en el centro.
- Las tres salen en paquetes y usan B, N y M en las pruebas libres.

**Decisiones del usuario:** el misil guiado queda fuera de esta tanda. Lo visual lo lleva otro agente. Al acabar la tanda se hace una prueba de las armas. Los valores son de Claude Code, por validar.

**Errores y soluciones:** el teledirigido daba vueltas alrededor del rival → su radio de giro era de 37 studs → más giro y algo menos de velocidad; ahora son unos 19.

**Probado** en Studio con dos clientes locales:
- Teledirigido: acierta a un rival quieto con 0, 60, 120 y 180° de desvío. Alcanza 3 de 3 a 26 studs/s, 1 de 3 a 60 y 1 de 3 a 100. Un muro lo despista. Contra dianas, a solas, acertó 2 de 3.
- Dinamita: 68 a 3 studs, 51 a 7 y 27 a 12. Rebotadores: hasta 34 al propio tirador contra un muro cercano.
- **Prueba general:** las 22 armas, con las acciones de entrada activadas por código desde un cliente. Todas se equipan y disparan, sin avisos en consola. Contra un rival a 20 studs dañan todas menos granada y racimo, que tirados en directo pasan de largo; el racimo sí dañó al caer junto al rival y la granada se midió en su propia entrada.
- Hueco en una pared de 16×16, de un solo tiro: bazuca 74 %, bananas 68 %, misil 51 %, teledirigido 31 %, misil roto 9 %. Escopeta y molotov, nada.
- StyLua, Selene y Rojo.

**Pendiente:** ronda real entre personas, latencia (el teledirigido es el que más puede notarla), táctil y mando.

## 30/12/2026 — Uzi, Gatling, lanzallamas y minicohetes (Claude Code)

**Implementado:**
- `Auto` en `Config/Combat.luau`: el arma dispara mientras se mantiene el botón. Las demás siguen disparando al soltar.
- `Uzi`: 12 balas de 6 por segundo. `Gatling`: 15 balas de 7 por segundo tras girar 0,7 s. Cada bala se desvía al azar, igual en cliente y servidor (`WeaponPath.pellets`).
- `Flamethrower`: 26 studs, cinco rayos de 2,5 diez veces por segundo. Prende el gas.
- `MiniRockets`: dos cohetes cada 0,4 s, 20 de daño, cráter pequeño.
- Las cuatro salen en paquetes y usan Z, X, C y V en las pruebas libres. La barra muestra diez armas por fila. En las automáticas no se dibuja la guía, solo el anillo.

**Decisiones del usuario:** hacer esta tanda. Gatling y minicohetes siguen el catálogo del GDD. Los valores son de Claude Code, por validar.

**Errores y soluciones:**
- La cadencia real era un 10–20 % menor → un redondeo hacía perder un paso en cada bala → margen de 1 ms al comparar con `WeaponNextFire`.
- La llama se veía a golpes → soltaba partículas por disparo → emisión continua que se apaga si no llega otro disparo.

**Probado** en Studio, con teclas y ratón:
- Con dos clientes, a 15 studs de un rival quieto: Uzi 66 de daño por segundo, Gatling 85, minicohetes 94 y lanzallamas 39. Son anteriores a corregir la cadencia y a subir el lanzallamas de 2 a 2,5 por rayo.
- Con un jugador: cadencias de 12, 15 y 10 por segundo, la llama prende el gas y se apaga al soltar, y al gastar la munición se vuelve al misil sin dispararlo.
- Carga: 96 minicohetes en 5 s contra un techo destruible, peor paso de 20 ms.
- StyLua, Selene y Rojo.

**Pendiente:** daño por segundo definitivo, equilibrio en una ronda real, latencia, táctil y mando. Los disparos usan un sonido provisional y el lanzallamas no suena.

## 30/12/2026 — Molotov, napalm, gas venenoso y ácido (Claude Code)

**Implementado:**
- `src/server/Weapons/Zones.luau`: zonas que dañan mientras duran. Solo el servidor las crea y reparte el daño, cada 0,25 s. Dos del mismo tipo no suman, una pared protege y el dueño recibe la mitad. Si rompen el suelo, el fuego y el ácido caen al siguiente.
- `Zone` en `Config/Combat.luau` hace que cualquier arma deje una zona al impactar.
- `Molotov`: 20 de daño por segundo, radio 9, 6 s. `Napalm`: se abre a los 0,9 s y deja nueve fuegos de radio 5 durante 5 s. `Acid`: 25 por segundo, radio 9, 6 s, y no alcanza a quien está en alto. `Gas`: nube de radio 13, 12 por segundo, 8 s.
- El fuego y las explosiones prenden el gas (`GasFire`): 55 de daño, empuje y sin cráter. Una nube prende la siguiente.
- `Effects/Zones.luau` dibuja las zonas. Las cuatro armas salen en paquetes y usan T, F, G y H en las pruebas libres. La barra de armas pasa a dos filas.

**Decisiones del usuario:** hacer esta tanda, propuesta con el charco de ácido de 6 s. Los valores y que las explosiones también prendan el gas son de Claude Code, por validar.

**Errores y soluciones:** el centro del napalm quedaba sin fuego → las gotas caen a entre 4 y 15 studs → la carcasa también deja una zona.

**Probado** en Studio:
- Con dos clientes: daño por segundo y duración de molotov, ácido y gas; mitad al dueño, nada a un compañero ni detrás de un muro; el ácido no llega a 6 studs de altura y el fuego sí; el ácido cae al romperse el techo; el gas se prende con molotov y con misil, y en cadena.
- Con un jugador: las cuatro teclas con clics reales, el ácido como arma de paquete con su munición (asignada por código), las zonas se retiran al empezar la ronda y el centro del napalm queda cubierto.
- Carga: 12 napalms en 6 s, 92 zonas a la vez, peor paso de 19 ms. Un pico aislado de 141 ms no se repitió.
- StyLua, Selene y Rojo.

**Pendiente:** equilibrio en una ronda real, latencia, táctil, mando y rendimiento en móviles. Sin sonido de fuego ni de gas. El último ajuste de brillo del fuego no se ha vuelto a mirar.

## 30/12/2026 — Mina flotante, racimo, bananas y francotirador (Claude Code)

**Implementado:**
- `FloatMine` («Mina flotante»): avanza 28 studs y se queda en el aire. Salta cuando un rival llega a 8 studs. Tres por jugador, 45 s.
- `Cluster` («Racimo»): la explosión inicial daña y rompe el mapa. Suelta ocho trozos que solo dañan.
- `Chiquita` («Bananas»): la apertura no hace nada. Suelta cinco bananas de 75 de daño, y cada una rompe el mapa.
- `Sniper` («Francotirador»): mata de un tiro, recarga de 3 s y zoom fuerte con el ratón frenado en proporción. Hay que apuntar 0,5 s; soltar antes cancela. Los demás ven el láser (`Effects/Laser.luau`), cuya dirección publica el servidor en `WeaponAim`.
- `Fragments` en `Config/Combat.luau` permite que cualquier arma suelte trozos. `Mine.Float` hace flotar una mina.
- Las cuatro salen en paquetes y ocupan las ranuras 8, 9, 0 y - de las pruebas libres.

**Decisiones del usuario:** hacer esta tanda. Racimo, bananas y mina flotante siguen su descripción. El tiempo de apuntado, el láser visible y los valores son de Claude Code, por validar.

**Errores y soluciones:** trozos y bananas acababan a 50 studs y casi no acertaban → salían demasiado rápido → se bajó su velocidad; ahora se abren entre 17 y 23 studs.

**Probado** en Studio con dos clientes locales:
- Daño a un rival a 6, 14 y 22 studs de la explosión: racimo 29–63, 0–20 y 0–10; bananas 41–86, 19–84 y 0–23.
- Sobre un techo destruible de 60×36: el racimo abre un solo hueco aunque sus ocho trozos caigan encima; las cuatro bananas que cayeron en él abrieron más del triple de superficie, y la apertura inicial no rompió nada.
- La mina flotante se queda quieta y salta con el rival.
- Francotirador con ratón: mata de un tiro, cancela si se suelta pronto y respeta la recarga. El rival ve el láser. El campo visual y el ratón vuelven a su valor.
- Las bananas predichas no se duplican en el cliente.
- StyLua, Selene y Rojo.

**Pendiente:** equilibrio en una ronda real, latencia, táctil y mando; el zoom no frena la cámara en esos dos. Modelos y sonidos provisionales.

## 30/12/2026 — Misil roto, bazuca, cañón de mano y mina (Claude Code)

**Implementado:**
- `Broken` («Misil roto»): cuatro misiles al azar en un cono de 35°. La semilla los hace iguales en cliente y servidor.
- `Bazooka` («Bazuca»): cohete lento con algo de caída, radio 18 y cráter `Large` de 18 studs.
- `HandCannon` («Cañón de mano»): bala instantánea de 60 con retroceso de 80 studs/s, que sirve para saltar.
- `Mine` («Mina»): se pega a la primera superficie, se arma en 0,8 s y salta cuando se acerca un rival. Vuelve a caer si pierde el apoyo. Máximo tres por jugador y 60 s de vida. Las explosiones cercanas la detonan. En pruebas libres también la activa quien la puso.
- `Projectiles.luau` admite varios proyectiles por disparo, caída en cohetes y objetos a la espera. Cráteres nuevos `Small` y `Large`.
- Las cuatro salen en paquetes y están en las ranuras 4 a 7 de las pruebas libres. La barra se encoge en pantallas pequeñas.

**Decisiones del usuario:** hacer esta tanda. Todos los valores, que la mina se pegue a paredes y las explosiones en cadena son de Claude Code, por validar.

**Errores y soluciones:** tres minas juntas lanzaban a 208 studs de altura → los empujones se sumaban sin límite → `MaxLaunch` de 150 studs/s para explosiones y retroceso.

**Probado** en Studio con un jugador y con dos clientes locales:
- Daño en impacto directo: cañón 60, bazuca 95, mina en vuelo 77. Mina pisada: 68.
- Salto con el cañón: 17 studs, sin perder vida.
- La mina ignora a su dueño durante la ronda, salta con el rival, se pega a la pared y cae si esta desaparece. Se ve verde para el dueño y roja para el rival.
- 48 cohetes en 4 s sobre una casa: el paso del servidor no pasa de 19 ms.
- StyLua, Selene y Rojo.

**Pendiente:** equilibrio en una ronda real, latencia, táctil y mando. La mina con un compañero de equipo no se probó. Modelos y sonidos provisionales; la mina no suena al armarse.

## 30/12/2026 — Paquetes de armas y catálogo (Claude Code)

**Implementado:**
- `src/server/Round/Pickups.luau`: durante la ronda aparecen paquetes en los puntos `PickupSpawn`. El primero a los 6 s, después uno cada 12–20 s, tres a la vez como máximo y nunca dos veces seguidas en el mismo punto. El servidor sortea el contenido y se lo da al jugador más cercano.
- `src/shared/Arsenal.luau`: en la partida se lleva el misil y una sola arma de paquete. Fuera, las tres sin límite.
- Munición en `Simulation/Combat.luau`. Al vaciarse se vuelve al misil. Se pierde al morir.
- Cliente: `Effects/Pickup.luau` (caja y aviso «?» que se ve a través de las paredes) y `UI/WeaponBar.luau` con munición y nombre de lo recogido.
- Valores en `Config/Pickups.luau`: granada ×3 y escopeta ×6.
- Catálogo completo en `GDD.md` 5.1.

**Decisiones del usuario:**
- Explicó Shotgun, Gatling Gun, Cluster Bomb, Chiquita Bomb, Broken Missiles, Floating Mine, Acid y Chainsaw. El ácido necesita diseño propio.
- Fuera Bat, Sickle y Teleport Orb.
- Las armas que matan al instante entran: unas exigen precisión y otras solo aparecen en paquetes, sin poder equiparlas fuera del mapa.
- Tiempos, munición y la regla de una sola arma de paquete son de Claude Code, por validar.

**Errores y soluciones:** el aviso «?» con `BillboardGui.AlwaysOnTop` no aparecía en las capturas de Studio → no se aclaró si es un límite de la captura → se dibuja en el HUD.

**Probado** en Studio con dos clientes locales y con un jugador:
- Dos jugadores sobre el mismo paquete: se lo lleva el más cercano.
- Disparos con el ratón: gasta munición, el último tiro hace daño y vuelve al misil al recargar.
- Muerte, límite de tres y limpieza al acabar la ronda. Teclas 1, 3 y Q.
- StyLua, Selene y Rojo.

**Pendiente:** ritmo y munición en una ronda real, latencia, táctil y mando. Sin sonido al recoger. Repartir las armas entre equipables y solo de paquete, y crear la selección previa a la partida.

## 30/12/2026 — Colina y puntuación (Claude Code)

**Implementado:**
- `src/server/Round/Hill.luau`: un punto por segundo para el equipo que está solo en la zona, sin sumar más por tener más jugadores. Con rivales dentro queda en disputa y nadie suma. Los muertos no cuentan.
- La ronda acaba al llegar a 100 puntos o al agotarse el tiempo. `RoundState` publica `Hill`: vacío, `Blue`, `Red` o `Contested`.
- Cliente: `Effects/Hill.luau` tiñe la zona (blanca, color del equipo o amarilla en disputa). `UI/RoundHud.luau` añade el estado de la colina y una barra hacia la meta.
- Valores `Goal` y `PointTime` en `Config/Round.luau`.

**Decisiones del usuario:** guardar equipos y ronda, y seguir con la colina. La meta de 100 y el ritmo son de Claude Code, por validar.

**Errores y soluciones:**
- El marcador del gancho tapaba el aviso de la colina → su límite superior baja a 96 px.
- La zona libre, cian, se confundía con el equipo Azul → el cliente la pinta de blanco.

**Probado** en Studio con un servidor y hasta cuatro clientes (`StudioTestService:ExecuteMultiplayerTestAsync`), moviendo a los personajes desde el servidor:
- Control, disputa, salida, muerte dentro de la zona y límite del radio. Llegar a 100 termina la ronda (marcador adelantado a 98).
- Lo que faltaba de equipos y ronda: reparto 1-1, dos entradas a mitad de ronda que dejan 2-2, contorno de color y victoria por abandono aunque el rival fuera ganando.
- Misil disparado con el ratón: 64 de daño a un rival y nada a un compañero.
- StyLua, Selene y Rojo.

**Pendiente:** jugar una ronda real entre personas, latencia, táctil y mando. Sin probar los grupos de Roblox (`PartyId`). El empate se queda en empate, sin prórroga.

## 30/12/2026 — Equipos y ronda (Claude Code)

**Implementado:**
- `src/server/Round/RoundService.luau`: fases Espera, Cuenta atrás, Ronda y Resultados; equipos Azul y Rojo; reaparición propia (`CharacterAutoLoads` desactivado). Publica el estado en atributos de `ReplicatedStorage.RoundState`.
- Reparte los equipos por igual y mantiene juntos a los grupos de Roblox si no pasan de la mitad de la partida. Quien entra tarde va al equipo con menos jugadores. Si un equipo se vacía, gana el otro.
- Plataforma `JoinPad` («JUGAR») junto a la aparición: solo entra en la partida quien la pisa, y sigue en las rondas siguientes. El resto del greybox queda libre para pruebas.
- `TeamSpawn` pasa a ser `SpawnLocation`, con 3 s de protección.
- El mapa se reconstruye al empezar y al acabar. `Destruction.reset()` también recoloca las cajas sueltas.
- `WeaponPath.hostile`: quien está fuera de la ronda no daña a quien juega, ni al revés.
- Cliente: `UI/RoundHud.luau` (marcador, tiempo y avisos), `Effects/TeamOutline.luau` (contorno del color del equipo) y cámara orientada hacia donde apunta la aparición.
- Valores en `Config/Round.luau`: 240 s de ronda, 10 s de cuenta atrás, 8 s de resultados, 4 s de reaparición y mínimo de 2 jugadores (1 en Studio).

**Decisiones del usuario:** empezar por equipos y ronda. La plataforma, la victoria por abandono y los valores que no salen del GDD son de Claude Code, por validar.

**Errores y soluciones:** se aparecía mirando de lado a la colina → la cámara nativa conserva su dirección anterior → se orienta en cada aparición.

**Probado** en Studio con un jugador, adelantando el reloj: entrada, cuenta atrás, aparición en la base con escudo, muerte, caída al vacío, resultado con el marcador forzado a 12-7, vuelta al centro y segunda ronda a cero. El mapa y las cajas se reconstruyen. Las reglas de daño entre equipos se comprobaron llamando a la función. StyLua, Selene y Rojo.

**Pendiente:** todo lo que exige dos jugadores: reparto, contornos, entrada tardía, abandono y daño real entre equipos. Aún no se puntúa, así que las rondas reales acaban en empate hasta que exista la colina. No hay forma de salir de la partida sin dejar el juego.

## 30/12/2026 — Escopeta (Claude Code)

**Implementado:**
- `Shotgun` en `Config/Combat.luau`: 9 perdigones de impacto instantáneo, 5° de dispersión y menos daño con la distancia. No rompe el escenario.
- `WeaponPath.pellets` reparte los perdigones con un patrón fijo que gira con el número de disparo. El cliente dibuja al instante los mismos rayos que resuelve el servidor, y `WeaponImpact` desaparece.
- `WeaponShots` cuenta los disparos de todas las armas desde `Simulation/Combat.luau`.
- Al preparar el tiro, el anillo muestra el tamaño real de la dispersión. Sonido provisional: la explosión incluida en Roblox, más aguda.

**Decisiones del usuario:** guardar la granada y seguir con la escopeta. Omitir las Dirtball. Los valores son de Claude Code, por validar.

**Probado** en Studio con un jugador en PC y maniquíes, con disparos reales:

| Distancia (studs) | 4 | 8 | 14 | 20 | 30 | 45 | 60 | 80 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Daño | 90 | 90 | 70 | 64 | 30 | 15 | 6 | 5 |

- Nueve trazas por disparo, sin duplicados. Machacar el botón da un disparo por segundo.
- El misil conserva la predicción y la numeración de disparos.
- StyLua, Selene y Rojo.

**Pendiente:** varios jugadores, latencia, mando y táctil. No se ha escuchado el sonido. Modelo provisional.

## 30/12/2026 — Granada y cambio de arma (Claude Code)

**Implementado:**
- `Simulation/Rockets.luau` pasa a ser `Projectiles.luau`, común a misiles y granadas. La carpeta del mundo es `Workspace.Projectiles`.
- Granada: rebota dentro de la simulación, sigue la misma parábola que la guía y explota a los 3 s. Parpadea cada vez más deprisa (`Effects/Grenade.luau`).
- Cambio de arma en `Simulation/Combat.luau`, con 1, 2, Q o L1. Cambiar cancela el tiro preparado y no salta la recarga pendiente.
- `WeaponModel.luau` muestra el arma equipada; el servidor monta todos los modelos al aparecer. `UI/WeaponBar.luau` muestra las ranuras, que también son botones táctiles.
- `Loadout` en `Config/Combat.luau` define las armas y su orden. Sustituye a `DefaultWeapon`.

**Decisiones del usuario:** empezar por la granada y el cambio de arma. Los valores, las teclas Q y L1 y la recarga compartida son de Claude Code, por validar.

**Errores y soluciones:** la granada rodaba unos 60 studs tras tocar una pared → conservaba demasiada velocidad → rebote de 0,5 a 0,42 y fricción de 0,82 a 0,68.

**Probado** en Studio con un jugador, teclado y ratón:
- Lanzamiento real: explota a los 3,02 s y el cliente la predice sin duplicarla.
- 100 granadas en direcciones al azar: ninguna atraviesa el escenario y 86 están quietas al explotar.
- Daño a maniquíes: 57 a 3 studs, 40 a 7, 21 a 11 y 0 a 16. A uno mismo, unos 24 a 5 studs.
- Cráter si termina a menos de 9 studs de una pieza destruible.
- Cambio con 1, 2 y Q. Reaparición con el misil. El misil sigue cortando la casa.
- StyLua, Selene y Rojo.

**Pendiente:** varios jugadores, latencia, mando y táctil. Faltan sonidos de lanzamiento y rebote. El modelo es provisional.

## 30/12/2026 — Caída más rápida en vuelo (Claude Code)

**Implementado:** en `glide` de `PlayerMovement.luau`, gravedad distinta al subir (144) y al bajar (230), con tope de caída de 150 studs/s. La gravedad suave tras soltar el gancho solo actúa mientras se sube a más de 32 studs/s. Valores en `Config/Movement.luau`.

**Decisiones del usuario:** el jugador debe caer más rápido, porque parecía planear solo. Planear queda para Espacio. Los valores son de Claude Code, por validar.

**Errores y soluciones:** al soltar el gancho había hasta 1,05 s de gravedad suave también al bajar, con la caída limitada a 32 studs/s, y el vuelo normal usaba 144 frente a los 196 del lugar → la caída suave queda solo en el planeo manual.

**Probado** en Studio con entradas automáticas y un jugador:

| Caso | Antes | Ahora |
| --- | --- | --- |
| Sujetar 0,5 s: bajada | 0,75 s desde 18 studs | 0,35 s desde 16 |
| Sujetar 0,8 s: bajada | 0,83 s desde 33 studs | 0,40 s desde 22 |
| Sujetar 0,8 s y planear: bajada | 1,99 s desde 36 studs | 1,98 s desde 36 |

El circuito se completa con ritmo 800/250 ms (88 studs/s, altura 67) y la subida con gancho y Espacio llega a 99 studs.

**Validado por el usuario:** probó el cambio y lo ve mucho mejor.

**Pendiente:** los saltos tras soltar llegan menos alto. Sin probar el tope de 150, la distancia del impulso entre paredes, táctil, mando ni latencia.

## 30/12/2026 — Volar repitiendo el gancho (Claude Code)

**Implementado:** en `PlayerMovement.luau`, el impulso del gancho se gana con el tiempo. El tirón al enganchar se recarga en 0,9 s, o al tocar suelo o pared. El impulso y la gravedad suave al soltar piden 0,35 s de sujeción. El cable recoge con toda su fuerza a los 0,2 s. Los tres crecen al cuadrado. En el aire, el tirón vertical no pasa de la altura del ancla. Valores en `Config/Movement.luau`.

**Decisiones del usuario:** avisó de que se podía volar repitiendo el clic derecho. La solución sin espera entre ganchos y sus valores son de Claude Code, por validar.

**Errores y soluciones:** cada enganche fijaba al instante velocidad vertical y horizontal, soltar multiplicaba la velocidad por 1,065 y daba 1,05 s de gravedad suave, sin importar la duración → repetir clics era la forma más rápida de moverse. Con recarga lineal la altura se corrigió, pero el multiplicador seguía sumando hasta 113 studs/s → crecimiento al cuadrado.

**Probado** en Studio con entradas automáticas en el circuito de balanceo:

| Ritmo (sujetar/soltar) | Antes | Ahora |
| --- | --- | --- |
| 60/60 ms | 131 studs/s, altura 117 | 69 studs/s, altura 25 |
| 100/80 ms | — | 77 studs/s, altura 33 |
| 100/80 ms con Espacio | — | 49 studs/s, altura 39 |
| 300/150 ms | — | 107 studs/s, altura 67 |
| 800/250 ms | — | 83 studs/s, altura 92 |

En la torre de 100 studs, repetir clics subía a 134; ahora se cae o se aterriza arriba. La subida manteniendo gancho y Espacio llega igual a la cima. Raíz: 496 bytes de atributos.

**Pendiente:** que el usuario valide la sensación. Sin probar en táctil, mando ni con latencia.

## 30/12/2026 — Lanzamisiles y destrucción por corte recto (Claude Code)

**Implementado:**
- `Simulation/Rockets.luau`: vuelo, impacto y empuje dentro de la simulación, predichos por el cliente. Soltar disparo lanza el misil (`Combat.luau`). `Rocket` es el arma equipada y `Pulse` sigue en la configuración.
- `Weapons/ExplosionService.luau`: daño por distancia, empuje de cajas sueltas y aviso del efecto visual, solo en el servidor.
- `Destruction/Destruction.luau`: corte con `SubtractAsync` de las piezas `Destructible`, cola por pieza, límite de detalle y `reset()` para el inicio de ronda. En Studio se puede llamar con el evento `ServerStorage.ResetMap`.
- `Effects/Explosion.luau`: destello, humo, sonido, temblor y escombros locales. Los escombros no usan la física, para no provocar correcciones en el jugador.
- `build-greybox.luau`: una pieza por pared. De unas 300 piezas destruibles a 70.
- Valores en `Config/Combat.luau` y `Config/Destruction.luau`.

**Decisiones del usuario:** pasar al proyecto el corte recto con el lanzamisiles, con todo indestructible salvo lo marcado y dejando flotar lo que pierde apoyo. Los valores de daño, empuje, velocidad y recarga son de Claude Code, por validar.

**Errores y soluciones:**
- El jugador se quedaba clavado bajo un cráter → el impacto cae justo en la superficie y un redondeo elegía la celda de fuera, con 2 studs de fondo en lugar de 4 → el punto entra medio stud en la pared.
- Un misil atravesó un techo → un rayo que termina justo en una superficie no la detecta y el siguiente empieza dentro → cada tramo pisa 0,2 studs del anterior.
- El destello quemaba la imagen con la luz del greybox → menos brillo y tamaño.

**Probado** en Studio con un jugador, teclado y ratón:
- Disparo real: el cliente ve la explosión unos 130 ms antes del aviso del servidor y no se duplica.
- 100 de 100 misiles explotan en la superficie. Una pieza permanente queda intacta.
- Daño a maniquíes: 70 en impacto directo, 45 a 6 studs y 0 a 15. Salto con misil al suelo: 19 studs.
- Escalar hasta un cráter, entrar y seguir trepando. El gancho aguanta un corte a 24 studs en la misma pieza y se suelta si se corta su ancla.
- 120 misiles a 10 por segundo: paso del servidor de 19,3 ms como máximo, 250 triángulos en la pieza más cargada. `reset()` deja el mapa idéntico.
- StyLua, Selene y Rojo.

**Pendiente:** varios jugadores, latencia, táctil y mando. Fuego amigo y empuje entre equipos sin probar. Un escalón de 2 studs de fondo sigue siendo demasiado estrecho para subirse. Faltan sonido de disparo y reacción de las dianas. El modelo del arma es provisional.

## 30/12/2026 — Elección del método de destrucción (Claude Code)

**Implementado:** banco de pruebas desechable en otro lugar de Roblox (place `112205797357169`), con misil, efectos locales, medición y varios métodos. Nada de esto está todavía en el repositorio.

**Decisiones del usuario:**
- Usar las armas de Annelids como referencia para el arsenal. La primera es el lanzamisiles, para probar la destrucción.
- Método 5 del banco, "Recta": corte real con `GeometryService:SubtractAsync` y un cortador escalonado alineado con cada pared.
- Todo es indestructible salvo lo etiquetado `Destructible`. Lo que se queda sin apoyo sigue flotando.
- El movimiento nuevo le parece mucho mejor que el anterior.

**Medido** con 60 explosiones a 10 por segundo, un cliente en Studio. "Espera" es el tiempo hasta que aparece el hueco:

| Método | Espera p95 | Observaciones |
| --- | --- | --- |
| Bloques enteros | < 1 ms | Tosco |
| Cráteres por celdas de 2 studs | 1 ms | 150-285 piezas |
| Corte con esfera sobre ladrillos | 533 ms | Agujero demasiado perfecto |
| Rotura, cortador girado y piezas grandes | 118 ms | 1454 triángulos, 69 KB/s |
| **Recta, cortador en cuadrícula de 2 studs y piezas grandes** | **51 ms** | 296 triángulos, 17 KB/s |

La fractura con `FragmentAsync` tardó entre 0,4 y 1,1 s por disparo y se descartó.

**Errores y soluciones:**
- Los cortes tardaban hasta 0,6 s en ráfaga y poner una cola por pieza no lo mejoró → con `PreciseConvexDecomposition` el motor resuelve más o menos un corte por fotograma, sea cual sea el tamaño de la pieza → usar una pieza por pared en lugar de muchos ladrillos.
- Las primeras medidas salieron mezcladas → una tanda que superó el tiempo de espera seguía corriendo → repetir cada tanda aislada tras reiniciar Play.

**Probado:** huecos por los que pasa una caja de 4x5x2 studs en pared y techo de 3 studs (con Rotura), columnas permanentes intactas tras un impacto directo, y cliente a 60 FPS con 80 explosiones en unos 6 s (con Rotura).

**Pendiente:** pasarlo al proyecto con el lanzamisiles, rehacer las zonas `Destructible` del greybox con piezas grandes, limitar los triángulos por pieza y probar trepar y engancharse en bordes cortados, varios jugadores y móvil.

## 30/12/2026 — Origen del aviso del asset 203785492 (Claude Code)

**Errores y soluciones:** la consola mostraba `Asset type does not match requested type` → el plugin de Rojo precarga juntos sus iconos y el sonido de sus notificaciones ("Pop Close Sound"), y Studio pide ese sonido como imagen → no requiere cambios en el proyecto.

**Probado:** el ID no está en el repositorio ni en el place. De los plugins instalados, solo aparece en `Rojo.rbxm` (`Plugin.Assets`, usado por `Plugin.preloadAssets`). El registro de Studio muestra que se pide en formato de imagen y que también sale al abrir Studio, sin iniciar partida.

## 30/12/2026 — Límite de atributos y movimiento más libre (Claude Code)

**Implementado:**
- El estado de la simulación se reparte en tres instancias predichas: movimiento en `HumanoidRootPart`, pared y pose en `Humanoid`, arma en el modelo del personaje. `Simulation/init.luau` avisa en Studio si una pasa de 850 bytes.
- Paredes (`WallGrip.luau`): escalada sin límite de tiempo, desplazamiento lateral, salto hacia arriba sin soltarse, impulso hacia afuera según la dirección, impulso sin agarre previo y 0,25 s de margen tras soltarse. La velocidad de llegada continúa como subida.
- Gancho (`PlayerMovement.luau`): mantener Espacio recoge el cable. Cerca del ancla el jugador se agarra a esa pared; bajo un techo queda colgado. Tope vertical al soltar de 70 a 95 studs/s.
- Mira (`Aim.luau`): si el rayo central no encuentra anclaje, busca superficies a 2° y 4,5°.
- En táctil, el botón Planear se llama Subir mientras hay gancho.

**Decisiones del usuario:** poder moverse con libertad por el mapa trepando paredes, impulsándose en ellas y llegando a lugares altos con el gancho. Los valores y la tecla para recoger cable son decisiones de Claude Code por validar.

**Errores y soluciones:**
- La simulación se cortaba con `Attribute total payload exceeds 1024 bytes` → la raíz acumulaba movimiento, pared, arma, animación y unos 400 bytes del script `Animate` de Roblox → se repartió el estado. Coste medido por atributo: nombre + 6 + valor (número 8, Vector3 12, CFrame 48).
- Al recoger cable, el jugador rebotaba en la pared y no se agarraba → el filtro de retroceso lo rechazaba → no se aplica en la pared del ancla.
- Bajo un techo llegaba a 74 studs/s, chocaba y se soltaba → se frena al acercarse.

**Probado:** en Studio con un jugador y teclado: pared de 22 studs, torre de 100 (escalada, salto, lateral, impulso, gancho hasta la cima), balanceo entre anclajes, colgarse del techo, soltarse al eliminar el techo o la pared, disparo desde la pared y ayuda de la mira en un borde. Máximos medidos: raíz 608 bytes, Humanoid 384, modelo 195. Pasan StyLua, Selene y Rojo.

**Pendiente:** táctil, mando, varios jugadores y latencia con estos cambios. No se pueden doblar esquinas trepando. Sigue el aviso del asset `203785492`.

## 30/12/2026 — Movimiento contextual en paredes y bordes (Codex)

**Implementado.** `PlayerMovement` da prioridad a la cuerda. `WallGrip` interpreta dirección y salto, gestiona el tiempo de escalada y conserva parte del impulso lateral al saltar. `WallSurface` comprueba la cara, la mano, el techo y el espacio de llegada. `FlightPoses` y `FlightAnimation` combinan las poses R15 con el brazo del arma. Los ajustes están en `Config/Movement.luau`.

**Decisiones del usuario.** Usar los controles existentes para agarrarse, soltarse al retroceder, trepar, encadenar saltos y superar bordes. Conservar el gancho y el combate. Sin botones extra ni barra de energía. Son decisiones del prototipo los 19 studs/s durante 0,68 s, la pausa al soltar la dirección, el borde en 0,22 s y restringir los 5 s de espera a la última cara abandonada.

**Errores y soluciones.** El agarre anterior dependía de la mirada y la espera global impedía encadenar paredes. Ahora se usan dirección, normal y plano de salida. En la casa del sur, el impulso golpeaba el techo y cortaba el salto. Se limita la altura del arco con un barrido del cuerpo. Se repitió el salto de ida y vuelta sin tocar suelo. Una sesión de Studio perdió la entrada virtual al cambiar el foco al servidor. Se reinició Play y se repitieron las pruebas.

**Probado.** En Studio, paredes de 12, 17 y 22 studs sin gancho, salida a 26 studs/s, roce de lado, límite de escalada en la torre, pausa, caída al retroceder, saltos encadenados en pilares y casa, gancho con clic derecho y transición de agarre a gancho y disparo aéreo. Pulse se pudo preparar durante la escalada y mantener al superar el borde. En iPhone 13 simulado, ascenso de 22 studs y salto desde el agarre con controles nativos. Se restauró la configuración de Studio. Las consultas de apoyo en la torre dejaron de detectar suelo y pared al excluir los bloques `Destructible` del filtro. Pasaron StyLua, Selene y Rojo.

**Pendiente.** Probar con destrucción real durante la maniobra, varios jugadores, latencia y dispositivos físicos. Sigue el aviso previo del asset `203785492`.

## 30/12/2026 — Disparo, zoom y trayectoria (Codex)

**Implementado.** Pulse muestra una guía al mantener Disparar y tira al soltar. Un toque permite disparar rápido. `Simulation/Combat.luau` gestiona pulsación, ventana aérea y cadencia. `WeaponPath.luau` comparte el cálculo entre la vista previa y `WeaponService.luau`. El servidor determina el impacto y el daño. `Effects/Weapon.luau` dibuja la guía y `Effects/Flight.luau` combina el zoom con la cámara de vuelo. Se actualizaron la entrada táctil, la pose del brazo y `Config/Combat.luau`.

**Decisiones del usuario.** Retirar el botón de apuntar, acercar la cámara al enemigo según el arma y dibujar la trayectoria prevista. Annelids sirve de referencia por la variedad del armamento. Mantener para preparar, soltar para disparar y los ajustes de 6° y 9° son decisiones del prototipo.

**Errores y soluciones.** Rojo estaba desconectado. Se inició el servidor, se verificaron las 237 piezas de la arena frente al archivo local y se conectó VAIVEN. El punto de impacto era difícil de ver en móvil. Se sustituyó por un anillo de tamaño constante y se reforzó el trazo.

**Probado.** En Studio, tiro rápido, disparo al soltar, cancelación con Alt, Q libre, zoom de 70° a 61° en diana y recuperación, diana de 25 studs, 25 de daño al dummy R15 y secuencia de gancho, suelta, tiro aéreo y nuevo gancho. En iPhone 13 simulado, disparo con un dedo y giro con otro, zoom sobre diana y fin de la ventana aérea al mantener pulsado. Se comprobó el cálculo de un arco de prueba contra el suelo. Pasaron StyLua, Selene y la compilación de Rojo.

**Pendiente.** Mando físico, prueba entre jugadores con latencia y armas con tiempo de vuelo. Solo Pulse está equipada. Persiste el aviso anterior del asset `203785492`.

## 29/12/2026 — Documentos de trabajo (Claude Code)

**Implementado:** `AGENTS.md` con las reglas comunes, `CLAUDE.md` que las importa, `MEMORY.md` con el contexto vigente y esta bitácora.

**Decisiones del usuario:** registrar en una bitácora lo implementado, lo decidido y los errores con su solución, y mantener aparte la memoria del contexto.

Primer commit del proyecto, en la rama local `desarrollo`.

**Configurado por el usuario:** autoguardado del place en la nube de Roblox.

## 29/12/2026 — Sistema de armas (Codex)

> Entrada escrita por Claude Code a partir del código. Faltan las decisiones del usuario y los errores de esa sesión; Codex puede añadirlos en una entrada nueva.

**Implementado:**
- Arma inicial `Pulse`, de impacto instantáneo, configurada en `src/shared/Config/Combat.luau`.
- Entradas y cadencia de disparo dentro de la simulación, en `src/shared/Simulation/Combat.luau`.
- Apuntado aéreo: 0,8 s con la gravedad al 15 % y 2 s de espera. Se cancela al disparar, aterrizar, usar el gancho o agarrarse a una pared.
- Resolución del disparo y daño solo en el servidor, en `src/server/Weapons/WeaponService.luau`.
- Trazo del disparo, mira e indicador de apuntado en `src/client/Effects/Weapon.luau`, y botones táctiles.
- Integración con el movimiento y con la pose del brazo.

**Probado:** pasa `stylua`, `selene` y `rojo build`. Claude Code no lo ha probado en Studio.

**Pendiente:** los disparos no afectan a los bloques `Destructible` ni a las dianas `WeaponTarget`.

## 29/12/2026 — Mapa de pruebas greybox (Claude Code)

**Implementado:** `scripts/build-greybox.luau` genera `maps/Greybox.rbxm` (603 piezas), que Rojo sincroniza en `Workspace.Greybox`. Zonas: arena con colina al norte, movimiento al oeste, armas al este, y destrucción y física al sur.

**Decisiones del usuario:** crear un mapa greybox para probar física, armas y otras mecánicas iniciales.

**Errores y soluciones:**
- Lune no guardaba el mapa → la propiedad `Font` de `TextLabel` no se admite al exportar → se usa `FontFace`.
- El mapa no aparecía en `Workspace` → Rojo no recargó `default.project.json` → se reinició `rojo serve`.
- Las etiquetas salían duplicadas → quedó una copia del mapa en `ServerStorage.Maps`, de la configuración anterior → se eliminó.
- No se distinguían los bloques de un muro → todos tenían el mismo rojo → se alternan dos tonos.
- `character_navigation` del MCP no movía al personaje aunque respondía "Success" → causa sin determinar → se probó con `user_keyboard_input`.

**Probado:** el gancho conecta en el primer anclaje, se sube a pie a la colina, `HillZone` detecta al jugador y las cajas sueltas quedan estables. Sin probar: el circuito de balanceo completo y las paredes.

## 29/12/2026 — Sistema de movimiento (Codex)

> Entrada escrita por Claude Code a partir del código. Faltan las decisiones del usuario y los errores de esa sesión; Codex puede añadirlos en una entrada nueva.

**Implementado:**
- Simulación con Server Authority a 60 Hz en `src/shared/Simulation/init.luau`.
- Gancho con balanceo, liberación con impulso y planeo, en `PlayerMovement.luau`.
- Agarre y salto desde pared, con 5 s de espera, en `WallGrip.luau`.
- Puntería con asistencia hacia los anclajes `SwingTarget`, en `src/client/Input/Aim.luau`.
- Poses y efectos de vuelo, en `FlightAnimation.luau`, `FlightPoses.luau` y `src/client/Effects/Flight.luau`.
- `src/server/SwingCourse.luau`: recorrido temporal que no se genera si ya hay un mapa en `Workspace`.

## 29/12/2026 — Subida de assets y Server Authority (Claude Code)

**Implementado:** `.env` y `.env.example`, y `scripts/upload-asset.sh` para subir imágenes, audio y modelos por Open Cloud.

**Decisiones del usuario:** usar una clave de API propia guardada en `.env`, y Server Authority para el movimiento y el gancho.

**Errores y soluciones:**
- La clave devolvía 403 → solo tenía el permiso `asset.package` → el usuario añadió `asset` con lectura y escritura.

**Probado:** la clave está activa y con los permisos correctos. No se ha hecho ninguna subida real.

## 29/12/2026 — Estructura inicial (Claude Code)

**Implementado:** estructura de carpetas, `default.project.json`, herramientas fijadas en `rokit.toml`, `selene.toml`, `stylua.toml`, `.gitignore` y `README.md`. Rojo conectado a Studio.

**Decisiones del usuario:** usar Rojo y controlar Studio por MCP.

**Probado:** los scripts de servidor y cliente arrancan en una partida.

**Pendiente:** la consola muestra un aviso sobre el asset `203785492`, que no está en el código del repositorio.
