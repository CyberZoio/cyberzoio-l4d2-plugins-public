# [L4D2] CyberZoio Lift Music (`l4d2_cyberzoio_lift_music`)

SourceMod plugin for **Left 4 Dead 2** that plays random custom music on elevators and ferries across official and custom maps.

## Credits
- **Creator:** CyberZoio
- **Version:** `1.0.0`
- **Dependencies:** SourceMod 1.11 / 1.12 (`sdktools`, built into SourceMod)

## Features
- **Automatic elevator & ferry detection:** detects `func_elevator` and `func_tracktrain` entities across official (`c1m1_hotel`, `c1m4_atrium`, `c3m1_plankcountry`, `c4m2_sugarmill_a`, `c4m3_sugarmill_b`, `c6m3_port`, `c8m3_sewers`, `c8m4_interior`, etc.) and custom maps, with optional support for the `c5m4_quarter` parade float (`l4d2_cz_lm_floats`) and smart filtering that ignores bridges, doors, helicopters, and decorative props.
- **Playlist via `.txt` config:** add one track per line in `addons/sourcemod/configs/l4d2_cyberzoio_lift_music.txt` (path relative to `left4dead2/sound/`, with optional display name `path.mp3 | Song Name`).
- **No-repeat shuffle:** plays every track in the playlist randomly before repeating (`l4d2_cz_lm_no_repeat`).
- **3D spatial or 2D audio:** choose between 3D audio emitted from the elevator/ferry (`l4d2_cz_lm_spatial 1`) or 2D direct audio (`0`), with optional auto-stop on arrival (`l4d2_cz_lm_stop_on_arrival`).
- **Auto FastDL & live reload:** automatically adds custom tracks to `DownloadsTable` and supports hot-reloading the playlist with `sm_lm_reload`.

## Commands (Admin)
| Command | Flag | Description |
|---|---|---|
| `sm_lm_reload` (`!lm_reload`) | `ADMFLAG_CONFIG` | Reloads the music playlist from the `.txt` config live. |
| `sm_lm_list` (`!lm_list`) | `ADMFLAG_GENERIC` | Lists loaded tracks and detected elevators/ferries on the current map. |
| `sm_lm_test [number]` (`!lm_test`) | `ADMFLAG_GENERIC` | Plays a random track (or by index) for immediate testing. |
| `sm_lm_stop` (`!lm_stop`) | `ADMFLAG_GENERIC` | Immediately stops any playing lift music. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_lift_music.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d2_cz_lm_enable` | `1` | Enables (`1`) or disables (`0`) the plugin. |
| `l4d2_cz_lm_elevators` | `1` | Plays music on elevators and lifts (`1` = yes, `0` = no). |
| `l4d2_cz_lm_ferries` | `1` | Plays music on ferries (`1` = yes, `0` = no). |
| `l4d2_cz_lm_floats` | `0` | Also plays music on the `c5m4_quarter` parade float (`1` = yes, `0` = no). |
| `l4d2_cz_lm_volume` | `0.8` | Music volume (`0.0` to `1.0`). |
| `l4d2_cz_lm_spatial` | `1` | `1` = 3D spatial audio from elevator/ferry; `0` = 2D direct audio. |
| `l4d2_cz_lm_sound_level` | `85` | 3D audio attenuation level (`50` to `140`). |
| `l4d2_cz_lm_max_distance` | `0.0` | Max distance in 2D mode (`0.0` = all players hear it). |
| `l4d2_cz_lm_require_player` | `0` | `1` = only start if a living survivor is nearby; `0` = always when moving. |
| `l4d2_cz_lm_stop_on_arrival` | `1` | `1` = stop music on arrival; `0` = let track finish naturally. |
| `l4d2_cz_lm_no_repeat` | `1` | `1` = shuffle without repeats until full list plays; `0` = pure random. |
| `l4d2_cz_lm_announce` | `1` | Track announcement (`0` = off, `1` = Chat, `2` = Hint Text). |
| `l4d2_cz_lm_download_table` | `1` | Auto-add custom tracks to DownloadsTable / FastDL (`1` = yes, `0` = no). |
| `l4d2_cz_lm_config_file` | `l4d2_cyberzoio_lift_music.txt` | Playlist filename inside `addons/sourcemod/configs/`. |

## Installation
1. Copy the `addons/` and `cfg/` folders into your server's `left4dead2/` directory.
2. Place your `.mp3` or `.wav` tracks (44100 Hz) in `left4dead2/sound/...` (and FastDL) and list them in `addons/sourcemod/configs/l4d2_cyberzoio_lift_music.txt`.
3. Restart the server or load the plugin via `sm plugins load l4d2_cyberzoio_lift_music`.
