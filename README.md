# Endless Energy

A Forager mod that gives rods (the Thunder Rod and the rest) infinite energy, with no cooldown when it runs out.

Firing a rod uses up its charge (`rodCharge`, up to `maxRodCharge` on `objPlayer`, shown as the small bar beside the player). When the charge runs out, the rod goes on a cooldown (`rodCooldown`) before it can fire again. These can be plain numbers or arrays with one slot per rod. This mod keeps every `rodCharge` slot at its `maxRodCharge` and clears every `rodCooldown` slot, in `OnStepEnd` after the player's own step. To stay cheap, it scans the full arrays only every 30 steps (about half a second) to find the slots that drain, and each step fixes just those, so a rod you start using can drain for up to half a second before it's pinned full.

The bar beside the player stays on screen. The game draws it directly (it has no sprite), and Forager's mod runtime gives no way to stop that.

## Commands

Press `t` in game to open the console.

| Command | Effect |
| --- | --- |
| `/eetoggle` | turn the mod on or off |
| `/eedebug` | print `rodCharge` / `maxRodCharge` / `rodCooldown` whenever they change |
| `/eestatus` | print settings, steps run, refills, the slots being kept full, and the current rod values |

Settings changed by command reset on recompile or game restart.

## Install

This folder is the mod. Put it at `%LOCALAPPDATA%\Forager\mods\EndlessEnergy\`, then in Forager's main menu open the modding menu, switch the mod from **OFF** to **ON**, and press **COMPILE**. If it does nothing, check `%LOCALAPPDATA%\Forager\error.log`.

## License

MIT. See [LICENSE](LICENSE).
