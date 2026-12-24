-- Exercise the native reader and the live HUD subscriber with synthetic
-- rank and currency responses. No specialization summary is available.
local ns=dofile("tests/load.lua")
dofile("tests/fixtures/ui.lua")
local T,S,R=ns.Talents,ns.State,ns.RotationGuide
local function rotationHandler()
    for _,fn in ipairs(ns.signals.STATE_CHANGED) do
        if debug.getinfo(fn,"S").source:find("RotationGuide.lua",1,true) then return fn end
    end
    error("Missing rotation state listener")
end
ns.signals.STATE_CHANGED={rotationHandler()}
ns.db.settings.rotationGuide=true
ns.db.settings.rotationUnits=false
S.level=34
assert(T.Budget(S.level)==25)
local spells={
    WARRIOR={"Mortal Strike","Bloodthirst","Shield Slam"},
    PALADIN={"Holy Shock","Holy Shield","Judgement"},
    HUNTER={"Bestial Wrath","Sniper Shot","Raptor Strike"},
    ROGUE={"Mutilate","Sinister Strike","Hemorrhage"},
    PRIEST={"Power Word: Shield","Prayer of Mending","Shadow Word: Pain"},
    SHAMAN={"Flame Shock","Stormstrike","Riptide"},
    MAGE={"Arcane Blast","Fireball","Frostbolt"},
    WARLOCK={"Corruption","Shadow Bolt","Immolate"},
    DRUID={"Moonfire","Shred","Rejuvenation"},
}
local learned
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id,bank) return bank==0 and id==learned.spellID end}
C_Spell={
    GetSpellInfo=function(key) if key==learned.name or key==learned.spellID then return learned end end,
    IsSpellPassive=function() return false end,
    IsSpellUsable=function() return true end,
    GetSpellCooldown=function() return {isEnabled=true,isActive=false} end,
}
local groups,nodes,spent,missing,staged,unspent
C_ClassTalents={GetActiveConfigID=function() return 42 end}
C_Traits={
    GetConfigInfo=function() return {treeIDs={70}} end,
    GetGroupDisplayInfoByTreeID=function() return groups end,
    ConfigHasStagedChanges=function() return staged end,
    GetTreeCurrencyInfo=function()
        if spent then return {{traitCurrencyID=11,spent=spent,quantity=unspent or 0}} end
    end,
    GetTreeNodes=function() return {1,2,3,4,5,6,7} end,
    GetNodeInfo=function(_,id) return nodes[id] end,
    GetEntryInfo=function(_,id) return {definitionID=id} end,
    GetDefinitionInfo=function(id)
        if id~=missing then return {spellID=920000+id,overrideName="Fixture "..id,overrideIcon=500+id} end
    end,
}
local cases=0
local function exercise(token,index,role)
    S.class=token
    ns.char.playstyle=role
    local trees=ns.Data.gearTrees[token]
    local expected=trees[index][1]
    local name=spells[token][index]
    if expected=="Feral Combat" then
        expected=role=="tank" and "Feral Bear" or "Feral Cat"
        if role=="tank" then name="Maul" end
    end
    cases=cases+1
    learned={name=name,spellID=919900+cases,iconID=919950+cases}
    groups,nodes,spent,missing,staged={},{},nil,nil,false
    -- The three groups sort in a different order than the class table.
    for i,tree in ipairs(trees) do
        groups[i]={groupID=100+i,displayName=tree[1],orderIndex=i%3+1}
    end
    -- Five capped nodes in the primary tree, one in a second and a visible
    -- zero in the third. All three groups have independently readable ranks.
    for id=1,7 do
        local group=id<=5 and index or id==6 and index%3+1 or (index+1)%3+1
        local paid=id<=6 and 5 or 0
        nodes[id]={groupIDs={100+group},entryIDs={id},posX=id,posY=1,maxRanks=5,
            ranksPurchased=paid,currentRank=paid,activeRank=paid}
    end
    local function check(label,show,valid)
        local context=token.." "..expected.." "..label
        T.Read()
        ns.Emit("STATE_CHANGED","talents")
        for key,err in pairs(ns.errors) do error(context.." "..key.." "..err) end
        assert(T.available==valid,context.." changed planner availability")
        assert(R.spec==(show and expected or nil),context.." selected "..tostring(R.spec))
        if show then
            local first=R.frame.cells[1]
            assert(first:IsShown() and first.spell.name==name and not first.suggested,context)
        else
            for _,cell in ipairs(R.frame.cells) do assert(not cell:IsShown(),context.." retained a spell") end
        end
    end
    check("30 purchases without currency",true,false)
    assert(T.Budget(34)==25 and not T.PointAdvice())
    spent=25
    check("standard currency with an unambiguous excess",true,false)
    spent=30
    unspent=30
    check("invalid currency units cannot extend the planner",true,false)
    unspent=0
    check("30 purchases with matching currency",true,true)
    assert(T.Total(T.actual)==30 and T.Budget(34)==30 and T.Budget(35)==26 and T.Budget(60)==51)
    assert(not T.PointAdvice() and ns.DiagnosticText():find("live budget 30",1,true))
    unspent=1
    check("one additional unspent point",true,true)
    assert(T.Budget(34)==31 and T.PointAdvice().points==1)
    unspent=0
    missing=2
    check("missing learned definition",true,false)
    assert(T.Budget(34)==25)
    missing=nil
    staged=true
    check("pending edits",false,false)
    staged=false
    nodes[6].ranksPurchased=nil
    spent=25
    check("25 paid and five unconfirmed ranks",true,false)
    spent=nil
    for _,node in ipairs(nodes) do node.ranksPurchased=nil end
    C_SpecializationInfo={GetSpecializationInfo=function(i)
        local count=i==index and 25 or i==index%3+1 and 5 or 0
        return 1000+i,trees[i][1],nil,nil,nil,nil,count
    end}
    check("native summary agrees with all three current rank totals",true,false)
    C_SpecializationInfo=nil
    for _,node in ipairs(nodes) do node.ranksPurchased,node.currentRank,node.activeRank=0,0,0 end
    spent=nil
    check("reset",false,true)
    assert(T.Budget(34)==25 and not T.rankReport.nativeBudget)
end
for token in pairs(spells) do
    for i=1,3 do exercise(token,i,"auto") end
end
exercise("DRUID",2,"tank")
assert(cases==28)
print("Verified rotation points across all 27 trees and both Feral roles")
