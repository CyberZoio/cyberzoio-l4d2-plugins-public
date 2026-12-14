# [L4D1/L4D2] Fortnite Dances / Emotes (`l4d2_cyberzoio_fortnite_dances`)

Plugin de SourceMod que permite aos jogadores executarem danças e emotes do Fortnite em **Left 4 Dead 1 & 2**, com câmera em terceira pessoa, músicas sincronizadas, suporte a menu interativo e comandos administrativos.

## Créditos
- **Autores Originais:** Kodua, Franc1sco franug, TheBO$$, Aleexxx, Foxhound, nearly civilized, Ferks-FK, gvazdas
- **Editor / Adaptação & Empacotamento:** CyberZoio
- **Versão:** `2.5.0`
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `adminmenu` (nativos do SM) + `left4dhooks`, `colors` (terceiros)

## Alterações em relação ao Original
- Adicionada verificação automática de `cl_downloadfilter` e `cl_allowdownload` + `SDKHook_SetTransmit` (com suporte a *late-load*) para ocultar danças/modelos e bloquear comandos para jogadores com conteúdo personalizado desativado (evita modelos `ERROR`).
- Adicionada a ConVar `sm_emotes_block_nonhumanoid` para bloquear emotes em Spitter, Jockey e Charger no L4D2 (esqueletos incompatíveis).
- Empacotado com traduções revisadas (`l4d2_cyberzoio_fortnite_dances.phrases.txt`) e arquivos prontos para FastDL.

## Funcionalidades
- Menu completo de danças e emotes (`!emotes`, `!dance`) com reprodução de áudio sincronizado.
- Suporte a emotes aleatórios (`!rdance`) e execução direta por ID (`!doemote <id>`).
- Câmera automática em 3ª pessoa durante a dança, ocultação opcional de armas e retorno à posição original ao finalizar.
- Proteção automática no L4D2 para bloquear esqueletos incompatíveis (Spitter, Jockey e Charger).
- Registro automático do modelo `models/player/kodua/fnemotes_nearlycivilized_v2.mdl` e sons na tabela de downloads (FastDL).

## Comandos

### Jogadores
| Comando | Descrição |
|---|---|
| `!emotes` / `!emote` / `!dances` / `!dance` | Abre o menu de danças e emotes. |
| `!rdance` | Executa uma dança aleatória. |
| `!doemote <id>` / `!dodance <id>` | Executa um emote específico pelo ID (`-1` para parar). |
| `!stopemote` / `!stopdance` | Interrompe a dança atual. |

### Administradores (`ADMFLAG_GENERIC`)
| Comando | Descrição |
|---|---|
| `!setemotes <alvo> [id]` / `!setemote` / `!setdances` / `!setdance` | Força um jogador específico a executar um emote (`-1` para parar). |
| `!danceall` | Força todos os jogadores do servidor a dançarem. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_fortnite_dances.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `sm_emotes_sounds` | `1` | Ativa (`1`) ou desativa (`0`) sons nas danças (aplicado no próximo mapa). |
| `sm_emotes_cooldown` | `1.0` | Tempo de recarga em segundos entre danças (`0` ou `-1` = sem recarga). |
| `sm_dances_admin_flag_menu` | `""` | Flag de admin necessária para abrir o menu (vazio = liberado para todos). |
| `sm_emotes_hide_weapons` | `1` | Oculta as armas do jogador enquanto dança (`1` = sim, `0` = não). |
| `sm_emotes_hide_enemies` | `0` | Oculta jogadores inimigos durante a dança (`1` = sim, `0` = não). |
| `sm_emotes_teleportonend` | `1` | Teleporta o jogador de volta à posição inicial ao terminar a dança. |
| `sm_emotes_speed` | `0.84` | Velocidade de reprodução das animações. |
| `sm_emotes_block_nonhumanoid` | `1` | Bloqueia emotes para Spitter, Jockey e Charger no L4D2. |

## Instalação
1. Copie `addons/`, `models/` e `sound/` para a pasta `left4dead2/` do servidor.
2. Suba os arquivos `.bz2` (modelo e sons) para o seu servidor FastDL.
