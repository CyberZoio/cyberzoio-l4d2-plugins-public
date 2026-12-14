# [L4D(2)] CyberZoio MultiSlots & CreateSurvivorBot (`l4d2_cyberzoio_multislots` + `l4d2_cyberzoio_createsurvivorbot`)

Pacote completo para servidores **5+ jogadores** no Left 4 Dead 1 & 2, gerenciando slots extras de sobreviventes, bots sobreviventes sem limite, equipamentos iniciais, medkits extras e balanceamento.

## Créditos
- **Autores Originais (MultiSlots Improved):** SwiftReal, MI 5, ururu, KhMaIBQ, HarryPotter
- **Autores Originais (CreateSurvivorBot):** MicroLeo (port por Dragokas), Harry
- **Revisão / Correções de Bugs / Editor:** CyberZoio
- **Versões:** `l4d2_cyberzoio_multislots` (`7.4-2026/4/16`) | `l4d2_cyberzoio_createsurvivorbot` (`1.0h-2024/12/13`)
- **Dependências:** SourceMod 1.12+, `sdktools`, `left4dhooks`, `multicolors`, `l4dtoolz` (com `+sv_setmax 31 -maxplayers 31`)

## Alterações em relação ao Original
- Renomeado para o padrão `l4d2_cyberzoio_multislots` e `l4d2_cyberzoio_createsurvivorbot` (incluindo gamedata, translations, includes e `.cfg`).
- Corrigidos diversos bugs:
  - `SharedPlugin` corrigido em `l4d2_cyberzoio_createsurvivorbot.inc` para suportar `#undef REQUIRE_PLUGIN`.
  - `NumbersOfPlayersInSurvivorTeam()` corrigido para contar `TEAM_SURVIVORS` em vez de `TEAM_SPECTATORS`.
  - Proteção contra estouro de array em `GetMeleeTable()` (`[32][32]` + limite seguro + checagem de `g_iMeleeClassCount > 0`).
  - Corrigida exceção de tradução em runtime na frase `"Please wait to be revived or rescued"` (faltava o argumento `{1:N}` em duas chamadas).
  - Detecção de crash em `Event_PlayerDisconnect` corrigida (`!= -1` em vez de `> 0`).
  - `SaveObservers()` corrigido (`continue` em vez de `return`), `HasIdlePlayer()` validando se o jogador idle ainda está em jogo, `OnNextFrame()` sem retorno prematuro ao falhar spawn do medkit, `SDKUnhook` com checagem `IsClientInGame`, e limpeza de `g_smSteamIDToOverserver` em `OnPluginEnd()`.
  - Removido kick hardcoded por SteamID.

## Comandos
| Comando | Acesso | Descrição |
|---|---|---|
| `!join` / `!js` | Todos | Entra no time dos sobreviventes (assume bot livre ou cria um novo se abaixo do limite). |
| `!muladdbot <quantidade>` | Admin (`ADMFLAG_ROOT`) | Adiciona bots sobreviventes manualmente. |

## ConVars Principais (`cfg/sourcemod/l4d2_cyberzoio_multislots.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d_multislots_max_survivors` | `10` | Máximo total de sobreviventes permitidos no servidor. |
| `l4d_multislots_min_survivors` | `4` | Mínimo de sobreviventes mantidos em jogo (sobrescreve `survivor_limit`). |
| `l4d_multislots_spawn_survivors_roundstart` | `0` | Se `1`, cria bots extras já no início da rodada até atingir `min_survivors`. |
| `l4d_multislots_saferoom_extra_first_aid` | `1` | Spawna medkits extras na safe inicial para jogadores acima de 4. |
| `l4d_multislots_finale_extra_first_aid` | `1` | Spawna medkits extras ao iniciar o finale para jogadores acima de 4. |
| `l4d_multislots_respawnhp` / `l4d_multislots_respawnbuffhp` | `80` / `20` | HP permanente e temporário ao spawnar sobrevivente 5+. |
| `l4d_multislots_firstweapon` .. `fifthweapon` | `19/5/4/0/0` | Armas e itens iniciais dos novos sobreviventes 5+. |
| `l4d_multislots_respawn_invincibletime` | `3.0` | Tempo de invencibilidade (segundos) ao spawnar fora da safe. |
| `l4d_multislots_no_second_free_spawn` | `0` | Controle de respawn ao reconectar (`0` = livre, `1` = morto após sair da safe, `2` = sempre morto). |

*(Todas as 23 ConVars estão comentadas e prontas em `cfg/sourcemod/l4d2_cyberzoio_multislots.cfg`.)*

## Instalação
1. Copie as pastas `addons/` e `cfg/` para a pasta `left4dead2/` do servidor.
2. Certifique-se de ter **Left 4 DHooks** e **L4DToolz** instalados (`+sv_setmax 31 -maxplayers 31`).
3. Reinicie o servidor ou carregue:
   - `sm plugins load l4d2_cyberzoio_createsurvivorbot`
   - `sm plugins load l4d2_cyberzoio_multislots`
