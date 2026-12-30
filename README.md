# RopeRush (VAIVEN)

Juego de Roblox: acción arcade con gancho y escenarios destructibles.
El diseño está en [GDD.md](GDD.md).

- [MEMORY.md](MEMORY.md): estado actual y siguiente paso.
- [BITACORA.md](BITACORA.md): historial de implementaciones, decisiones y errores.
- [AGENTS.md](AGENTS.md): reglas para agentes. `CLAUDE.md` las importa.

## Puesta en marcha

```sh
rokit install   # instala rojo, lune, selene y stylua en las versiones fijadas
rojo serve      # sincroniza el repositorio con Studio
```

En Studio: pestaña **Plugins → Rojo → Connect** (`localhost:34872`).

## Estructura

| Carpeta | En Studio | Contenido |
| --- | --- | --- |
| `src/server` | `ServerScriptService.Server` | Weapons, Destruction, Pickup, Round, Objectives |
| `src/client` | `StarterPlayerScripts.Client` | Input, UI, Effects |
| `src/shared` | `ReplicatedStorage.Shared` | Config (balance) y Grapple |
| `maps/Greybox.rbxm` | `Workspace.Greybox` | Mapa de pruebas, generado por script |
| `assets` | No se sincroniza | Fuentes para subir a Roblox: models, images, audio |

El código se edita en el repositorio, no en Studio: Rojo sobrescribe los cambios hechos allí.

## Mapa de pruebas

El mapa se edita en `scripts/build-greybox.luau`, no en Studio, y se regenera con:

```sh
lune run scripts/build-greybox.luau
```

Los sistemas encuentran sus piezas por etiqueta de CollectionService: `Permanent`, `Destructible`,
`SwingTarget`, `PickupSpawn`, `HillZone`, `TeamSpawn` (atributo `Team`) y `WeaponTarget`.
El atributo `NoGrapple` impide enganchar el gancho.

## Subir assets

Copia `.env.example` como `.env` y pega una clave de Open Cloud con permisos `asset` Read y Write.

```sh
scripts/upload-asset.sh --check                  # comprueba la clave sin subir nada
scripts/upload-asset.sh assets/images/icono.png  # devuelve el rbxassetid
```

Necesita `curl` y `jq`.

## Comprobaciones

```sh
stylua --check src
selene src
rojo build -o build/VAIVEN.rbxl
```
