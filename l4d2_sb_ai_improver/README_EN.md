# [L4D2] Survivor Bot AI Improver (`l4d2_sb_ai_improver`)

Comprehensive AI overhaul for survivor bots in **Left 4 Dead 2**, greatly improving melee combat, target selection, grenade usage, item scavenging, acid/Charger/Tank rock evasion, pinned teammate rescues, and per-character weapon preferences.

## Credits
- **Original Authors:** Emana202, Kerouha ([AlliedModders #342872](https://forums.alliedmods.net/showthread.php?t=342872))
- **Editor / Packaging:** CyberZoio
- **Version:** `1.6k`
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `dhooks` (SM built-in) + `left4dhooks`, `actions`, `vscript` (third-party)

## Changes from Original
- Based on original version `1.6k` (Emana202 & Kerouha), compiled for SourceMod 1.12 and packaged with ready-to-use configuration and full documentation.

## Features
- **Melee & Chainsaw Combat:** bots switch to melee/chainsaw when surrounded by infected, with configurable per-team limits.
- **Target Selection & Combat:** separate shooting ranges for rifles, shotguns, snipers, and secondaries; option to ignore passive commons; shooting Tank rocks; auto-shove; and priority rescue of pinned teammates.
- **Grenades & Item Usage:** bots throw Pipe-Bombs, Molotovs, and Bile Bombs at hordes; scavenge healing/upgrade/ammo/weapon items; revive dead teammates with defibrillators; and deploy upgrade packs out of combat.
- **Evasion & Survival:** improved Spitter acid, Charger charge, and Tank rock evasion; ladder fall-damage prevention; optional Witch behavior (quiet walk or shotgun crowning).
- **Per-Character Weapon Preferences:** configurable weapon class preference for Nick, Rochelle, Coach, Ellis, Bill, Zoey, Francis, and Louis, plus team weapon/grenade diversification.

## Commands
| Command | Access | Description |
|---|---|---|
| `!ibcvars` | `ADMFLAG_GENERIC` | Dumps key active bot AI ConVars to console. |

## Key ConVars (`cfg/sourcemod/l4d2_improved_bots.cfg`)

### Melee & Chainsaw
| ConVar | Default | Description |
|---|---|---|
| `ib_melee_enabled` | `1` | Enable improved melee behavior. |
| `ib_melee_max_team` | `2` | Maximum melee weapons allowed on the team (`0` = never). |
| `ib_melee_switch_count` / `ib_melee_switch_range` | `4` / `200` | Nearby infected count and range to switch to melee. |
| `ib_melee_approach_range` / `ib_melee_aim_range` / `ib_melee_attack_range` | `250` / `125` / `75` | Approach, aim, and attack ranges. |
| `ib_melee_shove_chance` | `3` | Chance to bash instead of swinging melee. |
| `ib_melee_chainsaw_limit` / `ib_melee_chainsaw_switch_count` | `1` / `7` | Team chainsaw limit and infected count to equip it. |

### Targeting, Grenades, Rescue & Evasion
| ConVar | Default | Description |
|---|---|---|
| `ib_targeting_enabled` | `1` | Enable improved target selection. |
| `ib_targeting_range` / `_shotgun` / `_sniperrifle` / `_pistol` | `1750` / `750` / `2500` / `1000` | Firing ranges per weapon class. |
| `ib_targeting_ignoredociles` | `1` | Ignore common infected not currently attacking. |
| `ib_gren_enabled` / `ib_gren_types` | `1` / `7` | Enable grenade throwing (`1`=Pipe, `2`=Molotov, `4`=Bile; add together). |
| `ib_gren_throw_range` / `ib_gren_horde_size_multiplier` | `1500` / `5.0` | Throw range and horde threshold multiplier. |
| `ib_gren_next_throw_time_min` / `_max` | `15` / `35` | Random delay range (s) between throws. |
| `ib_shootattankrocks_enabled` / `_range` | `1` / `1500` | Shoot Tank-thrown rocks. |
| `ib_autoshove_enabled` | `1` | Auto-shove (`0`=off, `1`=all, `2`=behind only). |
| `ib_help_pinned_enabled` / `_shootrange` / `_shoverange` | `3` / `1250` / `75` | Help pinned allies (`1`=shoot, `2`=shove, `3`=both). |
| `ib_defib_revive_enabled` / `_distance` | `1` / `2500` | Allow bots to revive dead allies with defibrillators. |
| `ib_evade_spit` / `ib_evade_charge` / `ib_takecoverfromtankrocks` | `1` / `1` / `1` | Spitter acid, Charger dodge, and Tank rock cover. |
| `ib_avoidtanksnearpunchableprops` / `ib_nofalldmgonladderfail` / `ib_deployupgradepacks` | `0` / `1` / `1` | Avoid Tank props, prevent ladder fall damage, deploy upgrades. |
| `ib_witchbehavior_allowcrowning` / `_walkwhennearby` | `0` / `0` | Witch crowning with shotguns and walking near Witches. |

### Scavenging, Preferences & Performance
| ConVar | Default | Description |
|---|---|---|
| `ib_grab_enabled` | `16383` | Item scavenging bitmask (`0` = off, `16383` = all items). |
| `ib_grab_distance` / `_visible_distance` / `_pickup_distance` / `_mapsearchdistance` | `300` / `600` / `90` / `2000` | Scavenge approach, pickup, and search distances. |
| `ib_grab_nohumans_rangemultiplier` / `ib_grab_models` | `2.0` / `0` | Multiplier when no humans remain and model-based scavenging. |
| `ib_pref_nick` .. `ib_pref_louis` | Varies | Weapon preference per bot (`0`=Default, `1`=AR, `2`=Shotgun, `3`=Sniper, `4`=SMG, `5`=Secondary). |
| `ib_pref_magnums_only` / `ib_dontswitchtopistol` / `ib_avoid_css` | `0` / `1` / `0` | Magnum preference, keep sniper equipped, avoid CS:S weapons. |
| `ib_mix_primaries_t1` / `_t2` / `ib_mix_grenades` / `ib_hasenoughammo_ratio` | `1` / `0` / `1` / `0.33` | Team weapon/grenade variety and low-ammo swap threshold. |
| `ib_t3_limit_m60` / `ib_t3_limit_gl` / `ib_t3_refill` | `1` / `0` / `0` | Tier 3 limits (M60 & Grenade Launcher) and ammo refill. |
| `ib_vision_fov` / `ib_vision_noticetimescale` / `ib_process_time` | `70.0` / `1.0` / `0.1` | Bot FOV, reaction time scale, and processing interval. |
| `ib_ammotype_override` / `ib_shove_chance_pump` / `ib_shove_chance_css` / `ib_nightmare` / `ib_debug` | `""` / `0` / `0` / `0` / `0` | Custom ammo overrides, post-shot bash, Nightmare mode, and debug. |

## Installation
1. Install required dependencies (`dhooks`, `left4dhooks`, `actions`, `vscript`).
2. Copy `addons/` into your server's `left4dead2/` folder.
