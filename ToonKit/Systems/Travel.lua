local addonName, ns = ...
local T={};ns.Travel=T
-- Read native map nodes, scoped to this character. Never infer a flight connection.
function T.Scan()
    if not ns.char then return end
    ns.char.travelNodes=ns.char.travelNodes or {}
    local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"));local visited={};local changed=false
    for depth=1,8 do
        if type(map)~="number" or map<=0 or visited[map] then break end;visited[map]=true
        local rows=ns.API.Call("C_TaxiMap","GetTaxiNodesForMap",map)
        if type(rows)=="table" then for _,raw in ipairs(rows) do
            local id,name,unknown,faction=ns.Safe(raw.nodeID),ns.Safe(raw.name),ns.Safe(raw.isUndiscovered),ns.Safe(raw.faction)
            local factions=Enum and Enum.FlightPathFaction
            local permitted=factions and (faction==factions.Neutral or ns.State.faction=="Alliance" and faction==factions.Alliance or ns.State.faction=="Horde" and faction==factions.Horde)
            if type(id)=="number" and type(name)=="string" and permitted and type(unknown)=="boolean" then
                local record=ns.char.travelNodes[id] or {points={}}
                if record.known~=not unknown or record.name~=name then changed=true end
                record.name=name;record.known=not unknown;record.points=record.points or {}
                local point=ns.Safe(raw.position)
                if point and point.GetXY then
                    local ok,x,y=pcall(point.GetXY,point);x,y=ns.Safe(x),ns.Safe(y)
                    if ok and type(x)=="number" and type(y)=="number" and x>=0 and x<=1 and y>=0 and y<=1 then
                        local previous=record.points[map];if not previous or previous.x~=x or previous.y~=y then changed=true end
                        record.points[map]={map=map,x=x,y=y,native=true}
                    end
                end
                ns.char.travelNodes[id]=record
            end
        end end
        local info=ns.API.Call("C_Map","GetMapInfo",map);map=type(info)=="table" and ns.Safe(info.parentMapID) or nil
    end
    if changed then T.nodeRevision=(T.nodeRevision or 0)+1;T.optionCache=nil;if ns.Journey then ns.Journey.Advance() end;ns.Emit("STATE_CHANGED") end
end
function T.Known(node)
    local record=ns.char and ns.char.travelNodes and ns.char.travelNodes[node]
    return record and record.known
end
function T.Point(goal)
    local record=goal and goal.node and ns.char and ns.char.travelNodes and ns.char.travelNodes[goal.node]
    if not record then return end
    local current=ns.API.Position();if record.points[current] then return record.points[current] end
    local maps={};for map in pairs(record.points) do maps[#maps+1]=map end;table.sort(maps)
    return maps[1] and record.points[maps[1]] or nil
end
function T.KnownLocation(goal)
    if not goal or not goal.map or type(goal.location)~="string" then return false end
    local wanted=goal.location:lower()
    for _,record in pairs(ns.char.travelNodes or {}) do
        local name=type(record.name)=="string" and record.name:match("^([^,]+)")
        if record.known==true and name and name:lower()==wanted and record.points and record.points[goal.map] then return true end
    end
    return false
end
function T.Hint(goal)
    if not goal or not goal.node or (goal.t~="fly" and goal.t~="getfp") then return end
    local known=T.Known(goal.node)
    if known==true then return "This character has learned the destination flight path." end
    if known==false then return "The client reports this flight path as undiscovered. Follow the route's written instructions before attempting the flight." end
    return "Flight-path status is unknown. Speak to a flight master to refresh native flight information."
end
for _,event in ipairs({"PLAYER_ENTERING_WORLD","TAXIMAP_OPENED","TAXI_NODE_STATUS_CHANGED"}) do
    ns.On(event,function() ns.After("travelNodes",T.Scan) end)
end


-- Zone routing uses native map links and continuous, observed ground crossings.
-- No straight-line border intersections, invented roads or inferred taxi edges.
local function valid(p)
    return p and type(p.map)=="number" and type(p.x)=="number" and type(p.y)=="number"
        and p.x>=0 and p.x<=1 and p.y>=0 and p.y<=1
end
local zoneTypes,interiors={},{}
local function zone(map)
    if type(map)~="number" then return false end
    if zoneTypes[map]~=nil then return zoneTypes[map] end
    local info=ns.API.Call("C_Map","GetMapInfo",map)
    local kind=type(info)=="table" and ns.Safe(info.mapType)
    interiors[map]=kind==(Enum and Enum.UIMapType and Enum.UIMapType.Micro or 5)
    local result=kind==3 or interiors[map]
    if type(info)=="table" then zoneTypes[map]=result end
    return result
end
local function mapName(map)
    local info=ns.API.Call("C_Map","GetMapInfo",map)
    return type(info)=="table" and ns.Safe(info.name) or "Map #"..tostring(map)
end
local exits,manualBorders={},{}
local compass={"east","northeast","north","northwest","west","southwest","south","southeast"}
local function direction(angle)
    return compass[1+math.floor(angle*4/math.pi+.5)%8]
end
local function distanceSquared(a,b)
    local f=ns.Data.doorFrames[a.map]
    if not f or a.map~=b.map then return math.huge end
    return ((a.x-b.x)*f.w)^2+((a.y-b.y)*f.h)^2
end
for _,p in ipairs(ns.Data.walkExits) do
    local from=p.from or p.map
    exits[from]=exits[from] or {}
    if p.manual or p.oneWay then
        manualBorders[from]=manualBorders[from] or {}
        manualBorders[from][p.to]=true
    end
    p.provenance=p.routeID:find("^signs%-") and "OpenMap Plus - paired approaches"
        or p.farSide and "Polestar - arrival only, approach unknown" or "Polestar - mapped zone crossing"
    p.connection=true
    exits[from][#exits[from]+1]=p
end
-- The road layer describes what is signed on the departure map. A sign
-- alone supplies neither an arrival nor an edge for the route planner.
local signs,signed,approaches={},{},{}
local function excludedBorder(map,to)
    return map==1426 and to==1437 or map==1437 and to==1426
end
local function matchingEdge(p)
    for _,edge in ipairs(exits[p.map] or {}) do
        if edge.map==p.map and edge.to==p.to and not edge.farSide and not signed[edge] then
            -- Paired signs use the exact published coordinates. The independent
            -- Polestar approach can be farther down the same named pass.
            if edge.x==p.x and edge.y==p.y then return edge end
            if p.note and edge.via and (p.note==edge.via or p.note=="North of "..edge.via)
                and distanceSquared(p,edge)<=250^2 then return edge end
            if not p.note and (edge.routeID=="undercity-south-lift"
                or edge.routeID=="mulgore--stonetalon-mountains-north-pass")
                and distanceSquared(p,edge)<=150^2 then return edge end
        end
    end
end
for _,p in ipairs(ns.Data.roadSigns) do
    if p.map==p.to then
        p.label=p.note or p.name
        p.access=true
        p.kind="pass"
        p.source=p.note or "Local landmark"
        if p.note and p.note:find("Horde Only",1,true) then
            p.label=p.name.." - Horde only"
            p.hordeOnly=true
        end
        p.provenance="OpenMap Plus - local landmark"
        signs[#signs+1]=p
    elseif valid(p) and type(p.angle)=="number" and p.name and ns.Data.doorFrames[p.to]
        and not excludedBorder(p.map,p.to) then
        local edge=matchingEdge(p)
        if edge then
            signed[edge]=p
            if edge.x==p.x and edge.y==p.y then edge.angle=p.angle end
            edge.via=edge.via or p.note
            if not edge.routeID:find("^signs%-") then edge.provenance=edge.provenance.." - OpenMap Plus" end
        end
        if not edge or edge.x~=p.x or edge.y~=p.y then
            p.approach=true
            p.signedRoute=edge and edge.routeID
            p.label="To "..p.name
            p.tunnelHint=p.note or "Head "..direction(p.angle).."."
            p.provenance="OpenMap Plus - road approach"
            approaches[#approaches+1]=p
        end
    end
end
for _,p in ipairs(ns.Data.walkExits) do
    local via=p.via
    p.label=(p.oneWay and "One-way drop to " or "To ")..p.name
    if p.routeID=="riverglades--swamp-of-sorrows" or p.routeID=="westfall--stranglethorn-vale-river"
        or p.routeID=="alterac-mountains--silverpine-forest-lake" then
        p.swim=true
        p.label="Swim to "..p.name
        p.tunnelHint="Water crossing - swimming required."
    elseif p.manual then
        p.tunnelHint=via
    elseif via=="Timbermaw Hold" then
        p.tunnelHint="Take the "..p.name.." branch inside Timbermaw Hold."
    elseif via=="The Great Lift" then
        p.tunnelHint=p.to==1441 and "Ride the lift down." or "Ride the lift up."
    elseif p.routeID=="undercity-south-lift" then
        p.tunnelHint=p.to==1458 and "Enter the ruins and take the south lift down." or "Take the south lift up and leave the ruins."
    elseif via=="Thandol Span" then
        p.tunnelHint="Cross the bridge."
    elseif via=="Blackrock Mountain" then
        p.tunnelHint="Use the "..p.name.." exit inside Blackrock Mountain."
    elseif p.angle and not p.oneWay and not p.farSide then
        p.tunnelHint="Head "..direction(p.angle).." at the crossing."
    end
    if via and not p.manual then p.label=p.label.." - "..via end
    if p.manual then p.label=p.label.." - Locked gate" end
end
-- A fall from the Gnomeregan mountains can produce a native link or
-- a saved movement sample. Neither makes this a walkable border.
local function walkableBorder(map,to)
    return not (excludedBorder(map,to)
        or manualBorders[map] and manualBorders[map][to] or manualBorders[to] and manualBorders[to][map])
end
-- Keep genuinely separate observed paths in the travel journal and planner.
-- An arbitrary boundary step is not a public road marker.
local function sameCrossing(a,b)
    if a.map~=b.map or a.to~=b.to or not valid(a.arrival) or not valid(b.arrival)
        or a.build and b.build and tonumber(a.build)~=tonumber(b.build) then return false end
    local function same(p,q)
        if p.map~=q.map or p.z and q.z and math.abs(p.z-q.z)>3 then return false end
        local w,h=ns.WalkingNavigation.Scale(p.map)
        if not w or not h then return distanceSquared(p,q)<12^2 end
        return ((p.x-q.x)*w)^2+((p.y-q.y)*h)^2<12^2
    end
    return same(a,b) and same(a.arrival,b.arrival)
end
local function observedCrossing(map,p,rows)
    if not valid(p) or p.map~=map or p.to==map or not valid(p.arrival) or p.arrival.map~=p.to
        or not walkableBorder(map,p.to) or not ns.Forever.BuildMatches(p) then return end
    local replace
    for i,prior in ipairs(rows) do
        if sameCrossing(prior,p) then
            if prior.observed and (prior.z or not p.z) then return end
            replace=i;break
        end
    end
    local copy=ns.Copy(p)
    copy.observed=true;copy.connection=true
    copy.label=(p.swim and "Recorded swim to " or "Recorded crossing to ")..mapName(p.to)
    local a,b=ns.Data.doorFrames[map],ns.Data.doorFrames[p.to]
    if a and b and a.c==b.c then
        local east=(a.left-p.x*a.w)-(b.left-p.arrival.x*b.w)
        local north=(b.top-p.arrival.y*b.h)-(a.top-p.y*a.h)
        if east^2+north^2>=1 then copy.angle=math.atan2(north,east) end
    end
    if replace then
        local prior=rows[replace]
        copy.label=prior.label or copy.label
        copy.via,copy.angle=prior.via,prior.angle or copy.angle
        copy.routeID,copy.tunnelHint=prior.routeID,prior.tunnelHint
        rows[replace]=copy
    else return copy end
end
local function links(map)
    local result={}
    zone(map)
    for _,p in ipairs(exits[map] or {}) do
        if not p.farSide and not p.manual and not p.oneWay and not p.swim then result[#result+1]=p end
    end
    for _,raw in ipairs(ns.API.Call("C_Map","GetMapLinksForMap",map) or {}) do
        local target,position=ns.Safe(raw.linkedUiMapID),ns.Safe(raw.position)
        if type(target)=="number" and target~=map and zone(target) and walkableBorder(map,target)
            and (interiors[map] or interiors[target]) and position and position.GetXY then
            local ok,x,y=pcall(position.GetXY,position);x,y=ns.Safe(x),ns.Safe(y)
            local point={map=map,x=x,y=y,to=target,native=true,connection=true,label=ns.Safe(raw.name),provenance="Native map connection"}
            if ok and valid(point) then result[#result+1]=point end
        end
    end
    for _,point in ipairs(ns.char and ns.char.zoneCrossings and ns.char.zoneCrossings[map] or {}) do
        local copy=observedCrossing(map,point,result)
        if copy and not copy.swim and zone(copy.to) then result[#result+1]=copy end
    end
    table.sort(result,function(a,b) if a.to~=b.to then return a.to<b.to end;if a.x~=b.x then return a.x<b.x end;return a.y<b.y end)
    return result
end
-- Exterior mouth coordinates only. Interior maps use their own link positions.
local mouths={
    {map=1448,x=.355,y=.591,label="Shadow Hold exit",source="Polestar Forever · Rescue From Jaedenar"},
    {map=1457,x=.3339,y=.1677,label="Tunnel mouth",source="Polestar Forever · Eyes of the Sentinels"},
    {map=1439,x=.5492,y=.3331,name="Cliffspring Falls",label="Cliffspring Falls",source="Polestar Forever · The Principal Source"},
}
for _,p in ipairs(ns.Data.caveMouths) do
    local title=p.kind=="cave" and "Cave mouth" or p.kind=="tunnel" and "Tunnel" or "Entrance"
    p.label=title.." · "..p.name
    p.source="Polestar · mapped approach"
    mouths[#mouths+1]=p
end
-- Walking entrances retains the full set of selectable alternatives,
-- including swimming routes and this character's build-matched crossings.
function T.WalkExits(map)
    local rows,seen={},{}
    local function add(p)
        local key=table.concat({p.map,p.x,p.y,p.to},":")
        if not seen[key] then
            rows[#rows+1]=p
            seen[key]=true
        end
    end
    -- Use the same selectable approach as the map. A planning node
    -- farther along that road is not a second entrance in the journal.
    for _,p in ipairs(T.MapExits(map)) do add(p) end
    for _,p in ipairs(exits[map] or {}) do
        if not p.farSide and not signed[p] then add(p) end
    end
    local saved=ns.char and ns.char.zoneCrossings
    if saved and saved[map] and zone(map) and not interiors[map] then
        for _,p in ipairs(saved[map]) do
            local copy=observedCrossing(map,p,rows)
            if copy and copy.angle and zone(copy.to) and not interiors[copy.to] then rows[#rows+1]=copy end
        end
    end
    return rows
end
-- Adjacent zone rectangles overlap. Ask the client which zone owns an
-- opening before assigning it to a zone. An unresolved projection is
-- still useful on the map, but is not a confirmed zone assignment.
local access={}
local accessNames={bridge="Bridge",pass="Pass",gate="Gate",building="Building approach",lift="Lift"}
for _,p in ipairs(ns.Data.accessPoints) do
    p.label=accessNames[p.kind].." · "..p.name..(p.floor and " · "..p.floor or "")
    p.source="Polestar · mapped walking landmark"..(p.z and string.format(" · elevation %.0f yd",p.z) or "")
    p.access=true
    access[p.map]=access[p.map] or {}
    table.insert(access[p.map],p)
end
local allAccess={}
for _,p in ipairs(signs) do
    access[p.map]=access[p.map] or {}
    table.insert(access[p.map],p)
    allAccess[#allAccess+1]=p
end
for _,p in ipairs(ns.Data.accessPoints) do allAccess[#allAccess+1]=p end
for _,p in ipairs(ns.Data.questApproaches) do
    if p.access then
        p.name=p.label
        access[p.map]=access[p.map] or {}
        table.insert(access[p.map],p)
        allAccess[#allAccess+1]=p
    end
end
function T.AccessPoints(map,stitched)
    local rows={}
    for _,p in ipairs(stitched and allAccess or access[map] or {}) do
        if not p.hordeOnly or ns.State.faction=="Horde" then rows[#rows+1]=p end
    end
    return rows
end
local doorTypes={crypt="Crypt",barrow="Barrow den",hive="Hive",tunnel="Tunnel"}
-- The Forever library walkthrough marks the east entrance separately
-- from the research notes on the platform beside it.
mouths[#mouths+1]={map=1434,x=.415,y=.508,name="Crystalvein Mine",label="Crystalvein Mine · East entrance",
    source="Warcraft Tavern · Forever library walkthrough"}
local doorsByMap,owners={},{}
local function owner(index)
    local d=ns.Data.outdoorDoors[index]
    if d.zone then return d.zone end
    if owners[index]~=nil then return owners[index] end
    local resolved=false
    if CreateVector2D then
        local id=ns.Safe(ns.API.Call("C_Map","GetMapPosFromWorldPos",d.c,CreateVector2D(d.wx,d.wy)))
        local frame=ns.Data.doorFrames[id]
        if frame and frame.c==d.c and d.wx<=frame.top and d.wx>=frame.top-frame.h
            and d.wy<=frame.left and d.wy>=frame.left-frame.w then resolved=id end
    end
    -- A point inside two zone rectangles is not evidence for either zone.
    if not resolved then
        for id,f in pairs(ns.Data.doorFrames) do
            if f.c==d.c and d.wx<=f.top and d.wx>=f.top-f.h and d.wy<=f.left and d.wy>=f.left-f.w then
                if resolved then resolved=false;break end
                resolved=id
            end
        end
    end
    if resolved then owners[index]=resolved end
    return resolved
end
-- A guide can stop several steps before the opening. Match only to a
-- resolved survey face, never to a candidate or another guide stop.
local function nearestDoor(rows,p,requireName)
    local f=ns.Data.doorFrames[p.map]
    if not f then return end
    local best,distance
    for _,q in ipairs(rows) do
        local d=q.door and ns.Data.outdoorDoors[q.door]
        if d and q.map==p.map and not q.unassigned and not d.candidate then
            local same=d.name and (p.name==d.name or p.label==d.name
                or p.label=="Approach · "..d.name or p.label and p.label:find("Approach · "..d.name.." · ",1,true)==1)
            local limit=same and 32 or 12
            local delta=((p.x-q.x)*f.w)^2+((p.y-q.y)*f.h)^2
            if (same or not requireName) and delta<=limit^2 and (not distance or delta<distance) then
                best,distance=q,delta
            end
        end
    end
    return best,distance
end
-- Forever 71427 exterior portal placements along the mapped pass roads.
-- The destinations are for entering face 1 and face 2 respectively.
-- A pair of portals alone is not evidence of a through road.
local tunnelFaces,siteCenters={},{}
local algazRoad={}
do
    local algaz={"Dun Algaz","Loch Modan","Wetlands"}
    local north={"North Gate Pass","Dun Morogh","Loch Modan"}
    local south={"South Gate Pass","Dun Morogh","Loch Modan"}
    local passes={
        ["0-68443158"]=algaz, ["0-68441769"]=algaz,
        ["0-126354"]=algaz, ["0-73025"]=algaz,
        ["0-73026"]=north, ["0-171979"]=north,
        ["0-171978"]=south, ["0-87027"]=south,
        ["1-300408"]={"The Talondeep Path","Ashenvale","Stonetalon Mountains"},
        ["0-354085"]={"Ravenholdt Manor","Hillsbrad Foothills","Alterac Mountains"},
        ["0-373730"]={"Blackrock Mountain","Searing Gorge","Burning Steppes"},
        ["0-48527"]={"Coldridge Pass","Kharanos","Coldridge Valley"},
    }
    local pairsBySite={}
    for i,d in ipairs(ns.Data.outdoorDoors) do
        if not d.candidate and d.total>1 then
            local center=siteCenters[d.site] or {x=0,y=0,n=0}
            center.x,center.y,center.n=center.x+d.wx,center.y+d.wy,center.n+1
            siteCenters[d.site]=center
        end
        if d.total==2 and d.zone and not d.candidate then
            pairsBySite[d.site]=pairsBySite[d.site] or {}
            pairsBySite[d.site][d.number]=i
        end
    end
    for site,faces in pairs(pairsBySite) do
        if faces[1] and faces[2] then
            local route=passes[site]
            for n,index in ipairs(faces) do
                local a,b=ns.Data.outdoorDoors[index],ns.Data.outdoorDoors[faces[3-n]]
                local angle=math.atan2(b.wx-a.wx,a.wy-b.wy)
                local dest=route and route[1+n]
                local face={}
                if route then
                    face.label=route[1].." toward "..dest
                    face.hint="Go "..direction(angle).." through the tunnel."
                    if route[1]=="Blackrock Mountain" then face.hint="Use the "..dest.." exit inside the mountain." end
                elseif a.kind=="tunnel" and b.kind=="tunnel" and not a.threshold and not b.threshold and a.zone==b.zone then
                    -- Relative location only. Geometry cannot establish access.
                    face.hint="Other opening to the "..direction(angle)..(b.areaName and b.areaName~=a.areaName and " near "..b.areaName or "").."."
                end
                if face.hint then tunnelFaces[index]=face end
                -- Aim the zone arrow through this bore, not across the
                -- mountains at the far end of a winding, multi-bore road.
                local f=ns.Data.doorFrames[a.zone]
                if f then
                    face.map,face.x,face.y=a.zone,(f.left-a.wy)/f.w,(f.top-a.wx)/f.h
                end
                for _,edge in ipairs(exits[a.zone] or {}) do
                    if route and f and edge.map==a.zone and edge.name==dest and edge.arrival and edge.via==route[1]
                        and distanceSquared(face,edge)<=(a.zone~=b.zone and 150 or 25)^2 then
                        if route[1]~="Blackrock Mountain" then edge.angle=angle end
                        edge.label,edge.tunnelHint=face.label,face.hint
                        face.crossing=edge
                    end
                end
            end
        end
    end
    -- Wetlands road order. Keep both faces so the guide turns only
    -- after leaving a tunnel. Never bridge a missing survey placement.
    for _,site in ipairs({"0-68443158","0-68441769","0-126354","0-73025"}) do
        for n=1,2 do
            local face=tunnelFaces[(pairsBySite[site] or {})[n]]
            if face and face.map then algazRoad[#algazRoad+1]=face end
        end
    end
end
-- One mouth per zone at Timbermaw Hold. The sign is a waypoint to
-- that entrance, not a fabricated route through either internal branch.
local timberDestinations={
    [1448]="Moonglade and Winterspring",
    [1450]="Felwood and Winterspring",
    [1452]="Felwood and Moonglade",
}
local function timberMouth(p)
    p.label="Timbermaw Hold - "..timberDestinations[p.map]
    p.tunnelHint="Choose the branch inside the tunnel."
    p.timber=true
end
for _,p in ipairs(ns.Data.recordedEntrances) do
    if timberDestinations[p.map] and p.tunnel=="timbermaw" then
        timberMouth(p)
        p.atCrossing=true
    end
end
-- Both map surfaces use this index. Include the additional Forever
-- crossings backed by player recordings in Polestar's crossings.json.
-- Do not turn a grid boundary, a swim or a character sample into a road.
local roads,allRoads={},{}
do
    local recorded={
        ["winterspring--mount-hyjal"]=true,
        ["desolace--shendralas-north"]=true,["desolace--shendralas-west"]=true,
        ["shendralas--mulgore-drop"]=true,
        ["mulgore--desolace-west"]=true,["mulgore--desolace-north"]=true,
    }
    local seen={}
    local function add(p)
        if p.farSide or not valid(p) or not p.angle or p.map==p.to or excludedBorder(p.map,p.to) then return end
        local key=table.concat({p.map,p.x,p.y,p.to},":")
        if seen[key] then return end
        seen[key]=true
        roads[p.map]=roads[p.map] or {}
        table.insert(roads[p.map],p)
        allRoads[#allRoads+1]=p
    end
    for _,edge in ipairs(ns.Data.walkExits) do
        local sign=signed[edge]
        if (sign and not sign.approach) or recorded[edge.routeID] then add(edge) end
    end
    for _,p in ipairs(approaches) do
        if p.note=="Timbermaw Hold" and timberDestinations[p.map] then
            timberMouth(p)
        elseif p.signedRoute=="undercity-south-lift" then
            p.tunnelHint=p.to==1458 and "Take the south lift down." or "Take the south lift up."
        elseif p.signedRoute=="mulgore--stonetalon-mountains-north-pass" then
            p.tunnelHint="North pass"
        end
        add(p)
    end
end
function T.MapExits(map,stitched)
    return stitched and allRoads or roads[map] or {}
end
-- Compare endpoints in the departure map only. Far-side points and
-- unrelated personal samples must not suppress an active guide target.
function T.SameExit(stop,p)
    if not stop or stop.map~=p.map then return false end
    if stop.passStop and stop.atCrossing then
        return p.connection and p.tunnelHint and distanceSquared(stop,p)<=25^2
    end
    if stop.to~=p.to then return false end
    if stop.x==p.x and stop.y==p.y then return true end
    return stop.routeID and (stop.routeID==p.routeID or stop.routeID==p.signedRoute)
        and distanceSquared(stop,p)<12^2
end
function T.ReachedExit(point,map)
    return map and map~=point.from and (point.to==map or point.timber and timberDestinations[map]~=nil)
end
function T.FollowPassage(p,openMap)
    local returning=p==T.returnDoor
    local face=tunnelFaces[p.door]
    local edge=not returning and p.atCrossing and face and face.crossing or p
    return ns.Navigation.SetCustomWaypoint({
        map=p.map,x=p.x,y=p.y,z=p.z,passage=p.label,contactHint=p.tunnelHint,returnToDoor=returning,
        from=edge.from or edge.map,to=edge.to,arrival=edge.arrival,connection=edge.connection,
        approach=edge.approach,routeID=edge.routeID,timber=edge.timber,
        crossingAngle=(edge.connection or edge.approach) and edge.angle or nil,oneWay=edge.oneWay,
    },openMap)
end
function T.AlgazRoute(p)
    if #algazRoad~=8 or not p.connection or not p.arrival then return end
    local reverse=p.map==1432 and p.to==1437
    if not reverse and not (p.map==1437 and p.to==1432) then return end
    local start=algazRoad[reverse and 8 or 1]
    local f=ns.Data.doorFrames[p.map]
    if ((p.x-start.x)*f.w)^2+((p.y-start.y)*f.h)^2>25^2 then return end
    return {road=algazRoad,index=reverse and 8 or 1,step=reverse and -1 or 1}
end
-- Describe the position within a placement, without implying that the
-- player can walk from one portal to another.
local function openingSide(d)
    local center=siteCenters[d.site]
    if center and center.n>1 and not d.candidate then
        local dx,dy=center.y/center.n-d.wy,d.wx-center.x/center.n
        if dx*dx+dy*dy>4 then return " - "..direction(math.atan2(dy,dx)).." side" end
    end
    return ""
end
local function doors(map)
    if doorsByMap[map] then return doorsByMap[map] end
    local rows={}
    local f=ns.Data.doorFrames[map]
    if f then
        local zoneName=mapName(map)
        for index,d in ipairs(ns.Data.outdoorDoors) do
            if d.c==f.c then
                local x,y=(f.left-d.wy)/f.w,(f.top-d.wx)/f.h
                if x>=0 and y>=0 and x<=1 and y<=1 then
                    local home=owner(index)
                    if not home or home==map then
                        local category=doorTypes[d.kind]
                        local title=category and (category..(d.name and " - "..d.name or "")) or d.name or "Cave opening"
                        local area=d.areaID and ns.Safe(ns.API.Call("C_Map","GetAreaInfo",d.areaID))
                        if type(area)~="string" or area=="" then area=d.areaName end
                        local nearby=area and area~=d.name and area~=zoneName and ("Near "..area) or nil
                        if not d.name and nearby then
                            title=(category or "Opening").." near "..area
                            nearby=nil
                        end
                        title=title..openingSide(d)
                        rows[#rows+1]={map=map,x=x,y=y,door=index,site=d.site,kind=d.kind,unassigned=not home,
                            nearby=nearby,
                            label=(d.candidate and "Possible opening · " or "")..title,
                            source="Forever 71427 - "..(d.candidate and "unconfirmed passage" or d.threshold and "floor on both sides, access unverified" or "exterior portal")..
                                (home and "" or " · zone unconfirmed")..
                                (type(area)=="string" and area~="" and area~=d.name and (" · Near "..area) or "")}
                    end
                end
            end
        end
    end
    for _,p in ipairs(mouths) do
        if p.map==map then
            local match,distance=nearestDoor(rows,p)
            if match then
                if not ns.Data.outdoorDoors[match.door].name and not match.approachName
                    and not match.label:find(p.name or p.label,1,true) then
                    match.approachName=p.name or p.label
                    match.label=match.label.." · "..(p.name or p.label)
                end
                if distance<=12^2 then match.z=match.z or p.z end
            else
                local approach=ns.Copy(p)
                approach.label="Approach · "..(p.name or p.label)
                rows[#rows+1]=approach
            end
        end
    end
    for _,p in ipairs(rows) do
        if p.door and ns.char and ns.char.doorVisits then
            local d=ns.Data.outdoorDoors[p.door]
            local log=ns.char.doorVisits[d.site..":"..d.wx..":"..d.wy]
            if log and (log.map==p.map or (not log.map and not p.unassigned)) then
                local build=tonumber(ns.API.Client().build)
                p.observedExit=build and log.exited and tonumber(log.exitBuild)==build
                p.observedEntry=build and log.entered and tonumber(log.entryBuild)==build
                if p.observedExit or p.observedEntry then
                    p.label=(p.observedEntry and p.observedExit and "In and out" or p.observedEntry and "Entered" or "Exited").." - "..p.label
                    p.source=p.source.." - Observed nearby on this character"
                end
            end
        end
        local face=tunnelFaces[p.door]
        if face and not p.unassigned and map==ns.Data.outdoorDoors[p.door].zone then
            p.kind,p.label,p.tunnelHint,p.atCrossing="tunnel",face.label or p.label,face.hint,face.crossing~=nil
            p.source=face.hint.." - "..p.source
        elseif p.site=="1-372018" and timberDestinations[map] and not p.unassigned then
            p.kind,p.label,p.atCrossing="tunnel","Timbermaw Hold - "..timberDestinations[map],true
            p.tunnelHint="Choose the branch inside the tunnel."
        end
    end
    doorsByMap[map]=rows
    return rows
end
-- Quest IDs select the landmark. Its position comes from a Forever
-- survey, never from projecting the underground objective to the surface.
local questMouths={
    [21]="Echo Ridge Mine",[91752]="Echo Ridge Mine",
    [98321]="The Grizzled Den",[98319]="The Grizzled Den",
    [827]="Skull Rock",[5726]="Skull Rock",[932]="Fel Rock",[91732]="Jasperlode Mine",
}
-- Native map pins sometimes carry a quest and phase without the NPC.
-- Only resolve those cases with an explicit phase binding from the guide.
local phaseTarget={
    accept={[2541]=7317,[2561]=7317,[99053]=275744,[267]=1092,[4449]=173265,
        [95642]=256831,[95643]=256831,[6761]=3516,[6762]=4217},
    turnin={[2541]=7317,[2561]=7317,[407]=1931,[86585]=1092,[267]=1092,[4449]=173265,
        [95642]=256831,[95643]=256831,[6761]=4217,[4986]=4217,[4902]=3516},
}
local trailTitles={
    ["banethil-barrow-den"]="Ban'ethil · Oben Rageclaw",
    ["banethil-barrow-den-east"]="Ban'ethil · East chest",
    ["banethil-barrow-den-lower"]="Ban'ethil · Sapphire of Sky",
    ["stormrage-barrow-dens"]="Stormrage · Claw and Shadow",
    ["stormrage-barrow-dens-west"]="Stormrage · Fang",
    ["blackfathom-sunken-ruins"]="Blackfathom · Sunken tunnels",
}
local itemTrail={
    [3407]="banethil-barrow-den-lower",[16784]="blackfathom-sunken-ruins",
    [280679]="stormrage-barrow-dens",[280680]="stormrage-barrow-dens",[280502]="stormrage-barrow-dens-west",
}
local trails={}
for _,trail in ipairs(ns.Data.interiorTrails) do
    local p=trail.steps[1]
    local label=trailTitles[trail.id] or trail.name
    trails[trail.id]={id=trail.id,name=label,steps=trail.steps,
        start={map=p.map,x=p.x,y=p.y,z=p.z,label=label,trailID=trail.id,
            hint="Follow trail · "..label,source="Polestar · "..trail.name}}
end
function T.InteriorTrail(id) return trails[id] end
local function contactNPC(goal)
    if not goal or not goal.quest then return end
    local phase=phaseTarget[goal.t]
    if phase and not goal.object then
        return goal.npc or phase[goal.quest] or ns.Data.contactPhases[goal.t..":"..goal.quest]
    end
end
function T.ContactHint(goal)
    local npc=contactNPC(goal)
    return npc and ns.Data.contactDirections[npc]
end
local function guidedOpening(p)
    if p.access or p.contact or p.guideOnly or p.kind=="exit" then return p end
    local face=nearestDoor(doors(p.map),p,true)
    if not face then return p end
    local point=ns.Copy(p)
    point.x,point.y,point.z=face.x,face.y,face.z
    point.door,point.site=face.door,face.site
    point.source=face.source
    return point
end
function T.QuestApproach(goal)
    if not goal or not goal.quest then return end
    local npc=contactNPC(goal)
    local trail=trails[npc==7317 and "banethil-barrow-den" or goal.t=="collect" and itemTrail[goal.item]]
    if trail and (not goal.map or goal.map==trail.start.map) then return trail.start end
    -- The guide identifies the west opening for Zzarc' Vul and places
    -- Gornek just inside the Valley of Trials cave. Use the mapped mouth.
    local tunnel=npc==11556 and 1452 or (npc==11555 or npc==11557) and 1448
    if tunnel and (not goal.map or goal.map==tunnel) then
        for _,p in ipairs(ns.Data.recordedEntrances) do
            if p.tunnel=="timbermaw" and p.map==tunnel then return p end
        end
    end
    local contactSite=npc==1952 and "The Sepulcher" or (npc==11016 or npc==11020) and "Jaedenar"
    if contactSite and not goal.escort then
        for _,p in ipairs(mouths) do
            if p.name==contactSite and (not goal.map or p.map==goal.map) then return guidedOpening(p) end
        end
    end
    if npc==9117 or npc==3143 or npc==3156 or npc==3159 or goal.quest==181 and goal.fromId==300 then
        local site=goal.quest==181 and "Vul'Gol Ogre Mound" or npc==9117 and "Marshal's Refuge" or "Valley of Trials"
        for _,p in ipairs(mouths) do
            if p.name==site and (not goal.map or p.map==goal.map) and (site~="Valley of Trials" or p.y>.68 and p.y<.69) then return guidedOpening(p) end
        end
    end
    local contact=goal.t=="accept" or goal.t=="turnin"
    for _,p in ipairs(ns.Data.questApproaches) do
        if p.quest>0 and (p.quest==goal.quest or p.also==goal.quest) and (not goal.map or p.map==goal.map)
            and (p.contact and contact and goal.npc==p.target or not p.contact and not contact
                and (p.target==0 or p.target==goal.npc or p.target==goal.fromId)) then return guidedOpening(p) end
    end
    local target=goal.npc or goal.object or npc
    for _,p in ipairs(ns.Data.questApproaches) do
        if not goal.map or p.map==goal.map then
            if contact then
                if p.contact and target==p.target and (p.quest==goal.quest or p.also==goal.quest) then return p end
                for _,id in ipairs(p.contacts or {}) do if id==target then return p end end
            elseif goal.t=="kill" or goal.t=="collect" or goal.t=="complete" or goal.t=="interact" then
                for _,id in ipairs(p.objectives or {}) do if id==goal.quest then return guidedOpening(p) end end
            end
        end
    end
    local name=not contact and questMouths[goal.quest]
    if not contact and goal.quest==6122 and goal.map==1439 then
        for _,p in ipairs(mouths) do
            if p.label=="Cliffspring Falls" then return guidedOpening(p) end
        end
    end
    if name and goal.map then
        for _,p in ipairs(doors(goal.map)) do
            local d=p.door and ns.Data.outdoorDoors[p.door]
            if d and d.name==name and not d.candidate and d.total==1 and d.zone==goal.map then return p end
        end
    end
end
function T.RecordedDoors(instance)
    local list={}
    for _,p in ipairs(ns.Data.recordedEntrances) do
        if instance and (p.instance==instance or p.approachFor==instance) then list[#list+1]=p end
    end
    return list
end
function T.OtherOpenings(point)
    local rows,seen={},{}
    if point and point.tunnel then
        for _,p in ipairs(ns.Data.recordedEntrances) do
            if p~=point and p.tunnel==point.tunnel then rows[#rows+1]=p end
        end
        return rows
    end
    if point and (point.instance or point.approachFor) then
        for _,p in ipairs(T.RecordedDoors(point.instance or point.approachFor)) do
            if p~=point then rows[#rows+1]=p end
        end
        return rows
    end
    if not point or not point.site then return rows end
    local function collect(map)
        for _,p in ipairs(doors(map)) do
            if p.door and p.site==point.site and p.door~=point.door and not seen[p.door] and not p.unassigned
                and (not ns.Data.outdoorDoors[p.door].candidate or p.observedEntry or p.observedExit) then
                seen[p.door]=true
                local row=ns.Copy(p)
                if map~=point.map then row.label=mapName(map).." · "..row.label end
                rows[#rows+1]=row
            end
        end
    end
    collect(point.map)
    local d=ns.Data.outdoorDoors[point.door]
    if d and #rows+1<d.total then
        for map,f in pairs(ns.Data.doorFrames) do
            if f.c==d.c and map~=point.map then collect(map) end
        end
    end
    return rows
end
-- Indoor transitions also occur in houses. Keep unknown crossings
-- private and temporary unless the player explicitly marks one.
local function refreshOpenings()
    ns.World.RefreshPins()
    if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
    ns.After("doorGuide",ns.Main.UpdateGuide,.1)
end
function T.SaveOpening(point)
    if not point or point~=T.pendingOpening or not ns.char then return end
    if point~=T.returnDoor and GetTime()-point.observed>90 then return end
    local map=point.map
    local w,h=ns.WalkingNavigation.Scale(map)
    if not w or not h then return end
    ns.char.savedOpenings=ns.char.savedOpenings or {}
    local list=ns.char.savedOpenings[map] or {}
    ns.char.savedOpenings[map]=list
    local row
    for _,p in ipairs(list) do
        if ((p.x-point.x)*w)^2+((p.y-point.y)*h)^2<=6^2
            and (not p.z or not point.z or math.abs(p.z-point.z)<5) then row=p;break end
    end
    if not row then
        row={map=map,x=point.x,y=point.y,z=point.z,personal=true,source="Your marked Forever crossing"}
        list[#list+1]=row
    end
    if point.kind=="exit" then row.exited=true;row.exitBuild=ns.API.Client().build
    else row.entered=true;row.entryBuild=ns.API.Client().build end
    row.kind=row.exited and "exit" or "entrance"
    row.label=row.entered and row.exited and "My entrance and exit" or row.exited and "My exit" or "My entrance"
    T.pendingOpening=nil
    ns.Message(row.label..string.format(" saved at %.1f, %.1f.",row.x*100,row.y*100))
    refreshOpenings()
end
function T.ForgetOpening(point)
    for i,p in ipairs(ns.char.savedOpenings and ns.char.savedOpenings[point.map] or {}) do
        if p==point then table.remove(ns.char.savedOpenings[point.map],i);refreshOpenings();return end
    end
end
-- Keep the return waypoint on the outside of the opening actually crossed.
local function observeDoor(old,point)
    if not old or old.map~=point.map or point.time-old.time>1 or point.time<old.time then return end
    local entry=old.outdoors==true and point.indoors==true
    local exit=old.indoors==true and point.outdoors==true
    if not entry and not exit then return end
    local w,h=ns.WalkingNavigation.Scale(point.map)
    if not w or not h or ((old.x-point.x)*w)^2+((old.y-point.y)*h)^2>20^2 then return end
    local outside=entry and old or point
    local best,dist,second=nil,18^2,math.huge
    for _,p in ipairs(doors(point.map)) do
        local d=((outside.x-p.x)*w)^2+((outside.y-p.y)*h)^2
        if p.door then
            if d<dist then second=best and dist or second;dist=d;best=p
            elseif d<second then second=d end
        end
    end
    if best and math.sqrt(second)-math.sqrt(dist)<3 then best=nil end
    T.pendingOpening=nil
    if not best then
        T.pendingOpening={map=outside.map,x=outside.x,y=outside.y,z=outside.z,observed=point.time,
            kind=entry and "entrance" or "exit",label=entry and "Way out - last outdoor position" or "Recent exit - cave or building",
            source="Observed indoor transition on this character"}
        if entry then T.returnDoor=T.pendingOpening end
        local recent=T.pendingOpening
        refreshOpenings()
        if exit then C_Timer.After(90,function()
            if T.pendingOpening==recent and recent~=T.returnDoor then
                T.pendingOpening=nil
                refreshOpenings()
            end
        end) end
        return
    end
    local d=ns.Data.outdoorDoors[best.door]
    local key=d.site..":"..d.wx..":"..d.wy
    ns.char.doorVisits=ns.char.doorVisits or {}
    local log=ns.char.doorVisits[key] or {}
    if log.map and log.map~=outside.map then log={} end
    log.map=outside.map
    ns.char.doorVisits[key]=log
    if entry then log.entered=true;log.entryBuild=ns.API.Client().build
    else log.exited=true;log.exitBuild=ns.API.Client().build end
    if entry then
        T.returnDoor={map=outside.map,x=outside.x,y=outside.y,z=outside.z,label="Way out - "..best.label,
            source="Your last outdoor position at this opening",site=best.site,door=best.door}
    end
    doorsByMap={}
    ns.After("doorGuide",ns.Main.UpdateGuide,.1)
    ns.World.RefreshPins()
    if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
end
-- The client sometimes returns the parent zone. A fallback requires a
-- matching Forever micro-map ID, name and surveyed portal footprint.
local function interiorPins(map,rows)
    local indices=ns.Data.interiorOpenings[map]
    if not indices then return end
    local frame=ns.Data.interiorFrames[map]
    local info=ns.API.Call("C_Map","GetMapInfo",map)
    for _,index in ipairs(indices) do
        local d=ns.Data.outdoorDoors[index]
        if d and not d.candidate then
            local p={map=map,door=index,site=d.site,kind="exit"}
            if CreateVector2D then
                local target,pos=ns.API.Call("C_Map","GetMapPosFromWorldPos",d.c,CreateVector2D(d.wx,d.wy),map)
                pos=ns.Safe(pos)
                if ns.Safe(target)==map and pos and pos.GetXY then
                    local ok,x,y=pcall(pos.GetXY,pos)
                    if ok then p.x=ns.Safe(x);p.y=ns.Safe(y) end
                end
            end
            if not valid(p) and frame and info and ns.Safe(info.name)==frame.name and d.name==frame.name then
                p.x=(frame.left-d.wy)/frame.w
                p.y=(frame.top-d.wx)/frame.h
            end
            if valid(p) then
                local outside=d.zone and mapName(d.zone) or d.areaName or d.name
                p.label="Opening toward "..outside..openingSide(d)
                p.nearby="Floor and access unconfirmed"
                p.source="Forever 71427 · Outdoor portal projected onto this map. Floor and reverse travel unconfirmed."
                rows[#rows+1]=p
            end
        end
    end
end
-- Collapse only the presentation list. Keep the original objects so
-- return waypoint identity and ForgetOpening continue to work.
local function surfaceMarker(rows,p,temporary)
    local w,h=ns.WalkingNavigation.Scale(p.map)
    local match
    for i,q in ipairs(rows) do
        if p.door and q.door==p.door then match=i;break end
        if q.map==p.map and w and h and (q.door or temporary and q.personal)
            and (not p.door or not q.door) and (not p.z or not q.z or math.abs(p.z-q.z)<5)
            and ((p.x-q.x)*w)^2+((p.y-q.y)*h)^2<=6^2 then
            if match then match=false;break end
            match=i
        end
    end
    if match then table.remove(rows,match) end
    if temporary then table.insert(rows,1,p) else rows[#rows+1]=p end
end
function T.Passages(map,stitched)
    local rows={}
    if not map then return rows end
    local eligible=zone(map)
    if stitched then
        local seen={}
        for id in pairs(ns.Data.doorFrames) do
            for _,p in ipairs(doors(id)) do
                if not p.door or not seen[p.door] then
                    rows[#rows+1]=p
                    if p.door then seen[p.door]=true end
                end
            end
        end
    elseif interiors[map] then
        interiorPins(map,rows)
    else
        for _,point in ipairs(doors(map)) do rows[#rows+1]=point end
    end
    for _,list in ipairs({ns.Data.recordedEntrances,ns.Data.questApproaches}) do
        for _,p in ipairs(list) do
            if not p.access and not p.guideOnly and (stitched or p.map==map) then
                local match=p.quest and not p.instance and nearestDoor(rows,p)
                if p.tunnel=="timbermaw" then
                    for _,old in ipairs(rows) do
                        if old.map==p.map and old.site=="1-372018" and not old.unassigned then match=true;break end
                    end
                end
                local frame=ns.Data.doorFrames[p.map]
                if not match and frame and p.hint then
                    for _,old in ipairs(rows) do
                        if not old.door and old.map==p.map and ((old.x-p.x)*frame.w)^2+((old.y-p.y)*frame.h)^2<=10^2 then
                            match=true;break
                        end
                    end
                end
                if not match then rows[#rows+1]=p end
            end
        end
    end
    for i=#rows,1,-1 do
        local p=rows[i]
        if p.door and (p.unassigned or ns.Data.outdoorDoors[p.door].candidate)
            and not (p.observedEntry or p.observedExit) then table.remove(rows,i) end
    end
    for id,list in pairs(ns.char and ns.char.savedOpenings or {}) do
        if stitched or id==map then
            for _,p in ipairs(list) do surfaceMarker(rows,p,false) end
        end
    end
    local recent=T.pendingOpening
    if recent and recent.kind=="exit" and recent.map==map and GetTime()-recent.observed<=90 then
        surfaceMarker(rows,recent,true)
    end
    if T.returnDoor and T.returnDoor.map==map then surfaceMarker(rows,T.returnDoor,true) end
    if not eligible then return rows end
    if interiors[map] then
        local w,h=ns.WalkingNavigation.Scale(map)
        for _,entry in ipairs(ns.char and ns.char.interiorArrivals and ns.char.interiorArrivals[map] or {}) do
            local near=false
            for _,p in ipairs(rows) do
                if w and h and ((p.x-entry.x)*w)^2+((p.y-entry.y)*h)^2<12^2 then near=true;break end
            end
            if not near and ns.Forever.BuildMatches(entry) then rows[#rows+1]={map=map,x=entry.x,y=entry.y,z=entry.z,
                label="Entry from "..mapName(entry.from),source="Your arrival inside this passage · reverse travel unconfirmed"} end
        end
    end
    for _,p in ipairs(links(map)) do
        if zone(p.to) and (interiors[map] or interiors[p.to]) then
            local action=interiors[map] and not interiors[p.to] and "Exit to " or "Passage to "
            if p.observed then action="Observed "..action:lower() end
            rows[#rows+1]={map=p.map,x=p.x,y=p.y,kind=interiors[map] and "exit" or "entrance",label=action..mapName(p.to),source=p.provenance}
        end
    end
    return rows
end
function T.Connection(destination,goal)
    local current,x,y=ns.API.Position()
    if not destination or not current or current==destination.map then return destination end
    -- Preserve explicit boat/hearth/taxi instructions and native arrival evidence.
    local kind=goal and goal.t
    if kind=="fly" or kind=="hearth" or kind=="boat" or kind=="zeppelin" or kind=="portal" then return destination end
    local key=table.concat({current,math.floor((x or 0)*100),math.floor((y or 0)*100),destination.map,destination.x or "",destination.y or "",T.connectionRevision or 0},":")
    local now=type(GetTime)=="function" and ns.Safe(GetTime()) or 0
    local cached=T.connectionCache
    if not cached or cached.key~=key or now-cached.time>30 then
        -- Each arrival, not each zone, is a distinct state. All costs are
        -- horizontal yards. A link without an arrival is useful only as a
        -- last native indoor exit, never as a free intermediate shortcut.
        local graph,best,queue={},{},{}
        local start={map=current,x=x,y=y}
        local found,fallback,winner=nil,nil,math.huge
        local function distance(a,b)
            if not a.x or not a.y or not b.x or not b.y then return math.huge end
            local w,h=ns.WalkingNavigation.Scale(a.map)
            if w and h then return math.sqrt(((a.x-b.x)*w)^2+((a.y-b.y)*h)^2) end
            return math.sqrt(distanceSquared(a,b))
        end
        local function length(edge)
            local a,b=ns.Data.doorFrames[edge.map],ns.Data.doorFrames[edge.to]
            if not a or not b or a.c~=b.c then return 0 end
            local dest=edge.arrival
            return math.sqrt((a.left-a.w*edge.x-b.left+b.w*dest.x)^2+(a.top-a.h*edge.y-b.top+b.h*dest.y)^2)
        end
        queue[1]={at=start,cost=0}
        while #queue>0 do
            local k=1
            for i=2,#queue do if queue[i].cost<queue[k].cost then k=i end end
            local node=table.remove(queue,k)
            if node.cost>=winner then break end
            if not node.via or node.cost==best[node.via] then
                local map=node.at.map
                if map==destination.map then
                    local tail=destination.x and destination.y and distance(node.at,destination) or 0
                    if node.cost+tail<winner then found,winner=node,node.cost+tail end
                else
                    graph[map]=graph[map] or links(map)
                    for _,p in ipairs(graph[map]) do
                        local cost=node.cost+distance(node.at,p)
                        if valid(p.arrival) and p.arrival.map==p.to then
                            cost=cost+length(p)
                            if cost<math.min(best[p] or math.huge,winner) then
                                best[p]=cost
                                queue[#queue+1]={at=p.arrival,cost=cost,via=p,previous=node}
                            end
                        elseif p.native and p.to==destination.map and (not fallback or cost<fallback.cost) then
                            fallback={cost=cost,via=p,previous=node}
                        end
                    end
                end
            end
        end
        local child=found or fallback
        if child then
            local stages={}
            while child.via do table.insert(stages,1,child.via);child=child.previous end
            found=ns.Copy(stages[1]);found.stages=stages
        end
        -- A local sign can guide the approach, never extend the graph.
        -- Prefer direct recorded crossings over signs, and signs over detours.
        if not found or (found.stages and #found.stages>1) then
            local bestSign,near
            for _,pin in ipairs(T.MapExits(current)) do
                if pin.approach and pin.to==destination.map and walkableBorder(current,pin.to) then
                    local d=distance(start,pin)
                    if not near or d<near then bestSign,near=pin,d end
                end
            end
            if bestSign then found=bestSign end
        end
        cached={key=key,time=now,point=found};T.connectionCache=cached
    end
    if not cached.point then
        return destination,"Direct bearing only. Travel to "..mapName(destination.map).." from "..mapName(current)..". No verified connection directions are available for this trip yet. The map pin marks the final objective."
    end
    local p=cached.point
    if p.approach then return p,p.label.." - "..p.tunnelHint.." Signed approach only. Crossing unverified." end
    if not p.label then p=ns.Copy(p);p.label=(interiors[current] and "Exit to " or "Cross to ")..mapName(p.to) end
    local names={}
    for _,stage in ipairs(p.stages or {}) do names[#names+1]=stage.name or mapName(stage.to) end
    return p,p.label..string.format(" at %.1f, %.1f",p.x*100,p.y*100)..(p.farSide and " on the far side" or "")..
        (#names>1 and (". Route · "..table.concat(names," -> ")) or "").."."
end
function T.ObserveCrossing()
    if not ns.char or not ns.API.Client().supported then return end
    local map,x,y=ns.API.Position();local now=type(GetTime)=="function" and ns.Safe(GetTime())
    local ground=type(IsFlying)=="function" and ns.Safe(IsFlying())==false
        and type(UnitOnTaxi)=="function" and ns.Safe(UnitOnTaxi("player"))==false
        and type(IsInInstance)=="function" and ns.Safe(IsInInstance())==false
    local point={map=map,x=x,y=y,time=now,swim=type(IsSwimming)=="function" and ns.Safe(IsSwimming())==true}
    if not ground or not now or not valid(point) or not zone(map)
        or type(IsFalling)=="function" and ns.Safe(IsFalling())==true
        or type(UnitIsDeadOrGhost)=="function" and ns.Safe(UnitIsDeadOrGhost("player"))==true then
        T.previousGround=nil;return
    end
    point.indoors=type(IsIndoors)=="function" and ns.Safe(IsIndoors())
    point.outdoors=type(IsOutdoors)=="function" and ns.Safe(IsOutdoors())
    if type(UnitPosition)=="function" then
        local wx,wy,height,continent=UnitPosition("player")
        point.z=ns.Safe(height)
        point.wx,point.wy,point.c=ns.Safe(wx),ns.Safe(wy),ns.Safe(continent)
    end
    local old=T.previousGround;T.previousGround=point
    if T.returnDoor and (point.outdoors or point.map~=T.returnDoor.map) then
        T.returnDoor=nil;ns.World.RefreshPins()
        if ns.char.customWaypoint and ns.char.customWaypoint.returnToDoor then ns.Navigation.ClearCustomWaypoint() end
        ns.After("doorGuide",ns.Main.UpdateGuide,.1)
        if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
    end
    observeDoor(old,point)
    if old and type(point.z)=="number" and type(old.z)=="number" and math.abs(point.z-old.z)>12 then return end
    if not old or old.map==map or now-old.time>2 or now<old.time or not walkableBorder(old.map,map) then return end
    -- Project the new position into the previous map to reject hearths, portals
    -- and distant jumps. A map change alone is never crossing evidence.
    local w,h=ns.API.Call("C_Map","GetMapWorldSize",old.map);w,h=ns.Safe(w),ns.Safe(h)
    local frame=ns.Data.doorFrames[old.map]
    if type(w)~="number" or type(h)~="number" or w<=0 or h<=0 then
        if not frame then return end
        w,h=frame.w,frame.h
    end
    local projected=ns.API.Call("C_Map","GetPlayerMapPosition",old.map,"player")
    local px,py
    if projected and projected.GetXY then
        local ok,u,v=pcall(projected.GetXY,projected)
        if ok then px,py=ns.Safe(u),ns.Safe(v) end
    end
    if type(px)~="number" or type(py)~="number" then
        -- At borders outside the old map rectangle the client may
        -- stop projecting the player. Measure the actual ground step.
        if not frame or interiors[map] or interiors[old.map] or old.c~=frame.c or point.c~=old.c
            or type(old.wx)~="number" or type(old.wy)~="number"
            or type(point.wx)~="number" or type(point.wy)~="number" then return end
        px,py=old.x+(old.wy-point.wy)/w,old.y+(old.wx-point.wx)/h
    end
    if ((px-old.x)*w)^2+((py-old.y)*h)^2>80^2 then return end
    if interiors[map] or interiors[old.map] then
        if ((px-old.x)*w)^2+((py-old.y)*h)^2>25^2 then return end
        -- Match the actual indoor/outdoor transition in the outdoor frame.
        -- A micro-map change without both native flags is insufficient.
        if interiors[map] and not interiors[old.map] and old.outdoors and point.indoors then
            observeDoor(old,{map=old.map,x=px,y=py,time=now,indoors=true})
        elseif interiors[old.map] and not interiors[map] and old.indoors and point.outdoors then
            local p=T.Project(old,map)
            if p then observeDoor({map=map,x=p.x,y=p.y,time=old.time,indoors=true},point) end
        end
        if interiors[map] and not point.outdoors then
            T.returnDoor={map=map,x=x,y=y,z=point.z,label="Entry from "..mapName(old.map),
                source="Your observed arrival inside this passage"}
            ns.After("doorGuide",ns.Main.UpdateGuide,.1)
            ns.World.RefreshPins()
            if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
        end
    end
    ns.char.zoneCrossings=ns.char.zoneCrossings or {}
    local function save(from,to)
        local rows=ns.char.zoneCrossings[from.map] or {};ns.char.zoneCrossings[from.map]=rows
        local sample={map=from.map,x=from.x,y=from.y,z=from.z,to=to.map,arrival={map=to.map,x=to.x,y=to.y,z=to.z},
            build=ns.API.Client().build,connection=true,observed=true,swim=from.swim or to.swim,provenance="Observed nearby ground crossing"}
        for i,p in ipairs(rows) do
            if ns.Forever.BuildMatches(p) and sameCrossing(p,sample) then
                if not p.z and sample.z then rows[i]=sample end
                return
            end
        end
        if #rows<128 then rows[#rows+1]=sample end
    end
    local function recordInteriorSide(from,to,iw,ih)
        if not interiors[from.map] then return end
        ns.char.interiorArrivals=ns.char.interiorArrivals or {}
        local list=ns.char.interiorArrivals[from.map] or {}
        ns.char.interiorArrivals[from.map]=list
        for _,p in ipairs(list) do
            if p.from==to.map and ns.Forever.BuildMatches(p) and ((p.x-from.x)*iw)^2+((p.y-from.y)*ih)^2<12^2 then return end
        end
        if #list<64 then list[#list+1]={map=from.map,x=from.x,y=from.y,z=from.z,from=to.map,build=ns.API.Client().build} end
    end
    if interiors[map] then
        local iw,ih=ns.WalkingNavigation.Scale(map)
        if iw and ih then
            recordInteriorSide(point,old,iw,ih)
        end
    end
    save(old,point);T.connectionRevision=(T.connectionRevision or 0)+1;T.connectionCache=nil
    ns.World.RefreshPins()
    if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
end
ns.On("PLAYER_LEAVING_WORLD",function() T.returnDoor=nil;T.pendingOpening=nil;T.previousGround=nil end)
ns.On("PLAYER_ENTERING_WORLD",function()
    doorsByMap,owners={},{}
    local p=ns.char and ns.char.customWaypoint
    if p and p.map==1426 and p.x==.305 and p.y==.345 and p.to==1437
        and (p.passage=="Approach to Wetlands" or p.passage=="To Wetlands" or p.passage=="Walk to Wetlands") then
        ns.Navigation.ClearCustomWaypoint()
    elseif p and valid(p) and type(p.passage)=="string" and (p.approach or p.passage:find("^Approach to ")) then
        -- Preserve an already selected road sign across an update.
        for _,sign in ipairs(roads[p.map] or {}) do
            if p.to==sign.to and p.x==sign.x and p.y==sign.y then
                p.passage,p.contactHint,p.crossingAngle=sign.label,sign.tunnelHint,sign.angle
                p.approach,p.timber,p.from=sign.approach,sign.timber,sign.map
                p.connection,p.routeID,p.arrival=sign.connection,sign.routeID,sign.arrival
                break
            end
        end
    elseif p and valid(p) and type(p.passage)=="string" and (p.passage:find("^Cave opening") or p.connection) then
        for _,edge in ipairs(exits[p.map] or {}) do
            if p.connection and not edge.farSide and edge.to==p.to and p.x==edge.x and p.y==edge.y then
                p.passage,p.contactHint,p.crossingAngle=edge.label,edge.tunnelHint,edge.angle
                p.arrival,p.routeID=edge.arrival,edge.routeID
                break
            end
        end
        for _,face in pairs(tunnelFaces) do
            local edge=face.crossing
            local sameEdge=edge and p.connection and edge.to==p.to and edge.x==p.x and edge.y==p.y
            if face.label and face.map==p.map and (sameEdge or (face.x-p.x)^2+(face.y-p.y)^2<.0001^2) then
                p.passage,p.contactHint=face.label,face.hint
                if edge and not p.returnToDoor then
                    p.connection,p.from,p.to,p.arrival,p.crossingAngle=true,edge.map,edge.to,edge.arrival,edge.angle
                end
                break
            end
        end
    end
    if p and valid(p) and type(p.passage)=="string" and p.passage:find("^Cave opening") and not p.returnToDoor then
        for _,door in ipairs(doors(p.map)) do
            if door.door and not door.unassigned and not ns.Data.outdoorDoors[door.door].candidate and distanceSquared(door,p)<1 then
                p.passage,p.contactHint=door.label,door.tunnelHint
                break
            end
        end
    end
    if ns.char and ns.char.customWaypoint and ns.char.customWaypoint.returnToDoor and not T.returnDoor then
        ns.Navigation.ClearCustomWaypoint()
    end
end)
for _,event in ipairs({"ZONE_CHANGED_NEW_AREA","ZONE_CHANGED","PLAYER_ENTERING_WORLD"}) do
    ns.On(event,function()
        T.connectionCache=nil
        ns.After("zoneConnection",function() ns.Emit("STATE_CHANGED","location") end)
    end)
end
