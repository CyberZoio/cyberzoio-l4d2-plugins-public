# [L4D & L4D2] xMas (`xMas`)

Christmas and New Year themed plugin for **Left 4 Dead** and **Left 4 Dead 2** featuring dense full-map outdoor snowfall, periodic holiday greetings, player-to-player holiday wishes (`/xmas`), and on-demand Christmas music (`sm_xmas_party`).

## Credits
- **Original Author:** raziEiL [disawar1], holiday greetings by Electr000999
- **Editor / Snowfall Rework & Translations:** CyberZoio
- **Version:** `2.0`
- **Dependencies:** SourceMod 1.12+, `sdktools` (built-in SM)

## Changes from Original (`1.6` → `2.0`)
- **Fixed outdoor areas missing snow:** the original plugin teleported `func_precipitation` to `vMins + vMax` (twice the map center), shifting the snow box off half the map, and set `m_vecMins`/`m_vecMaxs` *before* `DispatchSpawn` (which reset the bounds). The volumes now cover 100% of the map's world bounds (`m_WorldMins`/`m_WorldMaxs`) with padding.
- **Massive increase in snowflake density and visible area:**
  - Replaced the `.bsp` model with an invisible sprite (`materials/particle/snow.vmt` under `kRenderEnvironmental`) using `SOLID_BBOX` + `FSOLID_NOT_SOLID` (zero gameplay/physics collision). This allows `CSnowFallManager::StandingInSnowVolume()` to detect the player inside the volume and enable `SNOWFALL_AROUND_PLAYER` (full native emission rate around the player) instead of wasting >99% of spawn attempts across the entire map.
  - Automatically subdivides the map into a **3x3 to 5x5 tile grid** (9 to 25 `func_precipitation` entities, safely below the client's `MAX_SNOW_LIST = 32` limit), all marked `FL_EDICT_ALWAYS`. Tiles ahead along the player's view trigger `m_bRayParticles = true` (`CreateSnowParticlesRay`), filling the distant scenery up to 8192 units ahead while keeping indoor areas snow-free via sky traces.
- **Eliminated destruction race condition:** existing `func_precipitation` entities are killed first and the new grid is spawned after a short delay (`0.2s`/`0.3s`), preventing the client's `SnowFallManagerDestroy()` destructor from wiping out newly created snow.
- **New snow customization ConVars:** density (`xmas_snow_density`), min/max fall speed (`xmas_snow_minspeed`/`xmas_snow_maxspeed`), RGB color (`xmas_snow_color`), and optional `func_precipitation_blocker` removal (`xmas_snow_remove_blockers`).
- **New admin command:** `sm_xmas_snow_reload` to rebuild the snowfall grid on the current map without changing levels.
- **Modernization & translations:** rewritten in SourcePawn 1.12 (`#pragma newdecls required`), late-load support, timer handle leak fix, proper `#format` placeholders, and translations in `en`, `es`, `las`, `pt`, `pt_p`, and `ru`.

## Features
- Continuous, dense snowfall across all outdoor areas of every map (respecting ceilings/interiors).
- Periodic Christmas and New Year hint messages displayed to all players.
- Player-to-player greeting messages via `/xmas` with per-map anti-spam limits.
- Toggleable Christmas music for administrators (`sm_xmas_party`).

## Commands
- `sm_xmas <Name> "<Message>"` *(All players)* — Sends a holiday greeting to another player in chat and hint text.
- `sm_xmas_party` *(Admin / Kick)* — Toggles Christmas music for all players.
- `sm_xmas_snow_reload` *(Admin / Config)* — Immediately rebuilds the snowfall grid on the current map.

## ConVars (`cfg/sourcemod/l4d2_xMas.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `xmas_messages` | `1` | Enable (`1`) or disable (`0`) Christmas messages from phrases (periodic greetings, music notices, and `/xmas`). |
| `xmas_timer` | `300` | Interval in seconds to show holiday messages (`0` = disabled). |
| `xmas_msg` | `2` | Maximum greeting messages (`/xmas`) a player can send per map. |
| `xmas_snow` | `1` | Enable (`1`) or disable (`0`) snowfall. |
| `xmas_snow_fix` | `1` | Remove the map's original `func_precipitation` entities before spawning snow (`1` = yes). |
| `xmas_snow_remove_blockers` | `0` | Remove the map's `func_precipitation_blocker` entities (`1` = also snow under prop-only roofs/tents). |
| `xmas_snow_density` | `100` | Snowfall spawn density (`1`–`100`; `100` = maximum native rate). |
| `xmas_snow_minspeed` | `25.0` | Minimum snowflake falling speed (`5.0`–`200.0`). |
| `xmas_snow_maxspeed` | `45.0` | Maximum snowflake falling speed (`5.0`–`250.0`). |
| `xmas_snow_color` | `"255 255 255"` | Snowflake RGB color (e.g. `"255 255 255"` or `"220 235 255"`). |

## Installation
1. Copy the `addons/` folder into your server's `left4dead2/` directory.
2. Restart the server or change the map to generate `cfg/sourcemod/l4d2_xMas.cfg`.
