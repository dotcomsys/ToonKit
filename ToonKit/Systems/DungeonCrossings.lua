local addonName, ns = ...
-- Personal traces are a separate overlay. Never mutate a survey or infer
-- reverse travel, gate access or completion from a recorded walk.
local C={byFloor={},legacy={}}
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
            -- The Hall recorder must include both portal intersections
            -- even though the unsurveyed tread itself is only one yard.
            -- Preserve the original keys and both directional walks.
            local extended=path.doorGap==start+2 and path.captureA and path.captureB
            local a=extended and path.captureA or {path[start],path[start+1],path.heights[start]}
            local b=extended and path.captureB or {path[i],path[i+1],path.heights[i]}
            local key=table.concat({floor,path.variant or "",path.first or "",path.last or "",
                a[1],a[2],b[1],b[2],a[3],b[3]},":")
            local legacy=key
            key=table.concat({ns.Data.surveyBuild,path.instance or "",path.route or "",path.visit or "",path.leg or "",path.encounter or "",key},":")
            if path.returning then key=key..":return" end
            local scale=frame[3]
            local distance=math.sqrt(((b[1]-a[1])*1002)^2+((b[2]-a[2])*668)^2)*scale
            if distance>=1.5 then
                entries[key]={first=start,last=i,from=a,to=b,path=path,scale=scale,legacy=legacy,key=key,span=distance,limit=distance*4+30}
                if not path.leg then
                    if C.legacy[legacy]~=nil then C.legacy[legacy]=false else C.legacy[legacy]=key end
                end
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
local function distance(x,y,u,v,scale)
    return scale*math.sqrt(((x-u)*1002)^2+((y-v)*668)^2)
end
-- Landings alone do not identify which of the two adjacent flights was
-- used. Check height and order on capture and again on restored walks.
local function throughDoors(row,points)
    local path=row.path
    if path.doorGap~=row.first+2 then return true end
    local gates=path.gates
    -- Test intersections with the actual portal spans, not proximity to
    -- their centers. Passing by the first opening is part of the route.
    local a,b,c,d,e,f=unpack(ns.Data.pictureProjection[path.floor])
    local det=a*e-b*d
    if det==0 then return false end
    local function world(x,y)
        return ((x-c)*e-(y-f)*b)/det,((y-f)*a-(x-c)*d)/det
    end
    local first,last=gates.lower,gates.upper
    if path.returning then first,last=last,first end
    local entered,exited=false,false
    local n,w=world(points[1],points[2])
    for i=4,#points,3 do
        local u,v=world(points[i],points[i+1])
        local function crossed(gate,halfWidth)
            local x,y=world(gate.x,gate.y)
            if w==v or (w-y)*(v-y)>0 then return false end
            local fraction=(y-w)/(v-w)
            local z=points[i-1]+fraction*(points[i+2]-points[i-1])
            return math.abs(n+(u-n)*fraction-x)<=halfWidth and math.abs(z-gate.z)*row.scale<=2
        end
        if crossed(gates.skip,4.17) then return false end
        if (path.returning and v>w) or (not path.returning and v<w) then
            if not entered then entered=crossed(first,path.returning and 2.75 or 4.17)
            elseif crossed(last,path.returning and 4.17 or 2.75) then exited=true end
        end
        n,w=u,v
    end
    return exited
end
local trusted=setmetatable({},{__mode="k"})
function C.Trace(path,index)
    local key=path.crossingKeys and path.crossingKeys[index]
    if not key or not ns.char then return end
    local bucket=C.byFloor[path.floor]
    local row=bucket and bucket[key]
    if not row or row.path~=path then return end
    local traces=type(ns.char.floorWalks)=="table" and ns.char.floorWalks or {}
    local r=traces[key]
    if not r and not path.leg and C.legacy[row.legacy]==key then r=traces[row.legacy] end
    if type(r)~="table" or path.instance~=r.instance or r.build~=ns.Data.surveyBuild or not active() then return end
    local direction=path.returning and "return" or "forward"
    if r.floor and r.floor~=path.floor or r.direction and r.direction~=direction
        or r.route and r.route~=path.route or r.visit and r.visit~=path.visit
        or r.leg and r.leg~=path.leg or r.encounter and r.encounter~=path.encounter then return end
    local points=C.Points(r)
    if not points then return end
    if trusted[points]==key then return points end
    local function at(j,p)
        return distance(points[j],points[j+1],p[1],p[2],row.scale)<=math.min(2.5,row.span*.32)
            and math.abs(points[j+2]-p[3])*row.scale<=2
    end
    if not at(1,row.from) or not at(#points-2,row.to) then return end
    local length=0
    for i=4,#points,3 do
        local moved=distance(points[i],points[i+1],points[i-3],points[i-2],row.scale)
        if moved>5 or math.abs(points[i+2]-points[i-1])*row.scale>3 then return end
        length=length+moved
    end
    if length>row.limit or length<math.min(4,row.span*.75) then return end
    if not throughDoors(row,points) then return end
    trusted[points]=key
    return points
end
local walk,running
local function describe(r)
    local path=r.path
    return ns.DungeonModel.GapName(path,r.first+2).." - "..(path.returning and "return" or "forward")
end
function C.Status()
    if walk then return "Recording "..describe(walk.row) end
    if C.last then return C.last end
    if not active() then return "Capture requires the matching Forever build." end
    return "Walk on foot from one marked landing to the other."
end
function C.Observe()
    if not active() or type(UnitPosition)~="function" or ns.Safe(UnitIsDeadOrGhost("player"),true)
        or ns.Safe(UnitOnTaxi("player"),true) or ns.Safe(IsMounted(),true) then walk=nil;return end
    local floor,x,y=ns.API.Position()
    local view=ns.DungeonView
    if not C.byFloor[floor] or view and view.followFloor and view.followFloor~=floor then
        local picture,u,v=C.picture()
        if picture then floor,x,y=picture,u,v end
    end
    local rows=C.byFloor[floor]
    if not rows or not ns.Forever.Point(floor,x,y) then walk=nil;return end
    local ok,_,_,z,instance=pcall(UnitPosition,"player")
    z,instance=ns.Safe(z),ns.Safe(instance)
    if not ok or type(z)~="number" or type(instance)~="number" then walk=nil;return end
    local localZ=ns.DungeonModel.LocalZ(floor,z)
    if not localZ then walk=nil;return end
    local now=GetTime()
    local selected=ns.DungeonModel.GuidingPath(floor,x,y)
    if selected and selected.leg then selected=ns.DungeonModel.Directed(selected) end
    if walk and selected and walk.row.path~=selected then walk=nil end
    if walk and (walk.floor~=floor or instance~=walk.instance or now-walk.at>1 or now-walk.start>65) then walk=nil end
    if not walk then
        local best,nearest,second=nil,math.huge,math.huge
        for _,r in pairs(rows) do
            local gap=distance(x,y,r.from[1],r.from[2],r.scale)
            if math.abs(localZ-r.from[3])*r.scale>2 then gap=math.huge end
            if r.path.instance~=instance or selected and selected~=r.path
                or not selected and r.path.returning then gap=math.huge end
            if gap<nearest then best,nearest,second=r,gap,nearest
            elseif gap<second then second=gap end
        end
        if not best or nearest>=math.min(best.span*.32,2.5) or second-nearest<.5 or C.Trace(best.path,best.first+2) then return end
        C.last=nil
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
    if moved<math.min(.6,r.span*.2) then return end
    walk.length=walk.length+moved
    if walk.length>r.limit then walk=nil;return end
    points[n+1],points[n+2],points[n+3]=x,y,height
    if distance(x,y,r.to[1],r.to[2],r.scale)<=math.min(2.5,r.span*.32) and n>=6 then
        if math.abs(height-r.to[3])*r.scale<=2 and walk.length>=math.min(4,r.span*.75) then
            if not throughDoors(r,points) then
                C.last="Walk missed the second doors. Recording discarded."
                walk=nil
                return
            end
            if type(ns.char.floorWalks)~="table" then ns.char.floorWalks={} end
            C.revision=(C.revision or 0)+1
            local p=r.path
            ns.char.floorWalks[r.key]={build=ns.Data.surveyBuild,points=points,instance=instance,floor=floor,
                route=p.route,leg=p.leg,visit=p.visit,encounter=p.encounter,direction=p.returning and "return" or "forward"}
            C.last="Saved "..describe(r).." on this character."
            walk=nil
            if ns.Main and ns.Main.QueueJournalRefresh then ns.Main.QueueJournalRefresh() end
        end
    end
end
local function sample()
    if not running then return end
    if ns.db.settings.modules.dungeons==false then walk=nil else C.Observe() end
    -- Short stair runs can pass both capture radii in two ordinary
    -- ticks. Increase cadence only during a short recording.
    ns.After("dungeonWalk",sample,walk and walk.row.span<14 and .1 or .25)
end
ns.On("PLAYER_LEAVING_WORLD",function() running=nil;walk=nil;C.last=nil end)
ns.On("PLAYER_ENTERING_WORLD",function()
    local _,kind=IsInInstance()
    kind=ns.Safe(kind)
    running=(kind=="party" or kind=="raid") and C.picture~=nil
    walk=nil
    if running then ns.After("dungeonWalk",sample,.25) end
end)
