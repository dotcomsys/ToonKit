local ns=dofile("tests/load.lua")
dofile("tests/fixtures/ui.lua")
local G,D=ns.TotemGuide,ns.Journal
local function fire(list,event,...)
    local handled
    for _,cb in ipairs(list[event] or {}) do
        if debug.getinfo(cb,"S").source:find("TotemGuide.lua",1,true) then cb(...);handled=true end
    end
    assert(handled,event)
end
local function event(key,...) fire(ns.events,key,...) end
local function signal(key,...) fire(ns.signals,key,...) end
local secret={}
function issecretvalue(v) return v==secret end
local instance,kind,role=43,"party","DAMAGER"
local known,units={},{}
local function guid(id) return "Creature-0-1-2-3-"..id.."-1234" end
function GetInstanceInfo() return "Test",kind,1,"Normal",5,nil,nil,instance end
function UnitGroupRolesAssigned(unit) assert(unit=="player");return role end
function UnitGUID(unit) return units[unit] end
function UnitCanAttack(from,to) return from=="player" and to=="target" end
local function forbidden() error("Guides cannot cast or change targets") end
CastSpellByID,CastSpellByName,TargetUnit=forbidden,forbidden,forbidden
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id,bank) assert(bank==0);return known[id] or false end}
local function text()
    local f=G.frame
    assert(f:IsShown())
    local out={f.role.label:GetText(),f.context:GetText()}
    for _,row in ipairs(f.rows) do
        if row:IsShown() then out[#out+1]=row.label:GetText() end
    end
    return table.concat(out,"\n")
end
local function has(s) return text():find(s,1,true) end
local settings=ns.db.settings
assert(settings.totemGuide and not G.frame)
ns.State.class,ns.State.level="PRIEST",60
event("PLAYER_ENTERING_WORLD");assert(not G.frame)
ns.State.class="SHAMAN"
for _,other in ipairs({"none","raid","arena","pvp","scenario",secret}) do
    kind=other;event("ZONE_CHANGED_NEW_AREA");assert(not G.frame)
end
kind="party";settings.totemGuide=false;signal("SETTINGS_CHANGED");assert(not G.frame)
settings.totemGuide=true;signal("SETTINGS_CHANGED")
assert(ns.TotemHUD.frame:IsShown() and not G.frame:IsShown())
ns.TotemHUD.frame.detail:Fire("OnClick")
assert(has("No learned totems") and has("Auto - DPS"))
local f=G.frame
assert(not f:GetScript("OnUpdate") and f:GetScript("OnDragStart"))
f:Fire("OnDragStop");assert(settings.positions.totemGuide.x==32)
known={[10463]=true,[10497]=true,[10408]=true,[25361]=true,[10614]=true,[10438]=true,[10587]=true}
event("SPELLS_CHANGED")
assert(has("General advice") and has("Strength of Earth") and has("Windfury Totem") and has("Mana Spring"))
assert(not has("Healing Stream") and not has("Magma Totem"))
units.target=guid(900000)
event("PLAYER_TARGET_CHANGED")
assert(has("Trash pulls") and has("Magma Totem") and has("without crowd control"))
role="HEALER";event("PLAYER_ROLES_ASSIGNED")
assert(has("Auto - Healing") and has("Healing Stream") and has("Stoneskin"))
assert(not has("Mana Spring") and not has("Magma Totem"))
f.role:Fire("OnClick");assert(has("DPS") and has("Magma Totem"))
f.role:Fire("OnClick");assert(has("Healing") and not has("Magma Totem"))
f.role:Fire("OnClick");assert(has("Auto - Healing"))
role="NONE";ns.char.playstyle="caster";signal("STATE_CHANGED","talents");assert(has("Auto - DPS"))
ns.char.playstyle="healer";signal("STATE_CHANGED","talents");assert(has("Auto - Healing"))
units.target=guid(3671);event("PLAYER_TARGET_CHANGED")
assert(has("Lady Anacondra") and has("Check your spellbook") and not has("Tremor Totem"),text())
known[8143]=secret;event("SPELLS_CHANGED");assert(not has("Tremor Totem"))
known[8143]=true;event("SPELLS_CHANGED")
assert(has("Tremor Totem") and has("Sleep") and not has("Stoneskin"))
units.target=secret;event("PLAYER_TARGET_CHANGED")
assert(not has("Lady Anacondra") and not has("Tremor Totem") and not has("Trash pulls"))
units.boss1=guid(3671);event("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
assert(has("Tremor Totem"))
units.boss1=nil;event("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
assert(not has("Tremor Totem"))
instance=3065;event("ZONE_CHANGED_NEW_AREA")
known[10538]=true
event("ENCOUNTER_START",3495);assert(has("Magmatus") and has("Fire Resistance") and not has("Healing Stream"),text())
event("ENCOUNTER_END",3495);assert(not has("Magmatus") and not has("Fire Resistance"))
event("ENCOUNTER_START",secret);assert(not has("Magmatus"))
event("ENCOUNTER_END",secret)
instance=2998;known[8170]=true;units.target=guid(900000);event("ZONE_CHANGED_NEW_AREA")
assert(not has("Disease Cleansing"))
units.target=guid(260801);event("PLAYER_TARGET_CHANGED")
assert(has("Disease Cleansing"))
units.target=guid(260325);event("PLAYER_TARGET_CHANGED")
assert(has("Shadetooth") and has("Tremor") and not has("Disease Cleansing"))

-- Only readable, current party conditions can replace the Water slot.
local auras,reads,pending={},0,nil
function UnitExists(unit) return auras[unit]~=nil end
function C_Timer.After(_,fn) assert(not pending);pending=fn end
local function flush() local cb=pending;pending=nil;cb() end
C_UnitAuras={GetAuraDataByIndex=function(unit,i,filter)
    reads=reads+1
    assert(i<=40 and filter=="HARMFUL")
    if auras[unit]=="error" then error("unreadable") end
    return (auras[unit] or {})[i]
end}
known[8166]=true
instance=3065;units.target=guid(261316);event("ZONE_CHANGED_NEW_AREA")
event("UNIT_AURA","raid1");event("UNIT_AURA","target");event("UNIT_AURA",secret)
assert(not pending and has("Fire Resistance"))
auras.party1={{dispelName="Poison"}}
reads=0
for i=1,12 do event("UNIT_AURA","party1") end
assert(reads==0);flush()
assert(reads==2 and has("Party poisoned") and not has("Fire Resistance"))
known[8166]=false;event("SPELLS_CHANGED");assert(not has("Poison Cleansing") and has("Fire Resistance"))
known[8166]=true;auras.party1={{dispelName=secret}};event("GROUP_ROSTER_UPDATE")
assert(not has("Party poisoned"))
auras.player={{dispelName="Disease"}};event("UNIT_AURA","player");flush()
assert(has("Disease in party"))
auras.player="error";event("UNIT_AURA","player");flush()
assert(not has("Disease in party") and has("Fire Resistance"))
auras.player={secret};event("UNIT_AURA","player");flush()
assert(not has("Disease in party"))
auras.party1={{dispelName="Poison"}};event("GROUP_ROSTER_UPDATE")
assert(has("Party poisoned"))
auras={};event("GROUP_ROSTER_UPDATE");assert(not has("Party poisoned"))

local count,advised=0,0
setmetatable(known,{__index=function() return true end})
for _,d in ipairs(D.Entries()) do if d.kind~="raid" and d.foreverLive then
    instance=d.instanceID;count=count+1;units.target=guid(900000)
    event("ZONE_CHANGED_NEW_AREA")
    for _,r in ipairs({"HEALER","DAMAGER"}) do
        role=r;event("GROUP_ROSTER_UPDATE")
        assert(has("Trash pulls") and G.frame==f and has("Windfury Totem"),d.name)
    end
    for _,boss in ipairs(d.encounters) do
        local advice=D.ClassAdvice(d,boss)
        if advice then
            advised=advised+1
            units.target=guid(boss.npc);event("PLAYER_TARGET_CHANGED")
            assert(has(boss.name),text())
            for _,row in ipairs(advice) do
                if row.spell~=8170 then assert(has(row.name),text()) end
            end
        end
    end
end end
assert(count==28 and advised==23)
f.close:Fire("OnClick");event("PLAYER_TARGET_CHANGED");assert(not f:IsShown())
event("PLAYER_LEAVING_WORLD");signal("STATE_CHANGED","identity");assert(not f:IsShown())
event("PLAYER_ENTERING_WORLD");assert(f:IsShown())
settings.modules.dungeons=false;signal("SETTINGS_CHANGED");assert(not f:IsShown())
settings.modules.dungeons=true;signal("SETTINGS_CHANGED");assert(f:IsShown())
settings.totemGuide=false;signal("SETTINGS_CHANGED");assert(not f:IsShown())
settings.totemGuide=true;signal("SETTINGS_CHANGED");assert(f:IsShown())
event("UNIT_AURA","player")
kind="none";event("ZONE_CHANGED_NEW_AREA");flush();assert(not f:IsShown())
print("Shaman party dungeon contexts, both roles, readable conditions, learned counters and exit",count,advised)
