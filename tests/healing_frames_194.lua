local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local H,T,S=ns.HealingFrames,ns.Talents,ns.State
local combat,raid,protected=false,false,0
local actors={player=100,party1=72,party2=41}
local function event(name,...)
    for _,fn in ipairs(ns.events[name] or {}) do
        local file=debug.getinfo(fn,"S").source
        if file:find("HealingFrames.lua",1,true) or file:find("Core/Runtime.lua",1,true) then fn(...) end
    end
end
local function nativeChange()
    assert(not combat,"attempt to configure a protected frame during combat")
    protected=protected+1
end
function InCombatLockdown() return combat end
local create=CreateFrame
function CreateFrame(kind,name,parent,template)
    nativeChange()
    local b=create(kind,name,parent);b.template=template
    return b
end
function methods:SetAttribute(key,value)
    nativeChange()
    self.attr=self.attr or {};self.attr[key]=value
end
function methods:RegisterForClicks(left,right)
    nativeChange()
    assert(left=="LeftButtonUp" and right=="RightButtonUp")
    self.clickable=true
end
function methods:IsVisible() return self:IsShown() and (not self.parent or self.parent:IsVisible()) end
function methods:SetValue(value) self.healthValue=value end
function methods:SetStatusBarColor(r,g,b) self.tone={r,g,b} end
function methods:StartMoving() nativeChange();self.dragged=true end
function methods:StopMovingOrSizing() nativeChange();self.dragged=false end
function SecureUnitButton_OnClick() error("only the client may dispatch a click") end
function CastSpellByID() error("automatic spell cast") end
function TargetUnit() error("automatic targeting") end
function RegisterStateDriver(panel,key,rule)
    nativeChange();assert(key=="visibility")
    panel.rule=rule
end
function UnregisterStateDriver(panel) nativeChange();panel.rule=nil end
function RegisterUnitWatch(b) nativeChange();b.watch=true end
function UnregisterUnitWatch(b) nativeChange();b.watch=nil end
local function roster()
    local f=H.frame
    assert(f.party.rule=="[group:raid] hide; show" and f.raid.rule=="[group:raid] show; hide")
    f.party:SetShown(not raid);f.raid:SetShown(raid)
    for token,b in pairs(H.rows) do
        assert(b.watch and b.attr.unit==token)
        b:SetShown(actors[token]~=nil)
    end
    event("GROUP_ROSTER_UPDATE")
end
local secret={}
function issecretvalue(value) return value==secret end
function UnitName(unit) if actors[unit]==secret then return secret end;return unit end
function UnitHealth(unit) return actors[unit] end
function UnitHealthMax() return 100 end
function UnitIsConnected(unit) return unit~="party2" end
function UnitIsDeadOrGhost(unit) return actors[unit]==0 end

Enum={SpellBookSpellBank={Player=0}}
local spells={
    [635]={"Holy Light",1},[639]={"Holy Light",2},[647]={"Holy Light",3},
    [19750]={"Flash of Light",1},[2050]={"Lesser Heal",1},[2054]={"Heal",1},
    [2060]={"Greater Heal",1},[2061]={"Flash Heal",1},
    [5185]={"Healing Touch",1},[8936]={"Regrowth",1},
    [331]={"Healing Wave",1},[8004]={"Lesser Healing Wave",1},
}
local book={639,635,647,19750}
C_Spell={GetSpellInfo=function(id) if spells[id] then return {name=spells[id][1]} end end}
C_SpellBook={
    GetNumSpellBookSkillLines=function() return 1 end,
    GetSpellBookSkillLineInfo=function() return {isGuild=false,itemIndexOffset=0,numSpellBookItems=#book} end,
    GetSpellBookItemInfo=function(i,bank) assert(bank==0);return {spellID=book[i]} end,
    GetSpellBookItemName=function(i) local spell=spells[book[i]];return spell[1],"Rank "..spell[2] end,
    IsSpellKnown=function(id) return id~=647 end,
}
local function build(class,index)
    S.class=class
    ns.Data.talents=ns.Data.talents or {}
    local trees={}
    for i,spec in ipairs(ns.Data.gearTrees[class]) do trees[i]={name=spec[1],talents={}} end
    ns.Data.talents[class]={trees=trees}
    T.nativeDefinitions=true;T.available=true;T.mismatches=0
    T.totals={0,0,0};T.totals[index]=31
    T.Detect()
    ns.Emit("STATE_CHANGED","talents")
end
local function toggle(state) ns.Preferences.Set("healingFrames",state) end
build("PALADIN",1)
assert(ns.db.settings.healingFrames==false and not H.frame)
ns.char.playstyle="healer"
build("PALADIN",2)
toggle(true)
assert(not H.frame and H.Status():find("confirmed"))
build("PRIEST",3)
assert(not H.frame)
local watch=RegisterUnitWatch;RegisterUnitWatch=nil
build("PALADIN",1)
assert(not H.frame and H.Status():find("unavailable"))
RegisterUnitWatch=watch
local known=C_SpellBook.IsSpellKnown;C_SpellBook.IsSpellKnown=nil
H.Refresh()
assert(not H.frame and H.Status():find("spellbook"))
C_SpellBook.IsSpellKnown=known
H.Refresh()
assert(H.active and H.frame:IsShown() and H.frame.points.LEFT[4]==52 and H.frame.points.LEFT[5]==0)
roster()
local row=H.rows.party1
assert(row:IsVisible() and H.rows.player:IsVisible() and not H.rows.party3:IsVisible())
assert(row.template=="SecureUnitButtonTemplate" and row.clickable and not row:GetScript("OnClick"))
assert(row.attr.type1=="spell" and row.attr.spell1==639 and row.attr.type2=="spell" and row.attr.spell2==19750)
assert(not row.attr.macro and not row.attr.macrotext and not row.attr["shift-type1"])
assert(row.amount:GetText()=="72%" and row.health.healthValue==.72 and H.rows.party2.amount:GetText()=="Offline")
local lines={}
GameTooltip={SetOwner=function() end,SetText=function() end,AddLine=function(_,text) lines[#lines+1]=text end,Show=function() end}
row:Fire("OnEnter")
assert(lines[1]:find("Left click") and lines[1]:find("Rank 2") and lines[2]:find("Flash of Light"))
H.frame:Fire("OnDragStart")
assert(H.frame.dragged)
H.frame:SetPoint("TOPLEFT",UIParent,"TOPLEFT",21,-65)
H.frame:Fire("OnDragStop")
assert(ns.db.settings.positions.healingFrames.x==21 and not H.frame.dragged)
local initial=protected
ns.Emit("STATE_CHANGED")
ns.Emit("STATE_CHANGED","talents")
assert(protected==initial,"unchanged clicks were reconfigured")
combat=true
H.frame:Fire("OnDragStart")
assert(not H.frame.dragged)
actors.party1=0;event("UNIT_HEALTH","party1")
assert(row.amount:GetText()=="Dead")
actors.party1=secret;event("UNIT_HEALTH","party1")
assert(row.amount:GetText()=="?" and row.title:GetText()=="party1")
assert(row.health.tone[1]<row.health.tone[3])
CurveConstants={ZeroToOne={}}
function UnitHealthPercent(unit,_,curve) assert(curve==CurveConstants.ZeroToOne);return secret end
event("UNIT_HEALTH","party1")
assert(row.health.healthValue==secret and row.amount:GetText()=="?")
event("UNIT_HEALTH",secret)
raid=true;actors.raid1=88;actors.raid40=17;roster()
assert(not row:IsVisible() and H.rows.raid40:IsVisible() and H.rows.raid40.amount:GetText()=="17%")
toggle(false)
assert(H.active and H.Status():find("combat") and protected==initial)
combat=false;event("PLAYER_REGEN_ENABLED")
assert(not H.active and not H.frame:IsShown() and not row.watch and not row.attr.type1)
raid=false
book={2050}
build("PRIEST",1);toggle(true)
assert(H.active and row.attr.spell1==2050 and not row.attr.type2 and H.Status():find("Unavailable"))
book={2054,2061}
build("PRIEST",2)
assert(row.attr.spell1==2054 and row.attr.spell2==2061)
book={2060,2054,2061}
H.Refresh();assert(row.attr.spell1==2060)
book={5185,8936}
build("DRUID",3)
assert(H.active and row.attr.spell1==5185 and row.attr.spell2==8936)
book={331,8004}
ns.db.settings.positions.healingFrames=nil
build("SHAMAN",3)
assert(H.active and row.attr.spell1==331 and row.attr.spell2==8004)
assert(H.frame.points.LEFT[4]>32+308)
assert(UIParent:GetHeight()/2-H.frame.points.LEFT[5]-H.frame:GetHeight()/2>430)
T.available=false;T.Detect();H.Refresh()
assert(not H.active and not H.frame:IsShown())
build("SHAMAN",3)
assert(H.active)
combat=true
initial=protected
build("SHAMAN",1)
assert(protected==initial and H.active and H.Status():find("combat"))
combat=false;event("PLAYER_REGEN_ENABLED")
assert(not H.active and not H.frame:IsShown())
for k,v in pairs(ns.errors) do error(k.." "..v) end
print("Healing spec checks, spell ranks, secure party and raid buttons, secret health, combat and opt-out passed")
