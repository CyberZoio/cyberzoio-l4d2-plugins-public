# [L4D2] Crazy Chargers (`l4d2_cyberzoio_crazychargers`)

Full **SourceMod 1.12** port of the *Crazy Chargers* VScript addon, making Chargers faster, difficulty-scaled, and able to steer freely while charging.

## Credits
- **Original Author (VScript):** Corøna
- **SourceMod 1.12 Converter / Editor:** CyberZoio
- **Version:** `1.0.0`
- **Dependencies:** SourceMod 1.12+, `sdktools` (SM built-in; no external dependencies)

## Changes from Original
- Fully ported from the original VScript addon (Corøna) to **SourceMod 1.12** (100% server-side, no client VPK/addon required).
- Added dedicated ConVars (`l4d2_cc_*`) with `AutoExecConfig` and built-in `!bhop` command.

## Features
- **Free Charge Steering:** Chargers can turn and chase survivors freely during a charge.
- **5 Built-in Preset Modes:** Normal, Insane, Versus Normal, Versus Crazy, and *Steering Only* (free turning without modifying game ConVars).
- **Optional Charge Resistance Removal:** disables Bot Charger damage resistance while charging (auto-enabled in Insane mode).
- **Auto-Bunnyhop (`!bhop`):** built-in auto-bhop toggle for players (auto-enabled in Insane mode or via ConVar).

## Commands
| Command | Access | Description |
|---|---|---|
| `!bhop` | All | Toggles personal Auto-Bunnyhop (when enabled by plugin/mode). |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_crazychargers.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d2_cc_enable` | `1` | Enable (`1`) or disable (`0`) the plugin. |
| `l4d2_cc_mode` | `0` | Preset mode: `0` = Normal (`ccharger`), `1` = Insane (`ccmut`), `2` = Versus Normal (`ccmutvs`), `3` = Versus Crazy (`ccmutvs2`), `4` = Steering Only (no cvar changes). |
| `l4d2_cc_unlock_steering` | `1` | Allow Chargers to turn and steer freely while charging (`1` = yes, `0` = no). |
| `l4d2_cc_remove_charge_resist` | `0` | Disable Bot Charger damage resistance while charging (`1` = yes, `0` = no). |
| `l4d2_cc_autobhop` | `0` | Enable Auto-Bunnyhop (`!bhop`) for players (`1` = yes, `0` = no). |

## Installation
1. Copy `addons/` into your server's `left4dead2/` folder.
2. Restart the server or run `sm plugins load l4d2_cyberzoio_crazychargers`.
