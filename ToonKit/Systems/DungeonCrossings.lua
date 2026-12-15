local addonName, ns = ...
-- Personal traces are a separate overlay. Never mutate a survey or infer
-- reverse travel, gate access or completion from a recorded walk.
local C={byFloor={}}
ns.DungeonCrossings=C
function C.Index(floor,path)
    local frame=ns.Data.floorFrames[floor]
    if not frame or not path.breaks or not frame[3] or frame[3]<=0 then return end
    local entries=C.byFloor[floor] or {}
    C.byFloor[floor]=entries
    path.crossingKeys={}
    local i=3
    while i<#path do
        if path.breaks[i] then
            local start=i-2
            while path.breaks[i+2] do i=i+2 end
            local key=table.concat({floor,path.variant or "",path.first or "",path.last or "",
                path[start],path[start+1],path[i],path[i+1],path.heights[start],path.heights[i]},":")
            local legacy=key
            key=table.concat({ns.Data.surveyBuild,path.instance or "",path.route or "",path.visit or "",path.leg or "",path.encounter or "",key},":")
            local scale=frame[3]
            local distance=math.sqrt(((path[i]-path[start])*1002)^2+((path[i+1]-path[start+1])*668)^2)*scale
            if distance>=5 or path.leg and distance>=4 then
                entries[key]={first=start,last=i,path=path,scale=scale,legacy=legacy,key=key,span=distance,limit=distance*4+30}
                path.crossingKeys[start+2]=key
            end
        end
        i=i+2
    end
end
local function active()
    return ns.char and ns.API.Client().supported and tonumber(ns.API.Client().build)==ns.Data.surveyBuild
end
-- Validate once per immutable recording, including reports restored from
-- SavedVariables. A damaged trace must not disrupt map drawing or export.
local checked=setmetatable({},{__mode="k"})
function C.Points(r)
    if type(r)~="table" or type(r.instance)~="number" or type(r.build)~="number" then return end
    local points=r.points
    if type(points)~="table" or #points<9 or #points>480 or #points%3~=0 then return end
    if not checked[points] then
        for i=1,#points,3 do
            local x,y,z=points[i],points[i+1],points[i+2]
            if type(x)~="number" or type(y)~="number" or type(z)~="number"
                or not (x>=0 and x<=1 and y>=0 and y<=1 and math.abs(z)<math.huge) then return end
        end
        checked[points]=true
    end
    return points
end
function C.Trace(path,index)
    local key=path.crossingKeys and path.crossingKeys[index]
    if not key or not ns.char then return end
    local traces=ns.char.floorWalks or {}
    local r=traces[key]
    if not r and not path.leg then
        for _,floor in pairs(C.byFloor) do
            if floor[key] then r=traces[floor[key].legacy];break end
        end
    end
    if type(r)=="table" and (not path.instance or path.instance==r.instance) and r.build==ns.Data.surveyBuild and active() then return C.Points(r) end
end
local walk,running
local function distance(x,y,u,v,scale)
    return scale*math.sqrt(((x-u)*1002)^2+((y-v)*668)^2)
end
local function observe()
    if not active() or type(UnitPosition)~="function" or ns.Safe(UnitIsDeadOrGhost("player"),true)
        or ns.Safe(UnitOnTaxi("player"),true) or ns.Safe(IsMounted(),true) then walk=nil;return end
    local floor,x,y=ns.API.Position()
    if not C.byFloor[floor] then floor,x,y=C.picture() end
    local rows=C.byFloor[floor]
    if not rows or not ns.Forever.Point(floor,x,y) then walk=nil;return end
    local ok,_,_,z,instance=pcall(UnitPosition,"player")
    z,instance=ns.Safe(z),ns.Safe(instance)
    if not ok or type(z)~="number" or type(instance)~="number" then walk=nil;return end
    local localZ=ns.DungeonModel.LocalZ(floor,z)
    if not localZ then walk=nil;return end
    local now=GetTime()
    if walk and (walk.floor~=floor or instance~=walk.instance or now-walk.at>1 or now-walk.start>65) then walk=nil end
    if not walk then
        local best,nearest,second=nil,math.huge,math.huge
        for _,r in pairs(rows) do
            local gap=distance(x,y,r.path[r.first],r.path[r.first+1],r.scale)
            if math.abs(localZ-r.path.heights[r.first])*r.scale>2 then gap=math.huge end
            if r.path.instance and r.path.instance~=instance then gap=math.huge end
            if gap<nearest then best,nearest,second=r,gap,nearest
            elseif gap<second then second=gap end
        end
        if not best or nearest>=math.min(best.span*.32,2.5) or second-nearest<.5 or C.Trace(best.path,best.first+2) then return end
        walk={floor=floor,instance=instance,row=best,at=now,start=now,z=z,length=0,
            points={x,y,localZ}}
        return
    end
    local r,points=walk.row,walk.points
    local n=#points
    local height=localZ
    local moved=distance(x,y,points[n-2],points[n-1],r.scale)
    walk.at=now
    if moved>5 or math.abs(height-points[n])*r.scale>3 or n>=480 then walk=nil;return end
    if moved<.6 then return end
    walk.length=walk.length+moved
    if walk.length>r.limit then walk=nil;return end
    points[n+1],points[n+2],points[n+3]=x,y,height
    if distance(x,y,r.path[r.last],r.path[r.last+1],r.scale)<=math.min(2.5,r.span*.32) and n>=6 then
        if math.abs(height-r.path.heights[r.last])*r.scale<=2 and walk.length>=math.min(4,r.span*.75) then
            ns.char.floorWalks=ns.char.floorWalks or {}
            C.revision=(C.revision or 0)+1
            ns.char.floorWalks[r.key]={build=ns.Data.surveyBuild,points=points,instance=instance}
            walk=nil
        end
    end
end
local function sample()
    if not running then return end
    if ns.db.settings.modules.dungeons==false then walk=nil else observe() end
    ns.After("dungeonWalk",sample,.25)
end
ns.On("PLAYER_LEAVING_WORLD",function() running=nil;walk=nil end)
ns.On("PLAYER_ENTERING_WORLD",function()
    local _,kind=IsInInstance()
    kind=ns.Safe(kind)
    running=(kind=="party" or kind=="raid") and C.picture~=nil
    walk=nil
    if running then ns.After("dungeonWalk",sample,.25) end
end)
