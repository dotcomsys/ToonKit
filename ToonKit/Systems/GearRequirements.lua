local addonName, ns = ...
local R={};ns.GearRequirements=R
local function excluded(spell)
    local _,_,blocked=ns.Forever.Recipe(spell)
    return blocked
end
local learnedRecipes,personalUses={},{}
local function isLearned(spell)
    if learnedRecipes[spell]~=nil then return learnedRecipes[spell] end
    local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    local known=bank and ns.Safe(ns.API.Call("C_SpellBook","IsSpellKnown",spell,bank))
    if type(known)=="boolean" then learnedRecipes[spell]=known end
    return learnedRecipes[spell]
end
local function professionSkill(id)
    local skill=ns.Safe(ns.API.Call("C_SkillInfo","GetSkillLineInfoByID",id))
    local info=ns.Safe(ns.API.Call("C_TradeSkillUI","GetProfessionInfoBySkillLineID",id))
    local source=ns.Data.reagentRecipeIndex and ns.Data.reagentRecipeIndex.skills[id]
    local name=type(skill)=="table" and ns.Safe(skill.name) or type(info)=="table" and ns.Safe(info.professionName)
    local current=type(skill)=="table" and ns.Safe(skill.rank)
    if type(current)~="number" then current=type(info)=="table" and ns.Safe(info.skillLevel) end
    return name or source and source.name or "Skill #"..id,
        type(current)=="number" and current>0 and current<math.huge and current or nil
end
R.ProfessionSkill=professionSkill

function R.ProfessionPlan(recipes,start)
    local steps,shopping={},{}
    local rank=start
    while rank<300 do
        local best,expected,bestCost
        for _,recipe in ipairs(recipes) do
            local _,required,yellow,gray=unpack(recipe)
            if rank>=required and rank<gray then
                local crafts=rank<yellow and 1 or math.max(1,(gray-yellow)/(gray-rank))
                local units=0
                for _,quantity in pairs(recipe[5]) do units=units+quantity end
                local cost=crafts*units
                if not bestCost or cost<bestCost or cost==bestCost and gray>best[4] then
                    best,expected,bestCost=recipe,crafts,cost
                end
            end
        end
        if not best then break end
        local step=steps[#steps]
        if not step or step.recipe~=best then
            step={recipe=best,spell=best[1],first=rank,expected=0}
            steps[#steps+1]=step
        end
        step.expected=step.expected+expected
        rank=rank+1
        step.last=rank
    end
    for _,step in ipairs(steps) do
        step.crafts=math.ceil(step.expected)
        for id,perCraft in pairs(step.recipe[5]) do
            shopping[id]=(shopping[id] or 0)+step.crafts*perCraft
        end
    end
    return steps,shopping,rank
end

function R.Skill(packed)
    if type(packed)~="number" then return "Profession requirement unavailable" end
    local id,rank=math.floor(packed/10000),packed%10000
    local name,current=professionSkill(id)
    return name.." "..rank.." (current "..(current or "unknown")..")",current and current>=rank
end
function R.Reputation(packed,minimum)
    if type(packed)~="number" then return "Reputation requirement unavailable" end
    local id,required=math.floor(packed/1000000),packed%1000000
    local info=ns.Safe(ns.API.Call("C_Reputation","GetFactionDataByID",id))
    local name=type(info)=="table" and ns.Safe(info.name)
    local current=type(info)=="table" and ns.Safe(info.currentStanding)
    local met
    if type(current)=="number" then
        if minimum then met=current>=required else met=current<=required end
    end
    return (name or "Faction #"..id)..(minimum and " at least " or " at most ")..required..(type(current)=="number" and " (current "..current..")" or " (current standing unreadable)"),met
end
local function title(id)
    local meta=ns.Data.questSupport and ns.Data.questSupport.meta[id]
    return meta and (meta.variantName or meta.name) or ns.Safe(ns.API.Call("C_QuestLog","GetTitleForQuestID",id)) or "Quest #"..id
end
function R.Quests(record)
    local result,seen={},{}
    local function visit(id,depth,relation)
        if depth>16 or #result>=100 then result.limited=true;return end
        if seen[id] then return end;seen[id]=true
        local meta=ns.Data.questSupport and ns.Data.questSupport.meta[id]
        local row={id=id,name=title(id),depth=depth,relation=relation,meta=meta,
            status=ns.Journey.QuestDone(id) and "Complete" or ns.Journey.OnQuest(id) and "In quest log" or "Not confirmed complete"}
        result[#result+1]=row
        if not meta then row.unknown=true;return end
        row.all=ns.Copy(meta.preAll or {});row.any=ns.Copy(meta.pre or {})
        row.parent=meta.parent
        if row.parent then visit(row.parent,depth+1,"Must remain in quest log") end
        for _,prior in ipairs(row.all) do visit(prior,depth+1,"All required") end
        for _,prior in ipairs(row.any) do visit(prior,depth+1,"Alternative prerequisite (any one)") end
    end
    if record.quest then visit(record.quest,0,"Reward quest") end
    return result
end
function R.Guide(record)
    if not record.quest then return {} end
    local result={}
    for _,route in ipairs(ns.Journey.RouteSource()) do if route.category=="Class" and ns.Rules.RouteAvailable(route)
        and ns.Journey.Applies({classes=route.classes,races=route.races,factions=route.faction and {route.faction}}) then
        local rows,seen={},{}
        for _,step in ipairs(route.steps or {}) do if ns.Rules.ForeverContent(step) and ns.Journey.Applies(step.only) then for _,goal in ipairs(step.goals or {}) do
            if ns.Rules.ForeverContent(goal) and goal.t=="accept" and goal.quest and ns.Journey.Applies(goal.only) and not seen[goal.quest] then
                seen[goal.quest]=true;rows[#rows+1]={goal=goal,route=route.name,status=ns.Journey.QuestDone(goal.quest) and "Complete" or ns.Journey.OnQuest(goal.quest) and "In quest log" or "Not confirmed complete"}
                if goal.quest==record.quest then return rows end
            end
        end end end
    end end
    return result
end
local function native(recipe,id,schema)
    schema=schema or ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",recipe.spell,false))
    if type(schema)~="table" or ns.Safe(schema.outputItemID)~=id then return end
    local rows=ns.Safe(schema.reagentSlotSchematics)
    if type(rows)~="table" then return end
    local materials={};local incomplete=false
    for _,slot in ipairs(rows) do
        local count=ns.Safe(slot.quantityRequired);local options=ns.Safe(slot.reagents)
        if type(count)=="number" and count>0 and count<math.huge and count==math.floor(count) and type(options)=="table" then
            local choices={}
            for _,option in ipairs(options) do
                local iid,currency=ns.Safe(option.itemID),ns.Safe(option.currencyID)
                if type(iid)=="number" and iid>0 then choices[#choices+1]={id=iid}
                elseif type(currency)=="number" and currency>0 then choices[#choices+1]={currency=currency}
                else incomplete=true end
            end
            local required=ns.Safe(slot.required)
            if required==nil then incomplete=true end
            if #choices>0 then materials[#materials+1]={count=count,choices=choices,optional=required~=true,unknown=required==nil} end
            if #choices==0 then incomplete=true end
        elseif count~=0 or ns.Safe(slot.required)==true then incomplete=true
        end
    end
    recipe.materialGroups=materials;recipe.materialIncomplete=incomplete;recipe.native=true;recipe.output=ns.Safe(schema.quantityMin)
end
-- Counts in the published plan are batch totals. Never add the entire
-- batch again for each craft, or charge every choice in a native slot.
function R.PlanMaterials(step,crafts,profession)
    local spell=step.spell
    local info=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",spell))
    local learned=isLearned(spell) or type(info)=="table" and ns.Safe(info.learned)==true
    if excluded(spell) then
        if learned then ns.Forever.Conflict("Excluded recipe",spell,step,info) end
        return nil,"Excluded from Forever plan",learned
    end
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",spell,false))
    local output=type(schema)=="table" and ns.Safe(schema.outputItemID)
    local expected=ns.Data.recipeUnverifiedOutputs[spell]
    local recipeID=type(info)=="table" and ns.Safe(info.recipeID)
    local link=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeItemLink",spell))
    local linked=type(link)=="string" and tonumber(link:match("item:(%d+)"))
    if recipeID and recipeID~=spell or expected and output and output~=expected or linked and output and linked~=output then
        ns.Forever.Conflict("Recipe identity",spell,step,{spell=recipeID,output=output})
        return nil,"Conflicting recipe identity",learned
    end
    if expected and (not learned or output~=expected) then return nil,"Output not verified",learned end
    local rows={}
    if type(output)=="number" and output>0 and type(ns.Safe(schema.reagentSlotSchematics))=="table" and #schema.reagentSlotSchematics>0 then
        local recipe={spell=spell}
        native(recipe,output,schema)
        if not recipe.native then return nil,"Schematic changed",learned end
        local partial=recipe.materialIncomplete
        for _,slot in ipairs(recipe.materialGroups) do
            if not slot.optional then
                local id=slot.choices[1].id
                if #slot.choices==1 and id then rows[id]=(rows[id] or 0)+slot.count*crafts
                else partial=true end
            end
        end
        if partial then ns.Forever.Limit("Recipe alternatives, currencies or unknown quantities omitted") end
        for id,total in pairs(rows) do
            local listed=step.materials and step.materials[id]
            if not listed or not step.crafts or listed*crafts~=total*step.crafts then ns.Forever.Conflict("Reagent "..id,spell,step,rows) end
        end
        return rows,partial and "Partial native list - check choices" or "Native quantities",learned
    end
    local batch,problem=ns.Forever.Batch(spell,profession)
    if batch==false then return nil,problem,learned end
    if batch then
        for id,count in pairs(batch) do
            rows[id]=count*crafts
            if not step.crafts or (step.materials or {})[id]~=count*step.crafts then
                ns.Forever.Conflict("Published quantities",spell,step.materials,batch)
            end
        end
        for id in pairs(step.materials or {}) do
            if not batch[id] then ns.Forever.Conflict("Published ingredients",spell,step.materials,batch) end
        end
        return rows,"Forever recipe quantities - estimated crafts",learned
    end
    if not learned and ns.Forever.BuildMatches(ns.Data.reagentRecipeIndex) then
        return nil,"Recipe not matched to this build",learned
    end
    if not step.materials or not next(step.materials) or type(step.crafts)~="number" or step.crafts<=0 then return nil,"Unknown materials",learned end
    for id,total in pairs(step.materials) do rows[id]=math.ceil(total*crafts/step.crafts) end
    ns.Forever.Limit("Shopping includes published estimates where schematics are unavailable")
    return rows,"Published estimate",learned
end
function R.Recipes(record)
    if excluded(record.recipeSpell) then return {} end
    if type(record.recipeSpell)~="number" then return {} end
    local recipe={spell=record.recipeSpell,materialGroups={}}
    native(recipe,record.id)
    local info=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",recipe.spell))
    recipe.name=type(info)=="table" and ns.Safe(info.name) or ns.Safe(ns.API.Call("C_Spell","GetSpellName",recipe.spell)) or "Recipe #"..recipe.spell
    recipe.learned=isLearned(recipe.spell) or type(info)=="table" and ns.Safe(info.learned)==true
    return {recipe}
end
function R.Material(row)
    local parts={}
    for _,choice in ipairs(row.choices) do
        if choice.id then
            local info=ns.API.Item(choice.id,true);local owned=ns.Safe(ns.API.Call("C_Item","GetItemCount",choice.id,false,false,false,false))
            local counts=type(owned)=="number" and owned>=0 and owned<math.huge and owned==math.floor(owned) and ("carried "..owned..", missing "..math.max(0,row.count-owned)) or "carried count unreadable"
            parts[#parts+1]=(info and info.link or "Item #"..choice.id).." ("..counts..")"
        else
            local info=ns.API.Call("C_CurrencyInfo","GetCurrencyInfo",choice.currency)
            parts[#parts+1]=(type(info)=="table" and ns.Safe(info.name) or "Currency #"..choice.currency)
        end
    end
    return (row.unknown and "Requirement unknown - " or row.optional and "Optional: " or "")..row.count.." x "..table.concat(parts," OR ")
end

function R.RecipeName(spell)
    local name=ns.Safe(ns.API.Call("C_Spell","GetSpellName",spell))
    local index=ns.Data.reagentRecipeIndex
    return type(name)=="string" and name~="" and name or index and index.names[spell] or "Recipe #"..spell
end
local function factionKey(value)
    if type(value)~="string" then return end
    value=value:lower()
    if value=="alliance" then return "Alliance" end
    if value=="horde" then return "Horde" end
end
function R.Faction()
    return factionKey(ns.State.faction) or factionKey(ns.Safe(UnitFactionGroup("player")))
end
function R.TrainerLocations(rows)
    local faction=R.Faction()
    local hubs=ns.Data.trainerRanks.factions or {}
    local overrides=ns.Data.professionTrainerFactions
    local trainers={}
    for _,row in ipairs(rows) do
        local side=overrides[row.id] or hubs[row.id]
        if row.yourVisit or side=="Neutral" or faction and (side==faction or not side and row.visitedFaction==faction) then
            trainers[#trainers+1]=row
        end
    end
    return trainers
end
function R.TrainerPoint(name,id)
    local positions=ns.Data.trainerRanks.positions or {}
    if not id then
        for npc,position in pairs(positions) do
            if position[4]==name then
                if id then return end
                id=npc
            end
        end
    end
    local point=ns.Forever.Trainer(id,name)
    if point then return point end
    if name=="Annora" then
        local dungeon=ns.Journal.Get("uldaman")
        local entrance=dungeon and dungeon.entrance
        if entrance then
            return {map=entrance.map,x=entrance.x,y=entrance.y,entrance=true,npcName="Uldaman entrance"}
        end
    end
end
function R.RecipeSkillLines(spell,profession,currentRanks)
    local index=ns.Data.reagentRecipeIndex
    currentRanks=currentRanks or {}
    local lines={}
    local ranks=ns.Forever.Recipe(spell)
    for id in pairs(ranks or {}) do
        local skill=index.skills[id]
        if skill and (not profession or skill.profession==profession) then lines[#lines+1]=id end
    end
    table.sort(lines)
    local requirements={}
    for _,id in ipairs(lines) do
        if not currentRanks[id] then local name,current=professionSkill(id);currentRanks[id]={name=name,rank=current} end
        local name,current=currentRanks[id].name,currentRanks[id].rank
        requirements[#requirements+1]="Your "..name.." rank · "..(current or "unavailable")
    end
    return requirements
end
function R.TrainerRanks(spell,profession)
    if excluded(spell) then return {} end
    local data=ns.Data.trainerRanks
    local index=ns.Data.reagentRecipeIndex
    local rows={}
    local _,clientBuild=GetBuildInfo()
    local buildNumber=tostring(ns.Safe(clientBuild))
    local observed={}
    local function includeRow(row,yourVisit)
        if type(row)~="table" or row.build~=buildNumber or profession and row.profession~=profession then return end
        if type(row.id)~="number" or type(row.rank)~="number" or type(row.name)~="string" then return end
        local previous=observed[row.id]
        local timestamp=type(row.observedAt)=="number" and row.observedAt or 0
        if previous and previous.yourVisit then return end
        if not previous or yourVisit or timestamp>previous.observedAt then
            local copy=ns.Copy(row);copy.yourVisit=yourVisit;observed[row.id]=copy
            copy.observedAt=timestamp
        elseif timestamp==previous.observedAt and row.rank~=previous.rank then
            previous.rankConflict=true
        end
    end
    local function include(character,yourVisit)
        local entry=type(character)=="table" and (character.observedRecipeTraining or {})[spell]
        if type(entry)~="table" then return end
        if entry.id then includeRow(entry,yourVisit)
        else for _,row in pairs(entry) do includeRow(row,yourVisit) end end
    end
    include(ns.char,true)
    for _,character in pairs(ns.db and ns.db.characters or {}) do
        if character~=ns.char then include(character,false) end
    end
    for _,row in pairs(observed) do
        if row.rankConflict then rows.altConflict=true else rows[#rows+1]=row end
    end
    for _,record in ipairs(data and data.spells[spell] or {}) do
        local npc,skillID,rank,level,build=unpack(record)
        local skill=index and index.skills[skillID]
        if skill and (not profession or skill.profession==profession) and not observed[npc] then
            rows[#rows+1]={id=npc,name=data.names[npc],skillID=skillID,rank=rank,level=level,build=build}
        end
    end
    table.sort(rows,function(a,b)
        if not not a.yourVisit~=not not b.yourVisit then return a.yourVisit==true end
        if a.native~=b.native then return a.native==true end
        if a.rank~=b.rank then return a.rank<b.rank end
        if a.build~=b.build then return a.build>b.build end
        if a.name~=b.name then return a.name<b.name end
        return a.id<b.id
    end)
    return rows
end
function R.TeachingItems(spell,profession)
    if excluded(spell) then return {} end
    local data=ns.Data.recipeTeachingItems
    local index=ns.Data.reagentRecipeIndex
    local entries={}
    for _,record in ipairs(data and data.spells[spell] or {}) do
        local item,skillID,rank=unpack(record)
        local skill=index and index.skills[skillID]
        if not profession or skill and skill.profession==profession then
            local name,current=professionSkill(skillID)
            entries[#entries+1]={id=item,name=name,rank=rank,current=current,build=data.build}
        end
    end
    return entries
end
function R.TrainerLine(spell,profession,rows)
    if excluded(spell) then return "Recipe outside the Forever catalog" end
    rows=rows or R.TrainerRanks(spell,profession)
    if #rows==0 then
        local items=ns.Data.recipeTeachingItems
        local index=ns.Data.reagentRecipeIndex
        for _,record in ipairs(items and items.spells[spell] or {}) do
            local skill=index and index.skills[record[2]]
            if not profession or skill and skill.profession==profession then
                return "Teaching item listed · See recipe details for its skill requirement"
            end
        end
        local automatic=R.AutomaticRanks(spell,profession)
        if #automatic>0 then return table.concat(automatic," / ") end
        local _,label=R.RecipeReference(spell,profession)
        if label then return label end
        return "Recipe learning requirement unconfirmed"
    end
    if rows[1].yourVisit then return "Observed on this character · "..rows[1].skill.." "..rows[1].rank end
    local ranks={}
    local seen={}
    for _,row in ipairs(rows) do if not seen[row.rank] then
        ranks[#ranks+1]=row.rank;seen[row.rank]=true
    end end
    table.sort(ranks)
    local current=false
    for _,row in ipairs(rows) do if ns.Forever.BuildMatches(row) then current=true;break end end
    return (current and "Recorded trainer skill " or "Earlier trainer reports - skill ")..table.concat(ranks," / ")
end
local function questTeachesRecipe(quest,spell,build)
    if not quest or not ns.Journey.OnQuest(quest) then return end
    local rewards=ns.Safe(ns.API.Call("C_QuestInfoSystem","GetQuestRewardSpells",quest))
    if type(rewards)~="table" then return end
    local aliases=ns.Data.recipeTrainerAliases[build]
    if not aliases then return end
    local hasReadableReward,unreadable=false,false
    for _,value in ipairs(rewards) do
        local id=ns.Safe(value)
        if type(id)=="number" then
            hasReadableReward=true
            for _,taught in ipairs(aliases and aliases[id] or {}) do
                if taught==spell then return true end
            end
        else unreadable=true end
    end
    if hasReadableReward and not unreadable then return false end
end
local function recipeQuestEvidence(record,spell)
    local quest=record.verifyQuest[(R.Faction() or ""):lower()]
    if not quest or not ns.db then return end
    local _,build=GetBuildInfo()
    build=tostring(ns.Safe(build))
    local known=questTeachesRecipe(quest,spell,build)
    local stored=ns.db.observedRecipeQuestRewards
    local verified=stored and stored[quest]
    if known==false then
        if verified and verified.build==build and verified.spell==spell then stored[quest]=nil end
        return
    end
    if known==true then
        ns.db.observedRecipeQuestRewards=stored or {}
        ns.db.observedRecipeQuestRewards[quest]={build=build,spell=spell}
        return quest,true
    end
    if verified and verified.build==build and verified.spell==spell then return quest,false end
end
local function observeQuestRecipes()
    local restorative=ns.Data.recipeReferences[11452]
    if ns.char and restorative then recipeQuestEvidence(restorative,11452) end
end
ns.Listen("STATE_CHANGED",function(changes)
    if ns.Changed(changes,"quests") then observeQuestRecipes() end
end)
ns.On("QUEST_COMPLETE",observeQuestRecipes)
function R.RecipeReference(spell,profession)
    if excluded(spell) then return end
    local _,record=ns.Forever.Recipe(spell)
    local index=ns.Data.reagentRecipeIndex
    local skill=record and index and index.skills[record.skill]
    if skill and (not profession or skill.profession==profession) then
        if record.verifyQuest then
            local quest,live=recipeQuestEvidence(record,spell)
            if not quest then return record,"Recipe acquisition unconfirmed" end
            record=ns.Copy(record);record.quest=quest
            record.note=live and "The active quest's native reward spell teaches this recipe."
                or "A same-build native quest reward observation linked this recipe."
        end
        if record.quests then
            local quest=record.quests[(R.Faction() or ""):lower()]
            if not quest then return record,"Forever quest source · Faction unresolved" end
            record=ns.Copy(record);record.quest=quest
        end
        if record.quest then
            if record.questOnly then return record,"Quest reward · Mage library research" end
            local meta=ns.Data.questSupport and ns.Data.questSupport.meta[record.quest]
            local requirement=meta and meta.skill
            if type(requirement)=="number" and math.floor(requirement/10000)==record.skill then
                return record,"Quest pickup · Requires "..R.Skill(requirement)
            end
            return record,"Quest reward recipe · Pickup skill unconfirmed"
        end
        if record.rank then
            if record.unlock then return record,"Linked recipe unlock · "..skill.name.." "..record.rank end
            return record,(record.item and "Teaching item · Requires " or "Forever reference · ")..skill.name.." "..record.rank
        end
        if record.unlockNPC then return record,"Recipe unlock · Speak to "..record.unlockNPC end
        return record,"Forever acquisition source · Required skill unconfirmed"
    end
end
function R.Difficulty(spell,profession)
    local source=ns.Data.recipeThresholds
    local index=ns.Data.reagentRecipeIndex
    if not source or not index or source.build~=index.build or excluded(spell) then return end
    if not ns.Forever.BuildMatches(index) then return "Earlier recipe data - check current difficulty in the profession window" end
    local found
    for _,row in ipairs(source.rows[spell] or {}) do
        local skill=index.skills[row[1]]
        if skill and (skill.profession==profession or row[1]==profession) then
            if found and (found[2]~=row[2] or found[3]~=row[3]) then
                ns.Forever.Conflict("Difficulty",spell,found,row)
                return "Conflicting difficulty thresholds - check profession window"
            end
            found=row
        end
    end
    if found then return "Difficulty thresholds ("..source.build..") - low "..found[2]..", high "..found[3] end
end
function R.AutomaticRanks(spell,profession)
    if excluded(spell) then return {} end
    local index=ns.Data.reagentRecipeIndex
    if not ns.Forever.BuildMatches(index) then return {} end
    local entries={}
    for id,ranks in pairs(index and index.automatic and index.automatic[spell] or {}) do
        local skill=index.skills[id]
        if skill and (not profession or skill.profession==profession) then
            entries[#entries+1]="Automatic skill unlock · "..skill.name.." "..table.concat(ranks," / ")
        end
    end
    table.sort(entries)
    return entries
end

local trainerGUID
local function trainerValue(fn,...)
    if type(fn)~="function" then return end
    local ok,a,b,c,d=pcall(fn,...)
    if ok then return ns.Safe(a),ns.Safe(b),ns.Safe(c),ns.Safe(d) end
end
local function observeTrainer()
    if not trainerGUID or not ns.char or not C_TooltipInfo then return end
    local guid=trainerValue(UnitGUID,"npc")
    if guid~=trainerGUID then return end
    local npc=type(guid)=="string" and tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
    local name=trainerValue(UnitName,"npc")
    local count=trainerValue(GetNumTrainerServices)
    if not npc or type(name)~="string" or type(count)~="number" or count<1 or count>1000 or count~=math.floor(count) then return end
    local index=ns.Data.reagentRecipeIndex
    local professions={}
    for id,skill in pairs(index and index.skills or {}) do
        local localized=professionSkill(id)
        professions[localized]=skill.profession
        professions[skill.name]=skill.profession
    end
    local _,build=GetBuildInfo()
    build=tostring(ns.Safe(build))
    if not build:match("^%d+$") then return end
    local aliases=ns.Data.recipeTrainerAliases[build]
    local observations=ns.char.observedRecipeTraining or {}
    ns.char.observedRecipeTraining=observations
    local observedAt=trainerValue(GetServerTime)
    local function save(spell,record)
        local entries=observations[spell]
        if type(entries)~="table" then entries={}
        elseif entries.id then entries={[entries.id]=entries} end
        entries[npc]=record
        observations[spell]=entries
    end
    for i=1,count do
        local skill,rank=trainerValue(GetTrainerServiceSkillReq,i)
        local profession=type(skill)=="string" and professions[skill]
        if profession and type(rank)=="number" and rank>=0 and rank<=1000 and rank==math.floor(rank) then
            local tip=ns.Safe(ns.API.Call("C_TooltipInfo","GetTrainerService",i))
            local spell=type(tip)=="table" and ns.Safe(tip.id)
            if type(spell)=="number" and spell>0 and spell==math.floor(spell) then
                local _,_,_,level=trainerValue(GetTrainerServiceInfo,i)
                local observation={id=npc,name=name,native=true,profession=profession,skill=skill,rank=rank,
                    visitedFaction=R.Faction(),
                    level=type(level)=="number" and level>0 and level<=ns.Rules.Cap() and level or 0,
                    build=build,observedAt=type(observedAt)=="number" and observedAt or nil}
                save(spell,observation)
                for _,taught in ipairs(aliases and aliases[spell] or {}) do
                    for skillID in pairs(index.ranks[taught] or {}) do
                        local skillLine=index.skills[skillID]
                        if skillLine and skillLine.profession==profession then
                            local linked=ns.Copy(observation);linked.teachingSpell=spell
                            save(taught,linked)
                            break
                        end
                    end
                end
            end
        end
    end
    ns.Emit("PROFESSION_DATA_CHANGED")
end
ns.On("TRAINER_SHOW",function()
    trainerGUID=trainerValue(UnitGUID,"npc")
    if trainerGUID then ns.After("readProfessionTrainer",observeTrainer) end
end)
ns.On("TRAINER_UPDATE",function() if trainerGUID then ns.After("readProfessionTrainer",observeTrainer) end end)
ns.On("TRAINER_CLOSED",function() trainerGUID=nil end)
local function recipeLine(spell,profession)
    local label=R.RecipeName(spell).." · "..R.TrainerLine(spell,profession)
    if ns.Data.recipeUnverifiedOutputs[spell] and not isLearned(spell) then
        label=label.." · Output unconfirmed"
    end
    return label
end
function R.ReagentDetails(spell,itemID)
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",spell,false))
    local slots=type(schema)=="table" and ns.Safe(schema.reagentSlotSchematics)
    local recipe=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",spell))
    local learned=isLearned(spell) or type(recipe)=="table" and ns.Safe(recipe.learned)==true
    local details={uses={},learned=learned,output=type(schema)=="table" and ns.Safe(schema.outputItemID)}
    local expected=ns.Data.recipeUnverifiedOutputs[spell]
    details.outputUnverified=expected and details.output~=expected
    if type(slots)~="table" then return details end
    for _,slot in ipairs(slots) do
        local reagents=ns.Safe(slot.reagents)
        if type(reagents)=="table" then
            for _,reagent in ipairs(reagents) do if ns.Safe(reagent.itemID)==itemID then
                local quantity=ns.Safe(slot.quantityRequired)
                if type(quantity)~="number" or quantity<=0 or quantity>=math.huge or quantity~=math.floor(quantity) then quantity=nil end
                details.uses[#details.uses+1]={quantity=quantity,required=ns.Safe(slot.required),alternatives=#reagents>1}
                break
            end end
        end
    end
    return details
end
function R.ReagentUses(itemID,includeReferences)
    local index=ns.Data.reagentRecipeIndex
    local listed=index and index.items[itemID]
    if not listed then return nil,0 end
    local active,hidden={},0
    for profession,spells in pairs(listed) do
        local keep={}
        for _,spell in ipairs(spells) do
            local expected=ns.Data.recipeUnverifiedOutputs[spell]
            local confirmed=not expected and not excluded(spell) and ns.Forever.BuildMatches(index)
            if expected then
                local details=R.ReagentDetails(spell,itemID)
                confirmed=not excluded(spell) and details.learned and details.output==expected and #details.uses>0
            end
            if not confirmed then hidden=hidden+1 end
            if confirmed or includeReferences then keep[#keep+1]=spell end
        end
        if #keep>0 then active[profession]=keep end
    end
    return next(active) and active or nil,hidden
end
for _,event in ipairs({"SPELLS_CHANGED","SKILL_LINES_CHANGED","TRADE_SKILL_SHOW","TRADE_SKILL_CLOSE","TRADE_SKILL_LIST_UPDATE","NEW_RECIPE_LEARNED"}) do
    ns.On(event,function()
        learnedRecipes={};personalUses={}
        ns.Emit("PROFESSION_DATA_CHANGED")
    end)
end
function R.AppendReagentUses(tooltip,item)
    if tooltip.tkReagentUses==item.id then return end
    local index=ns.Data.reagentRecipeIndex
    local uses,hidden=R.ReagentUses(item.id)
    local character=ns.State.name or "the active character"
    local unknown="No learned recipe confirmed for "..character
    if not uses then
        if hidden>0 then
            tooltip.tkReagentUses=item.id
            tooltip:AddLine("Only unconfirmed recipe references · Open Reagent uses to review",.68,.76,.82,true)
            return
        end
        local info=item.info or ns.API.Item(item.link or item.id)
        if info and (info.reagent or info.classID==7) then
            tooltip.tkReagentUses=item.id
            tooltip:AddLine((info.reagent and "Crafting reagent" or "Trade goods").." · recipe uses unknown",.62,.86,1,true)
            tooltip:AddLine(unknown,.72,.77,.83,true)
        end
        return
    end

    tooltip.tkReagentUses=item.id
    local exact=ns.Forever.BuildMatches(index)
    local professions={}
    for name in pairs(uses) do professions[#professions+1]=name end
    table.sort(professions)
    local personal=personalUses[item.id]
    if personal==nil then
        for _,name in ipairs(professions) do
            for _,spell in ipairs(uses[name]) do
                if isLearned(spell) and (exact or #R.ReagentDetails(spell,item.id).uses>0) then personal={spell=spell,profession=name};break end
            end
            if personal then break end
        end
        personalUses[item.id]=personal
    end
    if personal then tooltip:AddLine("Known by "..character.." · "..recipeLine(personal.spell,personal.profession),.43,1,.55,true)
    else tooltip:AddLine(unknown,.72,.77,.83,true) end
    local expanded=type(IsShiftKeyDown)=="function" and IsShiftKeyDown()
    local source=exact and "Crafting uses" or ("Forever recipe reference · Build "..index.build)
    if not expanded then
        tooltip:AddLine(source.." · "..table.concat(professions,", "),.62,.86,1,true)
        if not personal then
            local example
            for _,name in ipairs(professions) do
                for _,spell in ipairs(uses[name]) do
                    if not ns.Data.recipeUnverifiedOutputs[spell] then example=recipeLine(spell,name);break end
                end
                if example then break end
            end
            tooltip:AddLine(example or "Listed recipe outputs are unconfirmed.",.82,.9,.95,true)
        end
        tooltip:AddLine("Hold Shift for recipes. Professions > Reagent uses.",.68,.76,.82,true)
        return
    end
    tooltip:AddLine(source,.62,.86,1,true)
    local remaining=24
    local perProfession=10
    for _,name in ipairs(professions) do
        local spells=uses[name]
        local count=math.min(#spells,perProfession,remaining)
        tooltip:AddLine(name.." ("..#spells..")",.62,.86,1,true)
        for i=1,count do
            tooltip:AddLine(recipeLine(spells[i],name),.82,.9,.95,true)
        end
        remaining=remaining-count
        if #spells>count then tooltip:AddLine((#spells-count).." more recipes",.68,.76,.82,true) end
    end
    tooltip:AddLine("Trainer requirements are separate. Browse all listed recipes in Bags > Options > Reagent uses.",.68,.76,.82,true)
end

if TooltipDataProcessor and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,function(tooltip,data)
        if tooltip~=GameTooltip or not ns.char then return end
        local id=ns.Safe(data and data.id)
        if type(id)=="number" and id>0 then R.AppendReagentUses(tooltip,{id=id}) end
    end)
end
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipCleared",function(self) self.tkReagentUses=nil end)
end
