# [L4D2] Witch Poledance (`l4d2_cyberzoio_witch_poledance`)

Plugin de SourceMod para **Left 4 Dead 2** que cria um show estilo discoteca / Easter Egg com a **Witch dançando no tubo de poledance**, usando **100% assets nativos do jogo** (nenhum VPK ou download obrigatório).

## Créditos
- **Criador:** CyberZoio
- **Versão:** `1.1.0`
- **Dependências:** SourceMod 1.11 / 1.12 (`sdktools`, nativo do SourceMod)

## Funcionalidades
- **Pista de discoteca neon (3x3 = 9 quadrados ou 2x2 = 4 quadrados):** quadrados luminosos em moldura dupla com animação sequencial percorrendo a extremidade em sentido horário (8 cores neon sincronizadas), escalonados por tick para respeitar o limite de 32 TempEntities/tick do Source Engine, com transparência configurável (`l4d2_poledance_floor_alpha`), glow central por quadrado (`env_sprite`) e luz dinâmica central (`light_dynamic`) ciclando cores.
- **Tubo de poledance + 4 holofotes de palco no topo:** tubo metálico reto (`models/props_pipes/hotel_pipe007.mdl`, com mais 7 opções testáveis via comando) e 4 holofotes acesos (`models/props_fairgrounds/single_light.mdl`, skin 1) encaixados no topo com feixes coloridos rotativos (`beam_spotlight` em Magenta, Ciano, Verde Limão e Roxo) e transparência ajustável (`l4d2_poledance_spots_alpha`).
- **Fumaça baixa colorida:** emissor `env_smokestack` (`particle/SmokeStack.vmt`) com 50% de transparência (`alpha = 128`) sincronizado com as cores da pista.
- **Witch girando no poste:** pose e encaixe calibrados (`m_nSequence = 52`), girando suavemente ao redor do tubo com leve sobe-e-desce e suporte a **Witch Normal** ou **Witch Noiva** (`witch_bride`), além de menu interativo in-game (`!poledance_menu`) para calibrar X/Y/Z, Pitch/Roll/Yaw, animação, frame e modelo em tempo real.
- **Música ambiente 3D em loop:** som 3D posicional emitido no tubo, personalizável via `cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg` (aceita `.mp3` ou `.wav` customizados com FastDL automático e já vem configurado com `music/flu/jukebox/save_me_some_sugar_mono.wav` nativa do L4D2) e tempo de loop configurável (`l4d2_poledance_music_loop_time`).
- **Spawns salvos por mapa + Gatilho por aproximação customizável:** salve uma posição por mapa em `addons/sourcemod/configs/l4d2_cyberzoio_witch_poledance_spawns.cfg` usando `!poledance_save` (ou `!poledance_save <raio>` / `!poledance_save <X> <Y> <Z>`). Cada mapa pode ter seu próprio tamanho de trigger — por caixa 3D (`trigger_size`), por raio (`trigger_distance`), centro deslocado (`trigger_origin`) e distância de auto-stop (`trigger_autostop`) — ou usar o padrão global das ConVars. O evento pode disparar por aproximação (`l4d2_poledance_trigger_enable "1"`) ou logo no início do round (`"0"`).

## Comandos (Admin — `ADMFLAG_GENERIC`)
| Comando | Descrição |
|---|---|
| `!poledance` | Spawna o palco completo + Witch onde você está mirando. |
| `!poledance_del` | Remove o palco, efeitos, Witch e para a música. |
| `!poledance_save [raio \| X Y Z]` | Salva a posição atual do palco (ou mira) para o mapa atual, com raio ou caixa de trigger opcional. |
| `!poledance_unsave` | Remove o spawn salvo do mapa atual. |
| `!poledance_menu` | Abre o menu interativo de posicionamento X/Y/Z, rotação, animação e frame da Witch. |
| `!poledance_witch_info` | Exibe no chat e console todos os valores atuais da Witch. |
| `!poledance_music` | Liga/desliga a música ambiente 3D. |
| `!poledance_spots` | Liga/desliga os 4 holofotes coloridos do topo. |
| `!poledance_spot_skin <0\|1>` | Alterna a skin dos holofotes (`1` = aceso). |
| `!poledance_smoke <0-255>` | Ajusta a opacidade da fumaça baixa (`128` = 50%, `0` = desliga). |
| `!poledance_disco` | Liga/pausa a animação de cores do piso. |
| `!poledance_grid <2\|3>` | Alterna entre 4 quadrados (2x2) e 9 quadrados (3x3). |
| `!poledance_size <units>` | Ajusta o tamanho de cada quadrado (padrão `30.0`). |
| `!poledance_tile <0-3>` | Troca o estilo da base dos quadrados (`0` = puro neon). |
| `!poledance_pole <1-8>` | Troca o modelo do tubo (`1` = `hotel_pipe007.mdl`). |
| `!poledance_pole_z <units>` | Ajusta a altura Z do tubo. |
| `!poledance_pole_rot <pitch> <roll>` | Ajusta a rotação Pitch/Roll do tubo. |
| `!poledance_witch_model` | Alterna entre Witch Normal e Witch Noiva. |
| `!poledance_anim <seq\|+\|->` | Troca a animação da Witch por número, `+` (próxima) ou `-` (anterior). |
| `!poledance_anim_speed <rate>` | Ajusta a velocidade da animação da Witch (`0.0` = pose congelada). |
| `!poledance_witch_dist <units>` | Ajusta a distância radial da Witch até o tubo. |
| `!poledance_witch_side <units>` | Ajusta o deslocamento lateral tangencial da Witch no tubo. |
| `!poledance_witch_z <z> [bob]` | Ajusta a altura Z base da Witch e amplitude de sobe-e-desce. |
| `!poledance_witch_speed <graus/s>` | Ajusta a velocidade de giro da Witch no tubo. |
| `!poledance_witch_yaw <graus>` | Ajusta a orientação Yaw da Witch relativa ao tubo. |
| `!poledance_witch_rot <pitch> <roll>` | Ajusta a inclinação Pitch/Roll da Witch no tubo. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d2_poledance_trigger_enable` | `1` | `1` = ativa por aproximação no spawn salvo; `0` = spawna no início do round. |
| `l4d2_poledance_trigger_distance` | `350.0` | Distância em units de um sobrevivente vivo para ativar o evento. |
| `l4d2_poledance_trigger_autostop` | `0.0` | Distância para desligar quando todos se afastarem (`0` = permanece ativo). |
| `l4d2_poledance_music_enable` | `1` | Liga (`1`) ou desliga (`0`) a música ambiente 3D. |
| `l4d2_poledance_music_path` | `music/flu/jukebox/save_me_some_sugar_mono.wav` | Caminho da música relativo a `sound/` (`.mp3` ou `.wav`). |
| `l4d2_poledance_music_loop_time` | `297.0` | Tempo em segundos para repetir o loop (`0` = toca 1 vez sem loop). |
| `l4d2_poledance_music_volume` | `0.85` | Volume da música (`0.0` a `1.0`). |
| `l4d2_poledance_music_level` | `75` | Alcance 3D em dB (`60` curto, `75` médio, `85` amplo, `95` longe). |
| `l4d2_poledance_music_download` | `1` | Adiciona `sound/<caminho>` na DownloadsTable para FastDL se existir. |
| `l4d2_poledance_spots_enable` | `1` | Liga (`1`) ou desliga (`0`) os 4 holofotes do topo. |
| `l4d2_poledance_spots_z` | `125.0` | Altura dos holofotes no topo do tubo em units. |
| `l4d2_poledance_spots_pitch` | `-75.0` | Inclinação Pitch dos props `single_light.mdl`. |
| `l4d2_poledance_spots_alpha` | `64` | Transparência das luzes dos holofotes (`0` = invisível, `64` = 25%, `128` = 50%, `255` = máximo). |
| `l4d2_poledance_floor_alpha` | `64` | Transparência das luzes e base do piso de discoteca (`0` = invisível, `64` = 25%, `128` = 50%, `255` = máximo). |
| `l4d2_poledance_witch_model` | `0` | `0` = Witch normal, `1` = Witch Noiva (`witch_bride`). |
| `l4d2_poledance_witch_seq` | `52` | Sequência (`m_nSequence`) da animação da Witch. |
| `l4d2_poledance_witch_cycle` | `0.0` | Frame fixo (`0.0`–`1.0`) quando `rate = 0.0`. |
| `l4d2_poledance_witch_rate` | `0.64` | Velocidade da animação (`0.0` = pose congelada). |
| `l4d2_poledance_witch_dist` | `3.0` | Distância radial (X) da Witch ao tubo. |
| `l4d2_poledance_witch_side` | `6.5` | Deslocamento lateral (Y) da Witch no tubo. |
| `l4d2_poledance_witch_z` | `18.0` | Altura base (Z) da Witch no tubo. |
| `l4d2_poledance_witch_bob` | `5.0` | Amplitude do movimento de sobe-e-desce. |
| `l4d2_poledance_witch_speed` | `-48.0` | Velocidade de giro no tubo (graus/s). |
| `l4d2_poledance_witch_yaw` | `164.0` | Orientação Yaw relativa ao tubo. |
| `l4d2_poledance_witch_pitch` | `-7.0` | Inclinação Pitch da Witch. |
| `l4d2_poledance_witch_roll` | `-14.0` | Inclinação Roll da Witch. |

## Configuração de Spawns e Triggers por Mapa (`addons/sourcemod/configs/l4d2_cyberzoio_witch_poledance_spawns.cfg`)
Cada mapa pode definir seu próprio tamanho de gatilho por **caixa 3D (`trigger_size`)** ou por **raio (`trigger_distance`)**, além de centro deslocado (`trigger_origin`) e distância de auto-stop (`trigger_autostop`). Se omitidos, o plugin usa os valores globais das ConVars.

```vdf
"PoledanceSpawns"
{
    "c6m2_bedlam"
    {
        "origin"            "1849.136719 4838.884766 -151.968750"
        "yaw"               "-0.040003"
        "trigger_size"      "500.0 300.0 160.0"
        "trigger_origin"    "1849.136719 4838.884766 -151.968750"
        "trigger_autostop"  "0.0"
    }
    "c5m4_quarter"
    {
        "origin"            "-885.457397 1798.152344 80.031250"
        "yaw"               "-178.831345"
        "trigger_distance"  "220.0"
    }
}
```
- **Prioridade:** `trigger_size` (caixa AABB `X Y Z` em units) → `trigger_distance` (raio em units) → ConVar `l4d2_poledance_trigger_distance`.
- **Pelo comando no jogo:** `!poledance_save` (preserva o trigger atual), `!poledance_save 500` (salva raio) ou `!poledance_save 400 250 150` (salva caixa `X Y Z`).

## Instalação
1. Copie as pastas `addons/` e `cfg/` para dentro da pasta `left4dead2/` do seu servidor.
2. *(Opcional)* Se quiser usar uma música customizada, coloque o arquivo `.mp3` ou `.wav` em `left4dead2/sound/...` (e no seu FastDL) e ajuste `l4d2_poledance_music_path` e `l4d2_poledance_music_loop_time` em `cfg/sourcemod/l4d2_cyberzoio_witch_poledance.cfg`.
3. Reinicie o servidor ou carregue o plugin via `sm plugins load l4d2_cyberzoio_witch_poledance`.
