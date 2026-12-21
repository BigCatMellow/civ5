-- Last turn, current turn and chronological replay of observed battlefield events.
modes={"History","Last turn","This turn","Replay"}
tips={"Open your last observed turn. History starts when the game loads.",
      "Previous turn including AI moves. Red numbers show damage. Click for this turn.",
      "Observed movement and damage this turn. Click to replay last turn.",
      "Plays the previous turn in order. Right-click to hide."}
local previous,current,positions={},{},{}
local replay,timer=1,0
local lastTurn
local function key(owner,id) return owner.."/"..id end
local function record(kind,p,origin,n)
    if #current>=100 then table.remove(current,1) end
    current[#current+1]={kind=kind,index=p:GetPlotIndex(),from=origin,n=n}
    invalidate()
end
local function lookup(owner,id)
    if not owner or owner<0 or not id or id<0 or not Players[owner] then return end
    local u=Players[owner]:GetUnitByID(id)
    if u and detected(u,u:GetPlot()) then return u end
end
local function seed()
    positions={}
    local player=Players[active()]
    if not player then return end
    for u in player:Units() do
        if detected(u,u:GetPlot()) then positions[key(active(),u:GetID())]=u:GetPlot():GetPlotIndex() end
    end
end
Events.ActivePlayerTurnEnd.Add(function()
    -- Remember only currently detected enemies so their first step can be shown.
    seed()
    for i=0,Map.GetNumPlots()-1 do
        local p=Map.GetPlotByIndex(i)
        if visible(p) then
            for j=0,p:GetNumUnits()-1 do
                local u=p:GetUnit(j)
                if detected(u,p) and Teams[team()]:IsAtWar(u:GetTeam()) then
                    positions[key(u:GetOwner(),u:GetID())]=i
                end
            end
        end
    end
end)
Events.ActivePlayerTurnStart.Add(function()
    local t=Game.GetGameTurn()
    if lastTurn~=t then
        lastTurn=t
        previous,current=current,{}
        replay,timer=1,0
        seed()
        invalidate()
    end
end)
Events.GameplaySetActivePlayer.Add(function()
    previous,current,positions={},{},{}
    lastTurn=nil
end)
Events.SequenceGameInitComplete.Add(seed)
seed()

GameEvents.UnitSetXY.Add(function(owner,id,x,y)
    local k=key(owner,id)
    local old=positions[k]
    positions[k]=nil
    if not x or not y or x<0 or y<0 then return end
    local u=lookup(owner,id)
    if not u or u:GetX()~=x or u:GetY()~=y then return end
    local ours=owner==active()
    if not ours and not Teams[team()]:IsAtWar(u:GetTeam()) then return end
    local p=u:GetPlot()
    positions[k]=p:GetPlotIndex()
    local start=old and Map.GetPlotByIndex(old)
    if visible(start) and Map.PlotDistance(start:GetX(),start:GetY(),x,y)==1 then
        record(ours and "Move" or "Enemy",p,old)
    end
end)
Events.SerialEventUnitDestroyed.Add(function(owner,id) positions[key(owner,id)]=nil end)
Events.SerialEventUnitSetDamage.Add(function(owner,id,now,before)
    if not before or not now or now<=before then return end
    local u=lookup(owner,id)
    if u then record(now>=u:GetMaxHitPoints() and "Lost" or "Hit",u:GetPlot(),nil,now-before) end
end)
Events.SerialEventCitySetDamage.Add(function(owner,id,now,before)
    if not before or not now or now<=before or not Players[owner] then return end
    local c=Players[owner]:GetCityByID(id)
    if c and visible(c:Plot()) then record("City",c:Plot(),nil,now-before) end
end)
Events.RunCombatSim.Add(function(ap,au,ad,af,am,dp,du,dd,df,dm,cont,ax,ay,bx,by)
    if not by then return end
    local a,b=lookup(ap,au),lookup(dp,du)
    if a and b and a:GetX()==ax and a:GetY()==ay and b:GetX()==bx and b:GetY()==by then
        record("Strike",b:GetPlot(),a:GetPlot():GetPlotIndex())
    end
end)
clear=function()
    Controls.Summary:SetHide(true)
    replay,timer=1,0
end
frame=function(dt)
    if mode==3 and #previous>0 then
        timer=timer+dt
        if timer>=1.1 then
            timer=0
            replay=replay%#previous+1
            invalidate()
        end
    end
end
interval=2
draw=function()
    local list=mode==2 and current or previous
    local first,last=1,#list
    if mode==3 and last>0 then first,last=replay,replay end
    local cells={}
    for i=first,last do
        local event=list[i]
        local p=Map.GetPlotByIndex(event.index)
        if revealed(p) then
            local cell=cells[event.index] or {p=p,total=0}
            cells[event.index]=cell
            cell.kind=event.kind
            cell.total=cell.total+(event.n or 0)
            cell.lost=cell.lost or event.kind=="Lost"
            if event.from and (mode==3 or i>last-20) then
                local a=Map.GetPlotByIndex(event.from)
                if revealed(a) then arrow(a,p,event.kind~="Move") end
            end
        end
    end
    for _,cell in pairs(cells) do
        local label=cell.kind
        if cell.total>0 then
            label="[COLOR_NEGATIVE_TEXT]"..(cell.lost and "Lost " or "").."-"..cell.total.."[ENDCOLOR]"
        end
        mark(cell.p,label,10,68)
    end
    local title=modes[mode+1].."   "..#list.." observed events"
    if mode==3 and #list>0 then title="Replay   "..replay.." / "..#list.."    "..list[replay].kind end
    Controls.Summary:SetText(title)
    Controls.Summary:SetHide(false)
end
