local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local T,G=assert(ns.TotemUnits),ns.TotemGuide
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
        if file:find("TotemUnits.lua",1,true) or file:find("TotemGuide.lua",1,true) then fn(...) end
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
function GetInstanceInfo() return "Test", "party",1,"Normal",5,nil,nil,43 end
local auras={party1={{dispelName="Poison"},{dispelName="Disease"}}}
local known={[8143]=true,[8166]=true,[8170]=true,[5394]=true,[10463]=true,[25361]=true}
local checks=0
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id,bank) assert(bank==0);checks=checks+1;return known[id] or false end}
C_Spell={GetSpellTexture=function(id) return id end}
C_UnitAuras={GetAuraDataByIndex=function(unit,i,filter)
    assert(filter=="HARMFUL");return (auras[unit] or {})[i]
end}
local function has(row,id)
    for _,icon in ipairs(row.icons) do if icon:IsShown() and icon.texture==id then return true end end
    return false
end
local function count(rows)
    local n=0
    for _,row in pairs(rows) do if row:IsShown() then n=n+1 end end
    return n
end

-- Enter through the real dungeon visit and encounter matching callbacks.
ns.State.class,ns.State.level="SHAMAN",60
event("PLAYER_ENTERING_WORLD")
local f=G.frame
assert(ns.TotemHUD.live and not f:IsShown())
ns.TotemHUD.frame.detail:Fire("OnClick")
assert(f and f:IsShown())
local rows=assert(f.unitRows)
assert(count(rows)==6 and has(rows.target,8143))
local tank=rows.party1
assert(tank.hp:GetText()=="42%" and tank.bar.barValue==.42 and tank.name:GetText()=="Tank")
assert(tank.need:GetText():find("Poison") and tank.need:GetText():find("Disease"))
assert(has(tank,8166) and has(tank,8170) and has(tank,10463) and not has(tank,5394))
assert(not has(rows.player,8166) and not has(rows.target,8170))
local tip={}
GameTooltip={SetOwner=function() end,SetText=function() end,AddLine=function(_,s) tip[#tip+1]=s end,Show=function() end}
tank:Fire("OnEnter")
local help=table.concat(tip,"\n")
assert(help:find("Poison Cleansing") and help:find("Disease Cleansing") and help:find("one Water"))
assert(not tank:GetScript("OnClick") and not tank:GetScript("OnUpdate"))
local before=checks
hp.party1=100;event("UNIT_HEALTH","party1")
assert(not has(tank,10463) and has(tank,8166) and checks==before)
online.party1=false;event("UNIT_CONNECTION","party1")
assert(tank.hp:GetText()=="Offline" and not has(tank,8166))
online.party1=true;alive.party1=false;event("UNIT_FLAGS","party1")
assert(tank.hp:GetText()=="Dead" and not has(tank,8170))
alive.party1=true
tokens.party1=secret;hp.party1=secret;auras.party1={{dispelName=secret}}
event("GROUP_ROSTER_UPDATE")
assert(tank.hp:GetText()=="?" and tank.name:GetText()=="party1" and not has(tank,10463) and not has(tank,8166))
CurveConstants={ZeroToOne={}}
function UnitHealthPercent(unit,predicted,curve) assert(curve==CurveConstants.ZeroToOne);return secret end
event("UNIT_HEALTH","party1");event("UNIT_HEALTH",secret)
assert(tank.bar.barValue==secret and tank.hp:GetText()=="?" and not has(tank,10463))
tokens.party1="Member";hp.party1=56;auras.party1={{dispelName="Disease"}}
known[10463]=false;known[8170]=secret
event("GROUP_ROSTER_UPDATE")
assert(tank.need:GetText()=="Disease" and has(tank,5394) and not has(tank,8170))
f.role:Fire("OnClick");f.role:Fire("OnClick")
assert(rows.player.need:GetText()=="Healer" and has(tank,5394))
tokens.boss1,tokens.boss2="Enemy","Second boss"
guid.boss1=guid.target;guid.boss2="Creature-0-1-2-3-900001-2"
event("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
assert(count(rows)==7 and rows.boss1.selected and not rows.target:IsShown() and has(rows.boss1,8143))
assert(not has(rows.boss2,8143))
tokens.target="Other";guid.target=nil
event("PLAYER_TARGET_CHANGED")
assert(not rows.target:IsShown() and not rows.boss1.selected)
tokens.boss1,tokens.boss2,guid.boss1,guid.boss2=nil,nil,nil,nil
tokens.target="Enemy";guid.target="Creature-0-1-2-3-900000-1"
event("PLAYER_TARGET_CHANGED")
assert(count(rows)==6 and rows.target:IsShown() and not has(rows.target,8143))
assert(T.Draw(f,40,function() return {} end,{},"dps")==220)
tokens.party1=nil;event("GROUP_ROSTER_UPDATE")
assert(not tank:IsShown() and count(rows)==5)
settings.totemUnits=false;G.Refresh()
assert(f:IsShown() and count(rows)==0)
settings.totemUnits=true;G.Refresh()
assert(count(rows)==5)
event("PLAYER_LEAVING_WORLD")
assert(not f:IsShown())
for k,v in pairs(ns.errors) do error(k.." "..v) end
print("Totem unit rows, boss identity, party needs, matching learned heals, hidden values and opt-out passed")
