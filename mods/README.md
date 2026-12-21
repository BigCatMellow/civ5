# Civilization V Strategic View mods

**Recommendation.** Start with movement and combat in a single-player Brave New World UI add-in. Build one reliable way to place an effect on a hex. Reuse it for unit status and tactical overlays. Keep the [standalone game design](../docs/design.md) independent.

**Current builds** — [Strategic Motion v2](../StrategicMotion/README.md) covers movement and combat. The [five companions](../StrategicSuite/README.md) cover the remaining overlay modules. This folder preserves the initial research and v1 probes for comparison.

## What the installed game supports

On Windows, the inspected DX11 executable reported 1.0.3.279. Both expansions were present. The mod cache listed Strategic Motion v1 as installed and disabled. Its XML and Lua matched the local source. Logging was off. No live event sequence or screenshot was captured. The running game and settings were left alone.

| Question | Evidence from stock BNW | Decision |
| --- | --- | --- |
| Can we load our own UI? | InGame.lua lines 1260–1268 loads activated InGameUIAddin contexts. The Mongol scenario pairs CivsAlive.xml with matching Lua, both import=0. | Use uniquely named XML and Lua files, with the XML as entry point. No replacement of global panels. See [VFS behavior](https://modiki.civfanatics.com/index.php/VFS_%28Civ5%29). |
| Can we attach graphics to the map? | CityBannerManager.lua line 632 places its Strategic View strike button with SetWorldPosition and HexToWorld. | Try that exact coordinate path for a stationary marker first. Test GridToWorld interpolation against it while zooming. |
| Can we move the native unit counter? | UnitFlagManager.lua lines 352–355 hides most normal flags in Strategic View. StrategicView art definitions map unit types to DDS files. Neither shows a native counter transform API. | Start with a traveling marker. A custom static icon is a separate experiment. Native sliding counters remain unproven. |
| Can we infer a path? | [UnitSetXY](https://modiki.civfanatics.com/index.php/GameEvents.UnitSetXY_%28Civ5_API%29) reports tile entries, including creation, before visual movement finishes. | Track the active player's units. Seed on entry, discard on destruction, and queue adjacent steps per unit. Never draw a jump across a wrap seam. |
| Can we show combat? | CityBannerManager.lua lines 1297–1312 consumes coordinates after the first eleven arguments. The [community signature](https://modiki.civfanatics.com/index.php/Events.RunCombatSim_%28Civ5_API%29) lists ten. | Record argument count in a live test. Use a directional effect only with confirmed endpoints. Keep an impact-only path for [unit damage](https://modiki.civfanatics.com/index.php/Events.SerialEventUnitSetDamage_%28Civ5_API%29) and city damage. |
| Can we prevent hidden information leaks? | EnemyUnitPanel.lua line 2186 checks [IsInvisible](https://modiki.civfanatics.com/index.php/Unit.IsInvisible_%28Civ5_API%29) separately. | Verify current plot visibility AND detection for each foreign unit. If identity is missing, suppress its marker. A known victim can still flash without exposing the shooter. |

Paths above are relative to Assets/DLC/Expansion2/UI/InGame unless noted. The Mongol scenario is under DLC_01. Run [audit.py](audit.py) against a local game directory to locate the references for another installation. A source match establishes a precedent only.

## Build order

| Order | Player-facing feature | First test and boundary |
| --- | --- | --- |
| 1. Motion | Follow a unit through several hexes and see the point of contact. | Queue movement, fix detection, separate melee contact from ranged travel. If attack type is ambiguous, use a neutral impact. Verify the [live matrix](#first-live-test). |
| 2. Unit status | Select a formation and see health and remaining movement. | Start with one selected friendly unit. Use GetCurrHitPoints / GetMaxHitPoints and MovesLeft / MOVE_DENOMINATOR. Test fractional movement, garrisons and stacked civilians. Expand only if icons stay legible. |
| 3. Tactical overlays | See which visible targets a selected ranged unit can hit now. | Compare CanRangeStrikeAt with the stock targeting cursor. Use owned markers and clear only those markers. Enemy reach is an estimate affected by terrain, movement and hidden orders. |
| 4. Empire conditions | Find disconnected cities, damaged roads and imminent growth. | Use IsCapitalConnectedToCity, IsBlockaded, IsRoutePillaged and city turn counts. Show known facts for the player's empire. A trade connection alone cannot establish military supply. |
| 5. Battle recap | Review what happened during the previous turn. | Keep a bounded in-memory list of already filtered observations. Preserve what was known at event time. Clear on active-player change. Test reload behavior before considering [save persistence](https://modiki.civfanatics.com/index.php/Persisting_data_%28Civ5%29). |
| 6. Planning | Mark objectives and draw routes. | Try temporary pins first. Compare with existing [Map Pins](https://www.picknmixmods.com/mods/CivV/UI/Map%20Pins.html) before investing in saved annotations. |

There is precedent for [Strategic View resource filtering](https://forums.civfanatics.com/threads/ui-resources.453038/) and [custom minimap overlays](https://www.picknmixmods.com/mods/CivV/UI/Overlay%20Barbarians.html). The latter uses a modular minimap dependency. Start with an independent control. Test a stock UI first and Enhanced User Interface separately before claiming compatibility.

**Separate gameplay experiments.** Begin logistics with a read-only connected-route overlay. Try migration as a forecast using city growth and route access. Try occupation as a temporary visual border. Actual supply penalties, population transfers, road building, changing tile ownership, diplomacy, weather and AI orders change the rules. Each needs a separate save, AI and balance test. [PlayerDoTurn](https://modiki.civfanatics.com/index.php/GameEvents.PlayerDoTurn_%28Civ5_API%29) is a candidate for turn processing. Investigate a custom DLL only for a specific missing hook given the [DLL compatibility constraint](https://forums.civfanatics.com/threads/game-is-crashing-becouse-of-mods-please-help.565192/). No DLL is proposed for the first three features.

## Reproduced in simulation

Run from the repository root on Windows. The optional second command requires the separate trusted v1 source project with its Lua harness, the stock 32-bit Lua library and .NET Framework compiler. It runs code from that checkout in a temporary copy. It does not load a game.

```powershell
python mods/audit.py
python mods/probe.py ..\StrategicMotion
```

All 23 stock source lookups matched. The original Lua assertions passed. The additional [event probes](events.lua) count visible mock controls. They deliberately report v1 behavior so future fixes can change the numbers.

| Input | Observed in v1 | Acceptance for the next build |
| --- | --- | --- |
| Two adjacent moves in one update | 10 dots at 135 ms | One five-dot segment at a time, in order. Bound backlog and skip stale segments. |
| Damage to an undetected unit on a visible tile | 10 dots | Zero. Never log its location either. |
| Undetected attacker and known victim | 2 traveling dots at 50 ms | No directional trace. Victim feedback only. |
| Ten combat arguments | 0 dots | No guessed coordinates. A separate confirmed damage event may still flash. |
| Two damage events on one hex | 10 dots total | Merge duplicate reports of one hit. Preserve genuinely distinct hits. Current 240 ms tile filter merges both. |
| Healing or changing views mid-step | 0 dots each | Preserve both results. |

The hidden-unit cases establish what happens **if** the engine supplies those events. The probes cannot prove that the game emits them. A damage event can also represent attrition. Keep that visual generic.

## First live test

**Initial result for v2 ([e90a465](https://github.com/BigCatMellow/civ5/commit/e90a465))** — the player reported a successful first run. No issues were reported. The specific settings and scenarios exercised are unknown, so individual rows remain open.

1. For follow-up checks, use a fresh modded single-player game with only v2 active. Hold Ctrl+Shift in Strategic View to read Steps, Contacts and Damage. Contacts counts confirmed endpoints. Damage includes accepted unit and city reports.
2. Select a friendly unit and hold Ctrl+Shift. Pan, zoom and toggle F10. Verify that the health readout stays aligned, disappears in normal view and allows selection clicks to pass through.
3. Repeat the same move, melee attack, ranged attack and city bombardment with Quick Movement and Quick Combat independently off and on. Record each combination below. If combat callbacks disappear, retain the damage effect and omit direction. If both disappear, investigate a visible health delta on the selected unit.
4. Check a newly created unit, a destroyed unit, a fog boundary, a hidden submarine, a wrapped edge, two attacks on the same tile, save/reload and a view switch mid-effect. No ghost markers, leaked positions or input blocking. Compare normal view and the same turn without the mod.

| Quick Movement | Quick Combat | Movement order | Contacts | Damage fallback | Alignment and cleanup |
| --- | --- | --- | --- | --- | --- |
| Off | Off | Pending | Pending | Pending | Pending |
| Off | On | Pending | Pending | Pending | Pending |
| On | Off | Pending | Pending | Pending | Pending |
| On | On | Pending | Pending | Pending | Pending |

**Proceed to unit status** once trails stay aligned, movement resolves in order and confirmed hits give feedback without disclosing hidden units. Record unsupported cases explicitly. If only static markers work, build the status overlay and revisit motion separately.
