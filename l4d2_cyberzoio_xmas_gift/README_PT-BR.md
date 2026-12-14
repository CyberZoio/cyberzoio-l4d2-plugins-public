# [L4D2] Gift Rewards (`l4d2_cyberzoio_xmas_gift`)

Plugin para **Left 4 Dead 2** que faz Infectados Especiais droparem presentes de Natal (`holiday_gift`) ao morrer e concede recompensas aleatórias (Munição, Vida, Velocidade/Adrenalina, Munição Incendiária, Munição Explosiva, Mira Laser, Munição Infinita, Dano Aumentado e Escudo de Dano) aos sobreviventes que os pegarem.

## Créditos
- **Autor Original:** SilverShot ([AlliedModders](https://forums.alliedmods.net/showthread.php?t=320067)) — recursos extras baseados no fork de `gabuch2` (`1.9.1-gabuch2`)
- **Editor / Correções & Tradução:** CyberZoio
- **Versão:** `1.9` (revisado)
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks` (nativos do SM) + `left4dhooks` e `WeaponHandling` (opcionais)

## Alterações em relação ao Original
- **Correção crítica no drop de presentes (`l4d2_gift_rewards_drop`):** alterado o limite mínimo da ConVar de `0.0` para `-1.0` (e verificação para `< 0.0`). Antes, o valor padrão `-1.0` era travado em `0.0` pelo SourceMod, desligando completamente os drops.
- **Correção no comando `sm_gift`:** substituído `NULL_VECTOR` por uma variável local `vAng` na chamada de `SetTeleportEndPoint`.
- **Correção na detecção de modo de jogo com `Left4DHooks`:** usada variável local ao inverter os bits de Versus/Survival em `IsAllowedGameMode()`, evitando alternar incorretamente o modo global em chamadas repetidas.
- **Integração de recursos do fork `gabuch2` (corrigidos):**
  - Efeito nativo de adrenalina no bônus de Velocidade (`m_bAdrenalineActive` + evento `adrenaline_used`), funcionando mesmo sem `WeaponHandling` (e acumulando com o bônus extra quando `WeaponHandling` estiver ativo).
  - Reviver sobreviventes incapacitados ao pegar presente de Vida (requer `Left4DHooks`).
  - Cura configurável via `l4d2_gift_rewards_heal` (`0` = cura total permanente; `1`–`100` = vida temporária com evento `pills_used`).
  - Controle de recarga para armas Tier 3 (M60 e Grenade Launcher) via `l4d2_gift_rewards_ammo_refill_tier_3` (requer `Left4DHooks`) + evento `ammo_pickup`.
  - Anúncios configuráveis no chat (`l4d2_gift_rewards_chat_announce`) e *Instructor Hints* (`l4d2_gift_rewards_instructor_announce`), sem vazamento de handle de `Event`.
  - Suporte a traduções em `en`, `es`, `las`, `pt` e `pt_p` (`l4d2_cyberzoio_xmas_gift.phrases.txt`), com fallback automático para inglês caso o arquivo não esteja presente.
- **Melhorias de estabilidade:** suporte a late-load (`g_bLateLoad`), proteções contra cliente/arma inválidos, `TIMER_FLAG_NO_MAPCHANGE` e proteção contra divisão por zero em `TimerSize`.

## Funcionalidades
- Drop automático de presentes (`holiday_gift`) ao matar Infectados Especiais, respeitando contador mínimo de mortes e chance configurável.
- Recompensas aleatórias com pesos configuráveis:
  - **Munição:** recarrega a munição reserva e o pente (com `Left4DHooks`), com opção de ignorar armas Tier 3.
  - **Vida:** restaura 100% da vida permanente ou concede vida temporária configurável; revive sobreviventes incapacitados (com `Left4DHooks`).
  - **Velocidade:** aplica efeito de adrenalina e, com `WeaponHandling`, aumenta em 50% a velocidade de tiro, recarga, saque e ataque melee.
  - **Munição Incendiária:** aplica munição incendiária na arma primária do jogador (preservando a mira laser e respeitando a opção de Tier 3).
  - **Munição Explosiva:** aplica munição explosiva na arma primária do jogador (preservando a mira laser e respeitando a opção de Tier 3).
  - **Mira Laser:** aplica mira laser na arma primária do jogador (preservando munição especial atual).
  - **Munição Infinita (temporária):** durante o efeito, os tiros não consomem balas do pente (incluindo munição especial carregada).
  - **Dano Aumentado (temporário):** multiplica o dano causado contra infectados comuns, especiais, Witch e Tank.
  - **Escudo de Dano (temporário):** reduz o dano recebido (ou garante invulnerabilidade total se configurado para `0.0`).
- Redução gradual opcional do tamanho do presente ao longo do tempo.
- Filtros de ativação por modo de jogo.

## Comandos
- `sm_gift` *(Admin / Root)* — Cria um presente na posição onde o administrador está mirando.
- `sm_gifter` *(Admin / Root)* — Concede imediatamente uma recompensa aleatória ao próprio administrador.

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_gift.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d2_gift_rewards_allow` | `1` | Liga (`1`) ou desliga (`0`) o plugin. |
| `l4d2_gift_rewards_chance_ammo` | `100` | Peso/chance da recompensa de munição (`0` = desativa). |
| `l4d2_gift_rewards_chance_heal` | `100` | Peso/chance da recompensa de vida (`0` = desativa). |
| `l4d2_gift_rewards_chance_speed` | `100` | Peso/chance da recompensa de velocidade/adrenalina (`0` = desativa). |
| `l4d2_gift_rewards_chance_incendiary` | `100` | Peso/chance da recompensa de munição incendiária (`0` = desativa). |
| `l4d2_gift_rewards_chance_explosive` | `100` | Peso/chance da recompensa de munição explosiva (`0` = desativa). |
| `l4d2_gift_rewards_chance_laser` | `100` | Peso/chance da recompensa de mira laser (`0` = desativa). |
| `l4d2_gift_rewards_chance_infammo` | `100` | Peso/chance da recompensa de munição infinita temporária (`0` = desativa). |
| `l4d2_gift_rewards_chance_damage` | `100` | Peso/chance da recompensa de dano aumentado temporário (`0` = desativa). |
| `l4d2_gift_rewards_chance_shield` | `100` | Peso/chance da recompensa de escudo / redução de dano temporário (`0` = desativa). |
| `l4d2_gift_rewards_count` | `5` | Quantidade de Infectados Especiais que precisam morrer antes de habilitar a chance de drop (`0` = sem restrição). |
| `l4d2_gift_rewards_drop` | `-1.0` | Chance de drop (`-1.0` = usa `z_holiday_gift_drop_chance` do jogo; `0.0` = desligado; `1.0` = 100%). |
| `l4d2_gift_rewards_size` | `0.0` | Tempo em segundos para reduzir gradualmente o tamanho do presente (`0.0` = desligado). |
| `l4d2_gift_rewards_speed` | `20.0` | Duração (em segundos) do efeito de velocidade/adrenalina. |
| `l4d2_gift_rewards_heal` | `0` | `0` = restaura vida permanente completa; `1`–`100` = concede essa quantidade em vida temporária. |
| `l4d2_gift_rewards_ammo_refill_tier_3` | `0` | `0` = não recarrega armas Tier 3 (M60/Grenade Launcher); `1` = recarrega (requer `Left4DHooks`). |
| `l4d2_gift_rewards_infammo_duration` | `15.0` | Duração (em segundos) do buff de munição infinita. |
| `l4d2_gift_rewards_damage_duration` | `15.0` | Duração (em segundos) do buff de dano aumentado. |
| `l4d2_gift_rewards_damage_mult` | `1.5` | Multiplicador de dano durante o buff (`1.5` = +50% de dano). |
| `l4d2_gift_rewards_shield_duration` | `15.0` | Duração (em segundos) do buff de escudo / redução de dano. |
| `l4d2_gift_rewards_shield_mult` | `0.5` | Multiplicador de dano recebido durante o escudo (`0.0` = invulnerável, `0.5` = 50% de redução). |
| `l4d2_gift_rewards_chat_announce` | `1` | Exibe (`1`) ou oculta (`0`) o anúncio no chat ao receber uma recompensa. |
| `l4d2_gift_rewards_instructor_announce` | `1` | Exibe (`1`) ou oculta (`0`) o *Instructor Hint* para o jogador que pegou o presente. |
| `l4d2_gift_rewards_modes` | `""` | Modos de jogo em que o plugin fica ativo, separados por vírgula (vazio = todos). |
| `l4d2_gift_rewards_modes_off` | `""` | Modos de jogo em que o plugin fica desativado, separados por vírgula (vazio = nenhum). |
| `l4d2_gift_rewards_modes_tog` | `0` | Filtro por tipo de modo (`0`=Todos, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge; soma de valores). |

## Instalação
1. *(Opcional, recomendado)* Instale `left4dhooks` e/ou `WeaponHandling` para desbloquear recarga de pente, controle de Tier 3, reviver incapacitados e bônus de velocidade de armas.
2. Copie a pasta `addons/` para dentro da pasta `left4dead2/` do servidor.
3. Reinicie o servidor ou recarregue o mapa para gerar `cfg/sourcemod/l4d2_cyberzoio_xmas_gift.cfg`.
