local ns=dofile("tests/load.lua")
local widget=dofile("tests/fixtures/ui.lua")
local R,T,S=ns.RotationGuide,ns.Talents,ns.State
local function fire(name,...)
    for _,fn in ipairs(ns.events[name] or ns.signals[name] or {}) do
        if debug.getinfo(fn,"S").source:find("RotationGuide.lua",1,true) then fn(...);return end
    end
    error("Missing Rotation Guide handler "..name)
end
local timer
C_Timer.After=function(delay,callback)
    assert(not timer and delay>0)
    timer=callback
end
local function flush()
    local fn=assert(timer)
    timer=nil;fn()
    assert(not next(ns.errors),next(ns.errors))
end
local secret=setmetatable({},{__tostring=function() error("read hidden field") end})
function issecretvalue(value) return rawequal(value,secret) end
Enum={SpellBookSpellBank={Player=0}}
local byName,byID={},{}
local nextID,reads,cooldownReads=9000000,0,0
local function define(name)
    if byName[name] then return byName[name] end
    nextID=nextID+1
    local entry={spellID=nextID,name=name,iconID=nextID+1000,known=true,usable=true,passive=false}
    byName[name]=entry;byID[nextID]=entry
    return entry
end
local available,suggestion,rotation=false,nil,nil
C_AssistedCombat={
    IsAvailable=function() return available,true end,
    GetNextCastSpell=function(visible) assert(available==true and visible==false);return suggestion end,
    GetRotationSpells=function() return rotation end,
}
C_SpellBook={IsSpellKnown=function(id,bank) assert(bank==0);return byID[id].known,true end}
C_Spell={
    GetSpellInfo=function(key)
        reads=reads+1
        if type(key)=="number" then return byID[key] end
        return define(key)
    end,
    IsSpellPassive=function(id) return byID[id].passive end,
    IsSpellUsable=function(id) return byID[id].usable,byID[id].power end,
    GetSpellCooldown=function(id)
        cooldownReads=cooldownReads+1
        return byID[id].cd or {startTime=0,duration=0,isEnabled=true}
    end,
    GetSpellCooldownDuration=function(id) return byID[id].timer end,
}
function widget:Clear() self.times=nil;self.clock=nil end
function widget:SetCooldown(a,b,c) assert(a~=secret and b~=secret and c~=secret);self.times={a,b,c} end
function widget:SetCooldownFromDurationObject(clock,clear) assert(clock~=secret and clear);self.clock=clock end
function widget:StartMoving() self.moved=true;self:ClearAllPoints();self:SetPoint("TOPLEFT",UIParent,"TOPLEFT",82,-38) end
function IsControlKeyDown() return false end
assert(ns.db.settings.rotationGuide==false)
fire("PLAYER_ENTERING_WORLD");fire("SPELL_UPDATE_COOLDOWN")
assert(not R.frame and not timer and reads==0)
ns.db.settings.rotationGuide=true;fire("SETTINGS_CHANGED","rotationGuide")
assert(not R.frame and reads==0)

-- Exercise every role with the native display order deliberately rotated.
local first={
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
local function choose(class,index,role)
    S.class=class
    local trees=ns.Data.gearTrees[class]
    ns.Data.talents[class]={trees={{name=trees[2][1]},{name=trees[3][1]},{name=trees[1][1]}}}
    ns.char.playstyle=role or "auto"
    T.available,T.mismatches,T.totals=true,0,{0,0,0}
    T.totals[({3,1,2})[index]]=31
    T.Detect()
    fire("STATE_CHANGED","talents")
end
local tested=0
for class,trees in pairs(ns.Data.gearTrees) do
    for i,tree in ipairs(trees) do
        choose(class,i)
        assert(R.spec==(tree[1]=="Feral Combat" and "Feral Cat" or tree[1]))
        local cell=R.frame.cells[1]
        assert(cell.spell.name==first[class][i] and not cell.suggested and cell.text:GetText()=="Ready")
        assert(R.frame.title:GetText():find("Reference") and R.frame:IsShown() and #R.frame.cells==5)
        assert(not cell:GetScript("OnClick") and not R.frame:GetScript("OnUpdate"))
        tested=tested+1
    end
end
assert(tested==27)
choose("DRUID",2,"tank")
assert(R.spec=="Feral Bear" and R.frame.cells[1].spell.name=="Maul")
T.available=false;T.Detect();fire("STATE_CHANGED","talents")
assert(not R.spec and R.frame.title:GetText()=="Waiting for specialization" and not R.frame.cells[1]:IsShown())

choose("MAGE",2)
local f=R.frame
assert(f.points.BOTTOM[5]==190)
local fireball=byName.Fireball
fireball.known=false;byName["Fire Blast"].passive=true;byName.Scorch.known=secret
fire("SPELLS_CHANGED");flush()
assert(f.cells[1].spell.name=="Pyroblast" and not f.cells[4]:IsShown())
local firstCell=f.cells[1]
local spell=byID[firstCell.spell.id]
spell.cd={startTime=35,duration=17,isEnabled=true,modRate=1}
local prior=reads;local previousCD=cooldownReads
fire("SPELL_UPDATE_COOLDOWN");fire("SPELL_UPDATE_USABLE");fire("SPELL_UPDATE_CHARGES");flush()
assert(firstCell.state=="Wait" and firstCell.cooldown.times[2]==17)
assert(reads==prior and cooldownReads-previousCD<=5)
spell.cd={startTime=secret,duration=secret,isEnabled=true,modRate=secret}
fire("SPELL_UPDATE_COOLDOWN");flush()
assert(firstCell.state=="?" and not firstCell.cooldown.times)
spell.cd.isActive=true;spell.timer={}
fire("SPELL_UPDATE_COOLDOWN");flush()
assert(firstCell.state=="Wait" and firstCell.cooldown.clock==spell.timer)
spell.cd=nil;spell.timer=nil;spell.usable=secret;spell.power=true
fire("SPELL_UPDATE_USABLE");flush();assert(firstCell.state=="?")
spell.usable=false;fire("SPELL_UPDATE_USABLE");flush();assert(firstCell.state=="Power")
spell.usable=true;spell.power=false
available=true;suggestion=fireball.spellID
fire("PLAYER_TARGET_CHANGED");flush();assert(not firstCell.suggested)
suggestion=secret;fire("SPELL_UPDATE_COOLDOWN");flush();assert(not firstCell.suggested)
suggestion=byName.Combustion.spellID;fire("ASSISTED_COMBAT_ACTION_SPELL_CAST");flush()
assert(firstCell.suggested and firstCell.spell.id==suggestion and f.title:GetText():find("Next"))
for i=2,5 do assert(not f.cells[i].spell or f.cells[i].spell.id~=suggestion) end
local hovered
GameTooltip={SetOwner=function(_,owner) assert(owner==firstCell) end,SetSpellByID=function(_,id) hovered=id end,
    AddLine=function() end,Show=function() end,Hide=function() end}
firstCell:Fire("OnEnter");assert(hovered==suggestion)
local localized=define("Boule de feu")
rotation={secret,fireball.spellID,localized.spellID,localized.spellID,byName.Combustion.spellID}
suggestion=nil;fire("SPELLS_CHANGED");flush()
assert(R.gameList and firstCell.spell.id==localized.spellID and not firstCell.suggested)
assert(f.title:GetText():find("Reference") and f.cells[2].spell.id==byName.Combustion.spellID and not f.cells[3]:IsShown())
available=secret;fire("PLAYER_TARGET_CHANGED");flush()
assert(not firstCell.suggested and firstCell.spell.name=="Pyroblast")
ns.db.settings.locked=true;firstCell:Fire("OnDragStart");assert(not f.moved)
ns.db.settings.locked=false;firstCell:Fire("OnDragStart");firstCell:Fire("OnDragStop")
assert(ns.db.settings.positions.rotationGuide.x==82 and ns.db.settings.positions.rotationGuide.y==-38)
C_SpellBook=nil;fire("SPELLS_CHANGED");flush()
assert(not firstCell:IsShown() and f.title:GetText()=="No known reference spells")
fire("SPELL_UPDATE_COOLDOWN")
ns.db.settings.rotationGuide=false;fire("SETTINGS_CHANGED","rotationGuide");flush()
prior=reads;fire("PLAYER_ENTERING_WORLD");fire("SPELLS_CHANGED");fire("SPELL_UPDATE_COOLDOWN")
assert(not f:IsShown() and not timer and reads==prior)
print("Rotation guide tested all 27 trees and Feral Bear, spellbook, timers, native suggestions, secrets and opt-out")
