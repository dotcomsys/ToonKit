local addonName, ns = ...
local W={};ns.WalkingNavigation=W
local loads={
    [0]="ToonKit_WalkingEK",[1]="ToonKit_WalkingKalimdor",[2991]="ToonKit_WalkingZephras",
}
local readyEvent="ToonKit.WalkingTerrain.Ready"
local terrain,unavailable=nil,{}
local positions={}
local terrainLoadAfter=GetTime()+4
ns.On("PLAYER_ENTERING_WORLD",function(initial,reload)
    if initial or reload then terrainLoadAfter=GetTime()+4 end
end)

local function number(value)
    value=ns.Safe(value)
    return type(value)=="number" and value==value and math.abs(value)<math.huge and value or nil
end

local function point(raw)
    raw=ns.Safe(raw)
    if type(raw)~="table" then return end
    local map,x,y,z=number(raw.map),number(raw.x),number(raw.y),number(raw.z)
    if map and map>0 and x and x>=0 and x<=1 and y and y>=0 and y<=1 then
        return {map=map,x=x,y=y,z=z}
    end
end

function W.BeginSample()
    wipe(positions)
end

function W.Position(map)
    local cached=positions[map]
    if cached~=nil then return cached or nil end
    local pos=ns.Safe(ns.API.Call("C_Map","GetPlayerMapPosition",map,"player"))
    if not pos then positions[map]=false;return end
    local x,y=pos:GetXY()
    local value=point({map=map,x=x,y=y})
    positions[map]=value or false
    return value
end

local function loadPack(addon)
    if unavailable[addon] then return end
    local registry=EventRegistry
    if not registry or not registry.RegisterCallback or not registry.UnregisterCallback or not registry.TriggerEvent
        or not C_AddOns or type(C_AddOns.LoadAddOn)~="function" then return end
    local payload
    registry:RegisterCallback(readyEvent,function(_,name,data)
        if name==addon and type(data)=="table" then payload=data end
    end,W)
    registry:TriggerEvent("ToonKit.WalkingTerrain.Request",addon)
    if not payload then pcall(C_AddOns.LoadAddOn,addon) end
    registry:UnregisterCallback(readyEvent,W)
    if not payload then unavailable[addon]=true end
    return payload
end

local function engineFor(map)
    local pack=loads[map]
    if not pack then return end
    terrain=terrain or loadPack("ToonKit_WalkingEngine")
    if not terrain or not terrain.Path then return end
    if not terrain.data[map] then terrain.data[map]=loadPack(pack) end
    if terrain.Path.Available(map) then return terrain.Path end
end

local sizes={}
function W.Scale(map)
    local size=sizes[map]
    if type(size)=="table" then return size[1],size[2] end
    local now=GetTime()
    if size and now<size then return end
    local w,h=ns.API.Call("C_Map","GetMapWorldSize",map)
    w,h=number(w),number(h)
    if w and h and w>0 and h>0 then sizes[map]={w,h};return w,h end
    local frame=ns.Data.doorFrames[map] or ns.Data.interiorFrames[map]
    if frame then return frame.w,frame.h end
    sizes[map]=now+1
end

function W.BearingPoint(target,current)
    if not current or not ns.Travel then return end
    local key=table.concat({current,target.map,target.x,target.y},":")
    if W.bearingKey==key then return W.bearingPoint end
    W.bearingKey=key;W.bearingPoint=nil
    local map=current
    for _=1,5 do
        local projected=ns.Travel.Project(target,map)
        if projected and W.Position(map) and W.Scale(map) then
            W.bearingPoint=projected
            return projected
        end
        local info=ns.Safe(ns.API.Call("C_Map","GetMapInfo",map))
        local parent=type(info)=="table" and number(info.parentMapID)
        if not parent or parent<=0 or parent==map then break end
        map=parent
    end
end

local function playerHeight()
    if type(UnitPosition)~="function" then return end
    local _,_,z=UnitPosition("player")
    return number(z)
end

local function worldPoint(p)
    if not CreateVector2D then return end
    local map,pos=ns.API.Call("C_Map","GetWorldPosFromMapPos",p.map,CreateVector2D(p.x,p.y))
    map,pos=number(map),ns.Safe(pos)
    if not map or not pos then return end
    local x,y=pos:GetXY()
    x,y=number(x),number(y)
    if x and y then return {map=map,x=x,y=y,z=number(p.z)} end
end

-- Batch the local alternatives only while Journey has a blocked step.
-- The return query runs backwards from the blocked step (one-way terrain).
local detour
function W.DetourCosts(here,back,choices)
    if not GetTime or GetTime()<terrainLoadAfter or InCombatLockdown() then return end
    local from,finish=worldPoint(here),worldPoint(back)
    if not from or not finish or from.map~=finish.map then return end
    local engine=engineFor(from.map)
    if not engine or not engine.FindMany then return end
    local key={here.map,math.floor(from.x/80),math.floor(from.y/80),finish.x,finish.y,ns.State.level,ns.State.faction or ""}
    local targets={}
    for i,c in ipairs(choices) do
        local t=worldPoint(c.goal)
        if not t or t.map~=from.map then return end
        targets[i]=t
        key[#key+1]=t.x..","..t.y..","..tostring(t.z)
    end
    local signature=table.concat(key,":")
    if detour and detour.key==signature then return detour.out,detour.home end
    if detour and engine.Cancel then
        for _,job in pairs(detour.jobs) do engine.Cancel(job) end
    end
    local group={key=signature,jobs={},done=0}
    detour=group
    local function query(name,start,reverse)
        local function ready(costs,reason)
            if detour~=group then return end
            group.jobs[name]=nil
            group[name]=not reason and costs or nil
            group.done=group.done+1
            if group.done==2 then ns.After("detourCosts",function()
                if detour==group then ns.Emit("STATE_CHANGED","journey") end
            end,.1) end
        end
        local ok,job=pcall(engine.FindMany,from.map,start,targets,ready,
            {profile=ns.State.faction,style="roads",walkLevel=ns.State.level},reverse)
        if ok and job then group.jobs[name]=job else ready(nil,"unavailable") end
    end
    query("out",from,false)
    query("home",finish,true)
    return group.out,group.home
end

-- Gathering uses its own cancellable batch. Never cancel the active walk or
-- Journey's return-trip search to score a profession preview.
function W.GatherCosts(here,points,callback)
    if GetTime()<terrainLoadAfter or InCombatLockdown() or #points==0 then return end
    local from=worldPoint(here)
    if not from then return end
    from.z=playerHeight() or from.z
    local engine=engineFor(from.map)
    if not engine or not engine.FindMany then return end
    local targets={}
    for i,p in ipairs(points) do
        local t=worldPoint(p)
        if not t or t.map~=from.map then return end
        targets[i]=t
    end
    local cancelled=false
    local ok,job=pcall(engine.FindMany,from.map,from,targets,function(costs,reason)
        if not cancelled then callback(not reason and costs or nil) end
    end,{profile=ns.State.faction,style="roads",walkLevel=ns.State.level},false)
    if not ok or not job then return end
    return function()
        cancelled=true
        if engine.Cancel then engine.Cancel(job) end
    end
end

-- A successful walking cost does not imply a straight segment. Use only
-- decoded terrain for preview strokes. Missing heights or pages leave gaps.
function W.GatherLine(a,b)
    if not terrain or not terrain.provenGround or not terrain.Path.Sight or InCombatLockdown() then return end
    local from,to=worldPoint(a),worldPoint(b)
    if not from or not to or from.map~=to.map or not terrain.data[from.map] then return end
    local ok,z=pcall(terrain.provenGround,from.map,from.x,from.y,true)
    if not ok or not number(z) then return end
    local valid,endZ=pcall(terrain.provenGround,to.map,to.x,to.y,true)
    if not valid or not number(endZ) then return end
    local checked,clear=pcall(terrain.Path.Sight,from.map,from.x,from.y,z,to.x,to.y,endZ,ns.State.faction,false)
    if checked then return clear end
end

local function uiMaps(first,second)
    local maps,seen={},{}
    for _,start in ipairs({first,second}) do
        local map=start
        for _=1,6 do
            if not map or seen[map] then break end
            maps[#maps+1]=map;seen[map]=true
            local info=ns.Safe(ns.API.Call("C_Map","GetMapInfo",map))
            map=type(info)=="table" and number(info.parentMapID) or nil
            if map and map<=0 then break end
        end
    end
    return maps
end

local function mapBend(raw,maps)
    local vector=CreateVector2D(raw.x,raw.y)
    for _,uiMap in ipairs(maps) do
        local map,pos=ns.API.Call("C_Map","GetMapPosFromWorldPos",raw.map,vector,uiMap)
        pos=ns.Safe(pos)
        if number(map)==uiMap and pos then
            local x,y=pos:GetXY()
            local bend=point({map=uiMap,x=x,y=y,z=raw.z})
            if bend then return bend end
        end
    end
end

function W.HeightDelta(target)
    local z=number(target.z)
    local player=z and playerHeight()
    if player then return z-player end
end

function W.Reset()
    local old=W.route
    W.route=nil
    if old and old.path and ns.World then ns.World.RefreshPins() end
    if old and old.path and ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
    if old and old.cancel then old.cancel() end
end

-- Match landmarks once while projecting the computed path. The live
-- arrow reads one prepared bend, even in zones with many cave openings.
local landmarks={}
local labels={building="Building approach",lift="Lift",gate="Gate",bridge="Bridge",tunnel="Tunnel",cave="Cave",pass="Pass"}
local function bucket(x,y)
    return math.floor(x/100)*10000+math.floor(y/100)
end
local function landmark(bend)
    local map=bend.map
    if not landmarks[map] then
        local grid={}
        for _,p in ipairs(terrain.chokepoints and terrain.chokepoints[map] or {}) do
            if labels[p.kind] then
                local id=bucket(p.wx,p.wy)
                grid[id]=grid[id] or {};grid[id][#grid[id]+1]=p
            end
        end
        landmarks[map]=grid
    end
    local id=bucket(bend.x,bend.y)
    local best,range
    for dx=-1,1 do for dy=-1,1 do
        local group=landmarks[map][id+dx*10000+dy]
        if group then for _,p in ipairs(group) do
            local d=(bend.x-p.wx)^2+(bend.y-p.wy)^2
            if d<=(p.r or 10)^2 and (not range or d<range) and
                (not p.z or not bend.z or math.abs(p.z-bend.z)<12) then
                best,range=p,d
            end
        end end
    end end
    if best then return labels[best.kind].." · "..(best.lift or best.name) end
end
local function startSearch(route,from,to,maps)
    local engine=engineFor(from.map)
    if not engine then route.pending=false;route.unsupported=true;return end
    if type(UnitPosition)=="function" then
        local x,y,z,map=UnitPosition("player")
        x,y,z,map=number(x),number(y),number(z),number(map)
        if map==from.map and x and y and z and (x-from.x)^2+(y-from.y)^2<60^2 then from.z=z end
    end
    local ok,job=pcall(engine.Find,from.map,from,to,function(result)
        if W.route~=route then return end
        route.cancel=nil
        if type(result)~="table" or #result<2 then route.pending=false;return end
        local path={}
        local function projectBatch()
            if W.route~=route then return end
            for index=#path+1,math.min(#result,#path+24) do
                local bend=mapBend(result[index],maps)
                if not bend then route.pending=false;return end
                bend.landmark=landmark(result[index])
                path[index]=bend
            end
            if #path<#result then
                C_Timer.After(0,projectBatch)
            else
                local last=result[#result]
                route.path=path;route.index=2
                if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
                if ns.World then ns.World.RefreshPins() end
                route.lastStretch=(last.x-to.x)^2+(last.y-to.y)^2>16^2
                route.pending=false
            end
        end
        projectBatch()
    end,{profile=ns.State.faction,style="roads",walkLevel=ns.State.level})
    if ok and job and route.pending then
        route.cancel=function() engine.Cancel(job) end
    else
        route.pending=false
    end
end

local function request(route,origin,target,now)
    route.requested=now;route.origin=origin
    local from,to=worldPoint(origin),worldPoint(target)
    if not from or not to or from.map~=to.map or not loads[from.map] then
        route.unsupported=true
        return
    end
    route.pending=true
    local delay=terrain and terrain.data[from.map] and 0 or math.max(0,terrainLoadAfter-now)
    C_Timer.After(delay,function()
        ns.OutOfCombat("walkingTerrainRequest",function()
            if W.route~=route then return end
            W.BeginSample()
            local latest=W.Position(origin.map)
            local start=latest and worldPoint(latest)
            if not start or start.map~=to.map then route.pending=false;return end
            route.origin=latest
            startSearch(route,start,to,uiMaps(target.map,origin.map))
        end)
    end)
end

local function distance(a,b,w,h)
    return math.sqrt(((a.x-b.x)*w)^2+((a.y-b.y)*h)^2)
end

local function offSegment(pos,a,b,w,h)
    local dx,dy=(b.x-a.x)*w,(b.y-a.y)*h
    local px,py=(pos.x-a.x)*w,(pos.y-a.y)*h
    local square=dx*dx+dy*dy
    local along=square>0 and math.max(0,math.min(1,(px*dx+py*dy)/square)) or 0
    return (px-along*dx)^2+(py-along*dy)^2>35^2
end

function W.Next(target,current,now)
    if not current or type(UnitOnTaxi)=="function" and ns.Safe(UnitOnTaxi("player"))==true
        or type(IsFlying)=="function" and ns.Safe(IsFlying())==true then
        if W.route then W.Reset() end
        return target
    end
    local route=W.route
    if not route or route.map~=current or route.target.map~=target.map or route.target.x~=target.x
        or route.target.y~=target.y or route.target.z~=target.z then
        W.Reset()
        route={map=current,target=target};W.route=route
    end
    if not route.requested then
        local origin=W.Position(current)
        if origin then request(route,origin,target,now) end
    end
    if route.path then
        local next=route.path[route.index]
        local pos=W.Position(next.map)
        local w,h=W.Scale(next.map)
        if pos and w and h then
            -- Advance one bend at a time. A nearby later switchback can run on another floor.
            local height=W.HeightDelta(next)
            if route.index==#route.path and route.lastStretch and distance(pos,next,w,h)<7
                and (not height or math.abs(height)<6) then
                return target,"Last stretch · direct bearing"
            end
            if route.index<#route.path and distance(pos,next,w,h)<7 and (not height or math.abs(height)<6) then
                route.index=route.index+1
                if ns.World then ns.World.RefreshPins() end
                next=route.path[route.index]
            elseif not route.pending and now-route.requested>=5 then
                local previous=route.path[route.index-1]
                if previous.map==next.map and offSegment(pos,previous,next,w,h) then
                    local origin=W.Position(current)
                    if origin then request(route,origin,target,now) end
                end
            end
        end
        if route.index==#route.path and target.z and not route.lastStretch and not next.z then
            next={map=next.map,x=next.x,y=next.y,z=target.z,landmark=next.landmark}
        end
        local instruction=route.index==#route.path and "Path destination" or "Follow the path"
        local previous,following=route.path[route.index-1],route.path[route.index+1]
        if previous and following and w and h and previous.map==next.map and following.map==next.map then
            local ax,ay=(next.x-previous.x)*w,(next.y-previous.y)*h
            local bx,by=(following.x-next.x)*w,(following.y-next.y)*h
            local angle=math.atan2(ax*by-ay*bx,ax*bx+ay*by)
            if math.abs(angle)>=math.pi/6 then
                instruction=math.abs(angle)>math.pi*.8 and "Switchback ahead" or angle>0 and "Right turn ahead" or "Left turn ahead"
            end
        end
        return next,next.landmark or instruction
    end
    if not route.unsupported and not route.pending and route.origin and route.origin.map==current and now-route.requested>=8 then
        local origin=W.Position(current)
        local w,h=W.Scale(current)
        if origin and w and h and distance(origin,route.origin,w,h)>35 then request(route,origin,target,now) end
    end
    local waiting=route.pending and (InCombatLockdown() and "Walking path after combat" or "Finding a walking path")
    return target,waiting or nil
end
