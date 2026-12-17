local addonName, ns = ...
-- Lookup is deliberately separate from permission to recommend an action.
-- Bound tables retain their source rows. Native state is never snapshotted here.
local F={conflicts={},limits={},sources=ns.Data.sourceIndex}
ns.Forever=F
local data=ns.Data
local function text(v) return type(v)=="string" and v:find("%S")~=nil end
function F.Conflict(domain,key,a,b)
    local id=domain.." / "..tostring(key)
    if not F.conflicts[id] then F.conflicts[id]={first=a,other=b} end
end
function F.Limit(reason)
    F.limits[reason]=true
end
local function sameBuild(left,right)
    left,right=tonumber(left),tonumber(right)
    return left~=nil and left>0 and left==math.floor(left) and left==right
end
function F.Current(record)
    local client=ns.API.Client()
    return client.supported and type(record)=="table" and not record.classic and not record.referenceOnly and not record.reference
        and record.ruleset=="forever" and text(record.provenance or record.source)
        and record.availability=="confirmed" and sameBuild(record.verifiedBuild,client.build)
        and (record.observedBuild==nil or sameBuild(record.observedBuild,client.build)) or false
end
function F.Quest(id)
    local support=data.questSupport
    if support and id then return support.meta[id],support.quests[id] end
end
function F.BuildMatches(snapshot)
    local client=ns.API.Client()
    -- Rules loads after this module. A legacy snapshot with no explicit
    -- edition inherits its Forever context, but conflicting labels never do.
    return client.supported and type(snapshot)=="table" and not snapshot.classic
        and (snapshot.ruleset==nil or snapshot.ruleset=="forever")
        and not snapshot.referenceOnly and not snapshot.reference
        and sameBuild(snapshot.build,client.build) or false
end
-- Keep pickup restrictions identical in the guide, map and inventory.
-- A route's explicit prerequisite overrides are handled by Journey.
function F.PickupRestriction(id,ceiling)
    local m=F.Quest(id)
    local J,R=ns.Journey,ns.GearRequirements
    if not m or J.OnQuest(id) then return end
    if (m.min or 0)>math.min(ns.Rules.Cap(),ceiling or ns.State.level) then return "Requires level "..m.min end
    if not ns.Rules.MaskAllows(m.classes,ns.State.classID) or not ns.Rules.QuestRaceAllowed(m.races) then
        return "The quest restrictions exclude this character."
    end
    if m.chain and (J.OnQuest(m.chain) or J.QuestDone(m.chain)) then return "The next quest in this chain is already active or complete." end
    if m.parent and not J.OnQuest(m.parent) then
        return J.QuestDone(m.parent) and "The parent quest was already turned in." or "Accept the parent quest first."
    end
    for _,q in ipairs(m.excl or {}) do
        if J.OnQuest(q) or J.QuestDone(q) then return "An alternative quest branch was selected" end
    end
    if not R and (m.skill or m.minRep or m.maxRep) then return "Quest requirements unavailable" end
    if m.skill then
        local name,met=R.Skill(m.skill)
        if met~=true then return "Check profession - "..name end
    end
    if m.minRep then
        local name,met=R.Reputation(m.minRep,true)
        if met~=true then return "Check minimum reputation - "..name end
    end
    if m.maxRep then
        local name,met=R.Reputation(m.maxRep,false)
        if met~=true then return "Check maximum reputation - "..name end
    end
end
-- Evaluate one source, never merge the evidence of two items/variants.
-- At the cap this is planning eligibility, not current possession or use.
function F.Acquisition(item,ceiling,dungeon)
    local level=math.min(ceiling or ns.State.level,ns.Rules.Cap())
    local a={reachable=false,listed=false,level=level,owned=false}
    local function stop(reason) a.reason=reason;return a end
    if not item or not ns.Rules.ForeverContent(item) then return stop("Outside Forever") end
    if type(item.id)~="number" or item.id<1 then return stop("Unknown item") end
    a.owned=item.owned==true or ((ns.State.owned or {})[item.id] or 0)>0
    local listing=data.editorial and data.editorial.listing and data.editorial.listing[item.id]
    a.required=math.max(item.required or 0,item.req or 0,item.min or 0,listing and listing.requires or 0)
    local current=F.Current(item)
    a.listed=item.sourceKnown==true and text(item.provenance) or current or item.nativeReward==true
    if not ns.API.Client().supported then return stop("Check Forever client build") end
    local allowed,reason=F.Restrictions(item)
    if not allowed then return stop(reason) end
    if item.only and item.only~=ns.State.class then return stop("Other class") end
    if item.verifiedBuild and not current or item.observedBuild and not sameBuild(item.observedBuild,ns.API.Client().build) then
        return stop("Different client build")
    end
    if item.referenceOnly or item.reference or not a.listed or item.sourceKnown==false then return stop("Source reference") end
    if item.dungeon or dungeon then
        local d=dungeon or ns.Journal.Get(item.dungeon)
        if not d or not d.foreverLive or d.announcement or d.nativeOnly or not ns.Rules.ForeverContent(d)
            or d.referenceOnly or d.reference then return stop("Check instance access") end
        if dungeon and item.dungeon and item.dungeon~=d.slug and item.dungeon~=d.key
            and ns.Journal.Get(item.dungeon)~=d then return stop("Different instance") end
        if d.entryLevelUnknown and level<(d.min or 0) then return stop("Entry level unknown - suggested "..d.min.."+") end
        a.required=math.max(a.required,d.required or d.min or 0)
    end
    if a.required>level then return stop("Requires level "..a.required) end
    if item.quest and not item.nativeReward then
        local J=ns.Journey
        if J.QuestDone(item.quest) then return stop("Quest already completed") end
        if not J.OnQuest(item.quest) then
            if not F.Quest(item.quest) then return stop("Quest requirements unknown") end
            local blocked=F.PickupRestriction(item.quest,level)
            if blocked then return stop(blocked) end
            a.missing=J.MissingPrerequisites({quest=item.quest})
            if a.missing[1] then
                local meta=F.Quest(a.missing[1])
                return stop(meta and meta.name and ("Complete "..meta.name.." first") or "Prerequisite quest required")
            end
        end
    elseif item.sourceKind=="quest" and not item.nativeReward then return stop("Reward quest unknown") end
    a.reachable=true
    return a
end
function F.DungeonReward(q,reward,dungeon,kind)
    local known=q.foreverLive==true and not q.rewardLayoutUnknown
    return {id=reward.id,name=reward.name,quest=q.id,dungeon=dungeon,sourceKind="quest",
        source=q.title.." - Quest reward",rewardType=known and kind or "listed",
        faction=q.side,classes=q.class and {q.class} or q.classes,races=q.races,required=q.req,
        foreverLive=q.foreverLive,sourceKnown=known,referenceOnly=not known,provenance=q.rewardSource or q.source,
        requirements=not known and "Check the native quest panel for reward choices." or nil}
end
function F.GearSource(r,authored)
    if r.sourceKind~="quest" or not r.sourceKnown or F.Current(r) then return r end
    local fact=data.editorial and data.editorial.quests[r.quest]
    if fact and fact.names and fact.dungeon and (not r.dungeon or r.dungeon==fact.dungeon) then
        for _,id in ipairs(fact.choices or {}) do
            if id==r.id then
                local copy=ns.Copy(r)
                copy.dungeon=fact.dungeon;copy.rewardType="choice"
                return copy
            end
        end
    end
    -- Directly cited catalog rows are independent of the secondary reward index.
    if authored and text(r.provenance) then return r end
    local _,quest=F.Quest(r.quest)
    for _,id in ipairs(quest and quest.rewards or {}) do if id==r.id then return r end end
    local copy=ns.Copy(r)
    copy.sourceKnown=false;copy.referenceOnly=true
    return copy
end
function F.BagSource(id,link)
    return {id=id,link=link,source="In your bags",owned=true,live=true,ruleset="forever",
        availability="confirmed",verifiedBuild=ns.API.Client().build,provenance="Observed in player bags"}
end
function F.CopySource(dst,src)
    for _,k in ipairs({"quest","dungeon","boss","bossKey","class","classes","races","faction","side","only","source","sourceKind",
        "requirements","map","x","y","locations","sourceNPC","catalog","foreverLive","rewardType","referenceOnly","provenance",
        "availability","ruleset","sourceKnown","capSourceKnown","verifiedBuild","observedBuild","recipe","recipeSpell"}) do
        if type(src[k])=="table" then dst[k]=ns.Copy(src[k]) else dst[k]=src[k] end
    end
    if src.link then dst.link=src.link end
    dst.bossKey=dst.bossKey or src.encounter and src.encounter.id
    return dst
end
function F.CatalogGear(item,cap)
    return F.Acquisition(item,cap).reachable
end
function F.BookQuest(record)
    if record.availability=="native-character-confirmed" then return record.quest end
    local live=data.liveForever
    if not live or not record.item then return end
    local id=live.bookQuests[record.item]
    if id and live.donationQuests[id] and id==record.quest then return id end
    if id and id~=record.quest then F.Conflict("Book donation",record.item,id,record.quest) end
end
function F.Effects()
    local client=ns.API.Client()
    local snapshot=client.supported and (data.foreverAdviceFacts or {})[tostring(client.build)]
    if snapshot and tonumber(snapshot.build)==tonumber(client.build) then return snapshot end
end
function F.Material(id,info)
    local index=data.reagentRecipeIndex
    if info and (info.reagent or info.classID==7) then return true end
    if index and index.items and index.items[id] then
        return (index.native or F.BuildMatches(index)) and true or nil,"Catalog reagent"
    end
    return false
end
function F.Batch(spell,profession)
    local index=data.reagentRecipeIndex
    if not F.BuildMatches(index) or not index.batch then return end
    local ranks,_,excluded=F.Recipe(spell)
    if excluded then return false,"Excluded from Forever" end
    for line in pairs(ranks or {}) do
        local skill=index.skills[line]
        if skill and (not profession or skill.profession==profession) then
            if index.batch[spell]==false then return false,"Check alternative materials" end
            return index.batch[spell]
        end
    end
    if ranks then return false,"Profession mismatch" end
end
function F.Recipe(id)
    local index=data.reagentRecipeIndex
    return index and index.ranks[id],(data.recipeReferences or {})[id],
        index and index.excluded and index.excluded[id]==true or false
end
function F.Item(id,quiet) return ns.API.Item(id,quiet) end
function F.Spell(id) return ns.Safe(ns.API.Call("C_Spell","GetSpellInfo",id)) end
function F.Trees(class)
    if class==ns.State.class and ns.Talents.nativeDefinitions then return ns.Talents.Definitions(),"native" end
    local snapshot=data.talentGuideTrees[class]
    return snapshot and snapshot.trees,"reference"
end
function F.Floor(id)
    return data.floorFrames and data.floorFrames[id],data.floorRelief and data.floorRelief[id],
        data.floorDetails and data.floorDetails[id],data.dungeonFloorRoutes and data.dungeonFloorRoutes[id]
end
function F.Zone(id)
    if type(id)=="number" then return ns.Safe(ns.API.Call("C_Map","GetMapInfo",id)) end
end
function F.Point(map,x,y)
    return type(map)=="number" and map>0 and map<math.huge and map==math.floor(map)
        and type(x)=="number" and x>=0 and x<=1 and type(y)=="number" and y>=0 and y<=1
end
function F.Locations(record)
    local valid,seen={},{}
    if record.referenceOnly or not ns.Rules.ForeverContent(record) then return valid end
    local points=record.locations
    if not points or #points==0 then points=record.map and {{map=record.map,x=record.x,y=record.y,hint=record.hint}} or {} end
    for _,point in ipairs(points) do
        if F.Point(point.map,point.x,point.y) then
            local key=table.concat({point.map,point.x,point.y},":")
            if not seen[key] then valid[#valid+1]=point;seen[key]=true
            else F.Limit("Repeated location on a book record") end
        else F.Limit("Book location outside normalized map bounds") end
    end
    return valid
end
function F.Trainer(id,name)
    local position=(data.trainerRanks.positions or {})[id]
    local listed=data.professionTrainerPoints[name]
    if listed and id and listed[4] and listed[4]~=id then
        F.Conflict("Trainer ID",name,id,listed);listed=nil
    end
    local row=position or listed
    if not row then return end
    if not F.Point(row[1],row[2],row[3]) then F.Limit("Invalid trainer location");return end
    return {map=row[1],x=row[2],y=row[3],npc=id or listed[4],npcName=position and position[4] or name}
end
function F.FlightCatalog(side)
    return data.foreverTimes[side] or {},data.flightRoutes[side] or {}
end
function F.Endpoint(side,a,b)
    local rows=F.FlightCatalog(side)
    local r=rows[a] and rows[a][b]
    local function seconds(n) return type(n)=="number" and n>=5 and n<=3600 end
    if seconds(r) or type(r)=="table" and seconds(r[1]) and seconds(r[2]) and r[1]<=r[2] then return r end
    if r~=nil then F.Limit("Invalid endpoint timing") end
end
function F.Landing(id,side)
    local catalog=data.flightLandings
    if not catalog or tonumber(ns.API.Client().build)~=catalog.build then return end
    local p=catalog[id]
    if p and (p[4]==3 or side=="Horde" and p[4]==2 or side=="Alliance" and p[4]==1) then return p end
end
function F.Flight(side,sequence)
    local routes=data.flightRoutes[side]
    local seconds=routes and routes[sequence]
    if type(seconds)=="number" and seconds>=5 and seconds<=3600 then return seconds end
    if seconds~=nil then F.Limit("Invalid reported flight duration") end
end
-- The key is also the identity of older samples that predate the
-- redundant landing metadata. A missing stop list is never a direct leg.
function F.RideIdentity(key)
    if type(key)~="string" then return end
    local build,side,path=key:match("^(%d+):(%a+):([%d>]+)$")
    local unknown=not build
    if unknown then build,side,path=key:match("^unknown:(%d+):(%a+):(%d+>%d+)$") end
    if not build or (side~="Horde" and side~="Alliance") then return end
    local nodes={}
    for token in path:gmatch("%d+") do
        local id=tonumber(token)
        if not id or id<1 or id>2147483647 or id==nodes[#nodes] or #nodes>=65 then return end
        nodes[#nodes+1]=id
    end
    if #nodes<2 or nodes[1]==nodes[#nodes] or table.concat(nodes,">")~=path then return end
    return build,side,path,unknown,nodes
end
function F.Ride(key,r)
    local function duration(n) return type(n)=="number" and n>=5 and n<=3600 end
    if r==nil then return end
    local build,side,path,unknown,nodes=F.RideIdentity(key)
    if build and type(r)=="table" and not r.resumed and not r.synthetic and not r.simulated and not r.test
        and not r.estimate and not r.estimated and (r.note==nil or r.note=="landed") and not r.interrupted and type(r.count)=="number"
        and (r.build==nil or tostring(r.build)==build) and (r.side==nil or r.side==side)
        and (r.origin==nil or r.origin==nodes[1]) and (r.destination==nil or r.destination==nodes[#nodes])
        and (r.sequence==nil or not unknown and r.sequence==path)
        and r.count>=1 and r.count<math.huge and r.count==math.floor(r.count)
        and duration(r.seconds) and duration(r.low) and duration(r.high) and duration(r.last)
        and r.low<=r.last and r.last<=r.high and r.low<=r.seconds+.001 and r.seconds<=r.high+.001 then return r end
    F.Limit("Invalid flight samples retained outside timing estimates")
end
-- Preserve one-to-many associations. Event IDs, journal IDs and creature
-- IDs are different namespaces, even when their numeric values coincide.
function F.Encounters(domain,id)
    if not F.links then
        local links={event={},journal={},creature={},loot={}}
        local function insert(kind,key,row)
            if type(key)~="number" or key<=0 then return end
            local list=links[kind][key] or {}
            list[#list+1]=row;links[kind][key]=list
        end
        for _,d in ipairs(ns.Journal.Entries()) do
            local trash=ns.Journal.Trash(d)
            for _,item in ipairs(trash.loot or {}) do
                insert("loot",item.id,{dungeon=d,boss=trash,item=item})
            end
            for _,boss in ipairs(d.encounters or {}) do
                local row={dungeon=d,boss=boss}
                local mechanic=ns.Journal.Mechanics(d,boss)
                local event=mechanic and mechanic.encounterID
                if event and boss.eventID and event~=boss.eventID then
                    F.Conflict("Encounter",d.slug.."/"..boss.name,boss.eventID,event)
                else insert("event",boss.eventID or event,row) end
                insert("journal",boss.journalID or boss.id,row);insert("creature",boss.npc,row)
                for _,item in ipairs(boss.loot or {}) do
                    insert("loot",item.id,{dungeon=d,boss=boss,item=item})
                end
            end
        end
        F.links=links
    end
    return F.links[domain] and F.links[domain][id]
end
function F.ListedDrop(d,item)
    -- Explicit Forever parent and item evidence can establish a catalog
    -- association. It never establishes that the character can obtain it.
    return d and d.foreverLive==true and d.ruleset=="forever" and ns.Rules.ForeverContent(d)
        and item and ns.Rules.ForeverContent(item) and item.foreverLive==true
        and item.sourceKnown==true and text(item.provenance) and not item.referenceOnly or false
end
local function matches(values,id,token)
    if type(values)~="table" or not next(values) then return true end
    local function normalized(s) return type(s)=="string" and s:lower():gsub("[^%w]","") end
    for _,value in pairs(values) do
        if type(value)=="number" and value==id or type(value)=="string" and token and normalized(value)==normalized(token) then return true end
    end
    return false
end
function F.Restrictions(r)
    local s=ns.State
    if not ns.Rules.ForeverContent(r) then return false,"Outside Forever" end
    local side=r.faction or r.side
    if type(side)=="string" and side:lower()~="both" and side:lower()~=(s.faction or ""):lower() then return false,"Other faction" end
    if r.class and r.class~=s.class and r.class~=s.classID or not matches(r.classes,s.classID,s.class) then return false,"Other class" end
    if not matches(r.races,s.raceID,s.raceToken or s.race) then return false,"Other race" end
    return true
end
function F.Equip(id,info)
    if not info or info.requiredUnknown or type(info.required)~="number" then return nil,"Level requirement unknown" end
    if info.required>(ns.State.level or 0) then return false,"Requires level "..info.required end
    if not ns.Gear.ItemClassRaceAllowed(id) then return false,"Class or race restriction" end
    return ns.API.ItemEligibility(id,info)
end
function F.Upgrade(advice)
    if not advice or advice.kind~="upgrade" then return false end
    if advice.profileFallback or advice.effectsUnresolved or advice.effectsPending or advice.retry or advice.preview then
        F.Limit("Incomplete effects or fallback profile - estimate only")
        return false
    end
    return true
end
function F.Report(lines)
    local function count(t) local n=0;for _ in pairs(t or {}) do n=n+1 end;return n end
    local function add(s) lines[#lines+1]=s end
    local client=ns.API.Client()
    add("Forever sources "..F.sources.revision.." / client "..tostring(client.build))
    for _,row in ipairs(F.sources.sources) do
        local ids={}
        for _,rev in ipairs(row.revisions) do ids[#ids+1]=#rev==40 and rev:sub(1,10) or rev end
        add(row.name.." / "..row.count.." inputs / "..row.missing.." pending source review / "..(#ids>0 and table.concat(ids,", ") or "revision unknown"))
    end
    local function snapshot(name,build)
        add(name.." / "..tostring(build or "unknown")..(client.supported and build and tonumber(build)==tonumber(client.build) and " / matching build" or " / reference"))
    end
    snapshot("Journal",data.liveForever.sourceBuild)
    if data.distributionProfile then
        add("Recipe materials, skill gains and usability / live client")
        add("Polestar plans / learned reagent items "..count(data.reagentRecipeIndex.items))
    else
        snapshot("Recipes",data.reagentRecipeIndex.build)
        snapshot("Recipe difficulty",data.recipeThresholds.build)
        snapshot("Teaching items",data.recipeTeachingItems.build)
        snapshot("Equipment restrictions",data.proficiencyBuild)
        local effects=F.Effects()
        snapshot("Item effects",effects and effects.build)
    end
    snapshot("Flight locations",data.flightLandings.build)
    snapshot("Talent reference tree",70425)
    snapshot("Floor survey",data.surveyBuild)
    add("Quest metadata "..count(data.questSupport.meta).." / recipe spells "..count(data.reagentRecipeIndex.ranks).." / relief floors "..count(data.floorRelief))
    local guides,matched=0,0
    for class,rows in pairs(data.referenceBuilds) do
        guides=guides+#rows
        if class==ns.State.class then matched=#rows end
    end
    add("Published orders "..guides.." / current class "..matched.." / passing local plan checks "..#ns.Talents.Recommendations())
    add("Difficulty spells "..count(data.recipeThresholds.rows).." / excluded spell IDs "..count(data.reagentRecipeIndex.excluded))
    add("Manifest repeated paths "..F.sources.duplicates.." / different recorded hashes "..F.sources.conflicts)
    local unknownEntry=0
    for _,d in ipairs(data.liveForever.journals) do
        if d.entryLevelUnknown then unknownEntry=unknownEntry+1 end
    end
    add("Dungeon entry level unknown "..unknownEntry.." / suggested range used for planning")
    F.Encounters("event",0)
    add("Encounter keys / events "..count(F.links.event).." / journal "..count(F.links.journal)
        .." / creatures "..count(F.links.creature).." / distinct loot items "..count(F.links.loot))
    local gaps=0
    for _,paths in pairs(data.dungeonFloorRoutes or {}) do for _,path in ipairs(paths) do gaps=gaps+count(path.breaks) end end
    add("Open route markers "..gaps.." / verified joins "..(ns.DungeonModel.verifiedJoins or 0))
    local reviewed,candidates=0,0
    for _,door in ipairs(data.outdoorDoors) do
        if door.candidate then candidates=candidates+1 else reviewed=reviewed+1 end
    end
    add("Mapped openings "..reviewed.." / unconfirmed candidates "..candidates)
    for _,side in ipairs({"Horde","Alliance"}) do
        local directed={}
        for a,targets in pairs(data.foreverTimes[side]) do
            for b in pairs(targets) do directed[a..">"..b]=true end
        end
        for sequence in pairs(data.flightRoutes[side]) do
            directed[sequence:match("^%d+")..">"..sequence:match("%d+$")]=true
        end
        add(side.." / directed pairs "..count(directed).." / ordered flight timings "..count(data.flightRoutes[side]).." / personal rides "..#ns.Travel.AccountFlights(side))
    end
    add("Encountered conflicts "..count(F.conflicts).." / rejected registry duplicates "..count(ns.Registry.conflicts))
    for id in pairs(F.conflicts) do add("Conflict - "..id) end
    for reason in pairs(F.limits) do add("Limited - "..reason) end
end
