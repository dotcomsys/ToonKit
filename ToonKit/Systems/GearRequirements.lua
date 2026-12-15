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
local function positive(n)
    return type(n)=="number" and n>0 and n<math.huge and n==math.floor(n)
end
local function recipeLearned(spell,info)
    -- A known teaching spell must never override an unlearned recipe.
    if type(info)=="table" then
        local id=ns.Safe(info.recipeID)
        if id and id~=spell then return end
        local known=ns.Safe(info.learned)
        if type(known)=="boolean" then return known end
    end
    return isLearned(spell)
end
local function professionSkill(id)
    local skill=ns.Safe(ns.API.Call("C_SkillInfo","GetSkillLineInfoByID",id))
    local info=ns.Safe(ns.API.Call("C_TradeSkillUI","GetProfessionInfoBySkillLineID",id))
    local source=ns.Data.reagentRecipeIndex and ns.Data.reagentRecipeIndex.skills[id]
    local name=type(skill)=="table" and ns.Safe(skill.name) or type(info)=="table" and ns.Safe(info.professionName)
    local current=type(skill)=="table" and ns.Safe(skill.rank)
    if type(current)~="number" then current=type(info)=="table" and ns.Safe(info.skillLevel) end
    local cap=type(skill)=="table" and ns.Safe(skill.maxRank)
    if not positive(cap) then cap=type(info)=="table" and ns.Safe(info.maxSkillLevel) end
    return name or source and source.name or "Skill #"..id,
        positive(current) and current or nil,positive(cap) and cap or nil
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
    local stated=ns.Safe(schema.recipeID)
    if stated and stated~=recipe.spell then return end
    local rows=ns.Safe(schema.reagentSlotSchematics)
    if type(rows)~="table" then return end
    local materials={};local incomplete=false
    for _,slot in ipairs(rows) do
        if type(ns.Safe(slot))~="table" then return end
        local count=ns.Safe(slot.quantityRequired);local options=ns.Safe(slot.reagents)
        local variables=ns.Safe(slot.variableQuantities)
        if ns.Safe(slot.required)==true and variables~=nil and (type(variables)~="table" or next(variables)) then
            incomplete=true
        end
        if type(count)=="number" and count>0 and count<math.huge and count==math.floor(count) and type(options)=="table" then
            local choices={}
            for _,option in ipairs(options) do
                if type(ns.Safe(option))~="table" then return end
                local iid,currency=ns.Safe(option.itemID),ns.Safe(option.currencyID)
                if positive(iid) then choices[#choices+1]={id=iid}
                elseif type(currency)=="number" and currency>0 then choices[#choices+1]={currency=currency}
                else incomplete=true end
            end
            local required=ns.Safe(slot.required)
            if type(required)~="boolean" then incomplete=true end
            if #choices>0 then materials[#materials+1]={count=count,choices=choices,optional=required~=true,unknown=required==nil} end
            if #choices==0 then incomplete=true end
        elseif count~=0 or ns.Safe(slot.required)==true then incomplete=true
        end
    end
    recipe.materialGroups=materials;recipe.materialIncomplete=incomplete;recipe.native=true;recipe.output=ns.Safe(schema.quantityMin)
end
-- Counts in the published plan are batch totals. Never add the entire
-- batch again for each craft, or charge every choice in a native slot.
-- The published range describes a plan. Never infer a learning rank from
-- its first skill, or mistake the yellow threshold for a trainer rank.
function R.RequiredRank(spell,profession)
    local rows=R.TrainerRanks(spell,profession)
    local minimum,level
    for _,row in ipairs(R.TrainerLocations(rows)) do
        if ns.Forever.BuildMatches(row) and positive(row.rank) and (not minimum or row.rank<minimum) then
            minimum,level=row.rank,row.level
        end
    end
    if rows.altConflict then
        ns.Forever.Conflict("Trainer requirement",spell,minimum,rows)
        return nil,nil,"Check trainer rank conflict"
    end
    return minimum,level
end
-- Freeze the recipe response for this row. The skill check and the
-- shopping quantities must describe the very same recipe snapshot.
local function recipeInfo(spell,info)
    if info~=nil then return info end
    return ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",spell)) or false
end
local function nativeCeiling(info,spell)
    if type(info)~="table" or ns.Safe(info.recipeID)~=spell then return end
    local high=ns.Safe(info.maxTrivialLevel)
    if positive(high) then return high end
end
local function recipeProfession(spell)
    local profession=ns.Safe(ns.API.Call("C_TradeSkillUI","GetProfessionInfoByRecipeID",spell))
    if type(profession)=="table" then
        local parent=ns.Safe(profession.parentProfessionID)
        local line=positive(parent) and parent or ns.Safe(profession.professionID)
        if positive(line) then return line end
    end
end
function R.SkillWindow(step,profession,first,current,learned,cap,info)
    if not positive(current) then return false,"Check live skill" end
    if not positive(first) or not positive(step.last) or step.last<=first then return false,"Check skill range" end
    if first<current then return false,"Earlier skill range" end
    if cap and (current>=cap or step.last>cap) then return false,"Train next rank at "..cap end
    local spell=step.spell
    if excluded(spell) then return false,"Excluded from Forever" end
    info=recipeInfo(spell,info)
    local check=not step.polestar and profession=="Blacksmithing" and ns.Data.editorial.smith[step.first]
    if check then
        if check.spell~=spell or check.last~=step.last or check.crafts~=step.crafts then return false,"Check revised plan" end
        for id,n in pairs(check.materials) do
            if not step.materials or step.materials[id]~=n then return false,"Check revised quantities" end
        end
        for id in pairs(step.materials) do
            if not check.materials[id] then return false,"Check revised quantities" end
        end
    end
    local low,high
    local limits,index=ns.Data.recipeThresholds,ns.Data.reagentRecipeIndex
    if ns.Forever.BuildMatches(limits) and ns.Forever.BuildMatches(index) then
        for _,row in ipairs(limits.rows[spell] or {}) do
            local skill=index.skills[row[1]]
            if skill and skill.profession==profession then
                if high and (low~=row[2] or high~=row[3]) then return false,"Conflicting skill range" end
                low,high=row[2],row[3]
            end
        end
    end
    local live=ns.Data.distributionProfile
    local gain,unavailable,trivial=false,false,false
    if type(info)=="table" then
        local id=ns.Safe(info.recipeID)
        if (live or id) and id~=spell then return false,"Recipe mismatch" end
        unavailable=ns.Safe(info.disabled)==true or ns.Safe(info.isDummyRecipe)==true or ns.Safe(info.isRecraft)==true
        local ceiling=nativeCeiling(info,spell)
        if ceiling then high=high and math.min(high,ceiling) or ceiling end
        local difficulty=ns.Safe(info.relativeDifficulty)
        local levels=Enum and Enum.TradeskillRelativeDifficulty
        local ups=ns.Safe(info.numSkillUps)
        local canGain=ns.Safe(info.canSkillUp)
        trivial=canGain==false or ups~=nil and not positive(ups)
            or levels and levels.Trivial~=nil and difficulty==levels.Trivial
        gain=canGain==true or positive(ups) and levels and difficulty~=nil and
            (difficulty==levels.Optimal or difficulty==levels.Medium or difficulty==levels.Easy)
        if live or ns.Safe(info.learned)==false then learned=ns.Safe(info.learned)==true end
        local line=recipeProfession(spell)
        if line and (not index.skills[line] or index.skills[line].profession~=profession) then
            return false,"Profession mismatch"
        end
    elseif live then
        return false,"Check recipe access"
    end
    if high and first>=high then return false,"Trivial at "..high end
    if high and step.last>high then return false,"Only useful below "..high end
    local rank,level,problem=R.RequiredRank(spell,profession)
    if problem then return false,problem end
    if rank and current<rank then return false,(learned and "Requires skill " or "Train at skill ")..rank end
    if not learned then
        if positive(level) and (not ns.State.level or ns.State.level<level) then return false,"Trainer level "..level end
        if rank then return false,"Learn at skill "..rank end
        return false,learned==false and "Learn recipe first" or "Check recipe access"
    end
    if unavailable then return false,"Recipe unavailable" end
    if trivial then return false,"No skill gain" end
    -- Forever exposes canSkillUp for the current skill. A multi-rank
    -- projection also needs a known trivial threshold and profession cap.
    local currentOnly=gain and current==first and step.last==current+1
    if (live and not gain) or ((not high or live and not positive(cap)) and not currentOnly) then
        return false,"Skill gain unverified"
    end
    return true,first==current and "Current skill" or "Learned - future estimate"
end
function R.PlanMaterials(step,crafts,profession,info)
    local spell=step.spell
    info=recipeInfo(spell,info)
    local learned=recipeLearned(spell,info)
    if not positive(crafts) or not positive(step.crafts) then return nil,"Check craft count",learned end
    if excluded(spell) then
        if learned then ns.Forever.Conflict("Excluded recipe",spell,step,info) end
        return nil,"Excluded from Forever plan",learned
    end
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",spell,false))
    local output=type(schema)=="table" and ns.Safe(schema.outputItemID)
    local expected=ns.Data.recipeUnverifiedOutputs[spell]
    local schematicID=type(schema)=="table" and ns.Safe(schema.recipeID)
    local recipeID=type(info)=="table" and ns.Safe(info.recipeID)
    local result=type(schema)=="table" and ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeOutputItemData",spell))
    local item=type(result)=="table" and ns.Safe(result.itemID)
    local link=type(result)=="table" and ns.Safe(result.hyperlink)
    local linked=type(link)=="string" and tonumber(link:match("item:(%d+)"))
    if recipeID and recipeID~=spell or schematicID and schematicID~=spell or expected and output and output~=expected
        or linked and linked~=output or positive(item) and item~=output then
        ns.Forever.Conflict("Recipe identity",spell,step,{spell=recipeID,output=output})
        return nil,"Conflicting recipe identity",learned
    end
    if expected and (not learned or output~=expected) then return nil,"Output not verified",learned end
    local rows={}
    local slots=type(schema)=="table" and ns.Safe(schema.reagentSlotSchematics)
    if type(schema)=="table" then
        if (ns.Data.distributionProfile and schematicID~=spell) or ns.Safe(schema.isRecraft)==true then
            return nil,"Check recipe identity",learned
        end
        if type(slots)~="table" or #slots==0 then return nil,"Check required reagents",learned end
        local minimum,maximum=ns.Safe(schema.quantityMin),ns.Safe(schema.quantityMax)
        -- Direct enchants have no output item. Their own learned spell
        -- and matching schematic still establish the required reagents.
        local enchant=output==nil and profession=="Enchanting" and recipeID==spell and schematicID==spell
            and ns.Safe(info.isEnchantingRecipe)==true and not expected
        if not enchant and (not positive(output) or minimum and not positive(minimum) or maximum and not positive(maximum)
            or minimum and maximum and minimum>maximum) then return nil,"Check crafting output",learned end
        local recipe={spell=spell}
        native(recipe,output,schema)
        if not recipe.native then return nil,"Schematic changed",learned end
        local partial=recipe.materialIncomplete
        for _,slot in ipairs(recipe.materialGroups) do
            if not slot.optional then
                local id=slot.choices and slot.choices[1] and slot.choices[1].id
                if id and #slot.choices==1 and type(slot.count)=="number" and slot.count>0 then rows[id]=(rows[id] or 0)+slot.count*crafts
                else partial=true end
            end
        end
        if not next(rows) then return nil,"No fixed required reagents",learned end
        if partial then ns.Forever.Limit("Recipe alternatives, currencies or unknown quantities omitted") end
        local conflict=false
        for id in pairs(step.materials or {}) do
            if not rows[id] then conflict=true;ns.Forever.Conflict("Missing reagent",spell,id,rows) end
        end
        for id,total in pairs(rows) do
            local listed=step.materials and step.materials[id]
            if not listed or not step.crafts or listed*crafts~=total*step.crafts then conflict=true;ns.Forever.Conflict("Reagent "..id,spell,step,rows) end
        end
        return rows,partial and "Partial native list - check choices" or conflict and "Native quantities differ from guide" or "Native quantities",learned,partial
    end
    local batch,problem=ns.Forever.Batch(spell,profession)
    if batch==false then return nil,problem,learned end
    if batch then
        local conflict=false
        if not next(batch) then return nil,"Unknown materials",learned end
        for id,count in pairs(batch) do
            if not positive(id) or not positive(count) then return nil,"Check reagent counts",learned end
            rows[id]=count*crafts
            if not step.crafts or (step.materials or {})[id]~=count*step.crafts then
                conflict=true;ns.Forever.Conflict("Published quantities",spell,step.materials,batch)
            end
        end
        for id in pairs(step.materials or {}) do
            if not batch[id] then conflict=true;ns.Forever.Conflict("Published ingredients",spell,step.materials,batch) end
        end
        return rows,conflict and "Build quantities differ from guide" or "Forever recipe quantities - estimated crafts",learned
    end
    if not learned and ns.Forever.BuildMatches(ns.Data.reagentRecipeIndex) then
        return nil,"Recipe not matched to this build",learned
    end
    if not step.materials or not next(step.materials) or type(step.crafts)~="number" or step.crafts<=0 then return nil,"Unknown materials",learned end
    for id,total in pairs(step.materials) do
        if not positive(id) or not positive(total) then return nil,"Check reagent counts",learned end
        rows[id]=math.ceil(total*crafts/step.crafts)
    end
    ns.Forever.Limit("Unverified published estimates excluded from shopping")
    return rows,"Published estimate",learned,true
end
-- A plan's displayed recipe may still be useful for research when the
-- character cannot craft it. Only return verified ingredients to shopping.
function R.CraftStep(step,profession,start,current,cap)
    local first=math.max(start,step.first)
    local result={step=step,first=first,last=step.last,materials={},eligible=false}
    if not positive(step.spell) or not positive(step.crafts) or step.last<=first then
        result.basis="Check recipe and craft count"
        return result
    end
    local info=recipeInfo(step.spell)
    if ns.Data.distributionProfile then
        local high=nativeCeiling(info,step.spell)
        if high and high>first and positive(cap) and cap>first then
            result.last=math.min(step.last,high,cap)
        elseif current==first and current==start then
            result.single=true
            result.last=first+1
        end
    end
    local crafts=math.ceil(step.crafts*(result.last-first)/(step.last-step.first))
    if first==step.first and result.last==step.last and positive(step.prepare) then crafts=math.max(crafts,step.prepare) end
    if result.single then crafts=1 end
    local materials,basis,learned,partial=R.PlanMaterials(step,crafts,profession,info)
    result.crafts,result.learned,result.basis=crafts,learned,basis
    if not materials then result.why=basis;return result end
    result.materials=materials
    local window=step
    if result.last~=step.last then
        window={first=first,last=result.last,spell=step.spell,polestar=step.polestar}
    end
    result.eligible,result.why=R.SkillWindow(window,profession,first,current,learned,cap,info)
    if result.single and result.eligible then result.why="Craft once, then check skill" end
    if partial then result.eligible=false;result.why="Check reagents" end
    return result
end
function R.Shopping(steps)
    local totals={}
    for _,row in ipairs(steps) do
        if row.eligible then
            for id,n in pairs(row.materials) do totals[id]=(totals[id] or 0)+n end
        end
    end
    return totals
end
function R.Recipes(record)
    if excluded(record.recipeSpell) then return {} end
    if type(record.recipeSpell)~="number" then return {} end
    local recipe={spell=record.recipeSpell,materialGroups={}}
    native(recipe,record.id)
    local info=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",recipe.spell))
    recipe.name=type(info)=="table" and ns.Safe(info.name) or ns.Safe(ns.API.Call("C_Spell","GetSpellName",recipe.spell)) or "Recipe #"..recipe.spell
    recipe.learned=recipeLearned(recipe.spell,info)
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
    if type(name)~="string" or name=="" then
        local info=recipeInfo(spell)
        name=type(info)=="table" and ns.Safe(info.recipeID)==spell and ns.Safe(info.name)
    end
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
    if rows[1].yourVisit then return "Observed on this character - "..(rows[1].skill or profession or "Skill").." "..rows[1].rank end
    local ranks,old,seen={}, {}, {}
    for _,row in ipairs(rows) do
        local list=ns.Forever.BuildMatches(row) and ranks or old
        local key=(list==old and "past" or "current")..row.rank
        if not seen[key] then list[#list+1]=row.rank;seen[key]=true end
    end
    local current=#ranks>0
    if not current then ranks=old end
    table.sort(ranks)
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
    if index and index.native then
        if excluded(spell) then return end
        local info=recipeInfo(spell)
        if type(info)~="table" or ns.Safe(info.recipeID)~=spell then return end
        local line=recipeProfession(spell)
        if line and profession and line~=profession and (not index.skills[line] or index.skills[line].profession~=profession) then return end
        local high=nativeCeiling(info,spell)
        local level=ns.Safe(info.relativeDifficulty)
        local levels=Enum and Enum.TradeskillRelativeDifficulty
        local label
        if levels and level~=nil then
            if level==levels.Trivial then label="Trivial"
            elseif level==levels.Easy then label="Easy"
            elseif level==levels.Medium then label="Medium"
            elseif level==levels.Optimal then label="Optimal" end
        end
        if high then return label and (label.." - trivial at "..high) or "Trivial at "..high end
        if label then return label end
        if ns.Safe(info.learned)==true then
            local gain=ns.Safe(info.canSkillUp)
            if gain==true then return "Skill gain possible now" end
            if gain==false then return "No skill gain now" end
        end
        return
    end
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
    if found then return "Yellow at "..found[2]..", trivial at "..found[3] end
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
function R.ReagentDetails(spell,itemID)
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",spell,false))
    local slots=type(schema)=="table" and ns.Safe(schema.reagentSlotSchematics)
    local recipe=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",spell))
    local learned=recipeLearned(spell,recipe)
    local schemaID=type(schema)=="table" and ns.Safe(schema.recipeID)
    local infoID=type(recipe)=="table" and ns.Safe(recipe.recipeID)
    if schemaID and schemaID~=spell or infoID and infoID~=spell then
        ns.Forever.Conflict("Recipe identity",spell,spell,{schema=schemaID,info=infoID})
        return {uses={},outputUnverified=true}
    end
    local details={uses={},learned=learned,output=type(schema)=="table" and ns.Safe(schema.outputItemID)}
    local expected=ns.Data.recipeUnverifiedOutputs[spell]
    details.outputUnverified=expected and details.output~=expected
    if type(slots)~="table" then return details end
    for _,slot in ipairs(slots) do
        local reagents=type(ns.Safe(slot))=="table" and ns.Safe(slot.reagents)
        if type(reagents)=="table" then
            for _,reagent in ipairs(reagents) do if type(ns.Safe(reagent))=="table" and ns.Safe(reagent.itemID)==itemID then
                local quantity=ns.Safe(slot.quantityRequired)
                local variables=ns.Safe(slot.variableQuantities)
                if variables~=nil and (type(variables)~="table" or next(variables)) then quantity=nil end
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
    local references=index and index.references and index.references[itemID]
    if not listed and not references then return nil,0 end
    local active,hidden={},0
    for profession,spells in pairs(listed or {}) do
        local keep={}
        for _,spell in ipairs(spells) do
            local expected=ns.Data.recipeUnverifiedOutputs[spell]
            local confirmed=not expected and not excluded(spell) and (index.native or ns.Forever.BuildMatches(index))
            if expected then
                local details=R.ReagentDetails(spell,itemID)
                confirmed=not excluded(spell) and details.learned and details.output==expected and #details.uses>0
            end
            if not confirmed then hidden=hidden+1 end
            if confirmed or includeReferences then keep[#keep+1]=spell end
        end
        if #keep>0 then active[profession]=keep end
    end
    for profession,spells in pairs(references or {}) do
        local seen={}
        for _,spell in ipairs(active[profession] or {}) do seen[spell]=true end
        for spell in pairs(spells) do
            if not seen[spell] then
                hidden=hidden+1
                if includeReferences then
                    local rows=active[profession] or {}
                    rows[#rows+1]=spell
                    active[profession]=rows
                end
            end
        end
        if active[profession] then table.sort(active[profession]) end
    end
    return next(active) and active or nil,hidden
end
-- Only current session schematics enter the native material index. Trainer
-- lists supply spell IDs to ask about, never quantities or learned status.
local function collectRecipe(index,items,spell,skill)
    local info=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",spell))
    if type(info)~="table" or ns.Safe(info.recipeID)~=spell or not recipeLearned(spell,info) then return end
    local line=recipeProfession(spell)
    if line and line~=skill then return end
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",spell,false))
    if type(schema)~="table" or ns.Safe(schema.recipeID)~=spell then return end
    local slots=ns.Safe(schema.reagentSlotSchematics)
    if type(slots)~="table" then return end
    local name=index.skills[skill].profession
    local seen={}
    for _,slot in ipairs(slots) do
        local options=type(ns.Safe(slot))=="table" and ns.Safe(slot.reagents)
        if type(options)=="table" and positive(ns.Safe(slot.quantityRequired)) then
            for _,option in ipairs(options) do
                local id=type(ns.Safe(option))=="table" and ns.Safe(option.itemID)
                if positive(id) and not seen[id] then
                    seen[id]=true
                    local row=items[id] or {}
                    row[name]=row[name] or {}
                    row[name][#row[name]+1]=spell
                    items[id]=row
                end
            end
        end
    end
end
local scan
function R.RefreshNativeUses()
    local index=ns.Data.reagentRecipeIndex
    if not index or not index.native or not ns.API.Client().supported then return end
    local skills,queue={},{}
    local function candidate(spell,skill)
        if not positive(spell) or not index.skills[skill] then return end
        if skills[spell]==nil then queue[#queue+1]=spell;skills[spell]=skill
        elseif skills[spell]~=skill then skills[spell]=false end
    end
    for skill,rows in pairs(ns.Data.publishedProfessionPlans) do
        for _,step in ipairs(rows) do candidate(step.spell,skill) end
    end
    for spell,rows in pairs(ns.Data.trainerRanks.spells) do
        for _,row in ipairs(rows) do candidate(spell,row[2]) end
    end
    table.sort(queue)
    scan={items={},next=1,queue=queue,skills=skills}
    local function advance()
        local job=scan
        if not job then return end
        for i=job.next,math.min(job.next+19,#job.queue) do
            local spell=job.queue[i]
            if job.skills[spell] then collectRecipe(index,job.items,spell,job.skills[spell]) end
        end
        job.next=job.next+20
        if job.next<=#job.queue then ns.After("recipeIndex",advance,.04);return end
        index.items=job.items
        scan=nil
        ns.Emit("PROFESSION_DATA_CHANGED")
    end
    ns.After("recipeIndex",advance,.05)
end
for _,event in ipairs({"SPELLS_CHANGED","SKILL_LINES_CHANGED","TRADE_SKILL_SHOW","TRADE_SKILL_CLOSE","TRADE_SKILL_LIST_UPDATE","NEW_RECIPE_LEARNED"}) do
    ns.On(event,function()
        learnedRecipes={};personalUses={}
        local index=ns.Data.reagentRecipeIndex
        if index and index.native then
            scan=nil
            if event=="SPELLS_CHANGED" or event=="SKILL_LINES_CHANGED" then index.items={} end
            if event~="TRADE_SKILL_CLOSE" then ns.After("recipeRebuild",R.RefreshNativeUses,.4) end
        end
        ns.Emit("PROFESSION_DATA_CHANGED")
    end)
end
function R.AppendReagentUses(tooltip,item)
    if tooltip.tkReagentUses==item.id then return end
    tooltip.tkReagentUses=item.id
    local uses=R.ReagentUses(item.id)
    if not uses then return end
    local professions={}
    for name in pairs(uses) do professions[#professions+1]=name end
    table.sort(professions)
    local expanded=ns.TooltipDetails()
    local summary=table.concat(professions,", ",1,expanded and #professions or math.min(#professions,2))
    if not expanded and #professions>2 then summary=summary.." and others" end
    tooltip:AddLine("Used in "..summary,.62,.86,1,true)
    local name=professions[1]
    local first=name and uses[name][1]
    if first then
        local rank=R.RequiredRank(first,name)
        local label=R.RecipeName(first)
        if not label:match("^Recipe #") then
            tooltip:AddLine(label.." - "..name..(rank and " "..rank or ""),.78,.79,.73,true)
        end
    end
    if not expanded then return end
    local vendor=ns.Market.Vendor(item.id)
    if vendor then tooltip:AddLine(vendor,.85,.81,.65,true) end

    -- Only inspect learned recipes on request. Full lists and trainer
    -- requirements belong in Professions, including uncertain references.
    local recipes=personalUses[item.id]
    if not recipes then
        recipes={}
        local seen={}
        for _,name in ipairs(professions) do
            for _,spell in ipairs(uses[name]) do
                if not seen[spell] and recipeLearned(spell,ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",spell))) then
                    seen[spell]=true
                    recipes[#recipes+1]=spell
                    if #recipes==3 then break end
                end
            end
            if #recipes==3 then break end
        end
        if #recipes>0 then personalUses[item.id]=recipes end
    end
    for _,spell in ipairs(recipes) do
        local label=R.RecipeName(spell)
        if not label:match("^Recipe #") then tooltip:AddLine("Learned - "..label,.43,1,.55,true) end
    end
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

-- Margin uses the whole batch (including owned materials) and only
-- fixed native output. No assumptions about procs, fees or fill depth.
function R.CraftMargin(row)
    if not row.eligible or not row.materials or not next(row.materials) or type(row[3])~="number" or not row.basis or not row.basis:find("^Native") then return end
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",row.step.spell,false))
    if type(schema)~="table" then return end
    local id,n=ns.Safe(schema.outputItemID),ns.Safe(schema.quantityMin)
    if not positive(id) or not positive(n) or ns.Safe(schema.quantityMax)~=n then return end
    local recipeID=ns.Safe(schema.recipeID)
    if recipeID and recipeID~=row.step.spell then return end
    local price=ns.Market.Quote({itemID=id})
    local cost=ns.Market.MaterialCost(row.materials)
    if price and cost then return price*n*row[3]-cost end
end
