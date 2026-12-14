# [L4D & L4D2] Rescue Vehicle Leave Timer (`l4d2_cyberzoio_rescue_vehicle_leave_timer`)

Plugin for **Left 4 Dead 1 & 2** that starts a countdown when the rescue vehicle arrives during a finale. When the timer expires, survivors who are not inside the rescue vehicle or rescue zone are executed (with optional L4D2 airstrike effects), preventing stalling at the finale.

## Credits
- **Original Author:** HarryPotter ([Steam Profile](https://steamcommunity.com/profiles/76561198026784913/)) — AirStrike effects based on Silvers' plugin (adjusted by SupermenCJ)
- **Editor / Fixes & Translation:** CyberZoio
- **Version:** `2.5-2026/7/23` (revised)
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks` (SM built-in) + `left4dhooks`, `multicolors` (third-party)

## Changes from Original
- **Critical rescue-zone detection fix (`c2m5_concert` and other maps):** replaced the legacy lookup (`vecAreaCenter[2] <= pos[2]`, which failed on brush triggers with `m_vecAbsOrigin` at `{0, 0, 0}` such as Dark Carnival Finale bleachers) with `FindRescueAreaTriggers()`, which ignores disabled triggers (`m_bDisabled != 0`), validates the area via `NAV_SPAWN_RESCUE_VEHICLE` at the true world-space center, and supports multiple active triggers.
- **Fail-safe protection against false team wipes:** if no active rescue trigger is found on the map, the plugin aborts the slay instead of killing all survivors.
- **Native `L4D_IsTouchingTrigger` (`left4dhooks`) support:** used as the primary touch check, keeping the gamedata `SDKCall` as a fallback.
- **Post-departure timer safety:** added `g_bFinalEnd`, `!g_bCvarAllow`, and `HasValidActiveRescueTrigger()` guards across countdown, airstrike, explosion, and slay timers to prevent slays after `finale_vehicle_leaving`.
- **Minor fixes:** fixed invalid Kill delay `"6.5.0"` to `"6.5"` on the F18 model entity and added a valid-entity check before `EmitSoundToAll` in bomb explosions.
- **Translations:** packaged with reviewed PT-BR, PT-PT, ES, and LAS translations (`l4d2_cyberzoio_rescue_vehicle_leave_timer.phrases.txt`).

## Features
- Automatic countdown on `finale_vehicle_ready` with escape time, announcement style, and airstrike effects configurable globally or per map in `addons/sourcemod/data/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`.
- Countdown display via chat, Hint Box, or center text with alarm sound.
- Optional L4D2 airstrike effects (F18 flybys, missiles, explosions, screen shake, and survivor vocalizations).
- Executes only survivors outside the active rescue vehicle/zone when time runs out.
- Game-mode activation filters.

## Commands
*This plugin has no chat/console commands; it runs automatically via ConVars and the per-map data file.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d_rescue_vehicle_leave_timer_allow` | `1` | Enable (`1`) or disable (`0`) the plugin. |
| `l4d_rescue_vehicle_leave_timer_modes` | `""` | Game modes where the plugin is enabled, comma-separated (empty = all). |
| `l4d_rescue_vehicle_leave_timer_modes_off` | `""` | Game modes where the plugin is disabled, comma-separated (empty = none). |
| `l4d_rescue_vehicle_leave_timer_modes_tog` | `0` | Game-mode bitmask (`0`=All, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge; add values together). |

## Per-Map Configuration (`addons/sourcemod/data/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`)
- `time`: escape countdown in seconds (`0` disables the plugin on that map, e.g., `c5m5_bridge`, `c7m3_port`).
- `announce_type`: countdown display mode (`0`=off, `1`=chat, `2`=Hint Box, `3`=center text).
- `airstrike_enable`: enable (`1`) or disable (`0`) L4D2 airstrike effects.

## Installation
1. Install `left4dhooks`.
2. Copy `addons/` into your server's `left4dead2/` (or `left4dead/`) folder.
