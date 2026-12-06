# [L4D2] CyberZoio Server Optimizer (`l4d2_cyberzoio_server_optimizer`)

Performance and *edict*-reduction plugin for **Left 4 Dead 2** servers. Strips non-essential physics junk props, static ragdolls, breakable window glass, and non-essential rotating doors directly from the map *Entity Lump* during `OnMapInit` (before entities ever spawn), while **preserving 100% of Tank hittables, saferoom doors, rescue closets, and map events**.

## Credits
- **Creator:** CyberZoio
- **Version:** `1.2.0`
- **Dependencies:** SourceMod 1.12+, `sdktools` (SM built-in) + `entitylump` (third-party)

## Changes from Original
- Original plugin created from scratch by **CyberZoio** (not forked from another plugin).
- Evolved to v1.2.0 with pre-spawn `EntityLump` stripping, safety whitelists for Tank hittables, saferoom/rescue/locked doors, and event glass, plus inspection commands (`!czopt_stats`, `!czopt_aim`, `!czopt_near`).

## Features
- **Pre-spawn Entity Lump Stripping (`OnMapInit`):** saves edicts and CPU from map load without having to kill entities after spawn.
- **Smart Gameplay Preservation:** automatically keeps Tank hittables (cars, forklifts, etc.), alarm/event glass (such as `c1m3_mall`), saferoom doors, rescue closet doors, locked doors, and event-linked entities.
- **Admin Inspection Tools:** commands to view stripped entity statistics and inspect any entity by crosshair or proximity.

## Commands (`ADMFLAG_GENERIC`)
| Command | Description |
|---|---|
| `!czopt_stats` | Shows how many entities were stripped from the current map lump. |
| `!czopt_aim` | Inspects the entity you are aiming at (`classname`, `model`, `hammerid`, `targetname`). |
| `!czopt_near` | Lists all server entities near your position (even without collision). |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_server_optimizer.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d2_cyberzoio_server_optimizer_enable` | `1` | Enable (`1`) or disable (`0`) map lump optimization on `OnMapInit`. |
| `l4d2_cyberzoio_server_optimizer_remove_physics` | `1` | Remove movable physics junk props (keeps Tank hittables and event props). |
| `l4d2_cyberzoio_server_optimizer_remove_glass` | `1` | Remove non-essential breakable window glass (keeps alarm/event glass). |
| `l4d2_cyberzoio_server_optimizer_remove_ragdolls` | `1` | Remove static map `prop_ragdoll` entities. |
| `l4d2_cyberzoio_server_optimizer_remove_doors` | `1` | Remove non-essential `prop_door_rotating` doors (keeps saferoom, rescue, locked, and event doors). |
| `l4d2_cyberzoio_server_optimizer_log` | `1` | Print summary of stripped entities to console/log on map load. |
| `l4d2_cyberzoio_server_optimizer_version` | `1.2.0` | Plugin version (read-only). |

## Installation
1. Ensure the `entitylump` extension/plugin is installed.
2. Copy `addons/` into your server's `left4dead2/` folder.
