# [L4D & L4D2] Rescue Vehicle Leave Timer (`l4d2_cyberzoio_rescue_vehicle_leave_timer`)

Plugin para **Left 4 Dead 1 & 2** que inicia uma contagem regressiva quando o veículo de resgate chega no final da campanha. Quando o tempo acaba, todos os sobreviventes que não estiverem dentro do veículo ou da zona de resgate são eliminados (com efeitos opcionais de ataque aéreo no L4D2), evitando enrolação no finale.

## Créditos
- **Autor Original:** HarryPotter ([Steam Profile](https://steamcommunity.com/profiles/76561198026784913/)) — efeitos de AirStrike baseados no plugin de Silvers (adaptado por SupermenCJ)
- **Editor / Correções & Tradução:** CyberZoio
- **Versão:** `2.5-2026/7/23` (revisado)
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos do SM) + `left4dhooks`, `multicolors` (terceiros)

## Alterações em relação ao Original
- **Correção crítica de detecção da zona de resgate (`c2m5_concert` e outros mapas):** substituída a busca antiga (`vecAreaCenter[2] <= pos[2]`, que falhava em triggers brush com `m_vecAbsOrigin` em `{0, 0, 0}` como as arquibancadas do Dark Carnival Finale) por `FindRescueAreaTriggers()`, que ignora triggers desativados (`m_bDisabled != 0`), valida a área pela `NAV_SPAWN_RESCUE_VEHICLE` no centro real em coordenadas de mundo e suporta múltiplos triggers ativos.
- **Proteção fail-safe contra wipe falso:** caso nenhum trigger de resgate ativo seja encontrado no mapa, o plugin aborta o slay em vez de eliminar todos os sobreviventes.
- **Uso nativo de `L4D_IsTouchingTrigger` (`left4dhooks`):** usado como método principal de verificação, mantendo o `SDKCall` da gamedata como fallback.
- **Proteção contra timers após a decolagem:** checagens de `g_bFinalEnd`, `!g_bCvarAllow` e `HasValidActiveRescueTrigger()` nos timers de contagem, ataque aéreo, explosão e slay para evitar mortes após `finale_vehicle_leaving`.
- **Correções menores:** corrigido o delay inválido `"6.5.0"` para `"6.5"` na remoção do modelo do F18 e adicionada verificação de entidade válida antes de `EmitSoundToAll` na explosão de bombas.
- **Traduções:** empacotado com traduções revisadas em PT-BR, PT-PT, ES e LAS (`l4d2_cyberzoio_rescue_vehicle_leave_timer.phrases.txt`).

## Funcionalidades
- Contagem regressiva automática no evento `finale_vehicle_ready` com tempo, tipo de aviso e ataque aéreo configuráveis globalmente ou por mapa em `addons/sourcemod/data/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`.
- Exibição da contagem no chat, Hint Box ou texto central, acompanhada de alarme sonoro.
- Efeitos opcionais de ataque aéreo no L4D2 (caças F18, mísseis, explosões, tremores e falas dos sobreviventes).
- Eliminação apenas dos sobreviventes fora da zona/veículo de resgate ao término do tempo.
- Filtros de ativação por modo de jogo.

## Comandos
*Este plugin não possui comandos de chat/console; opera automaticamente com base nas ConVars e no arquivo de dados por mapa.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d_rescue_vehicle_leave_timer_allow` | `1` | Liga (`1`) ou desliga (`0`) o plugin. |
| `l4d_rescue_vehicle_leave_timer_modes` | `""` | Modos de jogo em que o plugin fica ativo, separados por vírgula (vazio = todos). |
| `l4d_rescue_vehicle_leave_timer_modes_off` | `""` | Modos de jogo em que o plugin fica desativado, separados por vírgula (vazio = nenhum). |
| `l4d_rescue_vehicle_leave_timer_modes_tog` | `0` | Filtro por tipo de modo (`0`=Todos, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge; soma de valores). |

## Configuração por Mapa (`addons/sourcemod/data/l4d2_cyberzoio_rescue_vehicle_leave_timer.cfg`)
- `time`: tempo em segundos para embarcar no resgate (`0` desativa o plugin naquele mapa, ex.: `c5m5_bridge`, `c7m3_port`).
- `announce_type`: modo de exibição da contagem (`0`=desativado, `1`=chat, `2`=Hint Box, `3`=texto central).
- `airstrike_enable`: ativa (`1`) ou desativa (`0`) os efeitos de ataque aéreo no L4D2.

## Instalação
1. Instale `left4dhooks`.
2. Copie `addons/` para a pasta `left4dead2/` (ou `left4dead/`) do servidor.
