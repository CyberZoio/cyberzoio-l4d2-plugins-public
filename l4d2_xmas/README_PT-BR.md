# [L4D & L4D2] xMas (`xMas`)

Plugin temático de Natal e Ano Novo para **Left 4 Dead** e **Left 4 Dead 2** com neve densa cobrindo todas as áreas externas do mapa, mensagens festivas periódicas, envio de felicitações entre jogadores (`/xmas`) e música natalina sob demanda (`sm_xmas_party`).

## Créditos
- **Autor Original:** raziEiL [disawar1], mensagens festivas por Electr000999
- **Editor / Reformulação da Neve & Tradução:** CyberZoio
- **Versão:** `2.0`
- **Dependências:** SourceMod 1.12+, `sdktools` (nativo do SM)

## Alterações em relação ao Original (`1.6` → `2.0`)
- **Correção das áreas externas sem neve:** no plugin original, o volume `func_precipitation` era teleportado para `vMins + vMax` (o dobro do centro do mapa), deslocando a neve para fora de metade do cenário, além de aplicar `m_vecMins`/`m_vecMaxs` *antes* do `DispatchSpawn` (que resetava os limites). Agora os volumes cobrem 100% dos limites do mundo (`m_WorldMins`/`m_WorldMaxs`) com margem de segurança.
- **Aumento drástico na densidade e área de cobertura dos flocos:**
  - Substituído o modelo `.bsp` por sprite invisível (`materials/particle/snow.vmt` sob `kRenderEnvironmental`) com `SOLID_BBOX` + `FSOLID_NOT_SOLID` (sem nenhuma colisão física no jogo). Isso permite que `CSnowFallManager::StandingInSnowVolume()` detecte o jogador dentro do volume e ative o modo denso `SNOWFALL_AROUND_PLAYER` (taxa máxima nativa de emissão ao redor do jogador) em vez de desperdiçar >99% dos flocos pelo mapa inteiro.
  - Subdivisão automática do mapa em uma **grade de 3x3 até 5x5 blocos** (9 a 25 entidades `func_precipitation`, sempre abaixo do limite `MAX_SNOW_LIST = 32` do cliente), todos com `FL_EDICT_ALWAYS`. Os blocos adiante na linha de visão ativam `m_bRayParticles = true` (`CreateSnowParticlesRay`), preenchendo o cenário distante até 8192 unidades à frente da câmera, mantendo interiores protegidos pelo trace até o céu.
- **Eliminação da race condition de destruição:** entidades `func_precipitation` antigas são removidas antes e a nova grade é criada após um breve atraso (`0.2s`/`0.3s`), evitando que o destrutor `SnowFallManagerDestroy()` do cliente apague a neve recém-criada.
- **Novas ConVars de personalização da neve:** densidade (`xmas_snow_density`), velocidade mínima/máxima de queda (`xmas_snow_minspeed`/`xmas_snow_maxspeed`), cor RGB (`xmas_snow_color`) e remoção opcional de `func_precipitation_blocker` (`xmas_snow_remove_blockers`).
- **Novo comando de admin:** `sm_xmas_snow_reload` para reconstruir a grade de neve no mapa atual sem trocar de fase.
- **Modernização e traduções:** reescrito em SourcePawn 1.12 (`#pragma newdecls required`), suporte a *late-load*, correção de vazamento de handle de timer, correção dos placeholders (`#format`) e traduções em `en`, `es`, `las`, `pt`, `pt_p` e `ru`.

## Funcionalidades
- Neve contínua e densa em todas as áreas abertas do mapa (respeitando tetos/interiores).
- Mensagens periódicas de Natal e Ano Novo exibidas na tela para todos os jogadores.
- Sistema de envio de felicitações entre jogadores via chat (`/xmas`), com limite anti-spam por mapa.
- Música natalina ativável/desativável por administradores (`sm_xmas_party`).

## Comandos
- `sm_xmas <Nome> "<Mensagem>"` *(Todos os jogadores)* — Envia uma mensagem de felicitação para outro jogador no chat e no hint.
- `sm_xmas_party` *(Admin / Kick)* — Liga ou desliga a música natalina para todos os jogadores.
- `sm_xmas_snow_reload` *(Admin / Config)* — Reconstrói imediatamente a grade de neve no mapa atual.

## ConVars (`cfg/sourcemod/l4d2_xMas.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `xmas_messages` | `1` | Liga (`1`) ou desliga (`0`) as mensagens de Natal do `phrases` (mensagens periódicas, avisos de música e `/xmas`). |
| `xmas_timer` | `300` | Intervalo em segundos para exibir mensagens festivas (`0` = desativa). |
| `xmas_msg` | `2` | Máximo de mensagens de felicitação (`/xmas`) que cada jogador pode enviar por mapa. |
| `xmas_snow` | `1` | Liga (`1`) ou desliga (`0`) a neve. |
| `xmas_snow_fix` | `1` | Remove entidades `func_precipitation` originais do mapa antes de criar a neve (`1` = sim). |
| `xmas_snow_remove_blockers` | `0` | Remove `func_precipitation_blocker` do mapa (`1` = também neva sob tendas/telhados feitos apenas de props). |
| `xmas_snow_density` | `100` | Densidade/taxa de emissão da neve (`1` a `100`; `100` = taxa máxima nativa). |
| `xmas_snow_minspeed` | `25.0` | Velocidade mínima de queda dos flocos (`5.0` a `200.0`). |
| `xmas_snow_maxspeed` | `45.0` | Velocidade máxima de queda dos flocos (`5.0` a `250.0`). |
| `xmas_snow_color` | `"255 255 255"` | Cor RGB dos flocos (ex.: `"255 255 255"` ou `"220 235 255"`). |

## Instalação
1. Copie a pasta `addons/` para dentro da pasta `left4dead2/` do servidor.
2. Reinicie o servidor ou troque de mapa para gerar `cfg/sourcemod/l4d2_xMas.cfg`.
