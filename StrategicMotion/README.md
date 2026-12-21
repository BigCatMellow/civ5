# Strategic Motion v2

A single-player UI add-in for Civilization V with Brave New World on Windows. It draws short-lived effects over Strategic View. All movement, damage and turn rules stay with the game.

**First playtest passed.** The player reported that v2 appeared to work in game. The Lua simulation tests also passed. The [live test record](../mods/README.md#first-live-test) tracks which settings and edge cases still need confirmation.

## Try it

1. If v2 is already installed, skip to step 2. Otherwise copy the whole `StrategicMotion/src` folder into the game's Documents MODS folder and name the copy **Strategic Motion (v 2)**. The .modinfo, .lua and .xml files belong directly inside it. Alternatively extract the ZIP made by the build command into MODS.
2. Open **Mods**, enable **Strategic Motion (v 2)** only, choose **Next** and start a fresh single-player game through the Mods menu. Leave v1 disabled.
3. Press **F10**. Select a unit, then hold **Ctrl+Shift** without clicking. Look for the v2 status strip and a health and movement readout over the selected unit. Release both keys to hide them.
4. Move two hexes, then try a melee attack, ranged attack and city bombardment. Toggle F10 during an effect. Normal view should stay clear.

To disable, leave the mod unchecked when starting the next game. No logging, DLL, SDK, DLC edits or save conversion required.

## Reading the map

| Effect | Meaning |
| --- | --- |
| Gold trail | One step by your unit. The native icon remains under game control. |
| Short orange stroke | Contact from an adjacent detected attacker. |
| Longer orange streak | A confirmed attack from two or three hexes away. |
| Expanding sparks | A visible contact or damage report. Damage alone can include attrition. |

The temporary strip counts animated steps, combat callbacks with both endpoints confirmed, and accepted damage reports since the last view or active-player reset. Reports and bursts can have different counts. If only Damage increases during combat, the add-in has a location for the impact but may lack an origin for the attack.

**Limits.** A long route keeps the active step and three recent steps. Wrap seams, jumps and unseen locations skip motion. Missing identities or mismatched coordinates suppress directional effects. A target that disappears immediately may have no impact marker. Two reports for one victim with the same final damage within 420 ms share a burst. The 96-particle pool recycles old effects under heavy load.

## Reproduce

Run from this directory with Python 3.10+ on Windows. The tests use the .NET Framework x86 compiler and the Steam installation path in [Run.cs](tests/Run.cs). Only run the harness on trusted code.

```powershell
python tests/run.py
python package.py --check
python package.py
```

The first command runs [Lua assertions](tests/test.lua) using mock game objects. The second checks the UI layout and manifest against source. The last refreshes the manifest after source edits and writes a verified ZIP to build/. Keep the tracked source and refreshed manifest together.

For testing in Civ V use the [live matrix](../mods/README.md#first-live-test). Record version, Quick settings, whether the strip appears, which counts change, and whether markers align after pan and zoom. The [v1 probes](../mods/README.md#reproduced-in-simulation) describe the earlier prototype only.
