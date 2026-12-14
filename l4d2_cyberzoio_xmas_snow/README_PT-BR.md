# [L4D & L4D2] xMas Snow (`l4d2_cyberzoio_xmas_snow`)

Plugin leve de SourceMod para **Left 4 Dead / Left 4 Dead 2** que adiciona **queda de neve em alta densidade cobrindo todo o mapa** com densidade, velocidade e cor configuráveis, sem downloads obrigatórios.

## Créditos
- **Autor Original:** raziEiL (`disawar1`)
- **Rework da Queda de Neve / Adaptação:** CyberZoio
- **Versão:** `2.0`
- **Dependências:** SourceMod 1.12+, `sdktools` (nativo do SourceMod)

## Alterações em relação ao Original
- **Rework completo da queda de neve em todo o mapa:** subdivide o mapa em uma grade `3x3` a `5x5` de volumes `func_precipitation` (9 a 25 blocos, abaixo do limite `MAX_SNOW_LIST = 32` do cliente) com `SOLID_BBOX` + `FSOLID_NOT_SOLID`, ativando `SNOWFALL_AROUND_PLAYER` e `CreateSnowParticlesRay()` para cobrir tanto o entorno do jogador quanto o cenário distante até 8192 units.
- **Remoção da race condition de destruição/criação:** separa a limpeza das entidades `func_precipitation` antigas da criação das novas por timer, evitando que o destrutor do cliente apague a neve recém-criada.
- **Foco exclusivo em neve:** removida toda a lógica de mensagens periódicas, comandos de felicitações (`!xmas`), música de festa (`!xmas_party`) e arquivos de tradução.

## Funcionalidades
- Queda de neve nativa em alta densidade em todo o mapa com suporte a *late-load* e reconstrução automática no início de cada round.
- Remoção opcional da precipitação original do mapa (`xmas_snow_fix`) e de bloqueadores de precipitação (`xmas_snow_remove_blockers`).
- Controle em tempo real de densidade, velocidade mínima/máxima e cor RGB dos flocos de neve.

## Comandos (Admin — `ADMFLAG_CONFIG`)
| Comando | Descrição |
|---|---|
| `!xmas_snow_reload` (`sm_xmas_snow_reload`) | Reconstrói a grade de neve no mapa atual. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_snow.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `xmas_snow` | `1` | Ativa (`1`) ou desativa (`0`) a queda de neve. |
| `xmas_snow_fix` | `1` | Remove entidades `func_precipitation` originais do mapa antes de criar a neve. |
| `xmas_snow_remove_blockers` | `0` | Remove entidades `func_precipitation_blocker` do mapa (`1` = neva também sob tendas/telhados de prop). |
| `xmas_snow_density` | `100` | Densidade da queda de neve (`1` a `100`, sendo `100` o máximo nativo). |
| `xmas_snow_minspeed` | `25.0` | Velocidade mínima de queda dos flocos (`5.0` a `200.0`). |
| `xmas_snow_maxspeed` | `45.0` | Velocidade máxima de queda dos flocos (`5.0` a `250.0`). |
| `xmas_snow_color` | `255 255 255` | Cor RGB dos flocos de neve (ex: `255 255 255` ou `220 235 255`). |

## Instalação
1. Copie a pasta `addons/` para dentro da pasta `left4dead2/` (ou `left4dead/`) do seu servidor.
2. Reinicie o servidor ou carregue o plugin via `sm plugins load l4d2_cyberzoio_xmas_snow`. O arquivo `cfg/sourcemod/l4d2_cyberzoio_xmas_snow.cfg` será gerado automaticamente.
