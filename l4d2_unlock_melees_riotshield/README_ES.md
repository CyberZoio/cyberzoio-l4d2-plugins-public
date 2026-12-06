# [L4D2] Unlock All Melees & Riot Shield (`l4d2_unlock_melees_riotshield`)

Conversión completa a **SourceMod 1.12** de los VPKs de desbloqueo de armas cuerpo a cuerpo, liberando **las 14 armas melee de Left 4 Dead 2 — incluido el Riot Shield (Escudo)** — en todas las campañas oficiales y personalizadas.

## Créditos
- **Autor Original (VPKs):** Doktor haus
- **Conversor a SourceMod 1.12 / Editor:** CyberZoio
- **Versión:** `1.0.0`
- **Dependencias:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos de SM) + `l4d_info_editor` (terceros)

## Cambios respecto al Original
- Convertido de los VPKs originales (Doktor haus) a **SourceMod 1.12** mediante `l4d_info_editor` (100% del lado del servidor, sin VPK en clientes).
- Añadidas ConVars de aleatorización de spawns (`l4d2_umr_randomize_spawns`, `l4d2_umr_replace_all_spawns`), probabilidad dedicada para Riot Shield (`l4d2_umr_riotshield_chance`) y comandos `!riotshield` / `!givemelee`.

## Funcionalidades
- Desbloquea todas las armas melee (incluido el **Riot Shield**) en cualquier campaña mediante `l4d_info_editor`, sin necesidad de VPKs en el cliente.
- Aleatoriza automáticamente los spawns genéricos (`any`) de `weapon_melee_spawn` entre todas las armas desbloqueadas, y opcionalmente también los spawns fijos.
- Probabilidad porcentual dedicada para que aparezca el **Riot Shield** en spawns aleatorios (`l4d2_umr_riotshield_chance`).
- Comandos administrativos para obtener el Riot Shield o cualquier arma melee al instante.

## Comandos (`ADMFLAG_CHEATS`)
| Comando | Descripción |
|---|---|
| `!riotshield` | Te entrega un Riot Shield. |
| `!givemelee <nombre_melee>` | Te entrega cualquier arma melee desbloqueada (ej.: `katana`, `fireaxe`, `riotshield`, `shovel`, `pitchfork`). |

## ConVars (`cfg/sourcemod/l4d2_unlock_melees_riotshield.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d2_umr_enable` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `l4d2_umr_melees` | *(14 melees)* | Lista separada por punto y coma (`;`) de armas melee desbloqueadas en todas las campañas. |
| `l4d2_umr_randomize_spawns` | `1` | Aleatoriza entidades `weapon_melee_spawn` tipo `any` entre todas las melees desbloqueadas. |
| `l4d2_umr_replace_all_spawns` | `0` | También aleatoriza spawns fijos de melee (no solo `any`). |
| `l4d2_umr_riotshield_chance` | `0` | Probabilidad porcentual (`1`–`100`) de que un spawn aleatorio sea Riot Shield (`0` = peso igual). |

## Instalación
1. Instala la dependencia `l4d_info_editor`.
2. Copia `addons/` en la carpeta `left4dead2/` de tu servidor.
