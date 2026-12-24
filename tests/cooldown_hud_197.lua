local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local R,T,S,settings=ns.RotationGuide,ns.Talents,ns.State,ns.db.settings
local hidden=setmetatable({},{__tostring=function() error("private text") end})
function issecretvalue(value) return rawequal(value,hidden) end
local function blocked() error("the rotation HUD is read-only") end
CastSpellByName,CastSpellByID,TargetUnit,methods.SetAttribute=blocked,blocked,blocked,blocked
function methods:EnableMouse(v) self.mouse=v end
function methods:Clear() self.span=nil;self.timer=nil end
function methods:SetCooldown(a,b,c)
    assert(type(a)=="number" and type(b)=="number" and type(c)=="number")
    self.span={a,b,c}
end
function methods:SetHideCountdownNumbers(v) assert(type(v)=="boolean");self.numbersHidden=v end
function methods:SetCooldownFromDurationObject(clock,clear)
    assert(not issecretvalue(clock) and clear);self.timer=clock
end
local queued,ticker
function C_Timer.After(_,callback) assert(not queued);queued=callback end
function C_Timer.NewTicker(delay,callback)
    assert(delay>=.2 and not ticker)
    ticker={run=callback,Cancel=function() ticker=nil end};return ticker
end
local function fire(name,...)
    for _,fn in ipairs(ns.events[name] or ns.signals[name] or {}) do
        if debug.getinfo(fn,"S").source:find("RotationGuide.lua",1,true) then fn(...);return end
    end
    error("missing rotation event "..name)
end
local function flush()
    local run=assert(queued);queued=nil;run()
    assert(not next(ns.errors),next(ns.errors))
end
local now=100
function GetTime() return now end
local lookup,cdReads,layoutReads=0,0,0
local spells,ids={},{}
local function spell(name)
    if not spells[name] then
        local id=9000000+#ids+1
        local s={name=name,spellID=id,iconID=id+1000,known=true,usable=true,passive=false}
        ids[#ids+1]=s;spells[name]=s;spells[id]=s
    end
    return spells[name]
end
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id,bank) assert(bank==0);return spells[id].known end}
C_Spell={
    GetSpellInfo=function(name) lookup=lookup+1;return spell(name) end,
    IsSpellPassive=function(id) return spells[id].passive end,
    IsSpellUsable=function(id) return spells[id].usable,spells[id].power end,
    GetSpellCharges=function(id) return spells[id].charges end,
    GetSpellChargeDuration=function(id) return spells[id].recharge end,
    GetSpellCooldown=function(id)
        cdReads=cdReads+1
        return spells[id].cd or {isEnabled=true,isActive=false}
    end,
    GetSpellCooldownDuration=function(id) return spells[id].timer end,
}
local suggestion
C_AssistedCombat={
    IsAvailable=function() return suggestion~=nil end,
    GetRotationSpells=function() return {} end,
    GetNextCastSpell=function() return suggestion end,
}
PlayerFrame={
    unit="player",IsForbidden=function() return false end,IsVisible=function() return true end,
    GetEffectiveScale=function() return 1 end,
    GetLeft=function() layoutReads=layoutReads+1;return 20 end,GetRight=function() return 208 end,
    GetBottom=function() return 590 end,GetTop=function() return 670 end,
    SetParent=blocked,SetPoint=blocked,SetScript=blocked,HookScript=blocked,
}
local function choose(class,index,role)
    S.class=class;ns.char.playstyle=role or "auto"
    local trees=ns.Data.gearTrees[class]
    ns.Data.talents[class]={trees={{name=trees[1][1]},{name=trees[2][1]},{name=trees[3][1]}}}
    T.available,T.mismatches,T.totals=true,0,{0,0,0};T.totals[index]=31
    T.Detect();fire("STATE_CHANGED","talents")
end
choose("MAGE",2)
assert(not R.frame and not R.playerFrame and lookup==0 and not ticker)
settings.rotationGuide=true;settings.rotationUnits=true
local expected={
    HUNTER={"Rapid Fire","Rapid Fire","Deterrence"},
    WARRIOR={"Sweeping Strikes","Death Wish","Last Stand"},
    PALADIN={"Divine Favor","Lay on Hands","Hammer of Wrath"},
    PRIEST={"Power Infusion","Power Word: Shield","Shadow Word: Death"},
    MAGE={"Arcane Power","Combustion","Cold Snap"},
    ROGUE={"Cold Blood","Adrenaline Rush","Preparation"},
    WARLOCK={"Amplify Curse","Fel Domination","Shadowburn"},
    SHAMAN={"Fire Nova","Rage of the Farseer","Mana Tide Totem"},
    DRUID={"Innervate","Feral Charge","Nature's Swiftness"},
}
local checked=0
for class,list in pairs(expected) do
    for i,name in ipairs(list) do
        choose(class,i)
        local f,m=R.frame,R.playerFrame
        assert(f:GetWidth()<=420 and f:GetHeight()<=80 and #R.keys==3 and R.keys[3].name==name)
        assert(m:IsShown() and m:GetParent()==UIParent and m.points.BOTTOMLEFT[2]==UIParent)
        assert(m:GetWidth()<=106 and m:GetHeight()==28 and not m.mouse and not m:GetScript("OnUpdate"))
        local seen={}
        for _,c in ipairs(f.cells) do
            if c.spell then assert(not seen[c.spell.id]);seen[c.spell.id]=true end
        end
        for j,c in ipairs(f.keyCells) do
            assert(c.spell and not seen[c.spell.id] and c.heading:GetText()==R.keys[j].tag)
            seen[c.spell.id]=true
            assert(c.text:GetText()=="Ready" and not c:GetScript("OnClick") and c:GetScript("OnDragStart"))
            assert(m.cells[j].spell==c.spell and not m.cells[j].mouse)
            assert(not m.cells[j]:GetScript("OnClick") and not m.cells[j]:GetScript("OnDragStart"))
        end
        checked=checked+1
    end
end
assert(checked==27)
choose("DRUID",2,"tank")
assert(R.spec=="Feral Bear" and R.keys[3].name=="Frenzied Regeneration")
-- Default docking leaves room for the Shaman HUD, both wings and the active row.
choose("SHAMAN",2)
for _,screen in ipairs({{1024,720},{1280,720},{1920,1080},{2560,1440}}) do
    UIParent:SetSize(unpack(screen))
    for _,scale in ipairs({.65,1,1.15,1.5}) do
        settings.scale=scale;fire("SETTINGS_CHANGED","scale")
        local p=R.frame.points.BOTTOM
        local right=(p[4]+R.frame:GetWidth()/2)*scale
        local top=(p[5]+R.frame:GetHeight())*scale
        assert(right<=-289 or top<=math.max(280,math.floor(screen[2]*.315))-40)
        assert(p[5]>0 and right-R.frame:GetWidth()*scale>=-screen[1]*.5)
    end
end
choose("MAGE",2)
local f,m=R.frame,R.playerFrame
local c,mini=f.keyCells[1],m.cells[1]
local interrupt=spell("Counterspell")
assert(c.spell.id==interrupt.spellID)
local beforeLookup,beforeLayout,beforeCD=lookup,layoutReads,cdReads
interrupt.cd={isEnabled=true,isActive=true,startTime=96,duration=13,modRate=1}
fire("SPELL_UPDATE_COOLDOWN");fire("SPELL_UPDATE_CHARGES");fire("SPELL_UPDATE_USABLE");flush()
assert(c.text:GetText()=="Wait" and c.number:GetText()=="9" and c.cooldown.span[2]==13)
assert(mini.number:GetText()=="9" and c.cooldown.numbersHidden and ticker)
assert(lookup==beforeLookup and layoutReads==beforeLayout and cdReads-beforeCD<=8)
local prior=cdReads
now=101;ticker.run()
assert(c.number:GetText()=="8" and mini.number:GetText()=="8" and cdReads==prior)
interrupt.cd=nil;now=109;ticker.run()
assert(c.text:GetText()=="Ready" and not ticker and c.number:GetText()=="")
-- A charge already available can be used while another one refreshes.
interrupt.charges={maxCharges=2,currentCharges=1,isActive=true,cooldownStartTime=105,cooldownDuration=14,chargeModRate=1}
fire("SPELL_UPDATE_CHARGES");flush()
assert(c.charges:GetText()=="1" and c.number:GetText()=="10" and c.text:GetText()=="Ready")
assert(c.cooldown.span[1]==105 and mini.cooldown.span[1]==105 and ticker)
interrupt.charges.currentCharges=0
interrupt.recharge={GetEndTime=function() return 115 end}
fire("SPELL_UPDATE_CHARGES");flush()
assert(c.text:GetText()=="Wait" and c.cooldown.timer==interrupt.recharge and c.number:GetText()=="6")
assert(c.charges:GetText()=="0")
interrupt.recharge.GetEndTime=function() return hidden end
fire("SPELL_UPDATE_CHARGES");flush()
assert(c.number:GetText()=="" and not ticker and c.cooldown.timer==interrupt.recharge)
interrupt.charges.currentCharges=hidden
fire("SPELL_UPDATE_CHARGES");flush()
assert(c.charges:GetText()=="?" and c.text:GetText()=="?" and not c.cooldown.span and not ticker)
interrupt.charges=nil;interrupt.recharge=nil
interrupt.cd={isEnabled=true,isActive=true,startTime=hidden,duration=hidden,modRate=hidden}
interrupt.timer={GetEndTime=function() return hidden end}
fire("SPELL_UPDATE_COOLDOWN");flush()
assert(not ticker and c.cooldown.timer==interrupt.timer and c.number:GetText()=="" and c.state=="Wait")
interrupt.timer=hidden;fire("SPELL_UPDATE_COOLDOWN");flush()
assert(not c.cooldown.timer and not c.cooldown.span and not ticker)
interrupt.cd={isEnabled=true,isActive=true,isOnGCD=true,startTime=108,duration=2,modRate=1}
fire("SPELL_UPDATE_COOLDOWN");flush();assert(c.state=="GCD")
fire("SPELL_UPDATE_USABLE");flush();assert(c.state=="Wait")
interrupt.cd=nil;interrupt.timer=nil
suggestion=interrupt.spellID;fire("PLAYER_TARGET_CHANGED");flush()
assert(f.cells[1].suggested and f.cells[1].border:GetWidth()>f.cells[2].border:GetWidth())
assert(f.title:GetText():find("Next") and not ticker)
for _,k in ipairs(f.keyCells) do assert(not k.spell or k.spell.id~=suggestion) end
assert(m.cells[1].spell.id==suggestion)
suggestion=nil
spell("Ice Block").known=hidden;spell("Ice Barrier").passive=true
fire("SPELLS_CHANGED");flush()
assert(f.keyCells[2].spell.name=="Mana Shield")
-- Unavailable native placement hides the mirror only. No edits to native widgets.
PlayerFrame.unit=hidden;fire("EDIT_MODE_LAYOUTS_UPDATED");flush()
assert(not m:IsShown() and f:IsShown())
PlayerFrame.unit="player";fire("GROUP_ROSTER_UPDATE");flush();assert(m:IsShown())
settings.rotationUnits=false;fire("SETTINGS_CHANGED","rotationUnits")
assert(not m:IsShown() and f:IsShown())
settings.rotationUnits=true;fire("SETTINGS_CHANGED","rotationUnits");assert(m:IsShown())
interrupt.cd={isEnabled=true,isActive=true,startTime=100,duration=100,modRate=1}
fire("SPELL_UPDATE_COOLDOWN");flush();assert(ticker)
fire("SPELL_UPDATE_CHARGES")
settings.rotationGuide=false;fire("SETTINGS_CHANGED","rotationGuide");flush()
assert(not ticker and not m:IsShown() and not f:IsShown())
fire("SPELL_UPDATE_COOLDOWN");fire("SPELLS_CHANGED");fire("GROUP_ROSTER_UPDATE");assert(not queued)
for _,fn in ipairs(ns.events.ADDON_LOADED) do
    if debug.getinfo(fn,"S").source:find("Bootstrap.lua",1,true) then fn("ToonKit") end
end
local run=assert(SlashCmdList.ADVENTURECOMPANION)
ns.Message=function() end
ns.SetSetting=function(k,v)
    assert(k=="rotationGuide")
    settings[k]=v;fire("SETTINGS_CHANGED",k)
end
run("cooldowns ON");assert(f:IsShown() and m:IsShown())
run("cooldowns");assert(not f:IsShown() and not m:IsShown())
settings.positions.rotationGuide={point="CENTER",relative="CENTER",x=10,y=20}
run("cooldowns reset");assert(settings.positions.rotationGuide==nil and f:IsShown())
run("cooldowns invalid");assert(f:IsShown())
run("cooldowns off");assert(not f:IsShown() and not ticker)
print("Cooldown HUD passed 27 trees, Feral Bear, charges, native timers, hidden fields, HUD placement and opt-out")
