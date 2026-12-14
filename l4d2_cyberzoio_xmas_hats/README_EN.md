# [L4D2] Santa Hats (`l4d2_cyberzoio_xmas_hats`)

SourceMod plugin for **Left 4 Dead 2** that attaches Santa hats to the heads of **survivors**, **special infected (including Tank)**, and **Witches**, featuring an individual per-player customization menu saved via cookies, Red/Blue color selection, and automatic protection against `ERROR` models.

## Credits
- **Plugin Creator:** CyberZoio
- **Santa Hat Model (B.M.O.C.):** Valve (Team Fortress 2) / Noel TF2 ([GameBanana #206125](https://gamebanana.com/mods/206125))
- **Version:** `1.5.3`
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `clientprefs` (SM built-in; no external dependencies)

## Changes from Original
- Original plugin created from scratch by **CyberZoio** (v1.5.3), using the B.M.O.C. model (Valve / Noel TF2) hex-relocated to `models/santahats/` with clean L4D2 `.vmt` materials (no TF2 proxies or path conflicts).
- Includes personal `!santahatmenu` saved via `clientprefs`, Red/Blue color selection, `SDKHook_SetTransmit` `ERROR` protection, automatic head-attachment fallback for Special Infected, and separate ConVars for Tank and Witch (disabled by default while under calibration).

## Features
- **Lightweight coverage:** attaches hats to survivors, special infected (with automatic head-attachment detection `eyes`/`forward`/`mouth`/`smoker_mouth`/`head` and calibrated scale for Tank, Boomer, Charger, and Jockey), and Witches — without touching common infected.
- **Personal `!santahatmenu`:** lets each player pick color (**Red** or **Blue**), adjust position (X/Y/Z), rotation (Pitch/Yaw/Roll), scale (`0.50`–`2.00`), toggle ON/OFF, or restore default — automatically saved in cookie (`l4d2_santa_hats_prefs`) for custom survivor skins.
- **Smart visibility:** hides your own hat in first person and hides hats while in Versus infected ghost mode, while remaining visible in third person and to other players.
- **Automatic `ERROR` protection:** queries `cl_downloadfilter` and `cl_allowdownload` and hides all hats via `SDKHook_SetTransmit` (and blocks commands) for players with custom downloads disabled.
- **Built-in FastDL registration:** automatically adds all 7 files (`models/santahats/` and `materials/models/santahats/`) to `AddFileToDownloadsTable` with no external `.txt` needed.

## Commands

### Players
| Command | Description |
|---|---|
| `!santahatmenu` / `!gorromenu` | Opens the personal adjustment menu (color, position, rotation, scale, toggle, and reset). |
| `!gorro` / `!santahat` | Quickly toggles your own Santa hat on/off. |

### Admins (`ADMFLAG_GENERIC`)
| Command | Description |
|---|---|
| `!santahatpos <x> <y> <z>` | Sets the global default position offset (default: `-1.0 0.0 -5.0`). |
| `!santahatang <pitch> <yaw> <roll>` | Sets the global default rotation (default: `-45.0 0.0 0.0`). |
| `!santahatscale <value>` | Sets the global default scale (default: `1.0`). |
| `!santahatinfo` | Displays default pos/ang/scale, active common count, `DownloadTable` status, and client download status. |
| `!santahatreload` | Recreates all active hats on the map. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_hats.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d2_santahat_enable` | `1` | Enable (`1`) or disable (`0`) the plugin. |
| `l4d2_santahat_survivors` | `1` | Attach hats to survivors (`1` = yes, `0` = no). |
| `l4d2_santahat_specials` | `1` | Attach hats to special infected (excluding Tank) (`1` = yes, `0` = no). |
| `l4d2_santahat_tank` | `0` | Attach hats to Tanks (`1` = yes, `0` = no). |
| `l4d2_santahat_witch` | `0` | Attach hats to Witches (`1` = yes, `0` = no). |
| `l4d2_santahat_skin_team` | `0` | `0` = default red (or player's chosen color), `1` = force blue on infected. |

## Installation
1. Copy `addons/`, `models/`, and `materials/` into your server's `left4dead2/` folder.
2. Upload the `models/` and `materials/` folders from `bz2 - fastdl files/` to the root of your FastDL server.
