-- Inspect ranged targets, estimated enemy reach, and local terrain defense.
modes={"Intel","Targets","Danger ~","Defense"}
tips={"Inspect targets, nearby threats or terrain defense.",
      "Select a ranged unit. FIRE marks visible hostile targets passing the game's strike check.",
      "Estimated reach near the cursor from visible enemies at war. ! = adjacent, R = range, C = city.",
      "Local plot defense near the cursor. Right-click any tab to switch it off."}
interval=.25
local function hostile(teamID)
    return teamID>=0 and Teams[team()]:IsAtWar(teamID)
end
local function foes(p,visit)
    local city=p:GetPlotCity()
    if city and hostile(city:GetTeam()) then visit(city,true) end
    for i=0,p:GetNumUnits()-1 do
        local u=p:GetUnit(i)
        if detected(u,p) and hostile(u:GetTeam()) then visit(u,false) end
    end
end
local function targets()
    local u=UI.GetHeadSelectedUnit()
    if not u or u:GetOwner()~=active() or not u:IsRanged() or u:IsEmbarked() or u:MovesLeft()<=0 then return end
    for _,p in ipairs(nearby(u:GetPlot(),math.min(10,u:Range()))) do
        if visible(p) then
            local enemy=false
            foes(p,function() enemy=true end)
            if enemy and u:CanRangeStrikeAt(p:GetX(),p:GetY(),true,true) then
                mark(p,"[COLOR_POSITIVE_TEXT]FIRE[ENDCOLOR]",-28,42)
            end
        end
    end
end
local function danger(center)
    local area={}
    for _,p in ipairs(nearby(center,3)) do
        if visible(p) then area[p:GetPlotIndex()]={p=p} end
    end
    -- Bound both the search and display. No hidden origins or AI order inspection.
    for _,p in ipairs(nearby(center,7)) do
        if visible(p) then
            foes(p,function(obj,city)
                if not city and (obj:IsEmbarked() or not (obj:IsCombatUnit() or obj:IsRanged())) then return end
                local ranged=city or obj:IsRanged()
                local radius=city and 2 or (ranged and math.min(obj:Range(),4) or 1)
                local kind=city and "city" or (ranged and "shot" or "adj")
                for _,cell in pairs(area) do
                    local d=Map.PlotDistance(p:GetX(),p:GetY(),cell.p:GetX(),cell.p:GetY())
                    if d>0 and d<=radius then cell[kind]=true end
                end
            end)
        end
    end
    for _,cell in pairs(area) do
        local t=(cell.adj and "!" or "")..(cell.shot and "R" or "")..(cell.city and "C" or "")
        if t~="" then mark(cell.p,"[COLOR_NEGATIVE_TEXT]"..t.."[ENDCOLOR]",-12,32) end
    end
end
draw=function()
    if mode==1 then return targets() end
    local center=over()
    if not visible(center) then return end
    if mode==2 then return danger(center) end
    for _,p in ipairs(nearby(center,2)) do
        if visible(p) then
            local bonus=p:DefenseModifier(team(),false,false)
            mark(p,string.format("%+d%%",bonus),-12,46)
        end
    end
end
