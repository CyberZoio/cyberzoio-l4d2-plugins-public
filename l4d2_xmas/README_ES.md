# [L4D & L4D2] xMas (`xMas`)

Plugin temático de Navidad y Año Nuevo para **Left 4 Dead** y **Left 4 Dead 2** con nieve densa cubriendo todas las zonas exteriores del mapa, mensajes festivos periódicos, envío de felicitaciones entre jugadores (`/xmas`) y música navideña bajo demanda (`sm_xmas_party`).

## Créditos
- **Autor Original:** raziEiL [disawar1], mensajes festivos por Electr000999
- **Editor / Rehacer la Nieve & Traducción:** CyberZoio
- **Versión:** `2.0`
- **Dependencias:** SourceMod 1.12+, `sdktools` (nativo de SM)

## Cambios respecto al Original (`1.6` → `2.0`)
- **Corrección de zonas exteriores sin nieve:** en el plugin original, `func_precipitation` se teletransportaba a `vMins + vMax` (el doble del centro del mapa), desplazando la nieve fuera de la mitad del escenario, además de aplicar `m_vecMins`/`m_vecMaxs` *antes* de `DispatchSpawn` (que reiniciaba los límites). Ahora los volúmenes cubren el 100% de los límites del mundo (`m_WorldMins`/`m_WorldMaxs`) con margen de seguridad.
- **Aumento drástico en la densidad y área de cobertura de los copos:**
  - Se reemplazó el modelo `.bsp` por un sprite invisible (`materials/particle/snow.vmt` con `kRenderEnvironmental`) usando `SOLID_BBOX` + `FSOLID_NOT_SOLID` (sin colisión física en el juego). Esto permite que `CSnowFallManager::StandingInSnowVolume()` detecte al jugador dentro del volumen y active el modo denso `SNOWFALL_AROUND_PLAYER` (tasa máxima nativa alrededor del jugador) en lugar de desperdiciar >99% de los copos por todo el mapa.
  - Subdivisión automática del mapa en una **cuadrícula de 3x3 a 5x5 bloques** (9 a 25 entidades `func_precipitation`, por debajo del límite `MAX_SNOW_LIST = 32` del cliente), todas con `FL_EDICT_ALWAYS`. Los bloques situados al frente en la línea de visión activan `m_bRayParticles = true` (`CreateSnowParticlesRay`), llenando el escenario lejano hasta 8192 unidades por delante de la cámara, manteniendo los interiores sin nieve mediante trazado al cielo.
- **Eliminación de la condición de carrera al destruir:** las entidades `func_precipitation` existentes se eliminan primero y la nueva cuadrícula se genera tras una breve pausa (`0.2s`/`0.3s`), evitando que el destructor `SnowFallManagerDestroy()` del cliente borre la nieve recién creada.
- **Nuevas ConVars de personalización de la nieve:** densidad (`xmas_snow_density`), velocidad mínima/máxima de caída (`xmas_snow_minspeed`/`xmas_snow_maxspeed`), color RGB (`xmas_snow_color`) y eliminación opcional de `func_precipitation_blocker` (`xmas_snow_remove_blockers`).
- **Nuevo comando de admin:** `sm_xmas_snow_reload` para reconstruir la cuadrícula de nieve en el mapa actual sin cambiar de nivel.
- **Modernización y traducciones:** reescrito en SourcePawn 1.12 (`#pragma newdecls required`), soporte para *late-load*, corrección de fuga de handle de timer, corrección de marcadores `#format` y traducciones en `en`, `es`, `las`, `pt`, `pt_p` y `ru`.

## Funcionalidades
- Nieve continua y densa en todas las áreas exteriores de cada mapa (respetando techos/interiores).
- Mensajes periódicos de Navidad y Año Nuevo mostrados en pantalla para todos los jugadores.
- Envío de felicitaciones entre jugadores por chat (`/xmas`) con límite anti-spam por mapa.
- Música navideña activable/desactivable por administradores (`sm_xmas_party`).

## Comandos
- `sm_xmas <Nombre> "<Mensaje>"` *(Todos los jugadores)* — Envía una felicitación a otro jugador en el chat y en el aviso en pantalla.
- `sm_xmas_party` *(Admin / Kick)* — Activa o desactiva la música navideña para todos los jugadores.
- `sm_xmas_snow_reload` *(Admin / Config)* — Reconstruye de inmediato la cuadrícula de nieve en el mapa actual.

## ConVars (`cfg/sourcemod/l4d2_xMas.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `xmas_messages` | `1` | Activa (`1`) o desactiva (`0`) los mensajes navideños de phrases (mensajes periódicos, avisos de música y `/xmas`). |
| `xmas_timer` | `300` | Intervalo en segundos para mostrar mensajes festivos (`0` = desactiva). |
| `xmas_msg` | `2` | Máximo de mensajes de felicitación (`/xmas`) que cada jugador puede enviar por mapa. |
| `xmas_snow` | `1` | Activa (`1`) o desactiva (`0`) la nieve. |
| `xmas_snow_fix` | `1` | Elimina las entidades `func_precipitation` originales del mapa antes de crear la nieve (`1` = sí). |
| `xmas_snow_remove_blockers` | `0` | Elimina `func_precipitation_blocker` del mapa (`1` = también nieva bajo carpas/techos hechos solo con props). |
| `xmas_snow_density` | `100` | Densidad/tasa de emisión de la nieve (`1`–`100`; `100` = tasa máxima nativa). |
| `xmas_snow_minspeed` | `25.0` | Velocidad mínima de caída de los copos (`5.0`–`200.0`). |
| `xmas_snow_maxspeed` | `45.0` | Velocidad máxima de caída de los copos (`5.0`–`250.0`). |
| `xmas_snow_color` | `"255 255 255"` | Color RGB de los copos (ej.: `"255 255 255"` o `"220 235 255"`). |

## Instalación
1. Copia la carpeta `addons/` dentro de la carpeta `left4dead2/` del servidor.
2. Reinicia el servidor o cambia de mapa para generar `cfg/sourcemod/l4d2_xMas.cfg`.
