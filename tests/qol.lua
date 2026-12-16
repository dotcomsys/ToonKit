-- Simulated client only. Cover player-visible uses independently of learning.
local ns=dofile("tests/load.lua")
local R,D,index=ns.GearRequirements,ns.Journal,ns.Data.reagentRecipeIndex
ns.State.class,ns.State.level,ns.State.faction="SHAMAN",33,"Alliance"
local shift=false
function IsShiftKeyDown() return shift end
local function tooltip(id,expanded)
    shift=expanded
    local t={lines={},AddLine=function(self,text) table.insert(self.lines,text) end}
    R.AppendReagentUses(t,{id=id})
    local n=#t.lines
    R.AppendReagentUses(t,{id=id})
    assert(#t.lines==n,"duplicate material tooltip")
    return table.concat(t.lines,"\n")
end
local materials,links=0,0
for id,professions in pairs(index.references) do
    materials=materials+1
    assert(not R.ReagentUses(id),"guide became a learned recipe")
    local text=tooltip(id,false)
    local hasGuide,hasCatalog=false,false
    for _,spells in pairs(professions) do
        for spell,source in pairs(spells) do
            if index.guideSkills[spell] then hasGuide=true end
            if source=="Catalog" then hasCatalog=true end
        end
    end
    if hasGuide then assert(text:find("Guide"),id)
    elseif hasCatalog then assert(text:find("Catalog"),id)
    else assert(text:find("Quest craft") or text:find("Unconfirmed"),id) end
    assert(not text:find("Recipe #") and not text:find("Learned"),id)
    for name,spells in pairs(professions) do
        assert(text:find(name,1,true))
        for spell in pairs(spells) do
            assert(index.names[spell])
            links=links+1
        end
    end
end
-- Baseline for the current pinned inputs. Allow future additions.
assert(materials>=151 and links>=399)
for skill,steps in pairs(ns.Data.publishedProfessionPlans) do
    local profession=index.skills[skill].profession
    for _,step in ipairs(steps) do
        for item in pairs(step.materials or {}) do
            assert(index.references[item][profession][step.spell],"lost a guide relationship")
        end
    end
end
assert(tooltip(1,false)=="")
local cloth=tooltip(2589,true)
assert(cloth:find("Rough Copper Bomb") and cloth:find("Linen Bandage") and cloth:find("Bolt of Linen Cloth"))
assert(tooltip(765,true):find("Incense Candle"))
assert(tooltip(2318,true):find("Camp Chair"))
local linen,firstAid=0,0
for name,spells in pairs(index.references[2589]) do
    for _ in pairs(spells) do
        linen=linen+1
        if name=="First Aid" then firstAid=firstAid+1 end
    end
end
assert(linen>=5 and firstAid>=2)
local known,extra=true,9900001
C_TradeSkillUI={
    GetAllRecipeIDs=function() return {extra,extra,3275,9900002} end,
    GetProfessionInfoByRecipeID=function(id)
        if id==extra or id==3275 then return {professionID=129} end
    end,
    GetRecipeInfo=function(id)
        if id==extra or id==3275 or id==9900002 then return {recipeID=id,learned=known,name="Test "..id} end
    end,
    GetRecipeSchematic=function(id)
        return {recipeID=id,reagentSlotSchematics={{quantityRequired=1,reagents={{itemID=2589}}}}}
    end,
}
local queue={}
ns.After=function(key,fn) queue[#queue+1]=fn end
ns.Emit=function() end
local function refresh()
    R.RefreshNativeUses()
    local runs=0
    while #queue>0 do table.remove(queue,1)();runs=runs+1;assert(runs<200) end
end
refresh()
assert(#R.ReagentUses(2589)["First Aid"]==2)
local rows,hidden,sources=R.ReagentUses(2589,true)
assert(#rows["First Aid"]==firstAid+1 and hidden==linen-1 and sources["First Aid"][3275]=="Learned")
assert(tooltip(2589,false):find("Learned"))
known=false
refresh()
assert(not R.ReagentUses(2589))
assert(tooltip(2589,false):find("Client recipe") and not tooltip(2589,true):find("Learned"))
assert(#R.ReagentUses(2589,true)["First Aid"]==firstAid+1)
C_TradeSkillUI=nil
refresh()
assert(tooltip(2589,false):find("Guide"))
print("Material tooltips and unique guide links",materials,links)

local hall=assert(D.Get("hall-of-thanes"))
local function boss(id)
    for _,b in ipairs(hall.encounters) do if b.id==id then return b end end
end
local durgen,magmatus=boss(3496),boss(3495)
assert(D.ClassAdvice(hall,durgen)[1].status=="Check spellbook")
assert(not D.ClassAdvice(hall,boss(3494)))
assert(not D.ClassAdvice(hall,{id=3496,instanceID=3065,npc=1}))
assert(not D.ClassAdvice(hall,{id=3496,instanceID=33,npc=261319}))
assert(not D.ClassAdvice(hall,D.Trash(hall)))
Enum={SpellBookSpellBank={Player=0}}
local spells={[8143]=true,[8166]=true,[8184]=true}
C_SpellBook={IsSpellKnown=function(id,bank) assert(bank==0);return spells[id]==true end}
local fire=D.ClassAdvice(hall,magmatus)[1]
assert(fire.status=="Learned" and fire.text:find("Fire Nova"))
spells[8184]=nil
assert(D.ClassAdvice(hall,magmatus)[1].status=="Not learned")
spells[10538]=true
assert(D.ClassAdvice(hall,magmatus)[1].status=="Learned")
assert(D.ClassAdvice(hall,durgen)[1].text:find("Fear"))
local instances,bosses,tips=0,0,0
for _,d in ipairs(D.Entries()) do
    local plan=D.ClassPreparation(d)
    if plan then
        instances=instances+1
        for _,section in ipairs(plan) do
            local b=d.encounters[section.index]
            assert(b.name==section.name)
            bosses=bosses+1
            for _,row in ipairs(section.rows) do
                if row.spell==8170 then assert(row.status=="Training level 38") end
                tips=tips+1
            end
        end
    end
end
assert(instances>=8 and bosses>=13 and tips>=15)
ns.State.class="MAGE"
assert(not D.ClassPreparation(hall) and not D.ClassAdvice(hall,durgen))
ns.State.class="SHAMAN"
ns.API.Client=function() return {supported=false} end
assert(not D.ClassPreparation(hall))
print("Shaman instances, bosses and tips",instances,bosses,tips)
