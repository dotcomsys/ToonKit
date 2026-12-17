local addonName, ns = ...
local D={}; ns.Journal=D
local aliases={
    ["lower-blackrock-spire"]="blackrock-spire",["upper-blackrock-spire"]="blackrock-spire",
    ["scarlet-monastery-graveyard"]="scarlet-monastery",["scarlet-monastery-library"]="scarlet-monastery",
    ["scarlet-monastery-armory"]="scarlet-monastery",["scarlet-monastery-cathedral"]="scarlet-monastery",
    ["dire-maul-east"]="dire-maul",["dire-maul-north"]="dire-maul",["dire-maul-west"]="dire-maul",
    ["the-hall-of-thanes"]="hall-of-thanes", ["stormwind-stockade"]="the-stockade",
    ["city-of-dalaran"]="dalaran", ["excavation-site-wetlands"]="excavation-site",
    ["blackrock-spire-lower"]="lower-blackrock-spire", ["blackrock-spire-upper"]="upper-blackrock-spire",
    ["sunken-temple"]="the-temple-of-atal-hakkar", ["zulfarrak"]="zul-farrak",
}
local function normalized(name) return (name or ""):lower():gsub("^the ",""):gsub("[^%w]","") end
-- The source journal puts Greenskin before the encounter guarding the
-- gangplank. Miner Johnson is on the approach to Sneed's room.
local deadmines={[2741]=0,[3676]=500,[-642]=900,[2742]=1000,[2743]=2000,[2745]=3000,[2744]=4000,[2746]=5000,[2747]=6000}
local function orderEncounters(dungeon)
    local wings,byWing={},{}
    for index,boss in ipairs(dungeon.encounters or {}) do
        local wing=boss.wing or dungeon.name
        if not byWing[wing] then
            byWing[wing]={}
            wings[#wings+1]=byWing[wing]
        end
        local ranks=boss.instanceID==36 and deadmines or ns.Data.encounterOrder[boss.instanceID or dungeon.instanceID]
        local rows=byWing[wing]
        rows[#rows+1]={boss=boss,original=index,rank=ranks and ranks[boss.id] or math.huge}
    end
    local ordered={}
    for _,wing in ipairs(wings) do
        table.sort(wing,function(a,b)
            if a.rank~=b.rank then return a.rank<b.rank end
            return a.original<b.original
        end)
        for _,row in ipairs(wing) do ordered[#ordered+1]=row.boss end
    end
    dungeon.encounters=ordered
end
local questClasses={"WARRIOR","PALADIN","HUNTER","ROGUE","PRIEST",false,"SHAMAN","MAGE","WARLOCK",false,"DRUID"}
function D.QuestRestrictions(quest)
    local meta=ns.Forever.Quest(quest.id)
    local faction=quest.faction or quest.side
    if type(faction)=="string" then faction=faction:lower() end
    if faction~="alliance" and faction~="horde" then faction=meta and ns.Rules.QuestFaction(meta.races) end
    local classes={}
    if type(quest.class)=="string" then classes[1]=quest.class:upper()
    elseif type(quest.classes)=="table" and #quest.classes>0 then
        for _,class in ipairs(quest.classes) do
            local token=type(class)=="number" and questClasses[class] or type(class)=="string" and class:upper()
            if token then classes[#classes+1]=token end
        end
    elseif meta and (meta.classes or 0)>0 then
        for id,token in ipairs(questClasses) do if token and ns.Rules.MaskAllows(meta.classes,id) then classes[#classes+1]=token end end
    end
    return faction,classes,meta
end
function D.QuestAccess(quest)
    local faction,classes,meta=D.QuestRestrictions(quest)
    if faction and faction~=(ns.State.faction or ""):lower() then return false,"Other faction" end
    if #classes>0 then
        local match=false
        for _,class in ipairs(classes) do if class==ns.State.class then match=true;break end end
        if not match then return false,"Other class" end
    end
    if meta and not ns.Rules.QuestRaceAllowed(meta.races) then
        return false,"Other race"
    end
    return ns.Rules.Available(quest,false)
end
function D.Entries()
    if D.entries then return D.entries end
    local questDungeons=ns.Data.dungeons or {}
    local entries,used={},{}
    for _,catalog in ipairs(ns.Data.journals or {}) do if ns.Rules.ForeverContent(catalog) then
        local d=ns.Copy(catalog); d.slug=aliases[d.key] or d.key
        if ns.Data.journals==ns.Data.liveForever.journals and d.foreverLive==true then
            d.ruleset="forever";d.catalogRevision=ns.Data.liveForever.revision
        end
        for _,boss in ipairs(d.encounters or {}) do
            local key=d.key..":"..(boss.wing or d.name)..":"..tostring(boss.id)
            local extra=ns.Data.dungeonBossLoot[key]
            if extra or #(boss.loot or {})>1 then
                local seen={}
                local original=boss.loot or {}
                boss.loot={}
                local function merge(item)
                    local existing=seen[item.id]
                    if not existing then
                        boss.loot[#boss.loot+1]=item;seen[item.id]=item
                    else
                        existing.alsoListed=existing.alsoListed or {}
                        existing.alsoListed[#existing.alsoListed+1]=item
                        if existing.name and item.name and existing.name~=item.name then
                            existing.referenceOnly=true
                            ns.Forever.Conflict("Loot",key.."/"..item.id,existing,item)
                        end
                    end
                end
                for _,item in ipairs(original) do merge(item) end
                for _,item in ipairs(extra or {}) do merge(ns.Copy(item)) end
            end
        end
        orderEncounters(d)
        local questSource
        if d.key=="stratholme" then
            local merged={slug="stratholme",name=d.name,min=d.min,max=d.max,classic=true,alliance={},horde={}}
            local seen={}
            for _,q in ipairs(questDungeons) do if ns.Rules.ForeverContent(q) and (q.slug=="stratholme-live" or q.slug=="stratholme-undead") then
                used[q.slug]=true
                for _,entry in ipairs(q) do if not seen[entry.id] then seen[entry.id]=true; merged[#merged+1]=entry end end
                for _,side in ipairs({"alliance","horde"}) do for _,note in ipairs(q[side] or {}) do merged[side][#merged[side]+1]=note end end
                if not q.classic then merged.classic=false end
            end end
            if #merged>0 then questSource=merged end
        end
        for _,q in ipairs(questDungeons) do
            if ns.Rules.ForeverContent(q) and not questSource and (q.slug==d.slug or normalized(q.name)==normalized(d.name)) then questSource=q; break end
        end
        if questSource then
            d.slug=questSource.slug; d.questSource=questSource; used[questSource.slug]=true
            d.min=d.min or questSource.min; d.max=d.max or questSource.max; d.zone=questSource.zone
        end
        d.min=d.min or d.required or 60; d.max=d.max or 60; d.required=d.required or d.min
        if not d.zone and d.zoneMap then local m=ns.Forever.Zone(d.zoneMap); d.zone=m and ns.Safe(m.name) end
        d.hasLoot=false; for _,e in ipairs(d.encounters or {}) do if #e.loot>0 then d.hasLoot=true; break end end
        entries[#entries+1]=d
    end end
    for _,q in ipairs(questDungeons) do if ns.Rules.ForeverContent(q) and not used[q.slug] then
        entries[#entries+1]={slug=q.slug,name=q.name,min=q.min,max=q.max,required=q.min,zone=q.zone,questSource=q,
            encounters={},hasLoot=false,betaListed=false,source="WoW Forever Builds quest reference (MIT)"}
    end end
    table.sort(entries,function(a,b) if a.min~=b.min then return a.min<b.min end; return a.name<b.name end)
    D.entries=entries; return entries
end
function D.Get(slug)
    if type(slug)~="string" then return end
    if slug=="stratholme-live" or slug=="stratholme-undead" then slug="stratholme" end
    local target=aliases[slug] or slug
    for _,d in ipairs(D.Entries()) do if d.slug==target or d.key==slug or aliases[d.key]==target then return d end end
end
function D.SourceAllowed(d,item)
    if d.announcement or d.nativeOnly then return false,"Journal details are not available for this entry" end
    if d.foreverLive~=true or not ns.Rules.ForeverContent(d) or d.referenceOnly or d.reference then return false,"Forever acquisition not confirmed" end
    if d.required>ns.Rules.Cap() then return false,"Above active content cap" end
    if d.required>ns.State.level then
        if d.entryLevelUnknown then return false,"Entry level unknown - suggested "..d.min.."+" end
        return false,"Requires level "..d.required
    end
    if item then
        if not ns.Forever.ListedDrop(d,item) then return false,"Unverified loot association" end
        local access=ns.Forever.Acquisition(item,nil,d)
        return access.reachable,access.reason
    end
    return true
end
function D.Trash(d)
    if not d.trash then
        d.trash={name="Trash Loot",loot=ns.Data.dungeonTrash[d.key or d.slug] or {},trash=true}
    end
    return d.trash
end
function D.LootGroup(d,index)
    if index==0 then return D.Trash(d) end
    return (d.encounters or {})[index or 1]
end
-- Both the paged equipment scan and the journal build this exact source
-- before querying native item information. Keep cache misses browsable.
function D.DropSource(d,e,item)
    local listed=ns.Forever.ListedDrop(d,item)
    local raid=d.kind=="raid" or d.isRaid==true or d.raid==true
    local name=d.name..": "..e.name
    if e.trash and item.wing and item.wing~="" and item.wing~=d.name then name=name.." - "..item.wing end
    return {id=item.id,source=name,dungeon=d.slug or d.key,sourceKind=raid and "raid" or "dungeon",
        boss=e.name,bossKey=e.id or e.eventID,trash=e.trash,wing=item.wing,catalog=true,
        required=math.max(d.required or d.min or 0,item.required or 0,item.req or 0),
        class=item.class,classes=item.classes,only=item.only,faction=item.faction or item.side,races=item.races,
        sourceKnown=listed,referenceOnly=not listed,foreverLive=d.foreverLive==true,corroborated=item.corroborated,
        provenance=item.provenance,availability=item.availability,verifiedBuild=item.verifiedBuild,observedBuild=item.observedBuild,
        acquisitionConfirmed=ns.Forever.Current(item),catalogRevision=d.catalogRevision,ruleset=d.ruleset,alsoListed=item.alsoListed}
end
function D.Drops(d,query,encounter)
    local drops={}; query=(query or ""):lower()
    local encounters={}
    if encounter then encounters[1]=encounter
    else
        for _,boss in ipairs(d.encounters or {}) do encounters[#encounters+1]=boss end
        local trash=D.Trash(d)
        if #trash.loot>0 then encounters[#encounters+1]=trash end
    end
    for _,e in ipairs(encounters or {}) do
        for _,item in ipairs(ns.Rules.ForeverContent(e) and e.loot or {}) do if ns.Rules.ForeverContent(item) then
            local info=ns.API.Item(item.id,encounter==nil)
            local name=(info and info.name) or item.name or ("Item #"..item.id)
            if query=="" or (name.." "..e.name.." "..item.id):lower():find(query,1,true) then
                local allowed,reason=D.SourceAllowed(d,item)
                if not info then allowed=false; reason="Item data not yet available" end
                local applies,restriction=ns.Forever.Restrictions(item)
                if not applies then allowed=false;reason=restriction end
                if info and info.required and info.required>math.min(ns.State.level,ns.Rules.Cap()) then allowed=false; reason="Requires level "..info.required end
                if info and ns.Data.equipSlots[info.equip] then
                    local usable,eligibility=ns.Forever.Equip(item.id,info)
                    if usable~=true then allowed=false; reason=eligibility end
                end
                local row=D.DropSource(d,e,item)
                row.info=info;row.name=name;row.link=info and info.link;row.encounter=e
                row.required=math.max(row.required,info and info.required or 0)
                row.actionable=allowed;row.reason=reason;row.live=(ns.State.owned[item.id] or 0)>0
                drops[#drops+1]=row
            end
        end end
    end
    return drops
end
function D.GearCandidates()
    local out={}
    for _,d in ipairs(D.Entries()) do
        if d.required<=ns.Rules.Cap() then
            for _,r in ipairs(D.Drops(d)) do if r.info and ns.Data.equipSlots[r.info.equip] then out[#out+1]=r end end
        end
    end
    return out
end
function D.HuntCount(d)
    local count=0
    for id,target in pairs(ns.char.farming or {}) do
        local source=target.dungeon and D.Get(target.dungeon)
        if source and source.slug==d.slug and not target.obtained and (ns.State.owned[id] or 0)==0 then count=count+1 end
    end
    return count
end
local function searchDungeon(d,query,add,includeQuests)
    local number=tonumber(query)
    local function matches(name,id)
        if number then return number==id end
        return type(name)=="string" and name:lower():find(query,1,true)~=nil
    end
    if matches(d.name.." "..(d.zone or "")) and add({kind="dungeon",name=d.name}) then return end
    if includeQuests then
        for _,quest in ipairs(d.questSource or {}) do
            if not quest.classic and matches(quest.title,quest.id)
                and add({kind="quest",name=quest.title,quest=quest.id,record=quest}) then return end
        end
    end
    local encounters=d.encounters or {}
    for index=0,#encounters do
        local boss=index==0 and D.Trash(d) or encounters[index]
        if (matches(boss.name,boss.eventID) or matches(boss.eventName,boss.npc))
            and add({kind=boss.trash and "trash" or "boss",name=boss.name,boss=index}) then return end
        for _,item in ipairs(boss.loot or {}) do
            local cached=ns.API.itemCache and ns.API.itemCache[item.id]
            local name=cached and cached.info and cached.info.name or item.name or ""
            if (matches(name,item.id) or not number and matches(item.name))
                and add({kind="item",name=name~="" and name or "Item #"..item.id,boss=index,item=item.id,bossName=boss.name}) then return end
        end
        if d.kind=="raid" and boss.eventID and D.RaidEvidence and ns.char then
            for _,id in ipairs(D.RaidEvidence(d,boss,true)) do
                local cached=ns.API.itemCache and ns.API.itemCache[id]
                local name=cached and cached.info and cached.info.name or "Item #"..id
                if matches(name,id) and add({kind="item",name=name.." (raid evidence)",boss=index,item=id,bossName=boss.name,observed=true}) then return end
            end
        end
    end
end
function D.SearchMatch(d,query)
    local result
    searchDungeon(d,(query or ""):lower(),function(match) result=match;return true end,false)
    return result
end
function D.Search(query,limit)
    local rows,total={},0
    limit=limit or 100
    query=(query or ""):lower():match("^%s*(.-)%s*$")
    if query=="" then return rows,total end
    local itemID,questID=query:match("item:(%d+)"),query:match("quest:(%d+)")
    query=itemID or questID or query
    for _,d in ipairs(D.Entries()) do
        searchDungeon(d,query,function(match)
            if itemID and match.kind~="item" or questID and match.kind~="quest" then return end
            total=total+1
            if #rows<limit then match.dungeon=d;rows[#rows+1]=match end
        end,true)
    end
    return rows,total
end

-- Filtering is presentation only; it never promotes a reference drop to an
-- actionable acquisition or hides uncached items from the default catalog.
function D.MatchesLoot(record,filter)
    filter=filter or {}
    if filter.usable and (not record.info or ns.API.ItemEligibility(record.id,record.info)~=true) then return false end
    if filter.slot then
        local matches=false
        for _,slot in ipairs(record.info and ns.Data.equipSlots[record.info.equip] or {}) do if slot==filter.slot then matches=true end end
        if not matches then return false end
    end
    local owned=(ns.State.owned[record.id] or 0)>0
    if filter.ownership=="missing" and owned or filter.ownership=="owned" and not owned then return false end
    if filter.ownership=="tracked" and not ns.char.farming[record.id] then return false end
    return true
end
