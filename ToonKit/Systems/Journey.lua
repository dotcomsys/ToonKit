local addonName, ns = ...
local J={}; ns.Journey=J
function J.Speedrunning() return ns.char and ns.char.journeyGoal=="speedrun" end
function J.SetGoal(goal)
    if goal~="casual" and goal~="speedrun" then return end
    if (ns.char.journeyGoal or "casual")==goal then return end
    if ns.RouteTiming then ns.RouteTiming.Finish("goal changed") end
    ns.char.journeyGoalRoutes=ns.char.journeyGoalRoutes or {}
    ns.char.journeyGoalRoutes[ns.char.journeyGoal or "casual"]={id=ns.char.route,mode=ns.char.routeMode,returnRoute=ns.Copy(ns.char.routeReturn)}
    ns.char.journeyGoal=goal
    if goal=="speedrun" and ns.DungeonJourney and ns.DungeonJourney.prompt then ns.DungeonJourney.prompt:Hide() end
    ns.char.autoClassRoute=nil;ns.char.zoneVisit=nil
    ns.char.routeReturn=nil;ns.char.itinerary=nil;J.focusGoal=nil
    local saved=ns.char.journeyGoalRoutes[goal]
    local route=saved and J.Get(saved.id)
    if route and (route.min or 1)<=ns.State.level then
        ns.char.routeReturn=ns.Copy(saved.returnRoute)
        if J.Select(saved.id,saved.mode) then return end
    end
    J.Automatic()
end
local function westfallCircuit(route)
    if route.id~="polestar:forever/alliance/02-westfall" and route.id~="solo:forever/alliance/02-westfall" then return route end
    local order={37,38,39,35,34,36}
    local original=route.steps
    for _,index in ipairs(order) do
        if not original[index] or original[index].id~=route.id..":"..index then return route end
    end
    local revised={}
    for key,value in pairs(route) do revised[key]=value end
    revised.steps={};for index,step in ipairs(original) do revised.steps[index]=step end
    revised.westfallStart=34
    revised.westfallRevision="coast-and-wells-1"
    revised.westfallOriginalGoals={}
    for offset,sourceIndex in ipairs(order) do
        local index=revised.westfallStart+offset-1
        local ids={}
        for _,goal in ipairs(original[index].goals or {}) do if goal.id then ids[#ids+1]=goal.id end end
        revised.westfallOriginalGoals[index]=ids
        local step=original[sourceIndex]
        if sourceIndex==34 then
            step=ns.Copy(step)
            for _,goal in ipairs(step.goals or {}) do
                if goal.quest==12 then
                    goal.note=(goal.note and goal.note.."\n" or "").."Loot Red Leather Bandanas from these same Defias while working on The People's Militia."
                end
            end
        end
        revised.steps[index]=step
    end
    return revised
end
function J.GuideSource()
    if J.Speedrunning() then return "solo" end
    return ns.char and ns.char.journeyGuideSource=="toonkit" and "toonkit" or "polestar"
end
function J.SetGuideSource(source)
    if (source~="toonkit" and source~="polestar") or J.Speedrunning() then return end
    -- A browser preference must not clear a manual quest, a detour, or
    -- an automatic return. Following a guide remains a separate action.
    ns.char.journeyGuideSource=source
end
local function includeOriginal()
    if J.Speedrunning() or not ns.char then return false end
    if J.GuideSource()=="toonkit" then return true end
    local function original(id) return type(id)=="string" and id:match("^toonkit:forever:") end
    return original(ns.char.route) or original(ns.char.routeReturn and ns.char.routeReturn.id)
end
local function preferred(route)
    return (route.original==true)==(J.GuideSource()=="toonkit")
end
function J.RouteSource()
    local source=J.Speedrunning() and ns.SoloRoutes and ns.SoloRoutes.Routes() or ns.Data.polestarRoutes
    local faction=ns.State.faction
    local key
    if includeOriginal() and ns.State.classID and ns.Data.BuildOriginalCatalog then
        key=table.concat({tostring(ns.State.classID),tostring(ns.State.raceID),tostring(ns.State.raceToken or ns.State.race),tostring(faction),ns.Rules.Cap()},":")
    end
    if J.factionSource==source and J.sourceFaction==faction and J.originalSourceKey==key then return J.factionRoutes end
    local routes={}
    for _,original in ipairs(source or {}) do
        local segment=westfallCircuit(original)
        local levels=segment.factionLevels and segment.factionLevels[faction]
        if levels then
            local route={}
            for key,value in pairs(segment) do route[key]=value end
            route.min,route.max=levels.min,levels.max
            routes[#routes+1]=route
        else
            routes[#routes+1]=segment
        end
    end
    if key then
        -- Keep Polestar records accessible to existing quest, material and
        -- reward lookups. Only the campaign browser and recommendations
        -- prefer the active source. No retired external guide is imported.
        for _,list in ipairs({ns.Data.originalRoutes or {},ns.Data.BuildOriginalCatalog()}) do
            for _,route in ipairs(list) do
                if route.original and ns.Rules.RouteAvailable(route) then routes[#routes+1]=route end
            end
        end
    end
    J.originalSourceKey=key
    J.factionSource,J.sourceFaction,J.factionRoutes=source,faction,routes
    return routes
end
local function migratePolestarProgress()
    local character=ns.char
    local revision=ns.Data.polestarCampaignVersion or "0.4.3.1"
    if character.polestarCampaignRevision==revision then return end
    local function imported(id)
        return type(id)=="string" and (id:match("^polestar:") or id:match("^solo:"))
    end
    local archive={steps={},entries={},undo={},route=character.route,revision=character.polestarCampaignRevision,
        mode=character.routeMode,returnRoute=ns.Copy(character.routeReturn),guideSource=character.journeyGuideSource,
        byGoal=ns.Copy(character.journeyGoalRoutes),itinerary=ns.Copy(character.itinerary),zoneVisit=ns.Copy(character.zoneVisit)}
    for id,steps in pairs(character.routes or {}) do
        if imported(id) then archive.steps[id]=steps;character.routes[id]=nil end
    end
    for id,entry in pairs(character.routeEntries or {}) do
        if imported(id) then archive.entries[id]=entry;character.routeEntries[id]=nil end
    end
    for i=#(character.journeyUndo or {}),1,-1 do
        if imported(character.journeyUndo[i].route) then
            table.insert(archive.undo,1,table.remove(character.journeyUndo,i))
        end
    end
    archive.previous=character.polestarCampaignArchive
    character.polestarCampaignArchive=archive
    character.polestarCampaignRevision=revision
    if not character.journeyGuideSource then character.journeyGuideSource="polestar" end
    for goal,saved in pairs(character.journeyGoalRoutes or {}) do
        if type(saved)=="table" and imported(saved.id) then character.journeyGoalRoutes[goal]=nil end
    end
    if imported(character.route) then
        character.route=nil
        character.routeMode="auto"
        character.routeReturn,character.itinerary,character.autoClassRoute,character.zoneVisit=nil,nil,nil,nil
    end
end
local function token(v) return tostring(v or ""):lower():gsub("[^%w]","") end
local function inList(values,value)
    if type(values)~="table" or next(values)==nil then return true end
    for _,v in pairs(values) do if token(v)==token(value) then return true end end; return false
end
function J.Applies(only)
    if not only then return true end
    return inList(only.classes,ns.State.class) and inList(only.races,ns.State.raceToken or ns.State.race) and inList(only.factions,ns.State.faction)
end
function J.DungeonSteps(d)
    local pending,order={},{}
    for _,q in ipairs(d) do if ns.Rules.ForeverContent(q) and ns.Journal.QuestAccess(q) and not pending[q.id] then pending[q.id]=q;order[#order+1]=q end end
    local steps={}
    while next(pending) do
        local stage={}
        for _,q in ipairs(order) do
            local waiting=false
            for _,id in ipairs(q.prerequisites or (q.needsId and {q.needsId}) or {}) do
                if id~=q.id and pending[id] then waiting=true;break end
            end
            if pending[q.id] and not waiting then stage[#stage+1]=q end
        end
        -- Retain unresolved/cyclic source prerequisites as blocked pickups.
        if #stage==0 then for _,q in ipairs(order) do if pending[q.id] then stage[#stage+1]=q end end end
        for _,phase in ipairs({"accept","complete","turnin"}) do for _,q in ipairs(stage) do
            local id="dungeon:"..d.slug..":"..q.id..":"..phase
            local point=phase=="accept" and q.startAt or phase=="turnin" and q.turnInAt or phase=="complete" and q.objectiveAt
            local goal={id=id,t=phase,quest=q.id,title=q.title,dungeon=true}
            if phase=="accept" then
                goal.minLevel=q.req;goal.pre=q.prerequisites or (q.needsId and {q.needsId} or nil)
                goal.npcName=q.from;goal.note=point and point.place
            elseif phase=="turnin" then
                goal.npcName=q.turnIn;goal.note=point and point.place
                goal.interior=point and not point.map and point.place and point.place:find("^Inside ")~=nil
            else
                local note=(q.goal or "")..(q.note and "\n"..q.note or "")
                goal.note=point and point.place and (point.place..". "..note) or note~="" and note or nil
            end
            if point then
                goal.map=point.map or point.zone and ns.World.MapForZone(point.zone)
                if point.x and point.y then goal.x=point.x/100;goal.y=point.y/100 end
            end
            steps[#steps+1]={id=id,text=(phase=="accept" and "Pick up: " or phase=="turnin" and "Turn in: " or "Objectives: ")..q.title,goals={goal},questData=q,source=d.name}
        end end
        for _,q in ipairs(stage) do pending[q.id]=nil end
    end
    return steps
end
function J.DungeonSuggestion()
    local best,score
    for _,r in ipairs(J.Routes()) do if r.category=="Dungeon" then
        local matches=0;local index=J.QuestIndex(r)
        for _,q in ipairs(ns.State.quests) do if index[q.id] then matches=matches+1 end end
        local priority=matches+(r.classRecovery and 1000 or 0)
        if matches>0 and not (ns.char.declinedClassRoutes or {})[r.id] and (not best or priority>score or priority==score and r.id<best.id) then best,score=r,priority end
    end end
    return best,score
end
function J.PrepareDungeon(slug)
    if J.Speedrunning() then ns.Message("Choose Questing + dungeons to follow this dungeon guide.");return false end
    local route=J.Get("dungeon:"..slug);if not route then return false end
    -- J.Select preserves the current class/leveling context; do not replace it
    -- with a fresh recommendation before preparing a dungeon.
    return J.Select(route.id)
end
local function availableRoute(route,dungeonsEnabled)
    return (not route.requiresDungeon or dungeonsEnabled) and ns.Rules.RouteAvailable(route)
        and inList(route.classes,ns.State.class) and inList(route.races,ns.State.raceToken or ns.State.race)
end
function J.Routes()
    if not ns.State.class or ns.State.class=="UNKNOWN" or not ns.State.classID then return {{id="live",name="Current quest log",live=true}} end
    migratePolestarProgress()
    local dungeonsEnabled=not J.Speedrunning() and (ns.char.dungeonJourney or {}).enabled==true
    local key=ns.State.class..":"..(ns.State.raceToken or ns.State.race)..":"..ns.State.faction..":"..ns.Rules.Cap()..":"..(ns.char.journeyGoal or "casual")..":"..tostring(dungeonsEnabled)..":"..J.GuideSource()..":"..tostring(includeOriginal() or false)
    if J.cacheKey==key then return J.routes end
    local routes={{id="live",name="Current quest log",live=true}}
    for _,route in ipairs(J.RouteSource()) do
        if availableRoute(route,dungeonsEnabled) then routes[#routes+1]=route end
    end
    for _,d in ipairs(not J.Speedrunning() and ns.Data.dungeons or {}) do
        if ns.Rules.Available(d,false) then
            local id="dungeon:"..d.slug
            if ns.char and not ns.char.dungeonRouteSchema then
                ns.char.legacyDungeonRoutes=ns.char.legacyDungeonRoutes or {}
                if ns.char.routes[id] then ns.char.legacyDungeonRoutes[id]=ns.Copy(ns.char.routes[id]);ns.char.routes[id]=nil end
            end
            local steps=J.DungeonSteps(d)
            if #steps>0 then routes[#routes+1]={id=id,name=d.name.." quests",category="Dungeon",steps=steps,min=d.min,max=d.max,source="Current Forever authored quests; source-listed prerequisite stages"} end
        end
    end
    if ns.char then ns.char.dungeonRouteSchema=1 end
    J.cacheKey,J.routes=key,routes; return routes
end
function J.Get(id)
    for _,r in ipairs(J.Routes()) do if r.id==id then return r end end
end
function J.Finished(route)
    local saved=ns.char.routes[route.id] or {}; local entry=(ns.char.routeEntries or {})[route.id]
    for i=entry and entry.index or 1,#(route.steps or {}) do
        local step=route.steps[i]
        if not saved[i] and ns.Rules.ForeverContent(step) and J.Applies(step.only)
            and not (ns.SoloRoutes and ns.SoloRoutes.CampingStepDeferred(step)) then return false end
    end
    return #(route.steps or {})>0
end
function J.QuestIndex(route)
    if J.questIndexContext~=J.cacheKey then J.questIndices={}; J.questIndexContext=J.cacheKey end
    J.questIndices=J.questIndices or {}
    if J.questIndices[route.id] then return J.questIndices[route.id] end
    local quests={}
    for i,step in ipairs(route.steps or {}) do if ns.Rules.ForeverContent(step) and J.Applies(step.only) then
        if step.quest and not step.goals then
            local entries=quests[step.quest] or {};quests[step.quest]=entries
            for _,phase in ipairs({"accept","complete","turnin"}) do
                entries[#entries+1]={step=i,goal=J.QuestAction(step,phase)}
            end
        end
        for _,g in ipairs(step.goals or {}) do if g.quest and ns.Rules.ForeverContent(g) and J.Applies(g.only) then
            quests[g.quest]=quests[g.quest] or {}; quests[g.quest][#quests[g.quest]+1]={step=i,goal=g}
        end end
    end end
    J.questIndices[route.id]=quests; return quests
end
-- Browsing a guide must not select it, record progress or check travel and inventory.
function J.GuideProgress(route)
    local questDone,quests,turnedIn={},0,0
    for id in pairs(J.QuestIndex(route)) do
        questDone[id]=J.QuestDone(id)
        quests=quests+1
        if questDone[id] then turnedIn=turnedIn+1 end
    end
    local steps,complete=0,0
    local function turnedInQuest(id)
        if not id then return false end
        if questDone[id]==nil then questDone[id]=J.QuestDone(id) end
        return questDone[id]
    end
    for index,step in ipairs(route.steps or {}) do
        if not step.superseded and ns.Rules.ForeverContent(step) and J.Applies(step.only) then
            local status=J.Status(route,index)
            if status~="not applicable" and status~="rebatched" then
                steps=steps+1
                local done=turnedInQuest(step.quest)
                if not step.quest then
                    local hasGoals,allTurnedIn=false,true
                    for _,goal in ipairs(step.goals or {}) do
                        if ns.Rules.ForeverContent(goal) and J.Applies(goal.only) then
                            hasGoals=true
                            if not turnedInQuest(goal.quest) then allTurnedIn=false;break end
                        end
                    end
                    done=hasGoals and allTurnedIn
                end
                if done or status and status~="skipped" and status~="optional omitted" and status~="source condition absent" then
                    complete=complete+1
                end
            end
        end
    end
    return complete,steps,turnedIn,quests
end
local function activeRouteWork(route,map,readiness)
    if #ns.State.quests==0 then return 0,0 end
    local quests=J.QuestIndex(route)
    local active,localWork,entry=0,0,nil
    for _,quest in ipairs(ns.State.quests) do
        local records=quests[quest.id]
        local ready=readiness[quest.id]
        if records and ready==nil then
            ready=J.ReadyToTurnIn(quest.id)
            readiness[quest.id]=ready
        end
        local matched,nearby=false,false
        for _,record in ipairs(records or {}) do
            local goal=record.goal
            local relevant=ready and goal.t=="turnin"
                or not ready and (goal.t=="complete" or goal.t=="kill" or goal.t=="collect" or goal.t=="interact")
            if relevant and not J.GoalDone(goal) and not J.OptionalDeferred(goal) and not J.Blocked(goal) then
                matched=true
                if map and (goal.map==map or not goal.map and route.zone==map) then nearby=true end
                entry=math.min(entry or record.step,record.step)
            end
        end
        if matched then active=active+(ready and 2 or 1) end
        if nearby then localWork=localWork+(ready and 2 or 1) end
    end
    return active,localWork,entry
end
function J.NextID(route)
    if route.nextChoices then
        local choices={}
        for _,candidate in ipairs(J.RouteSource()) do choices[candidate.id]=candidate end
        for _,id in ipairs(route.nextChoices) do
            local candidate=choices[id]
            if candidate and (not candidate.faction or candidate.faction==ns.State.faction)
                and inList(candidate.races,ns.State.raceToken or ns.State.race) then return id end
        end
        return
    end
    return route.next
end
function J.Campaign()
    local routes=J.Routes()
    if J.campaignSource==routes then return J.campaign,J.campaignIndex end
    local path,index={},{}
    for _,route in ipairs(routes) do
        if route.category=="Leveling" and preferred(route) then
            path[#path+1]=route
        end
    end
    local byID,predecessors,depths={},{},{}
    for _,route in ipairs(path) do byID[route.id]=route end
    for _,route in ipairs(path) do
        local following=byID[J.NextID(route)]
        if following and following.min==route.min then
            local prior=predecessors[following.id] or {}
            prior[#prior+1]=route.id;predecessors[following.id]=prior
        end
    end
    local function depth(id)
        if depths[id] then return depths[id] end
        depths[id]=0
        for _,prior in ipairs(predecessors[id] or {}) do depths[id]=math.max(depths[id],depth(prior)+1) end
        return depths[id]
    end
    for _,route in ipairs(path) do depth(route.id) end
    table.sort(path,function(a,b)
        if a.min~=b.min then return a.min<b.min end
        if depths[a.id]~=depths[b.id] then return depths[a.id]<depths[b.id] end
        if a.catalogBatch~=b.catalogBatch then return not a.catalogBatch end
        return a.name<b.name or a.name==b.name and a.id<b.id
    end)
    for i,route in ipairs(path) do index[route.id]=i end
    J.campaignSource,J.campaign,J.campaignIndex=routes,path,index
    return path,index
end
function J.CampaignNext(route)
    local nextID=J.NextID(route)
    if not nextID then return end
    local seen={[route.id]=true}
    local source={}
    for _,segment in ipairs(J.RouteSource()) do source[segment.id]=segment end
    while nextID and not seen[nextID] do
        seen[nextID]=true
        local following=J.Get(nextID)
        if following and following.category=="Leveling" and not J.Finished(following)
            and following.max>=ns.State.level then return following end
        local segment=source[nextID]
        if not segment or segment.category~="Leveling" then return end
        nextID=J.NextID(segment)
    end
end
function J.Recommended(excluded)
    local best,score; local level=math.min(ns.State.level,ns.Rules.Cap())
    local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    local readiness={}
    local completed={}
    for _,r in ipairs(J.Routes()) do if r~=excluded and r.category=="Leveling" and preferred(r) and r.min<=level and level<=r.max and not J.Finished(r) then
        local active,localWork=activeRouteWork(r,map,readiness)
        local s=-(level-r.min)*100
            +(map and r.zone==map and 2200 or 0)+math.min(active,8)*300+math.min(localWork,8)*900
            +(r.races and 80 or 0)
        if not best or s>score or (s==score and r.id<best.id) then
            local unfinished=active>0
            if not unfinished then
                for id,records in pairs(J.QuestIndex(r)) do
                    if completed[id]==nil then completed[id]=J.QuestDone(id) end
                    if not completed[id] then
                        if J.OnQuest(id) then unfinished=true;break end
                        for _,entry in ipairs(records) do
                            if entry.goal.t=="accept" and J.Applies(entry.goal.only) and not J.OptionalDeferred(entry.goal)
                                and not J.GoalDone(entry.goal) and not J.Blocked(entry.goal) then unfinished=true;break end
                        end
                        if unfinished then break end
                    end
                end
            end
            if unfinished then best,score=r,s end
        end
    end end
    return best or (not excluded and J.Get("live") or nil)
end
function J.Join(route, catchUp)
    if not route or route.category~="Leveling" then return end
    ns.char.routeEntries=ns.char.routeEntries or {}
    local previous=ns.char.routeEntries[route.id]
    if previous then
        -- Repair only automatic join cursors, never explicit skips or manual reopens.
        if previous.pickupSchema==1 or not (previous.reason or ""):find("Joined from active quests",1,true) then return end
        previous.pickupSchema=1
        for i=1,previous.index-1 do if not J.Status(route,i) then
            for _,g in ipairs(route.steps[i].goals or {}) do
                if J.Applies(route.steps[i].only) and J.Applies(g.only) and g.t=="accept" and not g.optional
                    and (not g.minLevel or g.minLevel<=ns.State.level) and (not g.qlvl or g.qlvl+5>=ns.State.level)
                    and not J.GoalDone(g) then previous.index=i;return end
            end
        end end
        return
    end
    if next(ns.char.routes[route.id] or {}) then return end
    J.joinRevisions=J.joinRevisions or {}
    local context=(J.cacheKey or "")..":"..(ns.State.revision or 0)..":"..tostring(catchUp==true)
    if J.joinRevisions[route.id]==context then return end
    J.joinRevisions[route.id]=context
    -- An active quest is an evidence-backed join anchor, not proof of earlier completion.
    local entry; local quests=J.QuestIndex(route)
    if catchUp then
        local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
        local _,_,anchor=activeRouteWork(route,map,{})
        entry=anchor
    else
        for _,q in ipairs(ns.State.quests) do
            for _,record in ipairs(quests[q.id] or {}) do
                if record.goal.t~="accept" and not J.GoalDone(record.goal) then entry=math.min(entry or record.step,record.step) end
            end
        end
    end
    if entry and entry>1 then
        if route.westfallStart then entry=math.min(entry,route.westfallStart) end
        -- Include known, unfinished prerequisite pickups before that anchor.
        for i=1,entry do for _,g in ipairs(route.steps[i].goals or {}) do if J.Applies(g.only) and g.pre then
            for _,id in pairs(g.pre) do if not J.QuestDone(id) and not J.OnQuest(id) then
                for _,record in ipairs(quests[id] or {}) do if record.goal.t=="accept" then entry=math.min(entry,record.step) end end
            end end
        end end end
        -- An active quest is not evidence that parallel pickups were accepted.
        -- Keep level-relevant mandatory pickups before the join anchor in view.
        if route.original or not catchUp or route.westfallStart then for i=route.westfallStart and math.min(16,entry) or 1,entry do if J.Applies(route.steps[i].only) then
            for _,g in ipairs(route.steps[i].goals or {}) do
                if g.t=="accept" and J.Applies(g.only) and not g.optional
                    and (not g.minLevel or g.minLevel<=ns.State.level) and (not g.qlvl or g.qlvl+5>=ns.State.level)
                    and not J.GoalDone(g) then entry=math.min(entry,i) end
            end
        end end end
    end
    if entry then ns.char.routeEntries[route.id]={index=entry,level=ns.State.level,pickupSchema=1,reason="Joined from active quests; earlier steps remain unconfirmed"} end
end
function J.ReconcileRoute(route)
    if route.live then return end
    local saved=ns.char.routes[route.id] or {};ns.char.routes[route.id]=saved
    J.reconciled=J.reconciled or {};local revision=tostring(ns.State.revision or 0)..":"..tostring(ns.stateEpoch or 0)
    if J.reconciled[route.id]==revision then return end;J.reconciled[route.id]=revision
    if route.bankRevision and (ns.char.bankRouteRevisions or {})[route.id]~=route.bankRevision then
        ns.char.bankRouteRevisions=ns.char.bankRouteRevisions or {}
        ns.char.bankRouteArchive=ns.char.bankRouteArchive or {}
        ns.char.bankRouteArchive[route.id]={steps=ns.Copy(saved),revision=route.bankRevision}
        ns.char.goalProgress=ns.char.goalProgress or {}
        for index,ids in pairs(route.bankOriginalGoals) do
            if saved[index]=="skipped" then for _,id in ipairs(ids) do ns.char.goalProgress[id]=ns.char.goalProgress[id] or "skipped" end end
            saved[index]=nil
        end
        local entry=(ns.char.routeEntries or {})[route.id];if entry then entry.index=math.min(entry.index,5) end
        for _,undo in ipairs(ns.char.journeyUndo or {}) do if undo.route==route.id and undo.steps then
            for index in pairs(route.bankOriginalGoals) do undo.steps[index]=nil end
        end end
        ns.char.bankRouteRevisions[route.id]=route.bankRevision
    end
    if route.undeadRevision and (ns.char.undeadRouteRevisions or {})[route.id]~=route.undeadRevision then
        ns.char.undeadRouteRevisions=ns.char.undeadRouteRevisions or {};ns.char.undeadRouteArchive=ns.char.undeadRouteArchive or {}
        ns.char.undeadRouteArchive[route.id]={steps=ns.Copy(saved),revision=route.undeadRevision}
        ns.char.goalProgress=ns.char.goalProgress or {}
        for index,ids in pairs(route.undeadOriginalGoals) do
            if saved[index]=="skipped" then for _,id in ipairs(ids) do ns.char.goalProgress[id]=ns.char.goalProgress[id] or "skipped" end end
            saved[index]=nil
        end
        for _,undo in ipairs(ns.char.journeyUndo or {}) do if undo.route==route.id and undo.steps then for index in pairs(route.undeadOriginalGoals) do undo.steps[index]=nil end end end
        local entry=(ns.char.routeEntries or {})[route.id];if entry then entry.index=math.min(entry.index,3) end
        ns.char.undeadRouteRevisions[route.id]=route.undeadRevision
    end
    ns.char.classTripRevisions=ns.char.classTripRevisions or {}
    if route.tripRevision and ns.char.classTripRevisions[route.id]~=route.tripRevision then
        ns.char.classTripArchive=ns.char.classTripArchive or {}
        ns.char.classTripArchive[route.id]={steps=ns.Copy(saved),revision=route.tripRevision}
        ns.char.goalProgress=ns.char.goalProgress or {}
        local previousGoals=route.tripPreviousGoals and route.tripPreviousGoals[ns.char.classTripRevisions[route.id]] or route.tripOriginalGoals
        for index,ids in pairs(previousGoals) do
            if saved[index]=="skipped" then for _,id in ipairs(ids) do ns.char.goalProgress[id]=ns.char.goalProgress[id] or "skipped" end end
            saved[index]=nil
        end
        for _,undo in ipairs(ns.char.journeyUndo or {}) do if undo.route==route.id and undo.steps then
            for index in pairs(previousGoals) do undo.steps[index]=nil end
        end end
        local entry=(ns.char.routeEntries or {})[route.id];if entry then entry.index=math.min(entry.index,6) end
        ns.char.classTripRevisions[route.id]=route.tripRevision
    end
    ns.char.westfallRouteRevisions=ns.char.westfallRouteRevisions or {}
    if route.westfallRevision and ns.char.westfallRouteRevisions[route.id]~=route.westfallRevision then
        ns.char.westfallRouteArchive=ns.char.westfallRouteArchive or {}
        ns.char.westfallRouteArchive[route.id]={revision=route.westfallRevision,steps=ns.Copy(saved)}
        ns.char.goalProgress=ns.char.goalProgress or {}
        for index,ids in pairs(route.westfallOriginalGoals) do
            if saved[index]=="skipped" then for _,id in ipairs(ids) do
                if not ns.char.goalProgress[id] then ns.char.goalProgress[id]="skipped" end
            end end
            saved[index]=nil
        end
        for _,undo in ipairs(ns.char.journeyUndo or {}) do if undo.route==route.id and undo.steps then
            for index in pairs(route.westfallOriginalGoals) do undo.steps[index]=nil end
        end end
        local entry=(ns.char.routeEntries or {})[route.id];if entry then entry.index=math.min(entry.index,route.westfallStart) end
        ns.char.westfallRouteRevisions[route.id]=route.westfallRevision
    end
    ns.char.lakeRouteRevisions=ns.char.lakeRouteRevisions or {}
    if route.lakeRevision and ns.char.lakeRouteRevisions[route.id]~=route.lakeRevision then
        ns.char.lakeRouteArchive=ns.char.lakeRouteArchive or {}
        ns.char.lakeRouteArchive[route.id]={revision=route.lakeRevision,steps=ns.Copy(saved)}
        ns.char.goalProgress=ns.char.goalProgress or {}
        for index,ids in pairs(route.lakeOriginalGoals) do
            if saved[index]=="skipped" then
                for _,id in ipairs(ids) do if not ns.char.goalProgress[id] then ns.char.goalProgress[id]="skipped" end end
            end
            saved[index]=nil
        end
        for _,undo in ipairs(ns.char.journeyUndo or {}) do if undo.route==route.id and undo.steps then
            for index in pairs(route.lakeOriginalGoals) do undo.steps[index]=nil end
        end end
        local entry=(ns.char.routeEntries or {})[route.id]
        if entry then entry.index=math.min(entry.index,route.lakeStart) end
        ns.char.lakeRouteRevisions[route.id]=route.lakeRevision
    end
    ns.char.eastRouteRevisions=ns.char.eastRouteRevisions or {}
    if route.eastRevision and ns.char.eastRouteRevisions[route.id]~=route.eastRevision then
        ns.char.eastRouteArchive=ns.char.eastRouteArchive or {}
        ns.char.eastRouteArchive[route.id]={revision=route.eastRevision,steps=ns.Copy(saved)}
        for index,ids in pairs(route.eastOriginalGoals) do
            if saved[index]=="skipped" then
                ns.char.goalProgress=ns.char.goalProgress or {}
                for _,id in ipairs(ids) do if not ns.char.goalProgress[id] then ns.char.goalProgress[id]="skipped" end end
            end
            saved[index]=nil
        end
        for _,undo in ipairs(ns.char.journeyUndo or {}) do if undo.route==route.id and undo.steps then
            for index in pairs(route.eastOriginalGoals) do undo.steps[index]=nil end
        end end
        local entry=(ns.char.routeEntries or {})[route.id];if entry then entry.index=math.min(entry.index,route.eastStart) end
        ns.char.eastRouteRevisions[route.id]=route.eastRevision
    end
    ns.char.routeBatchRevisions=ns.char.routeBatchRevisions or {}
    if route.batchRevision and ns.char.routeBatchRevisions[route.id]~=route.batchRevision then
        ns.char.routeRevisionArchive=ns.char.routeRevisionArchive or {}
        ns.char.routeRevisionArchive[route.id]=ns.Copy(saved)
        for index,ids in pairs(route.batchOriginalGoals or {}) do
            if saved[index]=="skipped" then
                ns.char.goalProgress=ns.char.goalProgress or {}
                for _,id in ipairs(ids) do if not ns.char.goalProgress[id] then ns.char.goalProgress[id]="skipped" end end
            end
            saved[index]=nil
        end
        for _,record in ipairs(ns.char.journeyUndo or {}) do if record.route==route.id and record.steps then
            for index in pairs(route.batchOriginalGoals or {}) do record.steps[index]=nil end
        end end
        local entry=(ns.char.routeEntries or {})[route.id]
        if entry then entry.index=math.min(entry.index,route.batchStart) end
        ns.char.routeBatchRevisions[route.id]=route.batchRevision
    end
    if route.coverageRevision then
        ns.char.routeCoverageArchive=ns.char.routeCoverageArchive or {}
        local archives=ns.char.routeCoverageArchive[route.id] or {};ns.char.routeCoverageArchive[route.id]=archives
        local active=false
        for _,q in ipairs(ns.State.quests) do if route.coverageQuests[q.id] then active=true;break end end
        if active or ns.State.level<=route.max+5 then
            for index,step in ipairs(route.steps) do
                for _,goal in ipairs(step.goals or {}) do
                    if route.coverageQuests[goal.quest] and J.Applies(step.only) and J.Applies(goal.only) and not J.GoalDone(goal)
                        and (goal.t=="accept" and not J.Blocked(goal) or J.OnQuest(goal.quest)) then
                        local status=saved[index]
                        if status==true or status=="confirmed" or status=="optional omitted" then
                            archives[index]=archives[index] or {status=status,revision=route.coverageRevision};saved[index]=nil
                        end
                        -- Coverage recovery preserves explicit declines; normal live-quest
                        -- reconciliation below may still invalidate a false manual completion.
                        if not saved[index] then
                            local entry=(ns.char.routeEntries or {})[route.id]
                            if entry then entry.index=math.min(entry.index,index) end
                        end
                    end
                end
            end
        end
    end
    local active={};for _,quest in ipairs(ns.State.quests) do active[quest.id]=true end
    for index,step in ipairs(route.steps or {}) do
        if ns.Rules.ForeverContent(step) and saved[index]~="skipped" then
            for _,goal in ipairs(step.goals or {}) do
                if goal.quest and active[goal.quest] and J.Applies(step.only) and J.Applies(goal.only) and not J.GoalDone(goal) then
                    local status=saved[index]
                    if status=="confirmed" or status==true or status=="manual" or status=="not applicable"
                        or (status=="optional omitted" or status=="source condition absent") and not J.OptionalDeferred(goal) then
                        ns.char.progressRecoveryArchive=ns.char.progressRecoveryArchive or {}
                        local archive=ns.char.progressRecoveryArchive[route.id] or {};ns.char.progressRecoveryArchive[route.id]=archive
                        archive[index]=archive[index] or {status=status,entry=(ns.char.routeEntries or {})[route.id] and ns.char.routeEntries[route.id].index}
                        saved[index]=nil
                    end
                    -- A join cursor is not evidence that an accepted, unfinished
                    -- earlier quest was completed. Explicit skips stay intact.
                    local entry=(ns.char.routeEntries or {})[route.id]
                    if not saved[index] and entry then entry.index=math.min(entry.index,index) end
                    break
                end
            end
        end
    end
end
function J.Selected()
    J.NormalizeReturns()
    J.UpgradeEvidence()
    local route=J.Get(ns.char.route)
    local catchUp
    if route and ns.State.level<(route.min or 1) then route=nil end
    if route and ns.SoloRoutes and (ns.char.routeMode=="manual" or ns.State.level<=(route.max or 0)) then
        ns.SoloRoutes.CampingPickup(route,true)
    end
    if not ns.char.routeMode then ns.char.routeMode=route and not route.live and route.category~="Leveling" and "manual" or "auto" end
    if ns.char.routeMode=="auto" then
        if ns.char.autoClassRoute then
            route=ns.char.routeReturn and J.Get(ns.char.routeReturn.id) or nil
            ns.char.autoClassRoute=nil;ns.char.routeReturn=nil
        end
        local level=math.min(ns.State.level,ns.Rules.Cap())
        if not route or route.category~="Leveling" or level<route.min then
            route=J.Recommended()
            catchUp=true
        elseif J.Finished(route) then
            local following=J.CampaignNext(route)
            if following and following.min<=level then
                route=following
            else
                route=J.Recommended(route) or J.Get("live")
                catchUp=true
            end
        elseif level>route.max then
            local following=J.CampaignNext(route)
            route=following and following.min<=level and following or J.Recommended(route) or J.Get("live")
            catchUp=true
        end
    elseif not route then ns.char.routeMode="auto";route=J.Recommended();catchUp=true end
    route=route or J.Routes()[1]
    if ns.char.route~=route.id then ns.char.route=route.id end
    J.ReconcileRoute(route)
    J.Join(route,catchUp)
    ns.char.optionalPickupRepair=ns.char.optionalPickupRepair or {}
    if not route.live and not ns.char.optionalPickupRepair[route.id] then
        ns.char.optionalPickupRepair[route.id]=true
        for index,step in ipairs(route.steps or {}) do
            if J.Status(route,index)=="optional omitted" and J.Applies(step.only) then
                for _,g in ipairs(step.goals or {}) do
                    if g.t=="accept" and g.optional and J.Applies(g.only) and not J.OptionalDeferred(g)
                        and (not g.qlvl or g.qlvl+5>=ns.State.level) and not J.GoalDone(g) then
                        ns.char.routes[route.id][index]=nil
                        local entry=(ns.char.routeEntries or {})[route.id]
                        if entry and entry.index>index then entry.index=index end
                    end
                end
            end
        end
    end
    return route
end
function J.Select(id,mode,catchUp)
    local route=J.Get(id)
    if not route then return false end
    if (route.min or 1)>ns.Rules.Cap() then ns.Message("This guide is retained for the 1-60 campaign. Active progression currently stops at level "..ns.Rules.Cap()..".");return false end
    if ns.State.level<(route.min or 1) then ns.Message("This route begins at level "..route.min..".");return false end
    local previous=J.Get(ns.char.route)
    if previous and previous.id~=route.id and previous.category=="Class" and route.category=="Dungeon" then
        J.PushReturn(previous.id,ns.char.routeMode or "manual")
    elseif mode~="auto" and previous and previous.category=="Leveling" and route.category~="Leveling" then
        ns.char.routeReturn={id=previous.id,mode=ns.char.routeMode or "auto"}
    end
    if route.category=="Dungeon" and not ns.char.routeReturn then local base=J.Recommended();if base then ns.char.routeReturn={id=base.id,mode="auto"} end end
    if route.live and mode~="auto" then ns.char.liveHidden=nil end
    ns.char.journeyPaused=false;ns.char.route=id; ns.char.routeMode=mode or "manual"; J.Join(route,catchUp)
    J.Advance(); ns.Emit("STATE_CHANGED"); return true
end
function J.ActiveClassRoute()
    local best,score
    for _,r in ipairs(J.ClassRoutes(true)) do
        local matches=0;local index=J.QuestIndex(r)
        for _,q in ipairs(ns.State.quests) do
            for _,entry in ipairs(index[q.id] or {}) do
                local goal=entry.goal
                if goal.t~="accept" and not J.GoalDone(goal) and not J.Blocked(goal) then
                    matches=matches+1;break
                end
            end
        end
        if matches>0 and (not J.ClassPlanReady or J.ClassPlanReady(r)) and (not best or matches>score or matches==score and r.id<best.id) then best,score=r,matches end
    end
    return best
end
function J.Automatic(routeID)
    local route=type(routeID)=="string" and J.Get(routeID) or J.Recommended()
    if not route then return false end
    ns.char.declinedClassRoutes=nil
    ns.char.routeReturn=nil
    ns.char.autoClassRoute=nil
    return J.Select(route.id,"auto",true)
end
function J.Return(pin)
    if ns.char.autoClassRoute and ns.char.autoClassRoute==ns.char.route then
        ns.char.declinedClassRoutes=ns.char.declinedClassRoutes or {};ns.char.declinedClassRoutes[ns.char.autoClassRoute]=true;ns.char.autoClassRoute=nil
    end
    local saved=ns.char.routeReturn; ns.char.routeReturn=saved and saved.parent or nil
    local route=saved and J.Get(saved.id)
    -- Clicking a named return guide is a manual choice. Automatic detours
    -- must not send the player straight back to the pickup they just left.
    if pin==true and route and ns.State.level>=(route.min or 1) then return J.Select(route.id,"manual") end
    if route and ns.State.level>=(route.min or 1)
        and (route.category~="Leveling" or saved.mode=="manual" or ns.State.level<=(route.max or ns.Rules.CampaignCap())) then
        return J.Select(route.id,saved.mode)
    end
    if route and route.category=="Leveling" and saved.mode=="auto" then
        local following=J.CampaignNext(route)
        if following and following.min<=ns.State.level then return J.Select(following.id,"auto",true) end
    end
    local recommended=J.Recommended()
    return J.Select(recommended and recommended.id or "live","auto")
end
function J.ClassRoutes(activeOnly)
    local choices={}
    for _,route in ipairs(J.Routes()) do
        if route.category=="Class" then
            local active=false;local index=J.QuestIndex(route)
            for _,q in ipairs(ns.State.quests or {}) do if index[q.id] then active=true;break end end
            -- A suggested source level range is not an expiry date for an active class quest.
            if active or not activeOnly and ns.State.level>=route.min and route.min<=ns.Rules.Cap() then
                J.ReconcileRoute(route)
                local final=route.finalQuest
                if not final then
                    for _,step in ipairs(route.steps or {}) do if ns.Rules.ForeverContent(step) and J.Applies(step.only) then
                        for _,g in ipairs(step.goals or {}) do
                            if ns.Rules.ForeverContent(g) and g.t=="turnin" and g.quest and J.Applies(g.only) then final=g.quest end
                        end
                    end end
                end
                if not J.Finished(route) and (not final or not J.QuestDone(final)) then choices[#choices+1]=route end
            end
        end
    end
    table.sort(choices,function(a,b)
        if a.classRecovery~=b.classRecovery then return a.classRecovery==true end
        if a.min~=b.min then return a.min>b.min end;return a.id<b.id
    end)
    return choices
end
-- Visible pickup opportunity, including unaccepted starting-zone class chains.
function J.ClassOpportunity()
    for _,route in ipairs(J.ClassRoutes()) do if not (ns.char.declinedClassRoutes or {})[route.id] then
        for _,step in ipairs(route.steps or {}) do if ns.Rules.ForeverContent(step) and J.Applies(step.only) then for _,g in ipairs(step.goals or {}) do
            if g.t=="accept" and J.Applies(g.only) and not J.GoalDone(g) and not J.OptionalDeferred(g) and not J.Blocked(g) then return route,g end
        end end end
    end end
end
function J.ClassRoute() return J.ClassRoutes()[1] end
function J.OnQuest(id)
    if J.questLookupSource~=ns.State.quests then
        J.questLookup={};J.questLookupSource=ns.State.quests
        for _,q in ipairs(ns.State.quests or {}) do J.questLookup[q.id]=q end
    end
    local quest=J.questLookup[id]
    local on=ns.Safe(ns.API.Call("C_QuestLog","IsOnQuest",id))
    if type(on)=="boolean" then return on,on and quest or nil end
    return quest~=nil,quest
end
-- Turn-in advice requires native readiness, not the authored step index or a
-- previous manual confirmation. Explicit unfinished objectives win over a
-- contradictory/stale complete flag.
function J.ObjectiveState(objective)
    objective=ns.Safe(objective)
    if type(objective)~="table" then return end
    local finished=ns.Safe(objective.finished)
    if finished==false then return false end
    local have,need=ns.Safe(objective.numFulfilled),ns.Safe(objective.numRequired)
    if type(have)=="number" and type(need)=="number" and need>0 then return have>=need end
    if finished==true then return true end
end
function J.ObjectiveUnfinished(objective)
    return J.ObjectiveState(objective)==false
end
function J.ReadyToTurnIn(id)
    local on,quest=J.OnQuest(id);if not on then return false end
    local ready=ns.Safe(ns.API.Call("C_QuestLog","ReadyForTurnIn",id))
    if ready==false then return false end
    if ready~=true then
        local complete=ns.Safe(ns.API.Call("C_QuestLog","IsComplete",id))
        if complete==nil then complete=quest and quest.complete end
        if complete~=true then return false end
    end
    local objectives=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",id))
    if type(objectives)~="table" then objectives=ready~=true and quest and quest.objectives or {} end
    for _,objective in ipairs(objectives) do
        if J.ObjectiveUnfinished(objective) then return false end
    end
    return true
end
function J.QuestsOutsideRoute(route)
    if not route or route.live then return {} end
    local contexts={route};local missing={}
    if route.planSlug then
        local saved=ns.char.routeReturn;local seen={[route.id]=true};local depth=0
        while saved and depth<8 do
            local parent=not seen[saved.id] and J.Get(saved.id)
            if parent then contexts[#contexts+1]=parent;seen[parent.id]=true end
            saved=saved.parent;depth=depth+1
        end
    end
    for _,quest in ipairs(ns.State.quests) do
        local covered=false
        for _,context in ipairs(contexts) do
            local entry=(ns.char.routeEntries or {})[context.id]
            for _,record in ipairs(J.QuestIndex(context)[quest.id] or {}) do
                if record.goal.t~="accept" and record.step>=(entry and entry.index or 1)
                    and not J.Status(context,record.step) and not J.GoalDone(record.goal) then covered=true;break end
            end
            if covered then break end
        end
        if not covered and not J.QuestDone(quest.id) then missing[#missing+1]=quest end
    end
    return missing
end
function J.PrerequisiteGroups(g)
    local meta=ns.Forever.Quest(g.quest)
    local all,any
    if meta and meta.correctedPrerequisites then
        all,any=meta.preAll or {},meta.pre or {}
    elseif (g.soloSpeedrun or g.sourceRouteConditions) and (#(g.preAll or {})>0 or #(g.pre or {})>0) then
        all,any=g.preAll or {},g.pre or {}
    elseif meta and (#(meta.preAll or {})>0 or #(meta.pre or {})>0) then
        all,any=meta.preAll or {},meta.pre or {}
    elseif g.preAll then
        all,any=g.preAll,g.pre or {}
    else
        all,any=g.pre or {},{}
    end
    return all,any,meta and meta.parent
end
function J.MissingPrerequisites(g)
    local all,any=J.PrerequisiteGroups(g)
    local missing={}
    for _,id in ipairs(all) do if not J.QuestDone(id) then missing[#missing+1]=id end end
    local requiredCount=#missing
    local firstGroup=requiredCount>0 and "all" or nil
    if #any>0 then
        local satisfied=false;for _,id in ipairs(any) do if J.QuestDone(id) then satisfied=true;break end end
        if not satisfied then
            firstGroup=firstGroup or "any"
            for _,id in ipairs(any) do missing[#missing+1]=id end
        end
    end
    return missing,firstGroup,requiredCount>0 and requiredCount or #missing
end
function J.PickupPrerequisites(g)
    local meta=ns.Forever.Quest(g.quest)
    if meta and meta.parent and not J.OnQuest(meta.parent) then
        if J.QuestDone(meta.parent) then return {},0 end
        return {meta.parent},1
    end
    local missing,_,count=J.MissingPrerequisites(g)
    return missing,count
end
function J.OptionalDeferred(g)
    if not g.optional then return false end
    if g.quest and (J.OnQuest(g.quest) or J.QuestDone(g.quest)) or g.item and (ns.State.owned[g.item] or 0)>0 then return false end
    if g.t=="accept" then
        for item,count in pairs(g.optionalSupplies or {}) do if (ns.State.owned[item] or 0)<count then return true end end
        if g.minLevel and g.minLevel>ns.State.level then return true end
        if g.item and (ns.State.owned[g.item] or 0)==0 then return true end
        if #J.MissingPrerequisites(g)>0 then return true end
        -- A source-optional pickup is a player choice, not an automatic omission.
        return false
    end
    return true
end
function J.Blocked(g)
    if not ns.Rules.ForeverContent(g) then return "Outside the Forever guide" end
    if g.routeBlockReason then return g.routeBlockReason end
    local access=ns.TripPlanning and ns.TripPlanning.UpperPreparation(g)
    if access then return "UBRS access needed. "..access[1] end
    if g.t=="turnin" and g.quest and J.OnQuest(g.quest) and not J.QuestDone(g.quest) and not J.ReadyToTurnIn(g.quest) then
        return "Finish the remaining native quest objectives before this turn-in. If quest data is still loading, wait for the quest log to update."
    end
    if g.batchAfterQuest and not J.QuestDone(g.batchAfterQuest) then
        return "Finish Sven's Revenge at the mound by the old stump before this grouped skeleton pass. This objective remains unfinished."
    end
    if g.batchActiveQuest and not J.OnQuest(g.batchActiveQuest) and not J.QuestDone(g.batchActiveQuest) then
        return "Prepare the shared Duskwood pass first: accept "..(ns.Data.questSupport.meta[g.batchActiveQuest] and ns.Data.questSupport.meta[g.batchActiveQuest].name or "quest #"..g.batchActiveQuest)..". This objective remains unfinished."
    end
    if ns.State.class=="PALADIN" and ns.State.level<24 and (g.quest==1442 or g.item==6995 or g.item==7083) then
        return "Paladin BFD / Kor Gem trip is planned for level 24. Continue Duskwood/Wetlands leveling first."
    end
    if g.routeMinLevel and ns.State.level<g.routeMinLevel then return "Planned for level "..g.routeMinLevel.." or later, after the Eastvale and Lost Guards pass. Elite encounters may still require a group." end
    if g.minLevel and g.minLevel>ns.Rules.Cap() or g.t=="level" and (g.level or 60)>ns.Rules.Cap() then return "Beyond the active level cap" end
    if g.minLevel and g.minLevel>ns.State.level then return "Requires level "..g.minLevel end
    if g.t=="accept" then
        local support=ns.Data.questSupport
        local restriction=ns.Forever.PickupRestriction(g.quest,ns.State.level)
        if restriction then return restriction end
        local missing,group=J.MissingPrerequisites(g)
        if missing[1] then
            local names={}
            for i=1,(group=="any" and #missing or 1) do
                local meta=support and support.meta[missing[i]]
                names[#names+1]=meta and (meta.variantName or meta.name) or "quest #"..missing[i]
            end
            return (group=="any" and "Complete one of " or "Complete ")..table.concat(names," or ").." before this pickup"
        end
    end
    if g.t=="collect" and J.ItemSourceConflict(g) then return "Source item identity conflicts with the client. Check the native quest log; this action will not advance or navigate automatically." end
    if g.t=="collect" and g.quest and g.item and not J.PreparationCount(g) and not J.QuestDone(g.quest) then
        if not J.OnQuest(g.quest) then return "Accept the quest before following this collection objective" end
        if not J.ItemObjective(g) then return "Live quest item objective is not matched yet. Check the native quest log; no numbered counter will be guessed." end
    end
    if g.quest and not g.direct and (g.t=="turnin" or g.t=="complete" or g.t=="kill" or g.t=="interact")
        and not J.OnQuest(g.quest) and not J.QuestDone(g.quest) then return "Quest is not in your log; check its pickup instructions" end
end
function J.Prerequisite(g)
    if not g or not g.quest or g.direct then return end
    local ids,limit
    if g.t=="accept" then
        ids,limit=J.PickupPrerequisites(g)
    elseif not J.OnQuest(g.quest) and not J.QuestDone(g.quest) then
        ids,limit={g.quest},1
    end
    if not ids or not ids[1] then return end
    local routes=J.Routes()
    local current=J.Get(ns.char.route)
    local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    local seen,budget={},32
    local function actionFor(id,depth)
        if seen[id] or depth>8 or budget==0 or J.QuestDone(id) then return end
        seen[id]=true;budget=budget-1
        local on=J.OnQuest(id)
        local ready=on and J.ReadyToTurnIn(id)
        if not on and current then
            for _,entry in ipairs(J.QuestIndex(current)[id] or {}) do
                local goal=entry.goal
                if goal.t=="accept" then
                    local _,reason=J.GoalDone(goal)
                    if reason=="skipped" or J.Status(current,entry.step)=="skipped" then return end
                end
            end
        end
        local best,bestScore,needs,needLimit
        for _,route in ipairs(routes) do
            if not route.planSlug and (route.min or 1)<=ns.State.level then
                for _,entry in ipairs(J.QuestIndex(route)[id] or {}) do
                    local goal=entry.goal
                    local matches=not on and goal.t=="accept" or ready and goal.t=="turnin"
                        or on and not ready and (goal.t=="complete" or goal.t=="kill" or goal.t=="collect" or goal.t=="interact")
                    if matches and not J.GoalDone(goal) and not J.OptionalDeferred(goal)
                        and J.Status(route,entry.step)~="skipped" then
                        if not J.Blocked(goal) then
                            local score=(route==current and 4 or 0)+(goal.map and goal.x and goal.y and 2 or 0)+(map and goal.map==map and 4 or 0)
                            if not best or score>bestScore then best={route,entry.step,goal};bestScore=score end
                        elseif goal.t=="accept" and not needs then
                            local missing,count=J.PickupPrerequisites(goal)
                            if #missing>0 then needs,needLimit=missing,count end
                        end
                    end
                end
            end
        end
        if best then return best end
        if not on and ns.QuestSupplies and ns.QuestSupplies.Eligible(id,ns.State.level) then
            local facts=(ns.Data.dungeonPreparation or {})[id]
            local point
            for _,candidate in ipairs(facts and facts.pickup or {}) do
                if (candidate.kind==1 or candidate.kind==2) and candidate.map and candidate.x and candidate.y then
                    point=point or candidate
                    if candidate.map==map then point=candidate;break end
                end
            end
            if point then
                return {current,0,{id="pickup-reference:"..id,t="accept",quest=id,title=ns.QuestSupplies.Name(id),
                    map=point.map,x=point.x,y=point.y,note="Source-listed pickup to prepare the current guide action."}}
            end
        end
        if not on and not needs then
            needs,needLimit=J.PickupPrerequisites({quest=id})
        end
        for index=1,needLimit or 0 do
            local prior=actionFor(needs[index],depth+1);if prior then return prior end
        end
    end
    for index=1,limit do
        local action=actionFor(ids[index],1)
        if action then return action[1],action[2],action[3] end
    end
end
function J.Action(route,steps)
    local step,index=J.Current(route,steps); local first
    local focus=J.focusGoal
    if focus and focus.route==ns.char.route and focus.index==index then
        for _,g in ipairs(step and step.goals or {}) do
            if g.id==focus.id and J.Applies(g.only) and not J.OptionalDeferred(g) and not J.GoalDone(g) and not J.Blocked(g) then
                if ns.ActionEvidence then ns.ActionEvidence.Watch(g) end;return g,step,index
            end
        end
        J.focusGoal=nil
    end
    for _,g in ipairs(step and step.goals or {}) do
        if J.Applies(g.only) and not J.GoalDone(g) and not J.OptionalDeferred(g) then
            first=first or g
            if not J.Blocked(g) then if ns.ActionEvidence then ns.ActionEvidence.Watch(g) end;return g,step,index end
        end
    end
    if not first and step and step.quest and not step.goals and not J.QuestDone(step.quest) then first=J.QuestAction(step) end
    if ns.ActionEvidence then ns.ActionEvidence.Watch(first) end
    return first,step,index
end
function J.QuestAction(step,phase)
    local kind=phase
    if not kind then
        local on=J.OnQuest(step.quest)
        kind=not on and "accept" or J.ReadyToTurnIn(step.quest) and "turnin" or "complete"
    end
    local goal={id="quest-route:"..step.quest..":"..kind,t=kind,quest=step.quest,title=step.text,note=step.detail}
    if kind=="accept" then
        goal.minLevel=step.minLevel
        if step.prereq then goal.pre={step.prereq} end
    end
    local objectives=not phase and kind=="complete" and ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",step.quest))
    if type(objectives)=="table" then for i,o in ipairs(objectives) do if J.ObjectiveUnfinished(o) then
        goal.oi=i;goal.id=goal.id..":objective:"..i;goal.title=ns.Safe(o.text,step.text);goal.nativeText=true;break
    end end end
    local point=kind=="accept" and step.pickup or kind=="turnin" and step.turnin
    if kind~="complete" then
        goal.npcName=point and point.npcName
        goal.note=point and point.place or goal.note
    end
    if point and (point.map or point.zone) and point.x and point.y then
        goal.map=point.map or ns.World.MapForZone(point.zone);goal.x=point.x/100;goal.y=point.y/100
    end
    return goal
end
-- Objective order is not item identity. The native client can reorder the live list.
local function objectiveName(text)
    if type(text)~="string" then return "" end
    text=text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|H.-|h(.-)|h","%1")
    return text:lower():gsub("%d+%s*/%s*%d+",""):gsub("[%p]"," "):gsub("%s+"," "):match("^%s*(.-)%s*$")
end
local function includesName(text,name)
    if name=="" then return false end
    return (" "..text.." "):find(" "..name.." ",1,true)~=nil or (" "..text.." "):find(" "..name.."s ",1,true)~=nil
end
-- Share the existing item-name scan. Hovers only examine the current
-- quest's records and never select a route or set a navigation target.
local function indexQuestItems()
    local routes=J.RouteSource()
    if J.sourceItemNamesFor~=routes then
        J.sourceItemNamesFor=routes;J.sourceItemNames={};J.collectionSources={}
        for _,route in ipairs(routes or {}) do for _,step in ipairs(route.steps or {}) do for _,goal in ipairs(step.goals or {}) do
            if goal.t=="collect" and goal.quest and goal.item and goal.itemName then
                local names=J.sourceItemNames[goal.quest] or {};J.sourceItemNames[goal.quest]=names
                names[goal.item]=names[goal.item] or {};names[goal.item][objectiveName(goal.itemName)]=true
                local named=goal.from or goal.objName or goal.fromNpcs and goal.fromNpcs[1]
                local note=goal.note and not goal.note:find("in your bags",1,true) and not goal.note:match(" x%d+$")
                if (named or note) and not step.superseded and ns.Rules.ForeverContent(step) and ns.Rules.ForeverContent(goal) then
                    local list=J.collectionSources[goal.quest] or {};J.collectionSources[goal.quest]=list
                    list[#list+1]={route=route,step=step,goal=goal,named=named~=nil}
                end
            end
        end end end
    end
end
function J.ItemSourceConflict(g)
    if not g or not g.quest or not g.item then return false end
    local item=ns.API.Item(g.item);local native=objectiveName(item and item.name)
    if native=="" then return false end
    indexQuestItems()
    local names=J.sourceItemNames[g.quest] or {}
    if names[g.item] and names[g.item][native] then return false end
    for id,aliases in pairs(names) do if id~=g.item and aliases[native] then return true end end
    return false
end
function J.PreparationCount(g)
    local costs=ns.Data.questSupport and ns.Data.questSupport.costItems
    local count=costs and costs[g.quest] and costs[g.quest][g.item]
    local quest=ns.Data.questSupport.quests[g.quest]
    if quest and quest.preparation and quest.preparation[g.item] then return 1 end
    return type(count)=="number" and count>0 and count or nil
end
local function matchItem(g,objectives)
    if type(objectives)~="table" then return end
    local info=ns.API.Item(g.item)
    local name=objectiveName(info and info.name or g.itemName)
    if name=="" then return end
    local found,index
    for i,o in ipairs(objectives) do
        o=ns.Safe(o)
        local text=type(o)=="table" and ns.Safe(o.text);local normalized=objectiveName(text)
        local linked=type(text)=="string" and tonumber(text:match("|Hitem:(%d+)")) or nil
        local objectName=objectiveName(g.fromKind=="object" and g.from or g.objName)
        local matches=linked and linked==g.item or not linked and (includesName(normalized,name) or includesName(normalized,objectName))
        if matches and not linked then
            -- Do not bind a short name to a different, longer item name.
            for item in pairs(ns.Data.questSupport and ns.Data.questSupport.quests[g.quest] and ns.Data.questSupport.quests[g.quest].items or {}) do
                if item~=g.item then
                    local other=ns.API.Item(item);local otherName=objectiveName(other and other.name)
                    if otherName==name or includesName(normalized,otherName) and (#otherName>#name or not includesName(name,otherName)) then matches=false;break end
                end
            end
        end
        if matches then if found then return nil,"ambiguous" end;found,index=o,i end
    end
    return found,index
end
function J.ItemObjective(g)
    if not g or not g.quest or not g.item or not J.OnQuest(g.quest) then return end
    return matchItem(g,ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",g.quest)))
end
-- Only associate an unfinished, readable native objective with its matching
-- guide item. Quest order, map proximity and bag quantities are not evidence.
function J.QuestItemSources(quest)
    local found={}
    if not ns.char or not ns.State.classID or not quest or not J.OnQuest(quest) then return found end
    local objectives=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",quest))
    if type(objectives)~="table" then return found end
    indexQuestItems()
    local dungeonsEnabled=not J.Speedrunning() and (ns.char.dungeonJourney or {}).enabled==true
    for _,record in ipairs(J.collectionSources[quest] or {}) do
        local goal,step=record.goal,record.step
        if availableRoute(record.route,dungeonsEnabled) and J.Applies(step.only) and J.Applies(goal.only)
            and not J.OptionalDeferred(goal)
            and (not ns.SoloRoutes or ns.SoloRoutes.Conditions(step.soloWhen)==true and ns.SoloRoutes.Conditions(goal.soloWhen)==true)
            and not J.ItemSourceConflict(goal) then
            local objective,index=matchItem(goal,objectives)
            if objective and J.ObjectiveState(objective)~=true then
                local previous=found[index]
                if previous and previous.goal.item~=goal.item then found[index]=false
                elseif previous==nil or previous and not previous.named and record.named then
                    found[index]={goal=goal,text=ns.Safe(objective.text),named=record.named,unfinished=J.ObjectiveUnfinished(objective)}
                end
            end
        end
    end
    return found
end
function J.ItemName(g)
    local item=g.item and ns.API.Item(g.item)
    return item and item.name or g.itemName or (g.item and "Item #"..g.item)
end
function J.Progress(g)
    if not g or g.nativeText then return end
    if g.t=="collect" and J.ItemSourceConflict(g) then return "Item identity conflict; check the native quest log" end
    local preparation=g.t=="collect" and g.item and J.PreparationCount(g)
    if g.quest then
        local objectives=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",g.quest))
        if type(objectives)~="table" then objectives={} end
        local o=g.t=="collect" and g.item and J.ItemObjective(g) or not (g.t=="collect" and g.item) and g.oi and objectives[g.oi]
        if not o and g.t=="complete" then for _,objective in ipairs(objectives) do if J.ObjectiveUnfinished(objective) then o=objective; break end end end
        if o then
            if g.dungeon and g.t=="complete" and ns.Safe(o.text) then return ns.Safe(o.text) end
            local have,need=ns.Safe(o.numFulfilled),ns.Safe(o.numRequired)
            if type(have)=="number" and type(need)=="number" and need>0 then return have.." / "..need end
            return ns.Safe(o.text)
        end
        if preparation then return math.min(ns.State.owned[g.item] or 0,preparation).." / "..preparation.." preparation supplies" end
        if g.t=="collect" and g.item then return "Waiting for matching item objective" end
    end
    if g.item then local count=J.CollectionRequired(g);if count then return math.min(ns.State.owned[g.item] or 0,count).." / "..count end end
end
function J.Status(route,index) return (ns.char.routes[route.id] or {})[index] end
local function blackwoodActions()
    local source=ns.Data.blackwoodActions
    local function action(id,template)
        local goal=ns.Copy(template)
        goal.id="live:4763:"..id
        goal.quest=4763;goal.live=true
        return goal
    end
    local goals={}
    local summon=action("summon",source.summon)
    if not J.GoalDone(summon) then
        local owned=ns.State.owned
        if (owned[12347] or 0)>0 then
            for _,sample in ipairs(source.samples) do
                goals[#goals+1]=action("sample:"..sample.item,sample)
            end
            goals[#goals+1]=summon
        elseif (owned[12346] or 0)>0 then
            goals[#goals+1]=action("fill",source.fill)
        end
    end
    goals[#goals+1]=action("talisman",source.talisman)
    return goals
end
function J.Steps(route)
    route=route or J.Selected()
    if not route.live then return route.steps or {} end
    local steps={}
    local dungeonQuests={}
    local soloFallback=J.Speedrunning() and ns.char.routeMode~="manual"
    if soloFallback then
        for _,dungeon in ipairs(ns.Data.dungeons or {}) do
            if ns.Rules.ForeverContent(dungeon) then
                for _,quest in ipairs(dungeon) do
                    if ns.Rules.ForeverContent(quest) then dungeonQuests[quest.id]=true end
                end
            end
        end
    end
    for _,q in ipairs(ns.State.quests) do if not soloFallback or not (dungeonQuests[q.id] or ns.Data.InstanceQuest(q.id)) then
        local goals={}
        local ready=J.ReadyToTurnIn(q.id)
        if ready then goals[1]={id="live:"..q.id..":turnin",t="turnin",live=true,quest=q.id,title=q.title}
        elseif q.id==4763 then goals=blackwoodActions()
        else
            local objectives=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",q.id))
            for oi,o in ipairs(type(objectives)=="table" and objectives or {}) do
                o=ns.Safe(o)
                if type(o)=="table" and J.ObjectiveState(o)~=true then
                    local title=ns.Safe(o.text)
                    if type(title)~="string" or title=="" then title="Complete quest objective" end
                    local goal={id="live:"..q.id..":objective:"..oi,t="complete",live=true,quest=q.id,oi=oi,title=title,nativeText=true}
                    -- Forever quest 2882 / item 9275 (client quest data and Forever NPC drop references).
                    if q.id==2882 and title:lower():find("key",1,true) then
                        goal.title="Loot Cuergo's Key from the treasure pirates"
                    end
                    goals[#goals+1]=goal
                end
            end
            if #goals==0 then
                goals[1]={id="live:"..q.id..":complete",t="complete",live=true,quest=q.id,title=q.title,
                    note="Check the native quest log while Journey waits for objective or turn-in confirmation."}
            end
        end
        steps[#steps+1]={quest=q.id,text=q.title,detail=ready and "Return for your reward." or nil,goals=goals,live=true,map=q.map,level=q.level}
    end end
    return steps
end
function J.QuestDone(id)
    if not id or J.OnQuest(id) then return false end
    local support=ns.Data.questSupport
    local quest=support and support.quests and support.quests[id]
    if quest and quest.repeatable then
        return ns.State.sessionTurnIns[id]==true or ns.API.QuestDone(id)==true
    end
    return ns.char.turnedIn[id]==true or ns.API.QuestDone(id)==true
end
-- Exact source item -> quest-start links, not guessed book names or quest IDs.
function J.ItemStartedQuest(item)
    if J.itemStartSource~=J.RouteSource() then
        J.itemStartSource=J.RouteSource();J.itemStartQuests={}
        for _,route in ipairs(J.RouteSource() or {}) do for _,step in ipairs(route.steps or {}) do
            for _,goal in ipairs(step.goals or {}) do if goal.t=="accept" and goal.item and goal.quest then
                J.itemStartQuests[goal.item]=J.itemStartQuests[goal.item] or {}
                J.itemStartQuests[goal.item][goal.quest]=true
            end end
        end end
    end
    for quest in pairs(J.itemStartQuests[item] or {}) do if J.OnQuest(quest) or J.QuestDone(quest) then return true end end
    return false
end
function J.CollectionRequired(g)
    if g.t=="collect" and J.ItemSourceConflict(g) then return end
    local preparation=g.t=="collect" and g.item and J.PreparationCount(g)
    if preparation then return preparation end
    if g.quest and g.item and g.t=="collect" and J.OnQuest(g.quest) then
        local objective=J.ItemObjective(g);local count=objective and ns.Safe(objective.numRequired)
        return type(count)=="number" and count>0 and count or nil
    end
    if g.quest and g.oi and J.OnQuest(g.quest) then
        local objectives=ns.API.Call("C_QuestLog","GetQuestObjectives",g.quest)
        local objective=type(objectives)=="table" and objectives[g.oi]
        local count=objective and ns.Safe(objective.numRequired)
        if type(count)=="number" and count>0 then return count end
    end
    if type(g.count)=="number" and g.count>0 then return g.count end
    if not g.quest then return 1 end
end
function J.UpgradeEvidence()
    if ns.char.collectionEvidenceSchema==2 then return end
    ns.char.legacyCollectionEvidence=ns.char.legacyCollectionEvidence or {}
    for id,value in pairs(ns.char.goalProgress or {}) do
        if value=="observed-item" or value=="item-started-quest" then
            ns.char.legacyCollectionEvidence[id]=value;ns.char.goalProgress[id]=nil
        end
    end
    ns.char.collectionEvidenceSchema=2
end
function J.RecordCollection(g,reason)
    if g.id then ns.char.goalProgress=ns.char.goalProgress or {};ns.char.goalProgress[g.id]=reason end
    return true,reason
end
-- The Mount Hyjal guide puts these two interactions between accepting and
-- turning in Battle Recall, but the source leaves them without a quest ID.
-- Its turn-in makes those interactions obsolete without proving a visit.
local function goalQuest(g)
    if g.quest then return g.quest end
    local blackwood=ns.Data.questSupport.quests[4763]
    if type(g.id)=="string" and g.id:find("darkshore:",1,true)
        and (g.t=="collect" and blackwood.preparation[g.item] or g.t=="use" and g.item==12346) then
        return 4763
    end
    if (g.t=="use" or g.t=="talk") and type(g.id)=="string"
        and g.id:match("^[^:]+:polestar:forever/50%-60/mount%-hyjal:90:[34]$") then
        return 96550
    end
end
function J.GoalDone(g)
    if not ns.Rules.ForeverContent(g) then return true,"not applicable" end
    if not J.Applies(g.only) then return true,"not applicable" end
    if g.sourceGoal and (ns.char.goalProgress or {})[g.sourceGoal]=="skipped" then return true,"skipped" end
    if g.id and ns.char.goalProgress and ns.char.goalProgress[g.id] then
        local evidence=ns.char.goalProgress[g.id]
        local nativeQuest=g.quest and (g.t=="accept" or g.t=="turnin" or g.t=="complete" or g.t=="collect" or g.t=="kill" or g.t=="interact" or g.oi)
        if nativeQuest then
            if evidence=="skipped" then return true,evidence end
        elseif evidence=="manual" or evidence=="skipped" then return true,evidence
        elseif g.t=="collect" and (evidence=="item-started-quest-v2" or evidence=="quest-starter-collected-v2") then
            return true,evidence
        else
            local observation=(ns.char.actionEvidence or {})[g.id]
            if type(observation)=="table" and observation.kind==g.t and observation.reason==evidence then return true,evidence end
            ns.Forever.Limit("Saved goal status lacks matching action evidence")
        end
    end
    if g.t=="accept" and g.quest and g.closedBy and not J.OnQuest(g.quest) and not J.QuestDone(g.quest) then
        for _,successor in ipairs(g.closedBy) do
            if J.OnQuest(successor) or J.QuestDone(successor) then return true,"source condition absent" end
        end
    end
    if g.quest and not g.live and (g.t=="accept" or g.t=="complete" or g.t=="turnin") then
        local meta=ns.Data.questSupport and ns.Data.questSupport.meta[g.quest]
        if meta and meta.equivalentUnlock and not J.OnQuest(g.quest) then
            for _,alternative in ipairs(meta.excl or {}) do
                if J.QuestDone(alternative) then return true,"alternative-unlock" end
            end
        end
    end
    if g.minLevel and g.minLevel>ns.Rules.Cap() then return false,"Above active content cap" end
    local quest=goalQuest(g)
    if quest and J.QuestDone(quest) then return true,"native-quest-turned-in" end
    if quest==4763 and (g.t=="collect" or g.t=="use") and J.ReadyToTurnIn(quest) then
        return true,"native-quest-ready"
    end
    if quest==4763 and g.t=="use" and g.item==12346 and (ns.State.owned[12347] or 0)>0 then
        return true,"filled-cleansing-bowl"
    end
    if ns.ActionEvidence then local done,reason=ns.ActionEvidence.Done(g);if done then return true,reason end end
    if g.t=="getfp" and ns.Travel then
        if g.node and ns.Travel.Known(g.node)==true or not g.node and ns.Travel.KnownLocation(g) then return true,"native-flight-path" end
    end
    if g.quest and (g.t=="kill" or g.t=="collect" or g.t=="complete" or g.t=="interact" or g.t=="use")
        and J.ReadyToTurnIn(g.quest) then return true,"native-quest-ready" end
    if g.t=="collect" and g.item then
        if g.quest and J.ItemSourceConflict(g) then return false,"source-item-identity-conflict" end
        -- Live quest objective evidence wins over inventory, source defaults and
        -- old completion caches. One carried item never proves an unknown count.
        if g.quest then
            local objective=J.ItemObjective(g)
            if objective then
                return J.ObjectiveState(objective)==true,"matched-native-item-objective"
            end
            local preparation=J.PreparationCount(g)
            if preparation then return (ns.State.owned[g.item] or 0)>=preparation,"current-preparation-supplies" end
            if not J.OnQuest(g.quest) then return false,"Accept the quest first" end
            return false,"Waiting for a matching quest objective"
        end
        -- Only exact item-start links may survive item consumption. Other
        -- supplies are rechecked from current inventory, not latched globally.
        if (g.count or 1)==1 and J.ItemStartedQuest(g.item) then return J.RecordCollection(g,"item-started-quest-v2") end
        local count=J.CollectionRequired(g)
        if count and (ns.State.owned[g.item] or 0)>=count then
            if (g.count or 1)==1 and J.itemStartQuests and J.itemStartQuests[g.item] then return J.RecordCollection(g,"quest-starter-collected-v2") end
            return true,"current-inventory"
        end
        return false
    end
    if g.t=="accept" then return g.quest~=nil and J.OnQuest(g.quest) or false
    elseif g.t=="turnin" then return false
    elseif g.t=="level" then return type(g.level)=="number" and g.level>0 and ns.State.level>=g.level
    elseif g.quest and g.oi then
        if not J.OnQuest(g.quest) then return false,"Accept the quest first" end
        local objectives=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",g.quest))
        if type(objectives)=="table" and ns.Safe(objectives[g.oi]) then
            local objective=objectives[g.oi]
            return J.ObjectiveState(objective)==true,"native-objective"
        end
    elseif g.t=="complete" then return false,"native-quest-objectives" end
    if g.t=="buy" and g.item then
        local count=J.CollectionRequired(g)
        return count~=nil and (ns.State.owned[g.item] or 0)>=count or false,"current-supplies"
    end
    if g.t=="goto" and g.map and g.x and g.y then
        local map,x,y=ns.API.Position()
        if map~=g.map or not x or not y then return false end
        if g.entrance then
            local w,h=ns.WalkingNavigation.Scale(map)
            if not w or not h or ((x-g.x)*w)^2+((y-g.y)*h)^2>8^2 then return false end
        elseif (x-g.x)^2+(y-g.y)^2>=.000009 then return false end
        local rise=ns.WalkingNavigation.HeightDelta(g)
        return not g.z or rise~=nil and math.abs(rise)<6
    end
    if g.t=="learn" and g.spell then
        local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
        return bank and ns.Safe(ns.API.Call("C_SpellBook","IsSpellKnown",g.spell,bank))==true or false,"native-spellbook"
    end
    return false,"Confirm this action manually"
end
function J.GoalText(g)
    if g.nativeText then return g.title or "Complete the quest objective" end
    local kind=g.t
    local names={accept=g.title,turnin=g.title,kill=g.target or g.npcName or g.title,collect=J.ItemName(g) or g.objName or g.title,
        buy=g.itemName or g.title,use=g.itemName or g.title,interact=g.objName or g.target or g.title,talk=g.npcName or g.title,
        learn=g.spellName or g.title,complete=g.title}
    if kind=="note" then return g.text or g.note or "Read the route instructions" end
    if kind=="goto" and g.text then return g.text end
    if kind=="train" then return "Train your class abilities" end
    if kind=="vendor" then return "Vendor stop: sell unneeded items and check repairs" end
    local verbs={accept="Accept",turnin="Turn in",kill="Defeat",collect="Collect",complete="Complete",goto="Travel to",level="Reach level",interact="Interact with",use="Use",learn="Learn",buy="Obtain",talk="Speak to",getfp="Learn the flight path at",fly="Fly to",hearth="Use your hearthstone to return to",sethome="Make this inn your home:"}
    local name=kind=="level" and tostring(g.level or 60) or names[kind] or g.location or g.text or ""
    local text=(verbs[kind] or kind)..(name~="" and " "..name or "")
    local count=kind=="collect" and J.CollectionRequired(g) or g.count
    if count and count>1 and (kind=="kill" or kind=="collect" or kind=="buy") then text=text.." x"..count end
    return text
end
function J.StepDone(step)
    if not ns.Rules.ForeverContent(step) then return true,"not applicable" end
    if step.superseded then return true,"rebatched" end
    if not J.Applies(step.only) then return true,"not applicable" end
    if step.quest then return J.QuestDone(step.quest) end
    if not step.goals or #step.goals==0 then return false end
    local manual,deferred,closed=false,false,false
    for _,g in ipairs(step.goals) do if J.Applies(g.only) then
        local done,reason=J.GoalDone(g)
        if not done then if J.OptionalDeferred(g) then deferred=true else return false end end
        if reason=="manual" or reason=="skipped" then manual=true end
        if reason=="source condition absent" then closed=true end
    end end
    return true,manual and "manual" or deferred and "optional omitted" or closed and "source condition absent" or nil
end

local function turnedInStep(step)
    if step.quest then return J.QuestDone(step.quest) end
    local sawQuest=false
    for _,goal in ipairs(step.goals or {}) do
        if ns.Rules.ForeverContent(goal) and J.Applies(goal.only) then
            local quest=goalQuest(goal)
            if not quest or not J.QuestDone(quest) then return false end
            sawQuest=true
        end
    end
    return sawQuest
end
function J.MarkGoal(g,status)
    if not g.id then return end
    if status=="manual" and J.AutomaticGoal and J.AutomaticGoal(g) and not J.GoalDone(g) then
        ns.Message("This action waits for native completion. Finish it in game, or use Skip to leave it for later.");return false
    end
    if status and J.Remember then J.Remember("goal",g.id,J.GoalText(g)) end
    ns.char.goalProgress=ns.char.goalProgress or {}; ns.char.goalProgress[g.id]=status
    -- Re-open the current segment from this goal if a manual confirmation is undone.
    if not status then
        local route=J.Selected(); ns.char.routes[route.id]=ns.char.routes[route.id] or {}
        for index,step in ipairs(route.steps or {}) do for _,goal in ipairs(step.goals or {}) do
            if goal.id==g.id then
                ns.char.routes[route.id][index]=nil
                local entry=(ns.char.routeEntries or {})[route.id]
                if entry and index<entry.index then entry.index=index; entry.reason="Reopened manually; earlier steps remain unconfirmed" end
            end
        end end
    end
    J.Advance(); ns.Emit("STATE_CHANGED")
end
function J.Current(route,steps)
    route=route or J.Selected()
    local entry=not route.live and (ns.char.routeEntries or {})[route.id]
    for index,step in ipairs(steps or J.Steps(route)) do
        local status=not route.live and J.Status(route,index)
        local hidden=route.live and ns.char.liveHidden and ns.char.liveHidden[step.quest]
        if index>=(entry and entry.index or 1) and ns.Rules.ForeverContent(step) and J.Applies(step.only) and not status and not hidden
            and not (ns.SoloRoutes and ns.SoloRoutes.CampingStepDeferred(step)) then return step,index end
    end
end
function J.Mark(index,status)
    local route=J.Selected()
    if status=="manual" or status=="confirmed" or status==true then
        local step=J.Steps()[index]
        for _,g in ipairs(step and step.goals or {}) do
            if J.AutomaticGoal and J.AutomaticGoal(g) and J.Applies(g.only) and not J.OptionalDeferred(g) and not J.GoalDone(g) then
                ns.Message("This step still has an unfinished native action. Finish it in game, or explicitly skip the action.");return false
            end
        end
    end
    ns.char.routes[route.id]=ns.char.routes[route.id] or {}
    if status and J.Remember then J.Remember("step",index,(J.Steps()[index] or {}).text) end
    if route.live then
        local step=J.Steps()[index]; if step then ns.char.liveHidden=ns.char.liveHidden or {}; ns.char.liveHidden[step.quest]=status end
    else ns.char.routes[route.id][index]=status end
    J.Advance(); ns.Emit("STATE_CHANGED")
end
local function advanceRoute()
    local visited={}
    while true do
        local route=J.Selected()
        if route.live or route.instanceHold or (route.min or 1)>ns.Rules.Cap() or visited[route.id] then break end
        visited[route.id]=true
        -- Preserve consumed quest starters only. Never pre-complete future
        -- quest objectives from unrelated inventory items.
        J.starterCandidates=J.starterCandidates or setmetatable({},{__mode="k"})
        local candidates=J.starterCandidates[route]
        if not candidates then
            candidates={};J.starterCandidates[route]=candidates
            for _,step in ipairs(route.steps or {}) do for _,goal in ipairs(step.goals or {}) do
                if goal.t=="collect" and goal.item and not goal.quest then candidates[#candidates+1]={step=step,goal=goal} end
            end end
        end
        for _,candidate in ipairs(candidates) do
            if J.Applies(candidate.step.only) and J.Applies(candidate.goal.only) then J.GoalDone(candidate.goal) end
        end
        ns.char.routes[route.id]=ns.char.routes[route.id] or {}; local saved=ns.char.routes[route.id]
        local entry=(ns.char.routeEntries or {})[route.id]
        local first=entry and entry.index or 1
        local steps=route.steps or {}
        local blockedAt
        for i=first,#steps do
            if not saved[i] then
                local done,reason=J.StepDone(steps[i])
                if not done then blockedAt=i;break end
                saved[i]=reason or "confirmed"
                J.advanceRevision=(J.advanceRevision or 0)+1
            end
        end
        -- Past the next real action, reconcile quest turn-ins only. Travel,
        -- manual actions and current inventory are still checked in route order.
        local reconciliation=J.questReconciliation
        local state=ns.State
        if blockedAt and (not reconciliation or reconciliation.route~=route
            or reconciliation.quests~=state.questRevision or reconciliation.evidence~=state.questEvidenceRevision
            or reconciliation.first~=first) then
            J.questReconciliation={route=route,quests=state.questRevision,evidence=state.questEvidenceRevision,first=first}
            for i=blockedAt+1,#steps do
                local step=steps[i]
                if not saved[i] and not step.superseded and ns.Rules.ForeverContent(step) and J.Applies(step.only)
                    and turnedInStep(step) then
                    saved[i]="confirmed"
                    J.advanceRevision=(J.advanceRevision or 0)+1
                end
            end
        end
        local finished=J.Finished(route)
        if finished and ns.char.routeReturn and route.category~="Leveling" then
            local savedReturn=ns.char.routeReturn; ns.char.routeReturn=savedReturn.parent
            local previous=J.Get(savedReturn.id)
            local catchUp=false
            if previous and previous.category=="Leveling" and savedReturn.mode=="auto" and ns.State.level>previous.max then
                local following=J.CampaignNext(previous)
                if following and following.min<=ns.State.level then previous=following;catchUp=true end
            end
            if previous and (previous.min or 1)<=ns.State.level
                and (savedReturn.mode=="manual" or (previous.max or ns.Rules.CampaignCap())>=ns.State.level) then
                ns.char.route=previous.id;ns.char.routeMode=savedReturn.mode
                if catchUp then J.Join(previous,true) end
            else
                ns.char.routeMode="auto";ns.char.route=nil
            end
        elseif ns.char.routeMode~="auto" or not finished or route.category~="Leveling" then break end
    end
end
function J.Advance()
    if not ns.db.settings.autoAdvance or ns.char.journeyPaused or J.advancing then return end
    J.advancing=true
    local ok,err=pcall(advanceRoute)
    J.advancing=false
    if not ok then ns.errors.journeyAdvance=tostring(err);return false end
    ns.errors.journeyAdvance=nil;return true
end
function J.NextRoute()
    local r=J.Selected()
    local following=J.CampaignNext(r) or J.Recommended(r)
    if following and following.min>ns.State.level then ns.Message("The next route begins at level "..following.min.."."); return end
    if following and J.Select(following.id,ns.char.routeMode) then return end
    ns.Message("No further route segment is available under this character and content ruleset.")
end
function J.GoalWaypoint(g)
    if not J.Applies(g.only) or J.Blocked(g) then return false end
    local point=ns.Navigation.Location(g)
    if point and ns.Navigation.ShowDestination(point) then return true end
    if g.quest and g.t~="accept" and J.OnQuest(g.quest) and type(QuestMapFrame_OpenToQuestDetails)=="function" then
        QuestMapFrame_OpenToQuestDetails(g.quest)
        return true
    end
    if point then return ns.API.OpenMap(point.map) end
    return false
end
function J.Waypoint(step)
    local chosen
    for _,g in ipairs(step.goals or {}) do if J.Applies(g.only) and not J.GoalDone(g) and not J.OptionalDeferred(g) and not J.Blocked(g) then chosen=g; break end end
    if chosen then
        if J.GoalWaypoint(chosen) then return end
        if chosen.quest and QuestMapFrame_OpenToQuestDetails then QuestMapFrame_OpenToQuestDetails(chosen.quest); return end
        ns.Message("This action has no sourced waypoint. Follow its written instructions."); return
    end
    local p=step.pickup
    if p and p.zone and type(OpenWorldMap)=="function" then local map=ns.World.MapForZone(p.zone); if map then OpenWorldMap(map);return end end
    if step.quest and QuestMapFrame_OpenToQuestDetails then QuestMapFrame_OpenToQuestDetails(step.quest); return end
    ns.Message("This action has no sourced waypoint. Follow its instructions and confirm it manually.")
end
ns.On("PLAYER_STOPPED_MOVING",function()
    if not ns.char or ns.char.journeyPaused or not ns.db.settings.autoAdvance then return end
    local goal=ns.Navigation and ns.Navigation.goal
    if not goal or goal.t~="goto" then return end
    ns.After("routeArrival",function()
        local previous=ns.Navigation and ns.Navigation.goal
        if not previous or previous.t~="goto" or not J.GoalDone(previous) then return end
        J.Advance();local current=J.Action()
        if (previous and previous.id)~=(current and current.id) then ns.Emit("STATE_CHANGED","journey") end
    end)
end)
