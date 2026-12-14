# [L4D2] Shop (Points and Gift System) (`l4d2_cyberzoio_minimal_shop`)

Sistema completo de loja e pontos para **Left 4 Dead 2** com suporte a **sobreviventes e infectados**, salvamento em banco de dados, transferência de pontos entre jogadores, compra rápida repetida e presentes/comandos administrativos.

## Créditos
- **Autores Originais:** Drakcol, AXIS_ASAKI, pan0s ([AlliedModders #332186](https://forums.alliedmods.net/showthread.php?t=332186))
- **Editor / Tradução & Adaptação:** CyberZoio
- **Versão:** `v4.5`
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `adminmenu` (nativos do SM) + `pan0s`, `shop_cv` (terceiros)

## Alterações em relação ao Original
- Baseado na versão `v4.5` original (pan0s / Drakcol / AXIS_ASAKI), compilado para SourceMod 1.12 e empacotado com traduções revisadas (`l4d2_cyberzoio_minimal_shop.phrases.txt`) e configuração pronta para servidores L4D2.
- Removido aviso de compilação (`warning 204`: variável `attacker` não utilizada em `TankKill()`).

## Funcionalidades
- **Sistema de Pontos por Ações:** ganhe pontos matando comuns, especiais, Witch (com bônus de *crown* em 1 tiro), queimando/matando Tanks, curando, revivendo, resgatando e protegendo aliados (e como infectado ao atacar, incapacitar ou eliminar sobreviventes).
- **Categorias Completas:** Armas (SMGs, Rifles, Snipers, Shotguns, Outras), Melees, Arremessáveis, Munições/Upgrades, Medicamentos, Loja de Infectados (incluindo spawn de especiais, Tank e Witch com limite por rodada) e Transferência de Pontos com taxa configurável.
- **Persistência em Banco de Dados (`shop_db_on`):** salva pontos dos jogadores entre partidas ou permite modo temporário por rodada.
- **Compatível com todos os modos:** Coop, Versus, Realism, Scavenge, Survival, Team Survival e Team Versus (cada modo ativável individualmente).

## Comandos

### Jogadores
| Comando | Descrição |
|---|---|
| `!shop` / `!market` / `!buy` / `!item` / `!items` / `!usepoint` / `!usepoints` | Abre o menu principal da loja. |
| `!point` / `!points` | Exibe o seu saldo atual de pontos. |
| `!repeatbuy` / `!rb` | Repete a última compra realizada. |
| `!buy_confirm` | Confirma a compra pendente. |
| `!itempointshelp` | Exibe ajuda do sistema de pontos. |
| `!kill` / `!suicide` | Suicídio do sobrevivente (quando `shop_suicide_cmd_on 1`). |

### Administradores (`ADMFLAG_ROOT`)
| Comando | Descrição |
|---|---|
| `!refill` | Recarrega munição de jogadores. |
| `!heal` | Cura jogadores. |
| `!fakegod` | Concede modo deus (*god mode*) temporário/admin. |
| `!test` | Comando de teste administrativo da loja. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_minimal_shop.cfg`)

### Gerais, Modos e Categorias
| ConVar | Padrão | Descrição |
|---|---|---|
| `shop_on` | `1` | Liga (`1`) ou desliga (`0`) a loja. |
| `shop_db_on` | `1` | Salva pontos em banco de dados (`1` = sim, `0` = não). |
| `shop_round_clear_on` / `shop_reset_points` | `0` / `0` | Limpa pontos a cada rodada e define valor inicial (apenas com `shop_db_on 0`). |
| `shop_coop_on` / `shop_versus_on` / `shop_realism_on` / `shop_scavenger_on` / `shop_survival_on` / `shop_team_survival_on` / `shop_team_versus_on` | `1` | Ativa/desativa a loja em cada modo de jogo. |
| `shop_shop_main_on` / `_infected_item_on` / `_guns_on` / `_smgs_on` / `_riflese_on` / `_snipers_on` / `_shotguns_on` / `_others_on` / `_melees_on` / `_throwables_on` / `_ammoss_on` / `_medicines_on` / `_sf_transfer_on` | `1` | Ativa/desativa cada categoria da loja individualmente. |
| `shop_transfer_handling_fee` | `20` | Taxa percentual cobrada ao transferir pontos (`0`–`99`). |
| `shop_buy_notify_all_on` / `shop_transfer_notify_all_on` | `0` / `0` | Notifica todos no chat ao comprar itens ou transferir pontos. |
| `shop_suicide_cmd_on` | `1` | Permite uso do comando `!kill` / `!suicide`. |
| `shop_infected_buy_respawn_on` / `shop_shop_infected_respawn` | `1` / `0` | Restringe respawn a infectados mortos e define local (`0`=perto dos sobreviventes, `1`=local atual). |
| `shop_limit_tanks` / `shop_limit_witches` | `1` / `2` | Limite de Tanks e Witches compráveis por rodada. |
| `shop_inovice_type` | `0` | Formato do recibo de compra (`0` = simples, `1` = detalhado). |

### Recompensas de Pontos (Sobreviventes & Infectados)
| ConVar | Padrão | Descrição |
|---|---|---|
| `shop_earn_infected` / `shop_earn_infected_num` | `1` / `10` | Pontos ganhos a cada X infectados comuns eliminados. |
| `shop_earn_special` / `shop_earn_witch` / `shop_earn_witch_in_one_shot` | `1` / `10` / `10` | Pontos por Especial, Witch e bônus de *crown*. |
| `shop_earn_tank_burn` / `shop_earn_tank_killed` | `3` / `2` | Pontos por queimar e eliminar Tank. |
| `shop_earn_heal` / `shop_earn_defibrillate` / `shop_earn_revive` / `shop_earn_revive_ledge_hang` / `shop_earn_protect` / `shop_earn_rescued` | `5` / `5` / `2` / `1` / `1` / `2` | Pontos por suporte e trabalho em equipe. |
| `shop_infected_earn_grab` / `_pounce` / `_vomit` / `_charge` / `_charge_collateral` / `_jockey_ride` / `_hurt` / `_incapacitate` / `_survivor` | `1`–`10` | Pontos ganhos por ações dos infectados especiais. |
| *Preços individuais (`shop_*`)* | Variado | Cada item da loja gera automaticamente sua ConVar de preço no `.cfg`. |

## Instalação
1. Copie `addons/` e `cfg/` para a pasta `left4dead2/` do servidor.
2. Configure o banco de dados em `addons/sourcemod/configs/databases.cfg` (se usar `shop_db_on 1`).
