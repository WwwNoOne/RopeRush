# Memoria del proyecto

Contexto vigente para retomar el trabajo. El historial está en `BITACORA.md`.

**Última actualización:** 29/12/2026

## Dónde estamos

Fase 1 del GDD (movimiento) con base jugable, y fase 2 (destrucción y combate) empezada.

| Sistema | Estado | Dónde |
| --- | --- | --- |
| Gancho, planeo y agarre a pared | Implementado por Codex. Gancho probado en el greybox; pared y circuito completo, sin probar ahí | `src/shared/Simulation/PlayerMovement.luau`, `WallGrip.luau`, `src/shared/Grapple` |
| Animación de vuelo | Implementada por Codex | `src/shared/Simulation/FlightAnimation.luau`, `src/shared/FlightPoses.luau` |
| Armas | Implementado por Codex: arma `Pulse` y apuntado aéreo. Pasa lint y build; Claude no lo ha probado en Studio | `src/shared/Simulation/Combat.luau`, `src/shared/Config/Combat.luau`, `src/server/Weapons/WeaponService.luau`, `src/client/Effects/Weapon.luau` |
| Mapa de pruebas | Listo | `scripts/build-greybox.luau` → `maps/Greybox.rbxm` → `Workspace.Greybox` |
| Subida de assets | Script listo y clave con permiso `asset` de lectura y escritura. Ninguna subida real hecha | `scripts/upload-asset.sh` |
| Destrucción, paquetes, colina, rondas | Sin empezar. El mapa ya tiene las piezas etiquetadas | — |

## Controles actuales

| Acción | Teclado y ratón | Mando |
| --- | --- | --- |
| Gancho (mantener) | E o clic derecho | R2 |
| Planear | Espacio | A |
| Apuntar en el aire | Q | L2 |
| Disparar | Clic izquierdo | R1 |
| Liberar el cursor | Alt | — |

En táctil hay botones en pantalla.

## Datos útiles

- Place `74659026007805`, universo `10797116446`. `AuthorityMode` está en `Server`.
- El usuario configuró el autoguardado del place en la nube de Roblox.
- Git: el trabajo está en la rama local `desarrollo`, sin subir a GitHub.
- Rojo: `localhost:34872`. Si cambias `default.project.json`, reinicia `rojo serve`.
- Alcance del gancho: 195 studs. Carrera: 26 studs/s. Un salto normal cubre unos 14 studs.
- `Pulse`: 25 de daño, alcance 350, un disparo cada 0,24 s, sin fuego amigo.
- Etiquetas del mapa: `Permanent`, `Destructible`, `SwingTarget`, `PickupSpawn`, `HillZone`, `TeamSpawn`, `WeaponTarget`. Atributo `NoGrapple`.
- `assets/images/VAIVÉN_ Arena de ganchos.png` es la referencia visual y de HUD.

## Decisiones vigentes del usuario

- El código se sincroniza con Rojo.
- Server Authority para el movimiento y el gancho.
- Las pruebas de física, armas y mecánicas iniciales se hacen en un mapa greybox.
- Codex y Claude Code trabajan sobre el mismo repositorio, con bitácora y memoria compartidas.

## Por decidir

- **Tipo de arma básica:** `Pulse` impacta al instante, pero el GDD propone un lanzador de proyectiles.
- **Tecla Q:** la imagen de referencia la usa para el gancho; ahora apunta el arma.

## Pendiente

1. Probar las armas en la zona este del greybox.
2. Hacer que los disparos afecten a los bloques `Destructible`. Hoy solo dañan a personajes con Humanoid, así que tampoco las dianas `WeaponTarget` reaccionan.
3. Comprobar que el gancho se suelta al desaparecer su anclaje (techo destruible, zona sur).
4. Recorrer el circuito de balanceo y las paredes de 12, 17 y 22 studs. La de 22 quizá no se pueda subir.
5. Averiguar el origen del aviso de consola sobre el asset `203785492`.

**Siguiente paso propuesto:** probar las armas y empezar la destrucción por bloques.
