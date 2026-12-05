# Market Stagger (prototype)

Vanilla calls `Market.advance` on every market on every campaign tick, and 4 times per frame at 4x. This mod turns that loop off through the economy's private `skipMarketAdvance` flag and advances each market once every `marketStaggerTicksPerCycle` ticks (default 8) instead, passing it all the time that passed since its last turn. That is the same trick vanilla uses for star systems you aren't in.

## Build

`.\build.ps1` compiles against `E:\Dev\Starsector-0.98.5a-RC9\starsector-core`, runs the scheduler checks and writes `jars\MarketStagger.jar`. `.\package.ps1` builds and writes the tester zip to `dist\MarketStagger-<version>.zip`, with `release-readme.txt` as its `README.txt`. `jars\`, `build\` and `dist\` are generated and not committed.

## Install

Copy `mod_info.json`, `data\` and `jars\` into `C:\Games\Starsector-0.98.5a-RC9\mods\Market Stagger\` and enable it in the launcher. `starsector.log` shows `Market Stagger on` after loading a save. Set `marketStaggerTicksPerCycle` to 1 in `data\config\settings.json` to turn it off without removing it (needs a game restart).

## Safe to remove

The flag is set back to false before every save, so saves never store it switched on. Removing the mod restores vanilla market updates on the next load.

## Known differences from vanilla

- A market's stability-change reapply, temporary modifier expiry and industry progress happen up to 7 ticks (about a tenth of a second at 1x) later.
- Market conditions and industries get one larger time step instead of several small ones. Code that counts calls instead of summing time would run less often.
- On a tick where the game pauses or unpauses partway through, markets lose or gain that one tick's time.
