local addonName, ns = ...
local T,U={},ns.UI
ns.TotemUnits=T

-- Display-only children of the totem window. The secure healing buttons
-- keep their own visibility, unit bindings and combat lifecycle.
local panel
local members={"player","party1","party2","party3","party4"}
local roles={TANK="Tank",HEALER="Healer",DAMAGER="DPS"}
local function read(fn,...)
    if type(fn)~="function" then return end
    local ok,value=pcall(fn,...)
    if ok then return ns.Safe(value) end
end
local function same(a,b)
    if read(UnitIsUnit,a,b)==true then return true end
    local guid=read(UnitGUID,a)
    return type(guid)=="string" and guid~="" and guid==read(UnitGUID,b)
end
local function memberActions()
    -- A member can need both kinds of cleansing and healing at once.
    -- All three are alternatives for Water, independent of the general pick.
    local bank=Enum and Enum.SpellBookSpellBank and ns.Safe(Enum.SpellBookSpellBank.Player)
    local function known(name,...)
        if type(bank)~="number" then return end
        for i=1,select("#",...) do
            local id=select(i,...)
            if ns.Safe((ns.API.Call("C_SpellBook","IsSpellKnown",id,bank)))==true then
                return {name=name,id=id,slot="Water"}
            end
        end
    end
    return {poison=known("Poison Cleansing Totem",8166),disease=known("Disease Cleansing Totem",8170),
        heal=known("Healing Stream Totem",10463,10462,6377,6375,5394)}
end

local function create(f,unit)
    local row=CreateFrame("Frame",nil,f)
    row.unit=unit;row:SetSize(284,26);row:EnableMouse(true)
    local bg=row:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints();bg:SetColorTexture(.075,.06,.045,.95)
    row.stripe=row:CreateTexture(nil,"ARTWORK")
    row.stripe:SetPoint("TOPLEFT");row.stripe:SetSize(3,26)
    row.bar=CreateFrame("StatusBar",nil,row)
    row.bar:SetPoint("BOTTOMLEFT",7,3);row.bar:SetMinMaxValues(0,1)
    row.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    row.bar:EnableMouse(false)
    local track=row:CreateTexture(nil,"BORDER")
    track:SetAllPoints(row.bar);track:SetColorTexture(.22,.21,.19,1)
    row.name=U.Label(row,"",7,-3,100,"GameFontHighlightSmall")
    row.hp=U.Label(row,"",0,-3,42,"GameFontHighlightSmall")
    row.need=U.Label(row,"",0,-3,80,"GameFontNormalSmall")
    row.hp:SetJustifyH("RIGHT");row.need:SetJustifyH("RIGHT")
    for _,label in ipairs({row.name,row.hp,row.need}) do
        label:SetWordWrap(false);label:SetMaxLines(1)
    end
    row.icons={}
    for i=1,4 do
        local icon=row:CreateTexture(nil,"ARTWORK")
        icon:SetSize(20,20);icon:SetTexCoord(.07,.93,.07,.93)
        row.icons[i]=icon
    end
    return row
end

local function describe(row,condition)
    local actions,need,lines={},nil,{}
    local function offer(action)
        if action and action.id and #actions<4 then
            actions[#actions+1]=action
            lines[#lines+1]=action.name..(action.reason and " - "..action.reason or "")
            if action.tip then lines[#lines+1]=action.tip end
        end
    end
    local enemy=row.enemy
    if enemy then
        need=row.unit=="target" and "Target" or row.selected and "Boss target" or "Boss"
        if condition~="Dead" then for _,entry in ipairs(row.picks) do offer(entry) end end
        if #actions==0 and condition~="Dead" then lines[1]="No learned totem recommendation for this enemy." end
    elseif condition~="Dead" and condition~="Offline" then
        local mask=row.mask
        if mask==1 or mask==3 then offer(row.picks.poison) end
        if mask==2 or mask==3 then offer(row.picks.disease) end
        if condition=="Hurt" then offer(row.picks.heal) end
        if mask==3 then need="Poison + Disease"
        elseif mask==1 then need="Poison"
        elseif mask==2 then need="Disease"
        elseif condition=="Hurt" then need="Heal"
        else need=row.role end
        if mask~=0 then
            table.insert(lines,1,need.." detected. Cleanse urgent effects directly.")
            if (mask==1 or mask==3) and not row.picks.poison then lines[#lines+1]="Poison Cleansing Totem not confirmed." end
            if (mask==2 or mask==3) and not row.picks.disease then lines[#lines+1]="Disease Cleansing Totem not confirmed." end
        end
        if condition=="Hurt" and not row.picks.heal then lines[#lines+1]="Healing Stream Totem not confirmed." end
        if #actions>1 then lines[#lines+1]="Choose one Water totem at a time." end
    end
    -- Both the optional detailed window and the HUD badges consume the
    -- exact same learned actions and readable status for each unit.
    row.actions,row.status=actions,need
    local right=279-#actions*23
    for i,icon in ipairs(row.icons) do
        local action=actions[i]
        icon:SetShown(action~=nil)
        if action then
            icon:ClearAllPoints();icon:SetPoint("LEFT",row,"LEFT",right+3+(i-1)*23,0)
            icon:SetTexture(ns.Safe((ns.API.Call("C_Spell","GetSpellTexture",action.id))) or 134400)
        end
    end
    row.need:SetText(need or "")
    if need=="Poison + Disease" and row.need:GetUnboundedStringWidth()>right-108 then row.need:SetText("Poison/Disease") end
    local width=math.min(right-96,math.ceil(row.need:GetUnboundedStringWidth())+2)
    row.need:SetWidth(width);row.need:ClearAllPoints();row.need:SetPoint("TOPLEFT",right-width,-3)
    local hpWidth=condition=="Offline" and 62 or 44
    row.hp:SetWidth(hpWidth);row.hp:ClearAllPoints();row.hp:SetPoint("TOPLEFT",right-width-hpWidth-6,-3)
    row.name:SetWidth(right-width-hpWidth-17)
    row.bar:SetSize(right-7,4)
    if not enemy and row.mask~=0 then row.need:SetTextColor(1,.82,.28)
    elseif enemy then row.need:SetTextColor(1,.63,.45)
    else row.need:SetTextColor(.6,.91,.81) end
    U.Tooltip(row,row.fullName,lines)
end

local function nativeBar(bar,unit)
    bar:SetValue((UnitHealthPercent(unit,false,CurveConstants.ZeroToOne)))
end
local function paint(row)
    local unit=row.unit
    local value,maximum=read(UnitHealth,unit),read(UnitHealthMax,unit)
    local ratio,state,amount
    if not row.enemy and read(UnitIsConnected,unit)==false then state="Offline"
    elseif read(UnitIsDeadOrGhost,unit)==true then state="Dead"
    elseif type(value)=="number" and type(maximum)=="number" and maximum>0 and value>=0 and value<=maximum then
        ratio=value/maximum
        state=ratio>0 and ratio<1 and "Hurt" or "Known"
        amount=(ratio==1 and 100 or math.min(99,math.ceil(100*ratio))).."%"
    else state="?" end
    row.hp:SetText(amount or state)
    if state=="?" and type(UnitHealthPercent)=="function" and CurveConstants and CurveConstants.ZeroToOne then
        -- Native display only. Never derive advice from protected health.
        if not pcall(nativeBar,row.bar,unit) then row.bar:SetValue(0) end
    else row.bar:SetValue(ratio or 0) end
    if not ratio then row.bar:SetStatusBarColor(.48,.55,.65)
    elseif row.enemy then row.bar:SetStatusBarColor(.86,.35,.25)
    elseif ratio<=.35 then row.bar:SetStatusBarColor(.95,.26,.2)
    elseif ratio<=.65 then row.bar:SetStatusBarColor(.96,.68,.19)
    else row.bar:SetStatusBarColor(.16,.74,.51) end
    if row.state~=state then
        row.state=state
        describe(row,state)
    end
end

function T.Draw(f,y,suggest,conditions,mode)
    panel=nil
    f.unitRows=f.unitRows or {}
    for _,row in pairs(f.unitRows) do row:Hide() end
    if ns.db.settings.totemUnits==false then return y end
    local start=y
    local support=memberActions()
    local function place(unit,enemy,selected)
        local row=f.unitRows[unit] or create(f,unit)
        f.unitRows[unit]=row
        row:ClearAllPoints();row:SetPoint("TOPLEFT",12,-y)
        row.enemy,row.selected,row.state=enemy,selected,nil
        row.picks=enemy and (suggest(unit) or {}) or support
        row.mask=not enemy and ns.Safe(conditions[unit]) or 0
        if not enemy then
            row.role=unit=="player" and (mode=="healer" and "Healer" or mode=="dps" and "DPS" or "You")
                or roles[read(UnitGroupRolesAssigned,unit)] or "Party"
        end
        local name=read(UnitName,unit)
        row.fullName=type(name)=="string" and name~="" and name or unit
        row.name:SetText(row.fullName)
        if selected then row.stripe:SetColorTexture(1,.79,.27,1)
        elseif enemy then row.stripe:SetColorTexture(.84,.31,.21,1)
        else row.stripe:SetColorTexture(.16,.66,.5,1) end
        paint(row);row:Show()
        y=y+29
    end
    local enemies={}
    local function enemy(unit)
        if read(UnitExists,unit)~=true or read(UnitIsDeadOrGhost,unit)==true then return end
        if unit=="target" and read(UnitCanAttack,"player",unit)~=true then return end
        for _,other in ipairs(enemies) do if same(unit,other) then return end end
        enemies[#enemies+1]=unit
        place(unit,true,unit=="target" or same(unit,"target"))
    end
    for i=1,5 do enemy("boss"..i) end
    enemy("target")
    if #enemies>0 then y=y+3 end
    for _,unit in ipairs(members) do
        if read(UnitExists,unit)==true then place(unit,false,same(unit,"target")) end
    end
    panel=f
    return y>start and y+3 or y
end
local function healthChanged(unit)
    unit=ns.Safe(unit)
    if not panel or not ns.TotemHUD.live or type(unit)~="string" then return end
    local row=panel.unitRows[unit]
    if row and row:IsShown() then
        local prior=row.state
        paint(row)
        if prior~=row.state then ns.TotemBadges.Draw(panel) end
    end
end
for _,event in ipairs({"UNIT_HEALTH","UNIT_MAXHEALTH","UNIT_CONNECTION","UNIT_FLAGS"}) do
    ns.On(event,healthChanged)
end
ns.On("UNIT_NAME_UPDATE",function(unit)
    unit=ns.Safe(unit)
    if not panel or not ns.TotemHUD.live or type(unit)~="string" or not panel.unitRows[unit] then return end
    ns.After("totemUnits",ns.TotemGuide.Refresh,.15)
end)
