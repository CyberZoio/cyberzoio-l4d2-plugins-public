# [L4D2] Survivor Bot AI Improver (`l4d2_sb_ai_improver`)

Mejora integral de la inteligencia artificial de los bots supervivientes en **Left 4 Dead 2**, optimizando el combate cuerpo a cuerpo, selección de objetivos, uso de granadas, recolección de objetos, evasión de ácido/Charger/rocas de Tank, rescate de compañeros y preferencias de armas por personaje.

## Créditos
- **Autores Originales:** Emana202, Kerouha ([AlliedModders #342872](https://forums.alliedmods.net/showthread.php?t=342872))
- **Editor / Empaquetado:** CyberZoio
- **Versión:** `1.6k`
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `dhooks` (nativos de SM) + `left4dhooks`, `actions`, `vscript` (terceros)

## Cambios respecto al Original
- Basado en la versión original `1.6k` (Emana202 & Kerouha), compilado para SourceMod 1.12 y empaquetado con configuración y documentación completa.

## Funcionalidades
- **Combate Melee y Motosierra:** los bots cambian a cuerpo a cuerpo/motosierra cuando están rodeados, con límites configurables por equipo.
- **Selección de Objetivos y Combate:** alcances independientes para rifles, escopetas, francotiradores y secundarias; opción de ignorar comunes pasivos; disparar a rocas del Tank; empuje automático y rescate prioritario de compañeros atrapados.
- **Granadas y Objetos:** lanzan Pipe-Bomb, Molotov y Bile Bomb a las hordas; recogen curas/mejoras/munición/armas; reviven aliados muertos con desfibrilador y despliegan paquetes de mejora fuera de combate.
- **Evasión y Supervivencia:** esquiva mejorada de ácido de Spitter, embestida de Charger y rocas de Tank; prevención de daño por caída en escaleras; comportamiento opcional con la Witch.
- **Preferencias de Armas por Personaje:** preferencia configurable para Nick, Rochelle, Coach, Ellis, Bill, Zoey, Francis y Louis, y balanceo de armas/granadas en el equipo.

## Comandos
| Comando | Permiso | Descripción |
|---|---|---|
| `!ibcvars` | `ADMFLAG_GENERIC` | Muestra en consola las principales ConVars activas de IA. |

## ConVars Principales (`cfg/sourcemod/l4d2_improved_bots.cfg`)

### Combate Melee y Motosierra
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `ib_melee_enabled` | `1` | Activa el comportamiento melee mejorado. |
| `ib_melee_max_team` | `2` | Máximo de armas melee permitidas en el equipo (`0` = nunca). |
| `ib_melee_switch_count` / `ib_melee_switch_range` | `4` / `200` | Cantidad y alcance de infectados para cambiar a melee. |
| `ib_melee_approach_range` / `ib_melee_aim_range` / `ib_melee_attack_range` | `250` / `125` / `75` | Distancias de aproximación, apuntado y ataque. |
| `ib_melee_shove_chance` | `3` | Probabilidad de empujar en lugar de atacar con melee. |
| `ib_melee_chainsaw_limit` / `ib_melee_chainsaw_switch_count` | `1` / `7` | Límite de motosierras en el equipo e infectados para usarla. |

### Apuntado, Granadas, Rescate y Evasión
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `ib_targeting_enabled` | `1` | Activa la selección de objetivos mejorada. |
| `ib_targeting_range` / `_shotgun` / `_sniperrifle` / `_pistol` | `1750` / `750` / `2500` / `1000` | Alcances de disparo por clase de arma. |
| `ib_targeting_ignoredociles` | `1` | Ignora infectados comunes pasivos. |
| `ib_gren_enabled` / `ib_gren_types` | `1` / `7` | Lanzamiento de granadas (`1`=Pipe, `2`=Molotov, `4`=Bile; sumar). |
| `ib_gren_throw_range` / `ib_gren_horde_size_multiplier` | `1500` / `5.0` | Alcance y multiplicador de horda para lanzar granadas. |
| `ib_gren_next_throw_time_min` / `_max` | `15` / `35` | Intervalo aleatorio (s) entre lanzamientos. |
| `ib_shootattankrocks_enabled` / `_range` | `1` / `1500` | Disparar a rocas lanzadas por el Tank. |
| `ib_autoshove_enabled` | `1` | Empuje automático (`0`=off, `1`=todos, `2`=solo por la espalda). |
| `ib_help_pinned_enabled` / `_shootrange` / `_shoverange` | `3` / `1250` / `75` | Ayuda a aliados atrapados (`1`=disparar, `2`=empujar, `3`=ambos). |
| `ib_defib_revive_enabled` / `_distance` | `1` / `2500` | Permite revivir aliados muertos con desfibrilador. |
| `ib_evade_spit` / `ib_evade_charge` / `ib_takecoverfromtankrocks` | `1` / `1` / `1` | Evasión de ácido, Charger y cobertura ante rocas del Tank. |
| `ib_avoidtanksnearpunchableprops` / `ib_nofalldmgonladderfail` / `ib_deployupgradepacks` | `0` / `1` / `1` | Evitar props de Tank, protección en escaleras y desplegar mejoras. |
| `ib_witchbehavior_allowcrowning` / `_walkwhennearby` | `0` / `0` | *Crown* a la Witch con escopeta y caminar cerca de ella. |

### Recolección, Preferencias y Rendimiento
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `ib_grab_enabled` | `16383` | Máscara de bits de objetos que recogen los bots (`0` = off, `16383` = todos). |
| `ib_grab_distance` / `_visible_distance` / `_pickup_distance` / `_mapsearchdistance` | `300` / `600` / `90` / `2000` | Distancias de búsqueda y recogida. |
| `ib_grab_nohumans_rangemultiplier` / `ib_grab_models` | `2.0` / `0` | Multiplicador sin humanos y recogida por modelo. |
| `ib_pref_nick` .. `ib_pref_louis` | Variado | Preferencia por bot (`0`=Default, `1`=AR, `2`=Escopeta, `3`=Sniper, `4`=SMG, `5`=Secundaria). |
| `ib_pref_magnums_only` / `ib_dontswitchtopistol` / `ib_avoid_css` | `0` / `1` / `0` | Preferencia por Magnum, mantener sniper y evitar armas CS:S. |
| `ib_mix_primaries_t1` / `_t2` / `ib_mix_grenades` / `ib_hasenoughammo_ratio` | `1` / `0` / `1` / `0.33` | Diversificación de armas/granadas y cambio por poca munición. |
| `ib_t3_limit_m60` / `ib_t3_limit_gl` / `ib_t3_refill` | `1` / `0` / `0` | Límites y recarga de armas Tier 3 (M60 y Lanzagranadas). |
| `ib_vision_fov` / `ib_vision_noticetimescale` / `ib_process_time` | `70.0` / `1.0` / `0.1` | Campo de visión, tiempo de reacción e intervalo de proceso. |
| `ib_ammotype_override` / `ib_shove_chance_pump` / `ib_shove_chance_css` / `ib_nightmare` / `ib_debug` | `""` / `0` / `0` / `0` / `0` | Overrides de munición, empuje post-disparo, modo Nightmare y debug. |

## Instalación
1. Instala las dependencias (`dhooks`, `left4dhooks`, `actions`, `vscript`).
2. Copia `addons/` en la carpeta `left4dead2/` de tu servidor.
