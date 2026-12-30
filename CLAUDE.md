# Claude Code — VAIVEN (RopeRush)

@AGENTS.md
@MEMORY.md

## Específico de Claude Code

- Studio se controla con el MCP `roblox-studio`. Llama antes a `list_roblox_studios`: el `studio_id` cambia en cada sesión.
- Antes de tocar movimiento, armas o física, carga la guía `rbx-server-authority` con `get_roblox_skill`.
- Para mover al personaje en una partida usa `user_keyboard_input`; `character_navigation` responde "Success" pero no lo mueve en este proyecto.
