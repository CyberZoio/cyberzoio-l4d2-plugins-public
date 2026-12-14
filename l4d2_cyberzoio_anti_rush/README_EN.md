# [L4D & L4D2] Anti Rush (`l4d2_cyberzoio_anti_rush`)

Plugin for **Left 4 Dead 1 & 2** that keeps the team together using accurate map *flow* distance: slows down, drains health from, or teleports rushers and slackers back to the group.

## Credits
- **Original Author:** SilverShot ([AlliedModders #322392](https://forums.alliedmods.net/showthread.php?t=322392))
- **Editor / Translation & Adaptation:** CyberZoio
- **Version:** `1.26`
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks` (SM built-in) + `left4dhooks` (third-party)

## Changes from Original
- Based on original version `1.26` (SilverShot), modified with the new `l4d_anti_rush_bots` ConVar (default `0`) to ignore survivor bots in flow distance calculations so only human players are counted.
- Packaged with reviewed translations (`l4d2_cyberzoio_anti_rush.phrases.txt`).

## Features
- Accurate distance tracking based on **map flow distance** relative to the survivor group average.
- Independent actions for **rushers** (slowdown, teleport back, or health drain) and **slackers** (teleport forward or health drain).
- Configurable chat or Hint Box warnings, screen flash effects, and alert sound on health drain.
- Controls for finales (including L4D2 Gauntlet finales), active Tanks, bot inclusion/exclusion, admin flag immunity, and game-mode filtering.

## Commands
*This plugin has no chat/console commands; it runs automatically via ConVars.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_anti_rush.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d_anti_rush_allow` | `1` | Enable (`1`) or disable (`0`) the plugin. |
| `l4d_anti_rush_bots` | `0` | `0` = ignore bots (human players only), `1` = include survivor bots. |
| `l4d_anti_rush_players` | `3` | Minimum alive survivors required for Anti-Rush to trigger (`>= 3`). |
| `l4d_anti_rush_modes` / `_modes_off` / `_modes_tog` | `""` / `""` / `0` | Game-mode filters (`0`=All, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge). |
| `l4d_anti_rush_finale` | `2` (L4D2) | Finale behavior: `0` = off, `1` = all finales, `2` = Gauntlet finales only. |
| `l4d_anti_rush_tanks` | `1` | Keep Anti-Rush enabled while Tanks are active (`1` = yes, `0` = no). |
| `l4d_anti_rush_flags` / `l4d_anti_rush_ignore` | `""` / `0` | Admin flags immune to Anti-Rush and whether they count in average distance. |
| `l4d_anti_rush_incapped` | `0` | Number of incapped survivors before ignoring them in calculations. |
| `l4d_anti_rush_type` | `1` | Rusher action: `0` = ignore (health drain only), `1` = slowdown, `2` = teleport back. |
| `l4d_anti_rush_type2` | `1` | Slacker action: `0` = ignore (health drain only), `1` = teleport forward to group. |
| `l4d_anti_rush_range_lead` / `l4d_anti_rush_range_last` | `3000.0` / `3000.0` | Flow distance (ahead / behind) before applying penalty (`0.0` disables slackers). |
| `l4d_anti_rush_warn_lead` / `l4d_anti_rush_warn_last` | `2500.0` / `2500.0` | Flow distance before warning the player. |
| `l4d_anti_rush_slow` | `75.0` | Maximum movement speed when slowed down. |
| `l4d_anti_rush_health` / `l4d_anti_rush_health2` | `0` / `0` | Health drained per second for rushers / slackers (`0` = off). |
| `l4d_anti_rush_flash` / `l4d_anti_rush_sound` | `1` / `player/neck_snap_01.wav` | Screen flash (`1`=red, `2`=white, `3`=black) and sound on health drain. |
| `l4d_anti_rush_text` / `_time` / `_warn_time` | `1` / `10` / `15.0` | Message display (`0`=off, `1`=chat, `2`=hint) and repeat intervals. |

## Installation
1. Install `left4dhooks`.
2. Copy `addons/` into your server's `left4dead2/` folder.
