# [L4D2] Witch Poledance (`l4d2_cyberzoio_witch_poledance`)

Plugin de SourceMod para **Left 4 Dead 2** que crea un espectáculo estilo discoteca / Easter Egg con la **Witch bailando en un tubo de poledance**, usando **100% recursos nativos del juego** (sin VPK ni descargas obligatorias).

## Créditos
- **Creador:** CyberZoio
- **Versión:** `1.1.0`
- **Dependencias:** SourceMod 1.11 / 1.12 (`sdktools`, nativo de SourceMod)

## Características
- **Pista de discoteca neón (3x3 = 9 cuadros o 2x2 = 4 cuadros):** cuadros luminosos de doble marco con animación secuencial recorriendo el perímetro en sentido horario (8 colores neón sincronizados), escalonados por tick para respetar el límite de 32 TempEntities/tick de Source Engine, con transparencia configurable (`l4d2_poledance_floor_alpha`), brillo central por cuadro (`env_sprite`) y luz dinámica central (`light_dynamic`) cambiando de color.
- **Tubo de poledance + 4 focos de escenario en la parte superior:** tubo metálico recto (`models/props_pipes/hotel_pipe007.mdl`, con 7 modelos extra probables mediante comando) y 4 focos encendidos (`models/props_fairgrounds/single_light.mdl`, skin 1) fijados en la cima del tubo con haces volumétricos rotativos de colores (`beam_spotlight` en Magenta, Cian, Verde Lima y Púrpura) y transparencia ajustable (`l4d2_poledance_spots_alpha`).
- **Humo bajo de colores:** emisor `env_smokestack` (`particle/SmokeStack.vmt`) al ~50% de transparencia (`alpha = 128`) sincronizado con los colores de la pista.
- **Witch girando en el tubo:** pose y agarre calibrados (`m_nSequence = 52`), girando suavemente alrededor del tubo con movimiento vertical sutil. Soporta **Witch Normal** y **Witch Novia** (`witch_bride`), además de un menú interactivo en vivo (`!poledance_menu`) para ajustar X/Y/Z, Pitch/Roll/Yaw, animación, fotograma y modelo.
- **Música ambiental 3D en bucle:** audio 3D posicional emitido desde el tubo, personalizable en `cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg` (acepta `.mp3` o `.wav` personalizados con FastDL automático y viene listo con `music/flu/jukebox/save_me_some_sugar_mono.wav` nativa de L4D2) y tiempo de bucle configurable (`l4d2_poledance_music_loop_time`).
- **Spawns guardados por mapa + Activación por proximidad personalizable:** guarda una posición por mapa en `addons/sourcemod/configs/l4d2_cyberzoio_witch_poledance_spawns.cfg` con `!poledance_save` (o `!poledance_save <radio>` / `!poledance_save <X> <Y> <Z>`). Cada mapa puede definir su propio tamaño de trigger — caja 3D (`trigger_size`), radio personalizado (`trigger_distance`), centro del trigger (`trigger_origin`) y auto-stop (`trigger_autostop`) — o usar las ConVars globales. Se activa por proximidad (`l4d2_poledance_trigger_enable "1"`) o al inicio de la ronda (`"0"`).

## Comandos (Admin — `ADMFLAG_GENERIC`)
| Comando | Descripción |
|---|---|
| `!poledance` | Genera el escenario completo + Witch donde estés apuntando. |
| `!poledance_del` | Elimina el escenario, efectos, Witch y detiene la música. |
| `!poledance_save [radio \| X Y Z]` | Guarda la posición actual del escenario (o mira) para el mapa actual, con radio o caja de trigger opcional. |
| `!poledance_unsave` | Elimina el spawn guardado del mapa actual. |
| `!poledance_menu` | Abre el menú interactivo de calibración X/Y/Z, rotación, animación y fotograma. |
| `!poledance_witch_info` | Muestra en el chat y consola todos los valores actuales de la Witch. |
| `!poledance_music` | Activa/desactiva la música ambiental 3D. |
| `!poledance_spots` | Activa/desactiva los 4 focos de colores superiores. |
| `!poledance_spot_skin <0\|1>` | Cambia la skin de los focos (`1` = encendido). |
| `!poledance_smoke <0-255>` | Ajusta la opacidad del humo bajo (`128` = 50%, `0` = apagado). |
| `!poledance_disco` | Activa/pausa la animación de colores del piso. |
| `!poledance_grid <2\|3>` | Alterna entre 4 cuadros (2x2) y 9 cuadros (3x3). |
| `!poledance_size <units>` | Ajusta el tamaño de cada cuadro (por defecto `30.0`). |
| `!poledance_tile <0-3>` | Cambia el estilo de la base (`0` = neón puro). |
| `!poledance_pole <1-8>` | Cambia el modelo del tubo (`1` = `hotel_pipe007.mdl`). |
| `!poledance_pole_z <units>` | Ajusta la altura Z del tubo. |
| `!poledance_pole_rot <pitch> <roll>` | Ajusta la rotación Pitch/Roll del tubo. |
| `!poledance_witch_model` | Alterna entre Witch Normal y Witch Novia. |
| `!poledance_anim <seq\|+\|->` | Cambia la animación de la Witch por número, `+` (siguiente) o `-` (anterior). |
| `!poledance_anim_speed <rate>` | Ajusta la velocidad de animación de la Witch (`0.0` = pose congelada). |
| `!poledance_witch_dist <units>` | Ajusta la distancia radial de la Witch al tubo. |
| `!poledance_witch_side <units>` | Ajusta el desplazamiento lateral tangencial de la Witch en el tubo. |
| `!poledance_witch_z <z> [bob]` | Ajusta la altura Z base de la Witch y la amplitud vertical. |
| `!poledance_witch_speed <grados/s>` | Ajusta la velocidad de giro de la Witch en el tubo. |
| `!poledance_witch_yaw <grados>` | Ajusta la orientación Yaw de la Witch relativa al tubo. |
| `!poledance_witch_rot <pitch> <roll>` | Ajusta la inclinación Pitch/Roll de la Witch en el tubo. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg`)
| ConVar | Por defecto | Descripción |
|---|---|---|
| `l4d2_poledance_trigger_enable` | `1` | `1` = activar por proximidad en spawn guardado; `0` = al inicio de ronda. |
| `l4d2_poledance_trigger_distance` | `350.0` | Distancia en units de un sobreviviente vivo para activar el evento. |
| `l4d2_poledance_trigger_autostop` | `0.0` | Distancia para apagar si todos se alejan (`0` = permanece activo). |
| `l4d2_poledance_music_enable` | `1` | Activa (`1`) o desactiva (`0`) la música ambiental 3D. |
| `l4d2_poledance_music_path` | `music/flu/jukebox/save_me_some_sugar_mono.wav` | Ruta de la música relativa a `sound/` (`.mp3` o `.wav`). |
| `l4d2_poledance_music_loop_time` | `297.0` | Duración en segundos para repetir el bucle (`0` = sin bucle). |
| `l4d2_poledance_music_volume` | `0.85` | Volumen de la música (`0.0` a `1.0`). |
| `l4d2_poledance_music_level` | `75` | Alcance 3D en dB (`60` corto, `75` medio, `85` amplio, `95` lejano). |
| `l4d2_poledance_music_download` | `1` | Añade `sound/<ruta>` a DownloadsTable para FastDL si existe. |
| `l4d2_poledance_spots_enable` | `1` | Activa (`1`) o desactiva (`0`) los 4 focos superiores. |
| `l4d2_poledance_spots_z` | `125.0` | Altura de los focos en la cima del tubo en units. |
| `l4d2_poledance_spots_pitch` | `-75.0` | Inclinación Pitch de los props `single_light.mdl`. |
| `l4d2_poledance_spots_alpha` | `64` | Transparencia de las luces de los focos (`0` = invisible, `64` = 25%, `128` = 50%, `255` = máximo). |
| `l4d2_poledance_floor_alpha` | `64` | Transparencia de las luces y base del piso de discoteca (`0` = invisible, `64` = 25%, `128` = 50%, `255` = máximo). |
| `l4d2_poledance_witch_model` | `0` | `0` = Witch normal, `1` = Witch Novia (`witch_bride`). |
| `l4d2_poledance_witch_seq` | `52` | Secuencia (`m_nSequence`) de animación de la Witch. |
| `l4d2_poledance_witch_cycle` | `0.0` | Fotograma fijo (`0.0`–`1.0`) cuando `rate = 0.0`. |
| `l4d2_poledance_witch_rate` | `0.64` | Velocidad de animación (`0.0` = pose congelada). |
| `l4d2_poledance_witch_dist` | `3.0` | Distancia radial (X) al centro del tubo. |
| `l4d2_poledance_witch_side` | `6.5` | Desplazamiento lateral (Y) en el tubo. |
| `l4d2_poledance_witch_z` | `18.0` | Altura base (Z) en el tubo. |
| `l4d2_poledance_witch_bob` | `5.0` | Amplitud del movimiento vertical. |
| `l4d2_poledance_witch_speed` | `-48.0` | Velocidad de giro en el tubo (grados/s). |
| `l4d2_poledance_witch_yaw` | `164.0` | Orientación Yaw relativa al tubo. |
| `l4d2_poledance_witch_pitch` | `-7.0` | Inclinación Pitch de la Witch. |
| `l4d2_poledance_witch_roll` | `-14.0` | Inclinación Roll de la Witch. |

## Configuración de Spawns y Triggers por Mapa (`addons/sourcemod/configs/l4d2_cyberzoio_witch_poledance_spawns.cfg`)
Cada mapa puede definir su propio tamaño de activación mediante **caja 3D (`trigger_size`)** o **radio personalizado (`trigger_distance`)**, además de un centro desplazado (`trigger_origin`) y distancia de auto-stop (`trigger_autostop`). Si se omiten, se usan las ConVars globales.

```vdf
"PoledanceSpawns"
{
    "c6m2_bedlam"
    {
        "origin"            "1849.136719 4838.884766 -151.968750"
        "yaw"               "-0.040003"
        "trigger_size"      "500.0 300.0 160.0"
        "trigger_origin"    "1849.136719 4838.884766 -151.968750"
        "trigger_autostop"  "0.0"
    }
    "c5m4_quarter"
    {
        "origin"            "-885.457397 1798.152344 80.031250"
        "yaw"               "-178.831345"
        "trigger_distance"  "220.0"
    }
}
```
- **Prioridad:** `trigger_size` (caja AABB `X Y Z` en units) → `trigger_distance` (radio en units) → ConVar `l4d2_poledance_trigger_distance`.
- **Comando en el juego:** `!poledance_save` (conserva el trigger actual), `!poledance_save 500` (guarda radio) o `!poledance_save 400 250 150` (guarda caja `X Y Z`).

## Instalación
1. Copia las carpetas `addons/` y `cfg/` dentro del directorio `left4dead2/` de tu servidor.
2. *(Opcional)* Para usar música personalizada, coloca tu `.mp3` o `.wav` en `left4dead2/sound/...` (y en tu FastDL) y configura `l4d2_poledance_music_path` y `l4d2_poledance_music_loop_time` en `cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg`.
3. Reinicia el servidor o carga el plugin con `sm plugins load l4d2_cyberzoio_witch_poledance`.
