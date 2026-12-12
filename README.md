# Endless Thunder

A Forager mod that removes the cooldown on the Thunder Rod and its upgrade, the Storm Rod.

After a rod fires, Forager makes you wait out a cooldown on the player (`rodCooldown`) before the next cast. While a thunder rod is in hand, this mod clears that cooldown every frame, so you can call lightning again right away. Other rods keep their normal cooldown unless you turn on `/etallrods`. Each cast still costs energy as usual.

The mod runs in `OnStepBegin`, before the player's own step, so the cleared cooldown is seen in the same frame. It treats the rod in hand as a thunder rod when the player's weapon sprite is `sprThunderRod` or `sprStormRod`, or while the player is shooting thunder.

## Commands

Press `t` in game to open the console.

| Command | Effect |
| --- | --- |
| `/ettoggle` | turn the mod on or off |
| `/etallrods` | also remove the cooldown for every other rod |
| `/etdebug` | print the player's rod variables whenever they change |
| `/etstatus` | print settings and how many cooldowns were cleared |

Settings changed by command reset on recompile or game restart.

## Install

This folder is the mod. Put it at `%LOCALAPPDATA%\Forager\mods\EndlessThunder\`, then in Forager's main menu open the modding menu, switch the mod from **OFF** to **ON**, and press **COMPILE**. If it does nothing, check `%LOCALAPPDATA%\Forager\error.log`.

## License

MIT. See [LICENSE](LICENSE).
