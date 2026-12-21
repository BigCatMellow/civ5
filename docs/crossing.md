# The Crossing

A six-turn paper test for one player. Can you keep Reedbank fed and protect both the bridge and the upland farms? Give yourself six counters, a pencil and five minutes. All numbers are provisional.

## Set the board

```text
                  Upland farms
                /              \
Granary ---- Ridge              Reedbank
    \                           /
     West bank ---- Bridge ---- East bank
                       |
                   Raid camp
```

Lines show connections between hexes. Both roads start at the same granary and end at Reedbank. The lower road delivers **4 food**. The upland road delivers **2**. You can use only one road per turn. The granary has ample grain.

Reedbank begins with **3 food** and holds at most **6** after consumption. The town eats 2 per turn. Its field guard eats 1 more while deployed. Start with the guard in town. Record the food total and mark the farms intact.

## Play each turn

1. **See the threat.** Turn 1 is quiet. On turns 2 through 5 a raiding party tries to take the bridge. On turn 3 a second party threatens the farms. Both parties leave before turn 6.
2. **Order the guard.** Defend the bridge, protect the farms or withdraw to the granary. A deployed guard can change posts each turn. Withdrawal is permanent for this test and stops its food cost immediately.
3. **Choose one road.** Commit before resolving combat. No automatic rerouting in the paper test.
4. **Resolve contact.** A defended site repels its raiders. An undefended bridge under attack is closed for that turn. An undefended farm raid on turn 3 permanently damages the farms and cuts upland delivery to 1 starting that turn. The legal border never changes.
5. **Deliver and eat.** A closed road delivers zero. Add the delivery, subtract consumption, then cap stores at 6. A negative result means hunger and ends the run. Zero means everyone ate with nothing left.

**Result.** Survive six turns. Record intact farms, whether the guard is still deployed and the final reserve. Compare those outcomes instead of combining them into a score. To qualify as a full success, keep both the farms and guard and finish with at least 4 food.

## Try before reading the traces

Before turn 3, point to the route that will feed the town if the guard leaves the bridge. Predict the food total. After the turn, explain the change from the map. Repeat from a starting reserve of zero. Does the same order still work?

<details>
<summary>Worked examples and a balance challenge</summary>

| Orders | 1 | 2 | 3 | 4 | 5 | 6 | Consequence |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Defend bridge and use it every turn | 4 | 5 | 6 | 6 | 6 | 6 | Farms damaged |
| Switch guard and shipment to farms on turn 3 only | 4 | 5 | 4 | 5 | 6 | 6 | Full success |
| Protect farms and use ridge during all four raids | 4 | 3 | 2 | 1 | 0 | 1 | No buffer before relief |
| Withdraw on turn 2 and use ridge during raids | 4 | 4 | 3 | 2 | 1 | 3 | Farms damaged, guard gone |
| Protect farms but stay on bridge road | 4 | 1 | Hunger | | | | Missed deliveries |

**Challenge.** Switching posts for one turn wins too easily once the schedule is known. With zero initial food the same switch still works, ending at 4. Try that low reserve with an extra turn of travel to change posts. For this variant the guard defends neither site on a travel turn. Can a player still protect both objectives? Compare the choices before introducing random combat.

</details>

## What a digital version must show

When the guard changes posts, animate the departure and arrival. Show contact at the attacked site, then change its control marker. Selecting Reedbank should explain the entire calculation, for example **5 stored + 2 delivered − 3 eaten = 4 remaining**. Undoing a preview must leave the board unchanged. Skipping animation must yield the same stores, damage and occupation as watching it.

[Roadmap and playtest criteria](../.maps/roadmap.md)
