-- Strategic Motion. All timing is in seconds of UI time.
local dots, positions, paths = {}, {}, {}
local hits = {}
local stats = {moves=0,contacts=0,damage=0}
local showing,nextRefresh = false,0
local STEP = 0.265
local clock, cursor = 0, 0
local function visible(p)
    return p and p:IsVisible(Game.GetActiveTeam(), false)
end

local function point(p)
    local x,y,z = GridToWorld(p:GetX(),p:GetY())
    return {x,y,z}
end

local function spark(a,b,delay,duration,fire,dx,dy,guard)
    cursor = cursor % 96 + 1
    local s = dots[cursor]
    if not s then
        s = {}
        ContextPtr:BuildInstanceForControl("Spark",s,Controls.Pool)
        dots[cursor] = s
    end
    s.guard = guard
    s.Anchor:SetHide(true)
    s.Gold:SetHide(fire)
    s.Fire:SetHide(not fire)
    s.start, s.duration = clock+delay, duration
    s.a,s.b,s.dx,s.dy = a,b,dx or 0,dy or 0
end

local function playStep(path)
    local step = table.remove(path,1)
    stats.moves = stats.moves+1
    local start,finish = point(step[1]), point(step[2])
    for i=0,4 do
        spark(start,finish,i*0.021,0.18,false)
    end
    path.untilTime = clock + STEP
end

local function advancePaths()
    for id,path in pairs(paths) do
        if clock >= path.untilTime then
            if #path == 0 or clock - path.untilTime > 0.5 then
                paths[id] = nil
            else
                playStep(path)
            end
        end
    end
end

-- Hold Ctrl+Shift to verify the add-in and anchor placement without enabling logs.
-- Counters describe accepted effects only. No off-map orders or enemy IDs.
local function inspect()
    local show = UIManager:GetControl() and UIManager:GetShift() and InStrategicView()
    if not show then
        if showing then
            Controls.Status:SetHide(true)
            Controls.Pin:SetHide(true)
            showing = false
        end
        return
    end
    if showing and clock<nextRefresh then return end
    showing,nextRefresh = true,clock+.12
    Controls.Status:SetText(string.format("Strategic Motion v2    Steps %d    Contacts %d    Damage %d",
        stats.moves,stats.contacts,stats.damage))
    Controls.Status:SetHide(false)
    local unit = UI.GetHeadSelectedUnit()
    if not unit or unit:GetOwner()~=Game.GetActivePlayer() or not visible(unit:GetPlot()) then
        Controls.Pin:SetHide(true)
        return
    end
    local hex = ToHexFromGrid(Vector2(unit:GetX(),unit:GetY()))
    Controls.Pin:SetWorldPosition(HexToWorld(hex))
    Controls.Readout:SetText(string.format("%d/%d HP   %.1f MP",
        unit:GetCurrHitPoints(),unit:GetMaxHitPoints(),unit:MovesLeft()/GameDefines.MOVE_DENOMINATOR))
    Controls.Pin:SetHide(false)
end

local function update(dt)
    clock = clock + dt
    inspect()
    advancePaths()
    for key,hit in pairs(hits) do
        if clock-hit.time>0.42 then hits[key]=nil end
    end
    for _,s in ipairs(dots) do
        if s.start then
            local t = (clock-s.start)/s.duration
            if t >= 1 or (s.guard and not s.guard()) then
                s.Anchor:SetHide(true)
                s.start,s.guard = nil,nil
            elseif t >= 0 then
                local a,b = s.a,s.b
                local f = 1-t
                s.Anchor:SetWorldPositionVal(a[1]*f+b[1]*t,a[2]*f+b[2]*t,a[3]*f+b[3]*t)
                s.Edge:SetOffsetVal(s.dx*(1-f*f),s.dy*(1-f*f))
                s.Edge:SetAlpha(math.min(1,2*f))
                s.Anchor:SetHide(false)
            end
        end
    end
end
ContextPtr:SetUpdate(update)

local function reset()
    positions,paths,hits = {},{},{}
    stats = {moves=0,contacts=0,damage=0}
    showing = false
    Controls.Status:SetHide(true)
    Controls.Pin:SetHide(true)
    for _,s in ipairs(dots) do
        s.start,s.guard = nil,nil
        s.Anchor:SetHide(true)
    end
    local player = Players[Game.GetActivePlayer()]
    if player then
        for unit in player:Units() do positions[unit:GetID()] = unit:GetPlot() end
    end
end
Events.StrategicViewStateChanged.Add(reset)
Events.GameplaySetActivePlayer.Add(reset)
Events.SequenceGameInitComplete.Add(reset)
reset()

local function forget(owner,id)
    if owner == Game.GetActivePlayer() then
        positions[id], paths[id] = nil,nil
    end
end
Events.SerialEventUnitDestroyed.Add(forget)

GameEvents.UnitSetXY.Add(function(owner,id,x,y)
    if owner ~= Game.GetActivePlayer() then return end
    if not x or not y or x<0 or y<0 then return forget(owner,id) end
    local old,new = positions[id],Map.GetPlot(x,y)
    positions[id] = new
    if not InStrategicView() or not visible(old) or not visible(new) then
        paths[id] = nil
        return
    end
    local ox,oy = old:GetX(),old:GetY()
    if ox==x and oy==y then return end
    if math.abs(ox-x)>1 or math.abs(oy-y)>1 or Map.PlotDistance(ox,oy,x,y)~=1 then
        paths[id] = nil
        return
    end

    local path = paths[id]
    if not path then
        path = {}
        paths[id] = path
    end
    -- Keep the live step and at most three recent edges. Never join a gap.
    if #path>=3 then table.remove(path,1) end
    path[#path+1] = {old,new}
    if not path.untilTime then playStep(path) end
end)

-- Keep only an observed location and identity. Resolve again during playback
-- so a disappearing enemy never leaves a directional marker behind.
local function observe(owner,id,city,x,y)
    if not owner or owner<0 or not id or id<0 then return end
    local player = Players[owner]
    if not player then return end
    local function lookup()
        if city then return player:GetCityByID(id) end
        return player:GetUnitByID(id)
    end
    local obj = lookup()
    if not obj then return end
    local u,v = obj:GetX(),obj:GetY()
    if u<0 or v<0 or (x and (x~=u or y~=v)) then return end
    local plot = Map.GetPlot(u,v)
    local function check()
        if not visible(plot) then return false end
        if owner==Game.GetActivePlayer() then return true end
        local current = lookup()
        return current and current:GetX()==u and current:GetY()==v
            and (city or not current:IsInvisible(Game.GetActiveTeam(),false))
    end
    -- Share one detection query across the particles of this effect per frame.
    local checked,result
    local function known()
        if checked~=clock then checked,result=clock,check() end
        return result
    end
    if known() then
        return {plot=plot, known=known, key=(city and "c" or "u")..owner.."/"..id}
    end
end

local function strike(source,target)
    if not source or not source.known() then return 0 end
    local a,b = source.plot,target.plot
    local x,y,u,v = a:GetX(),a:GetY(),b:GetX(),b:GetY()
    local d = Map.PlotDistance(x,y,u,v)
    if d<1 or d>3 or math.abs(x-u)>d or math.abs(y-v)>d then return 0 end
    local function seen() return source.known() and target.known() end
    local start,finish = point(a),point(b)
    if d==1 then
        -- Short contact stroke starting near the edge of the target hex.
        for i=1,3 do start[i]=0.42*start[i]+0.58*finish[i] end
        for i=0,2 do spark(start,finish,i*.018,.105,true,0,0,seen) end
        return .105
    end
    for i=0,4 do spark(start,finish,i*.023,.21,true,0,0,seen) end
    return .21
end

local function impact(target,delay)
    local p = point(target.plot)
    for i=1,10 do
        local angle = i*math.pi/5
        local radius = 14+(i%2)*10
        spark(p,p,delay,.34,i%2==0,radius*math.cos(angle),radius*math.sin(angle),target.known)
    end
end

-- Pair combat and damage reports for the same victim and final damage.
-- Two different final totals on one tile still get separate bursts.
local function hit(target,total,source)
    local last = hits[target.key]
    if last and total and total==last.total and clock-last.time<=.42 then return end
    local delay = strike(source,target)
    if last then delay = math.max(delay,math.min(.32,last.at+.105-clock)) end
    hits[target.key] = {total=total,time=clock,at=clock+delay}
    impact(target,delay)
end

Events.RunCombatSim.Add(function(ap,au,ad,af,am,dp,du,dd,df,dm,cont,ax,ay,bx,by)
    if not InStrategicView() or not bx or not by or bx<0 or by<0 then return end
    local target = observe(dp,du,false,bx,by)
    if not target then return end
    local source = ax and ay and observe(ap,au,false,ax,ay)
    if source then stats.contacts = stats.contacts+1 end
    hit(target,df,source)
end)

local function damage(owner,id,amount,previous,city)
    if not InStrategicView() or not amount or not previous or amount<=previous then return end
    local target = observe(owner,id,city)
    if target then
        stats.damage = stats.damage+1
        hit(target,amount,nil)
    end
end
Events.SerialEventUnitSetDamage.Add(function(a,b,c,d) damage(a,b,c,d,false) end)
Events.SerialEventCitySetDamage.Add(function(a,b,c,d) damage(a,b,c,d,true) end)
print("Strategic Motion v2 loaded")
