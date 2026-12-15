local addonName, ns = ...
local J=ns.Journey
local action=J.Action
-- Recover only the current unfinished quest. This does not advance a cursor,
-- resurrect an explicit skip, or reorder unrelated route stops.
function J.RecoverTurnIn(goal,step,index)
    if not goal or goal.t~="turnin" or not goal.quest or not J.OnQuest(goal.quest)
        or J.QuestDone(goal.quest) or J.ReadyToTurnIn(goal.quest) then return end
    local native=ns.Safe(ns.API.Call("C_QuestLog","GetQuestObjectives",goal.quest))
    if type(native)~="table" then return end
    local route=J.Selected();local found,seen={},{};local preserveSkip=false
    local generic
    for _,record in ipairs(J.QuestIndex(route)[goal.quest] or {}) do
        local source=record.goal
        if not J.OptionalDeferred(source)
            and (source.t=="kill" or source.t=="collect" or source.t=="complete" or source.t=="interact") then
            local done,reason=J.GoalDone(source)
            if J.Status(route,record.step)=="skipped" or reason=="skipped" then
                preserveSkip=true
            elseif not done and not J.Blocked(source) then
                local key=source.oi or source.item and ("item:"..source.item) or source.id
                if source.t=="complete" and not source.oi and not source.item and not (source.map and source.x and source.y) then
                    generic=generic or source
                elseif key and not seen[key] then
                    seen[key]=true;found[#found+1]=source
                end
            end
        end
    end
    if #found==0 and not preserveSkip then
        for oi,objective in ipairs(native) do if J.ObjectiveUnfinished(objective) then
            local nativeGoal={id="recovery:"..goal.quest..":"..oi,t="complete",quest=goal.quest,oi=oi,nativeText=true,title=ns.Safe(objective.text,"Finish this quest objective")}
            if not J.GoalDone(nativeGoal) then found[#found+1]=nativeGoal end
        end end
        if #found==0 and generic then found[1]=generic end
    end
    if #found==0 then return end
    local recovery=ns.Copy(step or {});recovery.text="Finish "..(goal.title or "the quest").." before returning";recovery.goals={}
    for _,source in ipairs(found) do
        local copy=ns.Copy(source);copy.note=(copy.note and copy.note.."\n" or "").."Unfinished quest: complete this before the turn-in."
        recovery.goals[#recovery.goals+1]=copy
    end
    local current=recovery.goals[1];local focus=J.focusGoal
    if focus and focus.route==ns.char.route and focus.index==index then
        for _,candidate in ipairs(recovery.goals) do if candidate.id and candidate.id==focus.id then current=candidate end end
    end
    return current,recovery,index
end
-- Temporary diversion inside an automatic leveling route only. Retain the
-- real step index for skips and never persist completion of the blocked step.
local function localWork(goal,index,route,steps)
    if not goal or not index or ns.char.customWaypoint or J.focusGoal or ns.char.routeMode~="auto" or ns.char.journeyPaused or ns.char.routeReturn
        or goal.dungeon or goal.requiresDungeon or goal.optional or (goal.t~="accept" and goal.t~="level" and not goal.quest) then return end
    local short=goal.t=="level" and type(goal.level)=="number" and goal.level>ns.State.level
    if not short and not J.Blocked(goal) then return end
    route=route or J.Get(ns.char.route)
    if not route or route.id~=ns.char.route or route.category~="Leveling" or route.instanceHold then return end
    local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    if not map then return end
    steps=steps or J.Steps(route)
    local candidates={}
    for i=index+1,math.min(index+24,#steps) do
        local step=steps[i]
        if not step.superseded and not J.Status(route,i) and ns.Rules.ForeverContent(step) and J.Applies(step.only)
            and not (ns.SoloRoutes and ns.SoloRoutes.CampingStepDeferred(step)) then
            for _,g in ipairs(step.goals or {}) do
                if g.quest and g.map==map and g.x and g.y and not g.optional and not g.dungeon and not g.requiresDungeon and not J.OptionalDeferred(g)
                    and (g.t=="accept" or J.OnQuest(g.quest) and (g.t=="turnin" or g.oi))
                    and J.Applies(g.only) and ns.Rules.ForeverContent(g) and not J.Blocked(g) and not J.GoalDone(g) then
                    local active=J.OnQuest(g.quest)
                    local priority
                    if active and g.t=="turnin" and J.ReadyToTurnIn(g.quest) then priority=0
                    elseif active and g.oi and (g.t=="complete" or g.t=="kill" or g.t=="collect" or g.t=="interact") then priority=1
                    elseif not active and g.t=="accept" and not g.item and not J.QuestDone(g.quest) then
                        local meta=ns.Forever.Quest(g.quest)
                        if meta and not meta.classic and not ns.Forever.PickupRestriction(g.quest) then priority=2 end
                    end
                    if priority then candidates[#candidates+1]={goal=g,step=step,index=i,priority=priority} end
                end
            end
        end
    end
    if #candidates==0 then return end
    local _,x,y=ns.API.Position()
    if not x or not y then return end
    local here={map=map,x=x,y=y}
    local back=goal.map==map and goal.x and goal.y and goal or here
    local w,h=ns.WalkingNavigation.Scale(map)
    if not w or not h then return end
    local out,home=ns.WalkingNavigation.DetourCosts(here,back,candidates)
    local function yards(p,q) return math.sqrt(((p.x-q.x)*w)^2+((p.y-q.y)*h)^2) end
    local best,score
    for i,c in ipairs(candidates) do
        local a,b=out and out[i],home and home[i]
        if (not out or out[i]~=false) and (not home or home[i]~=false) then
            -- Straight-line distances break ties when terrain is unavailable.
            local penalty=type(a)=="number" and type(b)=="number" and 0 or 100000
            local cost=penalty+(a or yards(here,c.goal))+(b or yards(back,c.goal))+c.priority*120
            if not score or cost<score then best,score=c,cost end
        end
    end
    if best then return best.goal,best.step,best.index end
end
function J.Action(route,steps)
    local focus=J.focusGoal
    local goal,step,index=action(route,steps)
    local alternate,group,cursor=localWork(goal,index,route,steps)
    if alternate then
        if ns.ActionEvidence then ns.ActionEvidence.Watch(alternate) end
        return alternate,group,cursor,{index=index,goal=goal,reason=J.Blocked(goal) or ("Reach level "..tostring(goal.level))}
    end
    local retained=J.focusGoal
    if focus and focus.route==ns.char.route and focus.index==index then J.focusGoal=focus end
    local recovered,recovery,position=J.RecoverTurnIn(goal,step,index)
    if recovered then
        if ns.ActionEvidence then ns.ActionEvidence.Watch(recovered) end
        return recovered,recovery,position
    end
    J.focusGoal=retained
    return goal,step,index
end
