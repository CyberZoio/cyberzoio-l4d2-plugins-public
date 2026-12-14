# [L4D & L4D2] Anti Rush (`l4d2_cyberzoio_anti_rush`)

Plugin para **Left 4 Dead 1 y 2** que mantiene al equipo unido usando la distancia real de *flow* del mapa: ralentiza, drena vida o teletransporta de vuelta al grupo a quienes se adelantan (*rushers*) o se quedan muy atrás (*slackers*).

## Créditos
- **Autor Original:** SilverShot ([AlliedModders #322392](https://forums.alliedmods.net/showthread.php?t=322392))
- **Editor / Traducción y Adaptación:** CyberZoio
- **Versión:** `1.26`
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos de SM) + `left4dhooks` (terceros)

## Cambios respecto al Original
- Basado en la versión original `1.26` (SilverShot), editado con la nueva ConVar `l4d_anti_rush_bots` (predeterminado `0`) para ignorar bots supervivientes en el cálculo y contar solo jugadores humanos.
- Empaquetado con traducciones revisadas (`l4d2_cyberzoio_anti_rush.phrases.txt`).

## Funcionalidades
- Cálculo preciso basado en la **distancia de flow** del mapa respecto al promedio del grupo.
- Acciones independientes para **adelantados** (ralentización, teletransporte o drenaje de vida) y **rezagados** (teletransporte al grupo o drenaje de vida).
- Avisos configurables en chat o Hint Box, destello de pantalla y sonido de alerta al perder vida.
- Controles para finales (incluyendo finales *Gauntlet* en L4D2), Tanks activos, inclusión de bots, inmunidad por flags de admin y filtros de modos de juego.

## Comandos
*Este plugin no tiene comandos de chat/consola; funciona automáticamente mediante ConVars.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_anti_rush.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d_anti_rush_allow` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `l4d_anti_rush_bots` | `0` | `0` = ignora bots (solo humanos), `1` = incluye bots en el cálculo. |
| `l4d_anti_rush_players` | `3` | Mínimo de supervivientes vivos para activar el sistema (`>= 3`). |
| `l4d_anti_rush_modes` / `_modes_off` / `_modes_tog` | `""` / `""` / `0` | Filtros de modos de juego (`0`=Todos, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge). |
| `l4d_anti_rush_finale` | `2` (L4D2) | Comportamiento en finales: `0` = off, `1` = todos, `2` = solo finales Gauntlet. |
| `l4d_anti_rush_tanks` | `1` | Mantiene Anti-Rush activo durante Tanks (`1` = sí, `0` = no). |
| `l4d_anti_rush_flags` / `l4d_anti_rush_ignore` | `""` / `0` | Flags inmunes y si cuentan para la distancia media. |
| `l4d_anti_rush_incapped` | `0` | Número de caídos antes de ignorarlos en el cálculo. |
| `l4d_anti_rush_type` | `1` | Acción para *rushers*: `0` = ignorar (solo HP), `1` = ralentizar, `2` = teletransportar atrás. |
| `l4d_anti_rush_type2` | `1` | Acción para *slackers*: `0` = ignorar (solo HP), `1` = teletransportar al grupo. |
| `l4d_anti_rush_range_lead` / `l4d_anti_rush_range_last` | `3000.0` / `3000.0` | Distancia de flow (adelante / atrás) antes de penalizar (`0.0` desactiva rezagados). |
| `l4d_anti_rush_warn_lead` / `l4d_anti_rush_warn_last` | `2500.0` / `2500.0` | Distancia de flow para empezar a avisar al jugador. |
| `l4d_anti_rush_slow` | `75.0` | Velocidad máxima al estar ralentizado. |
| `l4d_anti_rush_health` / `l4d_anti_rush_health2` | `0` / `0` | Daño por segundo a *rushers* y *slackers* (`0` = off). |
| `l4d_anti_rush_flash` / `l4d_anti_rush_sound` | `1` / `player/neck_snap_01.wav` | Destello (`1`=rojo, `2`=blanco, `3`=negro) y sonido al perder HP. |
| `l4d_anti_rush_text` / `_time` / `_warn_time` | `1` / `10` / `15.0` | Tipo de aviso (`0`=off, `1`=chat, `2`=hint) e intervalos de repetición. |

## Instalación
1. Instala `left4dhooks`.
2. Copia `addons/` en la carpeta `left4dead2/` de tu servidor.
