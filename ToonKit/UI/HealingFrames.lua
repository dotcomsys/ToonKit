local addonName, ns = ...
-- Current learned spells only. Rank-one identities supply localized names.
-- A priest's main heal progresses from Lesser Heal to Heal to Greater Heal.
local choices={
    PRIEST={{2060,2054,2050},{2061}},
    PALADIN={{635},{19750}},
    DRUID={{5185},{8936}},
    SHAMAN={{331},{8004}},
}
local H={};ns.HealingFrames=H
local talentRevision
local function enabled()
    return ns.db and ns.db.settings.healingFrames==true
end
local function healer()
    local t=ns.Talents
    local index=t.available and t.nativeDefinitions and tonumber(t.specKey)
    local tree=index and t.GearTree(index)
    if tree and tree[2]=="healer" then return choices[ns.State.class] end
end
local function spellName(id)
    local info=ns.Safe((ns.API.Call("C_Spell","GetSpellInfo",id)))
    local name=type(info)=="table" and ns.Safe(info.name) or ns.Safe((ns.API.Call("C_Spell","GetSpellName",id)))
    if type(name)=="string" and name~="" then return name end
end
local function learned(list)
    local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    local count=ns.Safe((ns.API.Call("C_SpellBook","GetNumSpellBookSkillLines")))
    if not bank or type(count)~="number" or count<1 or count>64 then return end
    local names,found={},{}
    for _,group in ipairs(list) do for _,base in ipairs(group) do
        local name=spellName(base)
        if name then names[name]=base end
    end end
    for line=1,count do
        local info=ns.Safe((ns.API.Call("C_SpellBook","GetSpellBookSkillLineInfo",line)))
        if type(info)~="table" then return end
        local offset,size=ns.Safe(info.itemIndexOffset),ns.Safe(info.numSpellBookItems)
        if type(offset)~="number" or offset<0 or offset>65535 or type(size)~="number" or size<0 or size>2048 then return end
        if ns.Safe(info.isGuild)==false then for slot=offset+1,offset+size do
            local item=ns.Safe((ns.API.Call("C_SpellBook","GetSpellBookItemInfo",slot,bank)))
            local id=type(item)=="table" and ns.Safe(item.spellID)
            if type(id)=="number" and id>0 then
                local name,sub=ns.API.Call("C_SpellBook","GetSpellBookItemName",slot,bank)
                name,sub=ns.Safe(name),ns.Safe(sub)
                if type(name)~="string" or name=="" then name=spellName(id) end
                local base=names[name]
                if base and ns.Safe((ns.API.Call("C_SpellBook","IsSpellKnown",id,bank)))==true then
                    if type(sub)~="string" or sub=="" then sub=ns.Safe((ns.API.Call("C_Spell","GetSpellSubtext",id))) end
                    local rank=type(sub)=="string" and tonumber(sub:match("(%d+)%D*$")) or id==base and 1 or 0
                    local prior=found[base]
                    if not prior or rank>prior.rank then
                        local suffix=rank>0 and "Rank "..rank or "Rank unavailable"
                        found[base]={id=id,rank=rank,label=name.." ("..suffix..")"}
                    elseif rank==prior.rank and id~=prior.id then
                        prior.ambiguous=true
                    end
                end
            end
        end end
    end
    local actions={}
    for index,group in ipairs(list) do for _,base in ipairs(group) do
        local entry=found[base]
        if entry and not entry.ambiguous then actions[index]=entry;break end
    end end
    return actions
end

-- Only cosmetic updates run in combat. Never compare, print or calculate
-- with protected health or player names.
local function paint(row)
    local unit=row.token
    local name=ns.Safe((UnitName(unit)))
    row.title:SetText(type(name)=="string" and name or unit)
    local value,maximum=ns.Safe(UnitHealth(unit)),ns.Safe(UnitHealthMax(unit))
    local percent,label
    if UnitIsConnected and ns.Safe(UnitIsConnected(unit))==false then label="Offline"
    elseif UnitIsDeadOrGhost and ns.Safe(UnitIsDeadOrGhost(unit))==true then label="Dead"
    elseif type(value)=="number" and type(maximum)=="number" and maximum>0 and value>=0 and value<=maximum then
        percent=value/maximum
        label=math.ceil(percent*100).."%"
    else label="?" end
    row.amount:SetText(label)
    if label=="?" and type(UnitHealthPercent)=="function" and CurveConstants and CurveConstants.ZeroToOne then
        -- Let the native bar display protected health without exposing a number.
        row.health:SetValue(UnitHealthPercent(unit,false,CurveConstants.ZeroToOne))
    else row.health:SetValue(percent or 0) end
    if not percent then row.health:SetStatusBarColor(.45,.58,.67)
    elseif percent<=.35 then row.health:SetStatusBarColor(.91,.29,.21)
    elseif percent<=.65 then row.health:SetStatusBarColor(.93,.65,.2)
    else row.health:SetStatusBarColor(.16,.76,.54) end
end
local function backdrop(frame)
    local bg=frame:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints();bg:SetColorTexture(.05,.04,.03,.92)
end
local function unitRow(panel,token,index,width,rows)
    -- SecureUnitButtonTemplate can dispatch global click bindings on newer
    -- clients. Keep these private actions explicit on those clients.
    local template=C_ClickBindings and "SecureActionButtonTemplate" or "SecureUnitButtonTemplate"
    local b=CreateFrame("Button",nil,panel,template)
    b:Hide();b.token=token
    b:SetPoint("TOPLEFT",math.floor(index/rows)*(width+3),-(index%rows)*34)
    b:SetSize(width,32);backdrop(b)
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetAttribute("useOnKeyDown",false)
    b:SetAttribute("unit",token)
    b.title=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b.title:SetPoint("TOPLEFT",5,-5);b.title:SetWidth(width-57);b.title:SetJustifyH("LEFT");b.title:SetWordWrap(false)
    b.amount=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    b.amount:SetPoint("TOPRIGHT",-5,-5)
    b.health=CreateFrame("StatusBar",nil,b)
    b.health:SetPoint("BOTTOMLEFT",5,5);b.health:SetSize(width-10,7)
    b.health:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8");b.health:SetMinMaxValues(0,1)
    b.health:EnableMouse(false)
    local track=b:CreateTexture(nil,"BORDER")
    track:SetAllPoints(b.health);track:SetColorTexture(.19,.19,.18,.92)
    local glow=b:CreateTexture(nil,"HIGHLIGHT")
    glow:SetAllPoints();glow:SetColorTexture(1,.84,.48,.2)
    b:SetScript("OnShow",paint)
    H.rows[token]=b
end
local function finishDrag()
    local f=H.frame
    if not f or not f.moving then return end
    f:StopMovingOrSizing();f.moving=nil
    local point,_,relative,x,y=f:GetPoint()
    if point and relative and x and y then
        ns.db.settings.positions.healingFrames={point=point,relative=relative,x=x,y=y}
    end
end
local function create()
    local f=CreateFrame("Frame",nil,UIParent)
    f:Hide();f:SetSize(164,25);f:SetMovable(true);f:SetClampedToScreen(true)
    f:EnableMouse(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self)
        if not InCombatLockdown() then self:StartMoving();self.moving=true end
    end)
    f:SetScript("OnDragStop",function() ns.OutOfCombat("healingDrag",finishDrag) end)
    backdrop(f)
    local title=f:CreateFontString(nil,"OVERLAY","GameFontNormal")
    title:SetPoint("LEFT",6,0);title:SetText("Healing")
    local drag=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    drag:SetPoint("RIGHT",-6,0);drag:SetText("Drag")
    f.party=CreateFrame("Frame",nil,f);f.raid=CreateFrame("Frame",nil,f)
    for _,panel in ipairs({f.party,f.raid}) do
        panel:Hide();panel:SetPoint("TOPLEFT",f,"BOTTOMLEFT",0,-2);panel:SetSize(1,1)
    end
    H.rows={}
    unitRow(f.party,"player",0,164,5)
    for i=1,4 do unitRow(f.party,"party"..i,i,164,5) end
    -- Keep the party under the shaman totem guide on shorter screens.
    local height=UIParent:GetHeight()
    local compact=height<720 or ns.State.class=="SHAMAN" and height<825
    local rows,columns=compact and 5 or 10,compact and 8 or 4
    local width=math.min(128,math.floor((UIParent:GetWidth()-60)/columns)-3)
    for i=1,40 do unitRow(f.raid,"raid"..i,i-1,width,rows) end
    f:SetClampRectInsets(0,columns*(width+3)-164,0,-rows*34)
    H.frame=f
end

local function stop(reason)
    H.message=reason
    if not H.active then return end
    H.active=false
    local f=H.frame
    finishDrag();f:Hide()
    UnregisterStateDriver(f.party,"visibility")
    UnregisterStateDriver(f.raid,"visibility")
    for _,b in pairs(H.rows) do
        UnregisterUnitWatch(b);b:Hide()
        for i=1,2 do b:SetAttribute("type"..i,nil);b:SetAttribute("spell"..i,nil) end
    end
end
local function ready()
    return ns.API.Client().supported and type(RegisterUnitWatch)=="function" and type(UnregisterUnitWatch)=="function"
        and type(RegisterStateDriver)=="function" and type(UnregisterStateDriver)=="function"
        and (C_ClickBindings and type(SecureActionButton_OnClick)=="function"
            or not C_ClickBindings and type(SecureUnitButton_OnClick)=="function")
        and type(UnitHealth)=="function" and type(UnitHealthMax)=="function" and type(UnitName)=="function"
end
local function update()
    talentRevision=ns.Talents.revision
    if not enabled() then return stop() end
    local list=healer()
    if not list then return stop("Requires a confirmed active healing talent tree.") end
    if not ready() then return stop("Secure healing buttons are unavailable on this client.") end
    local actions=learned(list)
    if not actions or not (actions[1] or actions[2]) then return stop("No learned direct heals could be confirmed in the spellbook.") end
    if not H.frame then create() end
    local f=H.frame
    if not f.moving then
        local pos=ns.db.settings.positions.healingFrames
        f:ClearAllPoints()
        if pos then f:SetPoint(pos.point,UIParent,pos.relative,pos.x,pos.y)
        else
            local shaman=ns.State.class=="SHAMAN" and ns.db.settings.totemGuide~=false
            local y=shaman and math.min(0,UIParent:GetHeight()/2-458) or 0
            local x=shaman and ns.db.settings.totemUnits~=false and 362 or 52
            f:SetPoint("LEFT",UIParent,"LEFT",x,y)
        end
    end
    local lines={"Left click - "..(actions[1] and actions[1].label or "Unavailable"),
        "Right click - "..(actions[2] and actions[2].label or "Unavailable")}
    local message=table.concat(lines,"  /  ")
    local left,right=actions[1] and actions[1].id,actions[2] and actions[2].id
    if H.active and H.left==left and H.right==right and H.message==message then return end
    H.message,H.left,H.right=message,left,right
    ns.UI.Tooltip(f,"Healing", {lines[1],lines[2],"Drag this heading outside combat."})
    for _,b in pairs(H.rows) do
        for i=1,2 do
            local action=actions[i]
            b:SetAttribute("type"..i,action and "spell" or nil)
            b:SetAttribute("spell"..i,action and action.id or nil)
        end
        ns.UI.Tooltip(b,"Heal this player",lines)
        if not H.active then RegisterUnitWatch(b) end
    end
    if not H.active then
        -- Native visibility and unit watches follow combat roster changes.
        RegisterStateDriver(f.party,"visibility","[group:raid] hide; show")
        RegisterStateDriver(f.raid,"visibility","[group:raid] show; hide")
        H.active=true;f:Show()
    end
end
function H.Status()
    if not enabled() then return H.active and "Closing after combat." or "Healing frames are off." end
    if ns.deferred.healingFrames then return "Healing frames will update after combat." end
    return H.message or "Waiting for your current talents."
end
function H.Refresh()
    if not enabled() and not H.active then H.message=nil;return end
    ns.OutOfCombat("healingFrames",update)
end
ns.Listen("SETTINGS_CHANGED",function(key)
    if not key or key=="healingFrames" or key=="totemGuide" or key=="totemUnits" then H.Refresh() end
end)
ns.Listen("STATE_CHANGED",function(kind)
    -- Most unscoped events come from settings or unrelated journal actions.
    if kind==nil and talentRevision==ns.Talents.revision then return end
    if (enabled() or H.active) and ns.Changed(kind,"talents","identity") then H.Refresh() end
end)
ns.On("PLAYER_ENTERING_WORLD",H.Refresh)
ns.On("PLAYER_REGEN_DISABLED",function()
    if H.frame and H.frame.moving then ns.OutOfCombat("healingDrag",finishDrag) end
end)
local function refreshHealth(unit)
    unit=ns.Safe(unit)
    local row=H.active and type(unit)=="string" and H.rows[unit]
    if row and row:IsVisible() then paint(row) end
end
for _,event in ipairs({"UNIT_HEALTH","UNIT_MAXHEALTH","UNIT_CONNECTION","UNIT_NAME_UPDATE","UNIT_FLAGS"}) do
    ns.On(event,refreshHealth)
end
ns.On("GROUP_ROSTER_UPDATE",function()
    if H.active then for _,row in pairs(H.rows) do if row:IsVisible() then paint(row) end end end
end)
