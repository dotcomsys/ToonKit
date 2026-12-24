local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local H,G,B=ns.TotemHUD,ns.TotemGuide,ns.TotemBadges
local settings=ns.db.settings
assert(settings.totemUnits)
local secret={}
function issecretvalue(value) return value==secret end
local function forbidden() error("unit hints cannot cast, bind or target") end
CastSpellByID,CastSpellByName,TargetUnit,methods.SetAttribute=forbidden,forbidden,forbidden,forbidden
function methods:SetValue(value) self.barValue=value end
function methods:SetTexture(id) self.texture=id end
local function event(name,...)
    for _,fn in ipairs(ns.events[name] or {}) do
        local file=debug.getinfo(fn,"S").source
        if file:find("UI/Totem",1,true) then fn(...) end
    end
end
local tokens={player="You",party1="Tank",party2="DPS",party3="Ally",party4="Other",target="Enemy"}
local hp={player=100,party1=42,party2=100,party3=100,party4=100,target=62}
local guid={target="Creature-0-1-2-3-3671-1"}
local alive,online={},{}
function UnitName(unit) return tokens[unit] end
function UnitExists(unit) return tokens[unit]~=nil end
function UnitGUID(unit) return guid[unit] end
function UnitIsUnit(a,b) return a==b end
function UnitCanAttack(from,to) return from=="player" and to=="target" and guid.target~=nil end
function UnitGroupRolesAssigned(unit) return unit=="player" and "DAMAGER" or unit=="party1" and "TANK" or "NONE" end
function UnitHealth(unit) return hp[unit] end
function UnitHealthMax(unit) return 100 end
function UnitIsConnected(unit) return online[unit]~=false end
function UnitIsDeadOrGhost(unit) return alive[unit]==false end
local kind="none"
function GetInstanceInfo() return "Test", kind,1,"Normal",5,nil,nil,43 end
local auras={party1={{dispelName="Poison"},{dispelName="Disease"}}}
local known={[8143]=true,[8166]=true,[8170]=true,[5394]=true,[10463]=true,[25361]=true}
local checks=0
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id,bank) assert(bank==0);checks=checks+1;return known[id] or false end}
C_Spell={GetSpellTexture=function(id) return id end}
C_UnitAuras={GetAuraDataByIndex=function(unit,i,filter)
    assert(filter=="HARMFUL");return (auras[unit] or {})[i]
end}

local timers={}
function C_Timer.After(delay,fn) timers[#timers+1]={delay,fn} end
local function flush()
    local t=timers;timers={}
    for _,pair in ipairs(t) do pair[2]() end
end
local combat=false
function InCombatLockdown() return combat end
function methods:EnableMouse(value) self.mouse=value end
local function native(token,x,y,w,h)
    return {unit=token,visible=true,scale=1,x=x,
        IsVisible=function(f) return f.visible end,
        IsForbidden=function(f) return f.forbidden end,
        GetLeft=function(f) return f.x end, GetRight=function() return x+w end,
        GetTop=function() return y+h end, GetBottom=function() return y end,
        GetEffectiveScale=function(f) return f.scale end,
        SetParent=forbidden,SetPoint=forbidden,SetAttribute=forbidden,SetScript=forbidden,HookScript=forbidden}
end
TargetFrame=native("target",234,590,192,72)
PlayerFrame=native("player",14,590,186,72)
PartyFrame={MemberFrame1=native(nil,15,460,160,48)}
PartyFrame.MemberFrame1.unitToken="party1"
BossTargetFrameContainer={BossTargetFrames={native("boss1",1000,445,180,62)}}
local function icon(f,n,id)
    assert(f and f:IsShown() and f.icons[n]:IsShown() and f.icons[n].art.texture==id,id)
end
local function adjacent(f,x)
    assert(f.attached and f:GetParent()==UIParent and f.mouse==false)
    local p=assert(f.points.BOTTOMLEFT)
    assert(p[2]==UIParent and p[4]==x,p[4])
    for _,b in ipairs(f.icons) do assert(b.mouse==false and not b:GetScript("OnClick")) end
end
-- Explicit positioning outside a dungeon shows a time-limited sample.
ns.State.class="SHAMAN";ns.State.level=60
event("PLAYER_ENTERING_WORLD");assert(not H.frame)
H.PositionDemo()
local hud=H.frame
assert(hud:IsShown() and not H.live and H.positioning and not G.frame)
hud:Fire("OnDragStart")
assert(hud.moving)
hud:ClearAllPoints();hud:SetPoint("TOPLEFT",UIParent,"TOPLEFT",330,-200)
hud:Fire("OnDragStop")
assert(settings.positions.totemHUD.x==330 and not settings.positions.totemGuide)
flush();assert(not hud:IsShown() and not H.positioning)
H.PositionDemo(true);assert(not settings.positions.totemHUD)
hud.detail:Fire("OnClick");assert(not hud:IsShown())
kind="party";event("PLAYER_ENTERING_WORLD");flush()
assert(H.live and hud:IsShown() and not G.frame:IsShown() and hud:GetParent()==UIParent)
assert(hud.context:GetText()=="Lady Anacondra" and not hud:GetScript("OnUpdate"))
icon(hud,1,8166)
local b=B.badges
icon(b.target,1,8143);adjacent(b.target,431)
icon(b.party1,1,8166);icon(b.party1,2,8170);icon(b.party1,3,10463);adjacent(b.party1,180)
assert(not b.party2 and not b.player)
-- Health must stay live while the detail window remains closed.
combat=true;hp.party2=51
event("UNIT_HEALTH","party2");icon(b.party2,1,10463)
assert(not b.party2.attached and b.party2.caption:GetText():find("DPS"))
hp.party2=secret;event("UNIT_HEALTH","party2");assert(not b.party2:IsShown())
hud:Fire("OnDragStart");assert(not hud.moving)
auras.party1={};event("UNIT_AURA","party1");flush()
icon(b.party1,1,10463);assert(not b.party1.icons[2]:IsShown())
hp.party1=100;event("UNIT_HEALTH","party1");assert(not b.party1:IsShown())
tokens.boss1="Boss";guid.boss1=guid.target
event("INSTANCE_ENCOUNTER_ENGAGE_UNIT");flush()
icon(b.boss1,1,8143);icon(b.target,1,8143)
assert(b.boss1.attached and b.boss1.points.BOTTOMLEFT[4]<1000)
TargetFrame.x=secret;event("UI_SCALE_CHANGED");flush()
assert(not b.target:IsShown() and b.boss1:IsShown())
TargetFrame.x=234;tokens.boss1=nil;guid.boss1=nil
event("INSTANCE_ENCOUNTER_ENGAGE_UNIT");flush()
assert(not b.boss1:IsShown());adjacent(b.target,431)

-- Compact party slots may be reordered, forbidden, hidden or rescaled.
PartyFrame.MemberFrame1.visible=false
local first=native("party3",200,200,80,36)
local fourth=native("party4",110,500,136,40)
fourth.displayedUnit="party1";fourth.scale=.8
CompactPartyFrame={memberUnitFrames={first,nil,nil,fourth}}
auras.party1={{dispelName="Poison"}};event("GROUP_ROSTER_UPDATE");flush()
adjacent(b.party1,(110+136)*.8+5)
fourth.displayedUnit=secret;event("EDIT_MODE_LAYOUTS_UPDATED");flush()
assert(not b.party1.attached and b.party1.caption:GetText():find("Tank"))
fourth.displayedUnit="party4";first.unit="party1"
event("GROUP_ROSTER_UPDATE");flush()
adjacent(b.party1,285)
first.forbidden=true;event("UI_SCALE_CHANGED");flush()
assert(not b.party1.attached)
online.party1=false;event("UNIT_CONNECTION","party1")
assert(not b.party1:IsShown())
combat=false
hud.role:Fire("OnClick");hud.role:Fire("OnClick")
assert(hud.role.text:GetText()=="Heal")
hud.detail:Fire("OnClick");assert(G.frame:IsShown())
hud.detail:Fire("OnClick");assert(not G.frame:IsShown() and hud:IsShown())
settings.totemUnits=false;G.Refresh()
for _,f in pairs(b) do assert(not f:IsShown()) end
assert(hud:IsShown())
settings.totemUnits=true;G.Refresh();assert(b.target:IsShown())
hud.detail:Fire("OnClick");G.frame.close:Fire("OnClick")
assert(not hud:IsShown() and not b.target:IsShown())
H.PositionDemo();assert(H.live and hud:IsShown());flush()
assert(not H.positioning and hud:IsShown())
event("PLAYER_LEAVING_WORLD");flush()
assert(not H.live and not hud:IsShown() and not b.target:IsShown())
kind="raid";event("PLAYER_ENTERING_WORLD");assert(not hud:IsShown())
for key,err in pairs(ns.errors) do error(key.." "..err) end
print("Totem HUD, native target and boss, reordered party, badges, secret layout, combat and positioning passed")
