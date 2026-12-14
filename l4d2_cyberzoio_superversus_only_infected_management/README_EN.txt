# [L4D2] CyberZoio SuperVersus Only Infected Management (`l4d2_cyberzoio_superversus_only_infected_management`)

Streamlined, bug-fixed edition of **Super Versus Reloaded** focused **exclusively on Infected management** (infected limits, dynamic difficulty scaling for 5+ survivors, and extra SI bot spawning), without touching survivor bots, medkits, AFK/idle, or team menus.

## Credits
- **Original Authors (Super Versus Reloaded):** DDRKhat, Marcus101RR, Merudo, Foxhound27, Senip, RainyDagger, Shao
- **Adaptation / Bug Fixes / Editor:** CyberZoio
- **Version:** `2.6-infected`
- **Dependencies:** SourceMod 1.12+, `sdktools` (optional: Left 4 DHooks / Left 4 Downtown for `director_si_more` in Co-op; no gamedata `.txt` required)

## Changes from Original
- Removed all survivor and team management logic (survivor limits, survivor bot spawning/kicking, extra medkits, survivor respawn/weapons, idle/AFK fix, team menu, and `!join`/`!survivor`/`!infected`/`!spectate`/`!afk`/`!teams` commands).
- Removed gamedata dependency (`l4d_superversus.txt`).
- Fixed multiple bugs in the infected management code:
  - Fixed SI spawn queue clearing (`=` instead of `==`).
  - Replaced broken model-string `GetSiType()` with bounds-checked `m_zombieClass`.
  - Fixed swapped `z_versus_jockey_limit` and `z_versus_charger_limit` indices.
  - Fixed `Timer_SetTankHp` to use `userid` with full client/entity validation.
  - Fixed `SiSpawn()` to save and restore the real `m_lifeState` instead of a boolean.
  - Fixed timer leaks, queue reset across rounds, and added null-checks for all engine ConVars.

## Features
- Raises the infected limit (`l4d_infected_limit` → `z_max_player_zombies`, up to 24).
- Dynamically scales **Tank HP**, **Special Infected HP**, **common/horde sizes & intervals**, and **Co-op `MaxSpecials`** based on survivor count above 4.
- Spawns extra Special Infected bots in Versus/Scavenge when fewer infected players are present than `l4d_infected_limit`.

## Commands
*This plugin has no chat/console commands; it runs automatically via ConVars.*

## Main ConVars (`cfg/sourcemod/l4d2_cyberzoio_superversus_only_infected_management.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d_infected_limit` | `4` | Maximum infected limit (`4`–`24`). |
| `l4d_versus_si_more` | `1` | Spawn extra SI bots in Versus/Scavenge when below `l4d_infected_limit`. |
| `director_auto_difficulty` | `1` | Enable (`1`) or disable (`0`) dynamic infected difficulty scaling. |
| `director_tank_hpmulti` | `0.25` | Tank HP multiplier per extra survivor (`1 + multi * (survivors - 4)`). |
| `director_si_hpmulti` | `0.00` | SI HP multiplier per extra survivor. |
| `director_ci_multi` | `0.25` | Common infected & horde multiplier per extra survivor. |
| `director_si_more` | `1` | In Co-op, spawn +1 SI per extra survivor (requires Left 4 DHooks / Left 4 Downtown). |
| `director_si_more_delay` | `5` | Extra seconds added to `z_ghost_delay_max` for Versus SI bots. |
| `director_horde_timers` | `1` | Whether `director_ci_multi` also scales mob/special spawn intervals. |

*(All base Tank/SI HP and horde size/interval ConVars are also pre-configured in the `.cfg` file.)*

## Installation
1. Copy `addons/` and `cfg/` into your server's `left4dead2/` folder.
2. Restart the server or run `sm plugins load l4d2_cyberzoio_superversus_only_infected_management`.
