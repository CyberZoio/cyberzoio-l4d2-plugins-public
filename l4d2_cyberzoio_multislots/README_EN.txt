# [L4D(2)] CyberZoio MultiSlots & CreateSurvivorBot (`l4d2_cyberzoio_multislots` + `l4d2_cyberzoio_createsurvivorbot`)

Complete **5+ player** survivor slot management package for Left 4 Dead 1 & 2, handling unlimited survivor bot creation, join/takeover logic, starter loadouts, extra medkits, and team balance.

## Credits
- **Original Authors (MultiSlots Improved):** SwiftReal, MI 5, ururu, KhMaIBQ, HarryPotter
- **Original Authors (CreateSurvivorBot):** MicroLeo (port by Dragokas), Harry
- **Bug Fixes / Adaptation / Editor:** CyberZoio
- **Versions:** `l4d2_cyberzoio_multislots` (`7.4-2026/4/16`) | `l4d2_cyberzoio_createsurvivorbot` (`1.0h-2024/12/13`)
- **Dependencies:** SourceMod 1.12+, `sdktools`, `left4dhooks`, `multicolors`, `l4dtoolz` (with `+sv_setmax 31 -maxplayers 31`)

## Changes from Original
- Renamed to `l4d2_cyberzoio_multislots` and `l4d2_cyberzoio_createsurvivorbot` (including gamedata, translations, includes, and `.cfg`).
- Fixed multiple bugs:
  - Fixed `SharedPlugin` name in `l4d2_cyberzoio_createsurvivorbot.inc` so `#undef REQUIRE_PLUGIN` works properly.
  - Fixed `NumbersOfPlayersInSurvivorTeam()` counting `TEAM_SPECTATORS` instead of `TEAM_SURVIVORS`.
  - Fixed potential array out-of-bounds crash in `GetMeleeTable()` (`[32][32]` + bounds clamping + `g_iMeleeClassCount > 0` check).
  - Fixed runtime translation exceptions on `"Please wait to be revived or rescued"` (missing `{1:N}` argument in two calls).
  - Fixed crash detection in `Event_PlayerDisconnect` (`!= -1` instead of `> 0`).
  - Fixed `SaveObservers()` (`continue` instead of `return`), `HasIdlePlayer()` validating the idle client, `OnNextFrame()` skipping takeover on medkit failure, `SDKUnhook` client check, and `g_smSteamIDToOverserver` cleanup on `OnPluginEnd()`.
  - Removed hardcoded SteamID kick.

## Commands
| Command | Access | Description |
|---|---|---|
| `!join` / `!js` | Everyone | Join the Survivor team (takes over a free bot or spawns a new one within the limit). |
| `!muladdbot <amount>` | Admin (`ADMFLAG_ROOT`) | Manually add survivor bots. |

## Main ConVars (`cfg/sourcemod/l4d2_cyberzoio_multislots.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d_multislots_max_survivors` | `10` | Maximum total survivors allowed on the server. |
| `l4d_multislots_min_survivors` | `4` | Minimum survivors kept in game (overrides `survivor_limit`). |
| `l4d_multislots_spawn_survivors_roundstart` | `0` | If `1`, spawns extra survivor bots on round start up to `min_survivors`. |
| `l4d_multislots_saferoom_extra_first_aid` | `1` | Spawns extra medkits in the start saferoom for 5+ players. |
| `l4d_multislots_finale_extra_first_aid` | `1` | Spawns extra medkits on finale start for 5+ players. |
| `l4d_multislots_respawnhp` / `l4d_multislots_respawnbuffhp` | `80` / `20` | Permanent and buffer HP for newly spawned 5+ survivors. |
| `l4d_multislots_firstweapon` .. `fifthweapon` | `19/5/4/0/0` | Starter loadout slots for new 5+ survivors. |
| `l4d_multislots_respawn_invincibletime` | `3.0` | Spawn invincibility duration (seconds) after leaving safe area. |
| `l4d_multislots_no_second_free_spawn` | `0` | Reconnect spawn rule (`0` = free, `1` = dead after leaving safe area, `2` = always dead). |

*(All 23 ConVars are documented and pre-configured in `cfg/sourcemod/l4d2_cyberzoio_multislots.cfg`.)*

## Installation
1. Copy `addons/` and `cfg/` into your server's `left4dead2/` folder.
2. Make sure **Left 4 DHooks** and **L4DToolz** are installed (`+sv_setmax 31 -maxplayers 31`).
3. Restart the server or run:
   - `sm plugins load l4d2_cyberzoio_createsurvivorbot`
   - `sm plugins load l4d2_cyberzoio_multislots`
