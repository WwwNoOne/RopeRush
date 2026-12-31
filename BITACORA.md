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
