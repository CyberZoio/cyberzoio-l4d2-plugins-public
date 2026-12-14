# [L4D(2)] CyberZoio MultiSlots & CreateSurvivorBot (`l4d2_cyberzoio_multislots` + `l4d2_cyberzoio_createsurvivorbot`)

Paquete completo para servidores de **5+ jugadores** en Left 4 Dead 1 y 2, gestionando espacios adicionales de supervivientes, creación ilimitada de bots supervivientes, equipamiento inicial, botiquines extra y balanceo.

## Créditos
- **Autores Originales (MultiSlots Improved):** SwiftReal, MI 5, ururu, KhMaIBQ, HarryPotter
- **Autores Originales (CreateSurvivorBot):** MicroLeo (port por Dragokas), Harry
- **Correcciones / Adaptación / Editor:** CyberZoio
- **Versiones:** `l4d2_cyberzoio_multislots` (`7.4-2026/4/16`) | `l4d2_cyberzoio_createsurvivorbot` (`1.0h-2024/12/13`)
- **Dependencias:** SourceMod 1.12+, `sdktools`, `left4dhooks`, `multicolors`, `l4dtoolz` (con `+sv_setmax 31 -maxplayers 31`)

## Cambios respecto al Original
- Renombrado a `l4d2_cyberzoio_multislots` y `l4d2_cyberzoio_createsurvivorbot` (incluyendo gamedata, traducciones, includes y `.cfg`).
- Corregidos múltiples errores:
  - Nombre de `SharedPlugin` corregido en `l4d2_cyberzoio_createsurvivorbot.inc` para soportar `#undef REQUIRE_PLUGIN`.
  - `NumbersOfPlayersInSurvivorTeam()` corregido para contar `TEAM_SURVIVORS` en lugar de `TEAM_SPECTATORS`.
  - Protección contra desbordamiento de array en `GetMeleeTable()` (`[32][32]` + límites + comprobación `g_iMeleeClassCount > 0`).
  - Corregida excepción de traducción en tiempo de ejecución en `"Please wait to be revived or rescued"` (faltaba `{1:N}` en dos llamadas).
  - Detección de caídas en `Event_PlayerDisconnect` corregida (`!= -1` en lugar de `> 0`).
  - Corregidos `SaveObservers()`, `HasIdlePlayer()`, `OnNextFrame()`, `SDKUnhook` y limpieza de `g_smSteamIDToOverserver` en `OnPluginEnd()`.
  - Eliminado el kick hardcoded por SteamID.

## Comandos
| Comando | Acceso | Descripción |
|---|---|---|
| `!join` / `!js` | Todos | Se une al equipo de supervivientes (toma un bot libre o crea uno nuevo dentro del límite). |
| `!muladdbot <cantidad>` | Admin (`ADMFLAG_ROOT`) | Añade bots supervivientes manualmente. |

## ConVars Principales (`cfg/sourcemod/l4d2_cyberzoio_multislots.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d_multislots_max_survivors` | `10` | Máximo total de supervivientes permitidos en el servidor. |
| `l4d_multislots_min_survivors` | `4` | Mínimo de supervivientes en partida (sobrescribe `survivor_limit`). |
| `l4d_multislots_spawn_survivors_roundstart` | `0` | Si es `1`, genera bots extra al iniciar la ronda hasta `min_survivors`. |
| `l4d_multislots_saferoom_extra_first_aid` | `1` | Genera botiquines extra en el refugio inicial para 5+ jugadores. |
| `l4d_multislots_finale_extra_first_aid` | `1` | Genera botiquines extra al iniciar el final para 5+ jugadores. |
| `l4d_multislots_respawnhp` / `l4d_multislots_respawnbuffhp` | `80` / `20` | Vida permanente y temporal al aparecer superviviente 5+. |
| `l4d_multislots_firstweapon` .. `fifthweapon` | `19/5/4/0/0` | Armas y objetos iniciales para los nuevos supervivientes 5+. |
| `l4d_multislots_respawn_invincibletime` | `3.0` | Duración de invencibilidad (segundos) al aparecer fuera del refugio. |
| `l4d_multislots_no_second_free_spawn` | `0` | Control al reconectar (`0` = libre, `1` = muerto tras salir del refugio, `2` = siempre muerto). |

*(Las 23 ConVars están documentadas y preconfiguradas en `cfg/sourcemod/l4d2_cyberzoio_multislots.cfg`.)*

## Instalación
1. Copia las carpetas `addons/` y `cfg/` en la carpeta `left4dead2/` de tu servidor.
2. Asegúrate de tener **Left 4 DHooks** y **L4DToolz** instalados (`+sv_setmax 31 -maxplayers 31`).
3. Reinicia el servidor o ejecuta:
   - `sm plugins load l4d2_cyberzoio_createsurvivorbot`
   - `sm plugins load l4d2_cyberzoio_multislots`
