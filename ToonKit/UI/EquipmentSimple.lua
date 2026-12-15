local addonName, ns = ...
local M,U,G=ns.Main,ns.UI,ns.Gear
local E={weightRevision=0};ns.EquipmentView=E
local function slotLabel(slot)
    local id,name=slot[1],slot[2]
    return id>=11 and id<=14 and (name.." "..(id%2==1 and "1" or "2")) or name
end
local slotNames={}
for _,slot in ipairs(ns.Data.slots) do slotNames[slot[1]]=slotLabel(slot) end
local sourceChoices={{"all","All sources"},{"owned","In your bags"},{"quest","Quest rewards"},
    {"dungeon","Dungeon drops"},{"raid","Raid drops"},{"crafted","Crafted"},{"vendor","Vendors"},{"world","World drops"}}
local scopes={{"leveling","Leveling upgrades"},{"prebis","Pre-BiS"},{"bis","BiS"},{"classSets","Class sets"},{"raidTiers","Raid tiers"},{"available","Slot search"},
    {"active","Tracked"},{"completed","Completed"},{"removed","Removed"},{"sets","Saved sets"}}
local resultFilters={{"all","All results"},{"upgrade","Upgrades"},{"owned","Owned"}}
local function defaultScope()
    return (ns.State.level or 1)<ns.Rules.Cap() and "leveling" or "prebis"
end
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
    local function matches(source)
        if filter=="owned" then return source.owned==true end
        if filter=="quest" then return source.quest~=nil or source.sourceKind=="quest" end
        if filter=="dungeon" then return source.sourceKind~="raid" and (source.dungeon~=nil or source.sourceKind=="dungeon") end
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
    return not E.scope or E.scope=="leveling" or E.scope=="prebis" or E.scope=="bis" or E.scope=="classSets" or E.scope=="raidTiers" or E.scope=="available"
end
local function available() return (E.slot or E.inspection) and visible() and not M.gearRequirementRecord and not M.showWeights and E.CatalogScope() end
local function refresh(immediate)
    if not visible() then return end
    ns.After("equipmentResults",function()
        if not visible() then return end
        if M.Editing() then M.pendingRefresh=true else M.Render() end
    end,immediate and .05 or .45)
end
local function fresh(job)
    return job and not job.interrupted and job.slot==E.slot and job.scope==(E.scope or defaultScope()) and job.filter==E.sourceFilter
        and job.class==ns.State.class and job.race==ns.State.raceToken and job.faction==ns.State.faction
        and job.focus==E.sourceFocus and job.inspection==E.inspection and job.role==ns.char.playstyle
        and job.buildChoice==ns.char.equipmentSpec
        and job.weights==ns.db.settings.weights and job.weightRevision==E.weightRevision
end
local function needsRefresh(job)
    return not fresh(job) or not job.running and
        (job.talents~=ns.Talents.revision or job.level~=ns.State.level
            or job.inventory~=ns.State.inventoryRevision or job.skills~=(ns.State.skillRevision or 0)
            or job.quests~=ns.State.questRevision)
end
local function sources()
    if E.sourceFocus then coroutine.yield(E.sourceFocus);if E.inspection then return end end
    for _,item in ipairs(ns.State.bags) do
        if item.id and (not item.info or ns.Data.equipSlots[item.info.equip]) then
            coroutine.yield(ns.Forever.BagSource(item.id,item.link))
        end
    end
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
                    for _,observed in ipairs(ns.Journal.ObservedRaidDrops(d,boss)) do coroutine.yield(observed) end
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
local function rankScore(row)
    if row.usable and not row.estimated and not row.referenceOnly and not row.preferredArmor and (row.comparisonKind=="upgrade" or row.comparisonKind=="noUpgrade") then
        return row.rankDelta or row.delta
    end
end
local function rankOrder(a,b)
    local first,second=rankScore(a) or -math.huge,rankScore(b) or -math.huge
    local supportedA=a.upgrade and not a.estimated or false
    local supportedB=b.upgrade and not b.estimated or false
    if supportedA~=supportedB then return supportedA end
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
                candidate.comparisonKind=advice and advice.kind
                candidate.futureRequirement=alternate and alternate.requirement
                candidate.physicalOnlyForCaster=advice and advice.physicalOnlyForCaster
                candidate.healingGearForNonHealer=advice and advice.healingGearForNonHealer
                candidate.preferredArmor=advice and advice.preferredArmor
                candidate.estimated=advice and (advice.effectsUnresolved or advice.profileFallback or advice.kind=="conditional")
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
            if score and not row.estimated then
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
local function score(job,raw,recheck)
    local inspection=raw.id==job.inspection
    if not inspection then
        if job.inspection or not job.slot then return end
        if job.scope=="prebis" and raw.sourceKind=="raid" then return end
        if job.scope=="raidTiers" and raw.sourceKind~="raid" then return end
        if job.scope=="available" and not matchingSource(raw,job.filter) then return end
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
    if not inspection then
        local itemID,_,_,equip=ns.API.Call("C_Item","GetItemInfoInstant",raw.link or raw.id)
        itemID,equip=ns.Safe(itemID),ns.Safe(equip)
        local fits=false
        for _,slot in ipairs(ns.Data.equipSlots[equip] or {}) do
            if slot==job.slot then fits=true;break end
        end
        if not fits then
            if not itemID or not equip then job.unknownSlots[raw.id]=true end
            return
        end
    end
    local info=ns.API.Item(raw.link or raw.id,not inspection and not raw.owned and not raw.liveQuest)
    if not info then
        if ns.API.failed[raw.id] or not ns.API.queued[raw.id] and not ns.API.requested[raw.id] then
            job.unavailable[raw.id]=true;return
        end
        local pending=job.pending[raw.id] or {}
        pending[#pending+1]=raw;job.pending[raw.id]=pending
        return
    end
    local slots=ns.Data.equipSlots[info.equip]
    if not slots or not inspection and raw.required and raw.required>ns.State.level
        and info.required<=ns.State.level then return end
    local record={}
    for key,value in pairs(raw) do if key~="alternatives" then record[key]=value end end
    record.info=info;record.link=raw.link or info.link
    record.accessReason=ns.Forever.Acquisition(raw).reason
    record.priority=sourcePriority(raw)
    record.referenceOnly=record.priority<2
    local decision,comparison,requirement=ns.ItemComparison.GearDecision(record,info,nil,job.profile)
    local slot=comparison and comparison.slot or slots[1]
    local eligible,reason=G.EquipCheck(record,slot)
    local usable=eligible==true
    local retry=comparison and (comparison.kind=="pending" or comparison.retry and comparison.effectsUnresolved)
    local preview=requirement and comparison and comparison.kind~="unusable"
    if not usable and not preview and not inspection and not raw.owned then return end
    record.slot=slot;record.usable=usable;record.eligibilityReason=reason;record.delta=comparison and comparison.delta
    record.rankDelta=comparison and comparison.conservativeScore
    record.rankCeiling=comparison and comparison.optimisticScore
    record.noHitDelta=comparison and comparison.noHitScore
    record.comparisonKind=comparison and comparison.kind
    record.physicalOnlyForCaster=comparison and comparison.physicalOnlyForCaster
    record.healingGearForNonHealer=comparison and comparison.healingGearForNonHealer
    record.preferredArmor=comparison and comparison.preferredArmor
    record.estimated=comparison and (comparison.effectsUnresolved or comparison.profileFallback or comparison.kind=="conditional")
    record.decision=decision
    record.futureRequirement=preview and requirement
    record.upgrade=usable and not record.referenceOnly and ns.Forever.Upgrade(comparison)
    record.owned=(ns.State.owned[raw.id] or 0)>0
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
    if not recheck and retry then job.rechecks[#job.rechecks+1]=raw end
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
        job.error=tostring(err);ns.errors.equipmentScan=job.error;job.running=false
    end
    return ok
end
function E.Start()
    if not E.slot and not E.inspection then return end
    local previous=E.job
    if E.job and E.job.running then E.job.running=false;E.job.interrupted=true end
    ns.errors.equipmentScan=nil
    E.job={slot=E.slot,scope=E.scope or defaultScope(),filter=E.sourceFilter,unknownSlots={},rows={},pending={},unavailable={},byID={},rechecks={},iterator=coroutine.create(sources),running=true,
        inventory=ns.State.inventoryRevision,skills=ns.State.skillRevision or 0,talents=ns.Talents.revision,quests=ns.State.questRevision,level=ns.State.level,
        class=ns.State.class,race=ns.State.raceToken,faction=ns.State.faction,
        focus=E.sourceFocus,inspection=E.inspection,role=ns.char.playstyle,weights=ns.db.settings.weights,weightRevision=E.weightRevision,
        buildChoice=ns.char.equipmentSpec,profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)}
    local job=E.job
    if previous and previous.slot==job.slot and previous.scope==job.scope and previous.filter==job.filter and previous.focus==job.focus and previous.profile and previous.profile.name==job.profile.name
        and previous.class==job.class and previous.role==job.role and previous.buildChoice==job.buildChoice then
        job.previousRows=previous.previousRows or (#previous.rows>0 and previous.rows or nil)
    end
    local firstTick=true
    local function tick()
        if E.job~=job or not job.running then return end
        if not fresh(job) then
            job.running=false;job.interrupted=true;refresh(true);return
        end
        if not available() then job.suspended=true;return end
        local started=type(debugprofilestop)=="function" and debugprofilestop()
        local previousCount,previousSort=#job.rows,job.sortedRows
        for index=1,(started and 60 or 12) do
            local raw,recheck
            if not job.retryIndex then
                local ok
                ok,raw=coroutine.resume(job.iterator)
                if not ok then job.error=tostring(raw);ns.errors.equipmentScan=job.error;job.running=false;break end
                if raw==nil then job.retryIndex=1 end
            end
            if job.retryIndex then
                recheck=true;raw=job.rechecks[job.retryIndex];job.retryIndex=job.retryIndex+1
            end
            if raw==nil then job.running=false;break end
            if raw and not evaluate(job,raw,recheck) then break end
            if started and debugprofilestop()-started>=2 then break end
        end
        if not job.running and not job.error and (#job.rows>0 or not next(job.pending)) then job.previousRows=nil end
        if not job.previousRows and (firstTick or #job.rows~=previousCount or job.sortedRows~=previousSort) or not job.running then refresh(not job.running) end
        firstTick=false
        if job.running then C_Timer.After(0,tick) end
    end
    job.resume=tick
    tick()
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
        E.wanted=nil;E.waitingSlot=nil;return true
    end
    return false
end
local function itemReady()
    if visible() and M.gearRequirementRecord then
        refresh()
        return
    end
    if visible() and not E.CatalogScope() and E.scope~="raidTiers" then refresh() end
    if resolveWaitingSlot() then refresh(true) end
    local job=E.job;if not available() or not fresh(job) or job.error or not next(job.pending) then return end
    local count=0;local started=type(debugprofilestop)=="function" and debugprofilestop()
    for id,items in pairs(job.pending) do
        if ns.API.itemCache[items[1].link or id] or not ns.API.queued[id] and not ns.API.requested[id] then
            job.pending[id]=nil
            if ns.API.failed[id] then job.unavailable[id]=true
            else for _,raw in ipairs(items) do if not evaluate(job,raw) then refresh(true);return end end end
            count=count+1
            if count>=12 or started and debugprofilestop()-started>=2 then break end
        end
    end
    if count>0 then
        if next(job.pending) then ns.After("equipmentItemDrain",itemReady) end
        if not job.running and not next(job.pending) then job.previousRows=nil end
        if not job.previousRows then refresh() end
    end
end
ns.Listen("ITEM_DATA_READY",itemReady)
ns.Listen("EQUIPMENT_WEIGHTS_CHANGED",function() E.weightRevision=E.weightRevision+1 end)
ns.Listen("ITEM_DATA_UNAVAILABLE",function(id)
    local affected
    if E.job and E.job.pending[id] then
        E.job.pending[id]=nil;E.job.unavailable[id]=true;affected=true
        if not E.job.running and not next(E.job.pending) then E.job.previousRows=nil end
    end
    if E.waitingSlot==id then E.waitingSlot=nil;E.wanted=nil;affected=true end
    if affected then refresh(true) end
end)
local function targetRows(completed,removed)
    local rows={}
    for id,target in pairs(removed and ns.char.gearRemovedTargets or ns.char.farming) do
        local done=target.obtained or (ns.State.owned[id] or 0)>0
        if ns.Rules.ForeverContent(target) and (removed or not not done==completed) then
            local info=ns.API.Item(id)
            local slots=info and ns.Data.equipSlots[info.equip]
            if slots and slots[1] then local record=ns.Copy(target);record.id=id;record.info=info;record.link=info.link;record.owned=done;record.slot=slots[1];rows[#rows+1]=record end
        end
    end
    table.sort(rows,function(a,b) if a.slot~=b.slot then return a.slot<b.slot end;return a.info.name<b.info.name end);return rows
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
local function progressionRows(rows,preRaid)
    local targets,ranks,topBySlot={},{},{}
    for _,row in ipairs(rows) do
        if rankScore(row) and not row.physicalOnlyForCaster and not row.healingGearForNonHealer then
            local origin
            local function consider(source)
                if (source.dungeon or source.quest or source.sourceKind)
                    and (not preRaid or source.sourceKind~="raid") and sourcePriority(source)>=2
                    and (not origin or source.source<origin.source) then origin=source end
            end
            consider(row)
            for _,source in pairs(row.alternatives or {}) do consider(source) end
            if origin then
                local candidate={}
                for key,value in pairs(row) do candidate[key]=value end
                candidate.source=origin.source
                if origin~=row then candidate.progressionSource=origin end
                targets[#targets+1]=candidate
            end
        end
    end
    table.sort(targets,function(a,b)
        if a.slot~=b.slot then return a.slot<b.slot end
        if not a.estimated~=not b.estimated then return not a.estimated end
        if rankScore(a)~=rankScore(b) then return rankScore(a)>rankScore(b) end
        return a.id<b.id
    end)
    local slot,count,rank,previous,estimated
    for _,row in ipairs(targets) do
        if slot~=row.slot then
            slot=row.slot;count=0;previous=nil;ranks[slot]={}
        end
        count=count+1
        local score=rankScore(row)
        if score~=previous or row.estimated~=estimated then rank=count end
        ranks[slot][row.id]=rank
        previous,estimated=score,row.estimated
        if rank==1 and not row.estimated and not topBySlot[slot] then topBySlot[slot]=row.id end
    end
    return targets,ranks,topBySlot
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
    E.slot=slot;E.scope=scope or E.scope or defaultScope()
    E.selected=nil;E.selectedSlot=nil;E.wanted=nil;E.inspection=nil;E.sourceFocus=nil
    E.waitingSlot=nil;E.sourceChoice=nil;E.query="";E.gearFilter=nil;E.sourceFilter=nil
end
function M.OpenEquipmentHome()
    M.OpenPage("Equipment",function() setSlot(nil,defaultScope()) end)
end
local function pickSlot(slot,scope)
    setSlot(slot,scope)
    M.Render()
end
local function gearHeader(scope)
    local choices={{value="slots",label="My gear"},{value="leveling",label="Upgrades"},
        {value="prebis",label="Pre-BiS"},{value="bis",label="BiS"},{value="raids",label="Raid loot"},
        {value="active",label="Tracked"}}
    local tabs=U.Options(M.body,choices,scope,M.width-16,function(mode)
        if mode=="raids" then M.OpenPage("Raids",function() M.raidTab="loot" end)
        elseif mode=="slots" then pickSlot(nil,defaultScope())
        else pickSlot(E.slot,mode) end
    end,6)
    tabs:SetPoint("TOPLEFT",8,M.y);M.y=M.y-tabs:GetHeight()-7
    local profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)
    local weights={}
    for stat,value in pairs(G.Weights(profile)) do weights[#weights+1]=stat.."="..tostring(value) end
    table.sort(weights)
    local key=table.concat({ns.Brand.version,ns.API.Client().build or "",G.ProfileKey(profile),ns.State.level or 0,
        table.concat(ns.Talents.totals or {},","),table.concat(weights,",")},":")
    local saved=ns.char.preBisOverview
    if not saved or saved.key~=key then
        saved={key=key,targets={}}
        if profile.valid then ns.char.preBisOverview=saved end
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
        label:SetText("Pre-BiS  ·  "..owned.." / "..total.." top targets owned  ·  "..total.." of "..#ns.Data.slots.." slots ranked  ·  "..(profile.name or "Current build"))
    end
    E.DrawProgress()
    U.Tooltip(bar,"Pre-BiS ownership",{"Select Pre-BiS and a slot to rank its confirmed non-raid sources.",
        "Counts use the best fully scored target per reviewed slot at your current level. Duplicate slots require separate copies."})
    M.y=M.y-32
end
local function wornSlots(scope)
    local width=math.floor((M.width-32)/3)
    local top=M.y
    local height=math.max(61,math.floor((M.scroll:GetHeight()+top-48)/6))
    local function card(i)
        local b=U.Panel(M.body,width,height,8+(i-1)%3*(width+8),top-math.floor((i-1)/3)*(height+7),"equipmentSlot")
        if not b.hit then
            b.hit=CreateFrame("Button",nil,b);b.hit:SetAllPoints()
            b.hit:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        end
        return b
    end
    for i,entry in ipairs(ns.Data.slots) do
        local slot=entry[1];local item=ns.State.equipment[slot]
        local b=card(i)
        b.icon=b.icon or b:CreateTexture(nil,"ARTWORK")
        b.icon:SetSize(38,38);b.icon:SetPoint("LEFT",11,0)
        b.icon:SetTexture(item and item.info and item.info.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        local title=U.Label(b,slotLabel(entry),60,-10,width-73,"GameFontNormal")
        local text=U.Label(b,item and (item.link or item.info and item.info.name) or "Empty slot",60,-14-title:GetStringHeight(),width-70,"GameFontHighlightSmall")
        if text.SetMaxLines then text:SetMaxLines(2) end
        b.hit:SetScript("OnClick",function() pickSlot(slot,scope) end)
        U.Tooltip(b.hit,slotLabel(entry),{"Find "..scope.." candidates for this slot."},item and item.link)
    end
    local b=card(18)
    U.Label(b,"Raid loot",16,-12,width-32,"GameFontNormal")
    U.Label(b,"Hyjal Summit · Barrow Deeps · Onyxia",16,-33,width-32,"GameFontHighlightSmall")
    b.hit:SetScript("OnClick",function() M.OpenPage("Raids",function() M.raidTab="loot" end) end)
    M.y=top-6*height-35
end
function M.Equipment()
    if M.showWeights then return M.GearWeights() end
    if M.gearRequirementRecord then return M.GearRequirementsView() end
    resolveWaitingSlot()
    local C=ns.Connected
    local scope=E.scope or defaultScope()
    gearHeader(scope)
    local leveling=scope=="leveling"
    local slotList=scope=="available" or leveling
    local progression=scope=="prebis" or scope=="bis"
    ns.char.gearRemovedTargets=ns.char.gearRemovedTargets or {}
    local slotName=slotNames[E.slot] or "All slots"
    local last,height=nil,0
    local function control(widget)
        if last then widget:SetPoint("LEFT",last,"RIGHT",8,0) else widget:SetPoint("TOPLEFT",8,M.y) end
        last=widget;height=math.max(height,widget:GetHeight())
        return widget
    end
    local scopeButton=control(choiceMenu(scopes,scope,148,"Choose a gear list",function(value)
        E.scope=value;E.selected=nil;E.wanted=nil;E.sourceChoice=nil;E.inspection=nil;E.sourceFocus=nil;E.query="";E.sourceFilter=nil;E.gearFilter=nil;M.Render()
    end))
    local profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)
    local allocation=table.concat(ns.Talents.totals or {0,0,0}," / ")
    local profileText=(profile.manual and "Playstyle: " or "Auto: ")..
        (profile.valid and (profile.name.." ("..allocation..")") or (ns.Talents.readReason or ns.Talents.detected or "Waiting for native talents"))
    local picker
    if progression or slotList then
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
        local slots={{false,"Choose a slot"}}
        for _,slot in ipairs(ns.Data.slots) do slots[#slots+1]={slot[1],slotNames[slot[1]]} end
        control(choiceMenu(slots,E.slot or false,128,"Choose an equipment slot",function(slot)
            E.slot=slot or nil;E.selected=nil;E.wanted=nil;E.sourceChoice=nil;E.inspection=nil;E.sourceFocus=nil;M.Render()
        end))
        if scope=="available" and E.slot then
            control(choiceMenu(sourceChoices,E.sourceFilter or "all",160,"Choose an acquisition source",function(filter)
                E.inspection=nil;E.sourceFocus=nil;E.sourceFilter=filter;E.selected=nil;E.sourceChoice=nil;M.Render()
            end))
            control(choiceMenu(resultFilters,E.gearFilter or "all",112,"Choose which results to show",function(filter)
                E.gearFilter=filter;E.selected=nil;E.sourceChoice=nil;M.Render()
            end))
        end
    end
    if E.CatalogScope() and not E.slot and not E.inspection then
        if picker then picker:SetPoint("TOPRIGHT",-10,M.y);height=math.max(height,picker:GetHeight()) end
        U.Label(M.body,"Choose an equipped slot to compare its alternatives.",308,M.y-6,M.width-494,"GameFontHighlightSmall")
        M.y=M.y-height-10
        return wornSlots(scope)
    end
    local search=control(U.Edit(M.body,math.min(210,M.width-706),E.query or "",function(value) E.query=value:lower();M.Render() end))
    U.Placeholder(search,"Filter gear by name or source")
    search:SetScript("OnEscapePressed",function(self) self:ClearFocus();E.query="";M.Render() end)
    local scanning=E.CatalogScope() and fresh(E.job) and E.job.running
    local find=control(U.Button(M.body,scanning and "Searching..." or "Refresh",94,function()
        for id in pairs(E.job and E.job.unavailable or {}) do ns.API.failed[id]=nil end
        if not E.CatalogScope() then E.scope=defaultScope() end
        E.Start();M.Render()
    end))
    find:SetEnabled(not scanning)
    if picker then
        if scope=="available" then
            picker:SetPoint("TOPRIGHT",-18,M.y-height-5)
            height=height+picker:GetHeight()+5
        else
            picker:SetPoint("TOPRIGHT",-18,M.y)
            height=math.max(height,picker:GetHeight())
        end
    end
    M.y=M.y-height-10
    if scope=="sets" then return E.RenderSets() end
    if E.CatalogScope() and not E.waitingSlot then
        ns.After("equipmentAutoHunts",function()
            if not available() or E.waitingSlot then return end
            local job=E.job
            if job and job.suspended and fresh(job) then
                job.suspended=nil;job.resume()
            elseif needsRefresh(job) and (not job or not job.running or job.suspended) then E.Start() end
            if E.job and next(E.job.pending) then
                ns.After("requestItems",ns.API.PumpItems)
                if not E.job.running then itemReady() end
            end
        end)
    end
    local job=fresh(E.job) and E.job or nil;local rows={}
    local pending,unavailable=0,0
    if job then
        for _ in pairs(job.pending) do pending=pending+1 end
        for _ in pairs(job.unavailable) do unavailable=unavailable+1 end
    end
    local listKey=table.concat({scope,ns.char.equipmentSpec or "auto",E.slot or 0,E.query or "",E.sourceFilter or "all",E.gearFilter or "all"},":")
    if E.CatalogScope() and job then
        if job.previousRows then
            if not job.previousSorted then
                job.previousSorted={}
                for _,item in ipairs(job.previousRows) do job.previousSorted[#job.previousSorted+1]=item end
                table.sort(job.previousSorted,grouped)
            end
            rows=job.previousSorted
        else
            if not job.sortedRows then
                job.sortedRows={};for _,item in ipairs(job.rows) do job.sortedRows[#job.sortedRows+1]=item end
                table.sort(job.sortedRows,grouped)
            end
            rows=job.sortedRows
        end
    elseif not E.CatalogScope() then rows=targetRows(scope=="completed",scope=="removed") end
    local ranks,bySlot={},{}
    if E.CatalogScope() and job then
        bySlot,ranks=catalogRanks(job,rows)
        if E.slot then rows=bySlot[E.slot] or {} end
    end
    if progression then
        local ranking=job and job.progressionRanking
        if not ranking or ranking.source~=bySlot or ranking.scope~=scope then
            local candidates={}
            for _,slotRows in pairs(bySlot) do
                for _,item in ipairs(slotRows) do candidates[#candidates+1]=item end
            end
            local ranked,positions,topBySlot=progressionRows(candidates,scope=="prebis")
            ranking={source=bySlot,scope=scope,rows=ranked,ranks=positions,topBySlot=topBySlot}
            if job then job.progressionRanking=ranking end
        end
        rows,ranks=ranking.rows,ranking.ranks
        local loading=not job or job.running or pending>0
        if scope=="prebis" and E.slot and not loading and not job.error and not needsRefresh(job) then
            E.targets[E.slot]=ranking.topBySlot[E.slot]
            E.DrawProgress()
        end
        U.Tooltip(scopeButton,scope=="prebis" and "Pre-BiS" or "BiS",{profileText,
            scope=="prebis" and "Confirmed pre-raid sources." or "Confirmed Forever sources, including available raid drops.",
            "Per-slot ranks use the lower score with or without useful hit. Estimated ranks follow comparisons with complete coverage."})
        if E.slot then
            local filtered={}
            for _,item in ipairs(rows) do
                if item.slot==E.slot then filtered[#filtered+1]=item end
            end
            rows=filtered
        end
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
    if slotList or E.query and E.query~="" then
        local filtered={}
        for _,item in ipairs(rows) do
            local slotMatch=not E.slot or fitsSlot(item,E.slot)
            local gearMatch=not leveling and (E.gearFilter=="upgrade" and (item.upgrade or item.futureRequirement and item.comparisonKind=="upgrade")
                or E.gearFilter=="owned" and item.owned
                or not E.gearFilter or E.gearFilter=="all")
            if leveling then gearMatch=item.upgrade==true and not needsRefresh(job) and not job.previousRows end
            local source=scope=="available" and matchingSource(item,E.sourceFilter) or (scope~="available" and item)
            local nameMatch=not E.query or E.query=="" or source and
                ((item.info.name or "").." "..(source.source or "")):lower():find(E.query,1,true)
            if nameMatch and (not slotList or slotMatch and gearMatch and source) then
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
        local state=not fresh(job) and scope=="available" and "Updating"
            or item.usable==false and "Check requirements" or item.referenceOnly and (item.accessReason or "Source reference")
            or (not E.slot or E.slot==item.slot) and item.decision or ("Best fit: "..(slotNames[item.slot] or "Gear"))
        if item.futureRequirement and (fresh(job) or scope~="available") then
            state=(item.decision or "Comparison pending").." · "..item.futureRequirement
        end
        if ownership then state=state and (state.." · "..ownership) or ownership end
        local section=item.setName or (scope=="available" and E.slot and slotNames[E.slot]) or slotNames[item.slot] or "Gear"
        local origin=scope=="available" and matchingSource(item,E.sourceFilter) or item
        local source=origin and origin.source or "Source unavailable"
        local rank=not leveling and (progression or not needsRefresh(job) and not job.previousRows) and ranks[item.slot] and ranks[item.slot][item.id]
        local label=rank and ("#"..rank..(progression and item.estimated and " · Est.  " or "  ")..item.info.name) or item.info.name
        if rankScore(item) then
            local score=rankScore(item)
            local high=item.rankCeiling or math.max(item.delta,item.noHitDelta or item.delta)
            local points=score~=high and string.format("%+.1f to %+.1f points",score,high) or string.format("%+.1f points",score)
            state=points..(state and (" · "..state) or "")
        end
        list[#list+1]={value=key,label=label,icon=item.info.icon,iconSize=32,link=item.link,section=section,subtitle=state and (state.." · "..source) or source,subtitleLines=2}
    end
    if not selected and not E.wanted and (leveling or progression or not E.selected) then selected=rows[1] end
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
        elseif E.CatalogScope() and (not fresh(job) or job.running) then
            M.Line("Loading available gear...")
        elseif E.CatalogScope() and pending>0 then M.Line("Waiting for "..pending.." item details from the client.")
        elseif leveling then
            M.Line("No confirmed upgrades you can equip right now.")
            M.Action("Search this slot",function() E.scope="available";E.selected=nil;M.Render() end,145)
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
        if scope=="available" and job and not fresh(job) then M.Line("Updating recommendations for your current equipment and talents.","GameFontHighlightSmall") end
        if job and scope=="available" then
            if job.error then M.Line("Search stopped; see local diagnostics.") end
            if pending>0 and not job.error then M.Line("Loading item details: "..pending,"GameFontHighlightSmall") end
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
                M.Line(worn and (worn.link or worn.info and worn.info.name or "Reading item...") or "Empty slot")
                if scope~="prebis" then M.Action("Pre-BiS for this slot",function() pickSlot(E.slot,"prebis") end,200) end
                if scope~="bis" then M.Action("BiS for this slot",function() pickSlot(E.slot,"bis") end,200) end
                M.Action("Choose another slot",function() pickSlot(nil,scope) end,200)
            else M.Line("Select an item to compare it with your equipment.") end
            return
        end
        local item=sourceRecord(selected)
        local itemSlot=slotList and E.slot or selected.slot or 16;local itemSlotName=slotName
        for _,slot in ipairs(ns.Data.slots) do if slot[1]==itemSlot then itemSlotName=slotLabel(slot);break end end
        local rank=not leveling and (progression or not needsRefresh(job) and not job.previousRows) and ranks[itemSlot] and ranks[itemSlot][item.id]
        local ranking=rank and ((progression and selected.estimated and " · Estimated rank #" or " · Rank #")..rank)
            or selected.estimated and " · Unranked estimate" or ""
        M.Line(itemSlotName..ranking,"GameFontNormal")
        C.ItemTiles({item},function(record) ns.ItemCompare.Show(record) end)
        local canEquip,eligibility
        if item.info then canEquip,eligibility=G.EquipCheck(item,itemSlot) end
        local decision,advice,requirement=ns.ItemComparison.GearDecision(item,item.info,itemSlot,profile)
        if decision then M.Line(decision,"GameFontNormal") end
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
        if item.requirements then M.Line(item.requirements) end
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
        if item.dungeon then local dungeon=ns.Journal.Get(item.dungeon);if dungeon then M.Line(dungeon.name,"GameFontHighlightSmall") end end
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
        if #more>0 then footer[#footer+1]={label="More",run=function(self) ns.QuestWorkspace.Menu(self,more,310) end} end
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
        if E.job and id and not E.job.byID[id] then
            E.job.running=false;E.job.interrupted=true
        end
    end)
end
