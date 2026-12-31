# VAIVEN — Game Design Document (GDD)

**Versión:** 0.1 · Preproducción  
**Fecha:** 30 de diciembre de 2026\
**Plataforma:** Roblox  
**Género:** Acción arcade multijugador, movilidad con gancho y destrucción de escenarios  
**Modo de lanzamiento:** Rey de la colina

> Este documento define la visión y el alcance inicial de VAIVEN. Las decisiones confirmadas guían el desarrollo; las propuestas y cifras de balance son hipótesis sujetas a pruebas. Actualizar el GDD cuando se aprueben cambios de diseño.

## 1. Visión

VAIVEN es un juego multijugador de acción en tercera persona, ambientado en escenarios tridimensionales destructibles con estética Roblox clásica de studs. Los jugadores compiten por un objetivo mientras se desplazan libremente, se balancean con un gancho y disputan paquetes de armamento que aparecen durante la partida.

La particularidad de VAIVEN es que el escenario y las rutas disponibles cambian conforme avanza la partida. La experiencia comienza con caminos y coberturas abundantes y puede terminar con terreno fragmentado, estructuras permanentes aisladas y jugadores desplazándose entre ellas mediante el gancho.

El proyecto se inspira en las mecánicas generales de los juegos arcade de combate sobre terrenos destructibles, incluido Annelids: Online Battle, pero tendrá sus propios mapas, reglas, interfaz, armamento ficticio, identidad visual y assets originales.

### 1.1 Objetivos del proyecto

- Crear un juego publicable con una carga artística reducida.
- Priorizar la diversión inmediata del movimiento, el combate y la destrucción.
- Conseguir rejugabilidad mediante la interacción entre jugadores, paquetes y cambios del terreno, en lugar de depender exclusivamente de numerosos mapas.
- Desarrollar sistemas reutilizables para futuros proyectos del estudio.
- Aprender el ciclo completo de publicación, promoción, mantenimiento y análisis de una experiencia de Roblox.

### 1.2 Pilares

1. **Movimiento divertido:** el gancho y el balanceo deben sentirse bien incluso en un mapa vacío.
2. **Destrucción significativa:** romper el terreno modifica las rutas y coberturas, no solamente la apariencia del escenario.
3. **Combate arcade:** armamento sencillo de entender, con comportamientos diferenciados.
4. **Objetivos claros:** disputar la colina es la prioridad; los paquetes ofrecen decisiones secundarias.
5. **Arte económico y coherente:** studs, geometría modular, avatares de Roblox y efectos procedurales.
6. **Rendimiento:** diseñar pensando en móviles y servidores multijugador desde el primer prototipo.

## 2. Decisiones de diseño confirmadas

| Sistema | Decisión |
| --- | --- |
| Perspectiva | 3D libre; sin restricciones de movimiento a un plano 2D. |
| Cámara | Aprovechar el comportamiento nativo de Roblox como punto de partida. |
| Movimiento distintivo | Gancho para desplazarse y balancearse por el escenario. |
| Disponibilidad del gancho | Ilimitado y accesible para todos los jugadores desde el inicio. |
| Combate | Basado en armamento; sin necesidad de un sistema complejo de habilidades personales. |
| Paquetes | Aparecen durante la partida y pueden entregar armamento especialmente interesante o poderoso. |
| Terreno | Destruible, con piezas que salen despedidas y desaparecen posteriormente. |
| Estructuras permanentes | Elementos indestructibles que conservan puntos de anclaje y rutas de movilidad. |
| Reaparición | Los jugadores reaparecen tras ser eliminados. |
| Modo inicial | Rey de la colina. |
| Estilo visual | Roblox clásico estilizado, studs y geometría simple. |
| Modos adicionales | Solo después de validar el primer modo y comprobar el alcance real del desarrollo. |

## 3. Ciclo central de juego

### 3.1 Ciclo de sesión

1. El jugador entra a un lobby con parkour para la espera, tablas de clasificación (victorias, eliminaciones y puntos en zona) y puestos con un círculo que abren el inventario, para equipar un arma, y la tienda, todavía sin hacer.
2. Se une a una partida disponible.
3. Aparece en el escenario con el gancho y armamento básico (equipamiento inicial propuesto).
4. Se desplaza por el mapa para disputar la zona de control.
5. Decide entre atacar, defender, buscar paquetes de armamento o tomar rutas alternativas.
6. Utiliza el gancho para atravesar obstáculos, recuperar posiciones y aprovechar los cambios del escenario.
7. Si es eliminado, reaparece y regresa al objetivo.
8. Termina la ronda, se muestran los resultados y el mapa vuelve a su estado inicial.
9. Comienza una nueva partida.

### 3.2 Decisiones durante la partida

- ¿Mantener la posición en la colina o ir por un paquete?
- ¿Utilizar el gancho para tomar una ruta rápida o un camino más seguro?
- ¿Modificar el terreno para abrir un atajo o conservar una plataforma útil?
- ¿Gastar un arma especial ahora o reservar su munición para otro momento?

Los paquetes deben beneficiar al jugador que se arriesga a buscarlos, pero no hacer irrelevante el objetivo principal.

## 4. Movimiento

### 4.1 Movimiento base

- Desplazamiento libre tridimensional con los controles habituales de Roblox.
- Salto y movimiento en el aire.
- Cámara en tercera persona, inicialmente nativa.
- Compatibilidad con teclado y ratón, pantalla táctil y, cuando sea viable, mando.

Los controles deben ser fáciles de aprender. El dominio del movimiento viene de combinar el gancho con el salto, las paredes y los bordes. La carrera lateral por paredes queda fuera del MVP.

### 4.2 Gancho

**Confirmado:** el gancho es ilimitado, común a todos los jugadores y constituye el elemento principal de movilidad.

Comportamiento propuesto para el prototipo:

- El jugador apunta a una superficie válida y activa el gancho.
- Se crea un punto de anclaje y una cuerda visible.
- El jugador conserva impulso y puede balancearse alrededor del punto.
- Puede soltar el gancho voluntariamente para continuar con su velocidad.
- Si una superficie destruible desaparece, el gancho se libera de forma segura.
- Las estructuras permanentes proporcionan anclajes incluso al final de la ronda.
- Mantener el salto con el gancho puesto recoge el cable: el jugador sube hasta el ancla, se agarra a su pared o queda colgado del techo.
- El impulso se gana sujetando el gancho. Repetir toques cortos no debe servir para volar ni superar a un buen balanceo.

Reglas todavía por definir mediante pruebas: alcance máximo, tiempo de lanzamiento, aceleración, control aéreo, longitud de la cuerda, reducción de longitud y posibles límites de frecuencia. Disponibilidad ilimitada no significa ausencia de límites técnicos ni de validación del servidor.

**Criterio de éxito:** desplazarse por un escenario de pruebas utilizando únicamente el gancho debe ser entretenido, intuitivo y suficientemente preciso antes de desarrollar los demás sistemas.

### 4.3 Paredes y bordes

- En el aire, avanzar hacia una pared sólida permite agarrarse. El gancho tiene prioridad. Un roce lateral durante el balanceo no activa el agarre.
- Mantener la dirección hacia la pared permite trepar sin límite de tiempo, y la dirección lateral desplaza por la cara. Soltar la dirección mantiene el agarre y pausa la subida. Retroceder suelta la pared.
- Pulsar salto avanzando hacia la pared lanza al personaje hacia arriba sin soltarse. Sin avanzar, lo impulsa hacia afuera y arriba, también si solo está junto a la pared. Puede encadenar otra pared o usar el gancho inmediatamente. El impulso vertical se adapta a la altura del techo.
- Al alcanzar un borde con intención de avanzar, el personaje sube y continúa la carrera si hay apoyo y espacio para el cuerpo. Si desaparece el apoyo, cae.
- Se puede preparar y disparar el arma en todo el recorrido. La pared y el gancho tienen prioridad sobre la caída lenta.
- El joystick y el salto táctil nativo tienen las mismas funciones. No se añaden botones ni barra de energía.

Valores de prototipo en `Config/Movement.luau`. La escalada va a 22 studs/s y superar un borde tarda 0,22 s. La cara que se suelta queda bloqueada 0,3 s.

## 5. Combate y armamento

El combate será arcade y estilizado, sin realismo innecesario. Se buscará que el armamento complemente el movimiento y la disputa territorial.

### 5.1 Armamento inicial

**Decisión de diseño.** El uso del arma activa un zoom suave hacia el objetivo y muestra la trayectoria prevista. Cada tipo de arma define su acercamiento y su trayectoria. Se usa un único control de disparo.

**Prototipo en pruebas.** Con Pulse, mantener el botón muestra la guía y soltar dispara. Un toque permite un tiro rápido. La guía termina en el primer obstáculo. La cámara se acerca más cuando la mira encuentra un enemigo o una diana. El jugador conserva el control de la dirección.

En el aire, la pulsación abre una ventana de 0,8 s al 15 % de gravedad y conserva el impulso horizontal. Disparar, aterrizar, engancharse o agarrarse a una pared termina esa ventana. El enfriamiento dura 2 s desde el cierre. Mantener el botón después permite seguir preparando el tiro con gravedad normal.

**Arsenal.** Se toman las mecánicas de Annelids, con nombres, modelos y valores propios. Dos categorías:

- **Equipables:** se eligen fuera de la partida. Todos empiezan con el misil, la Uzi y la granada; las demás se compran en la tienda.
- **Solo de paquete:** aparecen al azar en el mapa y no se pueden equipar fuera.

Las armas que matan de un golpe entran en el juego: unas exigen precisión y otras solo salen en paquetes. Falta repartir cada arma entre las dos categorías.

| Arma | Mecánica |
| --- | --- |
| Missile (hecha) | Vuela recto y explota al contacto. |
| Broken Missiles (hecha) | Como el misil, pero salen cuatro en direcciones aleatorias. |
| Bazooka (hecha) | Cohete con explosión grande. |
| Small Rockets (hecha) | Ráfaga de cohetes pequeños, de dos en dos. |
| Bouncing Rockets (hecha) | Igual, pero rebotan y pueden dañar a quien dispara. |
| Seeking Missile (hecha) | Persigue al enemigo más cercano. |
| Guided Missile | El jugador lo dirige en vuelo. |
| Shotgun (hecha) | Los proyectiles salen juntos y se dispersan con la distancia. |
| Uzi (hecha) | Balas débiles con mucha cadencia. |
| Gun, Machine Gun | Balas débiles con distinta cadencia y recarga. |
| Gatling Gun (hecha) | Minigun: muchas balas en una ráfaga larga. |
| Sniper Rifle (hecha) | Mata de un tiro. Láser de puntería. |
| Hand Cannon (hecha) | Una bala fuerte con mucho retroceso. |
| Snow Cannon | Hand Cannon de bolas de nieve, con menos retroceso. |
| Laser | Rayo que quema y atraviesa obstáculos. |
| Phaser | Rayos de energía. |
| Energy Ring | Daña y desvía proyectiles. |
| Freeze Ray | Congela al rival. |
| Grenade (hecha) | Rebota y explota a los 3 s. |
| Dynamite (hecha) | Explosión media a corta distancia. |
| Mine (hecha) | Se activa en el suelo y explota al pisarla. |
| Floating Mine (hecha) | Bomba que se queda flotando en el aire. |
| Cluster Bomb (hecha) | Granada de racimo. Solo la explosión inicial rompe el mapa; los trozos no. |
| Chiquita Bomb (hecha) | Racimo de bananas. La explosión inicial solo las dispersa; cada banana hace mucho daño y rompe el mapa. |
| Bomber | Suelta bombas en línea recta. |
| Nuclear Bomb | Arrasa casi todo el mapa. |
| Napalm (hecha) | Al poco de lanzarlo esparce llamas. |
| Molotov (hecha) | Fuego que también prende el gas. |
| Flamethrower (hecha) | Fuego a corta distancia. |
| Poison Gas (hecha) | Nube dañina e inflamable. |
| Acid (hecha) | Líquido que daña y se queda en el suelo: un frasco que deja un charco de 6 s. |
| Stun Grenade | Ciega sin hacer daño. |
| Axe | Se lanza en arco. Mucho daño a un solo rival. |
| Lightstick | Corto alcance, casi siempre mortal. |
| Chainsaw | Sierra giratoria que lanza proyectiles. |
| Bee Hive | Suelta abejas con daño continuo. |
| Nyan Taco | Rebota por el mapa y mata al tocar. |

Fuera del juego: Dirtball, Maximal Dirtball, Bat, Sickle y Teleport Orb.

Se añaden en tandas pequeñas y probadas. El lanzamiento no espera a tenerlas todas.

### 5.2 Paquetes de armamento

- Aparecen de forma periódica en posiciones distribuidas por el mapa.
- Los jugadores compiten por recogerlos.
- Su contenido puede ser aleatorio y ofrecer armamento especial con comportamientos más interesantes que los del equipamiento inicial.
- La aparición podrá indicarse mediante un efecto visual y sonoro.
- Prototipo: contenido oculto y al azar, munición limitada, una sola arma de paquete a la vez y pérdida al morir.

El sistema debe evitar que una sola posición o equipo monopolice todos los paquetes. Los puntos de aparición no deben quedar inaccesibles tras destruir el terreno y deben poder alcanzarse mediante varias rutas.

Los paquetes de partida son recompensas de jugabilidad, sin apuestas ni pago de Robux para obtenerlos.

### 5.3 Salud y reaparición

La reaparición durante la ronda está confirmada. La cantidad de salud, el tiempo de reaparición, el equipamiento conservado y una posible protección breve al reaparecer se ajustarán en las pruebas. Los puntos de reaparición deben mantenerse seguros y accesibles durante toda la partida.

## 6. Destrucción y diseño de mapas

### 6.1 Dos capas de terreno

| Categoría | Comportamiento | Ejemplos |
| --- | --- | --- |
| Destruible | Puede desaparecer o dividirse en fragmentos visuales. | Tierra, paredes, puentes, coberturas, plataformas y construcciones modulares. |
| Permanente | No desaparece durante la ronda. | Rocas, estructuras de hielo u otros elementos según el tema, pilares, puntos de anclaje, base de la colina y reapariciones. |

Las estructuras permanentes constituyen el esqueleto navegable del mapa. Deben distribuirse de manera que el gancho siga siendo útil incluso si se ha eliminado la mayor parte del terreno destruible.

La temática puede variar entre mapas sin alterar la regla fundamental. Las superficies permanentes deberán distinguirse visualmente de las destruibles mediante formas, colores o materiales coherentes.

**Mapas de ronda (hechos):** Torres de ácido, Cráter de magma, Archipiélago celeste, Fosa glacial, Astillero de grúas, Templo de la jungla, Fábrica de engranajes y Bastiones gemelos. Siguen las referencias de `assets/images/maps/`, con formas exageradas, pilares muy altos y grandes caídas.

Provisional, pendiente de validar jugando: el mapa cambia al azar en cada ronda; el ácido, el magma, el agua helada y el metal fundido dañan con el tiempo; caer al vacío elimina.

### 6.2 Evolución de la ronda

- **Inicio:** hay abundantes rutas terrestres, estructuras y coberturas.
- **Mitad:** aparecen aberturas, rutas alternativas y posiciones expuestas.
- **Final:** queda un escenario más fragmentado y el desplazamiento aéreo puede cobrar mayor importancia.

El mapa nunca deberá quedar en un estado que imposibilite alcanzar la colina, encontrar paquetes válidos o regresar a la partida después de reaparecer.

### 6.3 Efecto de destrucción

Cuando un bloque recibe daño suficiente:

1. El servidor determina la destrucción lógica y actualiza la geometría y las colisiones relevantes.
2. Los clientes muestran piezas que salen despedidas, partículas y efectos sonoros.
3. Los fragmentos decorativos desaparecen después de un intervalo corto.
4. El terreno destruido permanece eliminado hasta el reinicio de la ronda.

Los escombros puramente decorativos no deben afectar al resultado competitivo. El objetivo es transmitir una destrucción satisfactoria sin mantener cientos de objetos físicos activos ni sincronizar cada fragmento.

## 7. Modo inicial: Rey de la colina

### 7.1 Concepto

Los jugadores disputan una zona de control ubicada en el escenario. El control de la zona otorga puntuación. La destrucción modifica las rutas de acceso, y los paquetes de armamento crean incentivos para abandonar temporalmente el objetivo.

### 7.2 Reglas propuestas para el prototipo (no definitivas)

| Parámetro | Punto de partida para probar |
| --- | --- |
| Equipos | Dos equipos; probar inicialmente con hasta 3 jugadores por equipo. |
| Duración | 4 minutos por ronda. |
| Puntuación | Aumenta mientras un equipo controla la zona sin rivales presentes. |
| Zona disputada | La puntuación se pausa mientras ambos equipos están presentes. |
| Victoria | Gana el equipo que alcanza la meta de puntuación o tiene más puntos cuando acaba el tiempo. |
| Empate | Evaluar prórroga corta o resultado de empate. |
| Reaparición | 3–5 segundos, sujeto a balance. |
| Paquetes | Probar apariciones aproximadamente cada 15–25 segundos, con límites de cantidad. |

La base de la colina será permanente. Debe existir más de una ruta hacia el objetivo, incluso cuando se haya destruido gran parte del mapa. El número de equipos, la duración, la forma de puntuar y todos los valores numéricos deben validarse con jugadores antes de considerarse definitivos.

### 7.3 Posibles modos futuros

- Captura la bandera.
- La corona (reglas específicas pendientes).
- Duelo a muerte por equipos.
- Desafíos de movilidad o destrucción en solitario, únicamente si encajan en el proyecto.

No desarrollar estos modos de forma paralela al MVP. Diseñar sistemas compartidos de ronda, puntuación y objetivos para que sea posible agregarlos después.

## 8. Progresión y monetización

El alcance inicial es una experiencia multijugador divertida sin exigir progresión externa para participar de forma justa.

- Registrar resultados, como victorias y puntuaciones, cuando el modo principal sea estable.
- Posibles sistemas posteriores: monedas, cosméticos, personalización visual del gancho y variantes de estilo del armamento.
- El modelo definitivo de tienda, progresión persistente y monetización queda pendiente.
- No añadir un gacha de pago al MVP. Los paquetes del mapa se obtienen jugando y no requieren compras.
- Evitar que las compras permanentes otorguen ventajas competitivas decisivas.

La prioridad es validar el juego principal antes de dedicar tiempo a una economía extensa, múltiples monedas o contenido de pago.

## 9. Dirección artística y sonido

### 9.1 Arte

- Estética Roblox clásica de studs, colorida, modular y legible.
- Utilizar los avatares de los jugadores en lugar de diseñar un personaje propio con rig complejo.
- Construcciones basadas principalmente en primitivas y piezas reutilizables.
- El Misil aprobado marca el estilo del arsenal. Formas de juguete, colores planos y siluetas distintas que se reconocen en movimiento. Las piezas móviles comunican cuándo un arma se prepara, dispara y vuelve a estar lista. El gancho tiene prioridad sobre la mano.
- La Molotov marca el estilo de los efectos: dibujos planos de tres o cuatro tintas saturadas, contorno marcado y animación a golpes. La onda deja libre el centro y se expande hasta el radio de daño. Cada arma conserva su color y sus piezas.
- Usar partículas, brillos, colores y fragmentación visual para resaltar los efectos.
- Mantener contraste entre elementos permanentes, terreno destruible, paquetes y objetivos.
- Reutilizar el mismo mapa y paleta modular para el prototipo.

La estética debe ayudar a comprender el juego. Un escenario sencillo puede resultar atractivo con buena composición, iluminación, escala y consistencia cromática.

### 9.2 Audio y feedback

Priorizar efectos originales, licenciados o autorizados que permitan reconocer:

- Lanzamiento, conexión y liberación del gancho.
- Impactos y destrucción.
- Aparición y recogida de paquetes.
- Captura y disputa de la colina.
- Finalización de la ronda.

El tono es arcade, divertido y satisfactorio. Cada familia de armas tiene un sonido propio y los aciertos seguidos suben de tono. Durante la ronda suena música de fondo, por debajo de los efectos.

Evitar sobrecargar los móviles con efectos simultáneos. Los efectos visuales y de audio deben reforzar la jugabilidad, no ocultar información relevante.

## 10. Arquitectura técnica propuesta

**Tecnologías base:** Roblox Studio, Luau, Git y Rojo. El código se edita en el repositorio y Rojo lo sincroniza con Studio.

Separar responsabilidades para facilitar pruebas y futuras extensiones:

| Sistema | Responsabilidad |
| --- | --- |
| Movement / Grapple | Movimiento, anclaje, cuerda, impulso y liberación. |
| Weapons | Definiciones configurables, equipamiento, disparos y munición. |
| Destruction | Estado de las secciones, daño al terreno, reconstrucción y reinicio. |
| Effects | Escombros, partículas, efectos visuales y sonoros locales. |
| Pickup | Aparición, recogida y entrega de paquetes. |
| Round | Lobby, inicio, equipos, tiempo, reaparición y finalización. |
| Objectives | Zona de control, puntuación y condiciones de victoria. |
| UI | HUD, resultados, indicadores del objetivo y paquetes. |

### 10.1 Redes y seguridad

- **Confirmado:** se usa Server Authority de Roblox (`Workspace.AuthorityMode = Server`): el servidor simula y el cliente predice.
- El servidor controla el estado válido del mapa, daño, armas, munición, recogida de paquetes, reaparición, puntuación y resultados.
- El cliente gestiona entradas, cámara, HUD y efectos decorativos. Puede utilizarse predicción local cuando tenga sentido para la respuesta del movimiento, con validación adecuada.
- Validar solicitudes y evitar que el cliente decida por sí solo el daño, la destrucción, las recompensas o el resultado de una partida.
- Sincronizar el estado de la ronda para jugadores que se incorporen tarde.
- Garantizar que los mapas se reinicien sin conservar fragmentos, proyectiles ni conexiones de eventos de rondas anteriores.

### 10.2 Estrategia de optimización

Usar **corte recto sobre secciones ancladas grandes**, una por pared, con cortes en una cuadrícula de 2 studs. No construir un motor voxel universal como requisito del lanzamiento.

Si las pruebas demuestran que hace falta una destrucción más fina, evaluar por separado:

- Representación lógica por chunks o vóxeles.
- Agrupación de geometría contigua para reducir partes.
- Reutilización de instancias mediante pooling.
- Actualizaciones distribuidas y presupuestos máximos de operaciones por frame.
- Colisiones simplificadas y límites para los fragmentos decorativos.

Mantener las estructuras estáticas ancladas cuando no requieran simulación. Los fragmentos únicamente visuales se crearán localmente, tendrán una vida corta, no transmitirán daño y deberán contar con límites de cantidad y una opción de calidad reducida.

Medir antes de optimizar: FPS, memoria, tiempo de física, actividad del servidor y comportamiento de red, incluyendo dispositivos móviles. Como objetivo provisional, buscar una experiencia estable de al menos 30 FPS en un móvil representativo y 60 FPS donde el hardware lo permita; ajustar tras las pruebas reales.

Referencias técnicas de Roblox:

- [Performance optimization](https://create.roblox.com/docs/performance-optimization)
- [Improve performance](https://create.roblox.com/docs/performance-optimization/improve)
- [Collisions](https://create.roblox.com/docs/workspace/collisions)
- [Network ownership](https://create.roblox.com/docs/physics/network-ownership)

## 11. MVP y orden de desarrollo

El MVP es una versión jugable de principio a fin, no una versión completa de todas las ideas.

### Fase 1 — Laboratorio de movimiento

- [x] Crear un pequeño mapa de pruebas con estructuras permanentes.
- [x] Implementar el gancho ilimitado, balanceo y liberación.
- [x] Integrar agarre, escalada, salto de pared y ascenso de bordes.
- [x] Comprobar controles de escritorio y táctiles en Studio.
- [ ] Ajustar la sensación de movimiento antes de añadir contenido.

### Fase 2 — Destrucción y combate

- [x] Implementar secciones destruibles y estructuras permanentes.
- [ ] Implementar armamento básico y uno o dos efectos especiales.
- [ ] Mostrar fragmentos temporales y limpiar correctamente los efectos.
- [ ] Probar el gancho cuando desaparece la superficie de anclaje.
- [ ] Verificar el rendimiento bajo impactos repetidos y con varios jugadores.

### Fase 3 — Primera partida completa

- [x] Crear una arena estilo studs con una colina siempre accesible.
- [ ] Implementar Rey de la colina, puntuación y finalización de ronda.
- [ ] Implementar paquetes de armamento, salud y reaparición.
- [ ] Incorporar una entrada sencilla a la partida, HUD y pantalla de resultados.
- [ ] Reiniciar el mapa y permitir una segunda partida sin recargar manualmente el juego.

### Próximas tareas (31/12/2026)

- [ ] Definir la economía de la tienda: moneda, cómo se gana y precios.
- [ ] Mejorar el gancho.
- [ ] Probar y ajustar los ocho mapas.
- [ ] Plantear otros modos de juego.
- [ ] Añadir un sistema de votación en el lobby.
- [ ] Pulir el combate y el sistema de armas.

### Fase 4 — Validación y lanzamiento

- [ ] Realizar pruebas multijugador y en dispositivos móviles.
- [ ] Ajustar dificultad, duración, apariciones de paquetes y armamento.
- [ ] Medir y corregir problemas de rendimiento, red y seguridad.
- [ ] Añadir tutorial contextual breve e información clara de los controles.
- [ ] Preparar icono, miniatura, descripción y clips de jugabilidad.
- [ ] Publicar una primera versión y recopilar retroalimentación.

### Fuera del alcance para el lanzamiento

- Motor de destrucción universal con colapso estructural físicamente realista.
- Grandes mundos abiertos o generación procedural completa de mapas.
- Docenas de armas, modos o entornos.
- Habilidades de personajes complejas, rigs personalizados y sistemas extensos de animación.
- Tienda avanzada, gacha de pago, economía compleja y sistema de clasificación competitivo.

## 12. Criterios de aceptación antes de publicar

- [ ] El gancho es divertido sin necesidad de combate y sigue siendo utilizable al destruir gran parte del escenario.
- [ ] Los jugadores entienden el objetivo de Rey de la colina sin un tutorial largo.
- [ ] Los paquetes motivan el movimiento sin volver irrelevante la colina.
- [ ] No se producen estados donde la destrucción impida alcanzar el objetivo o reaparecer.
- [ ] La partida puede comenzar, avanzar, terminar y reiniciarse repetidamente.
- [ ] Los resultados y el terreno son coherentes entre los clientes y el servidor.
- [ ] El escenario y los escombros mantienen un rendimiento aceptable en pruebas reales.
- [ ] La experiencia gráfica y sonora es coherente con la estética studs.

## 13. Decisiones pendientes y registro de cambios

| Tema | Estado |
| --- | --- |
| Nombre comercial | VAIVEN adoptado como nombre de trabajo; disponibilidad de marca y nombre en Roblox no verificada. |
| Reglas específicas de la colina | Prototipo por validar: equipos, zona, puntuación y empate. |
| Configuración inicial de armas | Por validar; paquetes durante la partida confirmados. |
| Sensación del gancho | Ajustar mediante prototipos, no fijar valores por adelantado. |
| Tipo y granularidad de destrucción | Decidido tras medir: corte recto sobre piezas grandes, en pasos de 2 studs. |
| Progresión, tienda y monetización | De inicio, misil, Uzi y granada; las demás armas se compran. Faltan la moneda y los precios. |
| Otros modos de juego | Por plantear. |
| Votación en el lobby | Pedida. Falta concretar si se vota el mapa, el modo o ambos. |
| Número máximo de jugadores | Por determinar según rendimiento y diversión. |

### Cambios

- **31/12/2026.** Inventario para equipar un arma antes de la partida. De inicio, misil, Uzi y granada; las demás se compran. La tienda, donde se comprarán armas, queda como hueco en obras. Interfaz nueva con marcador líquido.
- **31/12/2026.** Lobby con parkour, tres tablas de clasificación y puestos de armas y tienda. Los menús quedan para después.
- **31/12/2026.** Aprobados la explosión y la estela del Misil como referencia para continuar con los efectos del arsenal.
- **31/12/2026.** El estilo dibujado de la Molotov pasa a ser la referencia de todos los efectos, en lugar del Misil.
- **30/12/2026.** Aprobado el modelo de Misil como referencia visual para las otras 21 armas, con prioridad al rendimiento.
- **30/12/2026.** Catálogo de armas con la mecánica de cada una, separadas en equipables y solo de paquete. Fuera Dirtball, Bat, Sickle y Teleport Orb.
- **30/12/2026.** Destrucción por corte recto sobre piezas grandes. Solo se rompe lo marcado como destruible y lo que pierde el apoyo sigue flotando. El arsenal toma como referencia las mecánicas de Annelids y empieza por el lanzamisiles.
- **30/12/2026.** Escalada libre, impulsos en pared y recogida de cable para llegar a lugares altos.
- **30/12/2026.** Se incorpora el movimiento contextual en paredes y bordes con los controles existentes.
- **30/12/2026.** El disparo integra el zoom por arma y la guía de trayectoria. Se elimina el control separado de apuntado.
- **29/12/2026:** Server Authority adoptado para el movimiento y el gancho.
- **29/12/2026:** Rojo adoptado para sincronizar el repositorio con Studio.
- **v0.1 — 29/12/2026:** visión inicial, decisiones confirmadas, modo Rey de la colina, alcance del MVP y estrategia técnica preliminar.

---

**Principio de desarrollo:** si una nueva funcionalidad no mejora el movimiento, la destrucción, el combate o la disputa del objetivo, no es una prioridad para la primera versión de VAIVEN.
