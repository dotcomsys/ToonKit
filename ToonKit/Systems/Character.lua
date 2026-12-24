local addonName, ns = ...
local S={ equipment={}, bags={}, owned={}, quests={}, talents={}, sessionTurnIns={} }; ns.State=S
function S.Identity()
    S.name=ns.Safe(UnitName("player"),"Adventurer")
    local titled=type(UnitPVPName)=="function" and ns.Safe(UnitPVPName("player"))
    local full,realm
    if type(UnitFullName)=="function" then full,realm=UnitFullName("player");full,realm=ns.Safe(full),ns.Safe(realm) end
    S.displayName=type(titled)=="string" and titled~="" and titled~=S.name and titled
        or type(full)=="string" and full~="" and (type(realm)=="string" and realm~="" and full.."-"..realm or full) or S.name
    local label,class,classID=UnitClass("player"); S.class=ns.Safe(class,"UNKNOWN"); S.className=ns.Safe(label,"Unknown"); S.classID=ns.Safe(classID)
    local race,raceToken,raceID=UnitRace("player");S.raceID=ns.Safe(raceID)
    S.race=ns.Safe(race,"Unknown"); S.raceToken=ns.Safe(raceToken,S.race); S.faction=ns.Safe(UnitFactionGroup("player"),"Neutral")
    S.level=ns.Safe(UnitLevel("player"),1)
end
-- ITEM_DATA_LOAD_RESULT invalidates the API cache even on a duplicate reply.
-- Compare its flat, sanitized facts before invalidating the inventory revision.
local function sameItemInfo(old,current)
    if old==current then return true end
    if not old or not current then return false end
    for key,value in pairs(old) do if current[key]~=value then return false end end
    for key in pairs(current) do if old[key]==nil then return false end end
    return true
end
-- The Equipment catalog reads worn items and potential gear in the bags.
-- Keep unknowns in scope until native inventory types resolve.
local function gearCandidate(item)
    return item and item.id and (not item.info or not item.info.equip or ns.Data.equipSlots[item.info.equip])
end
function S.Inventory(dirtyBags)
    local previous,previousSlots=S.bagLookup,S.bagSlots
    local equipment=S.equipment
    local questRevision=S.questRevision
    local refreshQuestData=not previous or S.inventoryQuestRevision~=questRevision
    local changed=not previous or S.inventoryLevel~=S.level
    if refreshQuestData or changed then dirtyBags=nil end
    local layoutChanged=not previousSlots
    S.equipment,S.bags,S.owned={},{},{};S.inventoryItemIDs={};S.bagLookup={}
    for _,slot in ipairs(ns.Data.slots) do
        local old=equipment[slot[1]]
        local current=dirtyBags and old
        if not current then
            local id,link,icon=ns.API.Equipped(slot[1])
            local info=(link or id) and ns.API.Item(link or id)
            if not old or old.id~=id or old.link~=link or old.icon~=icon or not sameItemInfo(old.info,info) then changed=true end
            current={id=id,link=link,icon=icon,info=info}
        end
        S.equipment[slot[1]]=current
        local id=current.id
        if id then S.owned[id]=(S.owned[id] or 0)+1;S.inventoryItemIDs[id]=true end
    end
    local gearChanged=changed
    local previousFree,previousCapacity,bagFree=S.free,S.capacity,S.bagFree
    S.free,S.capacity=0,0;S.bagSlots={};S.bagFree={}
    for _,bag in ipairs(ns.API.Bags()) do
        local slots=ns.Safe(ns.API.Call("C_Container","GetContainerNumSlots",bag),0)
        local free=ns.Safe(ns.API.Call("C_Container","GetContainerNumFreeSlots",bag),0)
        S.bagSlots[bag]=slots;S.bagFree[bag]=free
        local sameCapacity=previousSlots and previousSlots[bag]==slots
        local sameFree=bagFree and bagFree[bag]==free
        if not sameCapacity then layoutChanged=true end
        if not sameCapacity or not sameFree then changed=true end
        local rescan=not dirtyBags or dirtyBags[bag] or not sameCapacity or not sameFree
        S.capacity=S.capacity+slots; S.free=S.free+free
        for slot=1,slots do
            local key=bag..":"..slot
            local old=previous and previous[key]
            local item=not rescan and old
            if not item then
                local raw=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",bag,slot))
                local id=type(raw)=="table" and ns.Safe(raw.itemID) or nil
                local link=type(raw)=="table" and ns.Safe(raw.hyperlink) or nil
                if not id and (type(raw)=="table" or not C_Container or type(C_Container.GetContainerItemInfo)~="function"
                    or ns.API.errors["C_Container.GetContainerItemInfo"]) then
                    id=ns.Safe(ns.API.Call("C_Container","GetContainerItemID",bag,slot))
                end
                if id and not link then link=ns.Safe(ns.API.Call("C_Container","GetContainerItemLink",bag,slot)) end
                item={bag=bag,slot=slot,id=id,link=link}
                if type(raw)=="table" then
                    item.id=ns.Safe(raw.itemID) or item.id
                    item.link=ns.Safe(raw.hyperlink) or item.link
                    local count=ns.Safe(raw.stackCount)
                    item.countKnown=type(count)=="number" and count>0 and count<math.huge and count==math.floor(count)
                    item.count=item.countKnown and count or nil; item.quality=ns.Safe(raw.quality)
                    item.locked=ns.Safe(raw.isLocked,false); item.icon=ns.Safe(raw.iconFileID)
                    item.readable=ns.Safe(raw.isReadable,ns.Safe(raw.IsReadable,false))
                    local binding=ns.Safe(raw.isBound)
                    item.boundKnown=type(binding)=="boolean";item.bound=binding;item.name=ns.Safe(raw.itemName)
                end
                if not item.id and type(item.link)=="string" then item.id=tonumber(item.link:match("item:(%d+)")) end
                if item.id or item.link then
                    item.info=ns.API.Item(item.link or item.id)
                    -- Recheck slot-specific facts on a fresh load even if the
                    -- shared item description turns out to be identical.
                    local same=old and old.id==item.id and old.link==item.link and old.info==item.info
                    item.itemLevel=same and S.inventoryLevel==S.level and old.itemLevel
                        or ns.API.BagItemLevel(bag,slot,item.link,item.info)
                    item.quality=item.quality or (item.info and item.info.quality)
                    item.icon=item.icon or (item.info and item.info.icon) or ns.Safe(ns.API.Call("C_Item","GetItemIconByID",item.id or item.link))
                    if same and not refreshQuestData then item.quest=old.quest
                    else item.quest=ns.Safe(ns.API.Call("C_Container","GetContainerItemQuestInfo",bag,slot)) end
                end
                if not gearChanged and (gearCandidate(old) or gearCandidate(item)) then
                    gearChanged=not old or old.id~=item.id or old.link~=item.link or old.count~=item.count
                        or old.bound~=item.bound or old.itemLevel~=item.itemLevel or not sameItemInfo(old.info,item.info)
                end
                if not changed then
                    local quest,prior=item.quest,old and old.quest
                    changed=not old or old.id~=item.id or old.link~=item.link or old.count~=item.count
                        or old.quality~=item.quality or old.locked~=item.locked or old.bound~=item.bound
                        or old.readable~=item.readable or old.icon~=item.icon or old.itemLevel~=item.itemLevel
                        or not sameItemInfo(old.info,item.info)
                        or type(quest)~=type(prior) or type(quest)=="table" and
                            (ns.Safe(quest.questID)~=ns.Safe(prior.questID) or ns.Safe(quest.isQuestItem)~=ns.Safe(prior.isQuestItem)
                                or ns.Safe(quest.isActive)~=ns.Safe(prior.isActive))
                end
            end
            if item.id then S.owned[item.id]=(S.owned[item.id] or 0)+(item.count or 0);S.inventoryItemIDs[item.id]=true end
            S.bags[#S.bags+1]=item;S.bagLookup[key]=item
        end
    end
    S.inventoryQuestRevision=questRevision;S.inventoryLevel=S.level
    if not changed and S.free==previousFree and S.capacity==previousCapacity then return false end
    S.inventoryRevision=(S.inventoryRevision or 0)+1
    if gearChanged or layoutChanged then S.gearInventoryRevision=S.inventoryRevision end
    -- Advisory metadata must not abort a successful native bag enumeration.
    if ns.InventoryRules then ns.Invoke("inventorySnapshot",ns.InventoryRules.Snapshot) end
    if ns.Gear then ns.Invoke("inventoryFarming",ns.Gear.UpdateFarming) end
    return true,layoutChanged
end
function S.Quests()
    ns.API.questMemoRevision=nil
    S.quests={}
    local count=ns.Safe(ns.API.Call("C_QuestLog","GetNumQuestLogEntries"),0)
    local seen,header={}
    for i=1,count do
        local q=ns.API.Call("C_QuestLog","GetInfo",i)
        local id=q and ns.Safe(q.questID)
        if q and ns.Safe(q.isHeader)==true then
            header=ns.Safe(q.title)
        elseif type(id)=="number" and id>0 and not seen[id]
            and not ns.Safe(q.isHidden,false) and not ns.Safe(q.isTask,false) then
            seen[id]=true
            local objectives=ns.API.Call("C_QuestLog","GetQuestObjectives",id) or {}
            S.quests[#S.quests+1]={ id=id,title=ns.Safe(q.title,"Quest"),level=ns.Safe(q.level,0),index=i,header=header,
                complete=ns.Safe(ns.API.Call("C_QuestLog","IsComplete",id),false),objectives=objectives,
                map=ns.Safe(ns.API.Call("C_QuestLog","GetNextWaypoint",id)),live=true }
        end
    end
    S.questIDs=seen
    table.sort(S.quests,function(a,b)
        if a.complete~=b.complete then return a.complete end
        if a.level~=b.level then return a.level<b.level end
        return a.index<b.index
    end)
    local parts={tostring(#S.quests)}
    local function add(value) parts[#parts+1]=tostring(ns.Safe(value)) end
    for _,q in ipairs(S.quests) do
        add(#(q.objectives or {}))
        add(q.id);add(q.title);add(q.level);add(q.index);add(q.header);add(q.complete);add(q.map)
        for _,o in ipairs(q.objectives or {}) do add(o.text);add(o.finished);add(o.numFulfilled);add(o.numRequired);add(o.type) end
    end
    local signature=table.concat(parts,"\031")
    if S.questSignature==signature then return false end
    S.questSignature=signature;S.questRevision=(S.questRevision or 0)+1
    -- Diagnostic snapshot only. Progression always queries the current native
    -- log; this saved copy must never become completion or acceptance evidence.
    if ns.char then
        local snapshot={level=S.level,recorded=type(GetServerTime)=="function" and ns.Safe(GetServerTime()) or nil,quests={}}
        for _,q in ipairs(S.quests) do
            local record={id=q.id,title=q.title,level=q.level,complete=q.complete,map=q.map,objectives={}}
            for _,o in ipairs(q.objectives or {}) do
                record.objectives[#record.objectives+1]={text=ns.Safe(o.text),finished=ns.Safe(o.finished),numFulfilled=ns.Safe(o.numFulfilled),numRequired=ns.Safe(o.numRequired)}
            end
            snapshot.quests[#snapshot.quests+1]=record
        end
        ns.char.questSnapshot=snapshot
    end
    return true
end
function S.Refresh(kind)
    if not ns.char then return end
    local flags=type(kind)=="table" and kind or {[kind or "all"]=true}
    local changed={}
    if flags.all or flags.identity then S.Identity();changed.identity=true end
    local ownershipChanged=false
    local owned=S.owned
    if flags.all or flags.inventory or flags.bagChanges or flags.identity or flags.equipment then
        local dirty=not (flags.all or flags.inventory or flags.identity or flags.equipment) and flags.bagChanges or nil
        local inventoryChanged,layoutChanged=S.Inventory(dirty)
        if inventoryChanged then
            changed.inventory=true
            if layoutChanged then changed.bagLayout=true end
            for id,count in pairs(S.owned) do if owned[id]~=count then ownershipChanged=true;break end end
            if not ownershipChanged then
                for id in pairs(owned) do if not S.owned[id] then ownershipChanged=true;break end end
            end
            if ownershipChanged then
                for _,record in ipairs(ns.Data.collections) do
                    if record.item and (owned[record.item] or 0)~=(S.owned[record.item] or 0) then
                        changed.books=true;break
                    end
                end
            end
        end
        if flags.equipment then changed.equipment=true end
    end
    if flags.questEvidence then S.questEvidenceRevision=(S.questEvidenceRevision or 0)+1 end
    if flags.reputation then changed.reputation=true end
    if flags.all or flags.quests then if S.Quests() or flags.questEvidence then changed.quests=true end end
    if (flags.all or flags.talents or flags.identity) and ns.Talents then ns.Talents.Read();changed.talents=true end
    if flags.all then changed.all=true end
    if not next(changed) then return end
    S.revision=(S.revision or 0)+1;S.refreshCount=(S.refreshCount or 0)+1
    local journey=ns.Journey
    if journey and (ownershipChanged or ns.Changed(changed,"quests","identity","talents","reputation")) then
        local route,progress=ns.char.route,journey.advanceRevision
        journey.Advance()
        local goal=ns.Navigation and ns.Navigation.goal
        local suppliesChanged=goal and goal.item and (owned[goal.item] or 0)~=(S.owned[goal.item] or 0)
        for id in pairs(goal and goal.optionalSupplies or {}) do
            if (owned[id] or 0)~=(S.owned[id] or 0) then suppliesChanged=true;break end
        end
        if route~=ns.char.route or progress~=journey.advanceRevision or suppliesChanged
            or ownershipChanged and (not goal or goal.t=="vendor" or journey.Speedrunning()) then
            changed.journey=true
        end
    end
    ns.Emit("STATE_CHANGED",changed)
end
function S.QueueRefresh(kind,force)
    S.pendingRefresh=S.pendingRefresh or {};S.pendingRefresh[kind]=S.pendingRefresh[kind] or true
    if force then S.pendingRefresh.questEvidence=true end
    ns.After("characterRefresh",function() local flags=S.pendingRefresh;S.pendingRefresh=nil;if flags then S.Refresh(flags) end end,0.25)
end
local eventKinds={ PLAYER_LEVEL_UP="identity", PLAYER_EQUIPMENT_CHANGED="equipment",
    TRAIT_TREE_CHANGED="talents", TRAIT_TREE_CURRENCY_INFO_UPDATED="talents",
    TRAIT_NODE_CHANGED="talents", TRAIT_NODE_CHANGED_PARTIAL="talents",
    QUEST_LOG_UPDATE="quests", QUEST_WATCH_UPDATE="quests", QUEST_ACCEPTED="quests", QUEST_REMOVED="quests", PLAYER_TALENT_UPDATE="talents",
    TRAIT_CONFIG_UPDATED="talents", TRAIT_CONFIG_CREATED="talents", ACTIVE_TALENT_GROUP_CHANGED="talents", PLAYER_SPECIALIZATION_CHANGED="talents", TRAIT_CONFIG_CHANGED="talents", TRAIT_CONFIG_LIST_UPDATED="talents", SPELLS_CHANGED="talents", ZONE_CHANGED_NEW_AREA="quests" }
for event,kind in pairs(eventKinds) do
    local refreshKind=kind
    local force=event=="QUEST_ACCEPTED" or event=="QUEST_REMOVED"
    ns.On(event,function() S.QueueRefresh(refreshKind,force) end)
end
ns.On("QUEST_DATA_LOAD_RESULT",function(id,success)
    id=ns.Safe(id)
    if ns.Safe(success)==true and id and S.questIDs and S.questIDs[id] then S.QueueRefresh("quests",true) end
end)
local function flushBags()
    local dirty=S.dirtyBags
    S.dirtyBags=nil
    if not dirty or dirty.unknown then S.QueueRefresh("inventory");return end
    S.QueueRefresh("bagChanges")
    local pending=S.pendingRefresh
    if type(pending.bagChanges)~="table" then pending.bagChanges={} end
    for bag in pairs(dirty) do pending.bagChanges[bag]=true end
end
local delayedBags=ns.On("BAG_UPDATE_DELAYED",flushBags)
ns.On("BAG_UPDATE",function(bag)
    bag=ns.Safe(bag)
    S.dirtyBags=S.dirtyBags or {}
    S.dirtyBags[type(bag)=="number" and bag>=0 and bag or "unknown"]=true
    if not delayedBags then flushBags() end
end)
if not delayedBags then ns.On("BAG_CONTAINER_UPDATE",function() S.QueueRefresh("inventory") end) end
ns.On("PLAYER_ENTERING_WORLD",function() S.QueueRefresh("all") end)
ns.On("ITEM_DATA_LOAD_RESULT",function(id,success)
    ns.API.ItemLoaded(id,success)
    if ns.Safe(success,false) then
        id=ns.Safe(id);if type(id)~="number" or id<=0 or id~=math.floor(id) then return end
        S.itemRevision=(S.itemRevision or 0)+1
        if S.inventoryItemIDs and S.inventoryItemIDs[id] then S.QueueRefresh("inventory") end
        S.readyItems=S.readyItems or {};S.readyItems[id]=true
        ns.After("catalogItems",function() local ready=S.readyItems;S.readyItems=nil;ns.Emit("ITEM_DATA_READY",ready) end)
    end
end)
ns.On("SPELL_DATA_LOAD_RESULT",function(_,success) if ns.Safe(success,false) then S.QueueRefresh("talents") end end)
function S.RecordQuest(kind,id)
    id=ns.Safe(id);if not ns.char or type(id)~="number" or id<=0 then return end
    local map,x,y=ns.API.Position()
    local now=type(GetServerTime)=="function" and ns.Safe(GetServerTime()) or nil
    ns.char.questHistory=ns.char.questHistory or {}
    local history=ns.char.questHistory
    local last=history[#history]
    if last and last.kind==kind and last.id==id and last.time==now then return end
    local xp=type(UnitXP)=="function" and ns.Safe(UnitXP("player")) or nil
    local maximum=type(UnitXPMax)=="function" and ns.Safe(UnitXPMax("player")) or nil
    local session=type(GetTime)=="function" and ns.Safe(GetTime()) or nil
    history[#history+1]={kind=kind,id=id,time=now,level=S.level,map=map,x=x,y=y,xp=xp,xpMax=maximum,sessionTime=session}
    if #history>2000 then table.remove(history,1) end
end
ns.On("QUEST_TURNED_IN",function(id)
    id=ns.Safe(id)
    if ns.char and type(id)=="number" then
        S.RecordQuest("turnedIn",id);ns.char.turnedIn[id]=true;S.sessionTurnIns[id]=true
        S.QueueRefresh("quests",true)
    end
end)

-- Repeatable live quests get fresh manual objective state when accepted again.
ns.On("QUEST_ACCEPTED",function(first,second)
    local id=ns.Safe(second) or ns.Safe(first);if not ns.char or not id then return end
    S.sessionTurnIns[id]=nil
    S.RecordQuest("accepted",id)
    local prefix="live:"..id..":"
    for key in pairs(ns.char.goalProgress or {}) do if key:sub(1,#prefix)==prefix then ns.char.goalProgress[key]=nil end end
    if ns.char.liveHidden then ns.char.liveHidden[id]=nil end
end)
ns.On("SKILL_LINES_CHANGED",function()
    S.skillRevision=(S.skillRevision or 0)+1
    S.QueueRefresh("talents")
end)
ns.On("UPDATE_FACTION",function() S.QueueRefresh("reputation") end)

ns.On("ITEM_LOCK_CHANGED",function(bag,slot)
    bag,slot=ns.Safe(bag),ns.Safe(slot)
    if type(bag)~="number" or type(slot)~="number" then return end
    local item=S.bagLookup and S.bagLookup[bag..":"..slot];if not item then return end
    local raw=ns.API.Call("C_Container","GetContainerItemInfo",bag,slot)
    if type(raw)=="table" then item.locked=ns.Safe(raw.isLocked,false);ns.Emit("BAG_LOCK_CHANGED",bag,slot,item.locked) end
end)
