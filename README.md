# Endless Energy

A Forager mod that gives you infinite energy and hides the energy bar, since it's no longer needed.

Every action in Forager drains energy, and running out costs health. This mod refills energy to its maximum every step (`OnStepBegin` and `OnStep`), so it never goes down. It checks both `global.energy` / `global.energyMax` and the player's own `energy` / `energyMax`, whichever the game uses.

The energy bar is hidden by moving the origin of its sprite (`sprEnergyBar`) far off screen, since Forager's mod runtime can't replace sprites. `/eebar` puts it back, and so does turning the mod off.

## Commands

Press `t` in game to open the console.

| Command | Effect |
| --- | --- |
| `/eetoggle` | turn infinite energy on or off |
| `/eebar` | show or hide the energy bar |
| `/eedebug` | print the energy variables the mod can see |
| `/eestatus` | print current settings |

Settings changed by command reset on recompile or game restart.

## Install

This folder is the mod. Put it at `%LOCALAPPDATA%\Forager\mods\EndlessEnergy\`, then in Forager's main menu open the modding menu, switch the mod from **OFF** to **ON**, and press **COMPILE**. If it does nothing, check `%LOCALAPPDATA%\Forager\error.log`.

## License

MIT. See [LICENSE](LICENSE).
