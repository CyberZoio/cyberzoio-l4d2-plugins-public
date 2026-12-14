# [L4D & L4D2] xMas Snow (`l4d2_cyberzoio_xmas_snow`)

Lightweight SourceMod plugin for **Left 4 Dead / Left 4 Dead 2** that adds **full-map high-density snowfall** with configurable density, speed, and color, requiring zero custom downloads.

## Credits
- **Original Author:** raziEiL (`disawar1`)
- **Snowfall Rework / Adaptation:** CyberZoio
- **Version:** `2.0`
- **Dependencies:** SourceMod 1.12+, `sdktools` (built into SourceMod)

## Changes from Original
- **Full-map snowfall rework:** subdivides the map into a `3x3` to `5x5` grid of `func_precipitation` volumes (9 to 25 tiles, safely under the client's `MAX_SNOW_LIST = 32` limit) using `SOLID_BBOX` + `FSOLID_NOT_SOLID`, enabling both `SNOWFALL_AROUND_PLAYER` and `CreateSnowParticlesRay()` to cover both nearby areas and distant scenery up to 8192 units.
- **Destroy/create race fix:** separates removal of existing `func_precipitation` entities from spawning new ones via timer so the client destructor doesn't wipe newly created snow.
- **Snowfall-only focus:** removed all periodic Christmas messages, wish commands (`!xmas`), party music (`!xmas_party`), and translation files.

## Features
- Native full-map high-density snowfall with late-load support and automatic rebuild on round start.
- Optional removal of original map precipitation (`xmas_snow_fix`) and precipitation blockers (`xmas_snow_remove_blockers`).
- Live ConVar control for density, min/max falling speed, and snowflake RGB color.

## Commands (Admin — `ADMFLAG_CONFIG`)
| Command | Description |
|---|---|
| `!xmas_snow_reload` (`sm_xmas_snow_reload`) | Rebuilds the snowfall grid on the current map. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_snow.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `xmas_snow` | `1` | Enables (`1`) or disables (`0`) snowfall. |
| `xmas_snow_fix` | `1` | Removes the map's original `func_precipitation` entities before spawning snow. |
| `xmas_snow_remove_blockers` | `0` | Removes `func_precipitation_blocker` entities (`1` = also snow under prop-only roofs/tents). |
| `xmas_snow_density` | `100` | Snowfall spawn density (`1` to `100`, `100` = maximum native rate). |
| `xmas_snow_minspeed` | `25.0` | Minimum snowflake falling speed (`5.0` to `200.0`). |
| `xmas_snow_maxspeed` | `45.0` | Maximum snowflake falling speed (`5.0` to `250.0`). |
| `xmas_snow_color` | `255 255 255` | Snowflake RGB color (e.g. `255 255 255` or `220 235 255`). |

## Installation
1. Copy the `addons/` folder into your server's `left4dead2/` (or `left4dead/`) directory.
2. Restart the server or load the plugin via `sm plugins load l4d2_cyberzoio_xmas_snow`. The config file `cfg/sourcemod/l4d2_cyberzoio_xmas_snow.cfg` is generated automatically.
