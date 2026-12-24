local addonName, ns = ...
local B={};ns.SleepingBag=B
-- Forever's November 17 Camping hotfix added Resting only inside the bag.
-- Unroll Bag is a placement cast. Well-Rested can persist for two hours.
local resting,wellRested=1331671,429959
local session,paused

-- False means the aura is absent. A missing API or unreadable result is
-- unknown and cannot establish an increase in Well-Rested stacks.
local function playerAura(id)
    local api=C_UnitAuras
    local aura,method
    if api and type(api.GetPlayerAuraBySpellID)=="function" then
        method="GetPlayerAuraBySpellID"
        aura=ns.API.Call("C_UnitAuras",method,id)
    elseif api and type(api.GetUnitAuraBySpellID)=="function" then
        method="GetUnitAuraBySpellID"
        aura=ns.API.Call("C_UnitAuras",method,"player",id)
    else return end
    if ns.API.errors["C_UnitAuras."..method] or type(issecretvalue)=="function" and issecretvalue(aura) then return end
    if aura==nil then return false end
    if type(aura)=="table" and ns.Safe(aura.spellId)==id then return aura end
end

local function stacks()
    local buff=playerAura(wellRested)
    if buff==false then return 0 end
    local n=buff and ns.Safe(buff.applications)
    if n==1 or n==2 or n==3 then return n end
end
function B.Remaining()
    if session then return math.max(0,math.ceil(session.finish-GetTime())) end
end
function B.Icon()
    return session and session.icon
end
local function clear()
    if not session then return end
    session=nil
    ns.Emit("SLEEPING_BAG_CHANGED",nil)
end
local function tick(active)
    if session~=active then return end
    local left=active.finish-GetTime()
    local seconds=math.max(0,math.ceil(left))
    if active.last~=seconds then
        active.last=seconds
        ns.Emit("SLEEPING_BAG_CHANGED",seconds)
    end
    if seconds>0 and C_Timer and C_Timer.After then
        -- Derive each tick from the deadline so late frames do not accumulate.
        C_Timer.After(math.max(.01,left-seconds+1),function() ns.Invoke("sleepingBagTick",tick,active) end)
    end
end
local function refresh()
    if paused or not ns.char then return end
    if type(UnitIsDeadOrGhost)=="function" and ns.Safe(UnitIsDeadOrGhost("player"),true) then return clear() end
    local aura=playerAura(resting)
    if not aura then return clear() end
    local instance=ns.Safe(aura.auraInstanceID)
    local icon=ns.Safe(aura.icon)
    local count=stacks()
    local entering=not session or instance and session.instance and instance~=session.instance
    local gained=not entering and count and session.stacks and count>session.stacks
    if entering or gained then
        local start=GetTime()
        -- On reload, use a readable native start if present. An indefinite
        -- aura only tells us when we first observed it in this session.
        local duration,expires=ns.Safe(aura.duration),ns.Safe(aura.expirationTime)
        if entering and type(duration)=="number" and duration>0 and duration<math.huge
            and type(expires)=="number" and expires>start and expires-duration<=start then
            start=expires-duration
        end
        -- At maximum stacks a new visit can still refresh the existing buff.
        session={finish=gained and count==3 and start or start+60,stacks=count,instance=instance,icon=icon}
        tick(session)
    else
        session.instance=instance or session.instance
        session.stacks=count
        if icon and icon~=session.icon then
            session.icon=icon
            ns.Emit("SLEEPING_BAG_CHANGED",B.Remaining())
        end
    end
end
ns.On("UNIT_AURA",function(unit) if ns.Safe(unit)=="player" then refresh() end end)
local function resume() paused=nil;refresh() end
local function stop() paused=true;clear() end
ns.On("PLAYER_ENTERING_WORLD",resume)
ns.On("PLAYER_ALIVE",resume)
ns.On("PLAYER_UNGHOST",resume)
ns.On("PLAYER_REGEN_ENABLED",refresh)
ns.On("PLAYER_DEAD",stop)
ns.On("PLAYER_LEAVING_WORLD",stop)
