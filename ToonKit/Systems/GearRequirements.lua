local addonName, ns = ...
local R={};ns.GearRequirements=R
local function excluded(spell)
    local _,_,blocked=ns.Forever.Recipe(spell)
    return blocked
end
local function positive(n)
    return type(n)=="number" and n>0 and n<math.huge and n==math.floor(n)
end
-- TradeSkillUI can describe a linked character, a guild member or an NPC.
-- Never attribute their learned flag or crafting access to this character.
local external={"IsTradeSkillLinked","IsTradeSkillGuild","IsTradeSkillGuildMember","IsNPCCrafting","IsRuneforging"}
local changing
local function ownRecipes()
    if changing or not ns.API.Client().supported then return false end
    for _,method in ipairs(external) do
        local value=ns.API.Call("C_TradeSkillUI",method)
        if ns.Safe(value,false)==true or type(issecretvalue)=="function" and issecretvalue(value)
            or ns.API.errors and ns.API.errors["C_TradeSkillUI."..method] then return false end
    end
    return true
end
R.OwnRecipes=ownRecipes
local session,outputs,scanned={},{},{}
local function recipeLearned(spell,info)
    -- A known teaching spell does not establish a learned recipe.
    if type(info)=="table" and ns.Safe(info.recipeID)==spell then
        local known=ns.Safe(info.learned)
        if type(known)=="boolean" then return known end
    end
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
    local minimum,level,earlier
    local build=tonumber(ns.API.Client().build)
    for _,row in ipairs(R.TrainerLocations(rows)) do
        if ns.Forever.BuildMatches(row) then
            if positive(row.rank) and (not minimum or row.rank<minimum) then minimum,level=row.rank,row.level end
        elseif positive(row.rank) and build and (tonumber(row.build) or build)<build then
            if earlier==nil then earlier=row.rank
            elseif earlier~=row.rank then earlier=false end
        end
    end
    if rows.altConflict then
        ns.Forever.Conflict("Trainer requirement",spell,minimum,rows)
        return nil,nil,"Check trainer rank conflict"
    end
    -- Fourth return is a display hint only. It never satisfies training checks.
    return minimum,level,nil,earlier or nil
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
    if not ownRecipes() then return false,"Open your own profession" end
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
    if not ownRecipes() then return nil,"Open your own profession" end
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
-- The bag view and profession skill can change while the player reviews
-- the list. Only save the same shortages the player was shown.
function R.ShoppingCurrent(guide,steps,start,expected)
    local _,current,cap=professionSkill(guide.id)
    if not positive(current) or not ownRecipes() then return false end
    local totals={}
    for _,row in ipairs(steps) do
        if row.eligible then
            local fresh=R.CraftStep(row.step,guide.name,start,current,cap)
            if not fresh.eligible or fresh.crafts~=row.crafts or fresh.last~=row.last then return false end
            for id,n in pairs(fresh.materials) do totals[id]=(totals[id] or 0)+n end
        end
    end
    for id,n in pairs(expected) do
        if not totals[id] or not positive(n) then return false end
        local have=0
        if C_Item and type(C_Item.GetItemCount)=="function" then
            have=ns.Safe(ns.API.Call("C_Item","GetItemCount",id,false,false,false,false))
            if have~=0 and not positive(have) then return false end
        else
            if type(ns.State.bags)~="table" then return false end
            for _,item in ipairs(ns.State.bags) do
                if item.id==id then
                    if not item.countKnown or not positive(item.count) then return false end
                    have=have+item.count
                end
            end
        end
        if totals[id]-have~=n then return false end
    end
    return next(expected)~=nil
end
function R.Recipes(record)
    if excluded(record.recipeSpell) or not ownRecipes() then return {} end
    if type(record.recipeSpell)~="number" then return {} end
    local recipe={spell=record.recipeSpell,materialGroups={}}
    native(recipe,record.id)
    local info=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeInfo",recipe.spell))
    recipe.name=type(info)=="table" and ns.Safe(info.name) or ns.Safe(ns.API.Call("C_Spell","GetSpellName",recipe.spell)) or "Recipe #"..recipe.spell
    recipe.learned=recipeLearned(recipe.spell,info)
    return {recipe}
end
function R.Material(row,awaiting)
    local parts={}
    for _,choice in ipairs(row.choices) do
        if choice.id then
            local info=ns.API.Item(choice.id,true);local owned=ns.Safe(ns.API.Call("C_Item","GetItemCount",choice.id,false,false,false,false))
            if awaiting and not (info and info.link) then awaiting[choice.id]=true end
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
    local name=session[spell] and session[spell].name or ns.Safe(ns.API.Call("C_Spell","GetSpellName",spell))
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
        if excluded(spell) or not ownRecipes() then return end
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
-- Both panes and the background lookup use the same item/slot identity.
-- A variable quantity is still an observed use, never a fixed shopping cost.
local function readSchematic(spell,skill,info)
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",spell,false))
    if type(schema)~="table" then return end
    if ns.Safe(schema.recipeID)~=spell or ns.Safe(schema.isRecraft)==true then return false end
    local slots=ns.Safe(schema.reagentSlotSchematics)
    if type(slots)~="table" or not next(slots) then return end
    local output=ns.Safe(schema.outputItemID)
    local name=type(info)=="table" and ns.Safe(info.name)
    local record={skill=skill,learned=recipeLearned(spell,info),items={},
        name=type(name)=="string" and name~="" and name or nil,output=positive(output) and output or nil}
    local amount=ns.Safe(schema.quantityMin)
    local fixed=record.learned and record.output and positive(amount) and ns.Safe(schema.quantityMax)==amount and {}
    for _,slot in ipairs(slots) do
        if type(ns.Safe(slot))~="table" then return end
        local reagents=ns.Safe(slot.reagents)
        local variables=ns.Safe(slot.variableQuantities)
        if type(reagents)~="table" or variables~=nil and type(variables)~="table" then return end
        local quantity=ns.Safe(slot.quantityRequired)
        local variable=variables and next(variables)~=nil
        local choices={}
        local function add(reagent)
            local id=type(ns.Safe(reagent))=="table" and ns.Safe(reagent.itemID)
            if positive(id) then choices[id]=true end
        end
        for _,reagent in ipairs(reagents) do add(reagent) end
        if variable then
            for _,choice in ipairs(variables) do
                if type(ns.Safe(choice))=="table" then add(choice.reagent) end
            end
        end
        local required=ns.Safe(slot.required)
        local alternatives=#reagents>1 or variable and #variables>1
        if fixed and required~=false then
            local input=next(choices)
            if required~=true or variable or #reagents~=1 or not input or not positive(quantity)
                or ns.Safe(reagents[1].currencyID) then fixed=nil
            else fixed[input]=(fixed[input] or 0)+quantity end
        end
        if positive(quantity) or variable or required==false then
            for id in pairs(choices) do
                local uses=record.items[id] or {}
                uses[#uses+1]={required=required,quantity=not variable and positive(quantity) and quantity or nil,
                    alternatives=alternatives,variable=variable}
                record.items[id]=uses
            end
        end
    end
    local expected=(ns.Data.recipeUnverifiedOutputs or {})[spell]
    if fixed and next(fixed) and (not expected or expected==record.output) and not excluded(spell) then
        record.fixed,record.yield=fixed,amount
    end
    if next(record.items) then return record end
end
function R.ReagentDetails(spell,itemID,profession)
    local details={uses={}}
    if not positive(spell) or not positive(itemID) or excluded(spell) then return details end
    local record=session[spell]
    if ownRecipes() then
        local info=recipeInfo(spell)
        local skill=recipeProfession(spell)
        local line=skill and ns.Data.reagentRecipeIndex.skills[skill]
        if info and (type(info)~="table" or ns.Safe(info.recipeID)~=spell)
            or skill and profession and (not line or line.profession~=profession) then
            details.outputUnverified=true;return details
        end
        local fresh=readSchematic(spell,skill,info)
        if fresh==false then
            ns.Forever.Conflict("Recipe identity",spell,spell,"Schematic mismatch")
            details.outputUnverified=true;return details
        end
        if fresh then record=fresh end
        details.learned=recipeLearned(spell,info)
    end
    if not record then return details end
    local line=record.skill and ns.Data.reagentRecipeIndex.skills[record.skill]
    if line and profession and line.profession~=profession then details.outputUnverified=true;return details end
    if details.learned==nil then details.learned=record.learned end
    details.ingredients=record.items
    details.output=record.output
    details.uses=record.items[itemID] or {}
    details.absent=#details.uses==0
    local expected=ns.Data.recipeUnverifiedOutputs[spell]
    details.outputUnverified=expected and details.output~=expected
    return details
end
-- Keep the default API limited to confirmed uses. Informational views opt
-- into references and display their origin separately from learned recipes.
function R.HasMaterial(itemID)
    local index=ns.Data.reagentRecipeIndex
    return index and positive(itemID) and (index.items[itemID] or index.schematics and index.schematics[itemID]
        or index.references and index.references[itemID])~=nil
end
function R.MaterialName(id,info)
    local catalog=ns.Data.reagentRecipeIndex
    local name=info and ns.Safe(info.name)
    if type(name)=="string" and name~="" then return name end
    local listed=catalog and catalog.materialNames and catalog.materialNames[id]
    if type(listed)=="string" and listed~="" then return listed end
    return "Item #"..id
end
-- Empty search stays bag-first. A typed name can also find an item that
-- isn't carried. Do not issue hundreds of native item loads while typing.
function R.FindMaterials(query)
    local items,seen={},{}
    local index=ns.Data.reagentRecipeIndex
    query=(query or ""):lower()
    local function consider(id,info,carried)
        if not positive(id) or seen[id] then return end
        local name=R.MaterialName(id,info)
        local alias=index.materialNames and index.materialNames[id]
        if not name:lower():find(query,1,true) and not (alias and alias:lower():find(query,1,true)) then return end
        items[#items+1]={id=id,name=name,carried=carried,exact=name:lower()==query or (alias or ""):lower()==query}
        seen[id]=true
    end
    for _,item in ipairs(ns.State.bags or {}) do
        local info=item.info
        if R.HasMaterial(item.id) or info and (info.reagent or info.classID==7) then consider(item.id,info,true) end
    end
    if query~="" then
        local function lookup(source)
            for id in pairs(source or {}) do
                local cache=ns.API.itemCache and ns.API.itemCache[id]
                consider(id,cache and cache.info,false)
            end
        end
        lookup(index.references);lookup(index.items);lookup(index.schematics)
    end
    table.sort(items,function(a,b)
        if a.exact~=b.exact then return a.exact end
        if a.carried~=b.carried then return a.carried end
        if a.name~=b.name then return a.name<b.name end
        return a.id<b.id
    end)
    return items
end
function R.ReagentUses(itemID,includeReferences)
    if not R.HasMaterial(itemID) then return nil,0 end
    local index=ns.Data.reagentRecipeIndex
    local active,hidden,origin={},0,{}
    local function add(profession,spell,source,confirmed)
        if excluded(spell) then return end
        local seen=origin[profession] or {}
        if seen[spell] then return end
        seen[spell]=source
        origin[profession]=seen
        if not confirmed then
            hidden=hidden+1
            if not includeReferences then return end
        end
        local rows=active[profession] or {}
        rows[#rows+1]=spell
        active[profession]=rows
    end
    for profession,spells in pairs(index.items[itemID] or {}) do
        for _,spell in ipairs(spells) do
            local expected=ns.Data.recipeUnverifiedOutputs[spell]
            local confirmed=index.native or ns.Forever.BuildMatches(index)
            if expected then
                local details=R.ReagentDetails(spell,itemID)
                confirmed=details.learned and details.output==expected and #details.uses>0
            end
            add(profession,spell,confirmed and (index.native and "Learned" or "Catalog") or "Reference",confirmed)
        end
    end
    for profession,spells in pairs(index.schematics and index.schematics[itemID] or {}) do
        for _,spell in ipairs(spells) do add(profession,spell,"Client recipe",false) end
    end
    for profession,spells in pairs(index.references and index.references[itemID] or {}) do
        for spell,label in pairs(spells) do
            local native=session[spell]
            local source=label==true and "Guide" or label
            if native and (not native.items[itemID] or index.skills[native.skill].profession~=profession) then
                source="Reference"
            end
            if label then add(profession,spell,source,false) end
        end
    end
    for _,rows in pairs(active) do table.sort(rows) end
    return next(active) and active or nil,hidden,origin
end
-- A profession window can expose only its own recipes. Keep earlier
-- observations from the same character/session when switching professions.
-- A learned flag still requires an exact player-owned recipe response.
local scan
local learnedIDs={}
local catalogByLine
local function collectRecipe(index,job,spell)
    local info=recipeInfo(spell)
    if type(info)~="table" then
        local prior=scanned[spell]
        if prior and C_TradeSkillUI and prior.skill~=job.base then
            job.scanned[spell]=prior
            return session[spell]
        end
        return
    end
    if ns.Safe(info.recipeID)~=spell or ns.Safe(info.isDummyRecipe)==true or ns.Safe(info.isRecraft)==true then return end
    local line=recipeProfession(spell)
    local source=job.skills[spell]
    if line and source and line~=source then return end
    local skill=line or source
    if not index.skills[skill] then return end
    -- The recipe picker also needs recipes with no readable reagent slots.
    -- Keep them out of the material and craft-output indexes.
    local record=readSchematic(spell,skill,info)
    if record~=false then
        local name=ns.Safe(info.name)
        job.scanned[spell]=record or {skill=skill,learned=recipeLearned(spell,info),
            name=type(name)=="string" and name~="" and name or nil}
    end
    return record
end
local function stageRecipe(job,spell,record)
    if not record then return end
    job.records[spell]=record
    if record.fixed then
        local recipes=job.outputs[record.output] or {}
        recipes[spell]=record
        job.outputs[record.output]=recipes
    end
    local items=record.learned and job.items or job.schematics
    local name=job.index.skills[record.skill].profession
    for id in pairs(record.items) do
        local row=items[id] or {}
        row[name]=row[name] or {}
        row[name][#row[name]+1]=spell
        items[id]=row
    end
end
local function finishScan(job)
    scan=nil
    if not job or job.next==1 then return end
    -- If the window closes before the queue finishes, retain the recipes
    -- already read. Carry forward prior records only for untouched IDs.
    for i=job.next,#job.queue do
        local id=job.queue[i]
        job.scanned[id]=scanned[id]
        stageRecipe(job,id,session[id])
    end
    session,job.index.items,job.index.schematics=job.records,job.items,job.schematics
    outputs,scanned=job.outputs,job.scanned
end
function R.ScannedRecipes()
    return scanned
end
function R.CraftOutputs(id)
    if id then return outputs[id] end
    return outputs
end
local function advance()
    local job=scan
    if not job then return end
    if not ownRecipes() then scan=nil;return end
    local index=job.index
    for i=job.next,math.min(job.next+19,#job.queue) do
        local spell=job.queue[i]
        stageRecipe(job,spell,collectRecipe(index,job,spell))
    end
    if scan~=job then return end
    job.next=job.next+20
    if job.next<=#job.queue then ns.After("recipeIndex",advance,.04);return end
    -- Publish both halves together. Tooltip reads never see a partial scan.
    finishScan(job)
    ns.Emit("PROFESSION_DATA_CHANGED")
    if job.dirty then ns.After("recipeRebuild",R.RefreshNativeUses,.4) end
end
function R.RefreshNativeUses()
    local index=ns.Data.reagentRecipeIndex
    if not index or not index.native then return end
    if not ownRecipes() then scan=nil;return end
    if scan then scan.dirty=true;return end
    local skills,queue,seen={},{},{}
    local function candidate(spell,skill)
        if not positive(spell) or excluded(spell) then return end
        if not seen[spell] then queue[#queue+1]=spell;seen[spell]=true end
        if skill and index.skills[skill] then
            if skills[spell]==nil then skills[spell]=skill
            elseif skills[spell]~=skill then skills[spell]=false end
        end
    end
    local function discover(list,skill)
        if type(ns.Safe(list))~="table" then return end
        for _,spell in ipairs(list) do candidate(ns.Safe(spell),skill) end
    end
    local base=ns.Safe(ns.API.Call("C_TradeSkillUI","GetBaseProfessionInfo"))
    base=type(base)=="table" and ns.Safe(base.professionID) or nil
    if not index.skills[base] then base=nil end
    -- Prioritize the visible list, including drops and trainer exceptions.
    -- Never change the player's filters to obtain additional recipe IDs.
    for id in pairs(learnedIDs) do candidate(id) end
    discover(ns.API.Call("C_TradeSkillUI","GetFilteredRecipeIDs"),base)
    discover(ns.API.Call("C_TradeSkillUI","GetAllRecipeIDs"))
    local lines=ns.Safe(ns.API.Call("C_TradeSkillUI","GetAllProfessionTradeSkillLines"))
    if type(lines)=="table" then
        for _,id in ipairs(lines) do
            local line=ns.Safe(id)
            if index.skills[line] then discover(ns.API.Call("C_TradeSkillUI","GetProfessionSpells",line),line) end
        end
    end
    if base and index.catalogSkills then
        -- An earlier catalog supplies spell IDs to probe only for the
        -- open profession. A live match is still required for each ID.
        if not catalogByLine then
            catalogByLine={}
            for spell,line in pairs(index.catalogSkills) do
                local list=catalogByLine[line] or {}
                list[#list+1]=spell;catalogByLine[line]=list
            end
        end
        discover(catalogByLine[base])
    end
    for spell,record in pairs(scanned) do candidate(spell,record.skill) end
    for line,rows in pairs(ns.Data.publishedProfessionPlans) do
        for _,step in ipairs(rows) do candidate(step.spell,line) end
    end
    for spell,skill in pairs(index.guideSkills or {}) do candidate(spell,skill) end
    for spell,rows in pairs(ns.Data.trainerRanks.spells) do
        for _,row in ipairs(rows) do candidate(spell,row[2]) end
    end
    scan={items={},schematics={},records={},outputs={},scanned={},next=1,queue=queue,skills=skills,index=index,base=base}
    ns.After("recipeIndex",advance,.05)
end
for _,event in ipairs({"PLAYER_LOGIN","SPELLS_CHANGED","SKILL_LINES_CHANGED","TRADE_SKILL_SHOW","TRADE_SKILL_CLOSE",
    "TRADE_SKILL_DATA_SOURCE_CHANGING","TRADE_SKILL_DATA_SOURCE_CHANGED","TRADE_SKILL_LIST_UPDATE","NEW_RECIPE_LEARNED"}) do
    ns.On(event,function(recipe)
        local index=ns.Data.reagentRecipeIndex
        if index and index.native then
            if event=="TRADE_SKILL_DATA_SOURCE_CHANGING" then changing=true;finishScan(scan);return end
            if event=="TRADE_SKILL_SHOW" or event=="TRADE_SKILL_DATA_SOURCE_CHANGED" or event=="TRADE_SKILL_CLOSE" then
                changing=nil;finishScan(scan)
            elseif event=="SPELLS_CHANGED" or event=="SKILL_LINES_CHANGED" or event=="PLAYER_LOGIN" then
                scan=nil
                session,outputs,scanned,index.items,index.schematics={},{},{},{},{}
            elseif event=="NEW_RECIPE_LEARNED" and positive(ns.Safe(recipe)) then learnedIDs[recipe]=true end
            if event~="TRADE_SKILL_CLOSE" then ns.After("recipeRebuild",R.RefreshNativeUses,.25) end
        end
        ns.Emit("PROFESSION_DATA_CHANGED")
    end)
end
-- Build browser rows from the same lookup used for tooltips. Never enqueue
-- the whole item catalog or ask for a live schematic per search result.
-- Tools can be required without being consumed. Resolve an exact name only
-- against the earlier Forever tool field. Never count one as a reagent.
local toolIndex
local function toolCatalog(index)
    if toolIndex then return toolIndex end
    toolIndex={}
    for spell,notes in pairs(index.craftNotes or {}) do
        if notes.tools then
            for name in notes.tools:gmatch("[^,]+") do
                name=name:match("^%s*(.-)%s*$"):lower()
                toolIndex[name]=toolIndex[name] or {}
                table.insert(toolIndex[name],spell)
            end
        end
    end
    for _,spells in pairs(toolIndex) do table.sort(spells) end
    return toolIndex
end
function R.MaterialBrowser(record)
    local index=ns.Data.reagentRecipeIndex
    local text=(record.query or ""):lower()
    local target=tonumber(text:match("^%d+$") or text:match("|hitem:(%d+)") or text:match("^item:(%d+)"))
    local scope=record.scope or "all"
    local bag,rows,ids,my={},{},{},{}
    local tools=toolCatalog(index)
    for _,item in ipairs(ns.State.bags or {}) do
        if positive(item.id) then
            local slot=bag[item.id] or {count=0}
            if positive(item.count) then slot.count=slot.count+item.count else slot.partial=true end
            slot.info=item.info or slot.info
            slot.quest=item.quest and ns.Safe(item.quest.isQuestItem)==true or slot.quest
            slot.quality=item.quality or slot.quality
            bag[item.id]=slot
            if R.HasMaterial(item.id) or slot.quest or tools[R.MaterialName(item.id,slot.info):lower()] or slot.info and (slot.info.reagent or slot.info.classID==7) then ids[item.id]=true end
        end
    end
    if target and target>0 and target<=2147483647 then ids[target]=true end
    if scope~="bags" and scope~="other" then
        for id in pairs(index.references) do ids[id]=true end
        for id in pairs(index.items) do ids[id]=true end
        for id in pairs(index.schematics or {}) do ids[id]=true end
    end
    if scope=="mine" then
        for line,meta in pairs(index.skills) do
            local _,rank=R.ProfessionSkill(line)
            if rank then my[meta.profession]=true end
        end
    end
    local function match(spell,profession,source)
        if record.filterProfession and record.filterProfession~="any" and profession~=record.filterProfession then return false end
        if scope=="mine" and not my[profession] then return false end
        if record.knowledge=="known" and source~="Learned" then return false end
        if record.knowledge=="unknown" and not (source=="Client recipe" and session[spell] and session[spell].learned==false) then return false end
        if record.minSkill or record.maxSkill then
            local observed=index.craftNotes and index.craftNotes[spell]
            local skill=observed and observed.skill
            if not skill or skill<(record.minSkill or 1) or skill>(record.maxSkill or 300) then return false end
        end
        return true
    end
    for id in pairs(ids) do
        local held=bag[id]
        local cache=ns.API.itemCache and ns.API.itemCache[id]
        local info=held and held.info or cache and cache.info
        local name=R.MaterialName(id,info)
        local alias=index.materialNames and index.materialNames[id] or ""
        if (scope~="bags" or held) and (id==target or not target and
            (name:lower():find(text,1,true) or alias:lower():find(text,1,true))) then
            local uses,_,origins=R.ReagentUses(id,true)
            local groups,professions,known,total={},{},0,0
            for profession,spells in pairs(uses or {}) do
                for _,spell in ipairs(spells) do
                    local source=origins[profession][spell]
                    if match(spell,profession,source) then
                        if not groups[profession] then
                            groups[profession]={};professions[#professions+1]=profession
                        end
                        table.insert(groups[profession],spell)
                        total=total+1
                        if source=="Learned" then known=known+1 end
                    end
                end
            end
            local other=not uses and not record.minSkill and not record.maxSkill and scope~="mine"
                and (not record.filterProfession or record.filterProfession=="any")
                and (not record.knowledge or record.knowledge=="all")
            if total>0 and scope~="other" or other and (held or target) then
                table.sort(professions)
                local equipment=tools[name:lower()]
                local kind=held and held.quest and "Quest item" or total>0 and "Material" or equipment and "Crafting tool" or "Other item"
                local count=held and (held.partial and "?" or held.count) or 0
                local sub=total>0 and (table.concat(professions,", ").."  -  "..total.." uses"..(known>0 and " / "..known.." known" or ""))
                    or equipment and ("Crafting tool - "..#equipment.." recipe references") or kind.." - no indexed recipe"
                rows[#rows+1]={id=id,value=id,name=name,carried=held~=nil,count=count,kind=kind,
                    exact=target==id or text~="" and (name:lower()==text or alias:lower()==text),
                    label=name.."  x"..count,subtitle=sub,iconSize=27,material=id,
                    quality=held and held.quality or info and info.quality,icon=info and info.icon,
                    uses=groups,origins=origins,known=known,total=total,toolRecipes=equipment}
            end
        end
    end
    table.sort(rows,function(a,b)
        if a.exact~=b.exact then return a.exact end
        if (a.total>0)~=(b.total>0) then return a.total>0 end
        if a.carried~=b.carried then return a.carried end
        if (a.known>0)~=(b.known>0) then return a.known>0 end
        if a.name~=b.name then return a.name<b.name end
        return a.id<b.id
    end)
    return rows
end

local priority={Learned=1,["Client recipe"]=2,Guide=3,Catalog=4,["Quest craft"]=5,Unconfirmed=6,Reference=7}
function R.MaterialPriority(source) return priority[source] or 8 end
function R.MaterialSource(source,expanded)
    if source=="Reference" then return "Unverified" end
    local build=ns.Data.reagentRecipeIndex.catalogBuild
    if source=="Catalog" and expanded and build then return "Catalog "..build end
    return source
end
function R.AppendReagentUses(tooltip,item)
    local id=item.id
    if tooltip.tkReagentUses==id then return end
    local uses,_,origin=R.ReagentUses(id,true)
    if not uses then return end
    tooltip.tkReagentUses=id
    local professions,examples={},{}
    for name,spells in pairs(uses) do
        professions[#professions+1]=name
        for _,spell in ipairs(spells) do
            examples[#examples+1]={name=name,spell=spell,source=origin[name][spell]}
        end
    end
    table.sort(professions)
    table.sort(examples,function(a,b)
        if a.source~=b.source then return R.MaterialPriority(a.source)<R.MaterialPriority(b.source) end
        if a.name~=b.name then return a.name<b.name end
        return a.spell<b.spell
    end)
    local expanded=ns.TooltipDetails()
    local source=examples[1].source
    local title=source=="Guide" and "Guide uses" or source=="Catalog" and "Catalog uses" or "Crafting uses"
    tooltip:AddLine(title.." - "..table.concat(professions,", "),.62,.86,1,true)
    local limit=expanded and 5 or 1
    for i=1,math.min(limit,#examples) do
        local row=examples[i]
        local label=R.MaterialSource(row.source,expanded).." - "..R.RecipeName(row.spell)
        if expanded then
            local rank,_,conflict,earlier=R.RequiredRank(row.spell,row.name)
            local skill=rank and (" "..rank) or earlier and (" (earlier skill "..earlier..")")
                or (conflict and " (rank conflict)" or "")
            label=label.." - "..row.name..skill
        elseif #examples>1 then label=label.."  (Shift for more)" end
        if row.source=="Learned" then tooltip:AddLine(label,.43,1,.55,true)
        else tooltip:AddLine(label,.92,.84,.64,true) end
    end
    if expanded then
        local vendor=ns.Market.Vendor(id)
        if vendor then tooltip:AddLine(vendor,.85,.81,.65,true) end
        if #examples>limit then tooltip:AddLine("More in Professions > Crafting Materials",.69,.74,.79,true) end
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
    if not row.eligible or not row.materials or not next(row.materials) or not positive(row[3])
        or not row.basis or not row.basis:find("^Native") or not ownRecipes() then return end
    local schema=ns.Safe(ns.API.Call("C_TradeSkillUI","GetRecipeSchematic",row.step.spell,false))
    if type(schema)~="table" then return end
    local id,n=ns.Safe(schema.outputItemID),ns.Safe(schema.quantityMin)
    if not positive(id) or not positive(n) or ns.Safe(schema.quantityMax)~=n then return end
    local recipeID=ns.Safe(schema.recipeID)
    if recipeID~=row.step.spell or ns.Safe(schema.isRecraft)==true then return end
    local price=ns.Market.Quote({itemID=id})
    local cost=ns.Market.MaterialCost(row.materials)
    if price and cost then return price*n*row[3]-cost end
end
