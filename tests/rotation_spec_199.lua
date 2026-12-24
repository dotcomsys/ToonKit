-- Exercise /tk refresh through the actual character, trait and rotation handlers.
-- Retain only the HUD subscriber so unrelated windows need no native fixtures.
local ns=dofile("tests/load.lua")
dofile("tests/fixtures/ui.lua")
local R,T,S=ns.RotationGuide,ns.Talents,ns.State
local function handler(list,file)
    for _,fn in ipairs(list) do
        if debug.getinfo(fn,"S").source:find(file,1,true) then return fn end
    end
    error("Missing handler in "..file)
end
handler(ns.events.ADDON_LOADED,"Bootstrap.lua")("ToonKit")
local command=assert(SlashCmdList.ADVENTURECOMPANION)
ns.signals.STATE_CHANGED={handler(ns.signals.STATE_CHANGED,"RotationGuide.lua")}
ns.Journey=nil
S.Inventory=function() return false end
S.Quests=function() return false end
function UnitClass() return "Shaman","SHAMAN",7 end
function UnitRace() return "Orc","Orc",2 end
function UnitLevel() return 34 end
function UnitFactionGroup() return "Horde" end
ns.db.settings.rotationGuide=true
ns.db.settings.rotationUnits=false
ns.char.playstyle="auto"

local secret=setmetatable({},{__tostring=function() error("restricted value") end})
function issecretvalue(value) return rawequal(value,secret) end
Enum={SpellBookSpellBank={Player=0}}
local spells={}
for i,name in ipairs({"Stormstrike","Flame Shock","Healing Wave"}) do
    local spell={spellID=919900+i,name=name,iconID=919950+i}
    spells[name],spells[spell.spellID]=spell,spell
end
C_SpellBook={IsSpellKnown=function(id,bank) return bank==0 and spells[id]~=nil end}
C_Spell={
    GetSpellInfo=function(key) return spells[key] end,
    IsSpellPassive=function() return false end,
    IsSpellUsable=function() return true end,
    GetSpellCooldown=function() return {isEnabled=true,isActive=false} end,
}
local config,staged,spent=42,false,nil
local missingNode,missingDefinition
local split={0,5,0}
local groups={}
for i,tree in ipairs(ns.Data.gearTrees.SHAMAN) do
    groups[i]={groupID=100+i,displayName=tree[1],orderIndex=i}
end
C_ClassTalents={GetActiveConfigID=function() return config end}
C_Traits={
    GetConfigInfo=function() return {treeIDs={70}} end,
    ConfigHasStagedChanges=function() return staged end,
    GetTreeCurrencyInfo=function()
        if spent then return {{traitCurrencyID=11,spent=spent,quantity=25-spent}} end
    end,
    GetGroupDisplayInfoByTreeID=function() return groups end,
    GetTreeNodes=function() return {1,2,3} end,
    GetNodeInfo=function(_,id)
        if id==missingNode then return end
        return {groupIDs={100+id},entryIDs={id},posX=id,posY=1,maxRanks=5,ranksPurchased=split[id]}
    end,
    GetEntryInfo=function(_,id) return {definitionID=id} end,
    GetDefinitionInfo=function(id)
        if id~=missingDefinition then
            return {spellID=920000+id,overrideName=ns.Data.referenceTalents.SHAMAN[id][1][1],overrideIcon=300+id}
        end
    end,
}

local function check(case,spec,spell,complete)
    command("refresh")
    for key,err in pairs(ns.errors) do error(case.." "..key.." "..err) end
    assert(T.available==(complete==true),case.." changed allocation validity")
    assert(R.spec==spec,case.." selected "..tostring(R.spec))
    local first=R.frame.cells[1]
    if spell then
        assert(R.frame:IsShown() and first:IsShown() and first.spell.id==spells[spell].spellID,case)
        assert(not first.suggested,case.." marked a reference as a next cast")
    else
        for _,cell in ipairs(R.frame.cells) do assert(not cell:IsShown(),case.." retained a spell") end
        for _,cell in ipairs(R.frame.keyCells) do assert(not cell:IsShown(),case.." retained a cooldown") end
    end
end
check("Complete graph","Enhancement","Stormstrike",true)
missingDefinition=3
check("Missing unlearned definition","Enhancement","Stormstrike")
assert(T.specKey=="unresolved" and not next(T.actual) and S.role=="unknown")
assert(ns.DiagnosticText():find("Rotation spec: Enhancement (purchased ranks)",1,true))
check("Repeated refresh","Enhancement","Stormstrike")
spent=4
check("Unfinished graph with conflicting spend")
assert(R.frame.title:GetText()=="Check talent point totals")
spent=nil
missingDefinition=2
check("Missing learned definition","Enhancement","Stormstrike")
missingDefinition=nil
check("Restored graph","Enhancement","Stormstrike",true)
staged=true
check("Pending edits")
assert(R.frame.title:GetText()=="Talent changes pending")
staged=false
spent=4
check("Conflicting committed currency")
spent=nil
split={5,5,0}
check("Tied trees",nil,nil,true)
assert(R.frame.title:GetText()=="Talent trees tied")
split={0,0,0}
check("Reset",nil,nil,true)
assert(R.frame.title:GetText()=="No talent points detected")
split={0,5,0}
check("Relearned","Enhancement","Stormstrike",true)
split[3]=secret
check("Unknown competing rank")
split[3]=0
missingNode=2
check("Missing whole node")

-- A different order here catches accidental use of display indices. The ninth
-- return has the largest preview allocation in a different tree.
local ids,names,points={41,42,43},{"Restoration","Elemental","Enhancement"},{8,2,3}
C_SpecializationInfo={GetSpecializationInfo=function(i,inspect,pet)
    if inspect~=false or pet~=false then return end
    return ids[i],names[i],nil,nil,nil,nil,points[i],nil,i==3 and 20 or 0,true
end}
check("Missing node with player summary","Restoration","Healing Wave")
assert(ns.DiagnosticText():find("Rotation spec: Restoration (specialization points)",1,true))
missingNode=3
check("Summary moves already known points between trees")
spent=5
check("All purchases accounted for despite missing node","Enhancement","Stormstrike")
missingNode=nil
split={0,0,0}
check("Rank and summary counts both disagree with spend")
points={0,5,0}
check("Summary agrees with committed currency before ranks arrive","Elemental","Flame Shock")
assert(not T.available and T.specKey=="unresolved")
split={0,5,0}
check("Native ranks take precedence after recovery","Enhancement","Stormstrike",true)
spent=nil
config=nil
points={1,12,2}
check("Missing config with player summary","Elemental","Flame Shock")
points={0,0,0}
check("Preview only")
points={5,5,0}
check("Tied summary")
points={0,0,4}
check("Summary recovers","Enhancement","Stormstrike")
ids[1]=ids[2]
check("Duplicate spec IDs")
ids[1]=41
names[3]="Unknown group"
check("Unknown specialization")
names[3]="Enhancement"
for _,value in ipairs({secret,-1,1.5,26,"0"}) do
    points[1]=value
    check("Unreadable or invalid point count")
end
points[1]=nil
check("Missing point count")
config,missingNode,C_SpecializationInfo=42,nil,nil
check("Graph recovers after missing summary","Enhancement","Stormstrike",true)

-- A player spending points and switching specs should not have to run /tk.
local scheduled
C_Timer.After=function(delay,fn)
    assert(not scheduled and delay==.25,"duplicate character refresh")
    scheduled=fn
end
local function notify(...)
    local revision=T.revision
    for _,event in ipairs({...}) do handler(ns.events[event],"Character.lua")(70) end
    local fn=assert(scheduled)
    scheduled=nil;fn()
    assert(not next(ns.errors) and T.revision==revision+1)
end
split={5,0,0}
groups[1].displayName="Elemental Combat"
notify("TRAIT_NODE_CHANGED_PARTIAL","TRAIT_NODE_CHANGED","TRAIT_TREE_CHANGED","TRAIT_TREE_CURRENCY_INFO_UPDATED")
assert(R.spec=="Elemental" and R.frame.cells[1].spell.name=="Flame Shock")
split={0,0,5}
notify("ACTIVE_TALENT_GROUP_CHANGED")
assert(R.spec=="Restoration" and R.frame.cells[1].spell.name=="Healing Wave")
print("Verified repeated rotation refresh, partial traits, committed specialization totals and reset")
