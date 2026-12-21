# Strategic View companions

Five independent add-ins for Civilization V Brave New World on Windows, single-player. Each has its own Mods checkbox. [Strategic Motion v2](../StrategicMotion/README.md) is optional and adds animation.

## First game

1. Open **Mods** and enable Strategic Units, Strategic Intelligence, Strategic Empire, Strategic History and Strategic Planning. Keep Strategic Motion **v2** enabled if desired. Leave Motion v1 off.
2. Choose **Next** and start a fresh game through the modded single-player menu. Press **F10**.
3. Look for the five buttons near the top center. **Left-click** cycles a button through its views. **Right-click** turns that overlay off. A gold underline marks an active view. Hover a button for help.
4. Units starts on. The other four start closed. History collects observations even with its display closed. Toggling F10 hides the controls and preserves the selected views.

If the add-ins are missing, close Civ V and see [Installation](#installation). The live appearance and controls of the five new companions have not been confirmed in game.

## Reading the map

| Button | Views | What to look for |
| --- | --- | --- |
| Units | Units → Ready → Off | Health bars, movement pips and rank. Ready filters for movement remaining. |
| Intel | Targets → Danger ~ → Defense → Off | Select a ranged unit for FIRE. Move the pointer to inspect local danger and defense. |
| Empire | Cities → Repairs → Links → Off | Growth, production, pillaged tiles and capital connections. |
| History | Last turn → This turn → Replay → Off | Observed steps, combat and damage. Replay loops the previous turn chronologically. |
| Plan | View plans → Objective → Rally → City site → Attack → Defend → Road → Erase → Off | Review, label or draw on explored land. |

### Units

The upper strip changes from green to amber at 65% health and red at 30%. A blue pip indicates one movement point, with a shorter pip for a fraction. Units above six movement points scale to six pips. Exhausted units dim. F indicates fortification and each ^ indicates one level above the first, up to three. Cargo stays hidden. A tile can show two badges, with a stack count when a larger group is selected.

### Intelligence

- **Targets** checks visible wartime targets with the game's ranged strike query, up to ten tiles. Select a ranged unit with movement left. The normal attack cursor remains the final check.
- **Danger ~** estimates coverage within three hexes of the pointer. ! marks adjacency to an enemy melee unit, R marks ranged coverage up to four hexes and C marks a two-hex city radius. It considers detected enemies at war in their present positions. Terrain obstruction, remaining attacks, movement and special bonuses can change actual reach.
- **Defense** shows the plot defense modifier within two hexes. Other unit and combat bonuses are separate.

### Empire

Cities shows growth turns (G) and production turns (P). FOOD means negative food balance. IDLE means production needs a choice. PROCESS marks an ongoing conversion. A dash means no timer is available. An exclamation mark indicates isolation or blockade.

Repairs shows ROAD for damaged routes, FIX for pillaged improvements and BOTH for both on visible tiles you own. Allow a few seconds for distant tiles on a large map. Links distinguishes the capital, linked cities, isolated cities and blockades.

### History

The previous turn includes events observed between your turns. Blue arrows show friendly steps and orange arrows indicate hostile movement or a recorded strike. Negative totals combine observed damage per hex. Lost indicates a reported lethal unit hit. Targets that disappear before the event can be checked may be absent. The recap can include noncombat damage.

History holds up to 100 events per turn in memory. The overview draws arrows for the latest 20 entries. Replay shows one event at a time. Reloading or switching players clears history. Hidden events cannot be reconstructed later.

### Planning

1. Click **Plan** twice to reach **Objective**. Optionally enter a label in the small field. Hover an explored hex and tap **Ctrl alone** once, without clicking the map. Release the key between marks.
2. Cycle to Attack, Defend or Road. Tap Ctrl at the start, then at each waypoint. Choose **End** to finish that line. Orange arrows indicate attacks. Blue arrows show defensive lines and proposed roads.
3. Use **Erase** and tap Ctrl on an endpoint to remove the newest matching entry. **Undo** reverses up to 16 edits this session. Right-click the tab to close without deleting the plan.

The plan holds 48 entries per player. Labels on a shared hex show the newest entry. Lines across the wrap seam are skipped. Plans use the game's per-save storage when available. If the toolbar says local, annotations last only for this session. Test saving and reloading before relying on persistence. The annotations issue no orders.

## Installation

From a checkout with Python 3.10 or newer, run these commands in the StrategicSuite folder. The first produces a ZIP containing the five mod folders. Extract it under the Civilization 5 MODS directory, or use the second command to install directly on Windows.

```powershell
python build.py
python build.py --install (Join-Path ([Environment]::GetFolderPath('MyDocuments')) "My Games\Sid Meier's Civilization 5\MODS")
```

The installer checks existing copies and refuses to overwrite differing files. The source fragments in src are combined during packaging. Copy the generated folders, keeping the manifest, XML and Lua together. To disable a module, uncheck it before starting another game.

## Verification

Run `python build.py --test` with Lua 5.1 available as lua5.1 or with the Windows compiler and Civ V Lua library referenced by the [test runner](../StrategicMotion/tests/Run.cs). The [simulation](tests/test.lua) covers isolated contexts and all five together, toolbar changes, visibility, turn rollover, repair visibility, fractional movement, plan storage and undo. Build checks validate the entry points, control names, hashes, tab positions and archive contents.

For a live check, move a unit twice and inspect its pips. Locate a visible hostile unit with a ranged attacker selected. Check a city timer against its banner. Place a pin, end a turn, view the replay and reload a save to check the pin. Pan and zoom with all overlays on. Check that F10 and entering a city clear every companion control. No live results for this suite are recorded yet.
