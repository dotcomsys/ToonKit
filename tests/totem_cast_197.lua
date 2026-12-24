local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local H,G,C,A=ns.TotemHUD,ns.TotemGuide,ns.TotemCast,ns.ActiveTotems
local settings=ns.db.settings
local combat,inside,known=false,true,{}
local secret={}
function issecretvalue(v) return v==secret end
function InCombatLockdown() return combat end
local function forbidden() error("No programmatic cast, click, binding, macro or targeting") end
CastSpellByID,CastSpellByName,TargetUnit,RunMacroText,SecureActionButton_OnClick=forbidden,forbidden,forbidden,forbidden,forbidden
local base=CreateFrame
local function safe(frame) assert(not frame.protected or not combat,"protected change in combat") end
local count=0
function CreateFrame(kind,name,parent,template)
    local f=base(kind,name,parent)
    if template=="SecureActionButtonTemplate" then
        assert(kind=="Button" and not combat)
        f.protected=true;parent.protected=true;f.attrs={}
        count=count+1
    end
    return f
end
for _,method in ipairs({"SetPoint","ClearAllPoints","SetSize","SetWidth","SetHeight","Hide","Show","SetShown","SetParent","SetFrameStrata","SetFrameLevel","EnableMouse"}) do
    local prior=methods[method]
    methods[method]=function(self,...)
        safe(self)
        if prior then return prior(self,...) end
    end
end
function methods:GetPoint()
    local p=self.points.TOPLEFT or self.points.BOTTOM
    if p then return unpack(p) end
end
function methods:SetAttribute(key,v)
    safe(self);assert(key=="type1" or key=="spell1" or key=="useOnKeyDown")
    self.attrs[key]=v
end
function methods:RegisterForClicks(key) safe(self);self.click=key end
function methods:SetTexture(id) self.texture=id end
function methods:SetAlpha(value) self.alpha=value end
local timers={}
function C_Timer.After(_,fn) timers[#timers+1]=fn end
local function flush()
    local q=timers;timers={}
    for _,fn in ipairs(q) do fn() end
end
local function event(key,...)
    for _,fn in ipairs(ns.events[key] or {}) do
        local src=debug.getinfo(fn,"S").source
        if src:find("UI/Totem",1,true) or src:find("ActiveTotems",1,true) or src:find("Core/Runtime",1,true) then fn(...) end
    end
end
local slots,poisoned={},false
local target=3671
function GetInstanceInfo() return "Dungeon",inside and "party" or "none",1,"",5,nil,nil,43 end
function UnitGUID(unit) if unit=="target" then return "Creature-0-1-2-3-"..target.."-1" end end
function UnitCanAttack(_,unit) return unit=="target" end
function UnitGroupRolesAssigned() return "DAMAGER" end
function GetTotemInfo(slot) return unpack(slots[slot] or {false}) end
function GetTotemTimeLeft() return 18 end
C_UnitAuras={GetAuraDataByIndex=function(unit,i) if unit=="player" and poisoned and i==1 then return {dispelName="Poison"} end end}
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id,bank) assert(bank==0);return known[id] or false end}
C_Spell={GetSpellTexture=function(id) assert(known[id]==true or id==8143);return id end}
for _,spell in pairs(ns.TotemPlans.spells) do
    for i=4,#spell do known[spell[i]]=true end
end
ns.State.class,ns.State.level="SHAMAN",60
event("PLAYER_ENTERING_WORLD");flush()
assert(H.live and C.active and C.root:GetParent()==UIParent and C.root:IsShown())
assert(count==16 and not H.frame.icons[1]:IsShown())
local first=C.buttons.tremor
assert(first.entry.id==8143 and first.priority==1 and C.buttons.stream.entry.id==10463)
local points={}
for key,b in pairs(C.buttons) do
    assert(b.click=="LeftButtonUp" and b.attrs.useOnKeyDown==false)
    assert(b.attrs.type1=="spell" and b.attrs.spell1==b.entry.id)
    assert(b.face.art.texture==b.entry.id and not b:GetScript("OnClick"))
    assert(b:GetParent()==C.root and b:IsShown())
    points[key]=b.points.LEFT
end
assert(C.buttons.poison.priority==nil)
-- The Water counter changes during combat. Bindings, displayed icons and
-- placement stay paired. The actual summon and its duration are separate.
combat=true;event("PLAYER_REGEN_DISABLED");flush()
poisoned=true;event("UNIT_AURA","player");flush()
assert(C.buttons.poison.priority==1 and first.priority==2)
slots[3]={true,"Poison Cleansing Totem",20,120,8166,1,8166}
event("PLAYER_TOTEM_UPDATE")
assert(C.buttons.poison.up and C.buttons.poison.marker.alpha==1)
assert(A.frame:IsShown() and A.frame.cells[3].time:GetText()=="18s")
assert(not C.buttons.stream.up)
slots[3]={true,"Healing Stream Totem",30,120,5394,1,5394}
event("PLAYER_TOTEM_UPDATE")
assert(not C.buttons.poison.up and C.buttons.stream.up)
target=900000;event("PLAYER_TARGET_CHANGED")
assert(C.buttons.poison.priority==1 and not first.priority)
for key,b in pairs(C.buttons) do
    assert(points[key]==b.points.LEFT and b.attrs.spell1==b.face.art.texture)
end
settings.totemClick=false;G.Refresh()
assert(C.active and C.root:IsShown() and ns.deferred.totemCast)
combat=false;event("PLAYER_REGEN_ENABLED");flush()
assert(not C.active and not C.root:IsShown() and H.frame.icons[1]:IsShown())
for _,b in pairs(C.buttons) do assert(not b.attrs.spell1 and not b.attrs.type1) end
assert(A.frame:IsShown())
-- Mid-combat enable stays read-only until bindings can be installed.
combat=true;settings.totemClick=true;G.Refresh()
assert(not C.active and H.frame.icons[1]:IsShown())
combat=false;event("PLAYER_REGEN_ENABLED");flush()
assert(C.active and count==16)
-- Changing priorities under the mouse must not swap the click action.
GameTooltip={SetOwner=function() end,SetText=function() end,AddLine=function() end,Show=function() end,Hide=function() end}
local old=C.buttons.poison.points.LEFT
C.buttons.poison:Fire("OnEnter")
poisoned=false;event("UNIT_AURA","player");flush()
assert(C.pending and old==C.buttons.poison.points.LEFT and not C.buttons.poison.priority)
C.buttons.poison:Fire("OnLeave");flush()
assert(not C.pending and C.buttons.poison.points.LEFT~=old)
known[8143]=secret;known[10463]=false;event("SPELLS_CHANGED")
assert(not first:IsShown() and not first.attrs.spell1 and C.buttons.stream.attrs.spell1==10462)
H.PositionDemo()
assert(not C.active and not A.frame:IsShown() and H.frame.icons[1]:IsShown())
H.EndDemo();assert(C.active and A.frame:IsShown())
H.frame:Fire("OnDragStart");assert(not C.active)
H.frame:ClearAllPoints();H.frame:SetPoint("TOPLEFT",UIParent,"TOPLEFT",400,-183)
H.frame:Fire("OnDragStop")
assert(C.active and C.root.points.TOPLEFT[4]==400 and C.root.points.TOPLEFT[5]==-183)
combat=true;inside=false;event("PLAYER_LEAVING_WORLD")
assert(not H.live and C.active and not A.frame:IsShown())
combat=false;event("PLAYER_REGEN_ENABLED");flush()
assert(not C.active and not H.frame:IsShown() and not C.root:IsShown())
inside=true;SecureActionButton_OnClick=nil;event("PLAYER_ENTERING_WORLD")
assert(not C.active and H.frame.icons[1]:IsShown())
for k,v in pairs(ns.errors) do error(k.." "..v) end
print("Secure totem clicks, ranks, stable combat priorities, active checks, deferred changes, movement and fallback passed")
