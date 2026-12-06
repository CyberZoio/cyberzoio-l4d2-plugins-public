# [L4D2] CyberZoio Server Optimizer (`l4d2_cyberzoio_server_optimizer`)

Plugin de optimización de rendimiento y reducción de *edicts* para servidores de **Left 4 Dead 2**. Elimina directamente del *Entity Lump* del mapa (durante `OnMapInit`, antes de que nazcan las entidades) props físicos decorativos, ragdolls estáticos, cristales rompibles no esenciales y puertas comunes, preservando **el 100% de los hittables del Tank, puertas de refugio, salas de rescate y eventos de mapa**.

## Créditos
- **Creador:** CyberZoio
- **Versión:** `1.2.0`
- **Dependencias:** SourceMod 1.12+, `sdktools` (nativo de SM) + `entitylump` (terceros)

## Cambios respecto al Original
- Plugin original creado desde cero por **CyberZoio** (no derivado de otro plugin).
- Evolucionado hasta v1.2.0 con limpieza previa al spawn en `EntityLump`, listas blancas para hittables del Tank, puertas de refugio/rescate/cerradas y cristales de eventos, más comandos de inspección (`!czopt_stats`, `!czopt_aim`, `!czopt_near`).

## Funcionalidades
- **Limpieza previa al spawn en el Entity Lump (`OnMapInit`):** ahorra edicts y CPU desde la carga del mapa sin tener que borrar entidades después.
- **Preservación inteligente:** mantiene automáticamente coches/hittables del Tank, cristales de alarma/eventos (como `c1m3_mall`), puertas de saferoom, salas de rescate, puertas cerradas con llave y entidades de eventos.
- **Herramientas de inspección para admins:** comandos para consultar estadísticas de limpieza e inspeccionar entidades por mira o cercanía.

## Comandos (`ADMFLAG_GENERIC`)
| Comando | Descripción |
|---|---|
| `!czopt_stats` | Muestra cuántas entidades fueron eliminadas del lump del mapa actual. |
| `!czopt_aim` | Inspecciona la entidad a la que apuntas (`classname`, `model`, `hammerid`, `targetname`). |
| `!czopt_near` | Lista todas las entidades del servidor cercanas a ti (incluso sin colisión). |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_server_optimizer.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d2_cyberzoio_server_optimizer_enable` | `1` | Activa (`1`) o desactiva (`0`) la optimización en `OnMapInit`. |
| `l4d2_cyberzoio_server_optimizer_remove_physics` | `1` | Elimina props físicos decorativos (mantiene hittables del Tank y eventos). |
| `l4d2_cyberzoio_server_optimizer_remove_glass` | `1` | Elimina cristales rompibles comunes (mantiene cristales de alarma/eventos). |
| `l4d2_cyberzoio_server_optimizer_remove_ragdolls` | `1` | Elimina entidades `prop_ragdoll` estáticas del mapa. |
| `l4d2_cyberzoio_server_optimizer_remove_doors` | `1` | Elimina `prop_door_rotating` no esenciales (mantiene saferoom, rescate, cerradas y eventos). |
| `l4d2_cyberzoio_server_optimizer_log` | `1` | Imprime en consola/log el resumen de entidades eliminadas al cargar el mapa. |
| `l4d2_cyberzoio_server_optimizer_version` | `1.2.0` | Versión del plugin (solo lectura). |

## Instalación
1. Asegúrate de tener instalada la extensión/plugin `entitylump`.
2. Copia `addons/` en la carpeta `left4dead2/` de tu servidor.
