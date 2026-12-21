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
local held = false
UIManager={GetControl=function() return held end,GetShift=function() return held end}
local function control()
    return {SetHide=function(self,h) self.hidden=h end,
            SetText=function(self,t) self.text=t end,
            SetWorldPosition=function(self,p) self.pos=p end}
end
Controls={Status=control(),Pin=control(),Readout=control()}
UI={GetHeadSelectedUnit=function() return unit end}
GameDefines={MOVE_DENOMINATOR=60}
function unit:GetOwner() return 0 end
function unit:GetCurrHitPoints() return 74 end
function unit:GetMaxHitPoints() return 100 end
function unit:MovesLeft() return 90 end
function Vector2(x,y) return {x=x,y=y} end
function ToHexFromGrid(v) return v end
function HexToWorld(v) return v end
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

local enemy = Map.GetPlot(3,1)
local hidden=false
function enemy:IsInvisible(team,debug)
    assert(team==0 and not debug)
    return hidden
end
Players[1]={GetUnitByID=function(_,id) if id==8 then return enemy end end}
local combat = Events.RunCombatSim
local hurt = Events.SerialEventUnitSetDamage
local function attack()
    combat(0,7,0,0,100,1,8,0,20,100,false,1,1,3,1)
end
hidden=true
attack()
hurt(1,8,20,0)
tick(.05)
expect(0)
combat(1,8,0,0,100,0,7,0,20,100,false,3,1,1,1)
tick(.05)
expect(10) -- victim only
reset()
hidden=false
attack()
hurt(1,8,20,0)
tick(.05)
expect(3)
tick(.17)
expect(14) -- one burst and four trailing particles
hidden=true
tick(.01)
expect(0)
reset()
hidden=false
attack()
hidden=true
tick(.01)
expect(0)
hidden=false
tick(.22)
expect(0)

reset()
hurt(0,7,10,20)
hurt(1,999,30,10)
combat(0,7,0,0,100,1,8,0,20,100)
combat(0,7,0,0,100,1,8,0,20,100,false,1,1,4,1)
tick(.01)
expect(0)
hurt(1,8,20,10)
hurt(1,8,20,10)
attack() -- damage before combat
hurt(1,8,35,20)
tick(.01)
expect(10)
tick(.11)
expect(20)
Events.SerialEventCitySetDamage(0,9,25,0)
tick(.01)
expect(30)
reset()
enemy=Map.GetPlot(2,1)
function enemy:IsInvisible() return false end
combat(0,7,0,0,100,1,8,0,20,100,false,1,1,2,1)
tick(.05)
expect(3)
tick(.11)
expect(10)
Events.GameplaySetActivePlayer()
expect(0)
enemy=Map.GetPlot(6,1)
hurt(1,8,20,0)
tick(.1)
expect(0)
sv=false
hurt(0,7,30,20)
Events.SerialEventCitySetDamage(0,1,50,40)
tick(.1)
expect(0)
sv=true
for i=1,100 do hurt(0,7,i,i-1) end
assert(#instances==96)
tick(1)
expect(0)

reset()
held=true
tick(.01)
assert(not Controls.Status.hidden and not Controls.Pin.hidden)
assert(Controls.Pin.pos.x==1 and Controls.Readout.text=="74/100 HP   1.5 MP")
assert(Controls.Status.text:find("Steps 0"))
move(0,7,2,1)
tick(.15)
assert(Controls.Status.text:find("Steps 1"))
held=false
tick(.01)
assert(Controls.Status.hidden and Controls.Pin.hidden)
reset()
sv=false
held=true
tick(.1)
assert(Controls.Status.hidden and Controls.Pin.hidden)
