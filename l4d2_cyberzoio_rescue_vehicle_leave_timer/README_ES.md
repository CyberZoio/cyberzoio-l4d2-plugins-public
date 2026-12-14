# [L4D & L4D2] Rescue Vehicle Leave Timer (`l4d2_cyberzoio_rescue_vehicle_leave_timer`)

Plugin para **Left 4 Dead 1 y 2** que inicia una cuenta regresiva cuando llega el vehículo de rescate en el final de la campaña. Al agotarse el tiempo, los supervivientes que no estén dentro del vehículo o zona de rescate son ejecutados (con efectos opcionales de ataque aéreo en L4D2), evitando retrasos en el finale.

## Créditos
- **Autor Original:** HarryPotter ([Steam Profile](https://steamcommunity.com/profiles/76561198026784913/)) — efectos de AirStrike basados en el plugin de Silvers (adaptado por SupermenCJ)
- **Editor / Correcciones y Traducción:** CyberZoio
- **Versión:** `2.5-2026/7/23` (revisado)
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos de SM) + `left4dhooks`, `multicolors` (terceros)

## Cambios respecto al Original
- **Corrección crítica de detección de la zona de rescate (`c2m5_concert` y otros mapas):** se reemplazó la búsqueda antigua (`vecAreaCenter[2] <= pos[2]`, que fallaba en triggers brush con `m_vecAbsOrigin` en `{0, 0, 0}` como las gradas del final de Dark Carnival) por `FindRescueAreaTriggers()`, que ignora triggers desactivados (`m_bDisabled != 0`), valida el área con `NAV_SPAWN_RESCUE_VEHICLE` usando el centro real en coordenadas del mundo y soporta múltiples triggers activos.
- **Protección fail-safe contra eliminación falsa del equipo:** si no se encuentra ningún trigger de rescate activo en el mapa, el plugin cancela el slay en lugar de matar a todos los supervivientes.
- **Uso nativo de `L4D_IsTouchingTrigger` (`left4dhooks`):** empleado como comprobación principal, manteniendo el `SDKCall` de la gamedata como respaldo.
- **Protección de temporizadores tras el despegue:** se agregaron comprobaciones de `g_bFinalEnd`, `!g_bCvarAllow` y `HasValidActiveRescueTrigger()` en los timers de cuenta regresiva, ataque aéreo, explosión y slay para evitar muertes después de `finale_vehicle_leaving`.
- **Correcciones menores:** corregido el retardo inválido `"6.5.0"` a `"6.5"` al eliminar el modelo F18 y añadida validación de entidad antes de `EmitSoundToAll` en las explosiones.
- **Traducciones:** empaquetado con traducciones revisadas en PT-BR, PT-PT, ES y LAS (`l4d2_cyberzoio_rescue_vehicle_leave_timer.phrases.txt`).

## Funcionalidades
- Cuenta regresiva automática en `finale_vehicle_ready` con tiempo, tipo de aviso y ataque aéreo configurables globalmente o por mapa en `addons/sourcemod/data/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`.
- Muestra la cuenta en chat, Hint Box o texto central con sonido de alarma.
- Efectos opcionales de ataque aéreo en L4D2 (cazas F18, misiles, explosiones, sacudidas y diálogos de supervivientes).
- Ejecuta únicamente a los supervivientes fuera de la zona/vehículo de rescate al terminar el tiempo.
- Filtros de activación por modo de juego.

## Comandos
*Este plugin no tiene comandos de chat/consola; funciona automáticamente mediante ConVars y el archivo de configuración por mapa.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d_rescue_vehicle_leave_timer_allow` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `l4d_rescue_vehicle_leave_timer_modes` | `""` | Modos de juego donde el plugin está activo, separados por comas (vacío = todos). |
| `l4d_rescue_vehicle_leave_timer_modes_off` | `""` | Modos de juego donde el plugin está desactivado, separados por comas (vacío = ninguno). |
| `l4d_rescue_vehicle_leave_timer_modes_tog` | `0` | Filtro por tipo de modo (`0`=Todos, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge; suma de valores). |

## Configuración por Mapa (`addons/sourcemod/data/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`)
- `time`: tiempo límite en segundos para subir al rescate (`0` desactiva el plugin en ese mapa, ej.: `c5m5_bridge`, `c7m3_port`).
- `announce_type`: tipo de aviso de la cuenta regresiva (`0`=desactivado, `1`=chat, `2`=Hint Box, `3`=texto central).
- `airstrike_enable`: activa (`1`) o desactiva (`0`) los efectos de ataque aéreo en L4D2.

## Instalación
1. Instala `left4dhooks`.
2. Copia `addons/` en la carpeta `left4dead2/` (o `left4dead/`) de tu servidor.
