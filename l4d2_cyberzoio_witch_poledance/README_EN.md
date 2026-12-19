# [L4D2] Witch Poledance (`l4d2_cyberzoio_witch_poledance`)

SourceMod plugin for **Left 4 Dead 2** that creates a disco / Easter Egg show featuring the **Witch poledancing**, built using **100% native L4D2 assets** (no custom VPK or mandatory downloads required).

## Credits
- **Creator:** CyberZoio
- **Version:** `1.1.0`
- **Dependencies:** SourceMod 1.11 / 1.12 (`sdktools`, built into SourceMod)

## Features
- **Neon Disco Dance Floor (3x3 = 9 tiles or 2x2 = 4 tiles):** double-frame glowing neon squares with clockwise perimeter color wave animation (8 synchronized neon colors), staggered per tick to stay safely under Source Engine's 32 TempEntities/tick limit, with configurable transparency (`l4d2_poledance_floor_alpha`), per-tile glow sprites (`env_sprite`), and a dynamic center light (`light_dynamic`) cycling colors.
- **Poledance Pole + 4 Top Stage Spotlights:** straight metal pole (`models/props_pipes/hotel_pipe007.mdl`, plus 7 alternative pole models testable via command) and 4 lit stage spotlights (`models/props_fairgrounds/single_light.mdl`, skin 1) mounted on top with rotating colored volumetric beams (`beam_spotlight` in Magenta, Cyan, Lime Green, and Purple) and adjustable transparency (`l4d2_poledance_spots_alpha`).
- **Colored Low Fog / Smoke:** low-lying `env_smokestack` (`particle/SmokeStack.vmt`) at ~50% transparency (`alpha = 128`), color-synced with the dance floor.
- **Spinning Witch on the Pole:** calibrated pose and grip (`m_nSequence = 52`), orbiting smoothly around the pole with subtle vertical bobbing. Supports **Normal Witch** and **Bride Witch** (`witch_bride`), plus a live interactive in-game menu (`!poledance_menu`) to fine-tune X/Y/Z, Pitch/Roll/Yaw, animation sequence, frame, and model.
- **Looping 3D Ambient Music:** positional 3D audio emitted from the pole, configurable via `cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg` (supports custom `.mp3` or `.wav` with automatic FastDL and ships ready with native L4D2 `music/flu/jukebox/save_me_some_sugar_mono.wav`) and configurable loop duration (`l4d2_poledance_music_loop_time`).
- **Per-Map Saved Spawns + Custom Proximity Trigger:** save one stage position per map in `addons/sourcemod/configs/l4d2_cyberzoio_witch_poledance_spawns.cfg` using `!poledance_save` (or `!poledance_save <radius>` / `!poledance_save <X> <Y> <Z>`). Each map can define its own trigger volume — 3D box (`trigger_size`), custom radius (`trigger_distance`), custom trigger center (`trigger_origin`), and auto-stop distance (`trigger_autostop`) — or fall back to the global ConVars. Triggers on survivor proximity (`l4d2_poledance_trigger_enable "1"`) or spawns at round start (`"0"`).

## Commands (Admin — `ADMFLAG_GENERIC`)
| Command | Description |
|---|---|
| `!poledance` | Spawns the stage, lights, music, and Witch at your aim position. |
| `!poledance_del` | Removes the stage, effects, Witch, and stops music. |
| `!poledance_save [radius \| X Y Z]` | Saves the current stage (or aim) position for the current map, with optional trigger radius or box size. |
| `!poledance_unsave` | Deletes the saved spawn for the current map. |
| `!poledance_menu` | Opens the live X/Y/Z, rotation, animation, and frame calibration menu. |
| `!poledance_witch_info` | Prints all current Witch calibration values to chat and console. |
| `!poledance_music` | Toggles 3D ambient music. |
| `!poledance_spots` | Toggles the 4 top colored spotlights. |
| `!poledance_spot_skin <0\|1>` | Switches spotlight prop skin (`1` = lit). |
| `!poledance_smoke <0-255>` | Sets low smoke opacity (`128` = 50%, `0` = off). |
| `!poledance_disco` | Toggles floor color animation. |
| `!poledance_grid <2\|3>` | Switches between 2x2 (4 tiles) and 3x3 (9 tiles). |
| `!poledance_size <units>` | Sets tile spacing/size (default `30.0`). |
| `!poledance_tile <0-3>` | Switches floor tile base style (`0` = pure neon). |
| `!poledance_pole <1-8>` | Switches pole model (`1` = `hotel_pipe007.mdl`). |
| `!poledance_pole_z <units>` | Adjusts the pole Z height offset. |
| `!poledance_pole_rot <pitch> <roll>` | Adjusts the pole Pitch/Roll rotation. |
| `!poledance_witch_model` | Toggles between Normal Witch and Bride Witch. |
| `!poledance_anim <seq\|+\|->` | Changes Witch animation by sequence number, `+` (next), or `-` (previous). |
| `!poledance_anim_speed <rate>` | Sets Witch animation playback speed (`0.0` = frozen pose). |
| `!poledance_witch_dist <units>` | Adjusts Witch radial distance from the pole. |
| `!poledance_witch_side <units>` | Adjusts Witch tangential side offset on the pole. |
| `!poledance_witch_z <z> [bob]` | Adjusts Witch base Z height and vertical bobbing amplitude. |
| `!poledance_witch_speed <deg/s>` | Sets Witch orbit rotation speed around the pole. |
| `!poledance_witch_yaw <deg>` | Sets Witch Yaw orientation relative to the pole. |
| `!poledance_witch_rot <pitch> <roll>` | Adjusts Witch Pitch/Roll tilt on the pole. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d2_poledance_trigger_enable` | `1` | `1` = trigger on survivor proximity; `0` = spawn at round start. |
| `l4d2_poledance_trigger_distance` | `350.0` | Survivor proximity radius (units) to activate the event. |
| `l4d2_poledance_trigger_autostop` | `0.0` | Auto-stop distance when all survivors leave (`0` = stay active). |
| `l4d2_poledance_music_enable` | `1` | Enable (`1`) or disable (`0`) 3D ambient music. |
| `l4d2_poledance_music_path` | `music/flu/jukebox/save_me_some_sugar_mono.wav` | Music path relative to `sound/` (`.mp3` or `.wav`). |
| `l4d2_poledance_music_loop_time` | `297.0` | Loop duration in seconds (`0` = play once without looping). |
| `l4d2_poledance_music_volume` | `0.85` | Music volume (`0.0` to `1.0`). |
| `l4d2_poledance_music_level` | `75` | 3D sound attenuation level in dB (`60` short, `75` medium, `85` wide, `95` far). |
| `l4d2_poledance_music_download` | `1` | Auto-add `sound/<path>` to DownloadsTable for FastDL if file exists. |
| `l4d2_poledance_spots_enable` | `1` | Enable (`1`) or disable (`0`) the 4 top spotlights. |
| `l4d2_poledance_spots_z` | `125.0` | Height of the top spotlights in units. |
| `l4d2_poledance_spots_pitch` | `-75.0` | Pitch angle of the `single_light.mdl` props. |
| `l4d2_poledance_spots_alpha` | `64` | Spotlight beam transparency (`0` = invisible, `64` = 25%, `128` = 50%, `255` = max). |
| `l4d2_poledance_floor_alpha` | `64` | Disco floor lights and base transparency (`0` = invisible, `64` = 25%, `128` = 50%, `255` = max). |
| `l4d2_poledance_witch_model` | `0` | `0` = Normal Witch, `1` = Bride Witch (`witch_bride`). |
| `l4d2_poledance_witch_seq` | `52` | Witch animation sequence (`m_nSequence`). |
| `l4d2_poledance_witch_cycle` | `0.0` | Fixed frame (`0.0`–`1.0`) when `rate = 0.0`. |
| `l4d2_poledance_witch_rate` | `0.64` | Animation playback rate (`0.0` = frozen pose). |
| `l4d2_poledance_witch_dist` | `3.0` | Radial distance (X) from pole center. |
| `l4d2_poledance_witch_side` | `6.5` | Tangential side offset (Y) on the pole. |
| `l4d2_poledance_witch_z` | `18.0` | Base height (Z) on the pole. |
| `l4d2_poledance_witch_bob` | `5.0` | Vertical bobbing amplitude. |
| `l4d2_poledance_witch_speed` | `-48.0` | Orbit rotation speed (deg/s). |
| `l4d2_poledance_witch_yaw` | `164.0` | Yaw orientation relative to the pole. |
| `l4d2_poledance_witch_pitch` | `-7.0` | Witch Pitch tilt. |
| `l4d2_poledance_witch_roll` | `-14.0` | Witch Roll tilt. |

## Per-Map Spawns & Custom Triggers (`addons/sourcemod/configs/l4d2_cyberzoio_witch_poledance_spawns.cfg`)
Each map can define its own trigger volume using a **3D box (`trigger_size`)** or a **custom radius (`trigger_distance`)**, plus an optional offset center (`trigger_origin`) and per-map auto-stop distance (`trigger_autostop`). When omitted, the global ConVars are used.

```vdf
"PoledanceSpawns"
{
    "c6m2_bedlam"
    {
        "origin"            "1849.136719 4838.884766 -151.968750"
        "yaw"               "-0.040003"
        "trigger_size"      "500.0 300.0 160.0"
        "trigger_origin"    "1849.136719 4838.884766 -151.968750"
        "trigger_autostop"  "0.0"
    }
    "c5m4_quarter"
    {
        "origin"            "-885.457397 1798.152344 80.031250"
        "yaw"               "-178.831345"
        "trigger_distance"  "220.0"
    }
}
```
- **Priority:** `trigger_size` (AABB box `X Y Z` in units) → `trigger_distance` (radius in units) → ConVar `l4d2_poledance_trigger_distance`.
- **In-game command:** `!poledance_save` (keeps existing trigger), `!poledance_save 500` (saves radius), or `!poledance_save 400 250 150` (saves `X Y Z` box).

## Installation
1. Copy the `addons/` and `cfg/` folders into your server's `left4dead2/` directory.
2. *(Optional)* To use custom music, place your `.mp3` or `.wav` inside `left4dead2/sound/...` (and your FastDL) and update `l4d2_poledance_music_path` and `l4d2_poledance_music_loop_time` in `cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg`.
3. Restart your server or load the plugin via `sm plugins load l4d2_cyberzoio_witch_poledance`.
