# Instrucciones para agentes — VAIVEN (RopeRush)

Fuente única de reglas para cualquier agente (Codex, Claude Code u otro). `CLAUDE.md` importa este archivo.

## Al empezar una sesión

1. Lee `MEMORY.md`: estado actual, pendientes y siguiente paso.
2. Lee las últimas entradas de `BITACORA.md`.
3. Consulta `GDD.md` si la tarea toca el diseño del juego.
4. Revisa `git status`: otro agente puede haber dejado cambios sin guardar. No los deshagas.
5. Si vas a usar Studio, arranca `rojo serve` y confirma que el plugin está conectado a `VAIVEN`.

## Al terminar un cambio

1. Pasa las comprobaciones (abajo) y prueba en Studio lo que afecte al juego.
2. Añade una entrada en `BITACORA.md` con su plantilla: qué se implementó, qué decidió el usuario, qué error apareció y cómo se resolvió.
3. Actualiza `MEMORY.md`: refleja el presente, así que corrige o borra lo que ya no sea cierto.
4. Si el usuario aprobó un cambio de diseño, actualiza `GDD.md`.

Distingue siempre lo probado de lo no probado. No atribuyas al usuario decisiones que no tomó.

## Comprobaciones

```sh
stylua --check src scripts
selene src
rojo build -o build/VAIVEN.rbxl
```

## Reglas de código

- El repositorio es la fuente de verdad. No edites scripts ni el mapa dentro de Studio: Rojo los sobrescribe.
- El proyecto usa Server Authority (`Workspace.AuthorityMode = Server`). La jugabilidad va en `src/shared/Simulation`, como un grupo registrado en `GROUPS` de `init.luau`.
- Dentro de la simulación: estado en atributos, tiempo con `time()`, sin esperas y sin efectos visuales. El código se vuelve a ejecutar en cada resimulación.
- Daño, munición, destrucción y puntuación los resuelve solo el servidor. El cliente envía entradas, nunca víctimas ni daño.
- Entradas con Input Action System, declaradas en `Actions` de cada grupo. No uses ContextActionService.
- Valores de balance en `src/shared/Config`.
- Localiza las piezas del mapa por etiqueta de CollectionService, no por nombre.
- Comentarios y textos en español.
- Las API de Roblox cambian: consulta la documentación o las guías del MCP de Studio antes de usarlas.

## Mapa de pruebas

Se edita en `scripts/build-greybox.luau` y se regenera con `lune run scripts/build-greybox.luau`.

## Mapas de ronda

Se editan en `src/server/Maps`, un módulo por mapa. No hay que regenerar nada: el servidor los construye en cada ronda.

## Sala de espera

Se edita en `src/server/Lobby/Layout.luau`, con las mismas piezas que los mapas de ronda.

## Assets y credenciales

- `scripts/upload-asset.sh --check` comprueba la clave; `scripts/upload-asset.sh <archivo>` sube el archivo.
- Confirma con el usuario antes de cada subida: publica contenido en su cuenta.
- Nunca muestres, copies ni subas a git el contenido de `.env`.

## Git

Haz commit o push solo cuando el usuario lo pida.
