-- Annotate explored terrain with objectives, rally points, city sites and routes.
modes={"Plan","View plans","Objective","Rally","City site","Attack","Defend","Road","Erase"}
tips={"View plans. Click again to choose a tool. Right-click to close.",
      "Review saved annotations. Click again to edit.",
      "Optional label. Hover an explored hex and tap Ctrl to mark an objective.",
      "Tap Ctrl over a rally point.","Tap Ctrl over a future city site.",
      "Tap Ctrl at the start, then each destination. End finishes the line.",
      "Link defensive positions with Ctrl. End finishes the line.",
      "Trace a proposed road with Ctrl. End finishes the line.",
      "Tap Ctrl on a marker or endpoint to remove the latest matching entry."}
local store
if Modding and Modding.OpenSaveData then
    local ok,s=pcall(Modding.OpenSaveData)
    if ok then store=s end
end
local items,undo={},{}
local loaded,origin,held,message
local function storageKey() return "StrategicPlanning.1."..active() end
local function clean(text)
    return (text or ""):gsub("[%c%[%]|;]",""):sub(1,56)
end
local function encode()
    local rows={}
    for _,v in ipairs(items) do
        rows[#rows+1]=v.mode.."|"..v.a.."|"..v.b.."|"..v.text
    end
    return table.concat(rows,";")
end
local function decode(raw)
    items={}
    for row in tostring(raw or ""):gmatch("[^;]+") do
        local k,a,b,text=row:match("^(%d+)|(%d+)|(%d+)|(.*)$")
        k,a,b=tonumber(k),tonumber(a),tonumber(b)
        if k and k>=2 and k<=7 and a<Map.GetNumPlots() and b<Map.GetNumPlots() and #items<48 then
            items[#items+1]={mode=k,a=a,b=b,text=clean(text)}
        end
    end
end
local function load()
    if loaded==active() then return end
    items,undo={},{}
    loaded=active()
    if store then
        local ok,raw=pcall(store.GetValue,storageKey())
        if ok then decode(raw) else store=nil end
    end
end
local function save()
    if store then
        local ok=pcall(store.SetValue,storageKey(),encode())
        if not ok then store=nil end
    end
    invalidate()
end
local function checkpoint()
    if #undo>=16 then table.remove(undo,1) end
    undo[#undo+1]=encode()
end
local function line() return mode>=5 and mode<=7 end
local function place(p)
    if not revealed(p) then message="Choose explored land" return end
    local index=p:GetPlotIndex()
    if mode==8 then
        for i=#items,1,-1 do
            if items[i].a==index or items[i].b==index then
                checkpoint()
                table.remove(items,i)
                save()
                message="Removed"
                return
            end
        end
        message="No marker here"
        return
    end
    if #items>=48 then message="48 marks. Erase one." return end
    if line() then
        if not origin then origin=index message="Ctrl at next point" return end
        if origin==index then origin=nil message="Line ended" return end
        local a=Map.GetPlotByIndex(origin)
        local d=Map.PlotDistance(a:GetX(),a:GetY(),p:GetX(),p:GetY())
        if math.abs(a:GetX()-p:GetX())>d or math.abs(a:GetY()-p:GetY())>d then
            message="Choose a nearer point"
            return
        end
    end
    local text=line() and "" or clean(Controls.Caption:GetText())
    checkpoint()
    items[#items+1]={mode=mode,a=origin or index,b=index,text=text}
    origin=line() and index or nil
    message=line() and "Ctrl for next point" or "Pin placed"
    save()
end
Controls.Finish:RegisterCallback(Mouse.eLClick,function()
    origin=nil message="Line ended" invalidate()
end)
Controls.Undo:RegisterCallback(Mouse.eLClick,function()
    origin=nil
    if #undo>0 then
        decode(table.remove(undo))
        message="Undone"
        save()
    else message="Nothing to undo" end
    invalidate()
end)
Events.GameplaySetActivePlayer.Add(function()
    loaded=nil
    items,undo={},{}
    Controls.Caption:SetText("")
end)
clear=function()
    Controls.Tools:SetHide(true)
    origin,message=nil,nil
    held=UIManager:GetControl()
end
frame=function()
    load()
    local down=UIManager:GetControl()
    if mode>=2 and down and not held and not UIManager:GetShift() and not UIManager:GetAlt() then
        place(over())
        invalidate()
    end
    held=down
end
interval=1
draw=function()
    Controls.Tools:SetHide(false)
    Controls.Field:SetHide(mode<2 or mode>4)
    Controls.Finish:SetHide(not line())
    local action=mode==1 and "Click View plans for tools" or "Hover a hex and tap Ctrl"
    Controls.Hint:SetText((message or action).."   "..#items.."/48"..(store and "" or " local"))
    local labels={}
    for _,v in ipairs(items) do
        local a,b=Map.GetPlotByIndex(v.a),Map.GetPlotByIndex(v.b)
        if revealed(a) and revealed(b) then
            if v.a~=v.b then arrow(a,b,v.mode==5) end
            local label=v.text~="" and v.text or modes[v.mode+1]
            labels[v.b]={p=b,text=label}
        end
    end
    for _,v in pairs(labels) do
        mark(v.p,v.text,-4,math.min(148,math.max(52,#v.text*9+12)))
    end
    if origin then mark(Map.GetPlotByIndex(origin),"Start",18,50) end
end
