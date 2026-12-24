local ns=dofile("tests/load.lua")
local B=assert(ns.SleepingBag)
local now,dead,reads=100,false,0
local auras,timers,changes={},{},{}
local hidden={}
function issecretvalue(v) return v==hidden end
function GetTime() return now end
function UnitIsDeadOrGhost() return dead end
local function lookup(id) reads=reads+1;return auras[id] end
C_UnitAuras={GetPlayerAuraBySpellID=lookup}
C_Timer={After=function(delay,fn)
    assert(delay>0 and delay<=1.01)
    timers[#timers+1]={at=now+delay,fn=fn}
end}
local function advance(seconds)
    now=now+seconds
    for i=#timers,1,-1 do
        if now>=timers[i].at then table.remove(timers,i).fn() end
    end
end
ns.Listen("SLEEPING_BAG_CHANGED",function(left)
    assert(left==B.Remaining())
    changes[#changes+1]=left or "hidden"
end)
local function event(name,...)
    local found=false
    for _,handler in ipairs(ns.events[name] or {}) do
        if debug.getinfo(handler,"S").source:find("SleepingBag.lua",1,true) then
            found=true;handler(...)
        end
    end
    assert(found,name)
end
local function update() event("UNIT_AURA","player") end
local bag={spellId=1331671,auraInstanceID=11,icon=999}
local xp={spellId=429959,applications=1}
-- Ordinary rested areas, placement and the lingering XP buff are irrelevant.
function IsResting() return true end
auras[429961]={spellId=429961};auras[429959]=xp
event("PLAYER_ENTERING_WORLD")
assert(B.Remaining()==nil and #timers==0)
auras[1331671]=bag;auras[429959]=nil
event("UNIT_AURA","party1");event("UNIT_AURA",hidden)
assert(B.Remaining()==nil)
update()
assert(B.Remaining()==60 and changes[1]==60 and B.Icon()==999)
local prior=reads
advance(1);assert(changes[2]==59)
advance(30.75);assert(changes[3]==29 and reads==prior)
update();update()
assert(B.Remaining()==29 and #timers==1)
advance(28.25)
assert(changes[#changes]==0 and B.Remaining()==0 and #timers==0)
update();assert(B.Remaining()==0)
-- Only a confirmed new stack below the maximum begins another minute.
auras[429959]=xp;update();assert(B.Remaining()==60)
advance(30);update();assert(B.Remaining()==30)
advance(30);xp.applications=2;update();assert(B.Remaining()==60)
advance(59.9);xp.applications=3;update();assert(B.Remaining()==0)
advance(1);assert(#timers==0)
auras[1331671]=nil;update()
assert(B.Remaining()==nil and B.Icon()==nil and changes[#changes]=="hidden")

-- Entering at max stacks may refresh the existing buff. Leaving, then
-- re-entering, never allows a delayed callback to reset the newer clock.
auras[1331671]=bag;update();assert(B.Remaining()==60)
advance(4);auras[1331671]=nil;update();advance(.5)
auras[1331671]=bag;update();advance(.5)
assert(B.Remaining()==60 and #timers==1)
advance(4);bag.auraInstanceID=12;update();assert(B.Remaining()==60)
event("PLAYER_DEAD");update();advance(2)
assert(B.Remaining()==nil and #timers==0)
dead=true;event("PLAYER_ALIVE");assert(B.Remaining()==nil)
dead=false;event("PLAYER_UNGHOST");assert(B.Remaining()==60)
event("PLAYER_LEAVING_WORLD");advance(1);update();assert(B.Remaining()==nil)
bag.duration=120;bag.expirationTime=now+85
event("PLAYER_ENTERING_WORLD");assert(B.Remaining()==25)
-- Missing or restricted data cannot start an invented stack or award.
auras[429959]=hidden;update();advance(2)
xp.applications=1;auras[429959]=xp;update();assert(B.Remaining()==23)
auras[1331671]=hidden;update();assert(B.Remaining()==nil)
auras[1331671]={spellId=hidden};update();assert(B.Remaining()==nil)
auras[1331671]=bag;bag.duration=hidden;bag.icon=hidden
C_UnitAuras={};update();assert(B.Remaining()==nil)
C_UnitAuras.GetUnitAuraBySpellID=function(unit,id) assert(unit=="player");return lookup(id) end
event("PLAYER_REGEN_ENABLED");assert(B.Remaining()==60 and B.Icon()==nil)
auras[1331671]=nil;update();advance(4)
assert(#timers==0 and B.Remaining()==nil and not next(ns.errors))
print("Sleeping bag aura entry, deadline, stack updates, exit, reload, death and hidden data passed")
