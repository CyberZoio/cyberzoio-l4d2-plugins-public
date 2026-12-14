# [L4D2] Santa Hats (`l4d2_cyberzoio_xmas_hats`)

Plugin de SourceMod para **Left 4 Dead 2** que anexa gorros de Natal na cabeça de **sobreviventes**, **infectados especiais (incluindo Tank)** e **Witch**, com menu de personalização individual salvo por jogador, seleção de cor (Vermelho/Azul) e proteção automática contra modelos `ERROR`.

## Créditos
- **Criador do Plugin:** CyberZoio
- **Modelo do Gorro (B.M.O.C.):** Valve (Team Fortress 2) / Noel TF2 ([GameBanana #206125](https://gamebanana.com/mods/206125))
- **Versão:** `1.5.3`
- **Dependências:** SourceMod 1.12+, `sdktools`, `sdkhooks`, `clientprefs` (nativos do SM; sem dependências externas)

## Alterações em relação ao Original
- Plugin original criado do zero por **CyberZoio** (v1.5.3), utilizando o modelo B.M.O.C. (Valve / Noel TF2) realocado para `models/santahats/` com `.vmt` limpos para L4D2 (sem proxies do TF2 nem conflito de caminhos).
- Inclui menu individual `!santahatmenu` salvo via `clientprefs`, seleção de cor (Vermelho/Azul), proteção `SDKHook_SetTransmit` contra `ERROR`, fallback automático de attachments de cabeça para Infectados Especiais e ConVars separadas para Tank e Witch (desativados por padrão enquanto em calibração).

## Funcionalidades
- **Cobertura otimizada (sem pesar o servidor):** equipa gorros em sobreviventes, infectados especiais (com detecção automática do attachment de cabeça `eyes`/`forward`/`mouth`/`smoker_mouth`/`head` e escala calibrada para Tank, Boomer, Charger e Jockey) e Witch — sem mexer nos infectados comuns.
- **Menu pessoal `!santahatmenu`:** permite a cada jogador escolher a cor (**Vermelho** ou **Azul**), ajustar posição (X/Y/Z), rotação (Pitch/Yaw/Roll), escala (`0.50`–`2.00`), ligar/desligar ou restaurar o padrão — tudo salvo automaticamente em cookie (`l4d2_santa_hats_prefs`) para se adaptar a skins personalizadas.
- **Visibilidade inteligente:** oculta o próprio gorro em 1ª pessoa e em modo Ghost de infectados (Versus), mantendo visível em 3ª pessoa e para os outros jogadores.
- **Proteção contra `ERROR`:** verifica `cl_downloadfilter` e `cl_allowdownload` do cliente e oculta todos os gorros via `SDKHook_SetTransmit` (além de bloquear os comandos) para quem desativou downloads personalizados.
- **FastDL embutido:** registra os 7 arquivos (`models/santahats/` e `materials/models/santahats/`) automaticamente no `AddFileToDownloadsTable` sem precisar de `.txt` externo.

## Comandos

### Jogadores
| Comando | Descrição |
|---|---|
| `!santahatmenu` / `!gorromenu` | Abre o menu individual de ajuste (cor, posição, rotação, escala, ativar/desativar e restaurar padrão). |
| `!gorro` / `!santahat` | Ativa ou desativa rapidamente o próprio gorro. |

### Administradores (`ADMFLAG_GENERIC`)
| Comando | Descrição |
|---|---|
| `!santahatpos <x> <y> <z>` | Altera a posição padrão global (padrão: `-1.0 0.0 -5.0`). |
| `!santahatang <pitch> <yaw> <roll>` | Altera a rotação padrão global (padrão: `-45.0 0.0 0.0`). |
| `!santahatscale <valor>` | Altera a escala padrão global (padrão: `1.0`). |
| `!santahatinfo` | Exibe posição/rotação/escala padrão, contagem de comuns, status da `DownloadTable` e do cliente. |
| `!santahatreload` | Recria todos os gorros ativos no mapa. |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_hats.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d2_santahat_enable` | `1` | Ativa (`1`) ou desativa (`0`) o plugin. |
| `l4d2_santahat_survivors` | `1` | Coloca gorro nos sobreviventes (`1` = sim, `0` = não). |
| `l4d2_santahat_specials` | `1` | Coloca gorro nos infectados especiais (exceto Tank) (`1` = sim, `0` = não). |
| `l4d2_santahat_tank` | `0` | Coloca gorro no Tank (`1` = sim, `0` = não). |
| `l4d2_santahat_witch` | `0` | Coloca gorro na Witch (`1` = sim, `0` = não). |
| `l4d2_santahat_skin_team` | `0` | `0` = cor padrão vermelha (ou a escolhida pelo jogador), `1` = força azul nos infectados. |

## Instalação
1. Copie `addons/`, `models/` e `materials/` para a pasta `left4dead2/` do servidor.
2. Suba as pastas `models/` e `materials/` de `bz2 - fastdl files/` para a raiz do seu servidor FastDL.
