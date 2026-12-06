# [L4D2] Survivor Bot AI Improver (`l4d2_sb_ai_improver`)

Aprimoramento abrangente da inteligência artificial dos bots sobreviventes no **Left 4 Dead 2**, melhorando combate corpo a corpo, seleção de alvos, uso de granadas, coleta de itens, desvio de ácido/Charger/pedras de Tank, resgate de colegas e preferências de armas por personagem.

## Créditos
- **Autores Originais:** Emana202, Kerouha ([AlliedModders #342872](https://forums.alliedmods.net/showthread.php?t=342872))
- **Editor / Empacotamento:** CyberZoio
- **Versão:** `1.6k`
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `dhooks` (nativos do SM) + `left4dhooks`, `actions`, `vscript` (terceiros)

## Alterações em relação ao Original
- Baseado na versão `1.6k` original (Emana202 & Kerouha), compilado para SourceMod 1.12 e empacotado com configuração e documentação completa prontas para servidor dedicado.

## Funcionalidades
- **Combate Melee e Motosserra:** bots trocam para armas corpo a corpo/motosserra quando cercados por infectados, com limites configuráveis por equipe.
- **Seleção de Alvos e Combate:** alcances independentes para rifles, shotguns, snipers e secundárias; opção de ignorar comuns passivos; disparo em pedras jogadas pelo Tank; empurrão automático (*auto-shove*) e resgate prioritário de colegas presos por Especiais.
- **Uso de Granadas e Itens:** bots arremessam Pipe-Bomb, Molotov e Bile Bomb em hordas; coletam itens de cura/upgrade/munição/armas; usam desfibrilador em aliados mortos e implantam pacotes de upgrade fora de combate.
- **Evasão e Sobrevivência:** esquiva melhorada de ácido de Spitter, investida de Charger e pedras de Tank; prevenção de dano de queda ao falhar em escadas; comportamento opcional para Witch (andar devagar ou dar *crown* de shotgun).
- **Preferência de Armas por Personagem:** cada sobrevivente (Nick, Rochelle, Coach, Ellis, Bill, Zoey, Francis, Louis) tem preferência configurável de classe de arma e balanceamento de tipos no time.

## Comandos
| Comando | Permissão | Descrição |
|---|---|---|
| `!ibcvars` | `ADMFLAG_GENERIC` | Exibe no console um dump das principais ConVars de IA ativas. |

## Principais ConVars (`cfg/sourcemod/l4d2_improved_bots.cfg`)

### Combate Melee & Motosserra
| ConVar | Padrão | Descrição |
|---|---|---|
| `ib_melee_enabled` | `1` | Ativa comportamento melee aprimorado. |
| `ib_melee_max_team` | `2` | Máximo de armas melee permitidas no time (`0` = nunca). |
| `ib_melee_switch_count` / `ib_melee_switch_range` | `4` / `200` | Quantidade e alcance de infectados para puxar melee. |
| `ib_melee_approach_range` / `ib_melee_aim_range` / `ib_melee_attack_range` | `250` / `125` / `75` | Distâncias de aproximação, mira e ataque melee. |
| `ib_melee_shove_chance` | `3` | Chance de empurrar em vez de atacar com melee. |
| `ib_melee_chainsaw_limit` / `ib_melee_chainsaw_switch_count` | `1` / `7` | Limite de motosserras no time e infectados necessários para usá-la. |

### Mira, Granadas, Resgate & Evasão
| ConVar | Padrão | Descrição |
|---|---|---|
| `ib_targeting_enabled` | `1` | Ativa seleção de alvos aprimorada. |
| `ib_targeting_range` / `_shotgun` / `_sniperrifle` / `_pistol` | `1750` / `750` / `2500` / `1000` | Alcances de tiro por classe de arma. |
| `ib_targeting_ignoredociles` | `1` | Ignora infectados comuns que ainda não atacaram. |
| `ib_gren_enabled` / `ib_gren_types` | `1` / `7` | Ativa arremesso de granadas (soma: `1`=Pipe, `2`=Molotov, `4`=Bile). |
| `ib_gren_throw_range` / `ib_gren_horde_size_multiplier` | `1500` / `5.0` | Alcance e tamanho de horda para jogar granadas. |
| `ib_gren_next_throw_time_min` / `_max` | `15` / `35` | Intervalo aleatório (s) entre arremessos. |
| `ib_shootattankrocks_enabled` / `_range` | `1` / `1500` | Atira em pedras lançadas pelo Tank. |
| `ib_autoshove_enabled` | `1` | Empurrão automático (`0`=off, `1`=todos, `2`=só pelas costas). |
| `ib_help_pinned_enabled` / `_shootrange` / `_shoverange` | `3` / `1250` / `75` | Ajuda colegas presos (`1`=atirar, `2`=empurrar, `3`=ambos). |
| `ib_defib_revive_enabled` / `_distance` | `1` / `2500` | Permite bots reviverem mortos com desfibrilador. |
| `ib_evade_spit` / `ib_evade_charge` / `ib_takecoverfromtankrocks` | `1` / `1` / `1` | Esquiva de Spitter, Charger e cobertura contra pedras do Tank. |
| `ib_avoidtanksnearpunchableprops` / `ib_nofalldmgonladderfail` / `ib_deployupgradepacks` | `0` / `1` / `1` | Recuo de props de Tank, proteção de escadas e uso de upgrades. |
| `ib_witchbehavior_allowcrowning` / `_walkwhennearby` | `0` / `0` | Crown de Witch com shotgun e caminhada silenciosa próxima à Witch. |

### Coleta de Itens, Preferências & Desempenho
| ConVar | Padrão | Descrição |
|---|---|---|
| `ib_grab_enabled` | `16383` | Bitmask de itens que os bots coletam (`0` = desativado, `16383` = todos). |
| `ib_grab_distance` / `_visible_distance` / `_pickup_distance` / `_mapsearchdistance` | `300` / `600` / `90` / `2000` | Distâncias de busca e coleta de itens. |
| `ib_grab_nohumans_rangemultiplier` / `ib_grab_models` | `2.0` / `0` | Multiplicador sem humanos e coleta por modelo. |
| `ib_pref_nick` .. `ib_pref_louis` | Variado | Preferência por bot (`0`=Padrão, `1`=AR, `2`=Shotgun, `3`=Sniper, `4`=SMG, `5`=Secundária). |
| `ib_pref_magnums_only` / `ib_dontswitchtopistol` / `ib_avoid_css` | `0` / `1` / `0` | Preferência por Magnum, manter sniper e evitar armas CS:S. |
| `ib_mix_primaries_t1` / `_t2` / `ib_mix_grenades` / `ib_hasenoughammo_ratio` | `1` / `0` / `1` / `0.33` | Diversificação de armas/granadas no time e troca por pouca munição. |
| `ib_t3_limit_m60` / `ib_t3_limit_gl` / `ib_t3_refill` | `1` / `0` / `0` | Limites e recarga de armas Tier 3 (M60 e Lança-Granadas). |
| `ib_vision_fov` / `ib_vision_noticetimescale` / `ib_process_time` | `70.0` / `1.0` / `0.1` | Campo de visão, tempo de reação e intervalo de processamento. |
| `ib_ammotype_override` / `ib_shove_chance_pump` / `ib_shove_chance_css` / `ib_nightmare` / `ib_debug` | `""` / `0` / `0` / `0` / `0` | Overrides de munição, bash pós-tiro, modo Nightmare e debug. |

## Instalação
1. Instale as dependências (`dhooks`, `left4dhooks`, `actions`, `vscript`).
2. Copie `addons/` para a pasta `left4dead2/` do servidor.
