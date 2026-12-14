# [L4D2] Gift Rewards (`l4d2_cyberzoio_xmas_gift`)

Plugin para **Left 4 Dead 2** que hace que los Infectados Especiales suelten regalos de Navidad (`holiday_gift`) al morir y otorga recompensas aleatorias (Munición, Vida, Velocidad/Adrenalina, Munición Incendiaria o Munición Explosiva) a los sobrevivientes que los recojan.

## Créditos
- **Autor Original:** SilverShot ([AlliedModders](https://forums.alliedmods.net/showthread.php?t=320067)) — funciones adicionales basadas en el fork de `gabuch2` (`1.9.1-gabuch2`)
- **Editor / Correcciones y Traducción:** CyberZoio
- **Versión:** `1.9` (revisado)
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos de SM) + `left4dhooks` y `WeaponHandling` (opcionales)

## Cambios respecto al Original
- **Corrección crítica en la aparición de regalos (`l4d2_gift_rewards_drop`):** se cambió el límite mínimo de la ConVar de `0.0` a `-1.0` (y la comprobación a `< 0.0`). Antes, SourceMod limitaba el valor predeterminado `-1.0` a `0.0`, desactivando por completo los drops.
- **Corrección en el comando `sm_gift`:** se reemplazó `NULL_VECTOR` por una variable local `vAng` en `SetTeleportEndPoint`.
- **Corrección en la detección del modo de juego con `Left4DHooks`:** se usó una variable local al invertir los bits de Versus/Survival en `IsAllowedGameMode()`, evitando alternar el modo global en llamadas repetidas.
- **Integración de funciones del fork `gabuch2` (corregidas):**
  - Efecto nativo de adrenalina en la recompensa de Velocidad (`m_bAdrenalineActive` + evento `adrenaline_used`), funcionando incluso sin `WeaponHandling` (y acumulándose con su aumento de velocidad cuando está instalado).
  - Revivir sobrevivientes incapacitados al recoger un regalo de Vida (requiere `Left4DHooks`).
  - Curación configurable mediante `l4d2_gift_rewards_heal` (`0` = vida permanente completa; `1`–`100` = vida temporal con evento `pills_used`).
  - Control de recarga para armas Tier 3 (M60 y Lanzagranadas) mediante `l4d2_gift_rewards_ammo_refill_tier_3` (requiere `Left4DHooks`) + evento `ammo_pickup`.
  - Anuncios configurables en el chat (`l4d2_gift_rewards_chat_announce`) e *Instructor Hints* (`l4d2_gift_rewards_instructor_announce`), sin fugas de handle de `Event`.
  - Soporte multilenguaje en `en`, `es`, `las`, `pt` y `pt_p` (`l4d2_cyberzoio_xmas_gift.phrases.txt`), con respaldo automático en inglés si falta el archivo de traducciones.
- **Mejoras de estabilidad:** soporte para carga tardía (`g_bLateLoad`), validaciones de cliente/arma, `TIMER_FLAG_NO_MAPCHANGE` y protección contra división por cero en `TimerSize`.

## Funcionalidades
- Aparición automática de `holiday_gift` al matar Infectados Especiales, con contador mínimo de muertes y probabilidad configurable.
- Recompensas aleatorias con pesos configurables:
  - **Munición:** rellena la munición de reserva y el cargador (con `Left4DHooks`), con opción de excluir armas Tier 3.
  - **Vida:** restaura el 100% de vida permanente u otorga vida temporal configurable; revive a sobrevivientes incapacitados (con `Left4DHooks`).
  - **Velocidad:** aplica efecto de adrenalina y, con `WeaponHandling`, aumenta en un 50% la velocidad de disparo, recarga, despliegue y ataque cuerpo a cuerpo.
  - **Munición Incendiaria:** otorga munición incendiaria al arma primaria del jugador (conservando la mira láser y respetando la opción de Tier 3).
  - **Munición Explosiva:** otorga munición explosiva al arma primaria del jugador (conservando la mira láser y respetando la opción de Tier 3).
- Reducción gradual opcional del tamaño del regalo con el tiempo.
- Filtros de activación por modo de juego.

## Comandos
- `sm_gift` *(Admin / Root)* — Genera un regalo donde el administrador está apuntando.
- `sm_gifter` *(Admin / Root)* — Otorga inmediatamente una recompensa aleatoria al administrador.

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_gift.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d2_gift_rewards_allow` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `l4d2_gift_rewards_chance_ammo` | `100` | Peso/probabilidad de la recompensa de munición (`0` = desactivada). |
| `l4d2_gift_rewards_chance_heal` | `100` | Peso/probabilidad de la recompensa de vida (`0` = desactivada). |
| `l4d2_gift_rewards_chance_speed` | `100` | Peso/probabilidad de la recompensa de velocidad/adrenalina (`0` = desactivada). |
| `l4d2_gift_rewards_chance_incendiary` | `100` | Peso/probabilidad de la recompensa de munición incendiaria (`0` = desactivada). |
| `l4d2_gift_rewards_chance_explosive` | `100` | Peso/probabilidad de la recompensa de munición explosiva (`0` = desactivada). |
| `l4d2_gift_rewards_count` | `5` | Cantidad de Infectados Especiales que deben morir antes de permitir el drop (`0` = sin restricción). |
| `l4d2_gift_rewards_drop` | `-1.0` | Probabilidad de drop (`-1.0` = usa `z_holiday_gift_drop_chance` del juego; `0.0` = desactivado; `1.0` = 100%). |
| `l4d2_gift_rewards_size` | `0.0` | Segundos para reducir gradualmente el tamaño del regalo (`0.0` = desactivado). |
| `l4d2_gift_rewards_speed` | `20.0` | Duración (en segundos) del efecto de velocidad/adrenalina. |
| `l4d2_gift_rewards_heal` | `0` | `0` = restaura vida permanente completa; `1`–`100` = otorga esa cantidad de vida temporal. |
| `l4d2_gift_rewards_ammo_refill_tier_3` | `0` | `0` = no recarga armas Tier 3 (M60/Lanzagranadas); `1` = recarga (requiere `Left4DHooks`). |
| `l4d2_gift_rewards_chat_announce` | `1` | Muestra (`1`) u oculta (`0`) el anuncio en el chat al obtener una recompensa. |
| `l4d2_gift_rewards_instructor_announce` | `1` | Muestra (`1`) u oculta (`0`) el *Instructor Hint* al jugador que recogió el regalo. |
| `l4d2_gift_rewards_modes` | `""` | Modos de juego donde el plugin está activo, separados por comas (vacío = todos). |
| `l4d2_gift_rewards_modes_off` | `""` | Modos de juego donde el plugin está desactivado, separados por comas (vacío = ninguno). |
| `l4d2_gift_rewards_modes_tog` | `0` | Filtro por tipo de modo (`0`=Todos, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge; suma de valores). |

## Instalación
1. *(Opcional, recomendado)* Instala `left4dhooks` y/o `WeaponHandling` para habilitar recarga de cargador, control de Tier 3, revivir incapacitados y aumento de velocidad de armas.
2. Copia la carpeta `addons/` dentro de la carpeta `left4dead2/` del servidor.
3. Reinicia el servidor o cambia de mapa para generar `cfg/sourcemod/l4d2_cyberzoio_xmas_gift.cfg`.
