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
    {"dungeon","Dungeon and raid drops"},{"crafted","Crafted"},{"vendor","Vendors"},{"world","World drops"}}
local function matchingSource(item,filter)
    if not filter or filter=="all" then return item end
    local function matches(source)
        if filter=="owned" then return source.owned==true end
        if filter=="quest" then return source.quest~=nil or source.sourceKind=="quest" end
        if filter=="dungeon" then return source.dungeon~=nil or source.sourceKind=="dungeon" or source.sourceKind=="raid" end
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
    return not E.scope or E.scope=="prebis" or E.scope=="classSets" or E.scope=="raidTiers" or E.scope=="available"
end
local function available() return visible() and not M.gearRequirementRecord and not M.showWeights and E.CatalogScope() end
local function refresh(immediate)
    if not visible() then return end
    ns.After("equipmentResults",function()
        if not visible() then return end
        if M.Editing() then M.pendingRefresh=true else M.Render() end
    end,immediate and .05 or .45)
end
local function fresh(job)
    return job and not job.interrupted
        and job.class==ns.State.class and job.race==ns.State.raceToken and job.faction==ns.State.faction
        and job.focus==E.sourceFocus and job.inspection==E.inspection and job.role==ns.char.playstyle
        and job.weights==ns.db.settings.weights and job.weightRevision==E.weightRevision
end
local function needsRefresh(job)
    return not fresh(job) or not job.running and
        (job.talents~=ns.Talents.revision or job.level~=ns.State.level)
end
local function sources()
    if E.sourceFocus then coroutine.yield(E.sourceFocus) end
    for _,item in ipairs(ns.State.bags) do
        if item.id and (not item.info or ns.Data.equipSlots[item.info.equip]) then
            coroutine.yield({id=item.id,link=item.link,source="In your bags",owned=true})
        end
    end
    local support=ns.Data.questSupport
    if support and support.quests then
        for _,active in ipairs(ns.State.quests) do
            local quest=support.quests[active.id]
            for _,item in ipairs(quest and quest.rewards or {}) do
                coroutine.yield({id=item,source=active.title.." · Active quest reward",sourceKind="quest",
                    quest=active.id,liveQuest=true,sourceKnown=true,provenance=quest.source})
            end
        end
    end
    for _,item in ipairs(ns.Data.gearSources or {}) do coroutine.yield(item) end
    local knownRewards={}
    for _,dungeon in ipairs(ns.Data.dungeons or {}) do
        for _,quest in ipairs(dungeon) do
            coroutine.yield(false)
            if ns.Rules.ForeverContent(dungeon) and quest.foreverLive and quest.id and quest.title and ns.Journal.QuestAccess(quest) then
                local rewardIDs=knownRewards[quest.id] or {};knownRewards[quest.id]=rewardIDs
                for _,reward in ipairs(quest.choice or {}) do
                    if type(reward.id)=="number" then
                        rewardIDs[reward.id]=true
                        coroutine.yield({id=reward.id,source=quest.title.." · Quest reward",sourceKind="quest",
                            quest=quest.id,faction=quest.side,classes=quest.class and {quest.class},
                            required=quest.req,foreverLive=true,sourceKnown=true,provenance=quest.source,
                            requirements=quest.rewardLayoutUnknown and "Check the quest panel for the reward choices." or nil})
                    end
                end
            end
        end
    end
    for id,quest in pairs(support and support.quests or {}) do
        coroutine.yield(false)
        local meta=support.meta[id]
        if #(quest.rewards or {})>0 and ns.Journal.QuestAccess({id=id,req=meta and meta.min}) then
            local active=ns.Journey.OnQuest(id)
            local title=quest.name or meta and meta.name or ("Quest #"..id)
            for _,item in ipairs(quest.rewards) do
                if not knownRewards[id] or not knownRewards[id][item] then
                    coroutine.yield({id=item,source=title.." · Quest reward",sourceKind="quest",quest=id,
                        required=meta and meta.min,sourceKnown=active==true,provenance=quest.source,
                        requirements="Check the native quest panel for reward choices and availability."})
                end
            end
        end
    end
    for _,d in ipairs(ns.Data.journals or {}) do if ns.Rules.ForeverContent(d) then
        coroutine.yield(false)
        local raid=d.kind=="raid" or d.isRaid==true or d.raid==true
        for _,boss in ipairs(d.encounters or {}) do if ns.Rules.ForeverContent(boss) then
            for _,item in ipairs(boss.loot or {}) do if ns.Rules.ForeverContent(item) then
                coroutine.yield({id=item.id,source=d.name..": "..boss.name,dungeon=d.key,classes=item.classes,sourceKind=raid and "raid" or "dungeon",
                    boss=boss.name,bossKey=boss.id,referenceOnly=item.referenceOnly,
                    foreverLive=d.foreverLive==true,sourceKnown=d.foreverLive==true and not item.referenceOnly})
            end end
        end end
    end end
end
local function sourcePriority(raw)
    if raw.source=="In your bags" and raw.owned then return 3 end
    if raw.referenceOnly or raw.sourceKnown==false or not G.SourceConditions(raw)
        or raw.quest and ns.API.QuestDone(raw.quest) then return 0 end
    return (raw.sourceKnown or raw.foreverLive or raw.capSourceKnown) and 2 or 1
end
local comparisonOrder={upgrade=3,noUpgrade=2,unusable=1,pending=0}
local function better(a,b)
    if a.usable~=b.usable then return a.usable==true end
    if not not a.upgrade~=not not b.upgrade then return not not a.upgrade end
    if a.referenceOnly~=b.referenceOnly then return not a.referenceOnly end
    local first,second=comparisonOrder[a.comparisonKind] or 0,comparisonOrder[b.comparisonKind] or 0
    if first~=second then return first>second end
    if (a.delta or -math.huge)~=(b.delta or -math.huge) then return (a.delta or -math.huge)>(b.delta or -math.huge) end
    return a.id<b.id
end
local function grouped(a,b)
    if a.setName and b.setName and a.setName~=b.setName then return a.setName<b.setName end
    if a.slot~=b.slot then return a.slot<b.slot end
    return better(a,b)
end
local function fitsSlot(item,slot)
    for _,id in ipairs(ns.Data.equipSlots[item.info.equip] or {}) do if id==slot then return true end end
    return false
end
local function score(job,raw,recheck)
    local inspection=raw.id==job.inspection
    if type(raw.id)~="number" or not ns.Rules.ForeverContent(raw) or not inspection and
        (raw.required and raw.required>ns.State.level or not G.SourceConditions(raw)) then return end
    local existing=job.byID[raw.id]
    local variant=existing and raw.source=="In your bags" and existing.source==raw.source and raw.link and raw.link~=existing.link
    if existing and not variant and not (recheck and raw.source==existing.source and (not raw.link or raw.link==existing.link))
        and sourcePriority(raw)<=existing.priority then
        if raw.source and existing.source~=raw.source then
            existing.alternatives=existing.alternatives or {};existing.alternatives[raw.source]=raw
        end
        return
    end
    if not inspection then
        local itemID,_,_,equip,_,classID=ns.API.Call("C_Item","GetItemInfoInstant",raw.link or raw.id)
        itemID,equip,classID=ns.Safe(itemID),ns.Safe(equip),ns.Safe(classID)
        if itemID==raw.id and type(equip)=="string" then
            local knownNonEquipment=equip=="" and type(classID)=="number" and classID~=2 and classID~=4
            if knownNonEquipment then return end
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
    if not slots or not inspection and type(info.required)=="number" and info.required>ns.State.level then return end
    local record={}
    for key,value in pairs(raw) do if key~="alternatives" then record[key]=value end end
    record.info=info;record.link=raw.link or info.link
    record.priority=sourcePriority(raw)
    record.referenceOnly=record.priority<2
    local comparison=ns.ItemComparison.Cached(record.id,record.link)
    local slot=comparison and comparison.slot or slots[1]
    local eligible,reason=G.EquipCheck(record,slot)
    local usable=eligible==true
    if not recheck and comparison and (comparison.kind=="pending" or comparison.retry and comparison.effectsUnresolved) then
        job.rechecks[#job.rechecks+1]=raw
    end
    if not usable and not inspection and not raw.owned then return end
    record.slot=slot;record.usable=usable;record.eligibilityReason=reason;record.delta=comparison and comparison.delta
    record.comparisonKind=comparison and comparison.kind
    record.decision=ns.ItemComparison.StatusText(comparison,comparison and comparison.kind=="upgrade")
    record.upgrade=usable and not record.referenceOnly and comparison and comparison.kind=="upgrade"
    record.owned=(ns.State.owned[raw.id] or 0)>0
    if variant and not better(record,existing) then return end
    if existing then
        record.rowIndex=existing.rowIndex;record.alternatives=existing.alternatives or {}
        if existing.source and existing.source~=record.source then record.alternatives[existing.source]=existing end
        if record.source then record.alternatives[record.source]=nil end
        existing.alternatives=nil
    else record.rowIndex=#job.rows+1 end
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
    local previous=E.job
    if E.job and E.job.running then E.job.running=false;E.job.interrupted=true end
    ns.errors.equipmentScan=nil
    E.job={rows={},pending={},unavailable={},byID={},rechecks={},iterator=coroutine.create(sources),running=true,
        inventory=ns.State.inventoryRevision,skills=ns.State.skillRevision or 0,talents=ns.Talents.revision,quests=ns.State.questRevision,level=ns.State.level,
        class=ns.State.class,race=ns.State.raceToken,faction=ns.State.faction,
        focus=E.sourceFocus,inspection=E.inspection,role=ns.char.playstyle,weights=ns.db.settings.weights,weightRevision=E.weightRevision}
    local job=E.job
    if previous and previous.focus==job.focus then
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
        for index=1,12 do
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
        if not job.running and not job.error and not next(job.pending) then job.previousRows=nil end
        if not job.previousRows and (firstTick or #job.rows~=previousCount or job.sortedRows~=previousSort) or not job.running then refresh(not job.running) end
        firstTick=false
        if job.running then C_Timer.After(.03,tick) end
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
        if not M.gearRequirementRecord.reagentLookup then refresh() end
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
        or (E.scope==nil or E.scope=="available") and matchingSource(selected,E.sourceFilter)
    if not alternate or alternate==selected then return selected end
    local item=ns.Copy(alternate)
    item.info=ns.API.Item(item.link or item.id)
    item.link=item.link or item.info and item.info.link;item.slot=selected.slot;item.owned=selected.owned
    item.referenceOnly=sourcePriority(item)<2
    return item
end
local function progress(label,owned,total)
    M.Line(("%s · %d/%d owned"):format(label,owned,total),"GameFontNormal")
    local bar=U.New("StatusBar",M.body,nil,"gearSetProgress")
    bar:SetPoint("TOPLEFT",8,M.y);bar:SetSize(M.width-16,12)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8");bar:SetStatusBarColor(.32,.68,.36)
    bar.back=bar.back or bar:CreateTexture(nil,"BACKGROUND")
    bar.back:SetAllPoints();bar.back:SetColorTexture(.16,.13,.08,1)
    bar:SetMinMaxValues(0,math.max(1,total));bar:SetValue(owned)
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
local function automaticPreBis(rows)
    local targets,bySlot={},{}
    for _,row in ipairs(rows) do
        if row.usable and row.delta and not row.referenceOnly and not bySlot[row.slot] then
            local origin=row
            if origin.owned then
                origin=nil
                for _,source in pairs(row.alternatives or {}) do
                    if sourcePriority(source)>=2 and source.sourceKind~="raid"
                        and (not origin or source.source<origin.source) then origin=source end
                end
            end
            if origin and origin.sourceKind~="raid" and (origin.dungeon or origin.quest or origin.sourceKind) then
                local candidate={}
                for key,value in pairs(row) do candidate[key]=value end
                candidate.source=origin.source
                if origin~=row then candidate.progressionSource=origin end
                bySlot[row.slot]=candidate
            end
        end
    end
    local main=bySlot[16]
    if main and main.info.equip=="INVTYPE_2HWEAPON" then bySlot[17]=nil end
    for _,slot in ipairs(ns.Data.slots) do
        local target=bySlot[slot[1]]
        if target then targets[#targets+1]=target end
    end
    return targets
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
function M.Equipment()
    if M.showWeights then return M.GearWeights() end
    if M.gearRequirementRecord then return M.GearRequirementsView() end
    resolveWaitingSlot()
    local C=ns.Connected
    local scope=E.scope or "prebis"
    ns.char.gearRemovedTargets=ns.char.gearRemovedTargets or {}
    local slotName=slotNames[E.slot] or "All slots"
    local profile=ns.ItemComparison.Profile()
    local allocation=table.concat(ns.Talents.totals or {0,0,0}," / ")
    M.Line((profile.manual and "Playstyle: " or "Auto: ")..(profile.valid and (profile.name.." ("..allocation..")") or (ns.Talents.readReason or ns.Talents.detected or "Waiting for native talents")),"GameFontNormal")
    local find=U.Button(M.body,E.job and E.job.running and "Searching…" or "Refresh results",145,function()
        for id in pairs(E.job and E.job.unavailable or {}) do ns.API.failed[id]=nil end
        if not E.CatalogScope() then E.scope="prebis" end
        E.Start();M.Render()
    end)
    find:SetPoint("TOPLEFT",8,M.y);find:SetEnabled(not E.job or not E.job.running)
    local search=U.Edit(M.body,math.max(140,math.min(260,M.width-180)),E.query or "",function(value) E.query=value:lower();M.Render() end)
    search:SetPoint("LEFT",find,"RIGHT",10,0);U.Placeholder(search,"Filter gear by name or source")
    search:SetScript("OnEscapePressed",function(self) self:ClearFocus();E.query="";M.Render() end)
    M.y=M.y-math.max(find:GetHeight(),search:GetHeight())-10
    local tabs=U.Options(M.body,{{value="prebis",label="Pre-BiS"},{value="classSets",label="Class sets"},
        {value="raidTiers",label="Raid tiers"},{value="available",label="All gear"},{value="active",label="Tracked"},
        {value="completed",label="Completed"},{value="removed",label="Removed"},{value="sets",label="Saved sets"}},
        scope,M.width-16,function(value) E.scope=value;E.selected=nil;E.wanted=nil;E.sourceChoice=nil;M.Render() end,4)
    tabs:SetPoint("TOPLEFT",8,M.y);M.y=M.y-tabs:GetHeight()-8
    if scope=="sets" then return E.RenderSets() end
    if scope=="available" then
        local function setSlot(slot)
            E.slot=slot;E.selected=nil;E.wanted=nil;E.sourceChoice=nil;M.Render()
        end
        local slots=U.Button(M.body,slotName,150,function(self)
            local choices={{"All slots",function() setSlot(nil) end}}
            for _,slot in ipairs(ns.Data.slots) do
                local id=slot[1]
                choices[#choices+1]={slotNames[id],function() setSlot(id) end}
            end
            ns.QuestWorkspace.Menu(self,choices,185)
        end)
        slots:SetPoint("TOPLEFT",8,M.y)
        local sourceLabel="All sources"
        for _,choice in ipairs(sourceChoices) do if choice[1]==E.sourceFilter then sourceLabel=choice[2];break end end
        local sourcesButton=U.Button(M.body,sourceLabel,170,function(self)
            local choices={}
            for _,choice in ipairs(sourceChoices) do
                local filter=choice[1]
                choices[#choices+1]={choice[2],function() E.sourceFilter=filter;E.selected=nil;E.sourceChoice=nil;M.Render() end}
            end
            ns.QuestWorkspace.Menu(self,choices,215)
        end)
        sourcesButton:SetPoint("LEFT",slots,"RIGHT",8,0)
        local display=U.Options(M.body,{{value="all",label="All gear"},{value="upgrade",label="Upgrades"},{value="owned",label="Owned"}},
            E.gearFilter or "all",330,function(filter) E.gearFilter=filter;E.selected=nil;E.sourceChoice=nil;M.Render() end,3)
        display:SetPoint("LEFT",sourcesButton,"RIGHT",12,0)
        M.y=M.y-math.max(slots:GetHeight(),sourcesButton:GetHeight(),display:GetHeight())-9
    end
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
    local job=E.job;local rows={}
    local pending,unavailable=0,0
    if job then
        for _ in pairs(job.pending) do pending=pending+1 end
        for _ in pairs(job.unavailable) do unavailable=unavailable+1 end
    end
    local listKey=table.concat({scope,E.slot or 0,E.query or "",E.sourceFilter or "all",E.gearFilter or "all"},":")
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
    if scope=="prebis" then
        rows=automaticPreBis(rows)
        local ids={}
        for _,row in ipairs(rows) do ids[#ids+1]=row.id end
        local owned,total=ownedPieces(ids)
        progress("Pre-BiS · eligible targets at level "..ns.State.level,owned,total)
    elseif scope=="classSets" or scope=="raidTiers" then
        rows=classSetRows(rows,scope=="raidTiers")
        if scope=="raidTiers" then
            M.Line("Barrow Deeps, Hyjal Summit, and Onyxia’s Lair · announced for December 9, 2026","GameFontHighlightSmall")
        else M.Line("Set pieces with a known Forever source","GameFontHighlightSmall") end
    end
    local top=M.y;local height=math.max(240,M.scroll:GetHeight()+top-32)
    local leftWidth=math.floor((M.width-24)*.58)
    local candidates=C.Pane(M.body,leftWidth,height,8,top,"gearCandidates")
    local details=C.Pane(M.body,M.width-leftWidth-24,height,leftWidth+16,top,"gearDetails",true)
    if candidates.context~=listKey then candidates.scroll:SetVerticalScroll(0);candidates.context=listKey end
    local total=#rows
    if scope=="available" or E.query and E.query~="" then
        local filtered={}
        for _,item in ipairs(rows) do
            local slotMatch=not E.slot or fitsSlot(item,E.slot)
            local gearMatch=E.gearFilter=="upgrade" and item.upgrade or E.gearFilter=="owned" and item.owned
                or not E.gearFilter or E.gearFilter=="all"
            local source=scope=="available" and matchingSource(item,E.sourceFilter) or (scope~="available" and item)
            local nameMatch=not E.query or E.query=="" or source and
                ((item.info.name or "").." "..(source.source or "")):lower():find(E.query,1,true)
            if nameMatch and (scope~="available" or slotMatch and gearMatch and source) then
                filtered[#filtered+1]=item
            end
        end
        rows=filtered
    end
    local selected,list=nil,{}
    for _,item in ipairs(rows) do
        if item.id==(E.wanted or E.selected) then selected=item end
        local ownership=item.owned and "Owned" or ns.char.farming[item.id] and "Tracked"
        local state=not fresh(job) and scope=="available" and "Updating"
            or item.usable==false and "Check requirements" or item.referenceOnly and "Source reference"
            or (not E.slot or E.slot==item.slot) and item.decision or ("Best fit: "..(slotNames[item.slot] or "Gear"))
        if ownership then state=state and (state.." · "..ownership) or ownership end
        local section=item.setName or (scope=="available" and E.slot and slotNames[E.slot]) or slotNames[item.slot] or "Gear"
        local origin=scope=="available" and matchingSource(item,E.sourceFilter) or item
        local source=origin and origin.source or "Source unavailable"
        list[#list+1]={value=item.id,label=item.info.name,icon=item.info.icon,iconSize=32,link=item.link,section=section,subtitle=state and (state.." · "..source) or source,subtitleLines=2}
    end
    if not selected and not E.wanted and not E.selected then selected=rows[1] end
    if selected then E.selected=selected.id end
    local reveal=selected and selected.id==E.wanted
    if reveal then E.wanted=nil end
    if #list>0 then C.ScrollJournalList(candidates,list,E.selected,function(id) E.selected=id;E.wanted=nil;E.sourceChoice=nil;M.Render() end,reveal,2)
    else C.Read(candidates,function()
        M.Line(slotName,"GameFontNormal")
        if scope=="available" and E.waitingSlot then M.Line("Waiting for the requested item’s details.")
        elseif E.CatalogScope() and job and job.error then M.Line("Search stopped. Use Refresh results to retry.")
        elseif E.CatalogScope() and (not fresh(job) or job.running) then
            M.Line("Loading available gear…")
        elseif E.CatalogScope() and pending>0 then M.Line("Waiting for "..pending.." item details from the client.")
        elseif total>0 then
            M.Line("No items match this filter.")
            M.Action("Clear filters",function() E.query="";E.slot=nil;E.gearFilter=nil;E.sourceFilter=nil;E.selected=nil;M.Render() end,140)
        elseif scope=="available" and unavailable>0 then M.Line("No eligible results among the loaded items. Use Refresh results to retry missing item details.")
        elseif scope=="available" then M.Line("No eligible items found for this slot.")
        elseif scope=="prebis" then M.Line("No sourced pre-raid targets found for your current build and level.")
        elseif scope=="classSets" then M.Line("No sourced set pieces are equippable at your current level.")
        elseif scope=="raidTiers" then M.Line("The installed Forever catalog has no confirmed equippable raid-tier pieces for this character.")
        else M.Line("No items in this list.") end
    end,listKey) end
    C.Read(details,function()
        if scope=="available" and job and not fresh(job) then M.Line("Updating recommendations for your current equipment and talents.","GameFontHighlightSmall") end
        if job and scope=="available" then
            if job.error then M.Line("Search stopped; see local diagnostics.") end
            if pending>0 and not job.error then M.Line("Loading item details: "..pending,"GameFontHighlightSmall") end
            if unavailable>0 then M.Line("Item details unavailable: "..unavailable,"GameFontHighlightSmall") end
        end
        if not selected then
            if E.wanted then
                local loading=E.waitingSlot or job and (job.running or job.pending[E.wanted])
                M.Line(loading and "Looking up the requested item…" or "The requested item is unavailable for this slot. You can choose another item from the list.")
            else M.Line("Select an item to see where it comes from and compare it with your equipment.") end
            return
        end
        local item=sourceRecord(selected)
        local itemSlot=scope=="available" and E.slot or selected.slot or 16;local itemSlotName=slotName
        for _,slot in ipairs(ns.Data.slots) do if slot[1]==itemSlot then itemSlotName=slotLabel(slot);break end end
        M.Line(itemSlotName,"GameFontNormal")
        C.ItemTiles({item},function(record) ns.ItemCompare.Show(record) end)
        local canEquip,eligibility
        if item.info then canEquip,eligibility=G.EquipCheck(item,itemSlot) end
        local decision,advice=ns.ItemComparison.ItemDecision(item.id,item.link,item.info,itemSlot)
        if decision then M.Line(decision,"GameFontNormal") end
        if not canEquip and eligibility then M.Line(eligibility,"GameFontHighlightSmall") end
        local value=ns.ItemComparison.VendorValue(item.info,1)
        if value~=nil then M.Line("Verified vendor value · "..ns.Gold.Format(value),"GameFontHighlightSmall") end
        M.Heading("Acquisition")
        M.Line(item.source or "No confirmed acquisition instructions available.")
        if item.requirements then M.Line(item.requirements) end
        if item.referenceOnly or item.reference then M.Line("Source reference; current acquisition is unconfirmed.","GameFontHighlightSmall") end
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
        if item.info and item.link then
            local changes,waiting=G.StatDeltas(item,itemSlot)
            if waiting then M.Line(waiting,"GameFontHighlightSmall") end
            for _,stat in ipairs(changes) do
                M.Line(string.format("%s  %g to %g (%+g)",stat.name,stat.before,stat.after,stat.delta),"GameFontHighlightSmall")
            end
        end
    end,"gear:"..tostring(E.selected)..":"..scope..":"..tostring(E.sourceChoice and E.sourceChoice.source))
    if selected then
        local item=sourceRecord(selected)
        local target=ns.char.farming[item.id]
        local actions={{label="Compare",run=function() ns.ItemCompare.Show(item) end}}
        if selected.usable and not item.referenceOnly and not item.reference and (selected.priority or 0)>=2 then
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
        end,enabled=item.info~=nil and selected.usable~=false and not item.referenceOnly and not item.reference}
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
        if item.dungeon then sources[#sources+1]={"Dungeon journal",function()
            local dungeon=ns.Journal.Get(item.dungeon)
            if not dungeon then ns.Message("No matching Forever dungeon entry.");return end
            M.OpenDungeonSource(dungeon,item)
        end} end
        if selected.alternatives then
            sources[#sources+1]={selected.source or "Original source",function() E.sourceChoice=selected;M.Render() end}
            local labels={}
            for label in pairs(selected.alternatives) do labels[#labels+1]=label end
            table.sort(labels)
            for _,label in ipairs(labels) do
                local alternative=selected.alternatives[label]
                sources[#sources+1]={label,function() E.sourceChoice=alternative;M.Render() end}
            end
        end
        if #sources>0 then actions[#actions+1]={label="Source",run=function(self) ns.QuestWorkspace.Menu(self,sources,340) end} end
        C.Footer(details,actions)
    else C.Footer(details,{}) end
    M.y=top-height-8
end
function M.OpenQuickGear(slot)
    if not slot then return M.OpenPage("Equipment") end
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
