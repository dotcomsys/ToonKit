local addonName, ns = ...
local Q={advice={},dirty=true};ns.QuestSupplies=Q
local data=ns.Data.questSupport or {quests={},meta={}}
local producers,recipients={},{}
local sourceCounts,sourceRequirements={},{}
for _,route in ipairs(ns.Data.originalRoutes) do for _,step in ipairs(route.steps or {}) do for _,goal in ipairs(step.goals or {}) do
    if goal.t=="collect" and goal.quest and goal.item then
        sourceRequirements[goal.quest]=sourceRequirements[goal.quest] or {};sourceRequirements[goal.quest][goal.item]=true
    end
    if goal.t=="collect" and goal.quest and goal.item and type(goal.count)=="number" and goal.count>0 then
        local key=goal.quest..":"..goal.item
        if sourceCounts[key]==nil then sourceCounts[key]=goal.count elseif sourceCounts[key]~=goal.count then sourceCounts[key]=false end
    end
end end end
for id,q in pairs(data.quests) do
    for _,item in ipairs(q.rewards or {}) do producers[item]=producers[item] or {};producers[item][#producers[item]+1]=id end
    local added={}
    for _,items in ipairs({q.items or {},q.preparation or {},q.provided or {}}) do
        for item in pairs(items) do
            if not added[item] then
                recipients[item]=recipients[item] or {}
                recipients[item][#recipients[item]+1]=id
                added[item]=true
            end
        end
    end
end
for quest,items in pairs(sourceRequirements) do for item in pairs(items) do
    recipients[item]=recipients[item] or {};local found=false
    for _,id in ipairs(recipients[item]) do if id==quest then found=true;break end end
    if not found then recipients[item][#recipients[item]+1]=quest end
end end
function Q.Name(id) local m=data.meta[id];local q=data.quests[id];return m and m.name or q and q.name or "Quest #"..id end
local function done(id) return ns.Journey and ns.Journey.QuestDone(id) or not ns.Journey and (ns.char.turnedIn[id] or ns.API.QuestDone(id)) end
local bitAllowed=ns.Rules.MaskAllows
function Q.Eligible(id,levelCeiling)
    if not ns.Forever.Quest(id) or not ns.Journey then return false end
    if ns.Forever.PickupRestriction(id,levelCeiling or ns.State.level+4) then return false end
    local missing=ns.Journey.MissingPrerequisites({quest=id})
    return not missing[1]
end
local function localSource(id,map)
    for _,area in ipairs(data.meta[id] and data.meta[id].maps or {}) do if area==map then return true end end
    for item in pairs(data.quests[id] and data.quests[id].items or {}) do
        for _,producer in ipairs(producers[item] or {}) do for _,area in ipairs(data.meta[producer] and data.meta[producer].maps or {}) do if area==map then return true end end end
    end
    return false
end
function Q.Plan(id,scope)
    local out,seen={},{}
    local function visit(quest,via,depth)
        if depth>4 or seen[quest] then return end;seen[quest]=true
        local requirements={}
        for item,count in pairs(data.quests[quest] and data.quests[quest].items or {}) do requirements[item]=count end
        for item in pairs(sourceRequirements[quest] or {}) do if requirements[item]==nil then requirements[item]=0 end end
        for item,count in pairs(requirements) do
            local required=count>0 and count or sourceCounts[quest..":"..item]
            if ns.Journey.ItemObjective and ns.Journey.OnQuest(quest) and not (data.costItems and data.costItems[quest] and data.costItems[quest][item]) then
                local objective=ns.Journey.ItemObjective({t="collect",quest=quest,item=item})
                required=objective and ns.Safe(objective.numRequired) or nil
            end
            out[#out+1]={id=item,count=required or nil,quest=id,via=quest~=id and quest or nil,scope=scope,have=ns.State.owned[item] or 0}
            -- A single required reward can trace one source quest. Missing reward
            -- quantities cannot establish how many repeats a larger order needs.
            if count==1 and (ns.State.owned[item] or 0)<1 and #(producers[item] or {})==1 then
                local producer=producers[item][1]
                if data.quests[producer].repeatable or not done(producer) then visit(producer,item,depth+1) end
            end
        end
        local _,record=ns.Forever.Quest(quest)
        if record then
            for item,instructions in pairs(record.preparation or {}) do
                out[#out+1]={id=item,count=1,quest=id,scope=scope,have=ns.State.owned[item] or 0,instructions=instructions}
            end
            for item,instructions in pairs(record.provided or {}) do
                out[#out+1]={id=item,count=1,quest=id,scope=scope,have=ns.State.owned[item] or 0,provided=true,instructions=instructions}
            end
        end
    end
    visit(id,nil,0)
    table.sort(out,function(a,b) if (a.via or 0)~=(b.via or 0) then return (a.via or 0)<(b.via or 0) end;return a.id<b.id end)
    return out
end
-- Pins are quest IDs. Keep their requirements even with advice hidden.
local protected
function Q.Protected(item)
    if not ns.char or not item then return false end
    if not protected then
        local keep,seen={},{}
        local function include(id)
            if not id or seen[id] then return end
            seen[id]=true
            for _,row in ipairs(Q.Plan(id,"Protected supply")) do keep[row.id]=true end
        end
        for _,quest in ipairs(ns.State.quests or {}) do include(quest.id) end
        for id,enabled in pairs(ns.char.questKeep or {}) do if enabled then include(id) end end
        protected=keep
    end
    return protected[item]==true
end
function Q.Refresh()
    if not ns.char then return end
    Q.advice={};Q.dirty=false
    if not ns.db.settings.questKeepAdvice then return end
    local roots={}
    for _,q in ipairs(ns.State.quests) do roots[q.id]="Quest log" end
    for id in pairs(ns.char.questKeep or {}) do roots[id]="Your quest plan" end
    local route=ns.Journey.Selected() or {};local _,_,index=ns.Journey.Action()
    for i=index or 1,math.min(#(route.steps or {}),(index or 1)+20) do
        for _,g in ipairs(route.steps[i].goals or {}) do if g.quest and ns.Journey.Applies(g.only) then roots[g.quest]=roots[g.quest] or "Upcoming guide" end end
    end
    local candidates={};local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    for _,item in ipairs(ns.State.bags) do if item.id then
        for _,id in ipairs(recipients[item.id] or {}) do candidates[id]=true
            for _,reward in ipairs(data.quests[id] and data.quests[id].rewards or {}) do for _,consumer in ipairs(recipients[reward] or {}) do candidates[consumer]=true end end
        end
    end end
    for id in pairs(candidates) do local m=data.meta[id]
        if not roots[id] and not (data.quests[id] and data.quests[id].repeatable) and m and (m.level or 0)>=ns.State.level-5 and Q.Eligible(id) and localSource(id,map) then roots[id]="Nearby future quest" end
    end
    local ordered={};for id,scope in pairs(roots) do ordered[#ordered+1]={id=id,scope=scope} end;table.sort(ordered,function(a,b) return a.id<b.id end)
    for _,root in ipairs(ordered) do if not done(root.id) or root.scope=="Quest log" and data.quests[root.id] and data.quests[root.id].repeatable then
        for _,r in ipairs(Q.Plan(root.id,root.scope)) do
            Q.advice[r.id]=Q.advice[r.id] or {};local list=Q.advice[r.id]
            if #list<6 then list[#list+1]=r end
        end
    end end
end
function Q.ForItem(id) if Q.dirty then Q.Refresh() end;return Q.advice[id] or {} end
function Q.Lines(id)
    local attunement=ns.InventoryRules.AttunementReason(id)
    if attunement then return {attunement} end
    local lines=ns.TripPlanning and ns.TripPlanning.KeepLines(id) or {}
    for _,r in ipairs(Q.ForItem(id)) do
        lines[#lines+1]=(r.provided and "Provided for" or r.count and ("Keep "..r.count.." for") or "Quest supply for")            .." "..Q.Name(r.quest)..(r.via and " via "..Q.Name(r.via) or "").." ("..r.scope..")"        if r.instructions then lines[#lines+1]=r.instructions end
    end
    if #lines==0 then
        for _,quest in ipairs(recipients[id] or {}) do
            local m=data.meta[quest]
            if m and bitAllowed(m.classes or 0,ns.State.classID) and ns.Rules.QuestRaceAllowed(m.races) then
                local required=sourceCounts[quest..":"..id]
                lines[#lines+1]="Quest use: "..Q.Name(quest)..(required and " - "..required.." required" or "")..(done(quest) and " (completed)" or " (reference; not currently planned)")
                if #lines>=4 then break end
            end
        end
    end
    if #lines>0 then lines[#lines+1]="Source-listed quest requirements. No items are sold, locked or moved automatically." end
    return lines
end
function Q.AppendTooltip(tooltip,id)
    id=ns.Safe(id)
    if not ns.char or type(id)~="number" or tooltip.tkQuestItem==id then return end
    tooltip.tkQuestItem=id
    local expanded=ns.TooltipDetails()
    local keep=ns.InventoryRules.AttunementReason(id,not expanded)
    if not keep and ns.TripPlanning then
        keep=ns.TripPlanning.KeepLines(id,not expanded)[1]
    end
    local shown=0
    if keep then
        tooltip:AddLine(keep,1,.82,.42,true)
        shown=1
    end
    local seen={}
    for _,row in ipairs(Q.ForItem(id)) do
        if shown>=(expanded and 3 or 1) then break end
        if not seen[row.quest] and (expanded or row.scope=="Quest log" or row.scope=="Your quest plan") then
            local name=Q.Name(row.quest)
            if name:match("^Quest #") then name="your quest" end
            local prefix=expanded and row.count and ("Keep "..row.count.." for ") or "Keep for "
            local text=prefix..name
            if expanded and row.scope~="Quest log" then text=text.." ("..row.scope..")" end
            tooltip:AddLine(text,1,.82,.42,true)
            seen[row.quest]=true
            shown=shown+1
        end
    end
    if shown==0 then return end
    tooltip:Show()
end
-- Native item tooltips can be populated after OnEnter (including async item loads).
if TooltipDataProcessor and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,function(tooltip,data)
        if tooltip==GameTooltip then Q.AppendTooltip(tooltip,data and data.id) end
    end)
end
if GameTooltip and GameTooltip.HookScript then GameTooltip:HookScript("OnTooltipCleared",function(self) self.tkQuestItem=nil end) end
function Q.Pin(id,value)
    if not data.meta[id] and not data.quests[id] then return false end
    ns.char.questKeep=ns.char.questKeep or {};ns.char.questKeep[id]=value and true or nil;protected=nil;Q.dirty=true;ns.Emit("STATE_CHANGED");return true
end
ns.Listen("STATE_CHANGED",function(kind) if ns.Changed(kind,"inventory","quests","identity","journey","talents","reputation","location") then protected=nil;Q.dirty=true end end)
ns.Listen("SETTINGS_CHANGED",function() protected=nil;Q.dirty=true end)
