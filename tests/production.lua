-- Exercise the redistributable profile in actual TOC order.
local ns=dofile("tests/load.lua")
local D,R=ns.Data,ns.GearRequirements
assert(D.distributionProfile)
assert(not D.proficiencyBuild and not D.foreverAdviceFacts and not D.treePriorities)
assert(not next(D.talentGuideTrees) and next(D.referenceTalents))
assert(D.encounterOrder[3065][3495]==2 and D.encounterOrder[3065][3494]==3)
assert(D.flightLandings.build==70245)
local guides=0
for id,guide in pairs(D.publishedProfessionPlans) do
    local cursor=1
    for _,step in ipairs(guide) do
        assert(step.first==cursor)
        if step.task=="prepare" then assert(step.last==cursor)
        else assert(step.polestar and step.last>cursor and next(step.materials));cursor=step.last end
    end
    assert(cursor==300 and D.reagentRecipeIndex.skills[id])
    guides=guides+1
end
assert(guides==8)
ns.State.faction,ns.State.level="Alliance",42
local step=D.publishedProfessionPlans[171][1]
-- The Forever 71427 TradeSkillRecipeInfo fields are canSkillUp,
-- numSkillUps, maxTrivialLevel and optional relativeDifficulty.
Enum={TradeskillRelativeDifficulty={Optimal=0,Medium=1,Easy=2,Trivial=3}}
local info={recipeID=step.spell,learned=false,canSkillUp=true,numSkillUps=1,
    maxTrivialLevel=0,relativeDifficulty=0,disabled=false}
local herb={required=true,quantityRequired=1,variableQuantities={},reagents={{itemID=765}}}
local schema={recipeID=step.spell,outputItemID=118,quantityMin=1,quantityMax=1,
    reagentSlotSchematics={herb,{required=true,quantityRequired=1,reagents={{itemID=3371}}}}}
local profession={professionID=171}
local output={itemID=118,hyperlink="|Hitem:118:0|h[Item]|h"}
C_TradeSkillUI={
    GetRecipeInfo=function(id) if id==step.spell then return info end end,
    GetRecipeSchematic=function(id) if id==step.spell then return schema end end,
    GetProfessionInfoByRecipeID=function(id) if id==step.spell then return profession end end,
    GetRecipeOutputItemData=function(id) if id==step.spell then return output end end,
}
local function craft(start,current,cap) return R.CraftStep(step,"Alchemy",start,current or 1,cap or 75) end
assert(not craft(1).eligible)
info.learned=true
local row=craft(1)
assert(row.eligible and row.single and row.crafts==1 and row.materials[765]==1,row.why or row.basis)
assert(not craft(2).eligible)
info.maxTrivialLevel=50
row=craft(1)
info.name="Test recipe"
assert(R.RecipeName(step.spell)==info.name)
assert(R.Difficulty(step.spell,"Alchemy")=="Optimal - trivial at 50")
assert(row.eligible and not row.single and row.crafts==9 and row.last==10,row.why or row.basis)
assert(row.materials[765]==9 and R.Shopping({row})[3371]==9)
herb.quantityRequired=2
row=craft(3,3,7)
assert(row.eligible and row.crafts==4 and row.last==7 and row.materials[765]==8)
herb.quantityRequired=1
info.maxTrivialLevel=6
row=craft(3,3)
assert(row.eligible and row.crafts==3 and row.last==6)
assert(not craft(6,6).eligible)
for key,value in pairs({canSkillUp=false,numSkillUps=0,disabled=true,relativeDifficulty=3,
    isDummyRecipe=true,isRecraft=true,recipeID=99}) do
    local previous=info[key]
    info[key]=value
    assert(not craft(1).eligible,key)
    info[key]=previous
end
info.canSkillUp=nil
assert(craft(1).eligible) -- explicit non-trivial difficulty and positive skill-ups
info.relativeDifficulty=nil
assert(not craft(1).eligible)
info.canSkillUp=true
herb.variableQuantities={{reagent={itemID=765},quantity=2}}
assert(not next(R.Shopping({craft(1)})))
assert(R.ReagentDetails(step.spell,765).uses[1].quantity==nil)
herb.variableQuantities={}
output.itemID=999
assert(not craft(1).eligible)
output.itemID=118
profession.professionID=164
assert(not craft(1).eligible)
profession.professionID=171
schema.recipeID=nil
assert(not craft(1).eligible)
schema.recipeID=step.spell
local enchant=D.publishedProfessionPlans[333][2]
assert(enchant.spell==7418)
local api=C_TradeSkillUI
local direct={recipeID=enchant.spell,learned=true,canSkillUp=true,numSkillUps=1,
    maxTrivialLevel=0,isEnchantingRecipe=true}
C_TradeSkillUI={
    GetRecipeInfo=function() return direct end,
    GetRecipeSchematic=function(id) return {recipeID=id,quantityMin=0,quantityMax=0,
        reagentSlotSchematics={{required=true,quantityRequired=1,reagents={{itemID=247786}}}}} end,
}
local function bracers() return R.CraftStep(enchant,"Enchanting",2,2,75) end
assert(bracers().eligible and bracers().materials[247786]==1)
direct.isEnchantingRecipe=false
assert(not bracers().eligible)
C_TradeSkillUI=api
local queue={}
ns.After=function(key,fn) queue[#queue+1]=fn end
ns.Emit=function() end
R.RefreshNativeUses()
local turns=0
while #queue>0 do table.remove(queue,1)();turns=turns+1;assert(turns<200) end
assert(turns>1 and R.ReagentUses(765).Alchemy[1]==step.spell)
info.learned=false
R.RefreshNativeUses()
while #queue>0 do table.remove(queue,1)() end
assert(not R.ReagentUses(765))
print("Eight profession guides, native reagents, one-craft and batch shopping, direct enchants passed")
