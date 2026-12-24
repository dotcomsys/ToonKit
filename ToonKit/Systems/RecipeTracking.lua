local addonName, ns = ...
local T={};ns.RecipeTracking=T
local R=ns.GearRequirements
local function number(n,min)
    return type(n)=="number" and n>=(min or 1) and n<math.huge and n==math.floor(n)
end
local function label(v)
    v=ns.Safe(v)
    if type(v)=="string" and v~="" then return v end
end
local function api(method,...)
    return ns.Safe(ns.API.Call("C_TradeSkillUI",method,...))
end
local function hidden(value)
    return type(issecretvalue)=="function" and issecretvalue(value)
end

-- The game owns its watches. Only explicit ToonKit pins are saved.
-- An unavailable native list must not be interpreted as an empty one.
local owner,native,dirty
local function watches(eventID,tracked)
    if owner~=ns.char then
        owner=ns.char;dirty=true
        native={[false]={},[true]={}}
    end
    if (dirty or eventID) and R.OwnRecipes() then
        dirty=false
        for _,recraft in ipairs({false,true}) do
            local ids=api("GetRecipesTracked",recraft)
            local nextList
            if type(ids)=="table" then
                nextList={}
                for _,value in ipairs(ids) do
                    local id=ns.Safe(value)
                    if not number(id) then nextList=nil;break end
                    nextList[id]=native[recraft][id] or {}
                end
            end
            if nextList then native[recraft]=nextList
            elseif eventID then
                -- The event has no recraft flag. If neither read is available,
                -- only interpret it as a normal craft.
                local active=api("IsRecipeTracked",eventID,recraft)
                if active==nil and not recraft then active=tracked end
                if type(active)=="boolean" then
                    native[recraft][eventID]=active and (native[recraft][eventID] or {}) or nil
                end
            end
        end
    end
    return type(owner.recipePins)=="table" and owner.recipePins or nil
end
function T.IsTracked(id,recraft)
    if not ns.char or not number(ns.Safe(id)) then return false end
    local pins=watches()
    return native[recraft==true][id]~=nil or not recraft and pins~=nil and type(pins[id])=="table"
end

-- One craft, fixed required items only. A choice is not an instruction
-- to gather every option. Unknown counts stay unknown, including sums.
local function inputs(slots)
    local needs,partial={}
    for _,raw in ipairs(slots) do
        local slot=ns.Safe(raw)
        local required=type(slot)=="table" and ns.Safe(slot.required)
        if type(slot)~="table" or type(required)~="boolean" then partial=true
        elseif required then
            local choices=ns.Safe(slot.reagents)
            local option=type(choices)=="table" and #choices==1 and ns.Safe(choices[1])
            local item=type(option)=="table" and ns.Safe(option.itemID)
            local variable=ns.Safe(slot.variableQuantities,false)
            local amount=ns.Safe(slot.quantityRequired)
            if not number(item) or hidden(option.currencyID) or ns.Safe(option.currencyID)
                or hidden(slot.variableQuantities) or type(variable)=="table" and #variable>1 then partial=true
            elseif not number(amount) or variable and (type(variable)~="table" or next(variable)) then
                needs[item]=false;partial=true
            elseif needs[item]~=false then needs[item]=(needs[item] or 0)+amount end
        end
    end
    return needs,partial and "Check choices and quantities in your profession." or nil
end

-- Catalog links establish uses only. They carry no verified quantities.
local references
local function catalog(id,profession)
    if not references then
        references={}
        for item,groups in pairs(ns.Data.reagentRecipeIndex.references) do
            for name,spells in pairs(groups) do
                for spell in pairs(spells) do
                    local list=references[spell] or {};references[spell]=list
                    list[name]=list[name] or {};list[name][item]=false
                end
            end
        end
    end
    local needs=references[id] and references[id][profession]
    if needs then return needs,"Reference only. Open your profession for amounts." end
    return {},"Open your profession to load this recipe."
end
local function carried(id)
    local count=ns.Safe(ns.API.Call("C_Item","GetItemCount",id,false,false,false,false))
    if number(count,0) then return count end
end
local function describe(id,recraft,hint,saved,own)
    if type(saved)~="table" then saved=nil end
    local index=ns.Data.reagentRecipeIndex
    local info=own and api("GetRecipeInfo",id)
    local schema=own and api("GetRecipeSchematic",id,recraft)
    local profession=own and api("GetProfessionInfoByRecipeID",id)
    local observed=not recraft and R.ScannedRecipes()[id]
    local expected=ns.Data.recipeUnverifiedOutputs[id]
    local conflict=info and (type(info)~="table" or ns.Safe(info.recipeID)~=id or hidden(info.isDummyRecipe) or ns.Safe(info.isDummyRecipe)==true)
        or schema and (type(schema)~="table" or ns.Safe(schema.recipeID)~=id or hidden(schema.isRecraft)
            or (ns.Safe(schema.isRecraft)==true)~=recraft or expected and ns.Safe(schema.outputItemID)~=expected)
    if conflict then info=nil;schema=nil;profession=nil;observed=nil end
    local line=type(profession)=="table" and ns.Safe(profession.parentProfessionID)
    if not number(line) then line=type(profession)=="table" and ns.Safe(profession.professionID) end
    local skill=index.skills[line] or observed and index.skills[observed.skill] or index.skills[index.guideSkills[id] or index.catalogSkills[id]]
    local name=info and label(info.name) or observed and observed.name or label(ns.API.Call("C_Spell","GetSpellName",id))
        or hint and label(hint.name) or saved and label(saved.name) or index.names[id] or "Recipe #"..id
    local icon=info and ns.Safe(info.icon) or ns.Safe(ns.API.Call("C_Spell","GetSpellTexture",id))
        or hint and ns.Safe(hint.icon) or saved and saved.icon
    if not number(icon) and not label(icon) then icon=nil end
    local row={id=id,name=name,icon=icon,recraft=recraft,native=native[recraft][id]~=nil,materials={}}
    row.profession=type(profession)=="table" and label(profession.professionName)
        or skill and skill.profession or hint and label(hint.profession) or saved and label(saved.profession)
    if info and type(ns.Safe(info.learned))=="boolean" then row.learned=info.learned end
    local slots=schema and ns.Safe(schema.reagentSlotSchematics)
    local needs
    if conflict then
        needs={};row.note="Recipe changed. Check your profession."
        if saved then saved.needs=nil end
    elseif type(slots)=="table" and next(slots) or observed and observed.fixed then
        if type(slots)=="table" and next(slots) then needs,row.note=inputs(slots)
        else needs,row.note=ns.Copy(observed.fixed),"Last seen in your profession." end
        if saved then
            saved.build=ns.API.Client().build;saved.needs=needs;saved.note=row.note
            saved.name,saved.icon,saved.profession=name,icon,row.profession
        end
    elseif saved and type(saved.needs)=="table" and ns.Forever.BuildMatches(saved) then
        needs=saved.needs;row.note=saved.note or "Last seen in your profession."
    elseif recraft then needs={};row.note="Open the recraft in your profession."
    else needs,row.note=catalog(id,skill and skill.profession or row.profession) end
    for item,amount in pairs(needs) do
        if number(item) then
            local data=ns.API.Item(item)
            row.materials[#row.materials+1]={id=item,name=R.MaterialName(item,data),have=carried(item),
                need=number(amount) and amount or nil}
        end
    end
    table.sort(row.materials,function(a,b) return a.id<b.id end)
    return row
end

function T.Preview(id,hint)
    if not ns.char or not number(ns.Safe(id)) then return end
    local pins=watches()
    local recraft=hint and hint.recraft==true or false
    local saved=not recraft and pins and pins[id] or native[recraft][id]
    return describe(id,recraft,hint,saved,R.OwnRecipes())
end
function T.Rows()
    local rows={}
    if not ns.char then return rows end
    local pins=watches()
    if not next(pins or {}) and not next(native[false]) and not next(native[true]) then return rows end
    local own=R.OwnRecipes()
    local function add(id,recraft,saved)
        if number(id) and type(saved)=="table" then
            rows[#rows+1]=describe(id,recraft,nil,saved,own)
        end
    end
    for id,saved in pairs(pins or {}) do add(id,false,saved) end
    for recraft,list in pairs(native) do
        for id,saved in pairs(list) do
            if recraft or not pins or type(pins[id])~="table" then add(id,recraft,saved) end
        end
    end
    table.sort(rows,function(a,b)
        if a.name~=b.name then return a.name<b.name end
        if a.id~=b.id then return a.id<b.id end
        return b.recraft and not a.recraft
    end)
    return rows
end
local function notify() ns.Emit("TRACKED_RECIPES_CHANGED") end
function T.Untrack(id,recraft)
    if not T.IsTracked(id,recraft) then return false,"This recipe is no longer tracked." end
    recraft=recraft==true
    if native[recraft][id] then
        if type(InCombatLockdown)=="function" and InCombatLockdown() then return false,"Untrack the recipe after combat." end
        if not R.OwnRecipes() or not C_TradeSkillUI or type(C_TradeSkillUI.SetRecipeTracked)~="function" then
            return false,"Uncheck Track Recipe in your profession."
        end
        -- Only a player's untrack click may change the native watch list.
        local result=api("SetRecipeTracked",id,false,recraft)
        local failed=ns.API.errors["C_TradeSkillUI.SetRecipeTracked"]
        dirty=true;watches()
        if failed or result==false or native[recraft][id] and api("IsRecipeTracked",id,recraft)~=false then
            return false,"Uncheck Track Recipe in your profession."
        end
        native[recraft][id]=nil
    end
    if not recraft and type(ns.char.recipePins)=="table" then ns.char.recipePins[id]=nil end
    notify()
    return true
end
function T.Toggle(id,hint)
    if not ns.char or not number(ns.Safe(id)) then return false,"Recipe unavailable." end
    if T.IsTracked(id) then return T.Untrack(id,false) end
    if ns.char.recipePins~=nil and type(ns.char.recipePins)~="table" then return false,"Recipe storage unavailable." end
    local _,_,excluded=ns.Forever.Recipe(id)
    if excluded then return false,"This recipe is excluded from Forever." end
    local pin={}
    local row=describe(id,false,hint,pin,R.OwnRecipes())
    pin.name,pin.icon,pin.profession=row.name,row.icon,row.profession
    ns.char.recipePins=ns.char.recipePins or {}
    ns.char.recipePins[id]=pin
    notify()
    return true
end

local function refresh()
    dirty=true
    if ns.char then ns.After("refreshTrackedRecipes",notify,.12) end
end
ns.On("TRACKED_RECIPE_UPDATE",function(id,tracked)
    id,tracked=ns.Safe(id),ns.Safe(tracked)
    if ns.char and number(id) and type(tracked)=="boolean" then watches(id,tracked) end
    refresh()
end)
for _,event in ipairs({"TRADE_SKILL_DATA_SOURCE_CHANGED","TRADE_SKILL_SHOW","TRADE_SKILL_CLOSE","PLAYER_ENTERING_WORLD"}) do
    ns.On(event,refresh)
end
