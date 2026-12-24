local addonName, ns = ...
local M,U,G=ns.Main,ns.UI,ns.Gear
local E={weightRevision=0};ns.EquipmentView=E
local function slotLabel(slot)
    local id,name=slot[1],slot[2]
    return id>=11 and id<=14 and (name.." "..(id%2==1 and "1" or "2")) or name
end
local slotNames={}
for _,slot in ipairs(ns.Data.slots) do slotNames[slot[1]]=slotLabel(slot) end
local sourceChoices={{"all","All sources"},{"owned","In your bags"},{"auction","BoE auctions"},{"quest","Quest rewards"},
    {"dungeon","Dungeon drops"},{"raid","Raid drops"},{"crafted","Crafted"},{"vendor","Vendors"},{"reputation","Reputation"},{"world","World drops"},{"rare","Rare drops"}}
local scopes={{"slots","My equipment"},{"leveling","Upgrades"},{"prebis","Pre-BiS"},{"bis","BiS"},{"classSets","Class sets"},{"raidTiers","Raid tiers"},{"available","Slot search"},
    {"active","Tracked"},{"completed","Completed"},{"trackedAll","All tracked items"},{"removed","Removed"},{"sets","Saved sets"}}
local resultFilters={{"all","All results"},{"confirmed","Ranked"},{"upgrade","Upgrades"},{"estimated","Estimates"},{"future","Future"},
    {"reference","Source unknown"},{"gated","Locked source"},{"ineligible","Ineligible"},{"offspec","Other builds"},{"unavailable","No score"},{"owned","Owned"}}
local function defaultScope() return "slots" end
local function choiceMenu(choices,current,width,title,choose)
    local items={}
    for _,choice in ipairs(choices) do
        items[#items+1]={value=choice[1],label=choice[2]}
    end
    local button=U.Cycle(M.body,items,current,width,choose)
    button.choiceTitle=title
    return button
end
local function matchingSource(item,filter)
    if not filter or filter=="all" then return item end
    if filter=="auction" then return ns.ItemComparison.AuctionCandidate(item) and item or nil end
    local function matches(source)
        if filter=="owned" then return source.inBags==true or source.source=="In your bags" end
        if filter=="quest" then return source.quest~=nil or source.sourceKind=="quest" end
        if filter=="dungeon" then return source.sourceKind~="raid" and (source.dungeon~=nil or source.sourceKind=="dungeon") end
        if filter=="reputation" then
            local quest=source.quest and ns.Forever.Quest(source.quest)
            return source.sourceKind=="reputation" or source.reputation or quest and (quest.minRep or quest.maxRep)
        end
        return source.sourceKind==filter
    end
    if matches(item) then return item end
    local best
    for _,source in pairs(item.alternatives or {}) do
        if matches(source) and (not best or source.source<best.source) then best=source end
    end
    return best
end
local function visible() return U.main and U.main:IsShown() and M.tab=="Character" and M.sub=="Equipment" end
function E.CatalogScope()
    return not E.scope or E.scope=="slots" or E.scope=="leveling" or E.scope=="prebis" or E.scope=="bis" or E.scope=="classSets" or E.scope=="raidTiers" or E.scope=="available"
end
local function available() return visible() and not M.gearRequirementRecord and not M.showWeights and E.CatalogScope() end
-- Only the current Equipment view may publish results. A click, navigation
-- or manual render replaces it, consuming any work already on screen.
local view,updateResults
local function refresh(immediate,force)
    if not visible() or not view then return end
    view.dirty=true
    if force then view.force=true end
    ns.After("equipmentResults",function()
        if not visible() or not view or not view.dirty or M.body~=view.parent then return end
        view.dirty=nil
        updateResults()
    end,immediate and .05 or .45)
end
-- SPELL_DATA_LOAD_RESULT can rebuild the native talent tables and profile
-- while gear is still loading. Compare the allocation, not table identity.
local function talentKey(profile)
    local T=ns.Talents
    local ranks={}
    for key,rank in pairs(T.actual or {}) do
        local node=T.nodes and T.nodes[key]
        ranks[#ranks+1]=table.concat({key,rank,node and node.spell or 0,node and node.effective or 0},"/")
    end
    table.sort(ranks)
    return table.concat({ns.char.nativeTalentIdentity or "",tostring(T.available),tostring(T.nativeDefinitions),
        T.mismatches or -1,table.concat(T.totals or {},","),table.concat(ranks,","),
        G.ProfileKey(profile),profile.gearSpec or "",profile.name or "",table.concat(profile.schools or {},","),
        tostring(profile.valid),tostring(profile.fallback),tostring(profile.stormstrikeKnown)},"|")
end
local function sameBuild(job)
    local profile=ns.SpecItemAdvice.Profile()
    if job.talents==ns.Talents.revision and job.automatic==profile then return true end
    if job.talentKey~=talentKey(profile) then return false end
    job.talents,job.automatic=ns.Talents.revision,profile
    return true
end
local function inventoryRevision()
    local S=ns.State
    if E.CatalogScope() and not M.gearRequirementRecord then return S.gearInventoryRevision or S.inventoryRevision end
    return S.inventoryRevision
end
function E.NeedsRefresh(kind)
    -- Spell and quest data replies can publish fresh tables with identical
    -- inputs. Preserve manual notifications (e.g. start/stop a gear hunt).
    if ns.Changed(kind) then return true end
    if M.gearRequirementRecord and ns.Changed(kind,"reputation") then return true end
    if not ns.Changed(kind,"inventory","identity","quests","talents") then return false end
    local S=ns.State
    return not view or view.inventory~=inventoryRevision() or view.quests~=S.questRevision
        or view.skills~=S.skillRevision or view.level~=S.level or view.class~=S.class
        or view.race~=S.raceToken or view.faction~=S.faction or view.name~=S.displayName
        or view.build~=talentKey(ns.SpecItemAdvice.Profile())
end
local function fresh(job)
    if not job or job.interrupted or job.slot and job.slot~=E.slot then return false end
    local S=ns.State
    return job.owner==ns.char and job.scope==(E.scope or defaultScope()) and job.filter==E.sourceFilter
        and job.class==S.class and job.race==S.raceToken and job.faction==S.faction
        and job.focus==E.sourceFocus and job.inspection==E.inspection and job.role==ns.char.playstyle
        and job.buildChoice==ns.char.equipmentSpec and job.armor==ns.char.gearArmor
        and job.weights==ns.db.settings.weights and job.weightRevision==E.weightRevision
        and job.level==S.level and job.inventory==inventoryRevision() and job.skills==(S.skillRevision or 0)
        and job.quests==S.questRevision and sameBuild(job)
end
-- Keep at most one unfiltered, all-slot scan per main tab. Slot views can
-- reuse it. Single-item inspections and filtered searches stay separate.
local scans={}
local function selectScan(scope)
    if fresh(E.job) then return E.job end
    local scan=scans[scope]
    E.job=scan~=E.job and fresh(scan) and scan or nil
    return E.job
end
local function sources(job)
    if job.focus then coroutine.yield(job.focus);if job.inspection then return end end
    for _,item in ipairs(ns.State.bags) do
        if item.id and (not item.info or not item.info.equip or ns.Data.equipSlots[item.info.equip]) then
            local source=ns.Forever.BagSource(item.id,item.link)
            source.bag,source.bagSlot=item.bag,item.slot
            source.boundKnown,source.bound=item.boundKnown,item.bound
            coroutine.yield(source)
        end
    end
    -- Opening the character sheet only compares carried gear. Full discovery
    -- starts on Upgrades, Pre-BiS, BiS or a deliberate catalog search.
    if job.scope=="slots" then return end
    local support=ns.Data.questSupport
    local activeQuests={}
    if support and support.quests then
        for _,active in ipairs(ns.State.quests) do
            activeQuests[active.id]=true
            local quest=support.quests[active.id]
            for _,item in ipairs(quest and quest.rewards or {}) do
                coroutine.yield({id=item,source=active.title.." · Listed reward",sourceKind="quest",
                    quest=active.id,liveQuest=true,sourceKnown=false,referenceOnly=true,provenance=quest.source})
            end
        end
    end
    for _,item in ipairs(ns.Data.gearSources or {}) do coroutine.yield(ns.Forever.GearSource(item,true)) end
    for _,item in ipairs(ns.Data.gear or {}) do coroutine.yield(ns.Forever.GearSource(item)) end
    local knownRewards={}
    for _,dungeon in ipairs(ns.Data.dungeons or {}) do
        for _,quest in ipairs(dungeon) do
            coroutine.yield(false)
            if ns.Rules.ForeverContent(dungeon) and quest.foreverLive and quest.id and quest.title and ns.Journal.QuestAccess(quest) then
                local rewardIDs=knownRewards[quest.id] or {};knownRewards[quest.id]=rewardIDs
                for _,rewards in ipairs({quest.rewards or {},quest.choice or {}}) do
                    for _,reward in ipairs(rewards) do
                        if type(reward.id)=="number" and not rewardIDs[reward.id] then
                            rewardIDs[reward.id]=true
                            coroutine.yield(ns.Forever.DungeonReward(quest,reward,dungeon.slug or dungeon.key,
                                rewards==quest.choice and "choice" or "fixed"))
                        end
                    end
                end
            end
        end
    end
    for id,quest in pairs(support and support.quests or {}) do
        coroutine.yield(false)
        local meta=support.meta[id]
        if #(quest.rewards or {})>0 and ns.Journal.QuestAccess({id=id,req=meta and meta.min}) then
            local active=activeQuests[id]
            local title=quest.name or meta and meta.name or ("Quest #"..id)
            for _,item in ipairs(quest.rewards) do
                if not knownRewards[id] or not knownRewards[id][item] then
                    coroutine.yield({id=item,source=title.." · Quest reward",sourceKind="quest",quest=id,
                        required=meta and meta.min,sourceKnown=false,referenceOnly=true,provenance=quest.source,
                        requirements="Check the native quest panel for reward choices and availability."})
                end
            end
        end
    end
    for _,d in ipairs(ns.Journal.Entries()) do if d.key and ns.Rules.ForeverContent(d) then
        coroutine.yield(false)
        local raid=d.kind=="raid" or d.isRaid==true or d.raid==true
        for index=0,#d.encounters do
            local boss=ns.Journal.LootGroup(d,index)
            if ns.Rules.ForeverContent(boss) then
                for _,item in ipairs(boss.loot or {}) do if ns.Rules.ForeverContent(item) then
                    coroutine.yield(ns.Journal.DropSource(d,boss,item))
                end end
                if raid and boss.eventID then
                    for _,observed in ipairs(ns.Journal.RaidEvidence(d,boss)) do coroutine.yield(observed) end
                end
            end
        end
    end end
end
local function sourceID(r)
    return table.concat({r.source or "",r.quest or "",r.dungeon or "",r.bossKey or "",r.rewardType or "",r.source=="In your bags" and r.link or ""},"|")
end
local function sourcePriority(raw)
    if raw.source=="In your bags" and raw.owned then return 3 end
    local access=ns.Forever.Acquisition(raw)
    if access.reachable then return 2 end
    return access.listed and 1 or 0
end
local comparisonOrder={upgrade=4,estimate=3,conditional=3,noUpgrade=2,unusable=1,pending=0}
local function better(a,b)
    if a.usable~=b.usable then return a.usable==true end
    if not not a.upgrade~=not not b.upgrade then return not not a.upgrade end
    if a.referenceOnly~=b.referenceOnly then return not a.referenceOnly end
    local first,second=comparisonOrder[a.comparisonKind] or 0,comparisonOrder[b.comparisonKind] or 0
    if first~=second then return first>second end
    if (a.delta or -math.huge)~=(b.delta or -math.huge) then return (a.delta or -math.huge)>(b.delta or -math.huge) end
    return a.id<b.id
end
local function fitsSlot(item,slot)
    for _,id in ipairs(ns.Data.equipSlots[item.info.equip] or {}) do if id==slot then return true end end
    return false
end
local function raidOrigin(source)
    if source.sourceKind=="raid" then return true end
    local d=source.dungeon and ns.Journal.Get(source.dungeon)
    return d and (d.kind=="raid" or d.isRaid or d.raid) or false
end
-- Source confidence and comparison confidence are independent. No estimated,
-- gated or future item can move a confirmed ownership target.
local function category(row)
    if row.referenceOnly and not row.sourceListed then return "reference" end
    if row.futureRequirement and row.comparisonKind~="unusable" and (not row.referenceOnly or row.futureSource) then return "future" end
    if row.referenceOnly then return "gated" end
    if row.eligibilityUnknown or row.comparisonKind=="pending" then return "unavailable" end
    if not row.usable or row.comparisonKind=="unusable" then return "ineligible" end
    if not row.comparisonKind then return "unavailable" end
    if row.physicalOnlyForCaster or row.healingGearForNonHealer or row.preferredArmor then return "offspec" end
    if type(row.delta)~="number" then return "unavailable" end
    return row.estimated and "estimated" or "confirmed"
end
local categories={confirmed="Ranked",estimated="Estimate",future="Future",gated="Locked",reference="Source unverified",
    unavailable="No score",ineligible="Ineligible",offspec="Other build"}
local categoryOrder={confirmed=1,estimated=2,future=3,gated=4,unavailable=5,reference=6,offspec=7,ineligible=8}
local function rankScore(row)
    local kind=category(row)
    if kind=="confirmed" or kind=="estimated" or kind=="future" then return row.rankDelta or row.delta end
end
local function rankOrder(a,b)
    local groupA,groupB=category(a),category(b)
    if groupA~=groupB then return categoryOrder[groupA]<categoryOrder[groupB] end
    local first,second=rankScore(a) or -math.huge,rankScore(b) or -math.huge
    if first~=second then return first>second end
    return better(a,b)
end
local function grouped(a,b)
    if a.slot~=b.slot then return a.slot<b.slot end
    return rankOrder(a,b)
end
local function catalogRanks(job,rows)
    if job.rankedSource==rows then return job.rankedSlots,job.ranks end
    local bySlot,ranks={},{}
    for _,row in ipairs(rows) do
        for _,slot in ipairs(ns.Data.equipSlots[row.info.equip] or {}) do
            local candidate=row
            if slot~=row.slot then
                local alternate=row.slotAdvice and row.slotAdvice[slot]
                local advice=alternate and alternate.advice
                candidate={}
                for key,value in pairs(row) do candidate[key]=value end
                candidate.slot=slot;candidate.delta=advice and advice.delta
                candidate.rankDelta=advice and advice.conservativeScore
                candidate.noHitDelta=advice and advice.noHitScore
                candidate.rankCeiling=advice and advice.optimisticScore
                candidate.usable=alternate and alternate.usable==true or false
                candidate.eligibilityReason=alternate and alternate.reason
                candidate.eligibilityUnknown=not alternate or alternate.usable==nil
                candidate.percent=advice and advice.percent
                candidate.comparisonKind=advice and advice.kind
                candidate.futureRequirement=alternate and alternate.requirement
                candidate.physicalOnlyForCaster=advice and advice.physicalOnlyForCaster
                candidate.healingGearForNonHealer=advice and advice.healingGearForNonHealer
                candidate.preferredArmor=advice and advice.preferredArmor
                candidate.estimated=job.profile.fallback or advice and (advice.effectsUnresolved or advice.profileFallback or advice.retry or advice.kind=="conditional" or advice.kind=="estimate")
                candidate.upgrade=candidate.usable and not row.referenceOnly and ns.Forever.Upgrade(advice)
                candidate.decision=ns.ItemComparison.StatusText(advice,advice and advice.kind=="upgrade")
            end
            bySlot[slot]=bySlot[slot] or {}
            bySlot[slot][#bySlot[slot]+1]=candidate
        end
    end
    for slot,candidates in pairs(bySlot) do
        table.sort(candidates,rankOrder)
        local slotRanks,previous,position,eligible={},nil,nil,0
        for _,row in ipairs(candidates) do
            local score=rankScore(row)
            if score and category(row)=="confirmed" then
                eligible=eligible+1
                if score~=previous then position=eligible;previous=score end
                slotRanks[row.id]=position
            end
        end
        ranks[slot]=slotRanks
    end
    job.rankedSource,job.rankedSlots,job.ranks=rows,bySlot,ranks
    return bySlot,ranks
end
local itemReady
local function defer(job,raw,request)
    local id=raw.id
    local pending=job.pending[id] or job.unavailable[id] or {}
    pending[#pending+1]=raw
    if (job.attempts[id] or 0)>=3 then
        job.unavailable[id]=pending
        return
    end
    job.pending[id]=pending
    if request then ns.API.RequestItem(id,not raw.owned and not raw.liveQuest) end
    ns.After("equipmentItemDrain",itemReady,.4)
end
local function score(job,raw,recheck)
    local inspection=raw.id==job.inspection
    if not inspection then
        if job.inspection then return end
        if job.scope=="prebis" and raidOrigin(raw) then return end
        if (job.scope=="prebis" or job.scope=="bis") and raw.source=="In your bags" then return end
        if job.scope=="raidTiers" and raw.sourceKind~="raid" then return end
        -- Inventory membership and binding are item attributes, available
        -- after the bag snapshot and native item load, not catalog metadata.
        if job.filter~="owned" and job.filter~="auction" and not matchingSource(raw,job.filter) then return end
    end
    if type(raw.id)~="number" or not ns.Rules.ForeverContent(raw) or not inspection and
        not G.SourceConditions(raw) then return end
    local existing=job.byID[raw.id]
    local variant=existing and raw.source=="In your bags" and existing.source==raw.source and raw.link and raw.link~=existing.link
    if existing and not variant and not (recheck and raw.source==existing.source and (not raw.link or raw.link==existing.link))
        and sourcePriority(raw)<=existing.priority then
        if raw.source and sourceID(existing)~=sourceID(raw) then
            existing.alternatives=existing.alternatives or {}
            if existing.alternatives[sourceID(raw)]~=raw then
                existing.alternatives[sourceID(raw)]=raw;job.sortedRows=nil
            end
        end
        return
    end
    local key=raw.link or raw.id
    local _,_,_,instant,_,classID=ns.API.Call("C_Item","GetItemInfoInstant",key)
    instant,classID=ns.Safe(instant),ns.Safe(classID)
    if not inspection and instant and instant~="" then
        if not ns.Data.equipSlots[instant] then return end
        if job.slot and not fitsSlot({info={equip=instant}},job.slot) then return end
    end
    local info=ns.API.Item(key,not inspection and not raw.owned and not raw.liveQuest,(job.attempts[raw.id] or 0)>=3)
    if not info or not info.equip or info.equip=="" and (ns.Data.equipSlots[instant] or info.classID==2 or info.classID==4 or classID==2 or classID==4) then
        job.unknownSlots[raw.id]=true
        ns.API.itemCache[key]=nil
        return defer(job,raw,true)
    end
    job.unknownSlots[raw.id]=nil
    local slots=ns.Data.equipSlots[info.equip]
    if not slots or job.slot and not inspection and not fitsSlot({info=info},job.slot) then return end
    local record={}
    for key,value in pairs(raw) do if key~="alternatives" then record[key]=value end end
    record.info=info;record.link=raw.link or info.link
    local access=ns.Forever.Acquisition(raw)
    record.accessReason=access.reason
    record.priority=sourcePriority(raw)
    record.sourceListed=access.listed and not raw.referenceOnly and raw.sourceKnown~=false
    record.futureSource=not access.reachable and record.sourceListed and ns.Forever.Acquisition(raw,ns.Rules.Cap()).reachable
    record.referenceOnly=record.priority<2
    local decision,comparison,requirement=ns.ItemComparison.GearDecision(record,info,nil,job.profile)
    local slot=comparison and comparison.slot or slots[1]
    local eligible,reason=G.EquipCheck(record,slot)
    local usable=eligible==true
    local retry=eligible==nil or comparison and (comparison.kind=="pending" or comparison.retry and comparison.effectsUnresolved)
    local preview=requirement and comparison and comparison.kind~="unusable"
    record.eligibilityUnknown=eligible==nil
    record.percent=comparison and comparison.percent
    record.slot=slot;record.usable=usable;record.eligibilityReason=reason;record.delta=comparison and comparison.delta
    record.rankDelta=comparison and comparison.conservativeScore
    record.rankCeiling=comparison and comparison.optimisticScore
    record.noHitDelta=comparison and comparison.noHitScore
    record.comparisonKind=comparison and comparison.kind
    record.physicalOnlyForCaster=comparison and comparison.physicalOnlyForCaster
    record.healingGearForNonHealer=comparison and comparison.healingGearForNonHealer
    record.preferredArmor=comparison and comparison.preferredArmor
    record.estimated=job.profile.fallback or comparison and (comparison.effectsUnresolved or comparison.profileFallback or comparison.retry or comparison.kind=="conditional" or comparison.kind=="estimate")
    record.decision=decision
    record.futureRequirement=preview and requirement
    record.upgrade=usable and not record.referenceOnly and ns.Forever.Upgrade(comparison)
    record.owned=(ns.State.owned[raw.id] or 0)>0
    record.inBags=raw.source=="In your bags"
    for _,link in ipairs(job.carried[raw.id] or {}) do
        if link==record.link or ns.Market.SameLink(link,record.link) then record.inBags=true;break end
    end
    if #slots>1 then
        record.slotAdvice={}
        for _,other in ipairs(slots) do
            if other~=slot then
                local canEquip,why=G.EquipCheck(record,other)
                local advice,alternateRequirement
                if canEquip or preview then
                    local _,result,needed=ns.ItemComparison.GearDecision(record,info,other,job.profile)
                    advice,alternateRequirement=result,needed
                end
                record.slotAdvice[other]={usable=canEquip,reason=why,requirement=alternateRequirement}
                if advice and (not advice.slot or advice.slot==other) then
                    record.slotAdvice[other].advice=advice
                    retry=retry or advice.kind=="pending" or advice.retry and advice.effectsUnresolved
                end
            end
        end
    end
    if retry then defer(job,raw,info.requiredUnknown or not info.link) end
    if variant and not better(record,existing) then
        existing.alternatives[sourceID(record)]=record
        return
    end
    if existing then
        record.rowIndex=existing.rowIndex;record.alternatives=existing.alternatives or {}
        if existing.source and sourceID(existing)~=sourceID(record) then record.alternatives[sourceID(existing)]=existing end
        if record.source then record.alternatives[sourceID(record)]=nil end
        existing.alternatives=nil
    else record.rowIndex=#job.rows+1;record.alternatives={} end
    job.rows[record.rowIndex]=record;job.byID[record.id]=record;job.sortedRows=nil
end
local function evaluate(job,raw,recheck)
    local ok,err=pcall(score,job,raw,recheck)
    if not ok then
        -- A single malformed link must not terminate the other slots.
        ns.errors.equipmentScan=tostring(err)
        job.unavailable[raw.id]={raw}
    end
    return ok
end
local function startScan()
    if not E.CatalogScope() then return end
    ns.errors.equipmentScan=nil
    E.job={slot=E.slot,scope=E.scope or defaultScope(),filter=E.sourceFilter,unknownSlots={},rows={},pending={},unavailable={},byID={},attempts={},checked=0,iterator=coroutine.create(sources),running=true,
        inventory=inventoryRevision(),skills=ns.State.skillRevision or 0,talents=ns.Talents.revision,quests=ns.State.questRevision,level=ns.State.level,
        class=ns.State.class,race=ns.State.raceToken,faction=ns.State.faction,
        focus=E.sourceFocus,inspection=E.inspection,role=ns.char.playstyle,weights=ns.db.settings.weights,weightRevision=E.weightRevision,
        automatic=ns.SpecItemAdvice.Profile(),armor=ns.char.gearArmor,buildChoice=ns.char.equipmentSpec,profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)}
    local job=E.job
    job.owner=ns.char
    job.late={}
    job.talentKey=talentKey(job.automatic)
    if not job.slot and not job.filter and not job.focus and not job.inspection and
        (job.scope=="slots" or job.scope=="leveling" or job.scope=="prebis" or job.scope=="bis") then
        scans[job.scope]=job
    end
    job.carried={}
    for _,item in ipairs(ns.State.bags or {}) do
        if item.id and item.link then
            local variants=job.carried[item.id] or {}
            variants[#variants+1]=item.link;job.carried[item.id]=variants
        end
    end
    local firstTick=true
    local function tick()
        if not job.running then return end
        -- Only the outstanding tick can suspend the iterator. A quick tab
        -- round trip must never schedule two ticks for the same scan.
        if E.job~=job or not available() then job.suspended=true;return end
        if not fresh(job) then
            job.running=false;job.interrupted=true;M.QueueJournalRefresh();return
        end
        local started=type(debugprofilestop)=="function" and debugprofilestop()
        local previousCount,previousSort=#job.rows,job.sortedRows
        for index=1,(started and 60 or 12) do
            local ok,raw=coroutine.resume(job.iterator,job)
            if not ok then job.error=tostring(raw);ns.errors.equipmentScan=job.error;job.running=false;break end
            if raw==nil then job.running=false;break end
            if raw then job.checked=job.checked+1;evaluate(job,raw) end
            if started and debugprofilestop()-started>=2 then break end
        end
        if firstTick or #job.rows~=previousCount or job.sortedRows~=previousSort or not job.running then refresh(not job.running) end
        firstTick=false
        if job.running then C_Timer.After(0,tick) end
    end
    job.resume=tick
    tick()
end
function E.Start()
    -- Explicit Refresh and build changes also retire the hidden tabs.
    scans={}
    startScan()
end
local function resolveWaitingSlot()
    if not E.waitingSlot then return false end
    local id=E.waitingSlot
    local info=ns.API.Item(E.sourceFocus and E.sourceFocus.id==id and E.sourceFocus.link or id)
    local slots=info and ns.Data.equipSlots[info.equip]
    if slots then
        E.slot=slots[1];E.waitingSlot=nil;return true
    end
    if info or not ns.API.queued[id] and not ns.API.requested[id] then
        E.waitingSlot=nil;return true
    end
    return false
end
local function queueScan()
    ns.After("equipmentAutoHunts",function()
        if not available() or E.waitingSlot then return end
        local active=selectScan(E.scope or defaultScope())
        if not active then startScan()
        elseif active.suspended then active.suspended=nil;active.resume() end
        if E.job and next(E.job.pending) then
            ns.After("requestItems",ns.API.PumpItems)
            ns.After("equipmentItemDrain",itemReady,.4)
        end
    end)
end
local function lateItems(job,ids)
    for id in pairs(ids) do
        if job.unavailable[id] then
            job.pending[id]=job.unavailable[id];job.unavailable[id]=nil
            job.late[id]=true
            job.attempts[id]=2
        end
    end
end
itemReady=function(ids)
    local job=E.job
    -- A late reply may belong to a suspended tab. Queue it there but
    -- leave the scoring work until the player returns to that tab.
    if ids then
        if job then lateItems(job,ids) end
        for _,scan in pairs(scans) do if scan~=job then lateItems(scan,ids) end end
    end
    if not visible() or M.showWeights then return end
    if M.gearRequirementRecord or not E.CatalogScope() then
        for id in pairs(ids or {}) do
            if view and view.awaiting[id] then
                if M.gearRequirementRecord then M.QueueJournalRefresh() else refresh(false,true) end
                break
            end
        end
        return
    end
    if resolveWaitingSlot() then
        if E.slot and view and view.slotPicker then
            view.slotPicker.choiceValue=E.slot
            view.slotPicker:SetText(slotNames[E.slot])
        end
        queueScan()
        return
    end
    if not fresh(job) or job.error then return end
    if not available() or not next(job.pending) then return end
    local changed,started=false,type(debugprofilestop)=="function" and debugprofilestop()
    local ready={}
    for id in pairs(job.pending) do
        if not ns.API.queued[id] and not ns.API.requested[id] then
            ready[#ready+1]=id
            if #ready==12 then break end
        end
    end
    for _,id in ipairs(ready) do
        local items=job.pending[id];job.pending[id]=nil
        local old=job.byID[id]
        local attempts=(job.attempts[id] or 0)+1
        job.attempts[id]=attempts
        if ns.API.failed[id] and attempts>=3 then job.unavailable[id]=items
        else
            if attempts<3 then ns.API.failed[id]=nil end
            for _,raw in ipairs(items) do evaluate(job,raw,true) end
        end
        -- A late success can still lack usable stats. Rechecking the same
        -- unavailable item must not keep replacing the displayed results.
        local row=job.byID[id]
        if not job.late[id] or not job.unavailable[id] or row~=old and
            (not old or not row or old.link~=row.link or old.decision~=row.decision or old.delta~=row.delta) then
            changed=true
        end
        job.late[id]=nil
        if started and debugprofilestop()-started>=2 then break end
    end
    if #ready>0 and next(job.pending) then ns.After("equipmentItemDrain",itemReady,.35) end
    if changed or view and view.loading and not job.running and not next(job.pending) then refresh() end
end
ns.Listen("ITEM_DATA_READY",itemReady)
ns.Listen("EQUIPMENT_WEIGHTS_CHANGED",function()
    E.weightRevision=E.weightRevision+1
    if visible() then M.QueueJournalRefresh() end
end)
ns.Listen("ITEM_DATA_UNAVAILABLE",function(id)
    if E.job and E.job.pending[id] then ns.After("equipmentItemDrain",itemReady,.4) end
    -- The inspection job will retry. Retain the requested item while the
    -- client has not supplied its slot, including late success after timeout.
    if E.waitingSlot==id then E.waitingSlot=nil;if available() then queueScan() end end
end)
local function targetRows(completed,removed)
    local rows={}
    for id,target in pairs(removed and ns.char.gearRemovedTargets or ns.char.farming) do
        local done=target.obtained or (ns.State.owned[id] or 0)>0
        local dungeon=E.trackedDungeon and target.dungeon and ns.Journal.Get(target.dungeon)
        if ns.Rules.ForeverContent(target) and (removed or E.scope=="trackedAll" or not not done==completed)
            and (not E.trackedDungeon or dungeon and dungeon.slug==E.trackedDungeon) then
            local link=type(target.link)=="string" and tonumber(target.link:match("item:(%d+)"))==id and target.link or nil
            local info=ns.API.Item(link or id)
            if not info or not info.link or not info.equip or info.requiredUnknown then view.awaiting[id]=true end
            local slots=info and ns.Data.equipSlots[info.equip]
            local record=ns.Copy(target)
            record.id=id;record.info=info or {name="Item #"..id};record.link=link or record.info.link
            record.owned=done;record.slot=slots and slots[1]
            rows[#rows+1]=record
        end
    end
    table.sort(rows,function(a,b) if a.slot~=b.slot then return (a.slot or 100)<(b.slot or 100) end;return a.info.name<b.info.name end);return rows
end
local function sourceRecord(selected)
    local alternate=E.sourceChoice and E.sourceChoice.id==selected.id and E.sourceChoice
        or selected.progressionSource
        or E.scope=="available" and matchingSource(selected,E.sourceFilter)
    if not alternate or alternate==selected then return selected end
    local item=ns.Copy(alternate)
    item.info=ns.API.Item(item.link or item.id)
    item.link=item.link or item.info and item.info.link;item.slot=selected.slot;item.owned=selected.owned
    item.accessReason=ns.Forever.Acquisition(item).reason
    item.referenceOnly=sourcePriority(item)<2
    return item
end
local function ownershipBar(parent,role,width,height,owned,total)
    local bar=U.New("StatusBar",parent,nil,role)
    bar:SetSize(width,height)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8");bar:SetStatusBarColor(.32,.68,.36)
    bar.back=bar.back or bar:CreateTexture(nil,"BACKGROUND")
    bar.back:SetAllPoints();bar.back:SetColorTexture(.16,.13,.08,1)
    bar:SetMinMaxValues(0,math.max(1,total));bar:SetValue(owned)
    return bar
end
local function progress(label,owned,total)
    M.Line(("%s · %d/%d owned"):format(label,owned,total),"GameFontNormal")
    local bar=ownershipBar(M.body,"gearSetProgress",M.width-16,12,owned,total)
    bar:SetPoint("TOPLEFT",8,M.y)
    M.y=M.y-23
end
local function ownedPieces(items)
    local used={};local owned,total=0,0
    for _,id in ipairs(items) do
        total=total+1;used[id]=(used[id] or 0)+1
        if (ns.State.owned[id] or 0)>=used[id] then owned=owned+1 end
    end
    return owned,total
end
local function progressionRows(bySlot,preRaid)
    local rows,ranks,topBySlot,best={},{},{},{}
    for _,entry in ipairs(ns.Data.slots) do
        local slot=entry[1]
        local prior,count,position,previous
        ranks[slot]={}
        for _,item in ipairs(bySlot[slot] or {}) do
            if (item.sourceKind or item.quest or item.dungeon) and (not preRaid or not raidOrigin(item)) then
                rows[#rows+1]=item
                local group,score=category(item),rankScore(item)
                if score then
                    if group~=prior then count,previous,prior=0,nil,group end
                    count=count+1
                    if score~=previous then position=count;previous=score end
                    ranks[slot][item.id]=position
                    if group=="confirmed" and not topBySlot[slot] then topBySlot[slot]=item.id end
                    if not best[slot] then best[slot]=item end
                end
            end
        end
    end
    return rows,ranks,topBySlot,best
end
local function classSetRows(rows,raidOnly)
    local sets,items={},{}
    for _,row in ipairs(rows) do
        local id=row.info.setID
        if row.usable and not row.referenceOnly and type(id)=="number" and id>0 then
            local raid=row.sourceKind=="raid"
            if not raid then
                for _,source in pairs(row.alternatives or {}) do
                    if source.sourceKind=="raid" and sourcePriority(source)>=2 then raid=true;break end
                end
            end
            if raid==raidOnly then
                local set=sets[id]
                if not set then
                    local name=ns.Safe(ns.API.Call("C_Item","GetItemSetInfo",id))
                    set={name=type(name)=="string" and name or "Equipment set #"..id,total=0,owned=0}
                    sets[id]=set
                end
                local item={}
                for key,value in pairs(row) do item[key]=value end
                set.total=set.total+1
                if (ns.State.owned[row.id] or 0)>0 then set.owned=set.owned+1 end
                items[#items+1]=item
            end
        end
    end
    for _,item in ipairs(items) do
        local set=sets[item.info.setID]
        item.setName=("%s · %d/%d listed pieces owned"):format(set.name,set.owned,set.total)
    end
    table.sort(items,grouped)
    return items
end
local function planProgress()
    local plan=G.SelectedTargets(ns.Rules.Cap(),G.HuntProfile())
    local items={}
    for _,target in ipairs(plan) do items[#items+1]=target.id end
    local owned,total=ownedPieces(items)
    progress("Custom gear targets",owned,total)
    return plan,total
end
function E.RenderSets()
    local plan,total=planProgress()
    if total==0 then M.Line("Save an item as a custom target from its details.") end
    for _,target in ipairs(plan) do
        local info=not target.name and ns.API.Item(target.id)
        if not target.name and not info then view.awaiting[target.id]=true end
        local name=target.name or info and info.name or ("Item #"..target.id)
        M.Line(name.." · "..((ns.State.owned[target.id] or 0)>0 and "Owned" or "Missing"))
    end
    M.Heading("Equipment sets")
    local found=false
    for _,id in ipairs(ns.Safe(ns.API.Call("C_EquipmentSet","GetEquipmentSetIDs")) or {}) do
        id=ns.Safe(id)
        local name=id and ns.Safe(ns.API.Call("C_EquipmentSet","GetEquipmentSetInfo",id))
        local pieces=id and ns.Safe(ns.API.Call("C_EquipmentSet","GetItemIDs",id))
        if type(name)=="string" and type(pieces)=="table" then
            local set={}
            for _,item in pairs(pieces) do
                item=ns.Safe(item)
                if type(item)=="number" and item>0 then set[#set+1]=item end
            end
            local count,size=ownedPieces(set)
            if size>0 then found=true;progress(name,count,size) end
        end
    end
    if not found then M.Line("Save an equipment set in the character panel to track its pieces here.") end
end
local function setSlot(slot,scope)
    E.trackedDungeon=nil
    E.slot=slot;E.scope=scope or E.scope or defaultScope()
    E.selected=nil;E.selectedSlot=nil;E.wanted=nil;E.inspection=nil;E.sourceFocus=nil
    E.waitingSlot=nil;E.sourceChoice=nil;E.query="";E.gearFilter=nil;E.sourceFilter=nil
end
function M.OpenEquipmentHome()
    M.OpenPage("Equipment",function() setSlot(nil,defaultScope()) end)
end
function M.OpenTrackedGear(id,dungeon)
    return M.OpenPage("Equipment",function()
        local target=id and ns.char.farming[id]
        local done=target and (target.obtained or (ns.State.owned[id] or 0)>0)
        setSlot(nil,done and "completed" or "active")
        E.trackedDungeon=dungeon;E.wanted=id
    end)
end
local function pickSlot(slot,scope)
    setSlot(slot,scope)
    M.Render()
end
-- Only expose the companion's own existing slash action, on explicit click.
-- Its database and score model never enter ToonKit's equipment catalog.
local function gearQuestCommand()
    local command=SlashCmdList and SlashCmdList.GEARQUEST
    if type(command)=="function" and _G.SLASH_GEARQUEST2=="/gq"
        and ns.Safe(ns.API.Call("C_AddOns","IsAddOnLoaded","GearQuestForever"))==true then return command end
end
local function openGearQuest()
    local command=gearQuestCommand()
    if not command or not ns.Invoke("gearQuestOpen",command,"log") then return end
    U.CloseSubpage()
    if U.main:IsShown() then U.main:Hide() end
end
local function gearHeader(scope)
    local choices={{value="slots",label="My gear"},{value="leveling",label="Upgrades"},
        {value="prebis",label="Pre-BiS"},{value="bis",label="BiS"},{value="raids",label="Raid loot"},
        {value="active",label="Tracked"}}
    local tabs=U.Options(M.body,choices,scope,M.width-16,function(mode)
        if mode=="raids" then M.OpenPage("Raids",function() M.raidTab="loot" end)
        else pickSlot(nil,mode) end
    end,6)
    tabs:SetPoint("TOPLEFT",8,M.y);M.y=M.y-tabs:GetHeight()-7
    local profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)
    local weights={}
    for stat,value in pairs(G.Weights(profile)) do weights[#weights+1]=stat.."="..tostring(value) end
    table.sort(weights)
    local key=table.concat({ns.Brand.version,ns.API.Client().build or "",G.ProfileKey(profile),ns.State.level or 0,
        table.concat(ns.Talents.totals or {},","),table.concat(weights,",")},":")
    local bis=scope=="bis"
    local saved=bis and E.bisOverview or not bis and ns.char.preBisOverview
    if not saved or saved.key~=key or profile.fallback then
        saved={key=key,targets={}}
        if profile.valid and not profile.fallback then
            if bis then E.bisOverview=saved else ns.char.preBisOverview=saved end
        end
    end
    E.targets=saved.targets
    local bar=ownershipBar(M.body,"preBisProgress",M.width-16,23,0,1)
    bar:SetPoint("TOPLEFT",8,M.y);bar:EnableMouse(true)
    local label=U.Label(bar,"",0,0,M.width-28,"GameFontHighlightSmall")
    label:ClearAllPoints();label:SetPoint("CENTER");label:SetJustifyH("CENTER")
    function E.DrawProgress()
        local ids={}
        for _,id in pairs(E.targets) do ids[#ids+1]=id end
        local owned,total=ownedPieces(ids)
        bar:SetMinMaxValues(0,math.max(1,total));bar:SetValue(owned)
        local title=bis and "BiS" or "Pre-BiS"
        local status=profile.fallback and "Estimates only - select a build to rank" or
            total==0 and ("Open "..title.." for all-slot rankings") or
            (owned.." / "..total.." top targets owned  -  "..total.." of "..#ns.Data.slots.." slots ranked")
        label:SetText(title.."  -  ToonKit model  -  "..status.."  -  "..(profile.name or "Current build"))
    end
    E.DrawProgress()
    U.Tooltip(bar,bis and "BiS ownership" or "Pre-BiS ownership",{
        "ToonKit calculates these targets from your build and equipment. They are independent of published lists.",
        "Best fully scored targets for your current character. Estimates and future items stay separate.",
        "Paired slots are ranked independently. Separate copies count toward ownership."})
    M.y=M.y-32
end
local function itemName(item)
    if not item or not (item.id or item.info or item.link or item.name) then return end
    return item.link or item.info and (item.info.link or item.info.name) or item.name or "Loading item"
end
local function currentPrice(item)
    local price,problem,units,age=ns.ItemComparison.AuctionCost(item)
    if price then
        local lot=units>1 and (" for "..units) or ""
        return "Exact AH buyout - "..ns.Gold.Format(price)..lot.." ("..age..")"
    end
    if problem then return "BoE - "..problem..". More > Check auctions." end
end
local function auctionText(item)
    local text=currentPrice(item)
    if text then view.prices[item]=text end
    return text
end
ns.Listen("MARKET_UPDATED",function()
    if not visible() or not view or M.gearRequirementRecord or M.showWeights then return end
    for item,text in pairs(view.prices) do
        if currentPrice(item)~=text then refresh(true,true);return end
    end
end)
local function slotGrid(scope,bySlot,topItems,loading)
    local home=scope=="slots"
    local width=math.floor((M.width-32)/3)
    local top=M.y
    local height=math.max(43,math.floor((M.scroll:GetHeight()+top-44)/6))
    local function card(i)
        local b=U.Panel(M.body,width,height,8+(i-1)%3*(width+8),top-math.floor((i-1)/3)*(height+7),"equipmentSlot")
        if not b.hit then
            b.hit=CreateFrame("Button",nil,b);b.hit:SetAllPoints()
            b.hit:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        end
        return b
    end
    local function line(b,text,y,font)
        local label=U.Label(b,text,56,y,width-66,font or "GameFontHighlightSmall")
        if label.SetMaxLines then label:SetMaxLines(1) end
    end
    for i,entry in ipairs(ns.Data.slots) do
        local slot=entry[1];local worn=ns.State.equipment[slot]
        local alternatives=bySlot[slot] or {}
        local candidate=topItems and topItems[slot]
        if home then
            for _,r in ipairs(alternatives) do
                if r.upgrade or category(r)=="estimated" and (r.delta or 0)>0 then candidate=r;break end
            end
        end
        local item=worn
        if not home then item=candidate end
        local b=card(i)
        b.icon=b.icon or b:CreateTexture(nil,"ARTWORK")
        b.icon:SetSize(36,36);b.icon:SetPoint("LEFT",10,0)
        b.icon:SetTexture(item and item.info and item.info.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        local caption=slotLabel(entry)
        local detail
        if candidate then
            local kind=category(candidate)
            local text=kind=="confirmed" and (home and "Bag upgrade" or "Top score") or categories[kind]
            local color=kind=="confirmed" and "|cff80df93" or "|cffffca76"
            caption=caption.."  "..color..text..(candidate.percent and " "..candidate.percent or "").."|r"
            detail=home and itemName(candidate) or (candidate.owned and "Owned - " or "")..(candidate.source or "Review source")
        elseif home then
            detail=itemName(worn) and "Compare alternatives" or "Find gear for this slot"
        elseif #alternatives>0 then
            detail=#alternatives.." listings - review requirements"
        else
            detail="Open slot search"
        end
        local name=itemName(item) or (home and "Empty slot" or loading and "Looking up items..." or "No scored target")
        line(b,caption,-6,"GameFontNormal")
        line(b,name,-23)
        if height>=57 then line(b,detail,-39) end
        b.hit:SetScript("OnClick",function()
            local mode=scope
            if home or not candidate and #alternatives==0 then mode="available" end
            setSlot(slot,mode)
            if candidate then E.wanted=candidate.id end
            M.Render()
        end)
        local hint={detail}
        if candidate and candidate.decision then hint[#hint+1]=candidate.decision end
        if not home and candidate then hint[#hint+1]=auctionText(candidate) end
        if not home then hint[#hint+1]="Worn - "..(itemName(worn) or "Empty slot") end
        U.Tooltip(b.hit,slotLabel(entry),hint,item and (item.link or item.info and item.info.link))
    end
    local b=card(18)
    U.Label(b,"Raid loot",16,-10,width-32,"GameFontNormal")
    U.Label(b,"Browse raids by encounter",16,-29,width-32,"GameFontHighlightSmall")
    b.hit:SetScript("OnClick",function() M.OpenPage("Raids",function() M.raidTab="loot" end) end)
    M.y=top-6*height-35
end
local drawResults
-- Async results can insert better items above the one being read. Anchor by
-- row identity and restore the detail offset after its footer takes space.
local function readingPosition()
    local panes=M.visiblePanes
    local list,details=panes and panes.gearCandidates,panes and panes.gearDetails
    if not list or not details then return end
    local position={key=details.context,offset=details.scroll:GetVerticalScroll()}
    local scroll=list.scroll:GetVerticalScroll()
    if scroll>0 then
        for _,entry in ipairs(list.scroll.entries or {}) do
            if entry.row and entry.y+entry.height>scroll then
                position.row,position.inset=entry.row.value,scroll-entry.y
                break
            end
        end
    end
    return position
end
local function restorePosition(position)
    local panes=M.visiblePanes
    local list,details=panes.gearCandidates,panes.gearDetails
    if position.row then
        for _,entry in ipairs(list.scroll.entries or {}) do
            if entry.row and entry.row.value==position.row then
                list.scroll:SetVerticalScroll(math.max(0,math.min(entry.y+position.inset,list.scroll.pages.range)))
                break
            end
        end
    end
    if position.key==details.context then
        details.scroll:SetVerticalScroll(math.min(position.offset,details.scroll.pages.range))
    end
end
updateResults=function(initial)
    local job=E.job
    if not initial and (M.showWeights or M.gearRequirementRecord or U.subpage and U.subpage:IsShown()
        or E.CatalogScope() and not fresh(job)) then return end
    local pending,unavailable=0,0
    if job then
        for _ in pairs(job.pending) do pending=pending+1 end
        for _ in pairs(job.unavailable) do unavailable=unavailable+1 end
    end
    local loading=not job or job.running or pending>0
    local status
    if E.CatalogScope() then
        status=not job and "Preparing equipment..." or job.error and "Catalog interrupted - refresh to retry" or
            (job.running and "Checking" or "Checked").." - "..job.checked.." sources, "..#job.rows.." items"
        if pending>0 then status=status.."  /  waiting for "..pending end
        if unavailable>0 then status=status.."  /  "..unavailable.." incomplete"..(loading and "" or " - Refresh to retry") end
        if view.profile.fallback then status=status.."  /  Estimated build"..(loading and "" or " - choose a specialization") end
        if view.scope=="slots" and not loading and unavailable==0 then
            status="Select a slot to compare all sources. Hover to inspect equipped stats and carried upgrades."
        end
        local scanning=job and job.running or false
        if view.scanning~=scanning then
            view.scanning=scanning
            view.find:SetEnabled(not scanning)
            view.find:SetText(scanning and "Searching..." or "Refresh")
        end
        -- Show usable results early, even if catalog requests pause in
        -- combat. Keep the list still between the preview and completion.
        local passComplete=view.scanningPreview and not scanning and not job.sortedRows
        if not initial and not view.force and loading and not job.error and not passComplete and
            (view.preview or #job.rows==0) and not (E.wanted and job.byID[E.wanted]) then
            view.status:SetText(status)
            return
        end
    end
    -- A More menu is attached to its footer button. Publishing while the
    -- player is choosing would hide the menu along with its owner.
    local menu=ns.QuestWorkspace.menu
    if not initial and menu and menu:IsShown() and menu.owner==view.menuOwner then
        view.deferred=true
        return
    end
    local position=not initial and readingPosition()
    local previousY=M.y
    view.loading,view.scanningPreview=loading,view.scanning
    view.force=nil;view.awaiting={};view.prices={};view.menuOwner=nil
    local host=view.host
    if not initial then U.Release(host) end
    M.body,M.y=host,view.top
    local ok,err=pcall(drawResults,job,pending,unavailable,loading,status)
    M.body=view.parent
    if not ok then M.y=previousY;error(err) end
    host:SetSize(M.width,-M.y)
    if position then restorePosition(position) end
    if not initial and previousY~=M.y then M.FinishPage(M.scroll:GetVerticalScroll()) end
end
function M.Equipment()
    local S=ns.State
    view={parent=M.body,inventory=inventoryRevision(),quests=S.questRevision,skills=S.skillRevision,
        level=S.level,class=S.class,race=S.raceToken,faction=S.faction,name=S.displayName,
        build=talentKey(ns.SpecItemAdvice.Profile()),awaiting={},prices={}}
    if M.showWeights then return M.GearWeights() end
    if M.gearRequirementRecord then return M.GearRequirementsView(view.awaiting) end
    resolveWaitingSlot()
    local scope=E.scope or defaultScope()
    local job=selectScan(scope)
    gearHeader(scope)
    local leveling=scope=="leveling"
    local slotList=scope=="available" or leveling
    local progression=scope=="prebis" or scope=="bis"
    ns.char.gearRemovedTargets=ns.char.gearRemovedTargets or {}
    local last,height=nil,0
    local function control(widget)
        if last then widget:SetPoint("LEFT",last,"RIGHT",8,0) else widget:SetPoint("TOPLEFT",8,M.y) end
        last=widget;height=math.max(height,widget:GetHeight())
        return widget
    end
    local scopeButton=control(choiceMenu(scopes,scope,148,"Choose a gear list",function(value)
        if value=="slots" then pickSlot(nil,value) else pickSlot(E.slot,value) end
    end))
    local profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)
    local allocation=table.concat(ns.Talents.totals or {0,0,0}," / ")
    local profileText=(profile.manual and "Playstyle: " or "Auto: ")..
        (profile.valid and (profile.name.." ("..allocation..")") or (ns.Talents.readReason or ns.Talents.detected or "Waiting for native talents"))
    local picker
    if progression or slotList or scope=="slots" then
        local builds={{"auto",not ns.char.equipmentSpec and profile.valid and ("Auto · "..profile.name) or "Auto build"}}
        for _,build in ipairs(ns.SpecItemAdvice.BuildChoices()) do builds[#builds+1]=build end
        picker=choiceMenu(builds,ns.char.equipmentSpec or "auto",154,"Choose an Equipment build",function(value)
            ns.char.equipmentSpec=value~="auto" and value or nil
            E.selected=nil;E.selectedSlot=nil;E.sourceChoice=nil
            E.Start();M.Render()
        end)
        U.Tooltip(picker,"Equipment build",{profileText,"A named build uses its stat preferences against your current equipment."})
    end
    if not progression then U.Tooltip(scopeButton,"Gear lists",{profileText}) end
    if E.CatalogScope() then
        local slots={{false,"All slots"}}
        for _,slot in ipairs(ns.Data.slots) do slots[#slots+1]={slot[1],slotNames[slot[1]]} end
        view.slotPicker=control(choiceMenu(slots,E.slot or false,128,"Choose an equipment slot",function(slot)
            if not slot then pickSlot(nil,scope)
            else pickSlot(slot,scope=="slots" and "available" or scope) end
        end))
        if slotList or progression and E.slot then
            control(choiceMenu(sourceChoices,E.sourceFilter or "all",160,"Choose an acquisition source",function(filter)
                E.inspection=nil;E.sourceFocus=nil;E.sourceFilter=filter~="all" and filter or nil
                E.selected=nil;E.wanted=nil;E.sourceChoice=nil;M.Render()
            end))
        end
        if scope=="available" or progression and E.slot then
            control(choiceMenu(resultFilters,E.gearFilter or "all",112,"Choose which results to show",function(filter)
                E.gearFilter=filter;E.selected=nil;E.wanted=nil;E.sourceChoice=nil;M.Render()
            end))
        end
    end
    if leveling then
        local filters={{"gains","Upgrades + est."},{"upgrade","Confirmed only"},{"estimated","Estimates"},{"future","Future"},{"owned","In bags"}}
        control(choiceMenu(filters,E.gearFilter or "gains",133,"Show upgrade type",function(filter)
            E.gearFilter=filter;E.selected=nil;E.wanted=nil;E.sourceChoice=nil;M.Render()
        end))
    end
    if scope~="slots" then
        local search=control(U.Edit(M.body,math.min(210,M.width-740),E.query or "",function(value)
            E.query=value:lower();E.selected=nil;E.wanted=nil;E.sourceChoice=nil;M.Render()
        end))
        U.Placeholder(search,"Name or source")
        search:SetScript("OnEscapePressed",function(self) self:ClearFocus();E.query="";M.Render() end)
    end
    local scanning=job and job.running
    local find=control(U.Button(M.body,scanning and "Searching..." or "Refresh",94,function()
        for id in pairs(E.job and E.job.unavailable or {}) do
            ns.API.failed[id]=nil;ns.API.itemVersions[id]=(ns.API.itemVersions[id] or 0)+1
        end
        ns.ItemComparison.cacheRevision=nil
        if not E.CatalogScope() then E.scope="available" end
        E.Start();M.Render()
    end))
    find:SetEnabled(not scanning)
    view.scanning=scanning or false
    if scope=="slots" and gearQuestCommand() then control(U.Button(M.body,"Open GearQuest",148,openGearQuest)) end
    if picker then
        if scope=="available" or progression and E.slot or leveling and M.width<1100 then
            picker:SetPoint("TOPRIGHT",-18,M.y-height-5)
            height=height+picker:GetHeight()+5
        else
            picker:SetPoint("TOPRIGHT",-18,M.y)
            height=math.max(height,picker:GetHeight())
        end
    end
    M.y=M.y-height-10
    if progression then
        U.Tooltip(scopeButton,scope=="prebis" and "Pre-BiS" or "BiS",{profileText,
            scope=="prebis" and "Pre-raid sources." or "Forever sources, including raid drops.",
            "Ranked, estimated and future scores are ordered separately. Ranks compare each slot against your current gear."})
    end
    if E.trackedDungeon then
        local dungeon=ns.Journal.Get(E.trackedDungeon)
        M.Row("Tracked in "..(dungeon and dungeon.name or E.trackedDungeon),"All dungeons",function() pickSlot(nil,"active") end)
    end
    if E.CatalogScope() and not E.waitingSlot then queueScan() end
    view.scope,view.profile,view.find,view.top=scope,profile,find,M.y
    view.host=U.New("Frame",M.body,nil,"equipmentResults")
    view.host:SetPoint("TOPLEFT",0,0)
    updateResults(true)
end
drawResults=function(job,pending,unavailable,loading,status)
    local C,scope,profile=ns.Connected,view.scope,view.profile
    if scope=="sets" then return E.RenderSets() end
    local leveling=scope=="leveling"
    local slotList=scope=="available" or leveling
    local progression=scope=="prebis" or scope=="bis"
    local slotName=slotNames[E.slot] or "All slots"
    local rows={}
    local listKey=table.concat({scope,ns.char.equipmentSpec or "auto",E.slot or 0,E.query or "",E.sourceFilter or "all",E.gearFilter or "all"},":")
    if E.CatalogScope() and job then
        if not job.sortedRows then
            job.sortedRows={};for _,item in ipairs(job.rows) do job.sortedRows[#job.sortedRows+1]=item end
            table.sort(job.sortedRows,grouped)
        end
        rows=job.sortedRows
    elseif not E.CatalogScope() then rows=targetRows(scope=="completed",scope=="removed") end
    local ranks,bySlot={},{}
    if E.CatalogScope() and job then
        bySlot,ranks=catalogRanks(job,rows)
        if E.slot then rows=bySlot[E.slot] or {} end
    end
    if status then view.status=M.Line(status,"GameFontHighlightSmall") end
    view.preview=#rows>0
    if scope=="slots" then return slotGrid(scope,bySlot,nil,loading) end
    if progression then
        local ranking=job and job.progressionRanking
        if not ranking or ranking.source~=bySlot or ranking.scope~=scope then
            local ranked,positions,topBySlot,best=progressionRows(bySlot,scope=="prebis")
            ranking={source=bySlot,scope=scope,rows=ranked,ranks=positions,topBySlot=topBySlot,best=best}
            if job then job.progressionRanking=ranking end
        end
        rows,ranks=ranking.rows,ranking.ranks
        if job and not loading and not job.error and not job.filter and not profile.fallback then
            for _,entry in ipairs(ns.Data.slots) do
                local slot=entry[1]
                if not job.slot or slot==job.slot then E.targets[slot]=ranking.topBySlot[slot] end
            end
            E.DrawProgress()
        end
        if not E.slot and (not E.query or E.query=="") then return slotGrid(scope,bySlot,ranking.best,loading) end
    elseif scope=="classSets" or scope=="raidTiers" then
        rows=classSetRows(rows,scope=="raidTiers")
        if scope=="raidTiers" then
            M.Line("Equippable set pieces from Forever raids · Open Raid loot for tokens and other drops.","GameFontHighlightSmall")
        else M.Line("Set pieces with a known Forever source","GameFontHighlightSmall") end
    end
    local top=M.y;local height=math.max(240,M.scroll:GetHeight()+top-32)
    local leftWidth=math.floor((M.width-24)*.58)
    local candidates=C.Pane(M.body,leftWidth,height,8,top,"gearCandidates")
    local details=C.Pane(M.body,M.width-leftWidth-24,height,leftWidth+16,top,"gearDetails",true)
    if candidates.context~=listKey then candidates.scroll:SetVerticalScroll(0);candidates.context=listKey end
    local total=#rows
    if slotList or progression or E.query and E.query~="" then
        local filtered={}
        for _,item in ipairs(rows) do
            local group=category(item)
            local filter=E.gearFilter
            local matches=not filter or filter=="all" or filter==group or
                filter=="owned" and item.owned or filter=="upgrade" and item.upgrade
            if leveling then
                local estimate=group=="estimated" and (item.delta or 0)>0
                local gain=item.upgrade or estimate
                matches=(not filter or filter=="gains") and gain or filter=="upgrade" and item.upgrade
                    or filter=="estimated" and estimate or filter=="owned" and gain and item.inBags
                    or filter=="future" and group=="future" and (item.delta or 0)>0
            end
            local source=matchingSource(item,E.sourceFilter)
            local nameMatch=not E.query or E.query=="" or source and
                ((item.info.name or "").." "..(source.source or "").." "..tostring(source.boss or "").." "..item.id):lower():find(E.query,1,true)
            if source and nameMatch and (not (slotList or progression) or (not E.slot or item.slot==E.slot) and matches) then
                filtered[#filtered+1]=item
            end
        end
        rows=filtered
    end
    local function rowKey(item)
        return progression and (item.slot..":"..item.id) or item.id
    end
    local selected,list,selection=nil,{},{}
    for _,item in ipairs(rows) do
        local key=rowKey(item)
        selection[key]=item
        if item.id==(E.wanted or E.selected) and (not progression or not E.selectedSlot or item.slot==E.selectedSlot) then
            selected=item
        end
        local ownership=item.owned and "Owned" or ns.char.farming[item.id] and "Tracked"
        local state=item.usable==false and "Check requirements" or item.referenceOnly and (item.accessReason or "Source reference")
            or (not E.slot or E.slot==item.slot) and item.decision or ("Best fit: "..(slotNames[item.slot] or "Gear"))
        if item.futureRequirement then
            state=(item.decision or "Comparison pending").." · "..item.futureRequirement
        end
        if ownership then state=state and (state.." · "..ownership) or ownership end
        local section=item.setName or (scope=="available" and E.slot and slotNames[E.slot]) or slotNames[item.slot] or "Gear"
        local origin=scope=="available" and matchingSource(item,E.sourceFilter) or item
        local source=origin and origin.source or "Source unavailable"
        local rank=not leveling and ranks[item.slot] and ranks[item.slot][item.id]
        local group=category(item)
        local label=(rank and ("#"..rank.."  ") or "")..item.info.name
        if progression or slotList then
            local hint=categories[group]
            if group~="confirmed" then label=hint.." - "..label end
            if item.info.required and item.info.required>0 then label=label.."  (Lv "..item.info.required..")" end
        end
        if rankScore(item) then
            local score=rankScore(item)
            local high=item.rankCeiling or math.max(item.delta,item.noHitDelta or item.delta)
            local points=score~=high and string.format("%+.1f to %+.1f points",score,high) or string.format("%+.1f points",score)
            state=(state and state.." - " or "")..points
        end
        if E.sourceFilter=="auction" then
            local price=auctionText(item)
            if price then source=price.." - "..source end
        end
        list[#list+1]={value=key,label=label,icon=item.info.icon,iconSize=32,link=item.link,section=section,subtitle=state and (state.." · "..source) or source,subtitleLines=2}
    end
    if not selected and not E.wanted and (not E.selected or (leveling or progression) and not loading) then selected=rows[1] end
    if selected then E.selected=selected.id;E.selectedSlot=progression and selected.slot or nil end
    local reveal=selected and selected.id==E.wanted
    if reveal then E.wanted=nil end
    if #list>0 then C.ScrollJournalList(candidates,list,selected and rowKey(selected),function(key)
        local item=selection[key]
        E.selected=item.id;E.selectedSlot=progression and item.slot or nil
        E.wanted=nil;E.sourceChoice=nil;M.Render()
    end,reveal)
    else C.Read(candidates,function()
        M.Line(slotName,"GameFontNormal")
        if scope=="available" and E.waitingSlot then M.Line("Waiting for the requested item's details.")
        elseif E.CatalogScope() and job and job.error then M.Line("Search stopped. Use Refresh to retry.")
        elseif E.CatalogScope() and (not job or job.running) then
            M.Line("Loading available gear...")
        elseif E.CatalogScope() and pending>0 then M.Line("Waiting for item details from the client.")
        elseif E.sourceFilter or E.query and E.query~="" or leveling and E.gearFilter and E.gearFilter~="gains" then
            M.Line(E.sourceFilter=="auction" and "No matching bind-on-equip items in the loaded results." or "No items match this filter.")
            M.Action("Clear filters",function() E.query="";E.gearFilter=nil;E.sourceFilter=nil;E.selected=nil;E.wanted=nil;M.Render() end,140)
        elseif leveling then
            M.Line("No confirmed upgrades you can equip right now.")
            M.Action(E.slot and "Search this slot" or "Browse all gear",function() pickSlot(E.slot,"available") end,145)
        elseif total>0 then
            M.Line("No items match this filter.")
            M.Action("Clear filters",function() E.query="";E.gearFilter=nil;E.sourceFilter=nil;E.selected=nil;M.Render() end,140)
        elseif scope=="available" and unavailable>0 then M.Line("No eligible results among the loaded items. Use Refresh to retry missing item details.")
        elseif scope=="available" then M.Line("No eligible items found for this slot.")
        elseif scope=="prebis" then M.Line("No sourced pre-raid targets found for your current build and level.")
        elseif scope=="bis" then M.Line("No ranked gear with a confirmed source was found for your current build and level.")
        elseif scope=="classSets" then M.Line("No sourced set pieces are equippable at your current level.")
        elseif scope=="raidTiers" then M.Line("The installed Forever catalog has no confirmed equippable raid-tier pieces for this character.")
        else M.Line("No items in this list.") end
    end,listKey) end
    C.Read(details,function()
        if job and next(job.unknownSlots) then M.Line("Some item slots could not be read. Results are partial.","GameFontHighlightSmall") end
        if job and scope=="available" then
            if job.error then M.Line("Search stopped; see local diagnostics.") end
            if pending>0 and not job.error then M.Line("Loading item details...","GameFontHighlightSmall") end
            if unavailable>0 then M.Line("Item details unavailable: "..unavailable,"GameFontHighlightSmall") end
        end
        if E.CatalogScope() and job and (job.running or pending>0) then
            M.Line("Ranks may change as item data loads.","GameFontHighlightSmall")
        end
        if not selected then
            if E.wanted then
                local loading=E.waitingSlot or job and (job.running or job.pending[E.wanted])
                M.Line(loading and "Looking up the requested item..." or "The requested item is unavailable for this slot. You can choose another item from the list.")
            elseif E.slot and E.CatalogScope() then
                local worn=ns.State.equipment[E.slot]
                M.Heading(slotName.." · Equipped")
                M.Line(itemName(worn) or "Empty slot")
                if scope~="prebis" then M.Action("Pre-BiS for this slot",function() pickSlot(E.slot,"prebis") end,200) end
                if scope~="bis" then M.Action("BiS for this slot",function() pickSlot(E.slot,"bis") end,200) end
                M.Action("Choose another slot",function() pickSlot(nil,scope) end,200)
            else M.Line("Select an item to compare it with your equipment.") end
            return
        end
        local item=sourceRecord(selected)
        if not selected.slot and not E.CatalogScope() then
            M.Heading(item.info.name)
            M.Line(item.source or "Recorded source")
            M.Line((ns.State.owned[item.id] or 0).." currently carried or equipped")
            if item.dungeon then
                local dungeon=ns.Journal.Get(item.dungeon)
                if dungeon then M.Action("Open boss and loot",function() M.OpenDungeonSource(dungeon,item) end,215) end
            end
            if item.quest then M.Action("Inspect quest",function() ns.QuestWorkspace.Details({id=item.quest}) end,180) end
            if ns.char.farming[item.id] then
                if ns.char.activeHunt==item.id then M.Action("Return to guide",G.StopFollowing,185)
                elseif not item.owned then M.Action("Follow in guide",function() G.FollowHunt(item.id) end,185) end
                M.Action("Remove",function() G.UntrackHunt(item.id);M.Render() end,140)
            end
            return
        end
        local itemSlot=slotList and E.slot or selected.slot or 16;local itemSlotName=slotName
        for _,slot in ipairs(ns.Data.slots) do if slot[1]==itemSlot then itemSlotName=slotLabel(slot);break end end
        local rank=not leveling and ranks[itemSlot] and ranks[itemSlot][item.id]
        local group=category(selected)
        local ranking=(progression or slotList) and (" - "..categories[group]..(rank and (" #"..rank) or "")) or ""
        M.Line(itemSlotName..ranking,"GameFontNormal")
        C.ItemTiles({item},function(record) ns.ItemCompare.Show(record) end)
        local required=item.info and not item.info.requiredUnknown and item.info.required
        local ownership=(ns.State.owned[item.id] or 0)>0 and "Owned" or "Not owned"
        M.Line(ownership..(required and required>0 and " - Requires level "..required or ""),"GameFontHighlightSmall")
        local canEquip,eligibility
        if item.info then canEquip,eligibility=G.EquipCheck(item,itemSlot) end
        local decision,advice,requirement=ns.ItemComparison.GearDecision(item,item.info,itemSlot,profile)
        if not E.CatalogScope() and (canEquip==nil or advice and (advice.kind=="pending" or advice.retry)) then
            view.awaiting[item.id]=true
        end
        if decision then M.Line(decision,"GameFontNormal") end
        if rank then
            M.Line("ToonKit ranks by conservative slot score for "..(profile.name or "your build")..". Percentages compare weighted points against equipped gear.","GameFontHighlightSmall")
        end
        if advice and advice.delta and not advice.percent then
            M.Line("No reliable percentage for the available stats and equipped baseline.","GameFontHighlightSmall")
        end
        if advice and type(advice.hitDelta)=="number" and advice.hitDelta~=0 then
            M.Line(string.format("%+.1f points with hit valued · %+.1f if it adds no value",advice.delta,advice.noHitScore),"GameFontHighlightSmall")
        end
        if advice and (advice.effectsUnresolved or advice.profileFallback or advice.kind=="conditional") then
            M.Line("Check the comparison below before replacing your equipped gear.","GameFontHighlightSmall")
        end
        if requirement or not canEquip and eligibility then M.Line(requirement or eligibility,"GameFontHighlightSmall") end
        local value=ns.ItemComparison.VendorValue(item.info,1)
        if value~=nil then M.Line("Verified vendor value · "..ns.Gold.Format(value),"GameFontHighlightSmall") end
        M.Heading("Acquisition")
        M.Line(item.source or "No confirmed acquisition instructions available.")
        local auction=auctionText(item)
        if auction then M.Line(auction,"GameFontHighlightSmall") end
        if item.requirements then M.Line(item.requirements) end
        if item.faction or item.side then M.Line("Faction - "..tostring(item.faction or item.side),"GameFontHighlightSmall") end
        if item.recipeSpell then
            local recipe=ns.Safe(ns.API.Call("C_Spell","GetSpellName",item.recipeSpell))
            M.Line("Recipe - "..(recipe or ("spell #"..item.recipeSpell)).." - More for requirements","GameFontHighlightSmall")
        end
        local sourceFact=ns.Data.editorial.quests[item.quest]
        if sourceFact and sourceFact.objectiveName and sourceFact.choices and (sourceFact.choices[1]==item.id or sourceFact.choices[2]==item.id) then
            M.Line("Wowhead Forever - "..sourceFact.count.." "..sourceFact.objectiveName..". Choose your reward from "..sourceFact.returnNPC.." in the "..sourceFact.room..".","GameFontHighlightSmall")
        end
        local listing=ns.Data.editorial.listing[item.id]
        if listing and item.catalog then
            M.Line("Wowhead Forever - item level "..listing.level..", requires "..listing.requires..". Trash listing only.","GameFontHighlightSmall")
        end
        local access=ns.Forever.Acquisition(item)
        if not access.reachable then
            local text=item.accessReason or access.reason or "Acquisition unconfirmed"
            if access.missing and access.missing[1] and type(access.missing[1])=="number" then
                local questID=access.missing[1]
                text="First complete "..(ns.Safe(ns.API.Call("C_QuestLog","GetTitleForQuestID",questID)) or "quest #"..questID)
            end
            M.Line(text,"GameFontHighlightSmall")
        end
        if item.quest then M.Line("Quest: "..(ns.Safe(ns.API.Call("C_QuestLog","GetTitleForQuestID",item.quest)) or item.quest),"GameFontHighlightSmall") end
        if item.dungeon then
            local dungeon=ns.Journal.Get(item.dungeon)
            if dungeon then M.Line(dungeon.name..(type(item.boss)=="string" and " - "..item.boss or ""),"GameFontHighlightSmall") end
        end
        M.Heading("Compared with equipped")
        local current=ns.State.equipment[itemSlot]
        if current and current.id then
            C.ItemTiles({current},function(record) ns.ItemCompare.Show(record) end)
        else M.Line("Nothing equipped in this slot.","GameFontHighlightSmall") end
        if advice then
            if advice.reason and advice.reason~=eligibility then M.Line(advice.reason,"GameFontHighlightSmall") end
        end
        local offhand=itemSlot==16 and item.info and item.info.equip=="INVTYPE_2HWEAPON" and ns.State.equipment[17]
        if offhand and offhand.id then
            M.Line("Off-hand removed by this two-handed weapon","GameFontHighlightSmall")
            C.ItemTiles({offhand},function(record) ns.ItemCompare.Show(record) end)
        end
        if item.info and item.link then
            local changes,waiting=G.StatDeltas(item,itemSlot)
            if waiting and not E.CatalogScope() then
                view.awaiting[item.id]=true
                if current and current.id then view.awaiting[current.id]=true end
                if offhand and offhand.id then view.awaiting[offhand.id]=true end
            end
            if waiting then M.Line(waiting,"GameFontHighlightSmall") end
            for _,stat in ipairs(changes) do
                M.Line(string.format("%s  %g to %g (%+g)",stat.name,stat.before,stat.after,stat.delta),"GameFontHighlightSmall")
            end
        end
    end,"gear:"..tostring(selected and rowKey(selected))..":"..scope..":"..tostring(E.sourceChoice and E.sourceChoice.source))
    if selected then
        local item=sourceRecord(selected)
        local target=ns.char.farming[item.id]
        local actions={{label="Compare",run=function() ns.ItemCompare.Show(item) end}}
        local chosenSlot=scope=="available" and E.slot or selected.slot or 16
        local usable=item.info and ns.Forever.Acquisition(item).reachable and G.EquipCheck(item,chosenSlot)==true
        if usable then
            actions[#actions+1]={label="Save custom target",run=function()
                local candidate=ns.Copy(item);candidate.capSourceKnown=true
                local slot=scope=="available" and E.slot or selected.slot or 16
                if G.EquipCheck(candidate,slot)==true and G.SetPersonalTarget(slot,candidate,ns.Rules.Cap(),G.HuntProfile()) then
                    E.scope="sets";M.Render()
                else ns.Message("This item cannot be assigned to the selected set slot.") end
            end}
        end
        if not target then actions[#actions+1]={label=scope=="removed" and "Restore" or "Track",run=function()
            if G.PlanReference(item) then ns.char.gearRemovedTargets[item.id]=nil;M.Render() else ns.Message("Load current usable item data before tracking.") end
        end,enabled=usable==true}
        else
            if ns.char.activeHunt==item.id then actions[#actions+1]={label="Return",run=G.StopFollowing}
            elseif not target.obtained and not item.owned then actions[#actions+1]={label="Start hunt",run=function() if not G.FollowHunt(item.id) then ns.Message("This hunt has no actionable current route yet.") end end} end
            actions[#actions+1]={label="Remove",run=function() G.UntrackHunt(item.id);M.Render() end}
        end
        local point=E.sourceChoice and E.sourceChoice.id==item.id and E.sourceChoice or item
        if point.map and point.x and point.y then actions[#actions+1]={label="Map",run=function() C.Map(point) end} end
        local sources={}
        if ns.ItemComparison.AuctionCandidate(item) and M.OpenAuctionItem then
            sources[#sources+1]={"Check auctions",function() M.OpenAuctionItem(item.link or item.info.link) end}
        end
        if item.quest or item.recipeSpell or item.sourceKind=="crafted" then
            sources[#sources+1]={"Acquisition requirements",function() M.OpenGearRequirements(item) end}
        end
        if item.quest and ns.Journey.OnQuest(item.quest) then sources[#sources+1]={"Quest details",function() ns.QuestWorkspace.Details({id=item.quest}) end} end
        if item.dungeon then sources[#sources+1]={item.sourceKind=="raid" and "Raid journal" or "Dungeon journal",function()
            local dungeon=ns.Journal.Get(item.dungeon)
            if not dungeon then ns.Message("No matching Forever dungeon entry.");return end
            M.OpenDungeonSource(dungeon,item)
        end} end
        if selected.alternatives and next(selected.alternatives) then
            sources[#sources+1]={selected.source or "Original source",function() E.sourceChoice=nil;M.Render() end}
            local labels={}
            for label,alternate in pairs(selected.alternatives) do
                if label~=sourceID(selected) and (scope~="prebis" or alternate.sourceKind~="raid") then
                    labels[#labels+1]=label
                end
            end
            table.sort(labels)
            for _,label in ipairs(labels) do
                local alternative=selected.alternatives[label]
                local title=alternative.source or "Other source"
                if alternative.source=="In your bags" and alternative.link then
                    title=title.." - "..(alternative.decision or alternative.link)
                elseif alternative.quest then title=title.." - quest "..alternative.quest end
                sources[#sources+1]={title,function() E.sourceChoice=alternative;M.Render() end}
            end
        end
        local footer={actions[1]}
        local more={}
        for index=2,#actions do
            local action=actions[index]
            if action.label=="Track" or action.label=="Restore" or action.label=="Start hunt" or action.label=="Return" then
                footer[#footer+1]=action
            else
                more[#more+1]={action.label,action.run}
            end
        end
        for _,source in ipairs(sources) do more[#more+1]=source end
        if #more>0 then footer[#footer+1]={label="More",run=function(self)
            view.menuOwner=self
            ns.QuestWorkspace.Menu(self,more,310)
            local menu=ns.QuestWorkspace.menu
            if menu and not menu.gearHook then
                menu.gearHook=true
                menu:HookScript("OnHide",function()
                    if view and view.deferred then view.deferred=nil;refresh(true,true) end
                end)
            end
        end} end
        C.Footer(details,footer,nil,108)
    else C.Footer(details,{}) end
    M.y=top-height-8
end
function M.OpenQuickGear(slot)
    if not slot then return M.OpenEquipmentHome() end
    return M.OpenPage("Equipment",function()
        E.slot=slot;E.scope="available";E.gearFilter=nil;E.sourceFilter=nil;E.selected=nil;E.wanted=nil;E.waitingSlot=nil
        E.sourceChoice=nil;E.sourceFocus=nil;E.inspection=nil;E.query=""
    end)
end
function M.OpenGearCandidate(slot,id,source)
    if not id then return M.OpenQuickGear(slot) end
    return M.OpenPage("Equipment",function()
        E.waitingSlot=nil
        if not slot then
            local info=ns.API.Item(source and source.link or id)
            local slots=info and ns.Data.equipSlots[info.equip]
            if slots then slot=slots[1]
            elseif not info and (ns.API.queued[id] or ns.API.requested[id]) then E.waitingSlot=id end
        end
        E.slot=slot;E.selected=id;E.wanted=id;E.scope="available";E.gearFilter=nil;E.sourceFilter=nil;E.sourceChoice=nil;E.query=""
        E.inspection=id;E.sourceFocus=source or {id=id,source="Requested item",referenceOnly=true}
    end)
end
