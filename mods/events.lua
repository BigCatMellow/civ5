-- Appended only to a temporary copy of the v1 mock harness. Report observations.
local function sample(label, dt)
    tick(dt or .01)
    print(label, count())
    tick(1)
    Events.StrategicViewStateChanged()
end
Events.StrategicViewStateChanged()
GameEvents.UnitSetXY(0,7,2,1)
GameEvents.UnitSetXY(0,7,3,1)
sample("two movement steps at 135 ms", .135)

local hidden = Map.GetPlot(3,1)
function hidden:IsInvisible() return true end
Players[1] = {GetUnitByID=function() return hidden end}
Events.SerialEventUnitSetDamage(1,8,25,10)
sample("undetected unit on visible plot")
Events.RunCombatSim(1,8,0,0,100,0,7,0,20,100,false,3,1,1,1)
sample("undetected attacker at 50 ms", .05)
Events.RunCombatSim(0,7,0,0,100,1,8,0,20,100)
sample("ten combat arguments without coordinates")
Events.SerialEventUnitSetDamage(0,7,20,10)
Events.SerialEventUnitSetDamage(0,7,35,20)
sample("two damage notifications on one tile")
Events.SerialEventUnitSetDamage(0,7,10,20)
sample("healing")
GameEvents.UnitSetXY(0,7,2,1)
Events.StrategicViewStateChanged()
sample("view reset during movement")
