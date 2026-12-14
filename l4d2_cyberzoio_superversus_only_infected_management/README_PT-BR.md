# [L4D2] CyberZoio SuperVersus Only Infected Management (`l4d2_cyberzoio_superversus_only_infected_management`)

Versão enxuta e corrigida do **Super Versus Reloaded** focada **exclusivamente no gerenciamento de Infectados** (limites, dificuldade dinâmica para 5+ sobreviventes e spawn de bots SI extras), sem interferir no gerenciamento de sobreviventes, bots sobreviventes, medkits, AFK ou menus de time.

## Créditos
- **Autores Originais (Super Versus Reloaded):** DDRKhat, Marcus101RR, Merudo, Foxhound27, Senip, RainyDagger, Shao
- **Adaptação / Correções / Editor:** CyberZoio
- **Versão:** `2.6-infected`
- **Dependências:** SourceMod 1.12+, `sdktools` (opcional: Left 4 DHooks / Left 4 Downtown para `director_si_more` no Co-op; não requer mais gamedata `.txt`)

## Alterações em relação ao Original
- Removida toda a lógica de gerenciamento de sobreviventes (limites de sobreviventes, criação/kick de bots sobreviventes, medkits extras, respawn/armas, correção de idle/AFK, menu de times e comandos `!join`/`!survivor`/`!infected`/`!spectate`/`!afk`/`!teams`).
- Removida a dependência de gamedata (`l4d_superversus.txt`).
- Corrigidos diversos bugs no gerenciamento de infectados:
  - Fila de spawn de SI corrigida (`=` em vez de `==` ao limpar o SI mais antigo).
  - `GetSiType()` substituído por `m_zombieClass` com verificação de limites (antes comparava caminho `.mdl` e nunca contava as classes corretamente).
  - Corrigida inversão de `z_versus_jockey_limit` e `z_versus_charger_limit`.
  - Corrigida aplicação de HP do Tank via `userid` com validação de cliente/entidade.
  - Corrigida restauração de `m_lifeState` real em `SiSpawn()`.
  - Corrigidos vazamentos de timers, limpeza de fila entre rodadas e null-checks em todas as ConVars da engine.

## Funcionalidades
- Aumenta o limite de infectados (`l4d_infected_limit` → `z_max_player_zombies`, até 24).
- Escala automaticamente o **HP do Tank**, **HP dos Infectados Especiais**, **tamanho e intervalos de hordas/comuns** e **quantidade máxima de Especiais (`MaxSpecials`)** conforme o número de sobreviventes acima de 4.
- Spawna bots de Infectados Especiais extras no Versus/Scavenge quando há menos jogadores infectados que `l4d_infected_limit`.

## Comandos
*Este plugin não possui comandos de chat/console; opera automaticamente via ConVars.*

## ConVars Principais (`cfg/sourcemod/l4d2_cyberzoio_superversus_only_infected_management.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d_infected_limit` | `4` | Limite máximo de infectados (`4`–`24`). |
| `l4d_versus_si_more` | `1` | Spawna bots SI extras no Versus/Scavenge se houver menos infectados que o limite. |
| `director_auto_difficulty` | `1` | Ativa (`1`) ou desativa (`0`) o escalonamento dinâmico de dificuldade dos infectados. |
| `director_tank_hpmulti` | `0.25` | Multiplicador de HP do Tank por sobrevivente extra (`1 + multi * (sobreviventes - 4)`). |
| `director_si_hpmulti` | `0.00` | Multiplicador de HP dos SI por sobrevivente extra. |
| `director_ci_multi` | `0.25` | Multiplicador de comuns e hordas por sobrevivente extra. |
| `director_si_more` | `1` | No Co-op, adiciona +1 SI por sobrevivente extra (requer Left 4 DHooks / Left 4 Downtown). |
| `director_si_more_delay` | `5` | Segundos extras somados ao `z_ghost_delay_max` para bots SI no Versus. |
| `director_horde_timers` | `1` | Define se `director_ci_multi` também reduz os intervalos de hordas/especiais. |

*(Todas as ConVars de HP base de Tank/SI e tamanhos/intervalos de hordas também estão pré-configuradas no arquivo `.cfg`.)*

## Instalação
1. Copie as pastas `addons/` e `cfg/` para a pasta `left4dead2/` do servidor.
2. Reinicie o servidor ou carregue com `sm plugins load l4d2_cyberzoio_superversus_only_infected_management`.
