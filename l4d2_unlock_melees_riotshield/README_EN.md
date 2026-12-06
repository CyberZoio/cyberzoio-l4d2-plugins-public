# [L4D2] Unlock All Melees & Riot Shield (`l4d2_unlock_melees_riotshield`)

Full **SourceMod 1.12** port of the melee unlock VPKs, unlocking **all 14 Left 4 Dead 2 melee weapons — including the Riot Shield** — across all official and custom campaigns.

## Credits
- **Original Author (VPKs):** Doktor haus
- **SourceMod 1.12 Converter / Editor:** CyberZoio
- **Version:** `1.0.0`
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks` (SM built-in) + `l4d_info_editor` (third-party)

## Changes from Original
- Ported from the original VPKs (Doktor haus) to **SourceMod 1.12** via `l4d_info_editor` (100% server-side, no client VPK required).
- Added spawn randomization ConVars (`l4d2_umr_randomize_spawns`, `l4d2_umr_replace_all_spawns`), dedicated Riot Shield chance (`l4d2_umr_riotshield_chance`), and `!riotshield` / `!givemelee` commands.

## Features
- Unlocks all melee weapons (including the **Riot Shield**) on every campaign via `l4d_info_editor` with no client-side VPKs required.
- Automatically randomizes generic `any` `weapon_melee_spawn` entities across all unlocked melees — and optionally fixed spawns as well.
- Dedicated percentage chance for randomized spawns to become a **Riot Shield** (`l4d2_umr_riotshield_chance`).
- Admin commands to spawn a Riot Shield or any unlocked melee weapon on demand.

## Commands (`ADMFLAG_CHEATS`)
| Command | Description |
|---|---|
| `!riotshield` | Gives yourself a Riot Shield. |
| `!givemelee <melee_name>` | Gives yourself any unlocked melee weapon (e.g., `katana`, `fireaxe`, `riotshield`, `shovel`, `pitchfork`). |

## ConVars (`cfg/sourcemod/l4d2_unlock_melees_riotshield.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d2_umr_enable` | `1` | Enable (`1`) or disable (`0`) the plugin. |
| `l4d2_umr_melees` | *(14 melees)* | Semicolon-separated list (`;`) of melee weapons unlocked across all campaigns. |
| `l4d2_umr_randomize_spawns` | `1` | Randomize `any` `weapon_melee_spawn` entities across all unlocked melees. |
| `l4d2_umr_replace_all_spawns` | `0` | Also randomize fixed melee spawns (not just `any`). |
| `l4d2_umr_riotshield_chance` | `0` | Custom percentage chance (`1`–`100`) for randomized spawns to be a Riot Shield (`0` = equal weight). |

## Installation
1. Install the `l4d_info_editor` dependency.
2. Copy `addons/` into your server's `left4dead2/` folder.
