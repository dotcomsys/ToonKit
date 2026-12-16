local addonName, ns = ...
local D=ns.Journal
local groups={
 ["ragefire-chasm"]="RagefireChasm",["wailing-caverns"]="WailingCaverns",["the-deadmines"]="TheDeadmines",["deadmines"]="TheDeadmines",
 ["shadowfang-keep"]="ShadowfangKeep",["blackfathom-deeps"]="BlackfathomDeeps",["excavation-site"]="ExcavationSiteWetlands",
 ["hall-of-thanes"]="HallOfThanes",["the-stockade"]="TheStockade",["gnomeregan"]="Gnomeregan",["razorfen-kraul"]="RazorfenKraul",
 ["ruins-of-lordaeron"]="RuinsOfLordaeron",["dalaran"]="CityOfDalaran",["city-of-dalaran"]="CityOfDalaran",
 ["scarlet-monastery-graveyard"]="ScarletMonasteryGraveyard",["scarlet-monastery-library"]="ScarletMonasteryLibrary",
 ["scarlet-monastery-armory"]="ScarletMonasteryArmory",["scarlet-monastery-cathedral"]="ScarletMonasteryCathedral",
}
local function normalized(name) return (name or ""):gsub(" <.*$",""):lower():gsub("[^%w]","") end
-- The journal combines all four wings. Select only the NPC's observed wing
-- rather than accepting a name match from another part of the monastery.
local scarletWing={
    [3983]="Graveyard",[6490]="Graveyard",[6488]="Graveyard",[6489]="Graveyard",[4543]="Graveyard",
    [3974]="Library",[6487]="Library",[3975]="Armory",
    [4542]="Cathedral",[3977]="Cathedral",[3976]="Cathedral",
}
function D.Mechanics(d,encounter)
    local exact,fallback={},{}
    local name=normalized(encounter.name)
    local key=d.journalKey or groups[d.slug]
    local wing=d.instanceID==189 and scarletWing[encounter.npc]
    if wing then key="ScarletMonastery"..wing end
    for _,record in ipairs((ns.Data.encounterAbilities or {})[key] or {}) do
        if record.npc and encounter.npc then
            if record.npc==encounter.npc then exact[#exact+1]=record end
        elseif name~="" and normalized(record.name)==name then fallback[#fallback+1]=record end
    end
    local matches=#exact>0 and exact or fallback
    if #matches==1 then return matches[1] end
    if #matches>1 then
        ns.Forever.Conflict("Encounter abilities",d.slug.."/"..name,matches[1],matches)
    end
end
-- Planning only. No combat events, targeting, casting or SavedVariables.
-- A missing spellbook response must never look like a learned spell.
local function adviceStatus(spell)
    local banks=ns.Safe(Enum and Enum.SpellBookSpellBank)
    local bank=type(banks)=="table" and ns.Safe(banks.Player)
    local complete=type(bank)=="number"
    if complete then
        for _,id in ipairs(spell.ids) do
            local known=ns.Safe((ns.API.Call("C_SpellBook","IsSpellKnown",id,bank)))
            if known==true then return "Learned",id end
            if known~=false then complete=false end
        end
    end
    local level=ns.Safe(ns.State.level)
    if spell.level and type(level)=="number" and level>0 and level<spell.level then
        return "Training level "..spell.level
    end
    return complete and "Not learned" or "Check spellbook"
end
local function supports(rule,mechanic,instance,npc)
    -- Explicit route/trash notes have no boss cast. Never use a fuzzy name
    -- match to infer that an enemy spell can be interrupted or dispelled.
    if not rule.ability then return true end
    if not mechanic or mechanic.npc~=npc or mechanic.instanceID~=instance then return false end
    for _,ability in ipairs(mechanic.abilities or {}) do
        if ability.spellID==rule.ability then
            if not rule.flag then return true end
            for _,flag in ipairs(ability.flags or {}) do
                if flag==rule.flag then return true end
            end
        end
    end
    return false
end
local function classProfile(d)
    local profile=(ns.Data.classAdvice or {})[ns.Safe(ns.State.class)]
    if not profile or not d or ns.Safe(d.foreverLive)~=true or ns.Safe(d.kind)=="raid" then return end
    local client=ns.API.Client()
    if client and ns.Safe(client.supported)==true then return profile end
end
local function advice(d,boss,profile,book)
    if not boss or boss.trash then return end
    local instance=ns.Safe(d.instanceID)
    if not instance or ns.Safe(boss.instanceID,0)~=instance then return end
    local entries=profile.instances[instance]
    local match=entries and entries[ns.Safe(boss.id)]
    if not match or ns.Safe(boss.npc)~=match.npc then return end
    local mechanic=D.Mechanics(d,boss)
    local rows={}
    for _,rule in ipairs(match) do
        if supports(rule,mechanic,instance,match.npc) then
            local spell=rule.spell
            if not book[spell] then book[spell]={adviceStatus(spell)} end
            local status,learnedID=unpack(book[spell])
            local title=spell.name..(spell.element and " - "..spell.element or "").." - "..status
            local text=rule.reason
            if learnedID then text=text.." - "..rule.tip end
            rows[#rows+1]={title=title,text=text,status=status,spell=spell.ids[1],learnedID=learnedID,
                name=spell.name,reason=rule.reason,ability=rule.ability}
        end
    end
    if #rows>0 then return rows,profile end
end
function D.ClassAdvice(d,boss)
    local profile=classProfile(d)
    if profile then return advice(d,boss,profile,{}) end
end
function D.ClassPreparation(d)
    local profile=classProfile(d)
    if not profile then return end
    -- Memoize within this draw only. Learning a new rank is visible on the next one.
    local plan,book=nil,{}
    for index,boss in ipairs(d.encounters or {}) do
        local rows=advice(d,boss,profile,book)
        if rows then
            plan=plan or {label=profile.label,title=profile.title,learned=0,tools=0,unknown=0}
            plan[#plan+1]={index=index,name=boss.name,rows=rows}
        end
    end
    for _,status in pairs(book) do
        plan.tools=plan.tools+1
        if status[2] then plan.learned=plan.learned+1 end
        if status[1]=="Check spellbook" then plan.unknown=plan.unknown+1 end
    end
    return plan
end
function D.Current()
    if type(GetInstanceInfo)~="function" then return end
    local _,kind,_,_,_,_,_,id=GetInstanceInfo()
    kind=ns.Safe(kind);id=ns.Safe(id)
    if type(id)~="number" or (kind~="party" and kind~="raid") then return end
    for _,d in ipairs(D.Entries()) do
        if d.instanceID==id then return d end
        for _,wing in ipairs(d.maps or {}) do if wing.instanceID==id then return d end end
        for _,encounter in ipairs(d.encounters or {}) do if encounter.instanceID==id then return d end end
        for _,record in ipairs((ns.Data.encounterAbilities or {})[d.journalKey or groups[d.slug]] or {}) do if record.instanceID==id then return d end end
    end
end
function D.Suggested()
    local current=D.Current();if current then return current end
    local best,score;local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    for _,d in ipairs(D.Entries()) do if D.SourceAllowed(d) then
        local candidate=-math.abs(ns.State.level-d.min)+(d.entrance and d.entrance.map==map and 100 or 0)
        if not best or candidate>score then best,score=d,candidate end
    end end
    return best
end
function D.KnownEncounter(id)
    local rows=ns.Forever.Encounters("event",id)
    if rows and #rows==1 then return rows[1].dungeon,rows[1].boss end
    if rows then ns.Forever.Conflict("Ambiguous event",id,rows[1],rows) end
end
function D.History()
    local rows={};for id,record in pairs(ns.char.encounters or {}) do rows[#rows+1]={id=id,record=record} end
    table.sort(rows,function(a,b) if a.record.updated~=b.record.updated then return a.record.updated>b.record.updated end;return a.id<b.id end)
    return rows
end
local function now() return type(GetServerTime)=="function" and ns.Safe(GetServerTime(),0) or 0 end
local function record(id,name)
    id,name=ns.Safe(id),ns.Safe(name)
    if not ns.char or type(id)~="number" or id<1 then return end
    ns.char.encounters=ns.char.encounters or {}
    local r=ns.char.encounters[id]
    if not r then
        local rows=D.History()
        if #rows>=500 then ns.char.encounters[rows[#rows].id]=nil end
        r={name=type(name)=="string" and name or "Encounter #"..id,kills=0,wipes=0,loot={},updated=0};ns.char.encounters[id]=r
    end
    if type(name)=="string" and name~="" then r.name=name end
    r.updated=now();return r
end
-- A character's lifetime history does not describe the current instance.
local visitKills={}
ns.On("PLAYER_LEAVING_WORLD",function() visitKills={} end)
function D.VisitKills(d)
    return visitKills[d.slug]
end
function D.RecordEnd(id,name,difficulty,size,success)
    id=ns.Safe(id)
    success=ns.Safe(success);if success~=0 and success~=1 then return end
    local r=record(id,name);if not r then return end
    local stamp=now();difficulty=ns.Safe(difficulty)
    -- A duplicated end event in the same second is not a second kill.
    if stamp>0 and r.lastEnd==stamp and r.lastDifficulty==difficulty then return end
    r.lastEnd=stamp;r.lastDifficulty=difficulty
    if success==1 then
        r.kills=r.kills+1
        local d=D.Current() or D.KnownEncounter(id)
        if d then
            visitKills[d.slug]=visitKills[d.slug] or {}
            visitKills[d.slug][id]=true
            local match
            name=ns.Safe(name)
            for _,boss in ipairs(d.encounters or {}) do
                if type(name)=="string" and name~="" and (name==boss.name or name==boss.eventName)
                    and (not boss.eventID or boss.eventID==id) then
                    if match then match=nil;break end
                    match=boss
                end
            end
            if match then visitKills[d.slug][match.name]=true end
        end
    else r.wipes=r.wipes+1 end
    ns.After("encounterHistory",function() ns.Emit("STATE_CHANGED","encounters") end)
end
local function positive(n)
    return type(n)=="number" and n>0 and n<math.huge and n==math.floor(n)
end
function D.LootLinkMatches(id,link)
    if type(link)~="string" then return false end
    local payload=link:match("|H(item:[^|]+)|h") or link:match("^(item:[^|]+)$")
    if not payload then return false end
    local number,rest=payload:match("^item:(%d+)(.*)$")
    return tonumber(number)==id and (rest=="" or rest:sub(1,1)==":")
end
-- An encounter event ID, journal entry ID and NPC ID are distinct.
-- Resolve only within the recorded raid and never by display order.
local function raidBoss(d,event)
    local match
    for _,b in ipairs(d.encounters or {}) do
        if b.eventID==event and b.instanceID==d.instanceID then
            if match then return end
            match=b
        end
    end
    return match
end
function D.CurrentRaidIdentity(d,boss)
    if not d or d.kind~="raid" or not boss or not positive(boss.eventID)
        or not positive(d.instanceID) or boss.instanceID~=d.instanceID then return false end
    local match=raidBoss(d,boss.eventID)
    local client=ns.API.Client()
    return client.supported and match~=nil and match.id==boss.id and positive(tonumber(client.build))
        and tonumber(match.eventBuild)==tonumber(client.build)
end

function D.RecordLoot(id,itemID,link,quantity)
    id,itemID,link,quantity=ns.Safe(id),ns.Safe(itemID),ns.Safe(link),ns.Safe(quantity)
    if not positive(id) or not positive(itemID) or not positive(quantity) then return end
    if not D.LootLinkMatches(itemID,link) then
        ns.Forever.Conflict("Encounter item link",itemID,id,itemID)
        return
    end
    local client=ns.API.Client()
    if not client.supported or not positive(tonumber(client.build)) then return end
    local instance
    if type(GetInstanceInfo)=="function" then
        local _,kind,_,_,_,_,_,map=GetInstanceInfo()
        map=ns.Safe(map)
        if ns.Safe(kind)=="raid" and positive(map) then
            for _,raid in ipairs(ns.Data.foreverRaids or {}) do
                if raid.instanceID~=map and raidBoss(raid,id) then
                    ns.Forever.Conflict("Raid loot instance",id,raid.instanceID,map)
                    return
                end
                if raid.instanceID==map then instance=map end
            end
        end
    end
    -- Keep an unmatched event in History, such as a new boss with no
    -- journal row. It cannot populate another encounter or the trash list.
    local r=record(id);if not r then return end
    local key=instance and table.concat({instance,client.build,link},":") or link
    local item=r.loot[key]
    if not item then
        local count=0;for _ in pairs(r.loot) do count=count+1 end
        if count>=80 then return end
        item={id=itemID,link=link,count=0};r.loot[key]=item
    end
    item.count=item.count+quantity;item.observed=now()
    if instance then
        item.foreverRaid=instance
        item.observedBuild=client.build
    end
    -- This event may report group loot. It never proves that this player owns the item.
    ns.After("encounterHistory",function() ns.Emit("STATE_CHANGED","encounters") end)
end
-- Saved reports remain in character history. Only a current, complete
-- event identity may enter the raid browser as a read-only reference.
local function raidReferences(d,boss,countOnly,includeJournal,includeListed)
    local rows,seen,best={},{},{}
    if not D.CurrentRaidIdentity(d,boss) then return rows end
    local build=tonumber(ns.API.Client().build)
    if not includeListed then for _,item in ipairs(boss.loot or {}) do seen[item.id]=true end end
    local function collect(char)
        local history=type(char)=="table" and type(char.encounters)=="table" and char.encounters[boss.eventID]
        if type(history)~="table" or type(history.loot)~="table" then return end
        for _,entry in pairs(history.loot) do
            if type(entry)=="table" and entry.foreverRaid==d.instanceID and tonumber(entry.observedBuild)==build
                and positive(entry.id) and positive(entry.count) and D.LootLinkMatches(entry.id,entry.link)
                and not seen[entry.id] then
                local previous=best[entry.id]
                if not previous or (tonumber(entry.observed) or 0)>(tonumber(previous.observed) or 0) then
                    best[entry.id]=entry
                end
            end
        end
    end
    collect(ns.char)
    for _,char in pairs(ns.db and ns.db.characters or {}) do
        if char~=ns.char then collect(char) end
    end
    local journal=includeJournal and D.RaidJournalResult and D.RaidJournalResult(d,boss)
    for id,entry in pairs(journal and journal.items or {}) do
        if not seen[id] and not best[id] then best[id]=entry end
    end
    for id,entry in pairs(best) do
        if countOnly then rows[#rows+1]=id
        else
            local info=ns.Forever.Item(entry.link or id)
            local group=entry.foreverRaid~=nil
            local native=journal and journal.items[id]~=nil or false
            local origin=group and (native and "Group drop and client journal" or "Group drop") or "Client journal"
            rows[#rows+1]={id=id,link=entry.link,info=info,name=info and info.name or entry.name or "Item #"..id,
                dungeon=d.key,boss=boss.name,bossKey=boss.id,sourceKind="raid",sourceKnown=false,
                eventID=boss.eventID,groupDrop=group,nativeJournal=native,
                ruleset="forever",observedBuild=build,observedAt=entry.observed,
                provenance=origin.." / event "..boss.eventID.." / build "..build,
                source=d.name.." - "..boss.name.." - "..origin,referenceOnly=true,actionable=false}
        end
    end
    if countOnly then table.sort(rows) else table.sort(rows,function(a,b) return a.id<b.id end) end
    return rows
end
function D.ObservedRaidDrops(d,boss,countOnly)
    return raidReferences(d,boss,countOnly,false)
end
function D.RaidEvidence(d,boss,countOnly)
    return raidReferences(d,boss,countOnly,true)
end
-- Selected encounter only. The report contains no character names,
-- account identifiers, item links, or records from unrelated raids.
function D.RaidReport(d,boss)
    local build=ns.API.Client().build
    local lines={d.name.." - "..boss.name,
        "Forever build "..tostring(build)..", instance "..d.instanceID..", event "..boss.eventID}
    if boss.eventName and boss.eventName~=boss.name then lines[#lines+1]="Event name - "..boss.eventName end
    if not D.CurrentRaidIdentity(d,boss) then
        lines[#lines+1]="Encounter mapping unavailable for this build."
        return table.concat(lines,"\n")
    end
    local scan=D.RaidJournalResult(d,boss)
    lines[#lines+1]="Published entries - "..#boss.loot
    lines[#lines+1]=scan and ("Journal encounter "..scan.journalBoss..", difficulty "..tostring(scan.difficulty or "?")
        ..", matching items "..scan.count) or "No client journal check for this encounter in this session."
    lines[#lines+1]="Source,build,instance,event,item"
    local rows=raidReferences(d,boss,false,true,true)
    for _,row in ipairs(rows) do
        local ids=table.concat({build,d.instanceID,boss.eventID,row.id},",")
        if row.groupDrop then lines[#lines+1]="group,"..ids end
        if row.nativeJournal then lines[#lines+1]="journal,"..ids end
    end
    if #rows==0 then lines[#lines+1]="No matching evidence yet." end
    return table.concat(lines,"\n")
end
function D.Note(d,e,text)
    ns.char.encounterNotes=ns.char.encounterNotes or {}
    local key=d.slug..":"..e.id
    if text~=nil then ns.char.encounterNotes[key]=text~="" and text:sub(1,1500) or nil end
    return ns.char.encounterNotes[key]
end
ns.On("ENCOUNTER_END",D.RecordEnd)
ns.On("ENCOUNTER_LOOT_RECEIVED",D.RecordLoot)
