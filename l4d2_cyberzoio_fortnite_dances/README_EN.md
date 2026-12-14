# [L4D1/L4D2] Fortnite Dances / Emotes (`l4d2_cyberzoio_fortnite_dances`)

SourceMod plugin that lets players perform Fortnite dances and emotes in **Left 4 Dead 1 & 2**, featuring third-person camera, synchronized music, interactive menu support, and admin commands.

## Credits
- **Original Authors:** Kodua, Franc1sco franug, TheBO$$, Aleexxx, Foxhound, nearly civilized, Ferks-FK, gvazdas
- **Editor / Adaptation & Packaging:** CyberZoio
- **Version:** `2.5.0`
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `adminmenu` (SM built-in) + `left4dhooks`, `colors` (third-party)

## Changes from Original
- Added automatic `cl_downloadfilter` and `cl_allowdownload` detection + `SDKHook_SetTransmit` (with late-load support) to hide dance models and block commands for players with custom downloads disabled (prevents `ERROR` models).
- Added `sm_emotes_block_nonhumanoid` ConVar to block emotes for Spitter, Jockey, and Charger in L4D2 (incompatible skeletons).
- Packaged with updated translations (`l4d2_cyberzoio_fortnite_dances.phrases.txt`) and FastDL-ready assets.

## Features
- Full dance and emote menu (`!emotes`, `!dance`) with synchronized audio playback.
- Random emote support (`!rdance`) and direct execution by ID (`!doemote <id>`).
- Automatic third-person camera while dancing, optional weapon hiding, and teleport back to starting position on end.
- Automatic L4D2 protection blocking incompatible skeletons (Spitter, Jockey, and Charger).
- Automatic FastDL registration for `models/player/kodua/fnemotes_nearlycivilized_v2.mdl` and sound files.

## Commands

### Players
| Command | Description |
|---|---|
| `!emotes` / `!emote` / `!dances` / `!dance` | Opens the dances and emotes menu. |
| `!rdance` | Performs a random dance. |
| `!doemote <id>` / `!dodance <id>` | Performs a specific emote by ID (`-1` to stop). |
| `!stopemote` / `!stopdance` | Stops the current dance. |

### Admins (`ADMFLAG_GENERIC`)
| Command | Description |
|---|---|
| `!setemotes <target> [id]` / `!setemote` / `!setdances` / `!setdance` | Forces a specific player to perform an emote (`-1` to stop). |
| `!danceall` | Forces all players on the server to dance. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_fortnite_dances.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `sm_emotes_sounds` | `1` | Enable (`1`) or disable (`0`) dance sounds (takes effect on next map). |
| `sm_emotes_cooldown` | `1.0` | Cooldown in seconds between dances (`0` or `-1` = no cooldown). |
| `sm_dances_admin_flag_menu` | `""` | Admin flag required to open the menu (empty = all players). |
| `sm_emotes_hide_weapons` | `1` | Hide player weapons while dancing (`1` = yes, `0` = no). |
| `sm_emotes_hide_enemies` | `0` | Hide enemy players while dancing (`1` = yes, `0` = no). |
| `sm_emotes_teleportonend` | `1` | Teleport player back to the exact starting position when finished. |
| `sm_emotes_speed` | `0.84` | Playback speed of dance animations. |
| `sm_emotes_block_nonhumanoid` | `1` | Blocks emotes for Spitter, Jockey, and Charger in L4D2. |

## Installation
1. Copy `addons/`, `models/`, and `sound/` into your server's `left4dead2/` folder.
2. Upload the `.bz2` files (model and sounds) to your FastDL server.
