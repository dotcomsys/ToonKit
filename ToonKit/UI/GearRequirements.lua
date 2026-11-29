local addonName, ns = ...
local M,R,U=ns.Main,ns.GearRequirements,ns.UI
function M.OpenReagentUses(query)
    return M.OpenPage("Equipment",function()
        M.gearRequirementRecord={reagentLookup=true,query=query or ""}
    end)
end

local function trainerDetails(spell,profession)
    local rows=R.TrainerRanks(spell,profession)
    M.Line(R.TrainerLine(spell,profession,rows),"GameFontNormal")
    if rows.altConflict then
        M.Line("Earlier visits by other characters disagree. Recheck the trainer offer.","GameFontHighlightSmall")
    end
    local selected=M.Choose(rows,"requirementTrainer","Recorded trainers",function(row)
        return row.name.." · Skill "..row.rank
    end)
    if selected then
        local row=rows[selected]
        M.Line(row.name.." · Profession skill "..row.rank..(row.level>0 and " · Character level "..row.level or ""))
        M.Line("Observed on Forever build "..row.build..(row.yourVisit and " · This character's visit"
            or row.native and " · Another character's visit. Check your trainer access." or " · Efficient Games"),"GameFontHighlightSmall")
        if row.teachingSpell then
            local name=ns.Safe(ns.API.Call("C_Spell","GetSpellName",row.teachingSpell))
            M.Line("Learned through "..(name or "teaching spell #"..row.teachingSpell),"GameFontHighlightSmall")
        end
    end
    local items=R.TeachingItems(spell,profession)
    local reference,label=R.RecipeReference(spell,profession)
    if reference then
        if #rows>0 or #items>0 then M.Line(label,"GameFontHighlightSmall") end
        M.Line(reference.note.." · "..(reference.publisher or "Wowhead Forever"),"GameFontHighlightSmall")
        if reference.item then
            local item=ns.API.Item(reference.item)
            local record=M.gearRequirementRecord
            if record and record.reagentLookup then record.teachingItemID=reference.item end
            M.Line(item and (item.link or item.name) or "Recipe item #"..reference.item,"GameFontNormal")
        end
        if reference.quest then
            local quest=reference.quest
            local meta=ns.Data.questSupport and ns.Data.questSupport.meta[quest]
            if meta and meta.min then M.Line("Quest minimum level "..meta.min,"GameFontHighlightSmall") end
            if meta and meta.minRep then M.Line(R.Reputation(meta.minRep,true),"GameFontHighlightSmall") end
            if meta and meta.maxRep then M.Line(R.Reputation(meta.maxRep,false),"GameFontHighlightSmall") end
            if ns.Journey.OnQuest(quest) and type(QuestMapFrame_OpenToQuestDetails)=="function" then
                M.Action("Open recipe quest",function() QuestMapFrame_OpenToQuestDetails(quest) end,180)
            end
        end
    end
    if #rows>0 or #items>0 then
        for _,line in ipairs(R.AutomaticRanks(spell,profession)) do M.Line(line,"GameFontHighlightSmall") end
    end
    if #items>0 then
        M.Heading("Teaching items")
        local which=M.Choose(items,"requirementTeachingItem","Teaching items",function(row)
            return "Item #"..row.id.." · "..row.name.." "..row.rank
        end)
        local row=items[which]
        if row then
            local item=ns.API.Item(row.id)
            local record=M.gearRequirementRecord
            if record and record.reagentLookup then record.teachingItemID=row.id end
            M.Line(item and (item.link or item.name) or "Item #"..row.id,"GameFontNormal")
            M.Line(row.name.." "..row.rank.." to use this item · Your rank "..(row.current or "unavailable"))
            M.Line("Client build "..row.build.." · Acquisition and additional restrictions may vary.","GameFontHighlightSmall")
        end
    end
    for _,line in ipairs(R.RecipeSkillLines(spell,profession)) do M.Line(line,"GameFontHighlightSmall") end
end

local function reagentLookup(record)
    M.Heading("Reagent uses")
    local index=ns.Data.reagentRecipeIndex
    if not index then M.Line("Recipe data is unavailable.");return end
    local query=record.query
    local field=U.Edit(M.body,M.width-24,query,function(value)
        record.query=value:match("^%s*(.-)%s*$");record.itemID=nil
        M.requirementReagentIdentity=nil;M.requirementReagentProfessionIdentity=nil;M.requirementReagentRecipeIdentity=nil
        M.Render()
    end)
    field:SetPoint("TOPLEFT",8,M.y)
    U.Placeholder(field,"Search your bags, or enter an item ID or item link")
    M.y=M.y-40

    local id=tonumber(query:match("^%d+$") or query:match("|Hitem:(%d+)") or query:match("^item:(%d+)"))
    if id and (id<=0 or id>2147483647) then id=nil end
    if not id then
        local items,seen={},{}
        for _,item in ipairs(ns.State.bags) do
            local info=item.info
            if item.id and not seen[item.id] and (index.items[item.id] or info and (info.reagent or info.classID==7)) then
                local name=info and info.name or "Item #"..item.id
                if name:lower():find(query:lower(),1,true) then
                    items[#items+1]={id=item.id,name=name};seen[item.id]=true
                end
            end
        end
        table.sort(items,function(a,b) if a.name==b.name then return a.id<b.id end;return a.name<b.name end)
        M.Line("Carried reagents · "..(ns.State.name or "Active character"),"GameFontNormal")
        local selected=M.Choose(items,"requirementReagent","Reagents in your bags",function(row) return row.name end)
        if not selected then M.Line("No carried reagents match. Enter an item ID or link to look up other reagents.");return end
        id=items[selected].id
    end

    record.itemID=id
    local info=ns.API.Item(id)
    M.Line(info and (info.link or info.name) or "Item #"..id,"GameFontNormal")
    local uses,hidden=R.ReagentUses(id,record.includeReferences)
    if hidden>0 then
        M.Action(record.includeReferences and "Hide unconfirmed references" or "Show unconfirmed references ("..hidden..")",function()
            record.includeReferences=not record.includeReferences
            M.Render()
        end,265)
    end
    if not uses and hidden>0 then M.Line("No active recipe uses confirmed for this reagent.");return end
    if not uses then M.Line("No recipe uses are listed in the imported index.");return end
    local professions={}
    for name,spells in pairs(uses) do professions[#professions+1]={name=name,spells=spells} end
    table.sort(professions,function(a,b) return a.name<b.name end)
    local professionIndex=M.Choose(professions,"requirementReagentProfession","Professions",function(row)
        return row.name.." ("..#row.spells..")"
    end)
    if not professionIndex then return end
    local profession=professions[professionIndex]
    local recipes={}
    for _,spell in ipairs(profession.spells) do recipes[#recipes+1]={id=spell,name=R.RecipeName(spell)} end
    table.sort(recipes,function(a,b) if a.name==b.name then return a.id<b.id end;return a.name<b.name end)
    local recipeIndex=M.Choose(recipes,"requirementReagentRecipe","Recipes",function(row) return row.name end)
    if not recipeIndex then return end
    local recipe=recipes[recipeIndex]
    local details=R.ReagentDetails(recipe.id,id)
    record.outputID=details.output
    M.Heading(recipe.name)
    M.Line(details.learned and "Known by this character" or "Learning status unconfirmed")
    if details.outputUnverified then
        M.Line("Crafting output is unconfirmed in the pinned Forever data. Check the live recipe before gathering materials.","GameFontHighlightSmall")
    end
    if type(details.output)=="number" and details.output>0 then
        local product=ns.API.Item(details.output)
        M.Line("Creates "..(product and (product.link or product.name) or "item #"..details.output))
    end
    for _,use in ipairs(details.uses) do
        local requirement=use.required==false and "Optional" or use.required==true and "Required slot" or "Slot requirement unreadable"
        if use.alternatives then requirement=requirement.." · One of several choices" end
        M.Line(requirement.." · "..(use.quantity and use.quantity.." per craft" or "Quantity unreadable"))
    end
    if #details.uses==0 then
        local amounts=index.amounts[id] and index.amounts[id][recipe.id]
        if amounts then M.Line("Build "..index.build.." lists ×"..table.concat(amounts," / ×")..". Current quantity and slot type are unconfirmed.")
        else M.Line("The reagent relationship is listed. Current quantity and slot type are unconfirmed.") end
    end
    trainerDetails(recipe.id,profession.name)
end

local function refreshReagents(ready)
    local record=M.gearRequirementRecord
    if not record or not record.reagentLookup or not U.main or not U.main:IsShown()
        or M.tab~="Character" or M.sub~="Equipment" then return end
    if ready and not (ready[record.itemID] or ready[record.outputID] or ready[record.teachingItemID]) then return end
    ns.After("reagentLookupRefresh",function()
        if M.gearRequirementRecord==record and U.main:IsShown() and M.tab=="Character" and M.sub=="Equipment" then
            if M.Editing() then M.pendingRefresh=true else M.Render() end
        end
    end)
end
ns.Listen("ITEM_DATA_READY",refreshReagents)
ns.Listen("PROFESSION_DATA_CHANGED",refreshReagents)

function M.OpenGearRequirements(record)
    return M.OpenPage("Equipment",function()
        M.gearRequirementRecord=record
        for _,key in ipairs({"requirementQuest","requirementGuideQuest","requirementRecipe","requirementMaterial"}) do
            M[key]=nil;M[key.."Identity"]=nil
        end
    end)
end
function M.GearRequirementsView()
    local record=M.gearRequirementRecord
    M.Action("Back",function()
        if #M.history>0 then M.GoBack() else M.gearRequirementRecord=nil;M.Render() end
    end,220)
    if record.reagentLookup then reagentLookup(record);return end
    M.Heading("Acquisition prerequisites and materials")
    M.Line(record.info and (record.info.link or record.info.name) or "Item #"..record.id,"GameFontNormal")
    M.Line(record.source or "Recorded source","GameFontHighlightSmall")
    if record.requirements then M.Line(record.requirements) end
    local quests=R.Quests(record)
    if #quests>0 then
        local index=M.Choose(quests,"requirementQuest","Quest chain",function(row) return row.name.." - "..row.status.." ("..row.relation..")" end)
        if index then local row=quests[index]
            M.Line(row.name.." | "..row.status,"GameFontNormal")
            local function names(ids) local out={};for _,id in ipairs(ids or {}) do local meta=ns.Data.questSupport.meta[id];out[#out+1]=(meta and meta.name or "Quest #"..id)..(ns.Journey.QuestDone(id) and " [complete]" or ns.Journey.OnQuest(id) and " [in log]" or " [unfinished]") end;return table.concat(out,"; ") end
            if row.meta then
                M.Line("Minimum level: "..tostring(row.meta.min or "not supplied"))
                if #row.all>0 then M.Line("Complete all: "..names(row.all)) end
                if #row.any>0 then M.Line("Complete any one: "..names(row.any)) end
                if #row.all==0 and #row.any==0 and not row.parent then M.Line("Additional pickup prerequisites are unconfirmed.","GameFontHighlightSmall") end
                if row.meta.parent then local id=row.meta.parent;local meta=ns.Data.questSupport.meta[id]
                    M.Line("Must be in your quest log: "..(meta and meta.name or "Quest #"..id)..(ns.Journey.OnQuest(id) and " [in log]" or " [not confirmed in log]"))
                end
                if #(row.meta.excl or {})>0 then M.Line("Exclusive quest choices: "..names(row.meta.excl)) end
                if row.meta.skill then M.Line("Profession required: "..R.Skill(row.meta.skill)) end
                if row.meta.minRep then M.Line("Reputation: "..R.Reputation(row.meta.minRep,true)) end
                if row.meta.maxRep then M.Line("Reputation: "..R.Reputation(row.meta.maxRep,false)) end
            else M.Line("Prerequisite metadata is unavailable for this quest.") end
            if ns.Journey.OnQuest(row.id) and type(QuestMapFrame_OpenToQuestDetails)=="function" then M.Action("Open this quest",function() QuestMapFrame_OpenToQuestDetails(row.id) end,220) end
        end
        if quests.limited then M.Line("Chain traversal reached its safety limit; remaining links are not assumed complete.") end
    end
    local preparation=R.Guide(record)
    if #preparation>0 then
        local index=M.Choose(preparation,"requirementGuideQuest","Source guide preparation (ordered)",function(row,i) return i..". "..(row.goal.title or "Quest #"..row.goal.quest).." - "..row.status end)
        if index then local row=preparation[index];local goal=row.goal
            M.Line(row.route,"GameFontNormal");M.Line((goal.title or "Quest #"..goal.quest).." | "..row.status)
            if goal.npcName or goal.objName then M.Line("Pickup: "..(goal.npcName or goal.objName)) end
            if goal.note then M.Line(goal.note) end
            if goal.minLevel then M.Line("Source minimum level: "..goal.minLevel) end
            if goal.map and goal.x and goal.y then M.Action("Show this pickup location",function() ns.Journey.GoalWaypoint(goal) end,260) end
            M.Line("This is the authored guide order, separate from verified prerequisite links. Reading it does not complete or skip quests.","GameFontHighlightSmall")
        end
    end
    local recipes=R.Recipes(record)
    if #recipes>0 then
        local index=M.Choose(recipes,"requirementRecipe","Crafting recipes",function(row) return (row.profession or "Profession")..": "..row.name.." (#"..row.spell..")" end)
        if index then local recipe=recipes[index]
            M.Line(recipe.name.." - "..(recipe.profession or "Native recipe"),"GameFontNormal")
            M.Line(recipe.native and "Materials from the matching native schematic" or "A matching native schematic is unavailable.","GameFontHighlightSmall")
            M.Line(recipe.learned and "Recipe known by this character" or "Learning status unknown")
            trainerDetails(recipe.spell)
            M.Line("Materials per craft"..(recipe.output and recipe.output>0 and " | Base output: "..recipe.output or ""),"GameFontNormal")
            if recipe.materialIncomplete then M.Line("Some native reagent slots are unreadable. This material list is incomplete; refresh after the profession data loads.","GameFontNormal") end
            if #recipe.materialGroups==0 then M.Line("Materials are not readable. Open this profession and refresh; no zero-material cost is assumed.")
            elseif #recipe.materialGroups<=8 then for _,row in ipairs(recipe.materialGroups) do M.Line(R.Material(row)) end
            else local selected=M.Choose(recipe.materialGroups,"requirementMaterial","Material groups",R.Material);if selected then M.Line(R.Material(recipe.materialGroups[selected])) end end
            M.Line("Alternate reagents are choices, not a requirement to buy every option. Carried counts exclude recorded storage snapshots. Recipe discovery does not prove vendor stock or profession eligibility.","GameFontHighlightSmall")
        end
    elseif record.sourceKind=="crafted" or record.recipe then M.Line("No matching recipe/material data is available for this client build. The plan-item ID is not treated as a recipe spell.","GameFontNormal") end
    if #quests==0 and #recipes==0 then M.Line("No quest or crafting relationship is listed for this acquisition source.") end
    M.Action("Refresh prerequisite/material data",function() M.Render() end,320)
end
