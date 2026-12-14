# [L4D & L4D2] Anti Rush (`l4d2_cyberzoio_anti_rush`)

Plugin para **Left 4 Dead 1 & 2** que mantém o time unido utilizando distância real de *flow* do mapa: desacelera, drena vida ou teleporta de volta para o grupo jogadores que correm muito à frente (*rushers*) ou ficam muito para trás (*slackers*).

## Créditos
- **Autor Original:** SilverShot ([AlliedModders #322392](https://forums.alliedmods.net/showthread.php?t=322392))
- **Editor / Tradução & Adaptação:** CyberZoio
- **Versão:** `1.26`
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos do SM) + `left4dhooks` (terceiros)

## Alterações em relação ao Original
- Baseado na versão `1.26` original (SilverShot), editado com a nova ConVar `l4d_anti_rush_bots` (padrão `0`) para ignorar bots sobreviventes no cálculo de distância média e atuar apenas sobre jogadores humanos.
- Empacotado com traduções revisadas (`l4d2_cyberzoio_anti_rush.phrases.txt`).

## Funcionalidades
- Cálculo preciso baseado na **distância de flow** do mapa (média do grupo de sobreviventes).
- Ações independentes para **quem corre na frente** (desaceleração, teleporte ou dreno de HP) e **quem fica para trás** (teleporte para o grupo ou dreno de HP).
- Avisos prévios configuráveis no chat ou Hint Box, efeito visual de flash na tela e som de alerta ao sofrer penalidade.
- Controle de ativação em finais (incluindo *Gauntlet Finales* no L4D2), durante Tanks ativos, inclusão/exclusão de bots, imunidade por flags de admin e filtros por modo de jogo.

## Comandos
*Este plugin não possui comandos de chat/console; opera automaticamente com base nas ConVars.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_anti_rush.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d_anti_rush_allow` | `1` | Liga (`1`) ou desliga (`0`) o plugin. |
| `l4d_anti_rush_bots` | `0` | `0` = ignora bots (apenas humanos), `1` = inclui bots no cálculo. |
| `l4d_anti_rush_players` | `3` | Mínimo de sobreviventes vivos para o sistema atuar (`>= 3`). |
| `l4d_anti_rush_modes` / `_modes_off` / `_modes_tog` | `""` / `""` / `0` | Filtros de modos de jogo (`0`=Todos, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge). |
| `l4d_anti_rush_finale` | `2` (L4D2) | Ativação em finais: `0` = off, `1` = todos os finais, `2` = apenas finais Gauntlet. |
| `l4d_anti_rush_tanks` | `1` | Mantém o Anti-Rush ativo durante Tanks (`1` = sim, `0` = não). |
| `l4d_anti_rush_flags` / `l4d_anti_rush_ignore` | `""` / `0` | Flags imunes ao Anti-Rush e se entram no cálculo de distância média. |
| `l4d_anti_rush_incapped` | `0` | Quantos sobreviventes caídos para ignorá-los no cálculo. |
| `l4d_anti_rush_type` | `1` | Ação para *rushers*: `0` = ignorar (só HP), `1` = desacelerar, `2` = teleportar de volta. |
| `l4d_anti_rush_type2` | `1` | Ação para *slackers*: `0` = ignorar (só HP), `1` = teleportar para o grupo. |
| `l4d_anti_rush_range_lead` / `l4d_anti_rush_range_last` | `3000.0` / `3000.0` | Distância de flow (à frente / atrás) para aplicar penalidade (`0.0` desativa atrasados). |
| `l4d_anti_rush_warn_lead` / `l4d_anti_rush_warn_last` | `2500.0` / `2500.0` | Distância de flow para começar a avisar o jogador. |
| `l4d_anti_rush_slow` | `75.0` | Velocidade máxima quando desacelerado. |
| `l4d_anti_rush_health` / `l4d_anti_rush_health2` | `0` / `0` | Dano por segundo em *rushers* e *slackers* (`0` = desativado). |
| `l4d_anti_rush_flash` / `l4d_anti_rush_sound` | `1` / `player/neck_snap_01.wav` | Flash na tela (`1`=vermelho, `2`=branco, `3`=preto) e som ao perder HP. |
| `l4d_anti_rush_text` / `_time` / `_warn_time` | `1` / `10` / `15.0` | Tipo de aviso (`0`=off, `1`=chat, `2`=hint) e intervalos de repetição. |

## Instalação
1. Instale `left4dhooks`.
2. Copie `addons/` para a pasta `left4dead2/` do servidor.
