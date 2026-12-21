-- Each add-in gets a private UI context, marker pool and toggle.
local mode, modes, tips, interval = 0, {}, {}, .4
local draw, clear, frame, nextMode
local elapsed, dirty, open = 0, true, false
local pools = {}
local function active() return Game.GetActivePlayer() end
local function team() return Game.GetActiveTeam() end
local function visible(p) return p and p:IsVisible(team(), false) end
local function revealed(p) return p and p:IsRevealed(team(), false) end
local function detected(u,p)
    return u and visible(p) and not u:IsInvisible(team(), false) and not u:IsCargo()
end
local function invalidate() dirty=true end
local function anchor(control,p)
    control:SetWorldPosition(HexToWorld(ToHexFromGrid(Vector2(p:GetX(),p:GetY()))))
end
local function take(kind)
    local pool = pools[kind]
    if not pool then pool={used=0} pools[kind]=pool end
    pool.used=pool.used+1
    local c=pool[pool.used]
    if not c then
        c={}
        ContextPtr:BuildInstanceForControl(kind,c,Controls.Pool)
        pool[pool.used]=c
    end
    c.Anchor:SetHide(false)
    return c
end
local function mark(p,text,y,width)
    local c=take("Mark")
    anchor(c.Anchor,p)
    c.Plate:SetOffsetVal(0,y or 0)
    c.Plate:SetSizeVal(width or 50,18)
    c.Text:SetText(text)
    return c
end
local function hideAll()
    for _,pool in pairs(pools) do
        for i=1,pool.used do pool[i].Anchor:SetHide(true) end
        pool.used=0
    end
    if clear then clear() end
end
local function over()
    local x,y=UI.GetMouseOverHex()
    if x and y and x>=0 and y>=0 then return Map.GetPlot(x,y) end
end

-- Breadth-first rings follow the game map's actual neighbors, including wraps.
local function nearby(center,radius)
    if not center then return {} end
    local list={center}
    local seen={[center:GetPlotIndex()]=true}
    local first=1
    for ring=1,radius do
        local last=#list
        for i=first,last do
            local p=list[i]
            for direction=0,5 do
                local q=Map.PlotDirection(p:GetX(),p:GetY(),direction)
                if q and not seen[q:GetPlotIndex()] then
                    list[#list+1]=q
                    seen[q:GetPlotIndex()]=true
                end
            end
        end
        first=last+1
    end
    return list
end

-- Sample a dotted line and two wings in world space, leaving room for labels.
local function arrow(a,b,red)
    local x,y=a:GetX(),a:GetY()
    local u,v=b:GetX(),b:GetY()
    local d=Map.PlotDistance(x,y,u,v)
    if d<1 or math.abs(x-u)>d or math.abs(y-v)>d then return end
    local ax,ay,az=GridToWorld(x,y)
    local bx,by,bz=GridToWorld(u,v)
    local dx,dy=bx-ax,by-ay
    local function dot(t,side)
        local c=take("Trail")
        c.Blue:SetHide(red)
        c.Red:SetHide(not red)
        c.Anchor:SetWorldPositionVal(ax+dx*t-dy*side,ay+dy*t+dx*side,az+(bz-az)*t)
    end
    local n=math.min(18,5*d)
    local tip=1-.24/d
    for i=1,n do dot(.18/d+(tip-.18/d)*i/n,0) end
    for _,s in ipairs({-1,1}) do
        dot(tip-.08/d,s*.07/d)
        dot(tip-.16/d,s*.14/d)
    end
end
