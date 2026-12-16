-- All synthetic observations live in this VM. No values are exported.
local ns=dofile("tests/load.lua")
local R,M,index=ns.GearRequirements,ns.Market,ns.Data.reagentRecipeIndex
ns.State.faction,ns.State.level,ns.State.bags="Alliance",40,{}
local function hover(id)
    local tip={AddLine=function(self,line) self[#self+1]=line end}
    R.AppendReagentUses(tip,{id=id})
    assert(#tip==2,"keep material hover concise")
    R.AppendReagentUses(tip,{id=id})
    assert(#tip==2)
    return table.concat(tip," ")
end
local materials,links=0,0
assert(R.MaterialSource("Catalog",true)=="Catalog "..index.catalogBuild)
for item,professions in pairs(index.references) do
    assert(R.HasMaterial(item) and not R.ReagentUses(item))
    local uses,total,origins=R.ReagentUses(item,true)
    local count=0
    for profession,recipes in pairs(professions) do
        assert(uses[profession])
        for spell,source in pairs(recipes) do
            assert(origins[profession][spell]==(source==true and "Guide" or source))
            assert(index.names[spell] and index.names[spell]~="")
            count=count+1
        end
    end
    local text=hover(item)
    assert(total==count and not text:find("Learned") and not text:find("Recipe #"))
    materials,links=materials+1,links+count
end
assert(materials>=545 and links>=7372)
assert(#R.FindMaterials("")==0)
local name=assert(index.materialNames[2589])
local found=R.FindMaterials(name:lower())
assert(found[1].id==2589 and not found[1].carried and not next(ns.API.queued))
ns.State.bags={{id=2589,info={name="Localized linen"}}}
found=R.FindMaterials(name)
assert(found[1].id==2589 and found[1].carried and found[1].name=="Localized linen")
for _,id in ipairs({238786,238787,238788,238737,234010,234011}) do
    local label=R.MaterialName(id,{name=""})
    assert(label~="" and R.ReagentUses(id,true))
    if not index.materialNames[id] then assert(label=="Item #"..id) end
end
local pending={}
ns.After=function(key,fn) pending[key]=pending[key] or fn end
ns.Emit=function() end
local function drain()
    local turns=0
    while next(pending) do
        turns=turns+1
        assert(turns<250,"recipe scan did not yield")
        local key,fn=next(pending)
        pending[key]=nil
        fn()
    end
end
local function event(key,...)
    for _,fn in ipairs(assert(ns.events[key])) do
        if debug.getinfo(fn,"S").source:match("Systems/GearRequirements.lua$") then return fn(...) end
    end
    error("Missing handler "..key)
end
local function refresh() R.RefreshNativeUses();drain() end
local base,unreadable,foreign=129,false,false
local visible,other,discovered,learned=9900001,9900002,9900003,9900004
local probe=9900010
local shown=true
local step=ns.Data.publishedProfessionPlans[171][1]
local registered={[visible]=129,[other]=129,[discovered]=129,[learned]=129,[step.spell]=171}
local lookups={}
C_TradeSkillUI={
    IsTradeSkillLinked=function()return foreign end,
    GetBaseProfessionInfo=function()return {professionID=base} end,
    GetFilteredRecipeIDs=function()return {visible,other,visible} end,
    GetAllProfessionTradeSkillLines=function()return {129,171} end,
    GetProfessionSpells=function(id)if id==129 then return {discovered} end end,
    GetProfessionInfoByRecipeID=function(id)
        if id==other then return {professionID=171} end
        if id~=discovered then return {professionID=registered[id]} end
    end,
    GetRecipeInfo=function(id)
        lookups[id]=true
        if registered[id] and (not unreadable or registered[id]==base) then
            return {recipeID=id,learned=shown,name="Local recipe",canSkillUp=true,numSkillUps=1,maxTrivialLevel=75}
        end
    end,
    GetRecipeSchematic=function(id)
        local slot={required=true,quantityRequired=1,reagents={{itemID=probe}}}
        if id==discovered then
            slot.reagents={}
            slot.quantityRequired=0
            slot.variableQuantities={{quantity=3,reagent={itemID=probe}}}
        end
        return {recipeID=id==other and visible or id,outputItemID=9900011,quantityMin=1,quantityMax=1,
            reagentSlotSchematics={slot}}
    end,
}
refresh()
assert(R.MaterialBrowser({query=tostring(probe),filterProfession="First Aid",knowledge="known"})[1].known==2)
local first=assert(R.ReagentUses(probe))["First Aid"]
local _,_,contradiction=R.ReagentUses(765,true)
assert(R.MaterialSource(contradiction.Alchemy[step.spell])=="Unverified")
assert(R.ReagentDetails(step.spell,765,"Alchemy").absent)
assert(#first==2 and first[1]==visible and first[2]==discovered)
assert(R.ReagentDetails(discovered,probe).uses[1].variable)
assert(not R.ReagentDetails(discovered,probe).uses[1].quantity)
assert(not lookups[1266942],"queried an unrelated earlier catalog profession")
event("NEW_RECIPE_LEARNED",learned)
drain()
assert(#R.ReagentUses(probe)["First Aid"]==3)
base,unreadable=171,true
refresh()
assert(#R.ReagentUses(probe)["First Aid"]==3,"switching professions dropped the last readable session")
shown=false
base=129
refresh()
assert(not R.ReagentUses(probe)["First Aid"])
assert(select(3,R.ReagentUses(probe,true))["First Aid"][visible]=="Client recipe")
assert(R.MaterialBrowser({query=tostring(probe),filterProfession="First Aid",knowledge="unknown"})[1].known==0)
shown,unreadable,foreign=true,false,true
refresh()
assert(not R.ReagentUses(probe)["First Aid"])
assert(not R.CraftStep(step,"Alchemy",1,1,75).eligible)
assert(not R.ReagentDetails(visible,probe).learned)
event("SPELLS_CHANGED");drain()
assert(not R.ReagentUses(probe))
foreign=false
R.RefreshNativeUses()
event("TRADE_SKILL_DATA_SOURCE_CHANGING")
drain()
assert(not R.ReagentUses(probe))
event("TRADE_SKILL_DATA_SOURCE_CHANGED");drain()
assert(R.ReagentUses(probe)["First Aid"])
-- Closing after just one slice retains visible, verified IDs. Pending
-- callbacks must not switch to reading a new foreign list.
event("SPELLS_CHANGED")
pending.recipeRebuild();pending.recipeRebuild=nil
local firstTurn=pending.recipeIndex;pending.recipeIndex=nil
firstTurn()
assert(not R.ReagentUses(probe))
event("TRADE_SKILL_CLOSE")
foreign=true;drain()
assert(R.ReagentUses(probe)["First Aid"][1]==visible)
foreign=false
-- Confirm the bag count again at save time. Never include a remote bank.
local owned=2
C_Item={GetItemCount=function(_,bank,uses,reagent,account)
    if bank==false and uses==false and reagent==false and account==false then return owned end
end}
C_SkillInfo={GetSkillLineInfoByID=function()return {rank=1,maxRank=75} end}
local function save()
    local guide={id=171,name="Alchemy"}
    local row=R.CraftStep(step,guide.name,1,1,75)
    return R.ShoppingCurrent(guide,{row},1,{[probe]=step.crafts-2})
end
assert(save())
owned=3;assert(not save())
owned=nil;assert(not save())
owned=2;foreign=true;assert(not save())
assert(not M.MaterialCost({[probe]=-1}))
assert(not M.MaterialCost({[probe]=1.5}))
-- The live lookup must still work when neither a guide name nor a cached
-- item link is available. Use the same selection callbacks as the page.
C_Item,C_TradeSkillUI=nil,nil
refresh()
local UI,U,C=ns.Main,ns.UI,ns.Connected
local function noop() end
local function widget()
    return {SetPoint=noop,SetEnabled=noop,LockHighlight=noop,SetTextColor=noop,
        GetHeight=function()return 640 end}
end
U.Button,U.Edit,U.Placeholder=widget,widget,noop
C.Pane,C.Read=widget,function(_,render) render() end
UI.body,UI.scroll,UI.professionPage=widget(),widget(),"reagents"
local labels={}
UI.Line=function(s)
    assert(type(s)=="string" and s~="")
    labels[#labels+1]=s
    return widget()
end
UI.Heading=UI.Line
UI.Choose=function(rows,_,_,label)
    if rows[1] then UI.Line(label(rows[1]));return 1 end
end
UI.Action=widget
local function lookup(query,id)
    UI.y,UI.reagentRecord,labels=0,{query=query},{}
    UI.Professions()
    assert(UI.reagentRecord.itemID==id and UI.reagentRecord.spell)
    return table.concat(labels," ")
end
assert(lookup("238786",238786):find("SAF%-T Teleport"))
assert(lookup("|Hitem:234010:0|h[Test]|h",234010):find("Living Stats"))
assert(lookup(name:lower(),2589):find("Polestar Forever guide"))
assert(lookup("Peculiar Fungus",266138):find("Taldramir quest craft"))
assert(lookup("Cleansed Felbloom",252948):find("How to learn it is unknown"))
assert(lookup("Tinkerbox",238737):find("Earlier Forever catalog"))
assert(not R.HasMaterial(23567))
-- The hover shortcut must never displace the bag-wide lookup or a search.
local bag,options,opened=ns.Inventory,{},nil
UI.OpenReagentUses=function(query) opened=query end
ns.QuestWorkspace.Menu=function(_,entries)
    options={}
    for _,row in ipairs(entries) do options[row[1]]=row[2] end
end
local shortcut="Uses for "..name
bag.lastHoveredItem={id=2589}
bag.OptionsMenu({})
options[shortcut]();assert(opened=="2589")
options["Reagent uses"]();assert(opened=="")
bag.query="Runecloth"
bag.OptionsMenu({})
assert(not options[shortcut])
options["Reagent uses"]();assert(opened=="Runecloth")
bag.query,bag.offlineKey="","alt"
bag.OptionsMenu({})
assert(not options[shortcut] and options["Reagent uses"])
print("Material references, native discovery, profession scope and shopping guards",materials,links)
