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
