# [L4D2] Shop (Points and Gift System) (`l4d2_cyberzoio_minimal_shop`)

Sistema completo de tienda y puntos para **Left 4 Dead 2** compatible con **supervivientes e infectados**, guardado en base de datos, transferencia de puntos entre jugadores, compra rápida repetida y comandos administrativos.

## Créditos
- **Autores Originales:** Drakcol, AXIS_ASAKI, pan0s ([AlliedModders #332186](https://forums.alliedmods.net/showthread.php?t=332186))
- **Editor / Traducción y Adaptación:** CyberZoio
- **Versión:** `v4.5`
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `adminmenu` (nativos de SM) + `pan0s`, `shop_cv` (terceros)

## Cambios respecto al Original
- Basado en la versión original `v4.5` (pan0s / Drakcol / AXIS_ASAKI), compilado para SourceMod 1.12 y empaquetado con traducciones revisadas (`l4d2_cyberzoio_minimal_shop.phrases.txt`) y configuración lista para servidores L4D2.
- Eliminado aviso de compilación (`warning 204`: variable `attacker` sin uso en `TankKill()`).

## Funcionalidades
- **Sistema de Puntos por Acciones:** gana puntos eliminando comunes, especiales, Witches (con bono por *crown* de un tiro), quemando/matando Tanks, curando, reviviendo, rescatando y protegiendo aliados (y como infectado al atacar, incapacitar o eliminar supervivientes).
- **Categorías Completas:** Armas (SMGs, Rifles, Snipers, Escopetas, Otras), Melees, Arrojadizas, Munición/Mejoras, Medicina, Tienda de Infectados (con límite de Tanks y Witches por ronda) y Transferencia de Puntos con comisión configurable.
- **Persistencia en Base de Datos (`shop_db_on`):** guarda puntos entre partidas o permite reinicio por ronda.
- **Todos los Modos de Juego:** Coop, Versus, Realism, Scavenge, Survival, Team Survival y Team Versus (activables individualmente).

## Comandos

### Jugadores
| Comando | Descripción |
|---|---|
| `!shop` / `!market` / `!buy` / `!item` / `!items` / `!usepoint` / `!usepoints` | Abre el menú principal de la tienda. |
| `!point` / `!points` | Muestra tu saldo actual de puntos. |
| `!repeatbuy` / `!rb` | Repite tu última compra. |
| `!buy_confirm` | Confirma una compra pendiente. |
| `!itempointshelp` | Muestra ayuda del sistema de puntos. |
| `!kill` / `!suicide` | Suicidio del superviviente (si `shop_suicide_cmd_on 1`). |

### Administradores (`ADMFLAG_ROOT`)
| Comando | Descripción |
|---|---|
| `!refill` | Recarga munición a jugadores. |
| `!heal` | Cura a jugadores. |
| `!fakegod` | Otorga modo dios administrativo. |
| `!test` | Comando de prueba administrativo de la tienda. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_minimal_shop.cfg`)

### Generales, Modos y Categorías
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `shop_on` | `1` | Activa (`1`) o desactiva (`0`) la tienda. |
| `shop_db_on` | `1` | Guarda puntos en base de datos (`1` = sí, `0` = no). |
| `shop_round_clear_on` / `shop_reset_points` | `0` / `0` | Reinicia puntos cada ronda y valor inicial (solo con `shop_db_on 0`). |
| `shop_coop_on` / `shop_versus_on` / `shop_realism_on` / `shop_scavenger_on` / `shop_survival_on` / `shop_team_survival_on` / `shop_team_versus_on` | `1` | Activa/desactiva la tienda en cada modo de juego. |
| `shop_shop_main_on` / `_infected_item_on` / `_guns_on` / `_smgs_on` / `_riflese_on` / `_snipers_on` / `_shotguns_on` / `_others_on` / `_melees_on` / `_throwables_on` / `_ammoss_on` / `_medicines_on` / `_sf_transfer_on` | `1` | Activa/desactiva cada categoría de la tienda. |
| `shop_transfer_handling_fee` | `20` | Porcentaje de comisión al transferir puntos (`0`–`99`). |
| `shop_buy_notify_all_on` / `shop_transfer_notify_all_on` | `0` / `0` | Notifica a todos en el chat al comprar o transferir puntos. |
| `shop_suicide_cmd_on` | `1` | Permite el comando `!kill` / `!suicide`. |
| `shop_infected_buy_respawn_on` / `shop_shop_infected_respawn` | `1` / `0` | Limita el respawn a infectados muertos y define el lugar (`0`=cerca de supervivientes, `1`=posición actual). |
| `shop_limit_tanks` / `shop_limit_witches` | `1` / `2` | Límite de Tanks y Witches comprables por ronda. |
| `shop_inovice_type` | `0` | Formato del recibo (`0` = simple, `1` = detallado). |

### Recompensas de Puntos (Supervivientes e Infectados)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `shop_earn_infected` / `shop_earn_infected_num` | `1` / `10` | Puntos por cada X infectados comunes eliminados. |
| `shop_earn_special` / `shop_earn_witch` / `shop_earn_witch_in_one_shot` | `1` / `10` / `10` | Puntos por Especial, Witch y bono de *crown*. |
| `shop_earn_tank_burn` / `shop_earn_tank_killed` | `3` / `2` | Puntos por quemar y eliminar un Tank. |
| `shop_earn_heal` / `shop_earn_defibrillate` / `shop_earn_revive` / `shop_earn_revive_ledge_hang` / `shop_earn_protect` / `shop_earn_rescued` | `5` / `5` / `2` / `1` / `1` / `2` | Puntos por acciones de apoyo al equipo. |
| `shop_infected_earn_grab` / `_pounce` / `_vomit` / `_charge` / `_charge_collateral` / `_jockey_ride` / `_hurt` / `_incapacitate` / `_survivor` | `1`–`10` | Puntos por acciones de infectados especiales. |
| *Precios de ítems (`shop_*`)* | Variado | Cada objeto genera automáticamente su propia ConVar de precio en el `.cfg`. |

## Instalación
1. Copia `addons/` y `cfg/` en la carpeta `left4dead2/` de tu servidor.
2. Configura la base de datos en `addons/sourcemod/configs/databases.cfg` (si usas `shop_db_on 1`).
