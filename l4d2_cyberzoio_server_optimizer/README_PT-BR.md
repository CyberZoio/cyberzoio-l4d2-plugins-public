# [L4D2] CyberZoio Server Optimizer (`l4d2_cyberzoio_server_optimizer`)

Plugin de otimização de desempenho e redução de *edicts* para servidores de **Left 4 Dead 2**. Remove diretamente do *Entity Lump* do mapa (durante o `OnMapInit`, antes mesmo das entidades nascerem) props físicos decorativos, ragdolls estáticos, vidros quebráveis não essenciais e portas comuns, preservando **100% dos hittables do Tank, portas de saferoom, salas de resgate e eventos de mapa**.

## Créditos
- **Criador:** CyberZoio
- **Versão:** `1.2.0`
- **Dependências:** SourceMod 1.12+, `sdktools` (nativo do SM) + `entitylump` (terceiros)

## Alterações em relação ao Original
- Plugin original criado do zero por **CyberZoio** (não derivado de outro plugin).
- Evoluído até a v1.2.0 com limpeza pré-spawn no `EntityLump`, whitelist de proteção para hittables do Tank, portas de saferoom/resgate/trancadas e vidros de eventos, além de comandos de inspeção (`!czopt_stats`, `!czopt_aim`, `!czopt_near`).

## Funcionalidades
- **Limpeza pré-spawn no Entity Lump (`OnMapInit`):** economiza edicts e CPU desde o carregamento do mapa, sem precisar destruir entidades depois do spawn.
- **Preservação inteligente de gameplay:** mantém automaticamente carros/empilhadeiras/hittables do Tank, vidros de alarme/eventos (ex.: `c1m3_mall`), portas de saferoom, portas de *rescue closet*, portas trancadas e entidades vinculadas a eventos de mapa.
- **Ferramentas de inspeção para admins:** comandos para ver quantas entidades foram removidas no mapa atual e inspecionar qualquer entidade pela mira ou proximidade.

## Comandos (`ADMFLAG_GENERIC`)
| Comando | Descrição |
|---|---|
| `!czopt_stats` | Mostra o resumo de quantas entidades foram removidas do lump do mapa atual. |
| `!czopt_aim` | Inspeciona a entidade na sua mira (`classname`, `model`, `hammerid`, `targetname`). |
| `!czopt_near` | Lista todas as entidades do servidor próximas a você (mesmo sem colisão). |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_server_optimizer.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d2_cyberzoio_server_optimizer_enable` | `1` | Ativa (`1`) ou desativa (`0`) a otimização no `OnMapInit`. |
| `l4d2_cyberzoio_server_optimizer_remove_physics` | `1` | Remove props físicos decorativos (preserva hittables do Tank e props de eventos). |
| `l4d2_cyberzoio_server_optimizer_remove_glass` | `1` | Remove vidros quebráveis comuns (preserva vidros de alarme/evento). |
| `l4d2_cyberzoio_server_optimizer_remove_ragdolls` | `1` | Remove entidades `prop_ragdoll` estáticas do mapa. |
| `l4d2_cyberzoio_server_optimizer_remove_doors` | `1` | Remove `prop_door_rotating` não essenciais (preserva saferoom, rescue closet, trancadas e eventos). |
| `l4d2_cyberzoio_server_optimizer_log` | `1` | Imprime no console/log o resumo de entidades removidas ao carregar cada mapa. |
| `l4d2_cyberzoio_server_optimizer_version` | `1.2.0` | Versão do plugin (somente leitura). |

## Instalação
1. Certifique-se de ter a extensão/plugin `entitylump` instalada.
2. Copie `addons/` para a pasta `left4dead2/` do servidor.
