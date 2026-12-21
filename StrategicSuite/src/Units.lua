-- Health, movement, fortification and veteran indicators for your units.
mode=1
modes={"Units","Units","Ready"}
tips={"Show your unit badges.","Health and movement. ^ = level, F = fortified. Click for units with moves.","Units with movement left. Click to hide."}
interval=.25
Events.SerialEventUnitInfoDirty.Add(invalidate)
draw=function(player)
    local selected=UI.GetHeadSelectedUnit()
    local stacks={}
    for u in player:Units() do
        local p=u:GetPlot()
        if visible(p) and not u:IsCargo() and (mode==1 or u:MovesLeft()>0) then
            local key=p:GetPlotIndex()
            local order=stacks[key] or 0
            stacks[key]=order+1
            if order<2 then
                local c=take("Badge")
                anchor(c.Anchor,p)
                c.BadgeBody:SetOffsetVal(0,order==0 and 25 or -25)
                local hp=u:GetCurrHitPoints()/math.max(1,u:GetMaxHitPoints())
                local bar=hp<=.30 and c.Critical or (hp<=.65 and c.Hurt or c.Healthy)
                for _,b in ipairs({c.Healthy,c.Hurt,c.Critical}) do b:SetHide(b~=bar) end
                bar:SetSizeVal(math.max(1,math.floor(38*hp+.5)),3)
                local left=math.max(0,u:MovesLeft())
                c.BadgeBody:SetAlpha(left==0 and .52 or 1)
                local scale=math.max(GameDefines.MOVE_DENOMINATOR,u:MaxMoves()/6,left/6)
                for i=1,6 do
                    local pip=c["Pip"..i]
                    local amount=left/scale-i+1
                    pip:SetHide(amount<=0)
                    if amount>0 then pip:SetSizeVal(math.min(5,math.ceil(amount*5)),2) end
                end
                local rank=math.min(3,math.max(0,u:GetLevel()-1))
                local veteran=string.rep("^",rank)
                c.Rank:SetText(u:GetFortifyTurns()>0 and ("F "..veteran) or veteran)
            end
        end
    end
    if selected and selected:GetOwner()==active() and visible(selected:GetPlot()) then
        local n=stacks[selected:GetPlot():GetPlotIndex()]
        if n and n>2 then mark(selected:GetPlot(),"Stack "..n,43,68) end
    end
end
