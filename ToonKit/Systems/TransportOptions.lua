local addonName, ns = ...
local T=ns.Travel
local function same(a,b) return type(a)=="string" and type(b)=="string" and a:lower()==b:lower() end
local function coordinates(x,y)
    return type(x)=="number" and type(y)=="number" and x>=0 and x<=1 and y>=0 and y<=1
end
function T.Project(point,map)
    if point.map==map then return point end
    if not CreateVector2D then return end
    local continent,world=ns.API.Call("C_Map","GetWorldPosFromMapPos",point.map,CreateVector2D(point.x,point.y))
    if not world or type(ns.Safe(continent))~="number" then return end
    local target,pos=ns.API.Call("C_Map","GetMapPosFromWorldPos",continent,world,map)
    if ns.Safe(target)~=map or not pos or not pos.GetXY then return end
    local ok,x,y=pcall(pos.GetXY,pos);x,y=ns.Safe(x),ns.Safe(y)
    if ok and type(x)=="number" and type(y)=="number" and x>=0 and x<=1 and y>=0 and y<=1 then return {map=map,x=x,y=y,native=true} end
end
function T.NodePoint(record,map)
    local points=record and record.points
    if type(points)~="table" then return end
    local exact=points[map]
    if type(exact)=="table" and (not exact.map or exact.map==map) and coordinates(exact.x,exact.y) then
        if exact.map then return exact end
        return {map=map,x=exact.x,y=exact.y,native=exact.native}
    end
    for _,p in pairs(points) do
        if type(p)=="table" and type(p.map)=="number" and coordinates(p.x,p.y) then
            local projected=T.Project(p,map);if projected then return projected end
        end
    end
end
function T.CaptureFlights()
    if not ns.char then return end
    local map,x,y=ns.API.Position();map=map or ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    local seen={};local states=Enum and Enum.FlightPathState
    if not states then return end
    local byOrigin={}
    local taxiMap=type(GetTaxiMapID)=="function" and ns.Safe(GetTaxiMapID())
    local zone=map
    if type(taxiMap)=="number" and taxiMap>0 then map=taxiMap end
    for depth=1,9 do
        if depth==2 and seen[taxiMap] and zone~=taxiMap then map=zone end
        if type(map)~="number" or map<=0 or seen[map] then break end;seen[map]=true
        local rows=ns.API.Call("C_TaxiMap","GetAllTaxiNodes",map)
        local origin,reachable
        if type(rows)=="table" then
            reachable={}
            for _,raw in ipairs(rows) do
                local id,state=ns.Safe(raw.nodeID),T.TaxiState(raw,states)
                if type(id)=="number" then
                    if state==states.Current or state==states.Reachable then
                        local name=ns.Safe(raw.name)
                        if type(name)=="string" then
                            ns.char.travelNodes=ns.char.travelNodes or {}
                            local record=ns.char.travelNodes[id] or {points={}}
                            record.name=name;record.known=true;record.points=record.points or {}
                            local position=ns.Safe(raw.position)
                            if position and position.GetXY then
                                local ok,px,py=pcall(position.GetXY,position);px,py=ns.Safe(px),ns.Safe(py)
                                if ok and type(px)=="number" and type(py)=="number" and px>=0 and px<=1 and py>=0 and py<=1 then record.points[map]={map=map,x=px,y=py,native=true} end
                            end
                            ns.char.travelNodes[id]=record
                        end
                    end
                    if state==states.Current then origin=id end
                    if state==states.Reachable then reachable[id]=true end
                end
            end
            if origin then
                T.FlightSlots(origin,rows,states)
                byOrigin[origin]=byOrigin[origin] or {}
                for id in pairs(reachable) do byOrigin[origin][id]=true end
                local record=(ns.char.travelNodes or {})[origin]
                if zone and record and coordinates(x,y) then
                    record.points=record.points or {};record.points[zone]={map=zone,x=x,y=y,native=true}
                end
            end
        end
        local info=ns.API.Call("C_Map","GetMapInfo",map);map=type(info)=="table" and ns.Safe(info.parentMapID) or nil
    end
    if not next(byOrigin) then return end
    ns.char.travelFlights=ns.char.travelFlights or {}
    ns.char.travelFlightContext=ns.char.travelFlightContext or {}
    local client=ns.API.Client()
    local populated=false
    for origin,targets in pairs(byOrigin) do
        ns.char.travelFlights[origin]=targets
        ns.char.travelFlightContext[origin]={build=client.build,faction=ns.State.faction,zone=zone}
        if next(targets) then populated=true end
    end
    T.nodeRevision=(T.nodeRevision or 0)+1;T.optionCache=nil;ns.Emit("STATE_CHANGED")
    return populated
end
ns.On("TAXIMAP_OPENED",function()
    T.CaptureFlights()
    ns.After("transportChoices",function()
        if T.NeedsFlightRefresh() then T.CaptureFlights() end
    end,.25)
end)
function T.HomePoint(bind)
    if type(bind)~="string" or bind=="" then return end
    local home=ns.char.homeBindObservation
    if home and same(home.name,bind) and type(home.map)=="number" and type(home.x)=="number" and type(home.y)=="number" then return home end
    if not T.homePoints then
        T.homePoints={}
        for _,r in ipairs(ns.Data.routes) do for _,s in ipairs(r.steps or {}) do for _,g in ipairs(s.goals or {}) do
            if g.t=="sethome" and type(g.location)=="string" and g.map and g.x and g.y then
                local key=g.location:lower();local old=T.homePoints[key]
                if not old then T.homePoints[key]={name=g.location,map=g.map,x=g.x,y=g.y}
                elseif old.map~=g.map then old.ambiguous=true end
            end
        end end end
    end
    local point=type(bind)=="string" and T.homePoints[bind:lower()]
    if point and not point.ambiguous then return point end
end
-- Boarding markers are directional. Resolve their named destination to a
-- Forever port's zone, never use a departure pin as a landing coordinate.
-- Ambiguous names and destinations without a corresponding port stay manual.
local function boardingLeg(current,destination)
    local rows=ns.Data.transportPOIs or {}
    local function permitted(row)
        return (not row.faction or row.faction==ns.State.faction)
            and type(row.x)=="number" and type(row.y)=="number"
    end
    for _,from in ipairs(rows) do
        if from.map==current and permitted(from) then
            local target,ambiguous
            for _,port in ipairs(rows) do
                if permitted(port) and port.kind==from.kind and same(port.origin,from.destination) then
                    if target and target~=port.map then ambiguous=true end
                    target=port.map
                end
            end
            if not ambiguous and target==destination then
                return {kind=from.kind:lower(),title=from.name,point=from,nextMap=target,
                    origin=from.origin,target=from.destination,
                    text=from.description..". Take the "..from.kind:lower().." to "..from.destination..
                        ". After landing, follow the next guide marker."}
            end
        end
    end
end
function T.Transport(destination,current)
    if not ns.char or ns.char.preferWalking or not destination or type(destination.map)~="number" or not current then return end
    local bind=type(GetBindLocation)=="function" and ns.Safe(GetBindLocation())
    local home=T.HomePoint(bind)
    local hearthUseful=current~=destination.map
    if not hearthUseful and home and coordinates(destination.x,destination.y) then
        local _,x,y=ns.API.Position()
        if type(x)=="number" and type(y)=="number" then
            hearthUseful=(x-destination.x)^2+(y-destination.y)^2>.16^2
                and (home.x-destination.x)^2+(home.y-destination.y)^2<.06^2
        end
    end
    if hearthUseful and home and home.map==destination.map and same(home.name,bind) then
        for _,item in ipairs(ns.State.bags or {}) do if item.id==6948 then
            local start,duration,enabled=ns.API.Call("C_Container","GetContainerItemCooldown",item.bag,item.slot)
            start,duration,enabled=ns.Safe(start),ns.Safe(duration),ns.Safe(enabled)
            local now=type(GetTime)=="function" and ns.Safe(GetTime())
            if type(start)=="number" and type(duration)=="number" and type(now)=="number" and (enabled==1 or enabled==true) and start+duration<=now then
                return {kind="hearth",title="Hearthstone to "..bind,text="Use your Hearthstone to return to "..bind..". Then continue to the quest destination.",nextMap=home.map,point=home}
            end
        end end
    end
    if current==destination.map then return end
    local context=ns.char.travelFlightContext or {}
    local build=ns.API.Client().build
    local function applicable(id,map)
        local observed=context[id]
        -- Older character records retain their directed routes. New native
        -- observations also disambiguate overlapping zone map rectangles.
        return not observed or (not observed.zone or observed.zone==map)
            and (not observed.build or tostring(observed.build)==tostring(build))
            and (not observed.faction or observed.faction==ns.State.faction)
    end
    local key=table.concat({current,destination.map,T.nodeRevision or 0,tostring(build),tostring(ns.State.faction),tostring(ns.char)},":")
    if not T.optionCache or T.optionCache.key~=key then
        local origins,targets={},{}
        for id,record in pairs(ns.char.travelNodes or {}) do if type(record)=="table" and record.known and type(record.name)=="string" then
            local p=applicable(id,current) and T.NodePoint(record,current);if p then origins[#origins+1]={id=id,record=record,point=p} end
            p=applicable(id,destination.map) and T.NodePoint(record,destination.map);if p then targets[#targets+1]={id=id,record=record,point=p} end
        end end
        T.optionCache={key=key,origins=origins,targets=targets}
    end
    local here,x,y=ns.API.Position();local best,score
    for _,a in ipairs(T.optionCache.origins) do for _,b in ipairs(T.optionCache.targets) do if a.id~=b.id then
        local cost=(here==current and coordinates(x,y) and (a.point.x-x)^2+(a.point.y-y)^2 or 0)
            +(coordinates(destination.x,destination.y) and (b.point.x-destination.x)^2+(b.point.y-destination.y)^2 or 0)
        local offered=(ns.char.travelFlights or {})[a.id]
        local verified=type(offered)=="table" and offered[b.id]==true
        if verified and (not score or cost<score) then
            best={kind="fly",title="Fly to "..b.record.name,nextMap=destination.map,point=a.point,
                from=a.id,to=b.id,origin=a.record.name,target=b.record.name}
            score=cost
        end
    end end end
    if best then
        best.text="Fly from "..best.origin.." to "..best.target.." ("..T.FlightTime(best.from,best.to).."). Then continue to the quest destination."
    end
    return best or boardingLeg(current,destination.map)
end
function T.Directions(destination,current)
    local option=T.Transport(destination,current)
    if option then option.itinerary=option.text;return option end
end
local connection=T.Connection
T.GroundConnection=connection
function T.Connection(destination,goal)
    local current=ns.API.Position();local kind=goal and goal.t
    if kind~="fly" and kind~="hearth" and kind~="boat" and kind~="zeppelin" and kind~="portal" then
        local option=T.Transport(destination,current)
        if option then return option.kind=="hearth" and destination or option.point,option.text end
    end
    return connection(destination,goal)
end
function T.Markers()
    return ns.Data.transportPOIs
end
function T.BoardingPoints(map,stitched,mini)
    local list={}
    local s=ns.db.settings
    for _,r in ipairs(T.Markers()) do
        local visible=r.water and s.mapBoatPins~=false or not r.water and not mini and s.mapTransportPins~=false
        if visible and (not r.faction or r.faction==ns.State.faction) then
            local point=stitched and r or T.Project(r,map)
            if point then list[#list+1]={route=r,point=point} end
        end
    end
    return list
end
function T.FollowBoardingPoint(r,openMap)
    -- Retain the departure zone even on continent and seamless maps.
    ns.Navigation.SetCustomWaypoint({map=r.map,x=r.x,y=r.y,passage=r.origin.." - "..r.name,
        dock=r.water and r.description or nil},openMap==true)
end
