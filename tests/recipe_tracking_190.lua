-- Synthetic player/session state. No game data leaves this VM.
local ns=dofile("tests/load.lua")
local T=assert(ns.RecipeTracking)
local pulses=0
ns.Listen("TRACKED_RECIPES_CHANGED",function() pulses=pulses+1 end)
ns.After=function(key,callback) if key=="refreshTrackedRecipes" then callback() end end
local function event(name,...)
    for _,fn in ipairs(assert(ns.events[name])) do
        local source=debug.getinfo(fn,"S").source
        if source:match("Systems/RecipeTracking.lua$") or source:match("Systems/GearRequirements.lua$") then fn(...) end
    end
end
local function get(id,recraft)
    for _,row in ipairs(T.Rows()) do if row.id==id and row.recraft==(recraft==true) then return row end end
end
local cloth,alchemy,custom=2963,2331,999123
local index=ns.Data.reagentRecipeIndex
assert(#T.Rows()==0 and not T.Toggle(-1))
assert(T.Toggle(cloth) and T.IsTracked(cloth))
local row=assert(get(cloth))
assert(row.name==index.names[cloth] and row.profession=="Tailoring")
assert(row.note and #row.materials==1 and row.materials[1].id==2589 and not row.materials[1].need)
assert(not row.materials[1].have and row.learned==nil)
-- Tracking a guide never copies a plan-wide estimate into a single craft.
assert(T.Toggle(alchemy,{profession="Alchemy"}) and #get(alchemy).materials==3)
assert(not T.Preview(alchemy).materials[1].need and pulses==2)
local char=ns.char
ns.char={};assert(#T.Rows()==0 and not T.IsTracked(cloth))
ns.char=char
ns.LoadStore();ns.LoadCharacterStore()
assert(#T.Rows()==2 and T.IsTracked(alchemy))
local foreign,combat,closed,wrong,reject=false,false,false,false,false
local counts={[2589]=3,[123]=0}
C_Item={GetItemCount=function(item,bank,uses,reagent,account)
    assert(bank==false and uses==false and reagent==false and account==false)
    return counts[item]
end}
function InCombatLockdown() return combat end
local native,recraft={cloth,custom},{custom}
local reads,writes=0,0
local secret={}
function issecretvalue(value) return value==secret end
local function fixed(id,n) return {required=true,quantityRequired=n,reagents={{itemID=id}}} end
C_TradeSkillUI={
    IsTradeSkillLinked=function() return foreign end,
    GetRecipesTracked=function(again) return again and recraft or native end,
    SetRecipeTracked=function(id,value,again)
        writes=writes+1;assert(not value and not combat and not foreign)
        if reject then return end
        local list=again and recraft or native
        for i,v in ipairs(list) do if v==id then table.remove(list,i);break end end
    end,
    GetProfessionInfoByRecipeID=function(id) if id==custom then return {professionID=333} end end,
    GetRecipeInfo=function(id)
        if closed then return end
        return {recipeID=id,learned=id~=alchemy,name="Local "..id,icon=123}
    end,
    GetRecipeSchematic=function(id,again)
        reads=reads+1;assert(not foreign)
        if closed then return end
        local slots={fixed(2589,2),fixed(2589,1),{required=false,quantityRequired=1,reagents={{itemID=42}}}}
        if id==custom then
            slots={fixed(123,2),fixed(124,nil),
                {required=true,quantityRequired=1,reagents={{itemID=10},{itemID=11}}},
                {required=true,quantityRequired=2,reagents={{currencyID=111}}},
                {required=true,quantityRequired=3,reagents={{itemID=679}},variableQuantities=secret},
                {required=true,quantityRequired=2,reagents={{itemID=680}},variableQuantities={{},{}}},
                {required=true,quantityRequired=6,reagents={{itemID=678}},variableQuantities={{quantity=1}}}}
        end
        return {recipeID=wrong and 9 or id,isRecraft=again,reagentSlotSchematics=slots}
    end
}
event("TRACKED_RECIPE_UPDATE",custom,true)
assert(#T.Rows()==4,"Native duplicate should merge but a recraft remains independent")
row=get(cloth)
assert(row.native and row.learned and row.name=="Local 2963" and row.icon==123 and #row.materials==1)
assert(row.materials[1].have==3 and row.materials[1].need==3)
counts[2589]=1;assert(get(cloth).materials[1].have==1)
assert(get(alchemy).learned==false)
row=get(custom)
assert(row.profession=="Enchanting" and row.note and #row.materials==3)
assert(row.materials[1].have==0 and row.materials[1].need==2)
assert(not row.materials[2].have and not row.materials[2].need and not row.materials[3].need)
closed=true;row=get(cloth)
assert(row.note and row.materials[1].need==3 and row.learned==nil)
local build=GetBuildInfo
function GetBuildInfo() return "1.60.1","71542","",16001 end
assert(not get(cloth).materials[1].need,"stale quantities leaked across builds")
GetBuildInfo=build
closed=false;foreign=true
local prior=reads
assert(get(cloth).learned==nil and reads==prior)
assert(not T.Untrack(custom,true) and writes==0)
foreign=false
event("TRADE_SKILL_DATA_SOURCE_CHANGING");get(cloth);assert(reads==prior)
event("TRADE_SKILL_DATA_SOURCE_CHANGED");get(cloth);assert(reads>prior)
wrong=true
assert(#get(cloth).materials==0)
wrong=false;closed=true
assert(not get(cloth).materials[1].need,"a conflicting schematic must invalidate the old quantity")
closed=false;combat=true;assert(not T.Untrack(custom,true) and writes==0)
combat=false;reject=true;assert(not T.Untrack(custom,true) and T.IsTracked(custom,true))
reject=false;assert(T.Untrack(custom,true) and not T.IsTracked(custom,true) and T.IsTracked(custom))
assert(T.Toggle(cloth) and not T.IsTracked(cloth) and #T.Rows()==2)
native={};event("TRACKED_RECIPE_UPDATE",custom,false)
assert(not T.IsTracked(custom) and T.IsTracked(alchemy))
assert(T.Toggle(alchemy) and #T.Rows()==0)
C_TradeSkillUI=nil
event("TRACKED_RECIPE_UPDATE",custom,true);assert(T.IsTracked(custom))
event("TRACKED_RECIPE_UPDATE",custom,false);assert(#T.Rows()==0)
C_TradeSkillUI={GetRecipesTracked=function() end,IsRecipeTracked=function(_,again) return again end}
event("TRACKED_RECIPE_UPDATE",custom,true);assert(not T.IsTracked(custom) and T.IsTracked(custom,true))
C_TradeSkillUI.IsRecipeTracked=function() return false end
event("TRACKED_RECIPE_UPDATE",custom,false);assert(#T.Rows()==0)
-- A player may pin a learned recipe after closing the window that exposed it.
local scan=ns.GearRequirements.ScannedRecipes()
scan[custom]={name="Earlier scan",skill=333,learned=true,fixed={[2589]=2}}
assert(T.Toggle(custom))
scan[custom]=nil
row=get(custom)
assert(row.name=="Earlier scan" and row.profession=="Enchanting" and row.note)
assert(row.materials[1].have==1 and row.materials[1].need==2)
assert(T.Toggle(custom))
local lines,total={},0
for id,skill in pairs(index.catalogSkills) do
    if index.skills[skill] and not lines[skill] and not index.excluded[id] then
        assert(T.Toggle(id) and T.IsTracked(id))
        lines[skill]=true;total=total+1
    end
end
assert(total>=8 and #T.Rows()==total,"all catalog professions must be trackable")
assert(not next(ns.errors))
print("Character recipe pins, native tracking, recrafts, ingredient totals, count refreshes, borrowed windows and build changes passed")
