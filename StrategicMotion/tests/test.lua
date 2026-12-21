local function eventTable()
    return setmetatable({}, {__index=function(t,k)
        return {Add=function(fn) t[k]=fn end}
    end})
end
Events,GameEvents=eventTable(),eventTable()
local sv=true
function InStrategicView() return sv end
function GridToWorld(x,y) return x*100,y*100,0 end
Game={GetActivePlayer=function() return 0 end, GetActiveTeam=function() return 0 end}
Map={PlotDistance=function(x,y,u,v) return math.max(math.abs(x-u), math.abs(y-v)) end}
function Map.GetPlot(x,y)
    return {GetX=function() return x end, GetY=function() return y end,
        GetPlotIndex=function() return x end, IsVisible=function() return x<6 end}
end
local unit=Map.GetPlot(1,1)
function unit:GetID() return 7 end
function unit:GetPlot() return self end
Players={[0]={Units=function() local u=unit return function() local v=u u=nil return v end end,
    GetUnitByID=function() return unit end, GetCityByID=function() return Map.GetPlot(3,1) end}}
local instances={}
Controls={}
ContextPtr={}
function ContextPtr:SetUpdate(fn) tick=fn end
function ContextPtr:BuildInstanceForControl(name,s)
    table.insert(instances,s)
    s.Anchor={SetHide=function(_,h) s.hidden=h end,SetWorldPositionVal=function(_,x) s.x=x end}
    s.Edge={SetOffsetVal=function() end,SetAlpha=function() end}
    s.Gold={SetHide=function() end}
    s.Fire=s.Gold
end
local function count()
    local n=0
    for _,s in ipairs(instances) do if not s.hidden then n=n+1 end end
    return n
end
dofile("src/StrategicMotion.lua")
local move = GameEvents.UnitSetXY
local reset = Events.StrategicViewStateChanged
local function expect(n)
    assert(count()==n, "expected "..n.." particles, saw "..count())
end

move(0,7,2,1)
move(0,7,3,1)
tick(.09)
expect(5)
assert(math.abs(instances[1].x-150)<.01)
tick(.18)
tick(.09)
expect(5)
assert(math.abs(instances[6].x-250)<.01)
tick(.4)
expect(0)

-- Independent units can move concurrently. Spawning and destruction never join paths.
reset()
move(0,8,2,1)
move(0,8,3,1)
move(0,7,2,1)
tick(.1)
expect(10)
reset()
Events.SerialEventUnitDestroyed(0,7)
move(0,7,2,1)
move(0,7,2,1)
move(0,7,5,1)
move(0,7,6,1)
move(1,7,3,1)
tick(.1)
expect(0)

reset()
for i=1,120 do move(0,7,1+i%2,1) end
for i=1,4 do
    tick(.1)
    expect(5)
    tick(.17)
end
tick(.1)
expect(0)
move(0,7,2,1)
move(0,7,3,1)
sv=false
reset()
move(0,7,2,1)
tick(.1)
expect(0)
sv=true
reset()
