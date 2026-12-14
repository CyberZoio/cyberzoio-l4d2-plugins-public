# [L4D1/2] Lockdown System (`l4d2_cyberzoio_lockdown_system`)

Sistema dinámico de bloqueo de la puerta del refugio final para **Left 4 Dead 1 y 2**: mantiene la puerta cerrada hasta que el equipo se reúne y activa la apertura cronometrada, con oleadas de horda, aparición opcional de Tanks (*Tank Demolition*), modo anti-farm, anti-spam y cuenta regresiva para entrar al refugio.

## Créditos
- **Autores Originales:** cravenge, Harry
- **Editor / Traducción y Adaptación:** CyberZoio
- **Versión:** `6.1-2024/12/28`
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos de SM) + `left4dhooks`, `multicolors`, `spawn_infected_nolimit` (terceros)

## Cambios respecto al Original
- Basado en la versión original `6.1` (cravenge & Harry), editado con la nueva ConVar `lockdown_system_l4d_outside_slay_close_door` (predeterminado `1`) para cerrar y bloquear permanentemente la puerta del refugio final al terminar el temporizador exterior.
- Empaquetado con traducciones revisadas (`l4d2_cyberzoio_lockdown_system.phrases.txt`).

## Funcionalidades
- **Apertura cronometrada del refugio final:** exige un porcentaje configurable de supervivientes vivos cerca de la puerta para desbloquearla, en modo Aleatorio, Apertura Lenta (*Improved*) o Estándar.
- **Oleadas de Horda y Tank Demolition:** invoca hordas y Tanks antes/durante/después de abrir la puerta, además de un sistema *Anti-Farm* que bloquea la puerta mientras haya un Tank vivo.
- **Cuenta regresiva exterior:** elimina a los jugadores que queden fuera tras el tiempo límite (`lockdown_system_l4d_outside_slay_duration`) y cierra/bloquea la puerta automáticamente.
- **Anti-Spam y Brillo (Glow):** impide que los bots abran/cierren la puerta, limita reaperturas, evita spam rápido e ilumina la puerta según su estado (rojo cerrada / gris abierta).

## Comandos
*Este plugin no tiene comandos de chat/consola; opera automáticamente en la puerta del refugio final y mediante `addons/sourcemod/data/l4d2_cyberzoio_lockdown_system.cfg`.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_lockdown_system.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `lockdown_system_l4d_enable` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `lockdown_system_l4d_type` | `0` | Modo de bloqueo: `0` = Aleatorio, `1` = Improved (apertura lenta), `2` = Estándar. |
| `lockdown_system_l4d_duration` | `100` | Duración (s) de la apertura de la puerta final. |
| `lockdown_system_l4d_percentage_survivors_near_saferoom` | `50` | Porcentaje mínimo de supervivientes vivos cerca de la puerta (`0` = off). |
| `lockdown_system_l4d_mobs` | `5` | Cantidad de oleadas de horda (`-1` = infinita, `0` = off, máx `15`). |
| `lockdown_system_l4d_tank_demolition_before` / `_after` | `1` / `1` | Invoca un Tank antes y/o después de abrir la puerta. |
| `lockdown_system_l4d_opening_tank_interval` | `50` | Intervalo (s) para invocar Tanks mientras se abre la puerta (`0` = off). |
| `lockdown_system_l4d_anti-farm_duration` | `50` | Duración (s) del bloqueo Anti-Farm si hay un Tank en campo. |
| `lockdown_system_l4d_outside_slay_duration` | `60` | Segundos tras abrir la puerta para eliminar jugadores fuera del refugio (`0` = off). |
| `lockdown_system_l4d_outside_slay_close_door` | `1` | Cierra y bloquea permanentemente la puerta al terminar el temporizador. |
| `lockdown_system_l4d_teleport` | `1` | Teletransporta infectados que toquen la puerta por dentro al abrirse (solo `type 2`). |
| `lockdown_system_l4d_open_chance` | `2` | Veces que los supervivientes pueden reabrir la puerta (`0` = nunca, `-1` = ilimitado). |
| `lockdown_system_l4d_spam_bot_disable` / `lockdown_system_l4d_prevent_spam_duration` | `1` / `3.0` | Impide a los bots usar la puerta y define espera (s) anti-spam. |
| `lockdown_system_l4d_announce` / `lockdown_system_l4d_spam_hint` | `1` / `1` | Anuncios de estado y aviso de quién abrió/cerró la puerta. |
| `lockdown_system_l4d_count_hint_type` | `2` | Estilo de cuenta regresiva: `0` = off, `1` = Chat, `2` = Hint Box, `3` = Centro. |
| `lockdown_system_l4d_lock_glow_color` / `_unlock_glow_color` / `_glow_range` | `255 0 0` / `200 200 200` / `550` | Colores RGB y alcance del brillo de la puerta. |

## Instalación
1. Instala las dependencias (`left4dhooks`, `multicolors`, `spawn_infected_nolimit`).
2. Copia `addons/` en la carpeta `left4dead2/` de tu servidor.
