# [L4D & L4D2] Lift Music (`l4d_lift_music`)

Reproduce música aleatoria configurable cuando los supervivientes viajan dentro de los ascensores oficiales o en la balsa (ferry) de **Swamp Fever (`c3m1_plankcountry`)** en **Left 4 Dead 1 & 2**.

## Créditos
- **Autor Original:** SilverShot (`https://forums.alliedmods.net/showthread.php?t=157267`)
- **Actualización / Correcciones (SM 1.12 + c3m1 Ferry):** CyberZoio
- **Versión:** `1.6.1`
- **Dependencias:** SourceMod 1.12+, `sdktools` (nativo de SM; sin dependencias externas)

## Cambios respecto al Original (`1.5` -> `1.6.1`)
- Añadidas las ConVars `l4d_lift_music_level` (predeterminado `120`, mayor radio de sonido en ascensores/balsa) y `l4d_lift_music_volume` (predeterminado `1.0`) con `AutoExecConfig`.
- Añadido soporte para la **balsa (ferry)** de **Swamp Fever** (`c3m1_plankcountry`), usando `ferry_tram_button_relay` (inicio), `ferry_tram` (emisor 3D) y `ferry_tram_end_relay` (parada).
- Corregidos avisos de compilación en SourceMod 1.12 (`tmrStart` sin retorno explícito).
- Corregida la inicialización/reinicio de `g_iElevator` a `INVALID_ENT_REFERENCE` (evitando referencias no deseadas a la entidad `0` / `worldspawn`).
- Corregida la detención de la música en `round_start`, `round_end`, `OnMapEnd` y `OnPluginEnd`.
- Corregidos posibles hooks duplicados y superposición de música en múltiples eventos `round_start`.
- Corregida la detección del ascensor en `c6m3_port` para apuntar específicamente a `generator_elevator`.
- Corregido el consumo prematuro de los hooks `OnReachedTop` / `OnReachedBottom`.
- Aumentado el buffer de rutas de audio a `PLATFORM_MAX_PATH` e ignoradas las líneas de comentarios (`//`, `;`, `#`) en el archivo de configuración.

## Mapas Soportados
- **L4D2:** `c1m1_hotel`, `c1m4_atrium`, `c3m1_plankcountry` (balsa/ferry), `c4m2_sugarmill_a`, `c4m3_sugarmill_b`, `c6m3_port`, `c8m4_interior`.
- **L4D1:** `l4d_hospital04_interior`, `l4d_vs_hospital04_interior`.

## Comandos
*Este plugin no tiene comandos de chat/consola; funciona automáticamente.*

## ConVars (`cfg/sourcemod/l4d_lift_music.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d_lift_music_version` | `1.6.1` | Versión del plugin Lift Music. |
| `l4d_lift_music_level` | `120` | Nivel de sonido en dB que controla el radio de alcance (`0` = global/sin atenuación, `75` = valor original, `100`–`140` = radio amplio). |
| `l4d_lift_music_volume` | `1.0` | Volumen de reproducción de la música (`0.1` a `1.0`). |

## Configuración (`addons/sourcemod/data/l4d_lift_music.cfg`)
Agrega una ruta de sonido por línea (relativa a la carpeta `sound/`, hasta 32 pistas). Las líneas que comienzan con `//`, `;` o `#` se ignoran.

## Instalación
1. Copia `addons/` en la carpeta `left4dead2/` (o `left4dead/`) del servidor.
2. Edita `addons/sourcemod/data/l4d_lift_music.cfg` con las rutas de música deseadas.
3. Reinicia el servidor o recarga el plugin.
