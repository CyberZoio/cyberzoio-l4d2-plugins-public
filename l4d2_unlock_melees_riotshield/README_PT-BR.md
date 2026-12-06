# [L4D2] Unlock All Melees & Riot Shield (`l4d2_unlock_melees_riotshield`)

Conversão completa para **SourceMod 1.12** dos VPKs de desbloqueio de armas corpo a corpo, liberando **todas as 14 armas melee do Left 4 Dead 2 — incluindo o Riot Shield (Escudo)** — em todas as campanhas oficiais e customizadas.

## Créditos
- **Autor Original (VPKs):** Doktor haus
- **Conversor para SourceMod 1.12 / Editor:** CyberZoio
- **Versão:** `1.0.0`
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos do SM) + `l4d_info_editor` (terceiros)

## Alterações em relação ao Original
- Convertido dos VPKs originais (Doktor haus) para **SourceMod 1.12** via `l4d_info_editor` (100% *server-side*, sem precisar de VPK nos clientes).
- Adicionadas ConVars de randomização de spawns (`l4d2_umr_randomize_spawns`, `l4d2_umr_replace_all_spawns`), chance dedicada para Riot Shield (`l4d2_umr_riotshield_chance`) e comandos `!riotshield` / `!givemelee`.

## Funcionalidades
- Desbloqueia todas as armas melee (incluindo o **Riot Shield**) em qualquer campanha via `l4d_info_editor`, sem precisar instalar VPKs no cliente.
- Randomiza automaticamente os spawns `weapon_melee_spawn` genéricos (`any`) entre todas as melees liberadas — e opcionalmente também os spawns fixos.
- Chance percentual dedicada para o **Riot Shield** aparecer nos spawns randomizados (`l4d2_umr_riotshield_chance`).
- Comandos administrativos para receber o Riot Shield ou qualquer melee desbloqueada na hora.

## Comandos (`ADMFLAG_CHEATS`)
| Comando | Descrição |
|---|---|
| `!riotshield` | Entrega um Riot Shield para você. |
| `!givemelee <nome_melee>` | Entrega qualquer arma melee desbloqueada (ex.: `katana`, `fireaxe`, `riotshield`, `shovel`, `pitchfork`). |

## ConVars (`cfg/sourcemod/l4d2_unlock_melees_riotshield.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d2_umr_enable` | `1` | Ativa (`1`) ou desativa (`0`) o plugin. |
| `l4d2_umr_melees` | *(14 melees)* | Lista separada por ponto e vírgula (`;`) das armas melee liberadas em todas as campanhas. |
| `l4d2_umr_randomize_spawns` | `1` | Randomiza entidades `weapon_melee_spawn` do tipo `any` entre todas as melees liberadas. |
| `l4d2_umr_replace_all_spawns` | `0` | Também randomiza spawns fixos de melee (não apenas `any`). |
| `l4d2_umr_riotshield_chance` | `0` | Chance percentual customizada (`1`–`100`) de um spawn randomizado virar Riot Shield (`0` = peso igual às demais). |

## Instalação
1. Instale a dependência `l4d_info_editor`.
2. Copie `addons/` para a pasta `left4dead2/` do servidor.
