# [L4D2] Crazy Chargers (`l4d2_cyberzoio_crazychargers`)

Conversão completa para **SourceMod 1.12** do addon VScript *Crazy Chargers*, deixando os Chargers muito mais rápidos, dinâmicos, com escala por dificuldade e direção totalmente livre durante a investida (*charge*).

## Créditos
- **Autor Original (VScript):** Corøna
- **Conversor para SourceMod 1.12 / Editor:** CyberZoio
- **Versão:** `1.0.0`
- **Dependências:** SourceMod 1.12+, `sdktools` (nativo do SM; sem dependências externas)

## Alterações em relação ao Original
- Convertido integralmente do addon VScript original (Corøna) para **SourceMod 1.12** (100% *server-side*, sem exigir VPK/addon nos clientes).
- Adicionadas ConVars dedicadas (`l4d2_cc_*`) com `AutoExecConfig` e comando `!bhop` integrado.

## Funcionalidades
- **Direção livre no Charge:** Chargers conseguem fazer curvas e perseguir sobreviventes livremente durante a investida.
- **5 modos predefinidos (presets):** Normal, Insane, Versus Normal, Versus Crazy e *Steering Only* (apenas curvas livres sem alterar ConVars do jogo).
- **Remoção opcional da resistência de dano:** permite desativar a redução de dano do Bot Charger durante o charge (ativado automaticamente no modo Insane).
- **Auto-Bunnyhop (`!bhop`):** sistema integrado de auto-bhop para jogadores (ativado automaticamente no modo Insane ou via ConVar).

## Comandos
| Comando | Permissão | Descrição |
|---|---|---|
| `!bhop` | Todos | Ativa ou desativa o Auto-Bunnyhop pessoal (quando habilitado pelo plugin/modo). |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_crazychargers.cfg`)
| ConVar | Padrão | Descrição |
|---|---|---|
| `l4d2_cc_enable` | `1` | Ativa (`1`) ou desativa (`0`) o plugin. |
| `l4d2_cc_mode` | `0` | Modo preset: `0` = Normal (`ccharger`), `1` = Insane (`ccmut`), `2` = Versus Normal (`ccmutvs`), `3` = Versus Crazy (`ccmutvs2`), `4` = Steering Only (sem alterar cvars). |
| `l4d2_cc_unlock_steering` | `1` | Permite que Chargers façam curvas e se movam livremente durante o charge (`1` = sim, `0` = não). |
| `l4d2_cc_remove_charge_resist` | `0` | Remove resistência de dano do Bot Charger durante o charge (`1` = sim, `0` = não). |
| `l4d2_cc_autobhop` | `0` | Ativa o Auto-Bunnyhop (`!bhop`) para jogadores (`1` = sim, `0` = não). |

## Instalação
1. Copie `addons/` para a pasta `left4dead2/` do servidor.
2. Reinicie o servidor ou carregue com `sm plugins load l4d2_cyberzoio_crazychargers`.
