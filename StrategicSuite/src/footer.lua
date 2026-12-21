local function chrome()
    Controls.Toggle:SetHide(not open)
    Controls.Title:SetText(modes[mode+1])
    Controls.Line:SetHide(mode==0)
    Controls.Toggle:SetToolTipString(tips[mode+1])
end
local function cycle()
    if not open then return end
    mode=nextMode and nextMode() or ((mode+1)%#modes)
    hideAll()
    chrome()
    invalidate()
end
Controls.Toggle:RegisterCallback(Mouse.eLClick,cycle)
Controls.Toggle:RegisterCallback(Mouse.eRClick,function()
    mode=0
    hideAll()
    chrome()
    invalidate()
end)
local function close()
    open=false
    hideAll()
    chrome()
    invalidate()
end
Events.StrategicViewStateChanged.Add(close)
Events.GameplaySetActivePlayer.Add(close)
Events.ActivePlayerTurnStart.Add(invalidate)
ContextPtr:SetUpdate(function(dt)
    local player=Players[active()]
    local show=player and InStrategicView() and not UI.IsCityScreenUp()
    if not show then
        if open then close() end
        return
    end
    if not open then open=true chrome() invalidate() end
    if mode==0 then return end
    if frame then frame(dt) end
    elapsed=elapsed+dt
    if dirty or elapsed>=interval then
        dirty,elapsed=false,0
        for _,pool in pairs(pools) do pool.used=0 end
        draw(player)
        for _,pool in pairs(pools) do
            for i=pool.used+1,#pool do pool[i].Anchor:SetHide(true) end
        end
    end
end)
chrome()
