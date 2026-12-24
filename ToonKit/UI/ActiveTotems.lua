local addonName, ns = ...
-- Forever FrameXML. The Shaman display order differs from the API slot order.
-- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_FrameXMLBase/Constants.lua#L207-L224
-- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UnitFrame/Mainline/TotemFrame.lua
-- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/TotemDocumentation.lua#L43-L92
-- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/LuaDurationObjectAPIDocumentation.lua#L248-L261
-- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/FrameAPICooldownDocumentation.lua#L269-L303
local A={offset=0}
ns.ActiveTotems=A
local elements={
    {EARTH_TOTEM_SLOT or 2,"Earth",.95,.74,.38},
    {FIRE_TOTEM_SLOT or 1,"Fire",1,.50,.32},
    {WATER_TOTEM_SLOT or 3,"Water",.38,.80,1},
    {AIR_TOTEM_SLOT or 4,"Air",.65,.94,.82},
}
local ranks={}
for _,spell in pairs(ns.TotemPlans.spells) do
    for i=4,#spell do ranks[spell[i]]=spell end
end
local active,hud,ticker={}
local height,gap=32,3

local function positive(value)
    value=ns.Safe(value)
    if type(value)=="number" and value>0 and value<math.huge then return value end
end
local function name(value)
    value=ns.Safe(value)
    if type(value)=="string" and value~="" then return value end
end
function A.Matches(id)
    id=positive(id)
    if not id then return false end
    local rank=ranks[id]
    for _,item in pairs(active) do
        if item.id==id or rank and ranks[item.id]==rank then return true end
        -- Some slots report the summon instead of the cast. Only accept an
        -- exact localized name when it cannot contradict a known family.
        if item.name and (not rank or item.element==rank[1] and not ranks[item.id]) then
            local localized=name(ns.API.Call("C_Spell","GetSpellName",id))
            if not localized then
                local info=ns.Safe((ns.API.Call("C_Spell","GetSpellInfo",id)))
                if type(info)=="table" then localized=name(info.name) end
            end
            if localized==item.name then return true end
        end
    end
    return false
end

local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,value=pcall(fn,...)
    if ok then return ns.Safe(value),issecretvalue and issecretvalue(value) end
end
local function remaining(item)
    -- Never reconstruct a restricted countdown. The native sweep can run
    -- independently even when the numeric label is unavailable.
    local left,secret=read(GetTotemTimeLeft,item.slot)
    if not secret and left==nil and item.timer then
        left,secret=read(item.timer.GetRemainingDuration,item.timer)
    end
    if not secret and left==nil and item.start and item.duration and item.rate==1 then
        local now=read(GetTime)
        if type(now)=="number" then left=item.start+item.duration-now end
    end
    if type(left)=="number" and left<math.huge then return left end
end
local function inspect(element)
    if type(GetTotemInfo)~="function" then return end
    local slot=element[1]
    local ok,have,rawName,start,duration,icon,rate,id=pcall(GetTotemInfo,slot)
    if not ok or ns.Safe(have)~=true then return end
    duration=ns.Safe(duration)
    if type(duration)=="number" and duration<=0 then return end
    id,icon,rawName=positive(id),positive(icon),name(rawName)
    if not (id or icon or rawName) then return end
    if not icon and id then icon=positive(ns.API.Call("C_Spell","GetSpellTexture",id)) end
    if not (issecretvalue and issecretvalue(rate)) and rate==nil then rate=1 end
    local item={slot=slot,element=element[2],id=id,name=rawName,icon=icon,
        start=positive(start),duration=positive(duration),rate=positive(rate)}
    local timer=read(GetTotemDuration,slot)
    if type(timer)=="table" or type(timer)=="userdata" then item.timer=timer end
    return item
end

local function create(parent)
    local f=CreateFrame("Frame",nil,parent)
    f:Hide();f:SetSize(222,height);f:SetPoint("TOP",parent,"BOTTOM",0,-gap)
    f:EnableMouse(false)
    local bg=f:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints();bg:SetColorTexture(.035,.026,.018,.82)
    f.cells={}
    for i,e in ipairs(elements) do
        local b=CreateFrame("Frame",nil,f)
        b:SetSize(54,height);b:SetPoint("LEFT",2+(i-1)*55,0);b:EnableMouse(false)
        b.art=b:CreateTexture(nil,"ARTWORK")
        b.art:SetSize(21,21);b.art:SetPoint("LEFT",1,0);b.art:SetTexCoord(.075,.925,.075,.925)
        b.cooldown=CreateFrame("Cooldown",nil,b,"CooldownFrameTemplate")
        b.cooldown:SetAllPoints(b.art);b.cooldown:EnableMouse(false)
        b.cooldown:SetDrawEdge(false);b.cooldown:SetReverse(true);b.cooldown:SetHideCountdownNumbers(true)
        b.label=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        b.label:SetPoint("CENTER",11,7);b.label:SetText(e[2]);b.label:SetTextColor(e[3],e[4],e[5])
        b.time=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        b.time:SetPoint("CENTER",11,-6)
        f.cells[e[1]]=b
    end
    A.frame=f
    return f
end
local function paint(b,item)
    local cd=b.cooldown
    cd:Clear();cd:Hide()
    if b.SetMouseMotionEnabled then
        if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(b) then GameTooltip:Hide() end
        b:SetMouseMotionEnabled(item~=nil)
        if item then
            local spell=ranks[item.id]
            ns.UI.Tooltip(b,item.name or spell and spell[2] or item.element.." totem",
                {"Active in the "..item.element.." slot", "The timer turns orange in the last five seconds."})
        end
    end
    b.art:SetShown(item~=nil);b:SetAlpha(item and 1 or .45)
    if not item then b.time:SetText("-");b.time:SetTextColor(1,1,1);return end
    b.art:SetTexture(item.icon or 134400)
    if item.timer and cd.SetCooldownFromDurationObject then
        cd:SetCooldownFromDurationObject(item.timer,true)
    elseif item.start and item.duration and item.rate then
        cd:SetCooldown(item.start,item.duration,item.rate)
    else return end
    cd:Show()
end
local function visibility(shown)
    if A.frame then A.frame:SetShown(shown) end
    local offset=shown and height+gap or 0
    if A.offset~=offset then
        A.offset=offset
        local panel=ns.TotemGuide.frame
        if ns.TotemHUD.live and panel and ns.TotemBadges then ns.TotemBadges.Draw(panel) end
    end
    if not shown and ticker then ticker:Cancel();ticker=nil end
end
local function notify()
    if ns.TotemCast and ns.TotemCast.UpdateActive then ns.TotemCast.UpdateActive() end
end
local function tick(refreshing)
    if not hud then return end
    local expired=false
    for slot,item in pairs(active) do
        local left=remaining(item)
        local b=A.frame.cells[slot]
        if left and left<=0 then
            active[slot]=nil;paint(b,nil);expired=true
        else
            b.time:SetText(not left and "?" or left>999 and math.ceil(left/60).."m" or math.ceil(left).."s")
            local urgent=left and left<=5
            b.time:SetTextColor(1,urgent and .57 or 1,urgent and .26 or 1)
        end
    end
    visibility(next(active)~=nil)
    if expired and not refreshing then notify() end
end
local function refresh()
    if not hud then return end
    local prior=next(active)~=nil
    for _,e in ipairs(elements) do active[e[1]]=inspect(e) end
    if next(active) then
        local f=A.frame or create(hud)
        for slot,b in pairs(f.cells) do paint(b,active[slot]) end
        tick(true)
        if next(active) and not ticker and C_Timer.NewTicker then
            ticker=C_Timer.NewTicker(.5,function() ns.Invoke("activeTotems",tick) end)
        end
    else visibility(false) end
    if prior or next(active) then notify() end
end
function A.Hide()
    hud=nil
    local prior=next(active)~=nil
    active={}
    visibility(false)
    if prior then notify() end
end
function A.Show(parent)
    if not parent or ns.State.class~="SHAMAN" or ns.TotemHUD.positioning then return A.Hide() end
    if hud==parent then return end
    hud=parent
    refresh()
end
for _,event in ipairs({"PLAYER_TOTEM_UPDATE","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED"}) do
    ns.On(event,refresh)
end
ns.On("PLAYER_LEAVING_WORLD",A.Hide)
