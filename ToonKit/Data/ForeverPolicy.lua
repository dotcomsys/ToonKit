local addonName, ns = ...
-- Only current authored Forever records enter the live dungeon/collection catalog.
local live=ns.Data.liveForever
if live then
    ns.Data.journals=live.journals
    ns.Data.dungeons=live.dungeons
    -- Supplement only documented fields. The original Spyglass export
    -- and EverythingQuests snapshot remain independent offline inputs.
    local evidence=ns.Data.editorial.quests
    local support=ns.Data.questSupport
    for _,group in ipairs(live.dungeons) do
        for _,q in ipairs(group) do
            local fact=evidence[q.id]
            if fact and q.foreverLive and q.turnIn==fact.returnNPC and (not fact.requires or q.needsId==fact.requires) then
                if fact.choices and fact.names and #fact.choices==#fact.names
                    and #(q.choice or {})==0 and #(q.rewards or {})==0 then
                    q.choice={}
                    for i,id in ipairs(fact.choices) do q.choice[i]={id=id,name=fact.names[i]} end
                end
                if fact.choices and #fact.choices==#(q.choice or {}) then
                    local verified=true
                    for i,id in ipairs(fact.choices) do
                        if q.choice[i].id~=id then verified=false end
                    end
                    if not verified then
                        ns.Forever.Conflict("Quest choices",q.id,q.choice,fact.choices)
                    else
                        q.rewardLayoutUnknown=false
                        q.rewardSource=ns.Data.editorial.pages[fact.page].url
                    end
                end
                if support and not support.meta[q.id] and q.side=="both" and not q.class then
                    support.meta[q.id]={name=q.title,min=q.req,level=q.level,preAll=ns.Copy(q.prerequisites or {}),
                        source=q.source,revision=q.revision}
                end
            end
        end
    end
    -- Spyglass files this chain with its final arena step. Split the
    -- Athenaeum visits by their actual hand-in while keeping the raw export.
    local lists,bySlug={},{}
    for i,group in ipairs(live.dungeons) do
        lists[i]=group
        if group.slug then bySlug[group.slug]=i end
    end
    local from,to=bySlug["blackrock-depths"],bySlug["dire-maul"]
    if from and to then
        local function copyGroup(group)
            local copy={}
            for key,value in pairs(group) do copy[key]=value end
            return copy
        end
        local origin,target=copyGroup(lists[from]),copyGroup(lists[to])
        local ids={}
        for _,q in ipairs(target) do ids[q.id]=true end
        local insert=#target+1
        for i=#origin,1,-1 do
            local q=origin[i]
            local place=q.turnInAt and q.turnInAt.place
            if (q.id==8948 or q.id==8949 or q.id==8950) and q.foreverLive and q.turnIn=="Falrin Treeshaper"
                and type(place)=="string" and place:find("Dire Maul",1,true) and not ids[q.id] then
                table.insert(target,insert,table.remove(origin,i))
                ids[q.id]=true
            end
        end
        lists[from],lists[to]=origin,target
        ns.Data.dungeons=lists
    end
    local books={}
    for _,record in ipairs(ns.Data.collections or {}) do
        local quest=live.bookQuests[record.item]
        if quest and live.donationQuests[quest] then
            record.quest=quest;record.foreverLive=true;record.referenceOnly=false
            record.source="Library Guide Forever + ATT Forever (MIT)"
            if record.item==210177 then record.x=nil;record.y=nil;record.locations={};record.detail="Pickup coordinates disputed; no precise destination offered." end
            books[#books+1]=record
        end
    end
    ns.Data.collections=books
end
-- Old trees, effects and Legacy facts cannot masquerade as current native data.
-- Original licensed snapshots remain in corresponding-source inputs for reproduction.
ns.Data.talents={}
ns.Data.talentSpells={}
ns.Data.talentEffects={}
ns.Data.effects={}
ns.Data.referenceBuilds={}
ns.Data.referenceTalents={}

ns.Data.gearProfiles=nil
ns.Data.firstTalentLevel=10

ns.Data.effectCoverage={}

-- Forever Theramore contacts move between quest phases. Keep objective and
-- return locations separate from the next pickup.
local inn={map=1445,x=66.2,y=45.1,place="Sully McCleary, inside the Theramore inn"}
local graveyard={map=1445,x=63.4,y=42.4,place="Sully McCleary, at the graveyard west of Theramore"}
ns.Data.alcazContacts={
    [95194]={complete=inn,turnin=inn},
    [95196]={accept=inn,complete=graveyard,turnin=graveyard},
    [95198]={complete={map=1445}},
    [95262]={accept=graveyard},
    [96381]={accept=graveyard,turnin=graveyard},
}
for _,dungeon in ipairs(ns.Data.dungeons or {}) do if dungeon.slug=="alcaz-prison" then
    for _,quest in ipairs(dungeon) do
        local contact=ns.Data.alcazContacts[quest.id]
        if contact then
            quest.startAt=contact.accept or quest.startAt
            quest.turnInAt=contact.turnin or quest.turnInAt
            quest.objectiveAt=contact.complete
        end
    end
    break
end end

-- Forever player-reported quest reward, corroborated by the pinned
-- Forever quest comparison export. Preserve it as an association only.
local support=ns.Data.questSupport
-- Horde Elemental Aid follows an Air Totem quest. Orgrimmar, Thunder Bluff
-- and the Windshaper pickup are alternatives for that same unlock.
-- https://www.wowhead.com/forever/quest=79360/elemental-aid
-- https://bindonforever.com/quest/79360
local airTotemChoices={
    {1531,"Call of Air (Orgrimmar)"},
    {1532,"Call of Air (Thunder Bluff)"},
    {96136,"Call of Air (Alaana Stormwalker)"},
}
if support and support.meta and support.meta[79360] then
    local elementalAid=support.meta[79360]
    elementalAid.pre={};elementalAid.preAll={};elementalAid.correctedPrerequisites=true
    for _,choice in ipairs(airTotemChoices) do
        local id,label=unpack(choice)
        elementalAid.pre[#elementalAid.pre+1]=id
        local branch=support.meta[id]
        if branch then
            branch.variantName=label;branch.excl={};branch.equivalentUnlock=true
            for _,other in ipairs(airTotemChoices) do
                if other[1]~=id then branch.excl[#branch.excl+1]=other[1] end
            end
        end
    end
end
if support and support.quests and not support.quests[94435] then
    support.quests[94435]={name="A Lesson in Divinity",items={},rewards={6866},
        source="https://guide.wow4ever.se/en/quests/94435"}
end
