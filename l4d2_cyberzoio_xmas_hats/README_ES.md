# [L4D2] Santa Hats (`l4d2_cyberzoio_xmas_hats`)

Plugin de SourceMod para **Left 4 Dead 2** que coloca gorros de Navidad en la cabeza de **supervivientes**, **infectados especiales (incluido el Tank)** y **Witches**, con menú de ajuste individual guardado por jugador, selección de color (Rojo/Azul) y protección automática contra modelos `ERROR`.

## Créditos
- **Creador del Plugin:** CyberZoio
- **Modelo del Gorro (B.M.O.C.):** Valve (Team Fortress 2) / Noel TF2 ([GameBanana #206125](https://gamebanana.com/mods/206125))
- **Versión:** `1.5.3`
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `clientprefs` (nativos de SM; sin dependencias externas)

## Cambios respecto al Original
- Plugin original creado desde cero por **CyberZoio** (v1.5.3), usando el modelo B.M.O.C. (Valve / Noel TF2) reubicado a `models/santahats/` con materiales `.vmt` limpios para L4D2 (sin proxies de TF2 ni conflictos de rutas).
- Incluye menú individual `!santahatmenu` guardado con `clientprefs`, selección de color (Rojo/Azul), protección `SDKHook_SetTransmit` contra `ERROR`, fallback automático de attachments de cabeza para Especiales y ConVars separadas para Tank y Witch (desactivados por defecto mientras se calibran).

## Funcionalidades
- **Cobertura optimizada (ligera):** equipa gorros en supervivientes, infectados especiales (con detección automática del attachment de cabeza `eyes`/`forward`/`mouth`/`smoker_mouth`/`head` y escala calibrada para Tank, Boomer, Charger y Jockey) y Witches — sin tocar infectados comunes.
- **Menú personal `!santahatmenu`:** permite a cada jugador elegir color (**Rojo** o **Azul**), ajustar posición (X/Y/Z), rotación (Pitch/Yaw/Roll), escala (`0.50`–`2.00`), activar/desactivar o restaurar el valor por defecto — guardado automáticamente en cookie (`l4d2_santa_hats_prefs`) para adaptarse a skins personalizadas.
- **Visibilidad inteligente:** oculta tu propio gorro en primera persona y en modo fantasma de infectados (Versus), manteniéndolo visible en tercera persona y para los demás jugadores.
- **Protección contra `ERROR`:** verifica `cl_downloadfilter` y `cl_allowdownload` del cliente y oculta todos los gorros mediante `SDKHook_SetTransmit` (además de bloquear los comandos) para quienes tienen desactivadas las descargas personalizadas.
- **FastDL integrado:** registra automáticamente los 7 archivos (`models/santahats/` y `materials/models/santahats/`) en `AddFileToDownloadsTable` sin necesidad de `.txt` externo.

## Comandos

### Jugadores
| Comando | Descripción |
|---|---|
| `!santahatmenu` / `!gorromenu` | Abre el menú individual de ajuste (color, posición, rotación, escala, activar/desactivar y restaurar). |
| `!gorro` / `!santahat` | Activa o desactiva rápidamente tu propio gorro. |

### Administradores (`ADMFLAG_GENERIC`)
| Comando | Descripción |
|---|---|
| `!santahatpos <x> <y> <z>` | Cambia la posición predeterminada global (predeterminado: `-1.0 0.0 -5.0`). |
| `!santahatang <pitch> <yaw> <roll>` | Cambia la rotación predeterminada global (predeterminado: `-45.0 0.0 0.0`). |
| `!santahatscale <valor>` | Cambia la escala predeterminada global (predeterminado: `1.0`). |
| `!santahatinfo` | Muestra posición/rotación/escala predeterminadas, conteo de comunes, estado de `DownloadTable` y del cliente. |
| `!santahatreload` | Recrea todos los gorros activos en el mapa. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_hats.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d2_santahat_enable` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `l4d2_santahat_survivors` | `1` | Coloca gorro a los supervivientes (`1` = sí, `0` = no). |
| `l4d2_santahat_specials` | `1` | Coloca gorro a los infectados especiales (excepto Tank) (`1` = sí, `0` = no). |
| `l4d2_santahat_tank` | `0` | Coloca gorro al Tank (`1` = sí, `0` = no). |
| `l4d2_santahat_witch` | `0` | Coloca gorro a la Witch (`1` = sí, `0` = no). |
| `l4d2_santahat_skin_team` | `0` | `0` = rojo por defecto (o el color elegido por el jugador), `1` = fuerza azul en infectados. |

## Instalación
1. Copia `addons/`, `models/` y `materials/` en la carpeta `left4dead2/` de tu servidor.
2. Sube las carpetas `models/` y `materials/` desde `bz2 - fastdl files/` a la raíz de tu servidor FastDL.
