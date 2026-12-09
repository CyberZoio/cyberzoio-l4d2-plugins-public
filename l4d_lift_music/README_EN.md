# [L4D & L4D2] Lift Music (`l4d_lift_music`)

Plays configurable random music tracks while survivors are travelling inside official elevators or on the **Swamp Fever (`c3m1_plankcountry`)** ferry in **Left 4 Dead 1 & 2**.

## Credits
- **Original Author:** SilverShot (`https://forums.alliedmods.net/showthread.php?t=157267`)
- **Update / Fixes (SM 1.12 + c3m1 Ferry):** CyberZoio
- **Version:** `1.6.1`
- **Dependencies:** SourceMod 1.12+, `sdktools` (built into SM; no external dependencies)

## Changes from Original (`1.5` -> `1.6.1`)
- Added ConVars `l4d_lift_music_level` (default `120`, wider sound radius across elevators/ferry) and `l4d_lift_music_volume` (default `1.0`) with `AutoExecConfig`.
- Added support for the **ferry** in **Swamp Fever** (`c3m1_plankcountry`) using `ferry_tram_button_relay` (start), `ferry_tram` (3D sound emitter), and `ferry_tram_end_relay` (stop).
- Fixed SourceMod 1.12 compiler warnings (`tmrStart` missing explicit return value).
- Fixed `g_iElevator` initialization/reset to `INVALID_ENT_REFERENCE` (preventing unintended entity `0` / `worldspawn` targeting).
- Fixed music not stopping on `round_start`, `round_end`, `OnMapEnd`, or `OnPluginEnd`.
- Fixed potential duplicate hooks and overlapping music on multiple `round_start` events.
- Fixed `c6m3_port` elevator detection to specifically target `generator_elevator`.
- Fixed premature consumption of `OnReachedTop` / `OnReachedBottom` hooks.
- Increased track path buffer size to `PLATFORM_MAX_PATH` and ignored comment lines (`//`, `;`, `#`) in the config file.

## Supported Maps
- **L4D2:** `c1m1_hotel`, `c1m4_atrium`, `c3m1_plankcountry` (ferry), `c4m2_sugarmill_a`, `c4m3_sugarmill_b`, `c6m3_port`, `c8m4_interior`.
- **L4D1:** `l4d_hospital04_interior`, `l4d_vs_hospital04_interior`.

## Commands
*This plugin has no chat/console commands; it operates automatically.*

## ConVars (`cfg/sourcemod/l4d_lift_music.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d_lift_music_version` | `1.6.1` | Lift Music plugin version. |
| `l4d_lift_music_level` | `120` | Sound level in dB controlling the audio radius (`0` = global/no attenuation, `75` = original default, `100`–`140` = wide radius). |
| `l4d_lift_music_volume` | `1.0` | Music playback volume (`0.1` to `1.0`). |

## Configuration (`addons/sourcemod/data/l4d_lift_music.cfg`)
Add one sound path per line (relative to the `sound/` folder, up to 32 tracks). Lines starting with `//`, `;`, or `#` are ignored.

## Installation
1. Copy `addons/` into your server's `left4dead2/` (or `left4dead/`) directory.
2. Edit `addons/sourcemod/data/l4d_lift_music.cfg` with the desired music paths.
3. Restart the server or reload the plugin.
