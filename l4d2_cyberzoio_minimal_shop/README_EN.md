# [L4D2] Shop (Points and Gift System) (`l4d2_cyberzoio_minimal_shop`)

Full points and item shop system for **Left 4 Dead 2** supporting both **survivors and infected**, database point persistence, player-to-player point transfers, quick repeat-buy, and admin gifting/utility commands.

## Credits
- **Original Authors:** Drakcol, AXIS_ASAKI, pan0s ([AlliedModders #332186](https://forums.alliedmods.net/showthread.php?t=332186))
- **Editor / Translation & Adaptation:** CyberZoio
- **Version:** `v4.5`
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `adminmenu` (SM built-in) + `pan0s`, `shop_cv` (third-party)

## Changes from Original
- Based on original version `v4.5` (pan0s / Drakcol / AXIS_ASAKI), compiled for SourceMod 1.12 and packaged with reviewed translations (`l4d2_cyberzoio_minimal_shop.phrases.txt`) and ready-to-use L4D2 server configuration.
- Removed compiler warning (`warning 204`: unused `attacker` variable in `TankKill()`).

## Features
- **Action-based Points System:** earn points by killing commons, special infected, Witches (with one-shot crown bonus), burning/killing Tanks, healing, reviving, rescuing, and protecting teammates (plus infected points for attacking, incapping, or killing survivors).
- **Complete Categories:** Weapons (SMGs, Rifles, Snipers, Shotguns, Others), Melees, Throwables, Ammo/Upgrades, Medical items, Infected Shop (including special spawns, Tank, and Witch with per-round limits), and Point Transfers with configurable fee.
- **Database Persistence (`shop_db_on`):** saves points across sessions or optionally resets points each round.
- **All Game Modes Supported:** Coop, Versus, Realism, Scavenge, Survival, Team Survival, and Team Versus (each toggleable individually).

## Commands

### Players
| Command | Description |
|---|---|
| `!shop` / `!market` / `!buy` / `!item` / `!items` / `!usepoint` / `!usepoints` | Opens the main shop menu. |
| `!point` / `!points` | Shows your current points balance. |
| `!repeatbuy` / `!rb` | Repeats your last purchase. |
| `!buy_confirm` | Confirms a pending purchase. |
| `!itempointshelp` | Displays points system help. |
| `!kill` / `!suicide` | Survivor suicide command (when `shop_suicide_cmd_on 1`). |

### Admins (`ADMFLAG_ROOT`)
| Command | Description |
|---|---|
| `!refill` | Refills player ammo. |
| `!heal` | Heals players. |
| `!fakegod` | Grants admin god mode. |
| `!test` | Admin shop test command. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_minimal_shop.cfg`)

### General, Game Modes & Categories
| ConVar | Default | Description |
|---|---|---|
| `shop_on` | `1` | Enable (`1`) or disable (`0`) the shop. |
| `shop_db_on` | `1` | Save points to database (`1` = yes, `0` = no). |
| `shop_round_clear_on` / `shop_reset_points` | `0` / `0` | Clear points every round and starting value (only when `shop_db_on 0`). |
| `shop_coop_on` / `shop_versus_on` / `shop_realism_on` / `shop_scavenger_on` / `shop_survival_on` / `shop_team_survival_on` / `shop_team_versus_on` | `1` | Enable/disable the shop per game mode. |
| `shop_shop_main_on` / `_infected_item_on` / `_guns_on` / `_smgs_on` / `_riflese_on` / `_snipers_on` / `_shotguns_on` / `_others_on` / `_melees_on` / `_throwables_on` / `_ammoss_on` / `_medicines_on` / `_sf_transfer_on` | `1` | Enable/disable each shop category individually. |
| `shop_transfer_handling_fee` | `20` | Percentage fee on point transfers (`0`–`99`). |
| `shop_buy_notify_all_on` / `shop_transfer_notify_all_on` | `0` / `0` | Notify all players on purchases or transfers. |
| `shop_suicide_cmd_on` | `1` | Allow `!kill` / `!suicide` command. |
| `shop_infected_buy_respawn_on` / `shop_shop_infected_respawn` | `1` / `0` | Restrict respawn to dead infected and respawn location (`0`=near survivors, `1`=current spot). |
| `shop_limit_tanks` / `shop_limit_witches` | `1` / `2` | Per-round limit for Tanks and Witches bought in shop. |
| `shop_inovice_type` | `0` | Invoice display style (`0` = simple, `1` = detailed). |

### Point Rewards (Survivors & Infected)
| ConVar | Default | Description |
|---|---|---|
| `shop_earn_infected` / `shop_earn_infected_num` | `1` / `10` | Points earned per X common infected killed. |
| `shop_earn_special` / `shop_earn_witch` / `shop_earn_witch_in_one_shot` | `1` / `10` / `10` | Points for Special Infected, Witch, and one-shot crown bonus. |
| `shop_earn_tank_burn` / `shop_earn_tank_killed` | `3` / `2` | Points for burning and killing a Tank. |
| `shop_earn_heal` / `shop_earn_defibrillate` / `shop_earn_revive` / `shop_earn_revive_ledge_hang` / `shop_earn_protect` / `shop_earn_rescued` | `5` / `5` / `2` / `1` / `1` / `2` | Points for team support actions. |
| `shop_infected_earn_grab` / `_pounce` / `_vomit` / `_charge` / `_charge_collateral` / `_jockey_ride` / `_hurt` / `_incapacitate` / `_survivor` | `1`–`10` | Points earned by special infected actions. |
| *Item prices (`shop_*`)* | Varies | Each shop item automatically generates its own price ConVar in the `.cfg`. |

## Installation
1. Copy `addons/` and `cfg/` into your server's `left4dead2/` folder.
2. Configure your database entry in `addons/sourcemod/configs/databases.cfg` (if using `shop_db_on 1`).
