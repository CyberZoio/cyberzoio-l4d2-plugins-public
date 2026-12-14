# [L4D1/2] Lockdown System (`l4d2_cyberzoio_lockdown_system`)

Dynamic end-saferoom door lockdown system for **Left 4 Dead 1 & 2**: locks the saferoom door until the team assembles and triggers a timed unlock event with horde waves, optional Tank spawns (*Tank Demolition*), anti-farm protection, door anti-spam, and an outside-slay countdown.

## Credits
- **Original Authors:** cravenge, Harry
- **Editor / Translation & Adaptation:** CyberZoio
- **Version:** `6.1-2024/12/28`
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks` (SM built-in) + `left4dhooks`, `multicolors`, `spawn_infected_nolimit` (third-party)

## Changes from Original
- Based on original version `6.1` (cravenge & Harry), modified with the new `lockdown_system_l4d_outside_slay_close_door` ConVar (default `1`) to automatically close and permanently lock the end saferoom door when the outside slay timer expires.
- Packaged with reviewed translations (`l4d2_cyberzoio_lockdown_system.phrases.txt`).

## Features
- **Timed End-Saferoom Unlock:** requires a configurable percentage of alive survivors near the door to start opening, with Random, Slow-Opening (*Improved*), or Default modes.
- **Horde Waves & Tank Demolition:** spawns horde mobs and Tanks before/during/after door opening, plus an *Anti-Farm* lock while a Tank is alive on the field.
- **Outside Slay Countdown:** slays stragglers who stay outside the saferoom after the timer expires (`lockdown_system_l4d_outside_slay_duration`) and automatically closes/locks the door.
- **Anti-Spam & Door Glow:** prevents bots from toggling the door, limits door re-opens, enforces open/close cooldowns, and highlights locked/unlocked doors with configurable RGB glow.

## Commands
*This plugin has no chat/console commands; it runs automatically on the end saferoom door and via `addons/sourcemod/data/l4d2_cyberzoio_lockdown_system.cfg`.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_lockdown_system.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `lockdown_system_l4d_enable` | `1` | Enable (`1`) or disable (`0`) the plugin. |
| `lockdown_system_l4d_type` | `0` | Lockdown mode: `0` = Random, `1` = Improved (slow opening), `2` = Default. |
| `lockdown_system_l4d_duration` | `100` | End saferoom door opening duration (s). |
| `lockdown_system_l4d_percentage_survivors_near_saferoom` | `50` | Minimum percentage of alive survivors near the door to unlock (`0` = off). |
| `lockdown_system_l4d_mobs` | `5` | Number of horde waves to spawn (`-1` = infinite, `0` = off, max `15`). |
| `lockdown_system_l4d_tank_demolition_before` / `_after` | `1` / `1` | Spawn a Tank before and/or after the door opens. |
| `lockdown_system_l4d_opening_tank_interval` | `50` | Interval (s) to spawn Tanks while the door is opening (`0` = off). |
| `lockdown_system_l4d_anti-farm_duration` | `50` | Anti-Farm duration (s) keeping the door locked while a Tank is active. |
| `lockdown_system_l4d_outside_slay_duration` | `60` | Seconds after door opens before slaying players outside the saferoom (`0` = off). |
| `lockdown_system_l4d_outside_slay_close_door` | `1` | Automatically close and permanently lock the door when outside-slay ends. |
| `lockdown_system_l4d_teleport` | `1` | Teleport infected touching the inside of the door while opening (`type 2` only). |
| `lockdown_system_l4d_open_chance` | `2` | How many times survivors may reopen the door after closing (`0` = never, `-1` = unlimited). |
| `lockdown_system_l4d_spam_bot_disable` / `lockdown_system_l4d_prevent_spam_duration` | `1` / `3.0` | Block survivor bots from using the door and set anti-spam lock duration (s). |
| `lockdown_system_l4d_announce` / `lockdown_system_l4d_spam_hint` | `1` / `1` | Status announcements and hint showing who opened/closed the door. |
| `lockdown_system_l4d_count_hint_type` | `2` | Countdown display: `0` = off, `1` = Chat, `2` = Hint Box, `3` = Center text. |
| `lockdown_system_l4d_lock_glow_color` / `_unlock_glow_color` / `_glow_range` | `255 0 0` / `200 200 200` / `550` | RGB colors and range for locked/unlocked door glow. |

## Installation
1. Install required dependencies (`left4dhooks`, `multicolors`, `spawn_infected_nolimit`).
2. Copy `addons/` into your server's `left4dead2/` folder.
