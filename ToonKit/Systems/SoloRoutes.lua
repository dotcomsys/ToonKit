local addonName, ns = ...
local J=ns.Journey
local S={};ns.SoloRoutes=S
local addCampingGoals
local professionRank
function S.Routes()
    local faction,race=ns.State.faction,ns.State.raceToken or ns.State.race
    local key=tostring(faction)..":"..tostring(race)
    if S.routeKey==key then return S.routes end
    local rows={}
    local function token(v) return tostring(v or ""):lower():gsub("[^%w]","") end
    for _,factory in ipairs(ns.Data.soloRouteFactories or {}) do
        local matches=not factory.races
        for _,allowed in ipairs(factory.races or {}) do if token(allowed)==token(race) then matches=true;break end end
        if (not factory.faction or factory.faction==faction) and matches then
            local route=factory.build()
            addCampingGoals(route)
            rows[#rows+1]=route
        end
    end
    S.routeKey,S.routes=key,rows
    return rows
end
local function read(name,...)
    local fn=_G[name]
    if type(fn)=="function" then return ns.Safe(fn(...)) end
end
local function number(value)
    value=ns.Safe(value)
    if type(value)=="number" and value==value and value>=0 and value<math.huge then return value end
end
function S.Level()
    local level=number(ns.State.level);if not level then return end
    local xp=ns.Experience
    if xp and xp.level==level and number(xp.xp) and number(xp.maximum) and xp.maximum>0 then return level+xp.xp/xp.maximum,true end
    local current,maximum=number(read("UnitXP","player")),number(read("UnitXPMax","player"))
    if current and maximum and maximum>0 and current<=maximum then return level+current/maximum,true end
    -- A whole level proves whole-level gates, but cannot prove a fractional one.
    return level,false
end
local function compare(a,op,b)
    if a==nil or b==nil then return end
    if op=="<" then return a<b elseif op==">=" then return a>=b elseif op=="<=" then return a<=b elseif op==">" then return a>b end
end
function S.Condition(c)
    local result
    if c.k=="onquest" then
        result=false
        for _,id in ipairs(c.q or {}) do if J.OnQuest(id) then result=true;break end end
    elseif c.k=="turnedin" then result=J.QuestDone(c.q)
    elseif c.k=="complete" then result=J.ReadyToTurnIn(c.q)
    elseif c.k=="has" then result=(ns.State.owned[c.item] or 0)>=(c.n or 1)
    elseif c.k=="money" then result=compare(number(read("GetMoney")),c.op,c.n)
    elseif c.k=="level" then
        local level,reliable=S.Level();local target=c.n+(c.frac or 0)
        -- Native XP unavailable at this level: leave the gate unresolved.
        if level==c.n and (c.frac or 0)>0 and not reliable then return nil end
        result=compare(level,c.op,target)
    elseif c.k=="zone" or c.k=="bound" or c.k=="subzone" then
        local expected=ns.Safe(ns.API.Call("C_Map","GetAreaInfo",c.area))
        local actual=read(c.k=="bound" and "GetBindLocation" or c.k=="subzone" and "GetSubZoneText" or "GetRealZoneText")
        if type(expected)=="string" and type(actual)=="string" then result=expected==actual end
    elseif c.k=="group" or c.k=="dungeon" then
        local key=c.k..":"..tostring(c.q or c.map)
        if c.k=="dungeon" and J.Speedrunning() then result=false
        else
            result=(ns.char.sourceRouteChoices or {})[key]
            if result==nil and c.k=="group" and type(c.q)=="number" and (J.OnQuest(c.q) or J.QuestDone(c.q)) then
                result=true
            end
        end
    elseif c.k=="knows" then
        local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
        if bank then result=ns.Safe(ns.API.Call("C_SpellBook","IsSpellKnown",c.spell,bank)) end
        local player=read("IsPlayerSpell",c.spell)
        if player==true then result=true end
        if type(result)~="boolean" then result=nil end
    elseif c.k=="skill" then
        local info=c.skillLine and ns.Safe(ns.API.Call("C_SkillInfo","GetSkillLineInfoByID",c.skillLine))
        local rank=type(info)=="table" and ns.Safe(info.rank)
        if c.skillLine and type(rank)~="number" then
            rank=professionRank(c.skillLine)
        end
        if type(rank)=="number" and rank>=0 then result=rank>=c.n end
    elseif c.k=="rep" then
        local info=ns.Safe(ns.API.Call("C_Reputation","GetFactionDataByID",c.faction))
        local standing=type(info)=="table" and ns.Safe(info.reaction)
        if type(standing)=="number" and type(c.standing)=="number" then result=standing>=c.standing end
    elseif c.k=="taxi" then
        result=ns.Travel and ns.Travel.Known(c.node)
    elseif c.k=="done" then
        if c.sourceRoute and c.sourceStep then
            local status=(ns.char.routes[c.sourceRoute] or {})[c.sourceStep]
            result=status==true or status=="confirmed" or status=="manual"
        end
    elseif c.k=="available" then
        if J.OnQuest(c.q) or J.QuestDone(c.q) then result=false
        elseif (c.minLevel or 1)>ns.State.level then result=false
        else
            result=true
            for _,id in ipairs(c.closedBy or {}) do if J.OnQuest(id) or J.QuestDone(id) then result=false;break end end
            for _,id in ipairs(c.pre or {}) do if not J.QuestDone(id) then result=false;break end end
            if result and ns.QuestSupplies then result=ns.QuestSupplies.Eligible(c.q,ns.State.level) end
        end
    end
    if result~=nil and c.neg then result=not result end
    return result
end
function S.Conditions(conditions)
    local unknown=false
    for _,c in ipairs(conditions or {}) do
        local result=S.Condition(c)
        if result==false then return false end
        if result==nil then unknown=true end
    end
    if unknown then return nil end
    return true
end
function S.ResetChoices()
    ns.char.sourceRouteChoiceArchives=ns.char.sourceRouteChoiceArchives or {}
    local archive={choices=ns.Copy(ns.char.sourceRouteChoices),steps={}}
    for _,route in ipairs(J.Routes()) do
        local saved=ns.char.routes[route.id]
        for index,status in pairs(saved or {}) do if status=="source condition absent" then
            archive.steps[route.id]=archive.steps[route.id] or {};archive.steps[route.id][index]=status;saved[index]=nil
            local entry=(ns.char.routeEntries or {})[route.id]
            if entry then entry.index=math.min(entry.index,index) end
        end end
    end
    local history=ns.char.sourceRouteChoiceArchives;history[#history+1]=archive
    if #history>5 then table.remove(history,1) end
    ns.char.sourceRouteChoices={};ns.Emit("STATE_CHANGED")
end
local professionRanks,professionRevision,professionCharacter={},nil,nil
professionRank=function(id)
    local revision=ns.State.skillRevision
    if professionRevision~=revision or professionCharacter~=ns.char then
        professionRanks,professionRevision,professionCharacter={},revision,ns.char
    end
    if professionRanks[id]==nil then
        local skill=ns.Safe(ns.API.Call("C_SkillInfo","GetSkillLineInfoByID",id))
        local rank=type(skill)=="table" and ns.Safe(skill.rank)
        if type(GetProfessions)=="function" and type(GetProfessionInfo)=="function" then
            local first,second,_,fishing,cooking,firstAid=GetProfessions()
            local learnedRank
            for _,index in pairs({first,second,fishing,cooking,firstAid}) do
                index=ns.Safe(index)
                if type(index)=="number" then
                    local _,_,value,_,_,_,line=GetProfessionInfo(index)
                    if ns.Safe(line)==id then learnedRank=ns.Safe(value);break end
                end
            end
            if type(learnedRank)=="number" then rank=learnedRank
            elseif type(rank)~="number" then rank=nil end
        end
        professionRanks[id]=type(rank)=="number" and rank>0 and rank or false
    end
    return professionRanks[id] or nil
end
ns.On("SPELLS_CHANGED",function() professionRanks={} end)

local campingSkillLines={
    Alchemy=171,Blacksmithing=164,Cooking=185,Enchanting=333,Engineering=202,
    ["First Aid"]=129,Fishing=356,Herbalism=182,Leatherworking=165,Mining=186,Skinning=393,Tailoring=197,
}
local function campingProfession(goal)
    local name=goal.title and goal.title:match("^Camping 101:%s*(.+)$")
    if name then
        return goal.profLine or campingSkillLines[name]
    elseif goal.t=="train" and goal.skillLine and goal.note and goal.note:find("Camping 101",1,true) then
        return goal.skillLine
    end
end
local function requiresUnlearnedCampingProfession(goal)
    local line=campingProfession(goal)
    return line~=nil and not professionRank(line)
end

local function campingDeferred(goal)
    if not campingProfession(goal) then return false end
    if requiresUnlearnedCampingProfession(goal) then return true end
    return S.Conditions(goal.soloWhen)~=true
end

function S.CampingStepDeferred(step)
    if not (step.soloSpeedrun or step.sourceRouteConditions) then return false end
    local hasCamping=false
    for _,goal in ipairs(step.goals or {}) do
        if ns.Rules.ForeverContent(goal) and J.Applies(goal.only) then
            if not campingDeferred(goal) then return false end
            hasCamping=true
        end
    end
    return hasCamping
end

addCampingGoals=function(route)
    if not route.races then return end
    local sourceID=route.id:gsub("^solo:","polestar:")
    for _,source in ipairs(ns.Data.polestarRoutes or {}) do
        if source.id==sourceID then
            local steps,existing={},{}
            for _,step in ipairs(route.steps) do
                steps[step.id]=step
                for _,g in ipairs(step.goals or {}) do if g.id then existing[g.id]=true end end
            end
            for _,step in ipairs(source.steps) do
                local target=steps[step.id:gsub("^polestar:","solo:")]
                if target then
                    for _,goal in ipairs(step.goals or {}) do
                        if goal.quest and campingProfession(goal) then
                            local id=goal.id:gsub(":polestar:",":solo:",1)
                            if not existing[id] then
                                local copy=ns.Copy(goal)
                                copy.id=id;copy.soloSpeedrun=true;copy.restoredCampingGoal=true;copy.optional=true
                                target.goals[#target.goals+1]=copy
                                target.superseded=nil
                                existing[id]=true
                            end
                        end
                    end
                end
            end
            return
        end
    end
end

function S.CampingPickup(route,restore)
    local saved=ns.char.routes[route.id]
    if not saved or not route.source or not route.source:match("^Polestar") then return end
    local entry=(ns.char.routeEntries or {})[route.id]
    for index,step in ipairs(route.steps or {}) do
        local status=saved[index]
        if status and status~="skipped" and J.Applies(step.only) then
            for _,goal in ipairs(step.goals or {}) do
                if (status=="optional omitted" or status=="source condition absent"
                    or goal.restoredCampingGoal and (status=="confirmed" or status=="rebatched"))
                    and goal.t=="accept" and goal.quest and campingProfession(goal)
                    and J.Applies(goal.only) and not J.OptionalDeferred(goal)
                    and not J.GoalDone(goal) and not J.Blocked(goal) then
                    if not restore then return goal end
                    saved[index]=nil
                    if entry and entry.index>index then entry.index=index end
                    break
                end
            end
        end
    end
end

local optional=J.OptionalDeferred
function J.OptionalDeferred(g)
    if g.soloSpeedrun or g.sourceRouteConditions then
        if campingDeferred(g) then return true end
        local applies=S.Conditions(g.soloWhen)
        if applies~=true then return applies==false end
    end
    return optional(g)
end
local stepDone=J.StepDone
function J.StepDone(step)
    if not ns.Rules.ForeverContent(step) then return stepDone(step) end
    if S.CampingStepDeferred(step) then return true,"optional omitted" end
    if (step.soloSpeedrun or step.sourceRouteConditions) and not step.superseded then
        local applies=S.Conditions(step.soloWhen)
        if applies==false then return true,"source condition absent" end
        if applies==nil then return false end
    end
    return stepDone(step)
end
local blocked=J.Blocked
function J.Blocked(g)
    if not ns.Rules.ForeverContent(g) then return blocked(g) end
    if (g.soloSpeedrun or g.sourceRouteConditions) then
        if requiresUnlearnedCampingProfession(g) then return "This Camping 101 branch requires a learned profession." end
        if S.Conditions(g.soloWhen)==nil then
            for _,condition in ipairs(g.soloWhen or {}) do
                if condition.k=="group" or condition.k=="dungeon" then
                    local key=condition.k..":"..tostring(condition.q or condition.map)
                    if (ns.char.sourceRouteChoices or {})[key]==nil and S.Condition(condition)==nil then
                        return "Open Details to choose whether to include this optional branch."
                    end
                end
            end
            return "Waiting for native route-condition data. Check the written instructions before continuing."
        end
        if g.t=="level" and g.level==ns.Rules.Cap() and (g.frac or 0)>0 then return "This XP checkpoint is beyond the active level cap. Change the content range in Advanced settings to continue on a launch realm." end
        if g.t=="accept" then
            local m=ns.Data.questSupport.meta[g.quest]
            if m then
                if m.parent and not J.OnQuest(m.parent) then return "The parent quest must still be in your quest log." end
                for _,id in ipairs(m.excl or {}) do if J.OnQuest(id) or J.QuestDone(id) then return "An alternative quest branch is already selected. Leave this pickup for later." end end
            end
        end
    end
    return blocked(g)
end
local done=J.GoalDone
function J.GoalDone(g)
    if not ns.Rules.ForeverContent(g) then return done(g) end
    if (g.soloSpeedrun or g.sourceRouteConditions) and S.Conditions(g.soloWhen)==nil
        and J.Applies(g.only) and (ns.char.goalProgress or {})[g.id]~="skipped" then
        return false,"Waiting for native route-condition data"
    end
    if (g.soloSpeedrun or g.sourceRouteConditions) and g.t=="level" and (g.frac or 0)>0 then
        if not J.Applies(g.only) then return true,"not applicable" end
        if (ns.char.goalProgress or {})[g.id]=="skipped" then return true,"skipped" end
        if ns.State.level>g.level then return true,"native-xp" end
        if ns.State.level<g.level then return false end
        local xp,maximum=number(read("UnitXP","player")),number(read("UnitXPMax","player"))
        return xp~=nil and maximum~=nil and maximum>0 and xp/maximum>=g.frac or false,"native-xp"
    end
    return done(g)
end
local goalText=J.GoalText
function J.GoalText(g)
    if (g.soloSpeedrun or g.sourceRouteConditions) and g.t=="level" and (g.frac or 0)>0 then
        return "Reach level "..g.level.." + "..math.floor(g.frac*100+.5).."% XP"
    end
    return goalText(g)
end
