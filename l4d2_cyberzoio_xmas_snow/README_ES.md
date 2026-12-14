# [L4D & L4D2] xMas Snow (`l4d2_cyberzoio_xmas_snow`)

Plugin ligero de SourceMod para **Left 4 Dead / Left 4 Dead 2** que añade **nevada de alta densidad en todo el mapa** con densidad, velocidad y color configurables, sin descargas obligatorias.

## Créditos
- **Autor Original:** raziEiL (`disawar1`)
- **Rework de la Nevada / Adaptación:** CyberZoio
- **Versión:** `2.0`
- **Dependencias:** SourceMod 1.12+, `sdktools` (nativo de SourceMod)

## Cambios respecto al Original
- **Rework completo de la nevada en todo el mapa:** subdivide el mapa en una cuadrícula `3x3` a `5x5` de volúmenes `func_precipitation` (9 a 25 bloques, por debajo del límite `MAX_SNOW_LIST = 32` del cliente) con `SOLID_BBOX` + `FSOLID_NOT_SOLID`, activando `SNOWFALL_AROUND_PLAYER` y `CreateSnowParticlesRay()` para cubrir tanto el entorno del jugador como el escenario lejano hasta 8192 units.
- **Corrección de condición de carrera al destruir/crear:** separa la eliminación de las entidades `func_precipitation` anteriores de la creación de las nuevas mediante un temporizador, evitando que el destructor del cliente borre la nieve recién creada.
- **Enfoque exclusivo en nieve:** se eliminó toda la lógica de mensajes periódicos, comandos de deseos (`!xmas`), música de fiesta (`!xmas_party`) y archivos de traducción.

## Características
- Nevada nativa de alta densidad en todo el mapa con soporte *late-load* y reconstrucción automática al iniciar cada ronda.
- Eliminación opcional de la precipitación original del mapa (`xmas_snow_fix`) y de bloqueadores de precipitación (`xmas_snow_remove_blockers`).
- Control en tiempo real de densidad, velocidad mínima/máxima y color RGB de los copos de nieve.

## Comandos (Admin — `ADMFLAG_CONFIG`)
| Comando | Descripción |
|---|---|
| `!xmas_snow_reload` (`sm_xmas_snow_reload`) | Reconstruye la cuadrícula de nieve en el mapa actual. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_snow.cfg`)
| ConVar | Por defecto | Descripción |
|---|---|---|
| `xmas_snow` | `1` | Activa (`1`) o desactiva (`0`) la nevada. |
| `xmas_snow_fix` | `1` | Elimina las entidades `func_precipitation` originales del mapa antes de generar la nieve. |
| `xmas_snow_remove_blockers` | `0` | Elimina las entidades `func_precipitation_blocker` del mapa (`1` = nieva también bajo techos/carpas de prop). |
| `xmas_snow_density` | `100` | Densidad de la nevada (`1` a `100`, `100` = máximo nativo). |
| `xmas_snow_minspeed` | `25.0` | Velocidad mínima de caída de los copos (`5.0` a `200.0`). |
| `xmas_snow_maxspeed` | `45.0` | Velocidad máxima de caída de los copos (`5.0` a `250.0`). |
| `xmas_snow_color` | `255 255 255` | Color RGB de los copos de nieve (ej.: `255 255 255` o `220 235 255`). |

## Instalación
1. Copia la carpeta `addons/` dentro del directorio `left4dead2/` (o `left4dead/`) de tu servidor.
2. Reinicia el servidor o carga el plugin con `sm plugins load l4d2_cyberzoio_xmas_snow`. El archivo `cfg/sourcemod/l4d2_cyberzoio_xmas_snow.cfg` se genera automáticamente.
