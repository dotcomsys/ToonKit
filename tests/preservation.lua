-- Exercise actual UI-facing results, independently of the active provider.
-- Keep these fixtures when evaluating replacement sources. See FEATURE-PRESERVATION.md.
local ns=dofile("tests/load.lua")
local R,D,index=ns.GearRequirements,ns.Journal,ns.Data.reagentRecipeIndex
ns.State.faction,ns.State.level="Alliance",60
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function() return true end}
local supported={}
for _,d in ipairs(D.Entries()) do
    if d.foreverLive and d.kind~="raid" and d.instanceID then
        for class in pairs(ns.Data.classAdvice) do
            ns.State.class=class
            for _,section in ipairs(D.ClassPreparation(d) or {}) do
                local boss=d.encounters[section.index]
                for _,tip in ipairs(section.rows) do
                    local key=table.concat({class,d.instanceID,boss.id,boss.npc,tip.spell,tip.ability or 0},",")
                    assert(tip.status=="Learned" and #tip.text>#tip.reason,key)
                    supported[key]=true
                end
            end
        end
    end
end
local count=0
for line in io.lines("tests/preparation.csv") do
    if not line:match("^class,") then
        assert(supported[line],"Lost dungeon preparation "..line)
        count=count+1
    end
end
assert(count>=204)
local visible={}
for item,professions in pairs(index.references) do
    local uses,_,labels=R.ReagentUses(item,true)
    assert(uses and not R.ReagentUses(item),"Unexpected state "..item)
    for profession,spells in pairs(uses) do
        for _,spell in ipairs(spells) do
            local skill=index.guideSkills[spell] or index.catalogSkills[spell]
            assert(index.skills[skill].profession==profession)
            local key=table.concat({spell,skill,item},",")
            assert(not visible[key] and professions[profession][spell],key)
            visible[key]=labels[profession][spell]
        end
    end
end
local guides=0
for line in io.lines("tests/guide-links.csv") do
    if not line:match("^spell,") then
        assert(visible[line]=="Guide","Lost guide material "..line)
        guides=guides+1
    end
end
assert(guides>=399)
print("Protected guide relationships and class tips",guides,count)
return visible
