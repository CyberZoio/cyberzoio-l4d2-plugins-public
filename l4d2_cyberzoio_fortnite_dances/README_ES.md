# [L4D1/L4D2] Fortnite Dances / Emotes (`l4d2_cyberzoio_fortnite_dances`)

Plugin de SourceMod que permite a los jugadores realizar bailes y gestos de Fortnite en **Left 4 Dead 1 y 2**, con cámara en tercera persona, música sincronizada, menú interactivo y comandos de administración.

## Créditos
- **Autores Originales:** Kodua, Franc1sco franug, TheBO$$, Aleexxx, Foxhound, nearly civilized, Ferks-FK, gvazdas
- **Editor / Adaptación y Empaquetado:** CyberZoio
- **Versión:** `2.5.0`
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `adminmenu` (nativos de SM) + `left4dhooks`, `colors` (terceros)

## Cambios respecto al Original
- Añadida verificación automática de `cl_downloadfilter` y `cl_allowdownload` + `SDKHook_SetTransmit` (con soporte *late-load*) para ocultar modelos y bloquear comandos a jugadores con descargas personalizadas desactivadas (evita modelos `ERROR`).
- Añadida la ConVar `sm_emotes_block_nonhumanoid` para bloquear bailes en Spitter, Jockey y Charger en L4D2 (esqueletos incompatibles).
- Empaquetado con traducciones revisadas (`l4d2_cyberzoio_fortnite_dances.phrases.txt`) y archivos listos para FastDL.

## Funcionalidades
- Menú completo de bailes y gestos (`!emotes`, `!dance`) con reproducción de audio sincronizado.
- Soporte para bailes aleatorios (`!rdance`) y ejecución directa por ID (`!doemote <id>`).
- Cámara automática en 3ª persona al bailar, ocultación opcional de armas y retorno a la posición inicial al terminar.
- Protección automática en L4D2 para bloquear esqueletos incompatibles (Spitter, Jockey y Charger).
- Registro automático en FastDL para `models/player/kodua/fnemotes_nearlycivilized_v2.mdl` y archivos de sonido.

## Comandos

### Jugadores
| Comando | Descripción |
|---|---|
| `!emotes` / `!emote` / `!dances` / `!dance` | Abre el menú de bailes y gestos. |
| `!rdance` | Ejecuta un baile aleatorio. |
| `!doemote <id>` / `!dodance <id>` | Ejecuta un gesto específico por ID (`-1` para detener). |
| `!stopemote` / `!stopdance` | Detiene el baile actual. |

### Administradores (`ADMFLAG_GENERIC`)
| Comando | Descripción |
|---|---|
| `!setemotes <objetivo> [id]` / `!setemote` / `!setdances` / `!setdance` | Fuerza a un jugador a ejecutar un gesto (`-1` para detener). |
| `!danceall` | Fuerza a todos los jugadores del servidor a bailar. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_fortnite_dances.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `sm_emotes_sounds` | `1` | Activa (`1`) o desactiva (`0`) los sonidos (se aplica en el siguiente mapa). |
| `sm_emotes_cooldown` | `1.0` | Tiempo de espera en segundos entre bailes (`0` o `-1` = sin espera). |
| `sm_dances_admin_flag_menu` | `""` | Flag de admin requerida para el menú (vacío = todos los jugadores). |
| `sm_emotes_hide_weapons` | `1` | Oculta las armas mientras se baila (`1` = sí, `0` = no). |
| `sm_emotes_hide_enemies` | `0` | Oculta jugadores enemigos al bailar (`1` = sí, `0` = no). |
| `sm_emotes_teleportonend` | `1` | Teletransporta al jugador a su posición inicial al terminar. |
| `sm_emotes_speed` | `0.84` | Velocidad de reproducción de las animaciones. |
| `sm_emotes_block_nonhumanoid` | `1` | Bloquea bailes para Spitter, Jockey y Charger en L4D2. |

## Instalación
1. Copia `addons/`, `models/` y `sound/` en la carpeta `left4dead2/` de tu servidor.
2. Sube los archivos `.bz2` (modelo y sonidos) a tu servidor FastDL.
