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
local function positiveID(value)
    local id=amount(value)
    if id and id>0 then return id end
end
local function requestSpell(id)
    -- A successful SPELL_DATA_LOAD_RESULT already schedules a talent refresh.
    T.iconLoads=T.iconLoads or {}
    if positiveID(id) and not T.iconLoads[id] then
        T.iconLoads[id]=true
        ns.API.Call("C_Spell","RequestLoadSpellData",id)
    end
end
local function spellIcon(spellID,spell)
    local icon=spell and positiveID(spell.iconID)
    if not icon and spellID then
        local current,original=ns.API.Call("C_Spell","GetSpellTexture",spellID)
        icon=positiveID(current) or positiveID(original)
        if not icon then requestSpell(spellID) end
    end
    return icon
end
-- Presentation only. A partially loaded or staged trait configuration can
-- provide artwork but must never make a rank or purchase recommendation live.
local artwork={}
function T.GuideIcon(name,maximum)
    local key=name.."#"..maximum
    if artwork[key]~=nil then return artwork[key] or nil end
    if not C_Spell then return end
    local spell=record(ns.API.Call("C_Spell","GetSpellInfo",name))
    local id=spell and positiveID(spell.spellID) or positiveID(ns.API.Call("C_Spell","GetSpellIDForSpellIdentifier",name))
    local label=spell and ns.Safe(spell.name) or ns.Safe(ns.API.Call("C_Spell","GetSpellName",id or name))
    if label==name then
        local icon=spellIcon(id or name,spell)
        if icon then artwork[key]=icon;return icon end
    elseif not label then requestSpell(id) end
    -- The next native read clears failed resolutions as well as successes.
    artwork[key]=false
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
-- Rotation only needs a leading tree. Keep fallback evidence separate from
-- the planner, learned ranks, roles and equipment checks.
local function recordPurchases(groups,report,complete)
    if #groups~=3 then return end
    local points,total={},0
    for _,group in ipairs(groups) do
        local tree=T.TreeByName(group.name)
        if not tree or points[tree[1]] then return end
        if not group.paid then complete=false end
        points[tree[1]]=group.paid or 0
        total=total+points[tree[1]]
    end
    -- A missing node cannot change the split when every committed point
    -- has already been accounted for in a uniquely identified tree.
    if complete or report.committed==total then report.groupPoints=points
    else report.minimumPoints=points end
end
local function specializationPoints()
    local points,seen={},{}
    for i=1,3 do
        -- Return 7 is pointsSpent for the active player. Ignore previewPointsSpent.
        local id,name,_,_,_,_,spent,_,_,unlocked=ns.API.Call("C_SpecializationInfo","GetSpecializationInfo",i,false,false)
        id,spent=positiveID(id),amount(spent)
        local tree=T.TreeByName(ns.Safe(name))
        if not id or seen[id] or not tree or points[tree[1]] or not spent or ns.Safe(unlocked)==false then return end
        seen[id]=true
        points[tree[1]]=spent
    end
    return points
end
local function pointLeader(points)
    local name,first,second,total=nil,0,0,0
    for tree,count in pairs(points or {}) do
        total=total+count
        if count>first then name,second,first=tree,first,count
        elseif count>second then second=count end
    end
    if first==second then name=nil end
    return name,total,first-second
end
function T.RotationSpec()
    local index=tonumber(T.specKey)
    local tree=index and T.available and T.mismatches==0 and T.GearTree(index)
    if tree then return tree[1],"learned talents" end
    local report=T.rankReport
    if not report or report.class~=ns.State.class or T.mismatches~=0 then return nil,"Waiting for specialization" end
    if report.staged then return nil,"Talent changes pending" end
    if T.available and T.tied then return nil,"Talent trees tied" end
    local committed=report.committed
    if report.total==0 and (not committed or committed==0) then return nil,"No talent points detected" end
    local cap=T.Budget(ns.Rules.Cap())
    local known=report.groupPoints or report.minimumPoints
    local lead,paid,margin=pointLeader(known)
    -- Verified purchases can identify the tree even when the exact budget
    -- for this level is unknown. They never authorize another purchase.
    if report.groupPoints and paid<=cap and (not committed or paid==committed) then
        if paid==0 then return nil,"No talent points detected" end
        if not lead then return nil,"Talent trees tied" end
        return lead,"purchased ranks"
    end
    -- Even assigning every missing point to the runner-up cannot change this lead.
    if lead and committed and committed>paid and margin>committed-paid then
        return lead,"confirmed tree lead"
    end
    local points=specializationPoints()
    local spec,total=pointLeader(points)
    local conflict="Check talent point totals"
    -- Some clients omit per-node purchase counts. A complete native tree
    -- can still corroborate a separately reported player specialization.
    if spec and report.total and T.nativeDefinitions and report.total==total and total<=cap
        and (not committed or committed==total) and not T.tied then
        local matches=true
        for i,count in ipairs(T.totals) do
            local group=T.GearTree(i)
            if not group or points[group[1]]~=count then matches=false;break end
        end
        if matches then return spec,"specialization points" end
    end
    -- A client may expose more purchased ranks than the level-based count
    -- while its currency still follows the standard curve. Use a reference
    -- only when removing all excess ranks cannot change the leading tree.
    if report.groupPoints and lead and paid<=cap and paid>report.budget and committed
        and committed>0 and paid>committed and margin>paid-committed and (not points or spec==lead) then
        return lead,"confirmed tree lead"
    end
    if not points then
        if report.groupPoints or report.total and not T.available then return nil,conflict end
        return nil,"Talent data unavailable"
    end
    if total>cap or committed and total~=committed then return nil,conflict end
    if total>report.budget and (not lead or spec~=lead) then return nil,conflict end
    if paid>total then
        -- Numeric disagreement is harmless for this reference only if the
        -- independent player summary and the paid nodes name the same tree.
        if not lead or spec~=lead then return nil,conflict end
    else
        for name,spent in pairs(known or {}) do
            if points[name]<spent then return nil,conflict end
        end
        if total<report.purchased then return nil,conflict end
    end
    if total==0 then return nil,"No talent points detected" end
    if not spec then return nil,"Talent trees tied" end
    return spec,"specialization points"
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
local function retryRead()
    if not C_Timer or not C_Timer.After or T.retryScheduled or (T.retryCount or 0)>=3 then return end
    T.retryCount=(T.retryCount or 0)+1
    T.retryScheduled=true
    C_Timer.After(T.retryCount,function()
        T.retryScheduled=false
        if not T.available and T.rankReport and not T.rankReport.staged and ns.State.QueueRefresh then
            ns.State.QueueRefresh("talents")
        end
    end)
end
local function readNative()
    if not ns.char then return end
    local config,treeIDs=T.NativeConfig()
    local report={class=ns.State.class,level=ns.State.level,config=config,budget=T.Budget(ns.State.level),purchased=0,fallback=0,bonus=0,currencies={}}
    T.rankReport=report
    if config then report.staged=ns.Safe(ns.API.Call("C_Traits","ConfigHasStagedChanges",config))==true end
    local groups,byGroup,edges={},{},{}
    local pending=false
    local completePurchases=true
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
        local nodeIDs=record(ns.API.Call("C_Traits","GetTreeNodes",treeID))
        if not nodeIDs or #nodeIDs==0 then completePurchases=false end
        for _,id in ipairs(nodeIDs or {}) do
            local node=record(ns.API.Call("C_Traits","GetNodeInfo",config,id))
            if not node then pending=true;completePurchases=false end
            if node and not seenNodes[id] and ns.Safe(node.isVisible,true) then
                for _,edge in ipairs(record(node.visibleEdges) or {}) do
                    local target,kind=ns.Safe(edge.targetNode),ns.Safe(edge.type)
                    if type(target)=="number" and type(kind)=="number" then
                        edges[#edges+1]={id,target,kind}
                    end
                end
                local group,ambiguous
                for _,groupID in ipairs(record(node.groupIDs) or {}) do
                    local match=byGroup[ns.Safe(groupID)]
                    if match and group and group~=match then ambiguous=true end
                    group=group or match
                end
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
                if spellID and not name then requestSpell(spellID) end
                local maximum=math.max(ns.Safe(node.maxRanks,0),entry and ns.Safe(entry.maxRanks,0) or 0)
                local icon=def and positiveID(def.overrideIcon) or spellIcon(spellID,spell)
                if name and maximum>0 and icon then
                    local key=name.."#"..maximum
                    if artwork[key]==nil then artwork[key]=icon
                    elseif artwork[key]~=icon then artwork[key]=false end
                end
                local rank,confirmed,effective,increased=T.NativeRank(node)
                local x,y=ns.Safe(node.posX),ns.Safe(node.posY)
                -- A missing name, spell or position prevents planning but
                -- does not change a confirmed purchase count for this group.
                if not confirmed or rank>maximum or (ambiguous or not group) and rank>0 then
                    completePurchases=false
                elseif group then
                    group.paid=(group.paid or 0)+rank
                end
                if not group and rank and rank>0 then pending=true end
                if group and maximum>0 then
                    seenNodes[id]=true
                    if not name or not spellID or not rank or rank>maximum or type(x)~="number" or type(y)~="number" then
                        pending=true
                    else
                        local buy=ns.Safe(node.canPurchaseRank)
                        if buy==nil and entryID then buy=ns.Safe(ns.API.Call("C_Traits","CanPurchaseRank",config,id,entryID)) end
                        if confirmed then report.purchased=report.purchased+rank else report.fallback=report.fallback+1 end
                        report.bonus=report.bonus+(increased or 0)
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
    -- A single currency matching the normal curve can also verify a partial read.
    local currency=#report.currencies==1 and report.currencies[1]
    if currency and currency.spent and currency.available and currency.spent+currency.available==report.budget then
        report.committed=currency.spent
    end
    if pending and not report.staged then recordPurchases(groups,report,completePurchases) end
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
        if not report.staged then retryRead() end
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
    T.available=true;T.nativeDefinitions=true;T.readReason=nil
    report.total=T.Total(T.actual)
    -- Characters can earn points earlier than a published leveling plan.
    -- A larger live budget requires independently matching paid node ranks
    -- and committed spend. Never extend it from active ranks or a preview.
    if currency and currency.available and currency.spent==report.total and report.total>0
        and report.purchased==report.total and completePurchases then
        local earned=currency.spent+currency.available
        if earned>report.budget and earned<=T.Budget(ns.Rules.Cap()) then
            report.nativeBudget=earned
            report.budget=earned
            report.committed=currency.spent
        end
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
    if not T.available then
        recordPurchases(groups,report,completePurchases)
        retryRead()
    else T.retryCount=0 end
    T.Detect();ns.State.talents=T.actual
end
function T.Read()
    artwork={}
    T.rankReport=nil
    local ok,reason=pcall(readNative)
    if ok then return end
    -- An incomplete trait payload must not interrupt Character.Refresh or
    -- carry the previous specialization through a reset.
    if T.rankReport then T.rankReport.groupPoints=nil;T.rankReport.nativeBudget=nil end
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
