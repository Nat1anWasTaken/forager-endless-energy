# Endless Energy

A Forager mod that gives you infinite energy.

Every action in Forager drains the player's energy (`energy` / `energyMax` on `objPlayer`), and running out costs health. This mod sets energy back to its maximum on every player in `OnStepBegin`, `OnStep` and `OnStepEnd`, so it never goes down.

The energy bar stays on screen. Forager's mod runtime can't edit the game's built-in sprites, so the mod has no way to hide it.

## Commands

Press `t` in game to open the console.

| Command | Effect |
| --- | --- |
| `/eetoggle` | turn infinite energy on or off |
| `/eedebug` | print each energy drain the mod catches and refills |
| `/eestatus` | print settings, steps run, drains refilled, and each player's energy |

Settings changed by command reset on recompile or game restart.

## Install

This folder is the mod. Put it at `%LOCALAPPDATA%\Forager\mods\EndlessEnergy\`, then in Forager's main menu open the modding menu, switch the mod from **OFF** to **ON**, and press **COMPILE**. If it does nothing, check `%LOCALAPPDATA%\Forager\error.log`.

## License

MIT. See [LICENSE](LICENSE).
