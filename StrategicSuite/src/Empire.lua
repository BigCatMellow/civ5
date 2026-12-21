-- City growth and production timers, connection warnings and pillaged tiles.
modes={"Empire","Cities","Repairs","Links"}
tips={"Inspect your cities and infrastructure.",
      "G = turns to growth, P = turns to production. FOOD = shrinking, IDLE = choose production.",
      "Visible pillaged improvements and routes in your territory. The map scan refreshes in batches.",
      "Capital connections, isolation and blockades. Right-click to hide."}
interval=.4
local cursor,damaged=0,{}
local function broken(p)
    if not visible(p) or p:GetOwner()~=active() then return end
    local a,b=p:IsRoutePillaged(),p:IsImprovementPillaged()
    if a or b then return a and (b and "BOTH" or "ROAD") or "FIX" end
end
local function examine(p)
    if p then damaged[p:GetPlotIndex()]=broken(p) end
end
local function scan()
    local total=Map.GetNumPlots()
    for i=1,math.min(total,512) do
        examine(Map.GetPlotByIndex(cursor))
        cursor=(cursor+1)%total
    end
end
local wait=0
frame=function(dt)
    if mode~=2 then return end
    wait=wait-dt
    if wait<=0 then scan() wait=.12 end
end
clear=function() damaged={} cursor=0 wait=0 end
local function cityLabel(player,c)
    local blocked=c:IsBlockaded()
    local linked=c:IsCapital() or player:IsCapitalConnectedToCity(c)
    if mode==3 then
        if blocked then return "[COLOR_NEGATIVE_TEXT]BLOCKADE[ENDCOLOR]" end
        if c:IsCapital() then return "CAPITAL" end
        return linked and "LINKED" or "[COLOR_NEGATIVE_TEXT]ISOLATED[ENDCOLOR]"
    end
    local food=c:FoodDifferenceTimes100()
    local g="G --"
    if not c:IsFoodProduction() then
        if food<0 then g="[COLOR_NEGATIVE_TEXT]FOOD[ENDCOLOR]"
        elseif food>0 then g="G "..c:GetFoodTurnsLeft() end
    end
    local prod="IDLE"
    if c:IsProductionProcess() then prod="PROCESS"
    elseif c:IsProduction() then
        prod=c:GetCurrentProductionDifferenceTimes100(false,false)>0 and ("P "..c:GetProductionTurnsLeft()) or "P --"
    end
    return g.."  "..prod..((blocked or not linked) and " !" or "")
end
draw=function(player)
    for c in player:Cities() do
        if mode==2 then
            for i=0,c:GetNumCityPlots()-1 do examine(c:GetCityIndexPlot(i)) end
        else
            mark(c:Plot(),cityLabel(player,c),45,112)
        end
    end
    if mode==2 then
        for index in pairs(damaged) do
            local p=Map.GetPlotByIndex(index)
            local text=broken(p)
            if text then mark(p,"[COLOR_NEGATIVE_TEXT]"..text.."[ENDCOLOR]",0,48)
            else damaged[index]=nil end
        end
    end
end
