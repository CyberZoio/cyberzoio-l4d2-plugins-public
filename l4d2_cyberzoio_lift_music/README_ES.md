# [L4D2] CyberZoio Lift Music (`l4d2_cyberzoio_lift_music`)

Plugin de SourceMod para **Left 4 Dead 2** que reproduce música personalizada de forma aleatoria en ascensores y balsas de mapas oficiales y personalizados.

## Créditos
- **Creador:** CyberZoio
- **Versión:** `1.0.0`
- **Dependencias:** SourceMod 1.11 / 1.12 (`sdktools`, nativo de SourceMod)

## Características
- **Detección automática de ascensores y balsas:** detecta `func_elevator` y `func_tracktrain` en mapas oficiales (`c1m1_hotel`, `c1m4_atrium`, `c3m1_plankcountry`, `c4m2_sugarmill_a`, `c4m3_sugarmill_b`, `c6m3_port`, `c8m3_sewers`, `c8m4_interior`, etc.) y personalizados, con soporte opcional para la carroza de `c5m4_quarter` (`l4d2_cz_lm_floats`) y filtro inteligente que ignora puentes, puertas, helicópteros y entidades decorativas.
- **Lista de reproducción en `.txt`:** añade una canción por línea en `addons/sourcemod/configs/l4d2_cyberzoio_lift_music.txt` (ruta relativa a `left4dead2/sound/`, con nombre visible opcional `ruta.mp3 | Nombre de la Canción`).
- **Shuffle sin repetición:** reproduce todas las canciones de la lista aleatoriamente antes de repetir (`l4d2_cz_lm_no_repeat`).
- **Audio 3D o 2D:** elige entre sonido 3D emitido desde el propio ascensor/balsa (`l4d2_cz_lm_spatial 1`) o sonido 2D directo (`0`), con opción de detener al llegar al destino (`l4d2_cz_lm_stop_on_arrival`).
- **FastDL automático y recarga en vivo:** añade canciones personalizadas a `DownloadsTable` automáticamente y permite recargar el `.txt` con `sm_lm_reload` sin reiniciar el servidor.

## Comandos (Admin)
| Comando | Flag | Descripción |
|---|---|---|
| `sm_lm_reload` (`!lm_reload`) | `ADMFLAG_CONFIG` | Recarga la lista de canciones del archivo `.txt` en tiempo real. |
| `sm_lm_list` (`!lm_list`) | `ADMFLAG_GENERIC` | Lista las canciones cargadas y los ascensores/balsas detectados en el mapa actual. |
| `sm_lm_test [numero]` (`!lm_test`) | `ADMFLAG_GENERIC` | Reproduce una canción aleatoria (o por índice) para prueba inmediata. |
| `sm_lm_stop` (`!lm_stop`) | `ADMFLAG_GENERIC` | Detiene inmediatamente cualquier música en reproducción. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_lift_music.cfg`)
| ConVar | Por defecto | Descripción |
|---|---|---|
| `l4d2_cz_lm_enable` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `l4d2_cz_lm_elevators` | `1` | Reproduce música en ascensores y plataformas (`1` = sí, `0` = no). |
| `l4d2_cz_lm_ferries` | `1` | Reproduce música en balsas (`1` = sí, `0` = no). |
| `l4d2_cz_lm_floats` | `0` | Reproduce música también en la carroza de `c5m4_quarter` (`1` = sí, `0` = no). |
| `l4d2_cz_lm_volume` | `0.8` | Volumen de la música (`0.0` a `1.0`). |
| `l4d2_cz_lm_spatial` | `1` | `1` = sonido 3D desde el ascensor/balsa; `0` = sonido 2D directo. |
| `l4d2_cz_lm_sound_level` | `85` | Alcance del sonido en modo 3D (`50` a `140`). |
| `l4d2_cz_lm_max_distance` | `0.0` | Distancia máxima en modo 2D (`0.0` = todos los jugadores escuchan). |
| `l4d2_cz_lm_require_player` | `0` | `1` = solo inicia si hay un superviviente vivo cerca; `0` = siempre que se mueva. |
| `l4d2_cz_lm_stop_on_arrival` | `1` | `1` = detiene la música al llegar al destino; `0` = deja terminar naturalmente. |
| `l4d2_cz_lm_no_repeat` | `1` | `1` = shuffle sin repetir hasta reproducir toda la lista; `0` = aleatorio puro. |
| `l4d2_cz_lm_announce` | `1` | Anuncio de la canción (`0` = desactivado, `1` = Chat, `2` = Hint Text). |
| `l4d2_cz_lm_download_table` | `1` | Añade canciones personalizadas a la tabla de descargas / FastDL (`1` = sí, `0` = no). |
| `l4d2_cz_lm_config_file` | `l4d2_cyberzoio_lift_music.txt` | Nombre del archivo de lista en `addons/sourcemod/configs/`. |

## Instalación
1. Copia las carpetas `addons/` y `cfg/` dentro del directorio `left4dead2/` de tu servidor.
2. Coloca tus archivos `.mp3` o `.wav` (44100 Hz) en `left4dead2/sound/...` (y en tu FastDL) y añádelos a `addons/sourcemod/configs/l4d2_cyberzoio_lift_music.txt`.
3. Reinicia el servidor o carga el plugin con `sm plugins load l4d2_cyberzoio_lift_music`.
