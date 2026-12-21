-- The game Lua library executes each generated add-in in a fresh mock UI context.
local function setup(name)
    Events,GameEvents={},{}
    local function eventTable(t)
        setmetatable(t,{__index=function(self,key)
            local callbacks={}
            local event={Add=function(f) callbacks[#callbacks+1]=f end}
            setmetatable(event,{__call=function(_,...) for _,f in ipairs(callbacks) do f(...) end end})
            self[key]=event
            return event
        end})
    end
    eventTable(Events)
    eventTable(GameEvents)
    sv=true
    cityScreen=false
    current=0
    turn=20
    Mouse={eLClick=1,eRClick=2}
    GameDefines={MOVE_DENOMINATOR=60}
    Game={GetActivePlayer=function() return current end,GetActiveTeam=function() return current end,
        GetGameTurn=function() return turn end}
    function InStrategicView() return sv end
    function Vector2(x,y) return {x=x,y=y} end
    function HexToWorld(p) return p end
    function ToHexFromGrid(p) return p end
    function GridToWorld(x,y) return x*100,y*100,0 end
    plots={}
    Map={GetPlot=function(x,y) return plots[y*10+x] end,GetPlotByIndex=function(i) return plots[i] end,
        GetNumPlots=function() return 100 end, GetGridSize=function() return 10,10 end,
        PlotDistance=function(x,y,u,v) return math.max(math.abs(x-u),math.abs(y-v)) end}
    for i=0,99 do
        local p={x=i%10,y=math.floor(i/10),index=i,units={}}
        function p:GetX() return self.x end
        function p:GetY() return self.y end
        function p:GetPlotIndex() return self.index end
        function p:IsVisible() return not self.fog end
        function p:IsRevealed() return not self.unknown end
        function p:GetNumUnits() return #self.units end
        function p:GetUnit(n) return self.units[n+1] end
        function p:GetPlotCity() return self.city end
        function p:DefenseModifier() return self.def or 0 end
        function p:GetOwner() return self.owner or -1 end
        function p:IsRoutePillaged() return self.road end
        function p:IsImprovementPillaged() return self.farm end
        plots[i]=p
    end
    function Map.PlotDirection(x,y,d)
        local u=x+({1,1,0,-1,-1,0})[d+1]
        local v=y+({0,-1,-1,0,1,1})[d+1]
        if u>=0 and u<10 and v>=0 and v<10 then return Map.GetPlot(u,v) end
    end
    function unit(id,owner,index)
        local u={id=id,owner=owner,p=plots[index],moves=90,hp=80}
        function u:GetOwner() return self.owner end
        function u:GetID() return self.id end
        function u:GetPlot() return self.p end
        function u:GetX() return self.p.x end
        function u:GetY() return self.p.y end
        function u:IsCargo() return self.cargo end
        function u:IsInvisible() return self.hidden end
        function u:GetCurrHitPoints() return self.hp end
        function u:GetMaxHitPoints() return 100 end
        function u:MovesLeft() return self.moves end
        function u:MaxMoves() return 120 end
        function u:GetLevel() return 3 end
        function u:GetFortifyTurns() return 2 end
        function u:GetTeam() return self.owner end
        function u:Range() return 2 end
        function u:IsRanged() return true end
        function u:IsCombatUnit() return true end
        function u:IsEmbarked() return false end
        function u:CanRangeStrikeAt(x,y) return x==6 and y==4 end
        table.insert(u.p.units,u)
        return u
    end
    function iter(items)
        local i=0
        return function() i=i+1 return items[i] end
    end
    selected=unit(7,0,44)
    enemy=unit(8,1,46)
    own={selected}
    cities={}
    Players={[0]={Units=function() return iter(own) end,Cities=function() return iter(cities) end,
         GetUnitByID=function(_,id) if id==7 then return selected end end,
         GetCityByID=function(_,id) return cities[id] end},
         [1]={GetUnitByID=function(_,id) if id==8 then return enemy end end}}
    Teams={[0]={IsAtWar=function(_,t) return t==1 end}}
    hover=44
    UI={GetHeadSelectedUnit=function() return selected end,IsCityScreenUp=function() return cityScreen end,
        GetMouseOverHex=function() return plots[hover].x,plots[hover].y end}
    ctrl=false
    UIManager={GetControl=function() return ctrl end, GetShift=function() return false end, GetAlt=function() return false end}
    local function control()
        local c={}
        function c:GetText() return self.text or '' end
        function c:SetText(t) self.text=t end
        function c:SetHide(h) self.hidden=h end
        function c:SetSizeVal(w,h) self.w=w self.h=h end
        function c:SetOffsetVal(x,y) self.x=x self.y=y end
        function c:SetWorldPosition(p) self.pos=p end
        function c:SetWorldPositionVal(x,y,z) self.pos=Vector2(x,y) end
        function c:SetAlpha(a) self.alpha=a end
        function c:SetToolTipString(t) self.tip=t end
        function c:RegisterCallback(which,f) self[which]=f end
        return c
    end
    function context(name)
        local path="build/Strategic "..name.." (v 1)/Strategic"..name
        local file=assert(io.open(path..".xml"))
        local xml=file:read("*a")
        file:close()
        function controls(t,layout)
            for id in layout:gmatch('ID="(%w+)"') do t[id]=control() end
        end
        local Controls={}
        controls(Controls,xml)
        local instances={}
        local onUpdate
        local ContextPtr={SetUpdate=function(_,f) onUpdate=f end,BuildInstanceForControl=function(_,kind,c)
            local body=assert(xml:match('<Instance Name="'..kind..'">(.-)</Instance>'))
            controls(c,body)
            table.insert(instances,c)
        end}
        local chunk=assert(loadfile(path..".lua"))
        setfenv(chunk,setmetatable({Controls=Controls, ContextPtr=ContextPtr},{__index=_G}))
        chunk()
        return Controls,instances,onUpdate
    end
    Controls,instances,tick=context(name)
    function count()
        local n=0
        for _,c in ipairs(instances) do if not c.Anchor.hidden then n=n+1 end end
        return n
    end
    function cycle() Controls.Toggle[1]() tick(.01) end
    function exitView()
        sv=false
        Events.StrategicViewStateChanged()
        tick(1)
        assert(count()==0 and Controls.Toggle.hidden)
    end
    tick(.01)
end

setup("Units")
assert(count()==1)
local badge=instances[1]
assert(badge.Healthy.w==30 and badge.Rank.text=="F ^^")
assert(badge.Pip2.w==3 and badge.Pip3.hidden)
selected.moves=0
selected.hp=20
tick(.5)
assert(not badge.Critical.hidden and badge.BadgeBody.alpha<1)
cycle()
assert(count()==0)
cycle()
assert(Controls.Line.hidden)
cycle()
table.insert(own,unit(9,0,44))
tick(.5)
assert(count()==2 and instances[2].BadgeBody.y<0)
selected.cargo=true
tick(.5)
assert(count()==1)
exitView()

setup("Intelligence")
cycle()
assert(count()==1 and instances[1].Text.text:find("FIRE"))
enemy.hidden=true
tick(1)
assert(count()==0)
cycle()
assert(count()==0)
enemy.hidden=false
tick(1)
assert(count()>1 and instances[1].Text.text:find("R"))
enemy.p.fog=true
tick(1)
assert(count()==0)
enemy.p.fog=false
plots[44].def=25
cycle()
assert(count()==19 and instances[1].Text.text=="+25%")
Controls.Toggle[2]()
assert(count()==0)
exitView()

setup("Empire")
local c={}
function c:Plot() return plots[44] end
function c:IsCapital() return false end
function c:IsBlockaded() return self.block end
function c:FoodDifferenceTimes100() return 150 end
function c:GetFoodTurnsLeft() return 4 end
function c:IsFoodProduction() return false end
function c:IsProduction() return true end
function c:IsProductionProcess() return false end
function c:GetCurrentProductionDifferenceTimes100() return 500 end
function c:GetProductionTurnsLeft() return 2 end
function c:GetNumCityPlots() return 1 end
function c:GetCityIndexPlot() return plots[44] end
Players[0].IsCapitalConnectedToCity=function() return false end
cities[1]=c
cycle()
assert(count()==1 and instances[1].Text.text=="G 4  P 2 !")
plots[25].road=true
plots[25].owner=0
plots[26].farm=true
plots[26].owner=1
cycle()
assert(count()==1 and instances[1].Text.text:find("ROAD"))
plots[25].fog=true
tick(1)
assert(count()==0)
cycle()
assert(count()==1 and instances[1].Text.text:find("ISOLATED"))
c.block=true
tick(1)
assert(instances[1].Text.text:find("BLOCKADE"))
exitView()

setup("History")
Events.ActivePlayerTurnStart()
Events.ActivePlayerTurnEnd()
enemy.p=plots[45]
GameEvents.UnitSetXY(1,8,5,4)
Events.SerialEventUnitSetDamage(1,8,40,20)
Events.SerialEventUnitSetDamage(1,8,100,40)
enemy.hidden=true
Events.SerialEventUnitSetDamage(1,8,60,10)
Events.RunCombatSim(1,8,0,0,100,0,7,0,20,100,false,5,4,4,4)
enemy.hidden=false
Events.RunCombatSim(1,8,0,0,100,0,7,0,20,100,false,5,4,4,4)
turn=21
Events.ActivePlayerTurnStart()
cycle()
assert(Controls.Summary.text:find("4 observed"))
local found=false
for _,c in ipairs(instances) do
    if c.Text and c.Text.text:find("Lost %-80") then found=true end
end
assert(found)
cycle()
assert(count()==0)
Events.SerialEventUnitSetDamage(0,7,35,15)
tick(.1)
assert(count()==1)
cycle()
assert(Controls.Summary.text:find("Enemy"))
tick(1.2)
assert(Controls.Summary.text:find("Hit"))
Events.GameplaySetActivePlayer()
tick(.1)
assert(count()==0)
exitView()

local saved={}
Modding={OpenSaveData=function()
    return {GetValue=function(k) return saved[k] end,SetValue=function(k,v) saved[k]=v end}
end}
setup("Planning")
local function tap(n)
    hover=n
    ctrl=true
    tick(.01)
    tick(.01)
    ctrl=false
    tick(.01)
end
cycle()
assert(count()==0 and Controls.Field.hidden)
cycle()
assert(not Controls.Field.hidden)
Controls.Caption:SetText("H|ill;[A]")
plots[49].unknown=true
tap(49)
assert(count()==0)
tap(45)
assert(count()==1 and instances[1].Text.text=="HillA")
cycle()
tap(47)
cycle()
tap(42)
assert(count()==3)
cycle()
tap(44)
tap(46)
assert(count()>10 and Controls.Field.hidden)
Controls.Finish[1]()
tick(.1)
local old=count()
cycle()
tap(44)
tap(34)
assert(count()>old)
Controls.Undo[1]()
tick(.1)
assert(count()==old)
cycle()
tap(44)
tap(43)
cycle()
tap(43)
assert(count()==old)
exitView()
setup("Planning")
cycle()
assert(count()==old)
current=1
Players[1].Units=function() return iter({}) end
Events.GameplaySetActivePlayer()
tick(.01)
assert(count()==0 and Controls.Caption:GetText()=="")
exitView()
Modding=nil
setup("Planning")
cycle()
cycle()
tap(45)
assert(count()==1 and Controls.Hint.text:find("local"))
exitView()

-- All five contexts share one event bus, as in a combined game.
setup("Units")
local contexts={{Controls,instances,tick}}
for _,name in ipairs({"Intelligence","Empire","History","Planning"}) do
    contexts[#contexts+1]={context(name)}
end
local function refresh()
    for _,ctx in ipairs(contexts) do ctx[3](.5) end
end
refresh()
for i,ctx in ipairs(contexts) do
    assert(not ctx[1].Toggle.hidden)
    if i>1 then ctx[1].Toggle[1]() end
end
refresh()
assert(contexts[2][1].Title.text=="Targets" and contexts[3][1].Title.text=="Cities")
assert(contexts[4][1].Title.text=="Last turn" and contexts[5][1].Title.text=="View plans")
Events.ActivePlayerTurnEnd()
Events.SerialEventUnitSetDamage(0,7,30,10)
Events.ActivePlayerTurnStart()
refresh()
assert(contexts[4][1].Summary.text:find("1 observed"))
contexts[5][1].Toggle[2]()
refresh()
assert(contexts[5][1].Tools.hidden and not contexts[4][1].Summary.hidden)
cityScreen=true
refresh()
for _,ctx in ipairs(contexts) do
    assert(ctx[1].Toggle.hidden)
    for _,c in ipairs(ctx[2]) do assert(c.Anchor.hidden) end
end
cityScreen=false
refresh()
assert(not contexts[1][1].Toggle.hidden)
sv=false
Events.StrategicViewStateChanged()
refresh()
for _,ctx in ipairs(contexts) do assert(ctx[1].Toggle.hidden) end
print("Five independent add-ins and combined UI passed")
