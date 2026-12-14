# [L4D2] CyberZoio Lift Music (`l4d2_cyberzoio_lift_music`)

Plugin de SourceMod para **Left 4 Dead 2** que toca músicas personalizadas de forma aleatória nos elevadores e balsas dos mapas oficiais e customizados.

## Créditos
- **Criador:** CyberZoio
- **Versão:** `1.0.0`
- **Dependências:** SourceMod 1.11 / 1.12 (`sdktools`, nativo do SourceMod)

## Funcionalidades
- **Detecção automática de elevadores e balsas:** detecta `func_elevator` e `func_tracktrain` em mapas oficiais (`c1m1_hotel`, `c1m4_atrium`, `c3m1_plankcountry`, `c4m2_sugarmill_a`, `c4m3_sugarmill_b`, `c6m3_port`, `c8m3_sewers`, `c8m4_interior`, etc.) e customizados, com suporte opcional ao carro alegórico de `c5m4_quarter` (`l4d2_cz_lm_floats`) e filtro inteligente que ignora pontes, portas, helicópteros e entidades decorativas.
- **Playlist via arquivo `.txt`:** configure uma música por linha em `addons/sourcemod/configs/l4d2_cyberzoio_lift_music.txt` (caminho relativo a `left4dead2/sound/`, com nome amigável opcional no formato `caminho.mp3 | Nome da Música`).
- **Shuffle sem repetição:** toca todas as músicas da lista de forma aleatória antes de repetir (`l4d2_cz_lm_no_repeat`).
- **Áudio 3D ou 2D:** escolha entre som 3D saindo do próprio elevador/balsa (`l4d2_cz_lm_spatial 1`) ou som 2D direto para os jogadores (`0`), com opção de parar ao chegar ao destino (`l4d2_cz_lm_stop_on_arrival`).
- **FastDL automático e recarregamento em tempo real:** adiciona músicas customizadas na `DownloadsTable` automaticamente e permite recarregar o `.txt` via `sm_lm_reload` sem reiniciar o servidor.

## Comandos (Admin)
| Comando | Flag | Descrição |
|---|---|---|
| `sm_lm_reload` (`!lm_reload`) | `ADMFLAG_CONFIG` | Recarrega a lista de músicas do arquivo `.txt` em tempo real. |
| `sm_lm_list` (`!lm_list`) | `ADMFLAG_GENERIC` | Lista as músicas carregadas e os elevadores/balsas detectados no mapa atual. |
| `sm_lm_test [numero]` (`!lm_test`) | `ADMFLAG_GENERIC` | Toca uma música aleatória (ou pelo índice da lista) para teste imediato. |
| `sm_lm_stop` (`!lm_stop`) | `ADMFLAG_GENERIC` | Para imediatamente qualquer música em reprodução. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_lift_music.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d2_cz_lm_enable` | `1` | Ativa (`1`) ou desativa (`0`) o plugin. |
| `l4d2_cz_lm_elevators` | `1` | Toca músicas nos elevadores e plataformas (`1` = sim, `0` = não). |
| `l4d2_cz_lm_ferries` | `1` | Toca músicas nas balsas (`1` = sim, `0` = não). |
| `l4d2_cz_lm_floats` | `0` | Toca músicas também no carro alegórico de `c5m4_quarter` (`1` = sim, `0` = não). |
| `l4d2_cz_lm_volume` | `0.8` | Volume da música (`0.0` a `1.0`). |
| `l4d2_cz_lm_spatial` | `1` | `1` = som 3D saindo do elevador/balsa; `0` = som 2D direto para os jogadores. |
| `l4d2_cz_lm_sound_level` | `85` | Alcance do som em modo 3D (`50` a `140`). |
| `l4d2_cz_lm_max_distance` | `0.0` | Distância máxima em modo 2D (`0.0` = todos os jogadores ouvem). |
| `l4d2_cz_lm_require_player` | `0` | `1` = só inicia se houver sobrevivente vivo próximo; `0` = sempre que se mover. |
| `l4d2_cz_lm_stop_on_arrival` | `1` | `1` = para a música ao chegar ao destino; `0` = deixa terminar naturalmente. |
| `l4d2_cz_lm_no_repeat` | `1` | `1` = shuffle sem repetir até tocar toda a lista; `0` = aleatório puro. |
| `l4d2_cz_lm_announce` | `1` | Anúncio da música (`0` = desativado, `1` = Chat, `2` = Hint Text). |
| `l4d2_cz_lm_download_table` | `1` | Adiciona músicas customizadas à tabela de downloads / FastDL (`1` = sim, `0` = não). |
| `l4d2_cz_lm_config_file` | `l4d2_cyberzoio_lift_music.txt` | Nome do arquivo de lista em `addons/sourcemod/configs/`. |

## Instalação
1. Copie as pastas `addons/` e `cfg/` para dentro da pasta `left4dead2/` do seu servidor.
2. Adicione suas músicas `.mp3` ou `.wav` (44100 Hz) em `left4dead2/sound/...` (e no FastDL) e liste-as em `addons/sourcemod/configs/l4d2_cyberzoio_lift_music.txt`.
3. Reinicie o servidor ou carregue o plugin via `sm plugins load l4d2_cyberzoio_lift_music`.
