# [L4D2] Gift Rewards (`l4d2_cyberzoio_xmas_gift`)

Plugin for **Left 4 Dead 2** that makes Special Infected drop Christmas gifts (`holiday_gift`) on death and grants random rewards (Ammo, Health, Speed/Adrenaline, Incendiary Ammo, or Explosive Ammo) to survivors who pick them up.

## Credits
- **Original Author:** SilverShot ([AlliedModders](https://forums.alliedmods.net/showthread.php?t=320067)) — extra features based on `gabuch2`'s fork (`1.9.1-gabuch2`)
- **Editor / Fixes & Translation:** CyberZoio
- **Version:** `1.9` (revised)
- **Dependencies:** SourceMod 1.12+, `sdktools`, `sdkhooks` (SM built-in) + `left4dhooks` and `WeaponHandling` (optional)

## Changes from Original
- **Critical gift drop fix (`l4d2_gift_rewards_drop`):** changed the ConVar minimum bound from `0.0` to `-1.0` (and check to `< 0.0`). Previously, SourceMod clamped the default `-1.0` to `0.0`, completely disabling gift drops.
- **`sm_gift` command fix:** replaced `NULL_VECTOR` with a local `vAng` vector when calling `SetTeleportEndPoint`.
- **`Left4DHooks` game mode check fix:** used a local variable when flipping Versus/Survival bits in `IsAllowedGameMode()`, preventing the global mode variable from toggling on repeated calls.
- **Integrated features from `gabuch2`'s fork (cleaned and fixed):**
  - Native adrenaline effect on Speed reward (`m_bAdrenalineActive` + `adrenaline_used` event), making Speed work even without `WeaponHandling` (and stacking with WeaponHandling's speed boost when installed).
  - Revive incapacitated survivors on Health gift pickup (requires `Left4DHooks`).
  - Configurable healing via `l4d2_gift_rewards_heal` (`0` = full permanent health; `1`–`100` = temporary health with `pills_used` event).
  - Tier 3 weapon (M60 and Grenade Launcher) ammo refill toggle via `l4d2_gift_rewards_ammo_refill_tier_3` (requires `Left4DHooks`) + `ammo_pickup` event.
  - Configurable chat announcements (`l4d2_gift_rewards_chat_announce`) and Instructor Hints (`l4d2_gift_rewards_instructor_announce`), without `Event` handle leaks.
  - Multi-language support in `en`, `es`, `las`, `pt`, and `pt_p` (`l4d2_cyberzoio_xmas_gift.phrases.txt`), with automatic English fallback if the translation file is missing.
- **Stability improvements:** late-load support (`g_bLateLoad`), client/weapon safety checks, `TIMER_FLAG_NO_MAPCHANGE`, and division-by-zero protection in `TimerSize`.

## Features
- Automatic `holiday_gift` drops when Special Infected die, with configurable kill counter and drop chance.
- Weighted random rewards:
  - **Ammo:** refills primary reserve ammo and clip (with `Left4DHooks`), with optional Tier 3 exclusion.
  - **Health:** restores full permanent health or grants configurable temporary health; revives incapacitated survivors (with `Left4DHooks`).
  - **Speed:** applies adrenaline effect and, with `WeaponHandling`, boosts shooting, reloading, deploying, and melee speed by 50%.
  - **Incendiary Ammo:** grants incendiary ammo to the player's primary weapon (preserving laser sight and respecting the Tier 3 setting).
  - **Explosive Ammo:** grants explosive ammo to the player's primary weapon (preserving laser sight and respecting the Tier 3 setting).
- Optional gradual gift shrinking over time.
- Game mode activation filters.

## Commands
- `sm_gift` *(Admin / Root)* — Spawns a gift where the admin is aiming.
- `sm_gifter` *(Admin / Root)* — Immediately grants a random gift reward to the admin.

## ConVars (`cfg/sourcemod/l4d2_cyberzoio_xmas_gift.cfg`)
| ConVar | Default | Description |
|---|---|---|
| `l4d2_gift_rewards_allow` | `1` | Enables (`1`) or disables (`0`) the plugin. |
| `l4d2_gift_rewards_chance_ammo` | `100` | Weight/chance for the Ammo reward (`0` = disabled). |
| `l4d2_gift_rewards_chance_heal` | `100` | Weight/chance for the Health reward (`0` = disabled). |
| `l4d2_gift_rewards_chance_speed` | `100` | Weight/chance for the Speed/Adrenaline reward (`0` = disabled). |
| `l4d2_gift_rewards_chance_incendiary` | `100` | Weight/chance for the Incendiary Ammo reward (`0` = disabled). |
| `l4d2_gift_rewards_chance_explosive` | `100` | Weight/chance for the Explosive Ammo reward (`0` = disabled). |
| `l4d2_gift_rewards_count` | `5` | Number of Special Infected that must die before allowing a gift drop chance (`0` = no restriction). |
| `l4d2_gift_rewards_drop` | `-1.0` | Drop chance (`-1.0` = use game's `z_holiday_gift_drop_chance`; `0.0` = off; `1.0` = 100%). |
| `l4d2_gift_rewards_size` | `0.0` | Seconds over which to shrink gifts (`0.0` = off). |
| `l4d2_gift_rewards_speed` | `20.0` | Duration (in seconds) of the speed/adrenaline boost. |
| `l4d2_gift_rewards_heal` | `0` | `0` = restore full permanent health; `1`–`100` = grant that amount of temporary health. |
| `l4d2_gift_rewards_ammo_refill_tier_3` | `0` | `0` = do not refill Tier 3 weapons (M60/Grenade Launcher); `1` = refill them (requires `Left4DHooks`). |
| `l4d2_gift_rewards_chat_announce` | `1` | Prints (`1`) or hides (`0`) chat announcements on gift reward. |
| `l4d2_gift_rewards_instructor_announce` | `1` | Shows (`1`) or hides (`0`) Instructor Hints for the player who picked up a gift. |
| `l4d2_gift_rewards_modes` | `""` | Turn on the plugin in these game modes, comma-separated (empty = all). |
| `l4d2_gift_rewards_modes_off` | `""` | Turn off the plugin in these game modes, comma-separated (empty = none). |
| `l4d2_gift_rewards_modes_tog` | `0` | Game mode bitmask (`0`=All, `1`=Coop, `2`=Survival, `4`=Versus, `8`=Scavenge; add values together). |

## Installation
1. *(Optional, recommended)* Install `left4dhooks` and/or `WeaponHandling` to enable clip refills, Tier 3 control, incap revives, and weapon speed boosts.
2. Copy the `addons/` folder into your server's `left4dead2/` directory.
3. Restart the server or change map to generate `cfg/sourcemod/l4d2_cyberzoio_xmas_gift.cfg`.
