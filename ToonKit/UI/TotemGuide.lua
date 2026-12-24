local addonName, ns = ...
-- A read-only party dungeon reminder. No casts or targeting. The journal owns
-- encounter evidence and rank checks for counters. General suggestions use
-- player spellbook ranks only (Forever spell IDs checked against
-- https://foreverlog.quest/classes/shaman/abilities/ and element descriptions
-- at https://wowfdb.com/classes/shaman/utility/).
local G={};ns.TotemGuide=G
local D,U=ns.Journal,ns.UI
local P=ns.TotemPlans
local counterSlot={[8143]="Earth",[8166]="Water",[8170]="Water",[8184]="Water",[8181]="Fire"}
local roleLabels={healer="Healing",dps="DPS",group="Party"}
local override,inside,visit,encounter,encounterName,dismissed
local members={"player","party1","party2","party3","party4"}
local conditions={}

local function read(fn,...)
    if type(fn)~="function" then return nil end
    local ok,value=pcall(fn,...)
    if ok then return ns.Safe(value) end
    return nil
end
local function role()
    if override then return override end
    local assigned=read(UnitGroupRolesAssigned,"player")
    if assigned=="HEALER" then return "healer" end
    if assigned=="DAMAGER" then return "dps" end
    local profile=ns.SpecItemAdvice.Profile()
    if profile and profile.valid and not profile.fallback then
        if profile.role=="healer" then return "healer" end
        if profile.role=="caster" or profile.role=="melee" then return "dps" end
    end
    return "group"
end
local function match(d,domain,id)
    if not d or not id then return end
    local result
    for _,row in ipairs(ns.Forever.Encounters(domain,id) or {}) do
        if row.dungeon.slug==d.slug and row.boss.instanceID==visit then
            if result then return end
            result=row.boss
        end
    end
    return result
end
local function npc(unit)
    if read(UnitIsDeadOrGhost,unit)==true then return end
    local guid=read(UnitGUID,unit)
    if type(guid)~="string" then return end
    local kind,id=guid:match("^([^-]+)%-[^-]*%-[^-]*%-[^-]*%-[^-]*%-(%d+)%-")
    if kind=="Creature" or kind=="Vehicle" then return tonumber(id),guid end
end
local function creatureBoss(d,id)
    return match(d,"creature",id) or P.Alias(d,id)
end
local plates={}
local function cast(unit)
    -- The first extra result is pcall's success flag. Spell IDs are return
    -- values 9 and 8 for the two APIs. Discard unreadable data immediately.
    if type(UnitCastingInfo)=="function" then
        local ok,_,_,_,_,_,_,_,_,value=pcall(UnitCastingInfo,unit)
        if ok and type(ns.Safe(value))=="number" then return value end
    end
    if type(UnitChannelInfo)=="function" then
        local ok,_,_,_,_,_,_,_,value=pcall(UnitChannelInfo,unit)
        if ok and type(ns.Safe(value))=="number" then return value end
    end
end
local function enemy(unit,id)
    local name=read(UnitName,unit)
    return {id=id,cast=cast(unit),name=type(name)=="string" and name or nil}
end
local function engaged(unit)
    if read(UnitAffectingCombat,unit)~=true then return false end
    for _,member in ipairs(members) do
        local threat=read(UnitThreatSituation,member,unit)
        if type(threat)=="number" and threat>=0 or read(UnitIsUnit,unit.."target",member)==true then return true end
    end
    return false
end
local function pull(d,preview)
    local enemies,seen={},{}
    local function include(unit,selected)
        local id,guid=npc(unit)
        if not id or seen[guid] or read(UnitCanAttack,"player",unit)~=true then return end
        if not selected and not engaged(unit) then return end
        seen[guid]=true
        enemies[#enemies+1]=enemy(unit,id)
    end
    if preview then include("target") end
    for i=2,5 do include(members[i].."target") end
    for unit in pairs(plates) do include(unit) end
    if preview and not enemies[1] then include("target",true) end
    return P.Pull(d,enemies)
end
local function context(d)
    local boss=match(d,"event",encounter)
    if boss then return boss,true end
    local fighting=encounter~=nil
    for i=1,5 do
        local id=npc("boss"..i)
        if id then
            fighting=true
            boss=creatureBoss(d,id)
            if boss then return boss,true end
        end
    end
    local target=npc("target")
    boss=creatureBoss(d,target)
    if boss then return boss,true end
    -- Some composite events, such as the Ring of Law waves, lack a
    -- primary NPC. Use a unique exact, readable event name for tactics
    -- only. A specific opponent supersedes this preparation cue.
    if d and encounterName then
        for _,entry in ipairs(d.encounters) do
            if not entry.npc and entry.name==encounterName and P.Get(d,entry) then
                if boss then return nil,true end
                boss=entry
            end
        end
        if boss then return boss,true end
    end
    if fighting then return nil,true end
    return nil,false,pull(d,target)
end
-- Never infer a hidden debuff from its position or a combat event. Read the
-- public dispel category only, retaining neither names nor aura handles.
local function condition(unit)
    if not C_UnitAuras or type(C_UnitAuras.GetAuraDataByIndex)~="function" then return end
    if unit~="player" and read(UnitExists,unit)~=true then return end
    local poison,disease
    for i=1,40 do
        local aura=ns.Safe((ns.API.Call("C_UnitAuras","GetAuraDataByIndex",unit,i,"HARMFUL")))
        if type(aura)~="table" or type(canaccesstable)=="function" and not canaccesstable(aura) then break end
        local dispel=ns.Safe(aura.dispelName)
        if dispel=="Poison" then poison=true elseif dispel=="Disease" then disease=true end
        if poison and disease then break end
    end
    return poison,disease
end
local function inspect(unit)
    local ok,poison,disease=pcall(condition,unit)
    conditions[unit]=ok and ((poison and 1 or 0)+(disease and 2 or 0)) or 0
end
local function inspectParty()
    for _,unit in ipairs(members) do inspect(unit) end
end
local function suggestions(d,boss,fighting,pack,mode,individual)
    local rows,used={},{}
    local function add(slot,id,name,reason,tip)
        if slot and id and not used[slot] then
            rows[#rows+1]={slot=slot,id=id,name=name,reason=reason,tip=tip}
            used[slot]=true
        end
    end
    local bank=Enum and Enum.SpellBookSpellBank and ns.Safe(Enum.SpellBookSpellBank.Player)
    local function learned(id)
        return type(bank)=="number" and ns.Safe((ns.API.Call("C_SpellBook","IsSpellKnown",id,bank)))==true
    end
    local poison,disease
    for _,value in pairs(individual and {} or conditions) do
        if value==1 or value==3 then poison=true end
        if value>=2 then disease=true end
    end
    if poison and learned(8166) then
        add("Water",8166,"Poison Cleansing Totem","Party poisoned","A harmful poison is visible on a party member. Cleanse urgent cases directly.")
    elseif disease and learned(8170) then
        add("Water",8170,"Disease Cleansing Totem","Disease in party","A harmful disease is visible on a party member. Cleanse urgent cases directly.")
    end
    local adviceBoss=boss
    -- Thicket Hunter identity: https://www.foreverdb.app/en/forever/npcs/260801/thicket-hunter
    -- The disease note is for this raptor, never Shadetooth or unrelated packs.
    if not fighting and d and d.instanceID==2998 and pack and pack.hunter then
        for _,b in ipairs(d.encounters) do if b.id==3481 then adviceBoss=b;break end end
    end
    local unavailable
    if adviceBoss then
        for _,row in ipairs(D.ClassAdvice(d,adviceBoss) or {}) do
            local trash=row.spell==8170 and not row.ability
            if (trash and not fighting) or (not trash and boss) then
                if row.learnedID then
                    add(counterSlot[row.spell],row.learnedID,row.name,
                        trash and "If the hunter diseases you" or row.reason,row.text)
                else unavailable=true end
            end
        end
    end
    local counters=#rows
    local function general(key,reason,tip)
        local spell=P.spells[key]
        if used[spell[1]] or type(bank)~="number" then return end
        for i=#spell,4,-1 do
            if learned(spell[i]) then
                add(spell[1],spell[i],spell[2],reason or spell[3],tip)
                return true
            end
        end
    end
    local plan=(boss or pack) and P.Get(d,boss)
    P.Offer(plan,mode,pack,function(key,reason,tip)
        if general(key,reason,tip) and tip then counters=counters+1 end
    end)
    if mode=="healer" then general("stream") end
    general("spring");general("stream")
    if mode=="dps" then general("strength") end
    general("skin");general("strength")
    general("wind");general("grace")
    if mode=="dps" then
        if fighting or pack and pack.count==1 and pack.observed>0 then general("searing")
        elseif pack then general("magma") end
    end
    return rows,counters,unavailable,plan
end

function G.CycleRole()
    override=not override and "dps" or override=="dps" and "healer" or nil
    G.Refresh()
end
function G.Restore()
    dismissed=nil
    G.Refresh()
end
function G.IsDismissed() return dismissed end
local width=308
local function create()
    local f=U.Window(width,165,"Totems","totemGuide")
    G.frame=f
    U.CompactChrome(f)
    if not ns.db.settings.positions.totemGuide then
        f:ClearAllPoints();f:SetPoint("TOPLEFT",UIParent,"TOPLEFT",32,-240)
    end
    f.close:SetScript("OnClick",function()
        dismissed=true;f:Hide();ns.TotemHUD.Hide();ns.TotemHUD.EndDemo()
    end)
    U.Tooltip(f.close,"Hide all totems for this visit",{"Use Less on the HUD to collapse only the details.","Type /tk totems to bring the HUD back."})
    local switch=CreateFrame("Button",nil,f)
    f.role=switch;switch:SetSize(138,23);switch:SetPoint("TOPRIGHT",-30,-5)
    switch.label=U.Label(switch,"",1,-4,136,"GameFontHighlightSmall")
    switch.label:SetJustifyH("RIGHT")
    switch:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
    U.Tooltip(switch,"Totem role",{"Click to cycle through Auto, DPS and Healing for this session.",
        "Auto uses your assigned role, then your build. Party gives general support when your role is unclear."})
    switch:SetScript("OnClick",G.CycleRole)
    f.context=U.Label(f,"",12,-35,width-24,"GameFontHighlightSmall")
    f.rows={}
    for i=1,4 do
        local row=CreateFrame("Frame",nil,f);f.rows[i]=row
        row:SetWidth(width-24);row:EnableMouse(true)
        row.icon=row:CreateTexture(nil,"ARTWORK");row.icon:SetSize(21,21)
        row.icon:SetPoint("LEFT");row.icon:SetTexCoord(.07,.93,.07,.93)
        row.label=U.Label(row,"",27,-3,width-51,"GameFontHighlightSmall")
    end
    return f
end
local function draw(d,name,boss,fighting,pack)
    local mode=role()
    local rows,counters,unavailable,plan=suggestions(d,boss,fighting,pack,mode)
    local f=G.frame or create()
    f.role.label:SetText((override and "" or "Auto - ")..roleLabels[mode].."  >")
    local title=boss and boss.name or fighting and "Boss encounter" or (pack and "Trash pulls" or "Pulls").." - "..name
    if pack then title=title.." ("..pack.count..")" end
    if #rows==0 then title=title.."\nNo learned totems confirmed. Check your spellbook."
    elseif unavailable then title=title.."\nCheck your spellbook for encounter counters."
    elseif counters==0 then title=title.."  |cffb5b5b5General advice|r" end
    if pack and pack[1] then
        title=title.."\n|cffb9dbff"..pack[1].source.." - "..pack[1].tip.."|r"
    elseif plan then title=title.."\n|cffb9dbff"..plan[4].."|r" end
    f.context:SetText(U.DisplayText(title))
    local y=40+f.context:GetStringHeight()
    y=ns.TotemUnits.Draw(f,y,function(unit)
        if not unit then return rows end
        local id=npc(unit)
        if not id then return {} end
        local individual=creatureBoss(d,id)
        local single
        if not individual then single=P.Pull(d,{enemy(unit,id)}) end
        return suggestions(d,individual,individual~=nil,single,mode,true)
    end,conditions,mode)
    for i,row in ipairs(f.rows) do
        local entry=rows[i]
        row:SetShown(entry~=nil)
        if entry then
            row:ClearAllPoints();row:SetPoint("TOPLEFT",12,-y)
            row.icon:SetTexture(ns.Safe((ns.API.Call("C_Spell","GetSpellTexture",entry.id))) or 134400)
            local color=entry.tip and "|cffffd568" or "|cffe9dfc7"
            row.label:SetText(U.DisplayText(color..entry.name.."|r  "..entry.reason))
            local h=math.max(23,math.ceil(row.label:GetStringHeight())+6)
            row:SetHeight(h);y=y+h+2
            U.Tooltip(row,entry.name,{entry.slot.." totem",entry.tip or ("General "..roleLabels[mode].." advice. "..entry.reason..".")})
        end
    end
    f:SetHeight(y+9);U.Fit(f)
    local caption=boss and boss.name or fighting and "Boss encounter" or "Dungeon totems"
    if pack then
        local focus=pack[1] and pack[1].source or read(UnitName,"target")
        caption=pack.count>1 and ("Trash pull  -  "..pack.count.." enemies")
            or type(focus)=="string" and focus or "Trash pull"
    end
    ns.TotemHUD.Draw(f,rows,roleLabels[mode],not override,caption,title)
end
local function clear()
    visit,encounter,encounterName,dismissed=nil,nil,nil,nil
    conditions={};plates={}
    if G.frame then G.frame:Hide() end
    ns.TotemHUD.Hide()
end
function G.Refresh()
    local settings=ns.db and ns.db.settings
    if not inside or not settings or not ns.char or ns.State.class~="SHAMAN" or settings.totemGuide==false
        or settings.modules.dungeons==false or not ns.API.Client().supported or type(GetInstanceInfo)~="function" then return clear() end
    local name,kind,_,_,_,_,_,id=GetInstanceInfo()
    id=ns.Safe(id)
    if ns.Safe(kind)~="party" or type(id)~="number" or id<=0 then return clear() end
    if visit~=id then clear();visit=id;inspectParty() end
    if dismissed then return end
    local d=D.Current()
    if d and (d.instanceID~=id or d.kind=="raid" or not d.foreverLive) then d=nil end
    local boss,fighting,pack=context(d)
    name=ns.Safe(name)
    draw(d,d and d.name or type(name)=="string" and name or "Dungeon",boss,fighting,pack)
end
ns.On("PLAYER_ENTERING_WORLD",function() inside=true;clear();G.Refresh() end)
ns.On("PLAYER_LEAVING_WORLD",function() inside=false;clear() end)
ns.On("ENCOUNTER_START",function(id,name)
    if not visit or dismissed then return end
    id=ns.Safe(id)
    encounter=type(id)=="number" and id or false
    encounterName=type(ns.Safe(name))=="string" and name or nil
    G.Refresh()
end)
ns.On("ENCOUNTER_END",function() encounter,encounterName=nil,nil;G.Refresh() end)
ns.On("GROUP_ROSTER_UPDATE",function()
    if visit and not dismissed then inspectParty();G.Refresh() end
end)
local dirty={}
ns.On("UNIT_AURA",function(unit)
    unit=ns.Safe(unit)
    if not visit or dismissed or type(unit)~="string" or not (unit=="player" or unit:match("^party[1-4]$")) then return end
    dirty[unit]=true
    ns.After("totemGuideAuras",function()
        local changed=false
        for member in pairs(dirty) do
            if visit and not dismissed then
                local prior=conditions[member];inspect(member)
                if prior~=conditions[member] then changed=true end
            end
            dirty[member]=nil
        end
        if changed then G.Refresh() end
    end,.2)
end)
for _,event in ipairs({"PLAYER_TARGET_CHANGED","INSTANCE_ENCOUNTER_ENGAGE_UNIT","ZONE_CHANGED_NEW_AREA",
    "PLAYER_ROLES_ASSIGNED","SPELLS_CHANGED"}) do ns.On(event,G.Refresh) end
-- Coalesce nameplate and spell bursts. Do not retain GUIDs across draws.
local function refreshPull()
    if visit and not dismissed then G.Refresh() end
end
local function changed()
    if visit and not dismissed then ns.After("totemPull",refreshPull,.13) end
end
local function plate(unit,added)
    unit=ns.Safe(unit)
    if not visit or dismissed or type(unit)~="string" or not unit:match("^nameplate%d+$") then return end
    plates[unit]=added
    changed()
end
ns.On("NAME_PLATE_UNIT_ADDED",function(unit) plate(unit,true) end)
ns.On("NAME_PLATE_UNIT_REMOVED",function(unit) plate(unit,nil) end)
local function changedEnemy(unit)
    unit=ns.Safe(unit)
    if visit and not dismissed and type(unit)=="string" and (unit=="target" or plates[unit]
        or unit:match("^party[1-4]target$") or unit:match("^boss[1-5]$")) then changed() end
end
for _,event in ipairs({"UNIT_SPELLCAST_START","UNIT_SPELLCAST_STOP","UNIT_SPELLCAST_CHANNEL_START",
    "UNIT_SPELLCAST_CHANNEL_STOP","UNIT_THREAT_LIST_UPDATE","UNIT_FLAGS"}) do ns.On(event,changedEnemy) end
ns.On("UNIT_TARGET",function(unit)
    unit=ns.Safe(unit)
    if visit and type(unit)=="string" and (plates[unit] or unit:match("^party[1-4]$")) then changed() end
end)
ns.On("PLAYER_REGEN_ENABLED",changed)
ns.On("PLAYER_REGEN_DISABLED",changed)
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"identity","talents") then G.Refresh() end
end)
ns.Listen("SETTINGS_CHANGED",G.Refresh)
