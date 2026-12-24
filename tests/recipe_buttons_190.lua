-- Exercise the actual picker, tracking service, scan and recipe detail actions.
local ns=dofile("tests/load.lua")
local R,T,M,U,C=ns.GearRequirements,ns.RecipeTracking,ns.Main,ns.UI,ns.Connected
local index=ns.Data.reagentRecipeIndex
ns.State.bags,ns.State.faction,ns.State.level={},"Alliance",45
local spell,noSlots,material,foreign=9900001,9900002,2589,9900003
local owned,base,recraft,probes=true,129,true,0
C_TradeSkillUI={
    IsTradeSkillLinked=function() return not owned end,
    GetBaseProfessionInfo=function() return {professionID=base} end,
    GetFilteredRecipeIDs=function() return not owned and {foreign} or base==129 and {spell,noSlots} or {} end,
    GetRecipeInfo=function(id)
        if base==129 and (id==spell or id==noSlots or id==foreign) then
            return {recipeID=id,name=id==spell and "Local Bandage" or "Field Treatment",learned=true}
        end
    end,
    GetRecipeSchematic=function(id,isRecraft)
        probes=probes+1
        if id==spell and base==129 then
            local slot={required=true,quantityRequired=isRecraft and 2 or 3,reagents={{itemID=material}}}
            return {recipeID=id,isRecraft=isRecraft,reagentSlotSchematics={slot}}
        end
    end,
    GetRecipesTracked=function(isRecraft) return isRecraft and recraft and {spell} or {} end,
    SetRecipeTracked=function(id,value,isRecraft)
        assert(id==spell and not value and isRecraft)
        recraft=false
    end,
}
local pending={}
ns.After=function(key,fn) pending[key]=fn end
local function scan()
    R.RefreshNativeUses()
    while pending.recipeIndex do
        local fn=pending.recipeIndex
        pending.recipeIndex=nil
        fn()
    end
end
scan()
assert(R.ScannedRecipes()[spell].learned and R.ScannedRecipes()[noSlots].learned)
assert(R.ReagentUses(material)["First Aid"][1]==spell and not R.ReagentUses(material)["First Aid"][2])
owned=false;scan()
assert(not R.ScannedRecipes()[foreign])
owned,base=true,171;scan()
assert(R.ScannedRecipes()[noSlots].learned,"lost recipes from a previously opened profession")
base=129

local buttons,menu,cards,steps,search,rows,selectRow,current
local function noop() end
local function frame()
    return setmetatable({
        SetScript=function(self,key,fn) self[key]=fn end,
        IsShown=function() return true end,
        GetWidth=function() return 800 end,
        CreateTexture=frame,GetHeight=function() return 24 end,GetStringHeight=function() return 15 end,
    },{__index=function(_,key) if key:match("^%u") then return noop end end})
end
U.Button=function(_,name,_,fn) buttons[name]=fn;return frame() end
U.Edit=function(_,_,_,fn) search=fn;return frame() end
U.Placeholder,U.Tooltip=noop,noop
U.New=function(kind,_,_,role)
    local control=frame()
    if kind=="Button" and role=="professionTableRow" then steps[#steps+1]=control end
    return control
end
U.Label,U.Options,CreateColor=frame,frame,noop
C.Pane=function() return {content=frame(),scroll=frame()} end
C.ScrollJournalList=function(_,list,id,fn) rows,current,selectRow=list,id,fn end
C.Read=function(_,draw) draw() end
U.main,M.scroll,M.body=frame(),frame(),frame()
M.Line,M.Heading=frame,frame
M.Action=function(name,fn) buttons[name]=fn;return frame() end
M.ItemCard=function(item,label,action,fn) cards[item.id]={label=label,open=fn} end
M.Choose=function(items) if items[1] then return 1 end end
M.Render=function()
    M.y,buttons,menu,cards,steps,rows=0,{},{},{},{},{}
    M.Professions()
end
M.QueueJournalRefresh=M.Render
M.OpenPage=function(name,prepare) M.tab=name;prepare();M.Render();return true end
ns.QuestWorkspace.Menu=function(_,items) for _,item in ipairs(items) do menu[item[1]]=item[2] end end

probes=0
assert(M.OpenTrackedRecipes() and M.tab=="Professions" and M.professionPage=="recipes")
assert(#rows>2000 and probes<10,"picker must not query the entire catalog")
local ids,professions={},{}
for _,row in ipairs(rows) do
    assert(not ids[row.value] and not index.excluded[row.id])
    ids[row.value]=true
    if row.profession then professions[row.profession]=row.id end
end
for id,line in pairs(index.catalogSkills) do
    if not index.excluded[id] then assert(ids[id] and professions[index.skills[line].profession]) end
end
buttons["All recipes  v"]();menu["Learned recipes"]()
assert(#rows==3 and rows[1].learned and rows[2].learned)
selectRow(noSlots);buttons["Track recipe"]()
assert(T.IsTracked(noSlots) and buttons["Untrack recipe"])
search("local BANDAGE")
selectRow(spell);buttons["Track recipe"]()
assert(T.IsTracked(spell) and T.IsTracked(spell,true) and cards[material].label:find("3 needed"))
assert(M.OpenTrackedRecipe(spell,true) and cards[material].label:find("2 needed"))
buttons["Untrack recipe"]()
assert(not recraft and T.IsTracked(spell) and not T.IsTracked(spell,true))
assert(M.OpenTrackedRecipe(spell) and current==spell)
buttons["All recipes  v"]();menu["Tracked recipes"]()
assert(#rows==2)
search(tostring(spell));assert(#rows==1 and current==spell)
cards[material].open()
assert(M.professionPage=="reagents" and M.reagentRecord.itemID==material)
local use=M.reagentRecord.spell
assert(use and use~=material)
local tracked=T.IsTracked(use)
buttons[tracked and "Untrack recipe" or "Track recipe"]()
assert(T.IsTracked(use)~=tracked and not T.IsTracked(material))
buttons.Recipes()
buttons["Clear filters"]()
for profession,id in pairs(professions) do
    buttons["All professions  v"]();menu[profession]()
    search(tostring(id))
    assert(#rows==1 and current==id and rows[1].profession==profession)
    buttons["Clear filters"]()
end
M.professionSelection=171
buttons["Leveling guides"]()
steps[1].OnClick()
local guideID=M.professionPlan.selectedStep.spell
assert(guideID and buttons["Track recipe"])
buttons["Track recipe"]()
assert(T.IsTracked(guideID) and buttons["Untrack recipe"])
buttons["Untrack recipe"]();assert(not T.IsTracked(guideID))
-- Preparation rows link to the recipe without adding them to shopping totals.
M.professionPlan.start={[197]=150}
M.professionSelection=197;M.Render()
steps[1].OnClick()
assert(M.professionPage=="recipes" and current==3839)
buttons["Track recipe"]()
assert(T.IsTracked(3839))
ns.State.bags={{id=4471,info={name="Flint and Tinder",classID=7},count=1}}
M.OpenReagentUses("4471")
local toolSpell=rows[1].toolRecipes[1]
buttons["Track recipe"]()
assert(T.IsTracked(toolSpell) and not T.IsTracked(4471))
buttons={}
M.gearRequirementRecord={id=9900055,recipeSpell=9900056}
M.GearRequirementsView()
buttons["Track recipe"]()
assert(T.IsTracked(9900056) and not T.IsTracked(9900055))
assert(M.OpenTrackedRecipe(9900056) and current==9900056,"missing pin outside the live scan and reference catalog")
-- Gear prerequisites should subscribe only to unresolved ingredients.
local awaiting={}
local row={count=3,choices={{id=9900090},{id=9900091}}}
local item=ns.API.Item
ns.API.Item=function(id)
    if id==9900091 then return {link="item:9900091"} end
end
local description=R.Material(row,awaiting)
assert(description:find("Item #9900090",1,true) and description:find("item:9900091",1,true))
assert(awaiting[9900090] and not awaiting[9900091])
ns.API.Item=item
print("Recipe picker, guide and material controls, learned filters and separate native recrafts passed")
