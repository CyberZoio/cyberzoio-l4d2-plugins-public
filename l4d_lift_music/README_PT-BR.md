# [L4D & L4D2] Lift Music (`l4d_lift_music`)

Reproduz músicas aleatórias configuráveis quando os sobreviventes estão viajando dentro dos elevadores oficiais ou na balsa (ferry) de **Swamp Fever (`c3m1_plankcountry`)** no **Left 4 Dead 1 & 2**.

## Créditos
- **Autor Original:** SilverShot (`https://forums.alliedmods.net/showthread.php?t=157267`)
- **Atualização / Correções (SM 1.12 + c3m1 Ferry):** CyberZoio
- **Versão:** `1.6.1`
- **Dependências:** SourceMod 1.12+, `sdktools` (nativo do SM; sem dependências externas)

## Alterações em relação ao Original (`1.5` -> `1.6.1`)
- Adicionadas ConVars `l4d_lift_music_level` (padrão `120`, ampliando o raio do som nos elevadores/balsa) e `l4d_lift_music_volume` (padrão `1.0`) com `AutoExecConfig`.
- Adicionado suporte à **balsa (ferry)** da campanha **Swamp Fever** (`c3m1_plankcountry`), usando `ferry_tram_button_relay` (início), `ferry_tram` (emissor 3D) e `ferry_tram_end_relay` (parada).
- Corrigidos warnings de compilação no SourceMod 1.12 (`tmrStart` sem retorno explícito).
- Corrigida inicialização/reset de `g_iElevator` para `INVALID_ENT_REFERENCE` (evitando referência indevida à entidade `0` / `worldspawn`).
- Corrigida parada da música ao finalizar/reiniciar o round (`round_start`, `round_end`), trocar de mapa (`OnMapEnd`) ou descarregar o plugin (`OnPluginEnd`).
- Corrigida possibilidade de hooks duplicados e sobreposição de músicas em múltiplos `round_start`.
- Corrigida detecção do elevador em `c6m3_port` para mirar especificamente em `generator_elevator`.
- Corrigido consumo prematuro dos hooks `OnReachedTop` / `OnReachedBottom`.
- Aumentado buffer dos caminhos das músicas para `PLATFORM_MAX_PATH`, ignorando linhas de comentário (`//`, `;`, `#`) no arquivo de configuração.

## Mapas Suportados
- **L4D2:** `c1m1_hotel`, `c1m4_atrium`, `c3m1_plankcountry` (balsa/ferry), `c4m2_sugarmill_a`, `c4m3_sugarmill_b`, `c6m3_port`, `c8m4_interior`.
- **L4D1:** `l4d_hospital04_interior`, `l4d_vs_hospital04_interior`.

## Comandos
*Este plugin não possui comandos de chat/console; opera automaticamente.*

## ConVars (`cfg/sourcemod/l4d_lift_music.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d_lift_music_version` | `1.6.1` | Versão do plugin Lift Music. |
| `l4d_lift_music_level` | `120` | Nível do som em dB que controla o raio de alcance (`0` = global/sem queda de volume, `75` = padrão original, `100`–`140` = raio amplo). |
| `l4d_lift_music_volume` | `1.0` | Volume da música (`0.1` a `1.0`). |

## Configuração (`addons/sourcemod/data/l4d_lift_music.cfg`)
Adicione um caminho de áudio por linha (relativo à pasta `sound/`, até 32 faixas). Linhas iniciadas com `//`, `;` ou `#` são ignoradas.

## Instalação
1. Copie `addons/` para a pasta `left4dead2/` (ou `left4dead/`) do servidor.
2. Edite `addons/sourcemod/data/l4d_lift_music.cfg` com os caminhos das músicas desejadas.
3. Reinicie o servidor ou recarregue o plugin.
