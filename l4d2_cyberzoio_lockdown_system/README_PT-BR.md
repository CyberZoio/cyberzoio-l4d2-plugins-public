# [L4D1/2] Lockdown System (`l4d2_cyberzoio_lockdown_system`)

Sistema de travamento dinâmico da porta da saferoom final para **Left 4 Dead 1 & 2**: tranca a porta até o time se reunir e acionar a abertura cronometrada, com ondas de horda, spawns opcionais de Tank (*Tank Demolition*), sistema anti-farm, controle anti-spam de porta e contagem regressiva para entrar na saferoom.

## Créditos
- **Autores Originais:** cravenge, Harry
- **Editor / Tradução & Adaptação:** CyberZoio
- **Versão:** `6.1-2024/12/28`
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos do SM) + `left4dhooks`, `multicolors`, `spawn_infected_nolimit` (terceiros)

## Alterações em relação ao Original
- Baseado na versão `6.1` original (cravenge & Harry), editado com a nova ConVar `lockdown_system_l4d_outside_slay_close_door` (padrão `1`) para fechar e trancar permanentemente a porta da saferoom final quando o timer de slay externo termina.
- Empacotado com traduções revisadas (`l4d2_cyberzoio_lockdown_system.phrases.txt`).

## Funcionalidades
- **Abertura cronometrada da saferoom final:** exige um percentual configurável de sobreviventes vivos próximos à porta antes de destravar, com modo aleatório, abertura lenta (*Improved*) ou padrão.
- **Ondas de Horda & Tank Demolition:** invoca hordas e Tanks antes/durante/depois da abertura da porta, além de sistema *Anti-Farm* que mantém a porta trancada caso haja Tank em campo.
- **Contagem para entrar na saferoom:** elimina jogadores que ficarem do lado de fora após o tempo limite (`lockdown_system_l4d_outside_slay_duration`) e fecha/tranca a porta automaticamente.
- **Anti-Spam e Contorno (Glow):** bloqueia bots de abrir/fechar a porta, limita reaberturas, impede spam rápido e colore o contorno da porta (vermelho trancada / cinza destrancada).

## Comandos
*Este plugin não possui comandos de chat/console; opera automaticamente na porta da saferoom final e via arquivo `addons/sourcemod/data/l4d2_cyberzoio_lockdown_system.cfg`.*

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_lockdown_system.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `lockdown_system_l4d_enable` | `1` | Liga (`1`) ou desliga (`0`) o plugin. |
| `lockdown_system_l4d_type` | `0` | Tipo de travamento: `0` = Aleatório, `1` = Improved (abre devagar), `2` = Padrão. |
| `lockdown_system_l4d_duration` | `100` | Tempo (s) para abertura da porta da saferoom final. |
| `lockdown_system_l4d_percentage_survivors_near_saferoom` | `50` | Percentual mínimo de sobreviventes vivos perto da porta para iniciar (`0` = off). |
| `lockdown_system_l4d_mobs` | `5` | Quantidade de ondas de horda (`-1` = infinita, `0` = off, máx `15`). |
| `lockdown_system_l4d_tank_demolition_before` / `_after` | `1` / `1` | Invoca Tank antes e/ou depois da abertura da porta. |
| `lockdown_system_l4d_opening_tank_interval` | `50` | Intervalo (s) para invocar Tank enquanto a porta abre (`0` = off). |
| `lockdown_system_l4d_anti-farm_duration` | `50` | Duração (s) do modo Anti-Farm (mantém porta trancada se houver Tank vivo). |
| `lockdown_system_l4d_outside_slay_duration` | `60` | Tempo (s) após abrir a porta para eliminar sobreviventes fora da saferoom (`0` = off). |
| `lockdown_system_l4d_outside_slay_close_door` | `1` | Fecha e tranca permanentemente a porta quando o timer de slay termina. |
| `lockdown_system_l4d_teleport` | `1` | Teleporta infectados que encostarem na porta por dentro durante abertura (modo `type 2`). |
| `lockdown_system_l4d_open_chance` | `2` | Quantas vezes os sobreviventes podem reabrir a porta após fechada (`0` = nunca, `-1` = ilimitado). |
| `lockdown_system_l4d_spam_bot_disable` / `lockdown_system_l4d_prevent_spam_duration` | `1` / `3.0` | Impede bots de mexer na porta e define cooldown (s) anti-spam. |
| `lockdown_system_l4d_announce` / `lockdown_system_l4d_spam_hint` | `1` / `1` | Anúncios de status e aviso de quem abriu/fechou a porta. |
| `lockdown_system_l4d_count_hint_type` | `2` | Exibição da contagem regressiva: `0` = off, `1` = Chat, `2` = Hint Box, `3` = Centro da tela. |
| `lockdown_system_l4d_lock_glow_color` / `_unlock_glow_color` / `_glow_range` | `255 0 0` / `200 200 200` / `550` | Cores RGB e alcance do glow da porta trancada/destrancada. |

## Instalação
1. Instale as dependências (`left4dhooks`, `multicolors`, `spawn_infected_nolimit`).
2. Copie `addons/` para a pasta `left4dead2/` do servidor.
