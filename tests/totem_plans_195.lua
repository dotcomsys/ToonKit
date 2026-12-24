local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local P,G,D=ns.TotemPlans,ns.TotemGuide,ns.Journal
ns.State.class,ns.State.level,ns.State.faction="SHAMAN",60,"Alliance"
local byID,units,threat,dead,casts,role,instance={},{},{},{},{},"DAMAGER",3065
local secret={}
function issecretvalue(v) return v==secret end
function GetInstanceInfo() return "Test","party",1,"Normal",5,nil,nil,instance end
function UnitGroupRolesAssigned() return role end
local function guid(id,which) return "Creature-0-1-2-3-"..id.."-"..(which or 1) end
function UnitGUID(unit) return units[unit] end
function UnitCanAttack(_,unit) return units[unit]~=nil end
function UnitIsDeadOrGhost(unit) return dead[unit] end
function UnitAffectingCombat() return true end
function UnitThreatSituation(member,unit) if member=="party2" then return threat[unit] end end
function UnitCastingInfo(unit) return nil,nil,nil,nil,nil,nil,nil,nil,casts[unit] end
function UnitChannelInfo(unit) return nil,nil,nil,nil,nil,nil,nil,casts[unit.."Channel"] end
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id,bank) assert(type(id)=="number" and bank==0);return true end}
local function event(key,...)
    for _,fn in ipairs(ns.events[key] or {}) do
        if debug.getinfo(fn,"S").source:find("TotemGuide.lua",1,true) then fn(...) end
    end
end
local function output()
    local f=G.frame
    local rows={f.context:GetText()}
    for _,row in ipairs(f.rows) do if row:IsShown() then rows[#rows+1]=row.label:GetText() end end
    return table.concat(rows," ")
end
local function has(text) return output():find(text,1,true) end
local aliases={[3478]=260202,[2795]=11121,[2796]=11120,[2797]=11058,[230]=9027,[2791]=9476,[3055]=16118,[3504]=261993}
local total,bosses,observed,links,cues,missing,selectable=0,0,0,0,{},0,0
event("PLAYER_ENTERING_WORLD")
for _,d in ipairs(D.Entries()) do if d.foreverLive and d.kind~="raid" then
    instance=d.instanceID;byID[instance]=d;total=total+1
    local trash=assert(P.Get(d))
    assert(P.spells[trash[2]] and P.spells[trash[3]] and #trash[4]>22)
    local mobs,ids={},{}
    for _,b in ipairs(d.encounters) do
        local plan=assert(P.Get(d,b),b.name)
        assert(not cues[plan[4]] and #plan[4]>20,b.name)
        cues[plan[4]]=true;bosses=bosses+1
        local id=b.npc or assert(aliases[b.id],b.name)
        if not b.npc then missing=missing+1;assert(P.Alias(d,id)==b) end
        ids[id]=true;units.target=guid(id)
        if instance==230 and b.id==230 then
            units.target=nil
            event("ZONE_CHANGED_NEW_AREA");event("ENCOUNTER_START",999999,b.name)
        end
        for index=2,3 do
            role=index==2 and "DAMAGER" or "HEALER"
            local key,second=P.Priority(plan,index==2 and "dps" or "healer")
            assert(key==plan[index] and P.spells[second][1]~=P.spells[key][1])
            event("PLAYER_TARGET_CHANGED")
            assert(has(b.name) and has(plan[4]) and has(P.spells[key][2]),b.name.." "..role.." "..output())
        end
        if instance==230 and b.id==230 then
            units.target=guid(9027);event("PLAYER_TARGET_CHANGED")
            assert(has("Gorosh the Dervish"))
            event("ENCOUNTER_END")
        end
    end
    for id,spells in pairs(assert(ns.Data.totemCasts[instance])) do
        observed=observed+1
        assert(ns.Data.totemNpcNames[id])
        for _,spell in ipairs(spells) do links=links+1;assert(ns.Data.totemCastNames[spell]) end
        if not ids[id] and not P.Alias(d,id) and P.Selectable(id) then
            selectable=selectable+1
            mobs[#mobs+1]={id=id}
            local single=P.Pull(d,{{id=id}})
            assert(single.observed==1 and single.count==1 and single[1],id)
            for _,mode in ipairs({"dps","healer"}) do
                P.Offer(trash,mode,single,function(key) assert(P.spells[key],key) end)
            end
            assert(P.Summary(trash,single):find("Healing"))
        end
    end
    assert(#mobs>0)
    local pull=P.Pull(d,mobs)
    assert(pull.count==#mobs and pull.observed==#mobs and #pull>0)
    for _,mode in ipairs({"dps","healer"}) do
        local count=0
        P.Offer(trash,mode,pull,function(key) assert(P.spells[key],key);count=count+1 end)
        assert(count>=3)
    end
end end
assert(total==28 and bosses==298 and missing==8 and observed==1081 and links==2016)
assert(selectable==773,selectable)
assert(not P.Get(byID[43],byID[3065].encounters[1]) and not P.Alias(byID[43],9476))
assert(not P.Get({instanceID=43,foreverLive=true,kind="raid"}))
for id=9027,9032 do assert(P.Alias(byID[230],id).id==230) end
print("Totem plans in both roles, dungeons, encounters, aliases, NPC observations and cast links",total,bosses,missing,observed,links)

local pending
function C_Timer.After(_,fn) assert(not pending);pending=fn end
local function flush() local fn=assert(pending);pending=nil;fn() end
instance,units,role=3065,{target=guid(263438)},"DAMAGER"
event("ZONE_CHANGED_NEW_AREA")
assert(has("Fireball") and has("Fire Resistance") and has("(1)"))
units.nameplate1=units.target;threat.nameplate1=2
units.nameplate2=guid(263396);threat.nameplate2=secret
units.nameplate3=guid(263470);threat.nameplate3=2;dead.nameplate3=true
units.party1target=guid(263396)
for i=1,3 do event("NAME_PLATE_UNIT_ADDED","nameplate"..i) end
event("UNIT_TARGET","party1");flush()
assert(has("(1)") and has("Fireball") and not has("Disease") and not has("Poison"))
threat.nameplate2=1;threat.party1target=1
event("UNIT_THREAT_LIST_UPDATE","nameplate2");flush()
assert(has("(2)") and has("Poisoned Blades") and not has("Fire Resistance"))
casts.nameplate1=20793
event("UNIT_SPELLCAST_START","nameplate1");flush()
assert(has("Casting Fireball") and not has("Poison Cleansing"))
casts.nameplate1=secret;casts.nameplate1Channel=8398
event("UNIT_SPELLCAST_CHANNEL_START","nameplate1");flush()
assert(has("Casting Frostbolt Volley") and has("Poison Cleansing"))
casts.nameplate1Channel=secret
units.party1target=nil;units.nameplate2=guid(263438,2)
event("UNIT_SPELLCAST_CHANNEL_STOP","nameplate1");flush()
assert(has("(2)") and has("Possible Fireball") and not has("Frost Resistance"))
event("NAME_PLATE_UNIT_REMOVED","nameplate2");flush()
assert(has("(1)"))
event("NAME_PLATE_UNIT_ADDED",secret);assert(not pending)
event("UNIT_TARGET","party1");event("PLAYER_LEAVING_WORLD");flush()
assert(not G.frame:IsShown())
for k,v in pairs(ns.errors) do error(k.." "..v) end
print("Mixed pack priority, distinct spawns, unrelated pulls, death, secret values and removal passed")

-- The real journal entry point, role previews and independent pull selection.
local M,U,C,V=ns.Main,ns.UI,ns.Connected,ns.DungeonView
local function noop() end
local function frame() local f=CreateFrame("Frame");f:SetSize(920,24);return f end
local add,clear,link,labels,offered,buttons,selectEncounter
U.Button,U.Label,U.Edit,U.Tooltip,U.Placeholder=frame,frame,frame,noop,noop
U.Button=function(_,label,_,fn) buttons[label]=fn;return frame() end
U.Options=function(_,items)
    for _,item in ipairs(items) do if item.value=="preparation" then assert(item.label=="Totems") end end
    return frame()
end
U.Cycle=function(_,choices,_,_,callback,caption)
    if choices[1] and choices[1].label=="Trash pulls" then selectEncounter=callback end
    if caption=="Add a creature" then
        add=callback
        for _,r in ipairs(choices) do offered[r.value]=true end
    end
    return frame()
end
M.body,M.scroll,M.width,M.y=frame(),frame(),1160,0
M.scroll:SetHeight(700)
M.OpenPage=function(_,fn) fn() end
M.Line=function(t) labels[#labels+1]=t;return frame() end
M.Heading=M.Line
M.Action=function(label,cb)
    if label=="Clear pull" then clear=cb elseif label=="Bosses & Loot" then link=cb end
    return frame()
end
C.Read=function(_,fn) fn() end
C.Pane=function() local f=frame();f.scroll=frame();return f end
C.UpdateScroll,C.ItemTiles,C.JournalList=noop,noop,noop
ns.Travel.RecordedDoors=function() return {} end
ns.SpecItemAdvice.ProfileForSpec=noop
D.Drops=function() return {} end
function M.Render()
    buttons,selectEncounter={},nil
    clear,add,link,labels,offered=nil,nil,nil,{},{}
    M.y=0;M.Dungeons()
end
for _,d in pairs(byID) do
    V.dungeon,V.tab=d.slug,"preparation";M.Render()
    assert(buttons["All encounter notes"] and selectEncounter and not link and not add)
    local preview=table.concat(labels," ")
    assert(preview:find(P.Get(d,d.encounters[1])[4],1,true))
    selectEncounter(#d.encounters)
    assert(table.concat(labels," "):find(P.Get(d,d.encounters[#d.encounters])[4],1,true))
    selectEncounter(0)
    assert(add and table.concat(labels," "):find(P.Get(d)[4],1,true))
    buttons["All encounter notes"]()
    assert(buttons["Back to HUD preview"])
    local all=table.concat(labels," ")
    assert(V.tab=="preparation" and link and add and all:find("Trash pulls"),d.name)
    for _,b in ipairs(d.encounters) do
        assert(all:find(P.Summary(P.Get(d,b)),1,true) and all:find(P.Get(d,b)[4],1,true))
    end
    buttons["Back to HUD preview"]()
    assert(add and buttons["All encounter notes"])
    selectEncounter(#d.encounters)
    buttons["Bosses & Loot"]()
    assert(V.tab=="loot" and V.boss==#d.encounters)
end
V.dungeon,V.tab=byID[3065].slug,"preparation";M.Render()
if not V.totemNotes then buttons["All encounter notes"]() end
assert(offered[263438] and not offered[4075] and not offered[261316])
add(263438);add(263396)
assert(#V.totemPull==2 and clear and table.concat(labels," "):find("Poisoned Blades"))
clear();assert(not V.totemPull and not clear)
add(263438);link();assert(V.tab=="loot" and V.boss==#byID[3065].encounters)
M.Render()
assert(table.concat(labels," "):find(P.Get(byID[3065],byID[3065].encounters[V.boss])[4],1,true))
V.dungeon,V.tab=byID[43].slug,"preparation";M.Render()
assert(not V.totemPull)
print("All dungeon journal plans, pull preview, clearing, boss navigation and zone changes passed")
