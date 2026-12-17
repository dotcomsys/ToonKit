local addonName, ns = ...
local T=ns.Talents
function T.Key(tree,index)
    local definition=T.Definitions()[tree] and T.Definitions()[tree].talents[index]
    return tree..":"..tostring(definition and definition.node or index)
end
function T.Definition(key)
    if type(key)~="string" then return end
    local tree,node=key:match("^(%d+):(%d+)$");tree=tonumber(tree);node=tonumber(node)
    local group=tree and T.Definitions()[tree]
    for index,definition in ipairs(group and group.talents or {}) do
        if definition.node==node then return definition,tree,index end
    end
end
local function record(value)
    local clean=ns.Safe(value)
    if type(clean)=="table" then return clean end
end
local function amount(value)
    value=ns.Safe(value)
    if type(value)=="number" and value>=0 and value<math.huge and value==math.floor(value) then return value end
end
function T.NativeConfig()
    local group=ns.Safe(ns.API.Call("C_SpecializationInfo","GetActiveSpecGroup"))
    local candidates={}
    local grouped=group and ns.Safe(ns.API.Call("C_SpecializationInfo","GetCombatConfigIDForSpecGroup",group))
    local active=ns.Safe(ns.API.Call("C_ClassTalents","GetActiveConfigID"))
    if type(grouped)=="number" and grouped>0 then candidates[#candidates+1]=grouped end
    if type(active)=="number" and active>0 and active~=grouped then candidates[#candidates+1]=active end
    for _,id in ipairs(candidates) do
        local info=record(ns.API.Call("C_Traits","GetConfigInfo",id))
        local trees=info and record(info.treeIDs)
        if trees and #trees>0 then return id,trees end
    end
end
function T.NativeRank(node)
    node=record(node)
    if not node then return end
    -- activeRank and currentRank can include effects that cost no points.
    -- A reported zero purchase count takes precedence over both.
    local purchased,increased=amount(node.ranksPurchased),amount(node.ranksIncreased)
    local current,active=amount(node.currentRank),amount(node.activeRank)
    local entry=record(node.activeEntry)
    local effective=active or current or entry and amount(entry.rank)
    if purchased then return purchased,true,effective,increased end
    if increased and increased>0 then return nil,false,effective,increased end
    return current or effective,false,effective,increased
end
local function switchLayout(char,fingerprint)
    -- A temporary layout change must never overwrite plans. Cache all
    -- editing state and restore it only for the identical native tree.
    char.legacyTalentPlans=char.legacyTalentPlans or {}
    local archive=char.legacyTalentPlans
    if next(char.builds or {}) or next(char.draft or {}) or next(char.draftOrder or {}) or char.activeBuild then
        archive[#archive+1]={build=char.nativeTalentStamp or "historical",identity=char.nativeTalentIdentity,
            builds=ns.Copy(char.builds or {}),draft=ns.Copy(char.draft or {}),order=ns.Copy(char.draftOrder or {}),
            active=char.activeBuild,level=char.previewLevel,origin=char.draftOrderOrigin,title=char.recommendationTitle}
    end
    char.builds={};char.draft={};char.draftOrder={};char.activeBuild=nil
    char.draftOrderOrigin=nil;char.recommendationTitle=nil
    for i=#archive,1,-1 do
        local saved=archive[i]
        if type(saved)=="table" and saved.identity==fingerprint then
            if not saved.restored then
                char.builds=ns.Copy(saved.builds);char.draft=ns.Copy(saved.draft);char.draftOrder=ns.Copy(saved.order)
                char.activeBuild=saved.active;char.previewLevel=saved.level
                char.draftOrderOrigin=saved.origin;char.recommendationTitle=saved.title
                saved.restored=true
            end
            break
        end
    end
end
local function readNative()
    if not ns.char then return end
    local config,treeIDs=T.NativeConfig()
    local report={config=config,budget=T.Budget(ns.State.level),purchased=0,fallback=0,bonus=0,currencies={}}
    T.rankReport=report
    if config then report.staged=ns.Safe(ns.API.Call("C_Traits","ConfigHasStagedChanges",config))==true end
    local groups,byGroup,edges={},{},{}
    local pending=false
    local seenNodes={}
    for _,treeID in ipairs(treeIDs or {}) do
        local currencies=record(ns.API.Call("C_Traits","GetTreeCurrencyInfo",config,treeID,true))
        for _,currency in ipairs(currencies or {}) do
            local id=amount(currency.traitCurrencyID)
            if id then
                report.currencies[#report.currencies+1]={id=id,tree=treeID,spent=amount(currency.spent),
                    available=amount(currency.quantity),inTree=amount(currency.spentInTree)}
            end
        end
        for _,g in ipairs(record(ns.API.Call("C_Traits","GetGroupDisplayInfoByTreeID",treeID)) or {}) do
            local id=ns.Safe(g.groupID)
            if type(id)=="number" and not byGroup[id] then
                local group={id=id,name=ns.Safe(g.displayName,"Talent tree"),order=amount(g.orderIndex) or 0,groupIcon=amount(g.icon),nodes={}}
                groups[#groups+1]=group;byGroup[id]=group
            end
        end
        for _,id in ipairs(record(ns.API.Call("C_Traits","GetTreeNodes",treeID)) or {}) do
            local node=record(ns.API.Call("C_Traits","GetNodeInfo",config,id))
            if not node then pending=true end
            if node and not seenNodes[id] and ns.Safe(node.isVisible,true) then
                for _,edge in ipairs(record(node.visibleEdges) or {}) do
                    local target,kind=ns.Safe(edge.targetNode),ns.Safe(edge.type)
                    if type(target)=="number" and type(kind)=="number" then
                        edges[#edges+1]={id,target,kind}
                    end
                end
                local group
                for _,groupID in ipairs(record(node.groupIDs) or {}) do if byGroup[ns.Safe(groupID)] then group=byGroup[ns.Safe(groupID)];break end end
                local active,entries=record(node.activeEntry),record(node.entryIDs)
                local entryID=active and ns.Safe(active.entryID) or entries and ns.Safe(entries[1])
                local entry=entryID and ns.Safe(ns.API.Call("C_Traits","GetEntryInfo",config,entryID))
                local definitionID=entry and ns.Safe(entry.definitionID)
                local def=definitionID and ns.Safe(ns.API.Call("C_Traits","GetDefinitionInfo",definitionID))
                local spellID=def and ns.Safe(def.spellID)
                local spell=spellID and ns.Forever.Spell(spellID)
                local name=def and ns.Safe(def.overrideName) or spell and ns.Safe(spell.name)
                if name=="" then name=spell and ns.Safe(spell.name) end
                if spellID and (not name or name=="") then name=ns.Safe(ns.API.Call("C_Spell","GetSpellName",spellID)) end
                if type(name)~="string" or name=="" then name=nil end
                if spellID and not name then ns.API.Call("C_Spell","RequestLoadSpellData",spellID) end
                local maximum=math.max(ns.Safe(node.maxRanks,0),entry and ns.Safe(entry.maxRanks,0) or 0)
                local rank,confirmed,effective,increased=T.NativeRank(node)
                local x,y=ns.Safe(node.posX),ns.Safe(node.posY)
                if not group and rank and rank>0 then pending=true end
                if group and maximum>0 then
                    if not name or not spellID or not rank or rank>maximum or type(x)~="number" or type(y)~="number" then
                        pending=true
                    else
                        local buy=ns.Safe(node.canPurchaseRank)
                        if buy==nil and entryID then buy=ns.Safe(ns.API.Call("C_Traits","CanPurchaseRank",config,id,entryID)) end
                        local icon=ns.Safe(def.overrideIcon)
                        if type(icon)~="number" or icon<=0 then icon=spell and ns.Safe(spell.iconID) end
                        if type(icon)~="number" or icon<=0 then icon=ns.Safe(ns.API.Call("C_Spell","GetSpellTexture",spellID)) end
                        if type(icon)~="number" or icon<=0 then
                            icon=nil
                            -- Permit a bounded retry for a cold icon without suspending the other nodes.
                            T.iconLoads=T.iconLoads or {}
                            if not T.iconLoads[spellID] then
                                T.iconLoads[spellID]=true;ns.API.Call("C_Spell","RequestLoadSpellData",spellID)
                            end
                        end
                        if confirmed then report.purchased=report.purchased+rank else report.fallback=report.fallback+1 end
                        report.bonus=report.bonus+(increased or 0)
                        seenNodes[id]=true
                        group.nodes[#group.nodes+1]={node=id,canPurchase=buy==true,name=name,spellID=spellID,max=maximum,x=x,y=y,icon="INV_Misc_QuestionMark",rank=rank,confirmed=confirmed,effective=effective,increased=increased,nativeIcon=icon,entryID=entryID,available=ns.Safe(node.isAvailable,false)}
                    end
                end
            end
        end
    end
    table.sort(groups,function(a,b) if a.order~=b.order then return a.order<b.order end;return a.id<b.id end)
    local trees,spells={},{}
    for _,g in ipairs(groups) do
        if #g.nodes>0 and #trees<3 then
            local ti=#trees+1
            local xs,ys,xseen,yseen={},{},{},{}
            for _,d in ipairs(g.nodes) do if not xseen[d.x] then xs[#xs+1]=d.x;xseen[d.x]=true end;if not yseen[d.y] then ys[#ys+1]=d.y;yseen[d.y]=true end end
            table.sort(xs);table.sort(ys)
            local xindex,yindex={},{};for i,v in ipairs(xs) do xindex[v]=i end;for i,v in ipairs(ys) do yindex[v]=i end
            table.sort(g.nodes,function(a,b) if a.y~=b.y then return a.y<b.y end;return a.x<b.x end)
            local definitions={}
            for _,d in ipairs(g.nodes) do d.col=xindex[d.x];d.row=yindex[d.y];d.native=true;definitions[#definitions+1]=d;spells[d.name]={d.spellID} end
            trees[ti]={name=g.name,icon="INV_Misc_Book_09",groupIcon=g.groupIcon,talents=definitions,native=true}
        end
    end
    if pending or report.staged then trees={} end
    if #trees==3 then
        local all={}
        for i,tree in ipairs(trees) do for _,d in ipairs(tree.talents) do
            d.key=i..":"..d.node;d.parents={};d.anyParent={};d.excludes={};d.dependencies={}
            all[d.node]=d
        end end
        local kinds=Enum and Enum.TraitEdgeType
        if not kinds or #edges==0 then ns.Forever.Limit("Native talent edge coverage unavailable") end
        for _,edge in ipairs(edges) do
            local from,to=all[edge[1]],all[edge[2]]
            if from and to and kinds then
                if edge[3]==kinds.RequiredForAvailability then
                    to.parents[#to.parents+1]=from.key
                    to.req=from.name
                    to.dependencies[#to.dependencies+1]={name=from.name,required=true}
                elseif edge[3]==kinds.SufficientForAvailability then
                    to.anyParent[#to.anyParent+1]=from.key
                    to.dependencies[#to.dependencies+1]={name=from.name}
                elseif edge[3]==kinds.MutuallyExclusive then
                    from.excludes[to.key]=true;to.excludes[from.key]=true
                end
            end
        end
        T.recommendationCache=nil
        local stamp=T.BuildStamp()
        -- A build number alone cannot identify a tree. Retain plans across
        -- patches only when node, spell, caps and dependency edges agree.
        local signature={ns.State.class}
        for _,tree in ipairs(trees) do
            for _,d in ipairs(tree.talents) do
                local edges={}
                for _,parent in ipairs(d.parents) do edges[#edges+1]="+"..parent end
                for _,parent in ipairs(d.anyParent) do edges[#edges+1]="?"..parent end
                for other in pairs(d.excludes) do edges[#edges+1]="-"..other end
                table.sort(edges)
                signature[#signature+1]=table.concat({d.key,d.spellID,d.max,d.row,table.concat(edges,",")},"/")
            end
        end
        local fingerprint=table.concat(signature,"|")
        if ns.char.nativeTalentIdentity and ns.char.nativeTalentIdentity~=fingerprint
            or not ns.char.nativeTalentIdentity and ns.char.nativeTalentStamp~=stamp then
            switchLayout(ns.char,fingerprint)
        end
        ns.char.nativeTalentIdentity=fingerprint
        ns.char.nativeTalentStamp=stamp
        ns.Data.talents=ns.Data.talents or {}
        ns.Data.talentSpells=ns.Data.talentSpells or {}
        ns.Data.talents[ns.State.class]={trees=trees,source="Native Forever tree - "..stamp}
        ns.Data.talentSpells[ns.State.class]=spells;T.nativeDefinitions=true
    end
    if #trees~=3 then
        T.available=false;T.nativeDefinitions=false;T.actual={};T.totals={0,0,0};T.live={};T.nodes={};T.mismatches=0
        T.revision=(T.revision or 0)+1;T.readReason=report.staged and "Apply or cancel pending talents to refresh learned ranks." or config and "Native talent groups are not ready" or "Active native talent configuration is not ready"
        T.Detect();ns.State.talents=T.actual
        if not report.staged and C_Timer and C_Timer.After and not T.retryScheduled and (T.retryCount or 0)<3 then
            T.retryCount=(T.retryCount or 0)+1;T.retryScheduled=true
            C_Timer.After(T.retryCount,function() T.retryScheduled=false;if ns.State and ns.State.QueueRefresh then ns.State.QueueRefresh("talents") end end)
        end
        return
    end
    -- Definitions and allocation came from the same live node: no name/rank-spell rematching.
    T.revision=(T.revision or 0)+1;T.actual={};T.totals={0,0,0};T.nodes={};T.live={};T.unmatched={};T.mismatches=0
    for ti,tree in ipairs(trees) do for index,d in ipairs(tree.talents) do
        local key=T.Key(ti,index);local rank=math.min(d.max,d.rank or 0)
        T.actual[key]=rank;T.totals[ti]=T.totals[ti]+rank
        local node={id=d.node,spell=d.spellID,name=d.name,rank=rank,confirmed=d.confirmed,effective=d.effective,increased=d.increased,max=d.max,icon=d.nativeIcon,available=d.available,canPurchase=d.canPurchase,match="native node identity"}
        T.nodes[key]=node;T.live[#T.live+1]=node
    end end
    T.available=true;T.nativeDefinitions=true;T.readReason=nil;T.retryCount=0
    report.total=T.Total(T.actual)
    local currency=#report.currencies==1 and report.currencies[1]
    -- Only cross-check a single currency that agrees with the level budget.
    -- Other currency systems are still observable without assuming units.
    if currency and currency.spent and currency.available and currency.spent+currency.available==report.budget then
        report.committed=currency.spent
    end
    if report.committed and report.committed~=report.total then
        T.available=false
        T.readReason="Committed points differ from the reported ranks. Check your talent pane."
        ns.Forever.Limit(T.readReason)
    elseif report.total>report.budget then
        T.available=false
        T.readReason="Reported talent ranks exceed the level budget. Check the in-game talent pane."
        ns.Forever.Limit(T.readReason)
    end
    T.Detect();ns.State.talents=T.actual
end
function T.Read()
    T.rankReport=nil
    local ok,reason=pcall(readNative)
    if ok then return end
    -- An incomplete trait payload must not interrupt Character.Refresh or
    -- carry the previous specialization through a reset.
    T.revision=(T.revision or 0)+1
    T.available=false;T.nativeDefinitions=false;T.mismatches=0;T.specKey="unresolved"
    T.actual,T.nodes,T.live,T.unmatched,T.totals={},{},{},{},{0,0,0}
    T.recommendationCache=nil
    T.readReason="Native talent data unavailable. Open the talent pane to retry."
    ns.State.talents=T.actual
    T.Detect()
    if ns.Forever and ns.Forever.Limit then ns.Forever.Limit(T.readReason.." "..tostring(reason)) end
end
local function nativeEdges(node,ranks)
    local function full(parent)
        local def=T.Definition(parent)
        return def and (ranks[parent] or 0)>=def.max
    end
    for _,parent in ipairs(node.parents) do
        if not full(parent) then return false,"Missing prerequisite for "..node.name end
    end
    local satisfied=#node.anyParent==0
    for _,parent in ipairs(node.anyParent) do if full(parent) then satisfied=true end end
    if not satisfied then return false,"Select a prerequisite for "..node.name end
    for other in pairs(node.excludes) do
        if (ranks[other] or 0)>0 then return false,"Conflicting choice for "..node.name end
    end
    return true
end
-- Guide prefixes only grow by a single point. The caller checks the
-- budget, and validates the complete plan again before returning it.
function T.CheckGuidePoint(key,ranks)
    local node,ti=T.Definition(key)
    if not node or ranks[key]>node.max then return false,"Invalid rank" end
    local spent=0
    for i,other in ipairs(T.Definitions()[ti].talents) do
        if other.row<node.row then spent=spent+(ranks[T.Key(ti,i)] or 0) end
    end
    if spent<(node.row-1)*5 then return false,"Spend more points in earlier tiers" end
    return nativeEdges(node,ranks)
end
local valid=T.Valid
function T.Valid(ranks,level)
    if not T.nativeDefinitions then return false,"Current native Forever talent definitions are unavailable." end
    if type(ranks)~="table" then return false,"Invalid plan" end
    for key,rank in pairs(ranks) do
        local d=T.Definition(key)
        if not d or type(rank)~="number" or rank~=rank or rank~=math.floor(rank) or rank<0 or rank>d.max then return false,"Rank or native talent identity is unavailable." end
    end
    local ok,reason=valid(ranks,level)
    if not ok then return false,reason end
    for key,rank in pairs(ranks) do if rank>0 then
        local allowed,why=nativeEdges(T.Definition(key),ranks)
        if not allowed then return false,why end
    end end
    -- Preview is user intent, not a claim of native purchasability or allocation.
    return true
end
