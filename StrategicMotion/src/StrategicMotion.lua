-- Strategic Motion. All timing is in seconds of UI time.
local dots, positions, paths = {}, {}, {}
local STEP = 0.265
local clock, cursor = 0, 0
local function visible(p)
    return p and p:IsVisible(Game.GetActiveTeam(), false)
end

local function point(p)
    local x,y,z = GridToWorld(p:GetX(),p:GetY())
    return {x,y,z}
end

local function spark(a,b,delay,duration,fire,dx,dy)
    cursor = cursor % 96 + 1
    local s = dots[cursor]
    if not s then
        s = {}
        ContextPtr:BuildInstanceForControl("Spark",s,Controls.Pool)
        dots[cursor] = s
    end
    s.Anchor:SetHide(true)
    s.Gold:SetHide(fire)
    s.Fire:SetHide(not fire)
    s.start, s.duration = clock+delay, duration
    s.a,s.b,s.dx,s.dy = a,b,dx or 0,dy or 0
end


local function playStep(path)
    local step = table.remove(path,1)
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

local function update(dt)
    clock = clock + dt
    advancePaths()
    for _,s in ipairs(dots) do
        if s.start then
            local t = (clock-s.start)/s.duration
            if t >= 1 then
                s.Anchor:SetHide(true)
                s.start = nil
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
    positions,paths = {},{}
    for _,s in ipairs(dots) do
        s.start = nil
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
