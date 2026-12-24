local addonName, ns = ...
local J=ns.Journey
-- Scope the filter to one rendered surface. Compare whole lines, retaining
-- punctuation, links and layout from the first occurrence and never touching
-- route steps, counters or progression keys.
function J.NoteFilter(...)
    local seen={}
    local function fresh(...)
        local lines={}
        for i=1,select("#",...) do
            local block=select(i,...)
            if type(block)=="string" then
                for line in block:gmatch("[^\r\n]+") do
                    local key=line:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):lower():gsub("%s+"," "):match("^%s*(.-)%s*$")
                    key=key:gsub("^at the destination%s*[:%-]%s*",""):gsub("%.$","")
                    if key~="" and not seen[key] then lines[#lines+1]=line;seen[key]=true end
                end
            end
        end
        if lines[1] then return table.concat(lines,"\n") end
    end
    fresh(...)
    return fresh
end
function J.NoteLines(title,lines)
    local fresh=J.NoteFilter(title)
    local result={}
    for _,line in ipairs(lines) do
        local text=fresh(line)
        if text then result[#result+1]=text end
    end
    return result
end
-- Preserve an authored qualifier such as "inside" without repeating the
-- item and source names already printed immediately before it.
local function fieldNote(goal,names)
    local text=goal.note
    if not text or text:find("in your bags",1,true) or text:match(" x%d+$") then return end
    local function strip(name)
        if not name or name=="" then return end
        local lower=text:lower()
        for _,prefix in ipairs({"","the ","from ","from the ","in ","in the "}) do
            local label=prefix..name:lower()
            if lower==label or lower==label.."s" or lower==label.."." then text="";return end
            if lower:sub(1,#label)==label and text:sub(#label+1):match("^[,;:]%s+") then
                text=text:sub(#label+2):gsub("^%s+","");return
            end
        end
    end
    strip(goal.itemName)
    for _,name in ipairs(names) do strip(name) end
    if text~="" then return text end
end
local function collectionSource(goal,includeNote)
    local names,seen={},{}
    local function add(name)
        if name and name~="" and not seen[name] then names[#names+1]=name;seen[name]=true end
    end
    add(goal.from or goal.objName);add(goal.fromAlso)
    local object=goal.fromKind=="object" or not goal.from and goal.objName
    if not object then
        for _,npc in ipairs(goal.fromNpcs or {}) do add(npc.npcName) end
    end
    if not names[1] then
        -- Notes can describe fishing, crafting or a container inside a
        -- dungeon. Don't present their guide stops as NPC drop locations.
        if includeNote then return goal.note end
        return
    end
    local prefix=object and "World object: " or "Loot from: "
    local location=""
    if type(goal.map)=="number" and type(goal.x)=="number" and type(goal.y)=="number"
        and goal.x>=0 and goal.x<=1 and goal.y>=0 and goal.y<=1 then
        local info=ns.Safe(ns.API.Call("C_Map","GetMapInfo",goal.map))
        local zone=type(info)=="table" and ns.Safe(info.name)
        location=(goal.spread and " · Search near " or " · Guide stop in ")..(type(zone)=="string" and zone or "Map #"..goal.map)..string.format(" %.1f, %.1f",goal.x*100,goal.y*100)
    end
    local note=includeNote and fieldNote(goal,names)
    local suffix=note and " · "..note or ""
    -- Compact guide rows already have their own note and entrance lines.
    local full=prefix..table.concat(names," / ")..location..suffix
    if #names>3 then
        return prefix..table.concat(names," / ",1,3).." +"..(#names-3)..location..suffix,full
    end
    return full
end

-- The journal also lists outdoor prerequisites. A matching quest is
-- evidence for instructions, never for an item spawn at its hand-in.
local journalEntries,questIndex
function J.ActiveDungeonQuest(id,goal)
    local entries=ns.Journal.Entries()
    if journalEntries~=entries then
        journalEntries,questIndex=entries,{}
        for _,d in ipairs(entries) do
            for _,q in ipairs(d.questSource or {}) do
                if not q.classic and ns.Rules.ForeverContent(q) then
                    if questIndex[q.id]==nil then questIndex[q.id]={quest=q,dungeon=d}
                    else questIndex[q.id]=false end
                end
            end
        end
    end
    local record=questIndex[id]
    if not record or not J.OnQuest(id) or not ns.Journal.QuestAccess(record.quest) or J.ReadyToTurnIn(id) then return end
    local objectives=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",id))
    if type(objectives)~="table" then return end
    for index,o in ipairs(objectives) do
        o=ns.Safe(o)
        if J.ObjectiveUnfinished(o) and (not goal or not goal.oi or goal.oi==index)
            and (not goal or not goal.nativeText or ns.Safe(o.text)==goal.title) then
            return record.quest,record.dungeon
        end
    end
end
local function dungeonHint(quest,goal)
    local q=J.ActiveDungeonQuest(quest,goal)
    if not q then return end
    if ns.Data.questFieldTips[quest] then return ns.Data.questFieldTips[quest] end
    local hint=J.NoteFilter(q.title,q.goal,"Optional introductory quest:","OPTIONAL, not required")(q.note)
    if hint then return hint end
    return q.goal
end
local function orderedSources(quest)
    local matches=J.QuestItemSources(quest)
    local order={}
    for i,record in pairs(matches) do if record then order[#order+1]=i end end
    table.sort(order)
    return matches,order
end
function J.QuestSearchStops(quest)
    local matches,order=orderedSources(quest)
    local stops={}
    for _,i in ipairs(order) do
        local g=matches[i].goal
        -- Only use a stop attached to this exact collection. Generic quest
        -- pins, en-route handoffs and inferred pickup locations do not qualify.
        if matches[i].unfinished and g.map and g.x and g.y and not g.enrouteDestination then
            local point=ns.Navigation.FinalLocation(g)
            if point and not point.native and not point.handoff then
                stops[#stops+1]={key=g.item,goal=g,point=point,name="Guide stop - "..J.ItemName(g)}
            end
        end
    end
    local objects=ns.Data.questObjectStops[quest]
    if objects and J.ActiveDungeonQuest(quest) then
        local objectives=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",quest))
        local active={}
        for _,o in ipairs(type(objectives)=="table" and objectives or {}) do
            o=ns.Safe(o)
            local text=type(o)=="table" and ns.Safe(o.text)
            if type(text)=="string" then
                local label=text:lower():gsub("%d+%s*/%s*%d+",""):gsub("^check%s+",""):gsub("[:%s]+$","")
                if active[label]~=nil then active[label]=false
                else active[label]=J.ObjectiveUnfinished(o) end
            end
        end
        for _,p in ipairs(objects) do
            if active[p.objective:lower()] then
                stops[#stops+1]={key=p.objective,point=p,name="Guide stop - "..p.name}
            end
        end
    end
    return stops
end
function J.QuestSourceLines(quest,itemsOnly)
    local matches,order=orderedSources(quest)
    local lines={}
    for _,i in ipairs(order) do
        local goal=matches[i].goal
        local source=collectionSource(goal,true)
        local item=J.ItemName(goal)
        if source then
            local text=source:sub(1,#item)==item and source or item.." — "..source
            local entry=ns.Travel.QuestApproach(goal)
            if entry and entry.map==goal.map and entry.label and entry.x and entry.y then
                text=text..string.format(" · Approach via %s %.1f, %.1f",entry.label,entry.x*100,entry.y*100)
            end
            lines[#lines+1]=text
        end
    end
    if not itemsOnly and not lines[1] then
        local hint=dungeonHint(quest)
        if hint then lines[1]=hint end
    end
    return lines
end
-- Present exact route item/object identities. Names never imply a live spawn.
function J.ObjectiveDetail(goal)
    local detail={};if not goal then return detail end
    local source=goal
    if goal.t=="complete" and goal.quest and not goal.item and not goal.from and not goal.objName then
        local matches=J.QuestItemSources(goal.quest)
        local index=goal.oi or next(matches)
        local match=matches[index]
        if match and (goal.oi or not next(matches,index)) and (not goal.nativeText or goal.title==match.text) then source=match.goal end
    end
    if source.item then
        local item=ns.API.Item(source.item)
        detail.item=source.item;detail.name=item and item.name or source.itemName or "Item #"..source.item
        detail.icon=item and item.icon or ns.Safe(ns.API.Call("C_Item","GetItemIconByID",source.item))
        detail.link=item and item.link or "item:"..source.item
    end
    local collecting=goal.quest and goal.t=="collect" and goal.item
    local objective=collecting and J.ItemObjective(goal)
    local preparation=collecting and J.PreparationCount(goal)
    if collecting and J.OnQuest(goal.quest) and not preparation and not objective then
        detail.unmatched=true
        detail.source="Live item objective not matched yet. Check the native quest log; this action cannot auto-complete from a numbered counter."
    end
    if goal.t=="collect" and J.ItemSourceConflict(goal) then
        detail.unmatched=true;detail.source="Item identity conflict between source and client. Source location advice is withheld; check the native quest log."
    end
    if not detail.unmatched then
        detail.source,detail.fullSource=collectionSource(source,source~=goal)
        if not detail.source and goal.t=="complete" and goal.quest and not goal.item then
            detail.source=J.NoteFilter(goal.note,goal.title)(dungeonHint(goal.quest,goal))
        end
        if not detail.source and objective then
            for _,match in pairs(J.QuestItemSources(goal.quest)) do
                if match and match.goal.item==goal.item then
                    detail.source,detail.fullSource=collectionSource(match.goal,not goal.note);break
                end
            end
        end
    end
    if preparation and not objective and not detail.unmatched then detail.source="Preparation supply; not a numbered quest objective. "..(detail.source or "") end
    if detail.item and not goal.itemName and (goal.t=="collect" or goal.t=="use" or goal.t=="buy") then detail.source="Item: "..detail.name..(detail.source and ". "..detail.source or "") end
    return detail
end
function J.Remember(kind,key,title)
    local route=J.Selected();local _,cursor=J.Current();local old=kind=="goal" and (ns.char.goalProgress or {})[key]
    ns.char.journeyUndo=ns.char.journeyUndo or {}
    local history=ns.char.journeyUndo
    history[#history+1]={kind=kind,key=key,title=title,old=old,cursor=cursor,route=route.id,mode=ns.char.routeMode,
        steps=ns.Copy(ns.char.routes[route.id] or {}),entry=ns.Copy((ns.char.routeEntries or {})[route.id]),live=ns.Copy(ns.char.liveHidden or {}),returnRoute=ns.Copy(ns.char.routeReturn),routingSnapshot=true,wetlandsProgress=ns.Copy(ns.char.wetlandsProgress),
        preferredDungeonTrip=ns.char.preferredDungeonTrip,stockadeAttackDeferred=ns.char.stockadeAttackDeferred}
    if #history>20 then table.remove(history,1) end
end
function J.Undo()
    local history=ns.char.journeyUndo or {};local record=table.remove(history)
    if not record then ns.Message("There is no manual action to undo.");return false end
    if record.kind=="skipBatch" then
        ns.char.goalProgress=ns.char.goalProgress or {}
        for id,old in pairs(record.goals or {}) do ns.char.goalProgress[id]=old~=false and old or nil end
    end
    if record.kind=="goal" then ns.char.goalProgress=ns.char.goalProgress or {};ns.char.goalProgress[record.key]=record.old end
    ns.char.routes[record.route]=record.steps;ns.char.routeEntries=ns.char.routeEntries or {};ns.char.routeEntries[record.route]=record.entry or (record.cursor and {index=record.cursor,level=ns.State.level,reason="Returned to your last action; earlier progress is unchanged"})
    ns.char.liveHidden=record.live;ns.char.route=record.route;ns.char.routeMode=record.mode;ns.char.routeReturn=record.returnRoute
    if record.routingSnapshot then ns.char.wetlandsProgress=record.wetlandsProgress;ns.char.preferredDungeonTrip=record.preferredDungeonTrip;ns.char.stockadeAttackDeferred=record.stockadeAttackDeferred end
    ns.Emit("STATE_CHANGED");return true
end
function J.Retrack()
    local route=J.Selected()
    local steps=J.Steps()
    local record
    local function remember()
        if not record then
            J.Remember("skipBatch",nil,"Retrack current guide")
            record=ns.char.journeyUndo[#ns.char.journeyUndo]
            record.goals={}
        end
    end
    local saved=ns.char.routes[route.id] or {}
    local progress=ns.char.goalProgress or {}
    local first
    local function restore(id)
        if not id then return end
        if record and record.goals[id] then return true end
        if progress[id]=="skipped" then
            remember()
            record.goals[id]=progress[id]
            progress[id]=nil
            return true
        end
    end
    for i,step in ipairs(steps) do
        local changed=saved[i]=="skipped"
        if route.live and ns.char.liveHidden and ns.char.liveHidden[step.quest] then
            remember()
            ns.char.liveHidden[step.quest]=nil
            changed=true
        end
        for _,goal in ipairs(step.goals or {}) do
            local own,source=restore(goal.id),restore(goal.sourceGoal)
            changed=changed or own or source
        end
        if changed then
            remember()
            first=first or i
            if saved[i]=="skipped" or saved[i] and not J.StepDone(step) then saved[i]=nil end
        end
    end
    local entry=(ns.char.routeEntries or {})[route.id]
    if first and entry and first<entry.index then entry.index=first end
    ns.char.journeyPaused=false
    J.focusGoal=nil
    ns.SetSetting("guide",true)
    J.Advance()
    ns.Emit("STATE_CHANGED")
    ns.Message(first and "Skipped actions are tracked again for this guide." or "Journey is tracking the current guide.")
end
function J.Pause()
    ns.char.journeyPaused=not ns.char.journeyPaused
    if not ns.char.journeyPaused then J.Advance() end
    ns.Emit("STATE_CHANGED")
end
function J.AutomaticGoal(g)
    if not g then return false end
    if g.t=="learn" then return C_SpellBook and type(C_SpellBook.IsSpellKnown)=="function" end
    return g.t=="accept" or g.t=="turnin" or g.t=="level" or g.t=="goto" and g.map and g.x and g.y
        or g.quest and g.oi or g.t=="complete" or (g.t=="collect" or g.t=="buy") and g.item
end
-- Accepted pickups remain distinct from their later collection/kill/turn-in stops.
function J.ScheduledLater(route,index,current)
    if not route or route.live or not index then return {} end
    local pickups={}
    for i=1,index do local step=route.steps[i]
        if ns.Rules.ForeverContent(step) and not step.superseded and J.Applies(step.only) then for order,g in ipairs(step.goals or {}) do
            if ns.Rules.ForeverContent(g) and g.t=="accept" and g.quest and J.Applies(g.only) and J.OnQuest(g.quest)
                and not J.QuestDone(g.quest) and (not current or current.quest~=g.quest) then
                pickups[g.quest]={pickup=i,order=order,title=g.title}
            end
        end end
    end
    local rows={}
    for i=index+1,#(route.steps or {}) do local step=route.steps[i]
        if ns.Rules.ForeverContent(step) and not step.superseded and not J.Status(route,i) and J.Applies(step.only) then for _,g in ipairs(step.goals or {}) do
            local pickup=pickups[g.quest]
            if ns.Rules.ForeverContent(g) and pickup and not pickup.found and g.t~="accept" and J.Applies(g.only)
                and not J.OptionalDeferred(g) and not J.GoalDone(g) then
                pickup.found=true
                rows[#rows+1]={quest=g.quest,goal=g,step=i,place=step.text,pickup=pickup.pickup,order=pickup.order,
                    objective=g.t~="turnin",text="In quest log - later: "..J.GoalText(g).." at "..step.text}
            end
        end end
    end
    table.sort(rows,function(a,b)
        if a.step~=b.step then return a.step<b.step end
        if a.pickup~=b.pickup then return a.pickup>b.pickup end
        if a.objective~=b.objective then return a.objective end
        if a.order~=b.order then return a.order>b.order end
        return a.quest<b.quest
    end)
    return rows
end
-- A route stop is one task with independent native counters. Group only the
-- uninterrupted objective run containing the current action; travel, pickups,
-- turn-ins and explicit instructions remain ordered boundaries.
-- The adjacent Polestar pickup and turn-in steps name this same stop.
local bundleLocations={
    ["polestar:forever/alliance/dwarf/01-dun-morogh:73"]="Gol'Bolar Quarry",
    ["polestar:forever/alliance/gnome/01-dun-morogh:70"]="Gol'Bolar Quarry",
    ["solo:forever/alliance/dwarf/01-dun-morogh:73"]="Gol'Bolar Quarry",
    ["solo:forever/alliance/gnome/01-dun-morogh:70"]="Gol'Bolar Quarry",
}

function J.GoalPlace(goal,step)
    if not goal then return end
    local point=ns.Navigation.Destination(goal)
    if not point or point==goal then
        local location=goal.location or (step and bundleLocations[step.id])
        if type(location)=="string" and location~="" then return location end
        if type(goal.area)=="number" then
            local name=ns.Safe(ns.API.Call("C_Map","GetAreaInfo",goal.area))
            if type(name)=="string" and name~="" then return name end
        end
    end
    local map=point and point.map or goal.map
    if type(map)=="number" then
        local info=ns.Safe(ns.API.Call("C_Map","GetMapInfo",map))
        local name=type(info)=="table" and ns.Safe(info.name)
        if type(name)=="string" and name~="" then return name end
    end
end

-- Compare physical distance, since the same map fraction can span a
-- short street in a city or a whole hillside outdoors.
local function separateStops(g,current)
    if g.map~=current.map then return true end
    if type(g.z)=="number" and type(current.z)=="number" and math.abs(g.z-current.z)>10 then return true end
    if g.x==current.x and g.y==current.y then return false end
    if not current.map or type(g.x)~="number" or type(g.y)~="number"
        or type(current.x)~="number" or type(current.y)~="number" then return true end
    local w,h=ns.WalkingNavigation.Scale(current.map)
    return not w or not h or ((g.x-current.x)*w)^2+((g.y-current.y)*h)^2>45^2
end
function J.TaskBundle(step,current)
    if not step or not current then return end
    local function objective(g)
        return g and g.quest and (g.t=="kill" or g.t=="collect" or g.t=="complete" or g.t=="interact")
    end
    if not objective(current) then return end
    local run={};local contains=false
    for _,g in ipairs(step.goals or {}) do
        if ns.Rules.ForeverContent(g) and J.Applies(g.only) and not J.OptionalDeferred(g) then
            if objective(g) then
                run[#run+1]=g;if g.id==current.id then contains=true end
            else
                if contains then break end
                run={}
            end
        end
    end
    local questOnlyStep=not step.goals and step.quest==current.quest and current.t=="complete"
    if not contains and not questOnlyStep then return end
    if questOnlyStep or #run==1 and current.t=="complete" and not current.oi then
        local native=ns.API.Call("C_QuestLog","GetQuestObjectives",current.quest)
        if type(native)=="table" and #native>1 then
            run={}
            for oi,o in ipairs(native) do
                o=ns.Safe(o)
                if type(o)=="table" then
                    local copy=ns.Copy(current);copy.oi=oi;copy.nativeText=true;copy.title=ns.Safe(o.text,"Quest objective")
                    -- These are presentation identities, never new saved progress keys.
                    copy.id=nil;copy.sourceGoal=nil;run[#run+1]=copy
                end
            end
        end
    end
    if #run<2 then return end
    local lines,details={},{};local finished,skipped=0,0
    local place=J.GoalPlace(current,step)
    local taskTitle=place or J.GoalText(current)
    local mixedStops=false
    for _,g in ipairs(run) do
        -- A route group can carry objectives across several stops. The heading
        -- should follow the selected objective when the locations differ.
        if g.map and current.map and separateStops(g,current) then
            mixedStops=true
            taskTitle=J.GoalText(current)
        end
        local done,evidence=J.GoalDone(g)
        if done and evidence=="skipped" then skipped=skipped+1
        elseif done then finished=finished+1 end
        local caption=J.GoalText(g)
        local progress=not g.nativeText and J.Progress(g)
        -- Only remove the source quantity when a readable live counter replaces it.
        if progress and progress:match("%d+%s*/%s*%d+") then caption=caption:gsub(" x%d+$","") end
        local detail=J.ObjectiveDetail(g)
        if detail.source then details[#details+1]=caption.." — "..(detail.fullSource or detail.source) end
        if g.note then details[#details+1]=g.note end
        lines[#lines+1]=(done and (evidence=="skipped" and "Skipped: " or "Done: ") or "")..caption..(progress and "  "..progress or "")
    end
    return {goal=current,current=true,text=taskTitle.."\n"..table.concat(lines,"\n"),
        taskTitle=taskTitle,place=place,mixedStops=mixedStops,members=run,details=J.NoteLines(taskTitle,details),bundled=true,finished=finished,skipped=skipped,total=#run,
        summary=finished.." / "..#run.." finished"..(skipped>0 and (" · "..skipped.." skipped") or "")}
end
local function nearbyQuestWork(steps,index,current,bundle)
    if not index or not current or not current.quest or not current.map
        or type(current.x)~="number" or type(current.y)~="number" then return end
    local function phase(g)
        if g.t=="accept" or g.t=="turnin" then return g.t end
        if g.t=="complete" or g.t=="kill" or g.t=="collect" or g.t=="interact" then return "objective" end
    end
    local kind=phase(current)
    if not kind then return end
    local rows,seen,started={},{[current.quest]=true},false
    local displayed={}
    for _,member in ipairs(bundle and bundle.members or {}) do displayed[member]=true end
    for i=index,math.min(#steps,index+4) do
        local step=steps[i]
        if not step.superseded and ns.Rules.ForeverContent(step) and J.Applies(step.only) then
            for _,g in ipairs(step.goals or {}) do
                if g==current or (g.id and g.id==current.id) then started=true
                elseif started and ns.Rules.ForeverContent(g) and J.Applies(g.only) and not J.OptionalDeferred(g) and not J.GoalDone(g) then
                    if phase(g)~=kind or not g.quest or g.map~=current.map or type(g.x)~="number" or type(g.y)~="number"
                        or separateStops(g,current) or J.Blocked(g) then return rows end
                    if not displayed[g] and not seen[g.quest] then
                        seen[g.quest]=true
                        rows[#rows+1]=J.GoalText(g)..(g.npcName and (" · "..g.npcName) or "")
                        if #rows==6 then return rows end
                    end
                end
            end
        end
    end
    return rows
end
-- The alternatives list is advisory. It must never change the active goal,
-- write completion flags or redirect a manually selected route.
function J.NearbyWork(map,skip)
    local list={}
    if type(map)~="number" then return list end
    local current,x,y=ns.API.Position()
    local width,height=ns.WalkingNavigation.Scale(map)
    local lookup,seen={map=map},{}
    for _,quest in ipairs(ns.State.quests or {}) do
        local id=quest.id
        if type(id)=="number" and id~=skip and not seen[id] and ns.Rules.ForeverContent(quest) and J.OnQuest(id) and not J.QuestDone(id) then
            local point=ns.Navigation.QuestLocation(id,lookup)
            if point and point.map==map then
                seen[id]=true
                local ready=J.ReadyToTurnIn(id)==true
                local d=current==map and x and y and (((point.x-x)*(width or 1.5))^2+((point.y-y)*(height or 1))^2) or 0
                list[#list+1]={id=id,title=quest.title or ns.QuestSupplies.Name(id),ready=ready,point=point,distance=d}
            end
        end
    end
    table.sort(list,function(a,b)
        if a.ready~=b.ready then return a.ready end
        if a.distance~=b.distance then return a.distance<b.distance end
        return a.id<b.id
    end)
    return list
end

local function itinerary(view,steps)
    local previous={}
    for index=(view.index or (#steps+1))-1,1,-1 do
        local step=steps[index]
        local status=J.Status(view.route,index)
        if status and step and not step.superseded and J.Applies(step.only) and ns.Rules.ForeverContent(step) then
            for _,goal in ipairs(step.goals or {}) do
                if J.Applies(goal.only) and ns.Rules.ForeverContent(goal) and not J.OptionalDeferred(goal) then
                    local done,evidence=J.GoalDone(goal)
                    if status=="skipped" or evidence=="skipped" or done or status==true or status=="confirmed" then
                        table.insert(previous,1,{step=index,goal=goal,title=J.GoalText(goal),
                            skipped=status=="skipped" or evidence=="skipped",detail=goal.note or step.detail})
                        break
                    end
                end
            end
        end
        if #previous==2 then break end
    end
    view.previous=previous
    local map=ns.API.Position()
    local saved=ns.char.routeReturn
    if saved and saved.id~=view.route.id then
        local back=J.Get(saved.id)
        if back and (back.min or 1)<=ns.State.level and J.Applies(back.only) then view.resumeRoute=back end
    end
    if view.approach or view.blocked or not view.goal or #(view.upcoming or {})==0 then
        view.nearby=J.NearbyWork(map,view.goal and view.goal.quest)
    end
end

function J.View(compact)
    local route=J.Selected()
    local steps=J.Steps(route)
    local goal,step,index,detour=J.Action(route,steps)
    -- A read can see a confirmed turn-in before the debounced quest refresh
    -- has advanced the cursor. Reconcile the completed stop before drawing it.
    if step and not goal and not route.live and not route.instanceHold and ns.db.settings.autoAdvance
        and not ns.char.journeyPaused and J.StepDone(step) then
        local revision=J.advanceRevision
        J.Advance()
        if J.advanceRevision~=revision or ns.char.route~=route.id then
            route=J.Selected();steps=J.Steps(route)
            goal,step,index,detour=J.Action(route,steps)
        end
    end
    local view={route=route,goal=goal,step=step,index=index,total=#steps,paused=ns.char.journeyPaused,
        title=goal and (J.GoalText(goal)) or step and step.text or "Route complete",status="",hint="",nextTitle="",count=0,ordinal=0}
    view.context=(route.live and "Quest log" or route.planErrand and "Town errand" or (route.planHandoff or route.planContinuity) and "Journey handoff" or route.planSlug and "Dungeon preparation" or route.category=="Class" and "Class quest detour" or route.category=="Dungeon" and "Dungeon quest route" or ns.char.routeMode=="auto" and "Automatic leveling" or "Selected route").."  |  "..route.name
    if step then
        for _,g in ipairs(step.goals or {}) do if J.Applies(g.only) and not J.OptionalDeferred(g) then
            view.count=view.count+1;if goal and g.id==goal.id then view.ordinal=view.count end
        end end
        if view.count==0 and goal then view.count=1;view.ordinal=1 end
    end
    view.progress=index and ("Step "..index.." of "..#steps..(view.count>1 and (goal and "  |  Action "..view.ordinal.." of "..view.count or "  |  "..view.count.." actions complete") or "")) or "This route segment is finished"
    if not step and route.category=="Leveling" then
        local following=J.CampaignNext(route)
        if following then
            view.nextTitle=following.name
            if following.min>ns.State.level then
                view.waitingForLevel=following.min
                view.title="Reach level "..following.min
            elseif ns.char.routeMode=="manual" then view.manualNext=true end
        end
    end
    if goal then
        view.blocked=J.Blocked(goal);view.note=goal.t=="note" and (goal.text or goal.note or step and step.detail) or goal.note or step and step.detail
        if route.live then
            view.quest=step and step.text
            if goal.quest==2882 then
                if goal.t=="turnin" then
                    view.note="Use Cuergo's Key on the treasure chest at the flag in southern Tanaris."
                elseif goal.title and goal.title:find("Cuergo's Key",1,true) then
                    view.note="Click the Inconspicuous Landmark on the southern Tanaris coast. Loot the key from the treasure pirates, then open the chest."
                end
            end
        end
        if goal.npcName and (goal.t=="accept" or goal.t=="turnin") then
            view.contact=(goal.dungeon and (goal.t=="accept" and "Pickup: " or "Turn in to ") or "Speak with ")..goal.npcName
        end
        if goal.title and (goal.t=="kill" or goal.t=="collect" or goal.t=="interact") then view.quest="Quest: "..goal.title end
        view.amount=J.Progress(goal);view.manual=not J.AutomaticGoal(goal)
        local travel={fly="Flight",getfp="Flight path",hearth="Hearthstone",sethome="Set home",boat="Boat",zeppelin="Zeppelin",portal="Portal"}
        view.travel=travel[goal.t]
        if not view.travel and goal.t=="note" then
            local instruction=(goal.text or goal.note or ""):lower()
            if instruction:find("boat",1,true) then view.travel="Boat instructions"
            elseif instruction:find("zeppelin",1,true) then view.travel="Zeppelin instructions" end
        end
        if view.travel then
            view.contact=goal.npcName and ("Speak with "..goal.npcName) or nil
            view.travelInstructions=goal.note or step and step.detail or goal.text
            local travelHint=ns.Travel and ns.Travel.Hint(goal)
            if travelHint then view.travelInstructions=(view.travelInstructions and view.travelInstructions.."\n" or "")..travelHint end
            if goal.t=="note" then view.note=nil end
        end
        local serviceHint=ns.Services and ns.Services.Hint(goal)
        if serviceHint then
            if goal.t=="vendor" then view.contact=goal.npcName and ("Speak with "..goal.npcName) or nil end
            if view.travel then view.travelInstructions=serviceHint..(view.travelInstructions and "\n"..view.travelInstructions or "")
            else view.note=serviceHint..(view.note and "\n"..view.note or "") end
            view.service=true
        end
        if not view.blocked then
            view.point,view.connectionHint,view.finalPoint=ns.Navigation.Location(goal)
        end
        if goal.t=="vendor" and not view.contact and view.point and view.point.npcName then view.contact="Speak with "..view.point.npcName end
        if view.blocked then view.status="Needs attention";view.hint=view.blocked
        elseif view.manual then view.status=goal.t=="note" and "Read, then continue" or "Confirm after doing this";view.hint=goal.t=="note" and "Read the instructions, then choose Done, next." or "Complete this action in game, then choose Done, next."
        else view.status="Tracking automatically";view.hint=ns.db.settings.autoAdvance and "Do this in game. Journey advances when completion is detected." or "Completion updates from the game. Choose Next step when the group is finished." end
        if view.travel and not view.blocked then
            view.hint="Follow the route's travel instructions. Confirm only after reaching the destination."
        end
        local actionHint=ns.ActionEvidence and ns.ActionEvidence.Hint(goal)
        if actionHint and not view.blocked then view.status="Watching native actions";view.hint=actionHint end
        if goal.optional and goal.t=="accept" and not view.blocked then
            view.hint="Optional quest available here. Accept it, or click Skip beside the action to decline it."
            view.note=(view.note and view.note.."\n" or "")..view.hint
        end
        view.actionNote=view.note
        local visit=ns.char.zoneVisit
        if visit and visit.route==route.id and ns.char.routeMode=="auto" then
            view.note=(view.note and view.note.."\n" or "").."Finish the manageable accepted quests for this zone visit. Elite/group work is deferred; Redridge level-25+ work waits until later. Deferred quests remain unfinished."
        end
        local tripHint=ns.DungeonJourney and ns.DungeonJourney.TripHint and ns.DungeonJourney.TripHint(route)
        if tripHint then
            view.tripChecklist=tripHint
            view.note=(view.note and view.note.."\n" or "")..tripHint
        end
        view.prerequisite,view.prerequisiteStep,view.pickup=J.Prerequisite(goal)
    elseif step then
        view.manual=true;view.confirmStep=not J.StepDone(step)
        view.status=view.confirmStep and "Confirm after doing this" or "Ready to continue"
        view.hint=view.confirmStep and "Follow these instructions, then choose Done, next." or "This group is finished. Choose Next step to continue."
    else
        local nextRoute=route.category=="Leveling" and J.CampaignNext(route)
        if view.waitingForLevel then
            view.status="Waiting for XP"
            view.hint=ns.char.routeMode=="manual" and "Finish open quests or earn outdoor XP. Choose Next guide after it unlocks."
                or "Finish open quests or earn outdoor XP. Journey resumes when this guide unlocks."
        else
            view.status="Segment complete"
            view.hint=nextRoute and ("The next route is "..nextRoute.name..". It starts at level "..nextRoute.min..".") or "Choose automatic leveling to find the next route for your character."
        end
    end
    if view.waitingForLevel or goal and goal.t=="level" then
        local xp=ns.Experience
        if xp and xp.level==ns.State.level and type(xp.xp)=="number" and type(xp.maximum)=="number" and xp.maximum>0 then
            local target=goal and goal.level==xp.level and goal.frac and math.ceil(xp.maximum*goal.frac) or xp.maximum
            if target>xp.xp then
                view.amount=(target-xp.xp).." XP remaining"..(target==xp.maximum and " to level "..(xp.level+1) or "")
            end
        end
    end
    -- Preview only a bounded part of the current route. Never imply future completion.
    local passed=not goal
    for n=index or (#steps+1),math.min(#steps,(index or #steps)+5) do
        if (n==index or not J.Status(route,n)) and not steps[n].superseded and ns.Rules.ForeverContent(steps[n])
            and J.Applies(steps[n].only) then for _,g in ipairs(steps[n].goals or {}) do
            if n==index and goal and g.id==goal.id then passed=true
            elseif passed and ns.Rules.ForeverContent(g) and J.Applies(g.only) and not J.GoalDone(g) and not J.OptionalDeferred(g) then
                view.nextTitle=J.GoalText(g)
                local place=J.GoalPlace(g,steps[n])
                if place and place~=J.GoalPlace(goal,step) then view.nextTitle=view.nextTitle.." · "..place end
                break
            end
        end end
        if view.nextTitle~="" then break end
    end
    if route.instanceHold then
        view.title="Continue "..route.name;view.status="Dungeon in progress"
        view.hint="No unfinished in-instance quest is confirmed. Continue with your group. Journey resumes your route when you leave."
    elseif not step and route.live then
        local xp=ns.Experience
        view.title="No route tasks available";view.status="Waiting for quest work"
        view.hint="Open Leveling campaign for another zone, or accept a quest to follow it here."
        if ns.State.level<ns.Rules.Cap() and xp and xp.level==ns.State.level
            and type(xp.xp)=="number" and type(xp.maximum)=="number" and xp.maximum>xp.xp then
            view.amount=(xp.maximum-xp.xp).." XP to level "..(ns.State.level+1)
        end
    end
    if not step and route.category=="Leveling" and ns.State.level>=ns.Rules.Cap() then
        view.atCap=true;view.status="Active level cap reached";view.hint="The active planning limit is level "..ns.Rules.Cap()..". Your completed steps remain available in route review."
    end
    if (route.min or 1)>ns.Rules.Cap() then
        view.atCap=true;view.blocked="Above the active level-"..ns.Rules.Cap().." cap"
        view.status="Future campaign segment";view.hint="The 1-60 campaign is retained. Resume an eligible guide to continue within the current cap."
    end
    if goal and not view.paused and not view.blocked and ns.RouteContinuity then
        view.followup=ns.RouteContinuity.Followup(goal)
        view.supplySummary=ns.RouteContinuity.Supplies(goal)
    end
    if not compact then
        view.scheduledLater=J.ScheduledLater(route,index,goal)

        view.outsideCount=#J.QuestsOutsideRoute(route)
        local opportunity,pickup
        if not route.instanceHold and not (route.planSlug and ns.TripPlanning and route.planSlug==ns.TripPlanning.instanceSlug) then
            opportunity,pickup=J.ClassOpportunity()
        end
        if opportunity and opportunity.id~=route.id then
            view.classRoute=opportunity;view.classPickup=pickup
            view.classReminder="Class quest available: "..opportunity.name..". "..J.GoalText(pickup)
        end
        view.tripReminder=ns.TripPlanning and ns.TripPlanning.Reminder(route)
        view.serviceReminder=ns.Services and ns.Services.Reminder()
    end
    -- Travel is a presentation phase of the real action, never a confirmation
    -- of its quest. Zone changes reveal the next leg without writing progress.
    if goal and not view.blocked and (not view.travel or goal.t=="getfp" or goal.t=="sethome") then
        -- Use the very same contact and native quest fallback as the pin.
        local destination=view.finalPoint or type(goal.map)=="number" and {map=goal.map}
        local map=ns.API.Position()
        local localTransport=destination and map==destination.map and ns.Travel and ns.Travel.Transport(destination,map)
        if destination and map and (map~=destination.map or localTransport) then
            local directions=localTransport or ns.Travel and ns.Travel.Directions(destination,map)
            -- Some guide contacts name only a zone. Show a known boarding
            -- point or crossing, but never draw a made-up destination pin.
            if not view.point and not view.finalPoint and ns.Travel then
                if directions and directions.kind~="hearth" then
                    view.point=directions.point
                elseif not directions then
                    local leg,hint=ns.Travel.GroundConnection(destination,goal)
                    if leg and leg~=destination and leg.x and leg.y then view.point=leg;view.connectionHint=hint end
                end
            end
            local info=ns.API.Call("C_Map","GetMapInfo",destination.map)
            local name=type(info)=="table" and ns.Safe(info.name) or "Map #"..destination.map
            view.destination=destination;view.transport=directions
            view.approach=true;view.travel=directions and ({hearth="Hearthstone",fly="Flight",boat="Boat",zeppelin="Zeppelin",tram="Tram",airship="Airship",ferry="Ferry"})[directions.kind] or "Travel";view.manual=false
            local purpose=goal.t=="accept" and "Pickup" or goal.t=="turnin" and "Turn-in" or "Destination"
            view.approachCaption=directions and directions.title or view.point and view.point.label or purpose.." · "..name
            if directions and directions.kind=="fly" then view.approachCaption=directions.text end
            if view.point and view.point.stages then
                view.approachCaption=view.point.label..string.format(" · %.1f, %.1f",view.point.x*100,view.point.y*100)
                if view.point.farSide then view.approachCaption=view.approachCaption.." (far side)" end
            end
            view.travelInstructions=directions and directions.text or view.connectionHint or ("Quest destination: "..name..".")
            if directions and directions.itinerary~=directions.text then view.travelItinerary=directions.itinerary end
            if step and step.detail then view.travelInstructions=view.travelInstructions.."\nAt the destination: "..step.detail end
            view.connectionMissing=not directions and not (view.point and view.point.stages and #view.point.stages>0)
            if view.connectionMissing then
                view.status=view.point and view.point.approach and "Signed approach - crossing unverified" or "Destination only"
                -- Only the generated zone caption can be replaced by a visible
                -- destination. A named stop or signed approach carries extra information.
                if not view.point or view.point==destination and not view.point.label then
                    view.bearingZone=name
                end
                view.connectionAdvice="Open Journey for nearby work or choose another guide."
                view.hint="No verified connection to "..name..". "..view.connectionAdvice
                if not view.connectionHint then view.travelInstructions=view.hint end
            else
                view.status=directions and directions.title or "On the way"
                view.hint="Use the map for the destination and open directions if you need them."
            end
            local row={goal=goal,current=true,text=view.title,amount=view.amount}
            view.stepObjectives={row};view.objectives={row}
        end
    end
    if not view.paused and view.point and view.point.stages then
        view.crossings=view.point.stages
        view.approachCaption=view.approachCaption or view.connectionHint
        view.status="Crossing 1 of "..#view.crossings
    end
    if view.paused then view.status="Paused";view.hint="Resume Journey when you are ready. Your progress is saved.";view.point=nil end
    view.stepObjectives=view.approach and view.stepObjectives or {}
    local firstObjective=1
    for i,g in ipairs(step and step.goals or {}) do if goal and goal.id==g.id then firstObjective=math.max(1,i-2);break end end
    for i,g in ipairs(step and step.goals or {}) do
        if not view.approach and i>=firstObjective and #view.stepObjectives<20 and ns.Rules.ForeverContent(g) and J.Applies(g.only) and not J.OptionalDeferred(g) then
            local done,evidence=J.GoalDone(g)
            local caption=J.GoalText(g)
            if done and evidence~="skipped" and g.t=="accept" and J.OnQuest(g.quest) then caption="Accepted: "..(g.title or "Quest");evidence="native-accepted" end
            view.stepObjectives[#view.stepObjectives+1]={goal=g,current=goal and goal.id==g.id,done=done==true,evidence=done and evidence or nil,
                text=caption,amount=not done and J.Progress(g) or nil}
        end
    end
    view.objectives=view.approach and view.objectives or {}
    if step and not view.approach then
        local started=not goal
        for _,g in ipairs(step.goals or {}) do
            if goal and g.id==goal.id then started=true end
            if started and #view.objectives<5 and ns.Rules.ForeverContent(g) and J.Applies(g.only) and not J.OptionalDeferred(g) and not J.GoalDone(g) then
                view.objectives[#view.objectives+1]={goal=g,current=goal and g.id==goal.id,text=J.GoalText(g),amount=J.Progress(g)}
            end
        end
    end
    local bundle=not view.approach and J.TaskBundle(step,goal)
    view.stopPreview=nearbyQuestWork(steps,index,goal,bundle)
    if bundle then
        view.bundle=bundle;view.title=bundle.taskTitle
        view.stepObjectives={bundle};view.objectives={bundle}
        view.progress="Step "..index.." of "..#steps.."  |  "..bundle.summary
        view.amount=nil
        view.nextTitle="" -- A member of this task is never presented as a later task.
    end
    -- Preview the next few stops from the same filtered steps as the active
    -- guide. Never move its cursor or complete a goal while browsing.
    if (not compact or ns.db.settings.guideNext) and index and not view.paused and not view.atCap then
        view.upcoming={}
        local seen={}
        for _,member in ipairs(bundle and bundle.members or {}) do seen[member]=true end
        local past=not goal
        local limit=compact and 2 or 5
        for n=index,math.min(index+12,#steps) do
            local future=steps[n]
            if n>index then past=true end
            if not future.superseded and ns.Rules.ForeverContent(future) and J.Applies(future.only) and (n==index or not J.Status(route,n)) then
                for _,g in ipairs(future.goals or {}) do
                    if n==index and goal and (goal==g or goal.id and g.id==goal.id) then
                        past=true
                    elseif past and not seen[g] and ns.Rules.ForeverContent(g) and J.Applies(g.only)
                        and not J.OptionalDeferred(g) and not J.GoalDone(g) then
                        local title=J.GoalText(g)
                        local blocked=J.Blocked(g)
                        local p=not blocked and ns.Navigation.Destination(g)
                        if title then
                            seen[g]=true
                            view.upcoming[#view.upcoming+1]={title=title,place=J.GoalPlace(g,future),point=p,
                                reason=blocked,detail=g.note or future.detail,progress=J.Progress(g),step=n,goal=g}
                        end
                        if n>index or #view.upcoming>=limit then break end
                    end
                end
            end
            if #view.upcoming>=limit then break end
        end
    end
    if step and step.routeNextTitle and not view.approach then view.nextTitle=step.routeNextTitle end
    if step and step.circuitOrdinal then
        view.displayIndex=step.circuitOrdinal;view.displayTotal=step.circuitTotal
        view.progress=step.circuitPhase.." "..view.displayIndex.." of "..view.displayTotal
        if view.bundle then view.progress=view.progress.."  |  "..view.bundle.summary end
    end
    if detour and goal and not view.blocked and not view.paused then
        view.status="Nearby work - resume step "..detour.index
        view.hint=tostring(detour.reason).." - "..(view.hint~="" and view.hint or J.GoalText(goal))
        view.actionNote=view.hint
        view.recovery=detour
    end
    if not compact then itinerary(view,steps)
    elseif not view.paused and (view.connectionMissing or view.blocked) then
        view.nearby=J.NearbyWork(ns.API.Position(),goal and goal.quest)
    end
    return view
end
-- One click declines an unavailable pickup and its explicit route dependents.
-- Store goal skips, never quest-completion flags, and undo the batch as one action.
function J.Skip(view,wholeTask)
    view=view or J.View()
    if view.paused or not view.goal then return end
    if ns.DungeonJourney and ns.DungeonJourney.DeferAttack(view) then return end
    local g=view.goal;local route=view.route or J.Selected();local quests={}
    if g.quest and not J.OnQuest(g.quest) and not J.QuestDone(g.quest) then quests[g.quest]=true end
    if g.t=="collect" and g.item and not g.quest then
        for _,step in ipairs(route.steps or {}) do for _,goal in ipairs(step.goals or {}) do
            if goal.t=="accept" and goal.item==g.item and goal.quest and not J.OnQuest(goal.quest) and not J.QuestDone(goal.quest) then quests[goal.quest]=true end
        end end
    end
    local changed=true
    while changed do
        changed=false
        for _,step in ipairs(route.steps or {}) do for _,goal in ipairs(step.goals or {}) do
            if goal.quest and not quests[goal.quest] and not J.OnQuest(goal.quest) and not J.QuestDone(goal.quest) then
                for _,pre in pairs(goal.pre or {}) do if quests[pre] then quests[goal.quest]=true;changed=true;break end end
            end
        end end
    end
    J.Remember("skipBatch",g.id,J.GoalText(g))
    local record=ns.char.journeyUndo[#ns.char.journeyUndo];record.goals={}
    ns.char.goalProgress=ns.char.goalProgress or {}
    local function skip(goal)
        if goal.id and ns.char.goalProgress[goal.id]~="skipped" then
            record.goals[goal.id]=ns.char.goalProgress[goal.id] or false
            ns.char.goalProgress[goal.id]="skipped"
            if goal.sourceGoal and goal.sourceGoal~=goal.id and ns.char.goalProgress[goal.sourceGoal]~="skipped" then
                record.goals[goal.sourceGoal]=ns.char.goalProgress[goal.sourceGoal] or false
                ns.char.goalProgress[goal.sourceGoal]="skipped"
            end
        end
    end
    skip(g)
    local bundle=wholeTask~=false and (view.bundle or J.TaskBundle(view.step,g))
    if bundle then for _,member in ipairs(bundle.members or {}) do if not J.GoalDone(member) then skip(member) end end end
    for _,step in ipairs(route.steps or {}) do for _,goal in ipairs(step.goals or {}) do
        if quests[goal.quest] then skip(goal) end
    end end
    J.Advance();ns.Emit("STATE_CHANGED")
end
function J.SkipLabel(view)
    if view.goal and view.goal.quest==434 and ns.State.level<30 and not J.ReadyToTurnIn(434) then return "Later (30)" end
    return "Skip task"
end
function J.SkipControl(view)
    return view.goal and (not view.manual or view.blocked or view.approach) and true or false
end
function J.Act(view)
    view=view or J.View()
    if view.paused then J.Pause() elseif J.SkipControl(view) then J.Skip(view) else J.Confirm(view) end
end
function J.Confirm(view)
    view=view or J.View()
    if view.paused or view.blocked or view.atCap or view.waitingForLevel then return end
    if view.goal and not view.manual then ns.Message("This action uses live quest evidence. Complete it in game, or click Skip beside it.");return end
    if view.goal then J.MarkGoal(view.goal,"manual") elseif view.index then
        local done,reason=J.StepDone(view.step);J.Mark(view.index,done and (reason or "confirmed") or "manual")
    elseif view.manualNext then J.NextRoute()
    else J.Automatic() end
end
function J.Destination(view)
    view=view or J.View()
    if view.paused then return end
    local goal=view.pickup or view.goal
    if goal and J.GoalWaypoint(goal) then return true end
    if goal and goal.quest and QuestMapFrame_OpenToQuestDetails then QuestMapFrame_OpenToQuestDetails(goal.quest);return true end
    if goal then
        ns.Message("This action has no sourced waypoint. Follow its written instructions.")
    elseif view.step then
        J.Waypoint(view.step)
    end
end
