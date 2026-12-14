# [L4D2] Crazy Chargers (`l4d2_cyberzoio_crazychargers`)

Conversión completa a **SourceMod 1.12** del addon VScript *Crazy Chargers*, haciendo que los Chargers sean más rápidos, escalen con la dificultad y puedan girar libremente durante su embestida (*charge*).

## Créditos
- **Autor Original (VScript):** Corøna
- **Conversor a SourceMod 1.12 / Editor:** CyberZoio
- **Versión:** `1.0.0`
- **Dependencias:** SourceMod 1.12+, `sdktools` (nativo de SM; sin dependencias externas)

## Cambios respecto al Original
- Convertido íntegramente del addon VScript original (Corøna) a **SourceMod 1.12** (100% del lado del servidor, sin requerir VPK en clientes).
- Añadidas ConVars dedicadas (`l4d2_cc_*`) con `AutoExecConfig` y comando `!bhop` integrado.

## Funcionalidades
- **Dirección libre durante el Charge:** los Chargers pueden girar y perseguir supervivientes libremente mientras embisten.
- **5 modos predefinidos:** Normal, Insane, Versus Normal, Versus Crazy y *Steering Only* (solo dirección libre sin alterar ConVars del juego).
- **Eliminación opcional de resistencia:** permite quitar la resistencia de daño del Bot Charger durante el charge (activado automáticamente en modo Insane).
- **Auto-Bunnyhop (`!bhop`):** sistema integrado de auto-bhop para jugadores (activado automáticamente en modo Insane o por ConVar).

## Comandos
| Comando | Permiso | Descripción |
|---|---|---|
| `!bhop` | Todos | Activa o desactiva el Auto-Bunnyhop personal (cuando está habilitado). |

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_crazychargers.cfg`)
| ConVar | Predeterminado | Descripción |
|---|---|---|
| `l4d2_cc_enable` | `1` | Activa (`1`) o desactiva (`0`) el plugin. |
| `l4d2_cc_mode` | `0` | Modo: `0` = Normal (`ccharger`), `1` = Insane (`ccmut`), `2` = Versus Normal (`ccmutvs`), `3` = Versus Crazy (`ccmutvs2`), `4` = Steering Only (sin cambiar cvars). |
| `l4d2_cc_unlock_steering` | `1` | Permite a los Chargers girar y moverse libremente al embestir (`1` = sí, `0` = no). |
| `l4d2_cc_remove_charge_resist` | `0` | Quita la resistencia de daño del Bot Charger al embestir (`1` = sí, `0` = no). |
| `l4d2_cc_autobhop` | `0` | Activa el Auto-Bunnyhop (`!bhop`) para jugadores (`1` = sí, `0` = no). |

## Instalación
1. Copia `addons/` en la carpeta `left4dead2/` de tu servidor.
2. Reinicia el servidor o carga con `sm plugins load l4d2_cyberzoio_crazychargers`.
