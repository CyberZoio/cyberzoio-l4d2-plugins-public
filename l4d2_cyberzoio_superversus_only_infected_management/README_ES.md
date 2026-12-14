# [L4D2] CyberZoio SuperVersus Only Infected Management (`l4d2_cyberzoio_superversus_only_infected_management`)

Versión optimizada y corregida de **Super Versus Reloaded** enfocada **exclusivamente en la gestión de Infectados** (límites de infectados, dificultad dinámica para 5+ supervivientes y spawn de bots SI adicionales), sin tocar bots de supervivientes, botiquines, AFK/idle ni menús de equipo.

## Créditos
- **Autores Originales (Super Versus Reloaded):** DDRKhat, Marcus101RR, Merudo, Foxhound27, Senip, RainyDagger, Shao
- **Adaptación / Correcciones / Editor:** CyberZoio
- **Versión:** `2.6-infected`
- **Dependencias:** SourceMod 1.12+, `sdktools` (opcional: Left 4 DHooks / Left 4 Downtown para `director_si_more` en Co-op; ya no requiere gamedata `.txt`)

## Cambios respecto al Original
- Eliminada toda la lógica de gestión de supervivientes y equipos (límites de supervivientes, bots de supervivientes, botiquines extra, respawn/armas, fix de idle/AFK, menú de equipos y comandos `!join`/`!survivor`/`!infected`/`!spectate`/`!afk`/`!teams`).
- Eliminada la dependencia de gamedata (`l4d_superversus.txt`).
- Corregidos varios errores en el código de infectados:
  - Corrección al limpiar la cola de SI (`=` en lugar de `==`).
  - `GetSiType()` reemplazado por `m_zombieClass` con validación de límites.
  - Corregido el intercambio entre `z_versus_jockey_limit` y `z_versus_charger_limit`.
  - `Timer_SetTankHp` corregido usando `userid` y validación completa.
  - Restauración del `m_lifeState` real en `SiSpawn()`.
  - Corregidas fugas de timers, reinicio de cola entre rondas y comprobaciones de nulos en todas las ConVars del motor.

## Funcionalidades
- Aumenta el límite de infectados (`l4d_infected_limit` → `z_max_player_zombies`, hasta 24).
- Escala dinámicamente la **vida del Tank**, **vida de Infectados Especiales**, **tamaño e intervalos de hordas/comunes** y **`MaxSpecials` en Co-op** según los supervivientes adicionales sobre 4.
- Genera bots de Infectados Especiales extra en Versus/Scavenge cuando hay menos jugadores infectados que `l4d_infected_limit`.

## Comandos
*Este plugin no tiene comandos de chat/consola; funciona automáticamente mediante ConVars.*

## ConVars Principales (`cfg/sourcemod/l4d2_cyberzoio_superversus_only_infected_management.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d_infected_limit` | `4` | Límite máximo de infectados (`4`–`24`). |
| `l4d_versus_si_more` | `1` | Genera bots SI extra en Versus/Scavenge si hay menos infectados que el límite. |
| `director_auto_difficulty` | `1` | Activa (`1`) o desactiva (`0`) el escalado dinámico de dificultad de infectados. |
| `director_tank_hpmulti` | `0.25` | Multiplicador de vida del Tank por superviviente extra (`1 + multi * (supervivientes - 4)`). |
| `director_si_hpmulti` | `0.00` | Multiplicador de vida de los SI por superviviente extra. |
| `director_ci_multi` | `0.25` | Multiplicador de comunes y hordas por superviviente extra. |
| `director_si_more` | `1` | En Co-op, genera +1 SI por superviviente extra (requiere Left 4 DHooks / Left 4 Downtown). |
| `director_si_more_delay` | `5` | Segundos extra añadidos a `z_ghost_delay_max` para bots SI en Versus. |
| `director_horde_timers` | `1` | Indica si `director_ci_multi` también reduce los intervalos de hordas y especiales. |

*(Todas las ConVars base de vida de Tank/SI y tamaños/intervalos de hordas también están preconfiguradas en el archivo `.cfg`.)*

## Instalación
1. Copia las carpetas `addons/` y `cfg/` en la carpeta `left4dead2/` de tu servidor.
2. Reinicia el servidor o ejecuta `sm plugins load l4d2_cyberzoio_superversus_only_infected_management`.
