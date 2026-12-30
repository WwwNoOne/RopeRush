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
