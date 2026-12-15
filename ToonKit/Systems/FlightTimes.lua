local addonName, ns = ...
local T=ns.Travel
local slots,names,ride,opened={},{},nil,false
local activeOrigin,destinations,openedSide=nil,{},nil
local slotIDs,nextRecovery={},0
local ambiguousSelection=false
local function duration(seconds)
    local n=math.max(1,math.floor(seconds+.5))
    return string.format("%d:%02d",math.floor(n/60),n%60)
end
local _,build=GetBuildInfo()
build=ns.Safe(build)
local function key(ids)
    local faction=ns.State.faction
    if not build or not ids or (faction~="Alliance" and faction~="Horde") then return end
    return build..":"..faction..":"..table.concat(ids,">")
end
local function sample(ids)
    local id=key(ids)
    return id and ns.Forever.Ride(id,(ns.db.timedFlights or {})[id])
end
-- Only the taxi UI establishes the path. A direct distance record does
-- not imply that the player's route is direct, or even reachable.
local function path(slot,ids,origin)
    if type(GetNumRoutes)~="function" or type(TaxiGetNodeSlot)~="function" then return end
    local count=ns.Safe(GetNumRoutes(slot))
    if type(count)~="number" or count<1 or count>64 or count%1~=0 then return end
    local route,seen={origin},{[origin]=true}
    for i=1,count do
        local a=ids[ns.Safe(TaxiGetNodeSlot(slot,i,true))]
        local b=ids[ns.Safe(TaxiGetNodeSlot(slot,i,false))]
        -- Missing or contradictory start slots only prove endpoints.
        if a~=route[i] or not b or seen[b] then return end
        seen[b]=true
        route[i+1]=b
    end
    return route
end
function T.TaxiState(raw,states)
    local slot=ns.Safe(raw.slotIndex)
    if type(slot)=="number" and slot>0 and type(TaxiNodeGetType)=="function" then
        local ok,value=pcall(TaxiNodeGetType,slot)
        local kind=ok and ns.Safe(value)
        if kind=="CURRENT" then return states.Current end
        if kind=="REACHABLE" then return states.Reachable end
    end
    return ns.Safe(raw.state)
end
function T.FlightSlots(origin,rows,states)
    if openedSide~=ns.State.faction or not opened or type(origin)~="number" or origin<=0 then return end
    if activeOrigin and activeOrigin~=origin then return end
    activeOrigin=origin
    T.lastOrigin=origin
    -- Map, parent-map and pin callbacks can supply different subsets of
    -- the taxi network. Keep their slot identities for this opening only.
    local ids,byName=slotIDs,{}
    if type(NumTaxiNodes)=="function" and type(TaxiNodeName)=="function" then
        local count=ns.Safe(NumTaxiNodes())
        if type(count)=="number" then
            for i=1,math.min(count,512) do
                local name=ns.Safe(TaxiNodeName(i))
                if type(name)=="string" and name~="" then
                    if byName[name]~=nil then byName[name]=false else byName[name]=i end
                end
            end
        end
    end
    local function slotFor(raw)
        local slot=ns.Safe(raw.slotIndex)
        if type(slot)=="number" and slot>0 then return slot end
        return byName[ns.Safe(raw.name)]
    end
    local conflict,added=false,false
    for _,raw in ipairs(rows) do
        local id,slot=ns.Safe(raw.nodeID),slotFor(raw)
        if type(slot)=="number" and slot>0 and type(id)=="number" and id>0 then
            if ids[slot]==nil or ids[slot]==id then
                if ids[slot]==nil then added=true end
                ids[slot]=id
            elseif ids[slot]~=false then
                conflict=true
                ids[slot]=false
                local stale=slots[slot]
                if stale then
                    local prior=(ns.char.offeredFlights or {})[tostring(build)..":"..tostring(ns.State.faction)]
                    if prior and prior[origin] then prior[origin][stale.b]=nil end
                    destinations[stale.b]={a=origin,b=stale.b}
                    slots[slot]=nil
                end
            end
        end
    end
    local offered
    if build and ns.State.faction then
        ns.char.offeredFlights=ns.char.offeredFlights or {}
        local offers=ns.char.offeredFlights
        local group=tostring(build)..":"..ns.State.faction
        offers[group]=offers[group] or {}
        offers[group][origin]=offers[group][origin] or {}
        offered=offers[group][origin]
    end
    if conflict then
        -- An ambiguous intermediate slot also invalidates previously
        -- resolved stop sequences that used that slot.
        for _,row in pairs(slots) do
            row.path=nil
            if offered then offered[row.b]=true end
        end
    end
    for _,raw in ipairs(rows) do
        local id,slot,name=ns.Safe(raw.nodeID),slotFor(raw),ns.Safe(raw.name)
        local reachable=type(id)=="number" and id>0 and id~=origin and T.TaxiState(raw,states)==states.Reachable
        if reachable and not destinations[id] then
            destinations[id]={a=origin,b=id}
            if offered then offered[id]=true end
        end
        if reachable and type(slot)=="number" and slot>0 and ids[slot]==id then
            local previous=slots[slot]
            local ok,route
            if previous and previous.a==origin and previous.b==id and previous.path then
                ok,route=true,previous.path
            else
                ok,route=pcall(path,slot,ids,origin)
            end
            if not ok or not route or route[1]~=origin or route[#route]~=id then route=nil end
            slots[slot]={a=origin,b=id,path=route,slot=slot}
            destinations[id]=slots[slot]
            if offered then offered[id]=route or true end
            if type(name)=="string" and name~="" then
                if names[name]~=nil and names[name]~=slot then names[name]=false
                elseif names[name]==nil then names[name]=slot end
            end
        end
    end
    -- A later pin batch can supply a missing intermediate node without
    -- repeating the destination. Retry unresolved routes for this opening.
    if added then
        for slot,row in pairs(slots) do
            if not row.path and ids[slot]==row.b and row.a==origin then
                local ok,route=pcall(path,slot,ids,origin)
                if ok and route and route[#route]==row.b then
                    row.path=route
                    if offered then offered[row.b]=route end
                end
            end
        end
    end
end
function T.NeedsFlightRefresh()
    if not opened then return false end
    if not next(slots) then return true end
    for _,row in pairs(destinations) do if not row.slot then return true end end
    for _,row in pairs(slots) do if not row.path then return true end end
    return false
end
-- Never key a ride with missing stops as if the character flew directly.
local function rideKey(path,a,b)
    if path then return key(path) end
    local endpoints=key({a,b})
    if endpoints then return "unknown:"..endpoints end
end
local function personalEndpoint(a,b)
    local id=rideKey(nil,a,b)
    return id and ns.Forever.Ride(id,(ns.db.timedFlights or {})[id])
end
-- Preserve older, unversioned taxiPaths in SavedVariables. They cannot
-- identify a live itinerary on a different build.
function T.OfferedPath(a,b)
    local group=tostring(build)..":"..tostring(ns.State.faction)
    local offers=(ns.char.offeredFlights or {})[group]
    local path=offers and offers[a] and offers[a][b]
    if type(path)~="table" or #path<2 or #path>65 or path[1]~=a or path[#path]~=b then return end
    local seen={}
    for i=1,#path do
        local node=path[i]
        if type(node)~="number" or node<1 or node>2147483647 or node%1~=0 or seen[node] then return end
        seen[node]=true
    end
    return path
end
function T.FlightRecord(a,b)
    local path=T.OfferedPath(a,b)
    return sample(path) or (not (path and ns.Forever.Flight(ns.State.faction,table.concat(path,">"))) and personalEndpoint(a,b) or nil)
end
local endpoint=ns.Forever.Endpoint
function T.FlightSource(faction,a,b)
    return ns.Data.flightSources[tostring(faction)..":"..a..">"..b] or "InFlight"
end
function T.ReportedFlight(faction,a,b)
    local seconds=endpoint(faction,a,b)
    if type(seconds)=="table" then return duration(seconds[1]).."-"..duration(seconds[2]) end
    return seconds and duration(seconds)
end
function T.RouteSource(faction,sequence)
    return ns.Data.routeSources[faction..":"..sequence] or "DBM"
end
function T.RouteConfidence(faction,sequence)
    if not ns.Forever.Flight(faction,sequence) then return "untimed" end
    local stamp=tonumber(ns.Data.routeBuilds[faction..":"..sequence])
    if not stamp then return "estimate" end
    if stamp~=tonumber(build) or not ns.API.Client().supported then return "earlier build" end
    return "measured"
end
function T.RouteClock(faction,sequence)
    local seconds=ns.Forever.Flight(faction,sequence)
    return seconds and duration(seconds)
end
function T.RouteReport(faction,sequence)
    local time=T.RouteClock(faction,sequence)
    return time and (time.." - "..T.RouteConfidence(faction,sequence))
end
-- Include completed account rides even when the current character has
-- never visited that departure point. Do not merge different stop lists.
local accountByFaction={}
function T.AccountFlights(side)
    local rows={}
    if not build or not side or not ns.API.Client().supported then return rows end
    if accountByFaction[side] then return accountByFaction[side] end
    for id,r in pairs(ns.db.timedFlights or {}) do if ns.Forever.Ride(id,r) then
        local version,faction,_,unknown,nodes=ns.Forever.RideIdentity(id)
        if version==tostring(build) and faction==side then
            rows[#rows+1]={nodes=nodes,unknown=unknown,count=r.count,time=duration(r.seconds)}
        end
    end end
    -- Multiple itineraries can end at the same node. Show a known stop
    -- sequence before an endpoint-only observation in compact pin lists.
    table.sort(rows,function(a,b)
        if a.unknown~=b.unknown then return not a.unknown end
        if a.count~=b.count then return a.count>b.count end
        return table.concat(a.nodes,">")<table.concat(b.nodes,">")
    end)
    accountByFaction[side]=rows
    return rows
end
local function reportedSeconds(route,countdown)
    if not route then return end
    local seq=table.concat(route,">")
    if countdown and T.RouteConfidence(ns.State.faction,seq)~="measured" then return end
    return ns.Forever.Flight(ns.State.faction,seq)
end
local function timeForPath(a,b,route)
    local record=sample(route)
    if not record then
        local exact=reportedSeconds(route)
        if exact then
            local seq=table.concat(route,">")
            local kind=T.RouteConfidence(ns.State.faction,seq)
            return duration(exact).." - "..T.RouteSource(ns.State.faction,seq)..", "..kind
        end
        local own=personalEndpoint(a,b)
        if own then
            local time=own.count>1 and (duration(own.low).."-"..duration(own.high)) or duration(own.last)
            return time.." - personal, stops unknown"
        end
        local reported=T.ReportedFlight(ns.State.faction,a,b)
        if reported then return reported.." - "..T.FlightSource(ns.State.faction,a,b)..", stops unknown" end
        return route and "Not timed" or "Stops unknown"
    end
    if record.count==1 then return duration(record.seconds).." - 1 trip" end
    return duration(record.seconds).." avg - "..record.count.." trips"
end
local priorPath
function T.FlightTime(a,b)
    local path=T.OfferedPath(a,b)
    local time=timeForPath(a,b,path)
    if not path then
        local historical=priorPath(a,b)
        if historical then return historical.." (current stops unknown)" end
    end
    return time
end
function T.FlightHistory(a,b)
    local route=T.OfferedPath(a,b)
    if not route then
        local record=personalEndpoint(a,b)
        if record then return nil,duration(record.last),record.count>1 and (duration(record.low).." - "..duration(record.high)) or nil end
        return
    end
    local record=sample(route) or not reportedSeconds(route) and personalEndpoint(a,b)
    local names={}
    for _,id in ipairs(route) do
        local node=(ns.char.travelNodes or {})[id]
        names[#names+1]=node and node.name or "#"..id
    end
    local range=record and record.count>1 and (duration(record.low).." - "..duration(record.high)) or nil
    return table.concat(names," -> "),record and duration(record.last),range
end
local function arrived(id)
    local landing=ns.Forever.Landing(id,ns.State.faction)
    if landing and type(UnitPosition)=="function" then
        local ok,n,w,_,c=pcall(UnitPosition,"player")
        n,w,c=ns.Safe(n),ns.Safe(w),ns.Safe(c)
        if ok and type(n)=="number" and type(w)=="number" and type(c)=="number" and (n~=0 or w~=0) then
            if c~=landing[1] then return false end
            return (n-landing[2])^2+(w-landing[3])^2<=65^2 and "world"
        end
    end
    -- A licensed atlas may have positions from another Forever build.
    -- Ask this client for the destination on the landing map, then on its
    -- parents. Never use an unstamped saved pin as arrival evidence.
    local map,x,y=ns.API.Position()
    if not map or not x or not y or not ns.API.Call then return end
    local w,h=ns.WalkingNavigation.Scale(map)
    if not w or not h or w<=0 or h<=0 then return end
    local viewed,seen=map,{}
    for depth=1,8 do
        if type(viewed)~="number" or viewed<=0 or seen[viewed] then return end
        seen[viewed]=true
        local rows=ns.API.Call("C_TaxiMap","GetTaxiNodesForMap",viewed)
        local point
        for _,raw in ipairs(type(rows)=="table" and rows or {}) do
            if ns.Safe(raw.nodeID)==id then
                local pos=ns.Safe(raw.position)
                if pos and pos.GetXY then
                    local ok,u,v=pcall(pos.GetXY,pos)
                    u,v=ns.Safe(u),ns.Safe(v)
                    if ok and type(u)=="number" and type(v)=="number" and u>=0 and u<=1 and v>=0 and v<=1 then
                        local p={map=viewed,x=u,y=v}
                        if viewed~=map then p=T.Project(p,map) end
                        if p then
                            if point and (p.x~=point.x or p.y~=point.y) then return false end
                            point=p
                        end
                    end
                end
            end
        end
        if point then return ((point.x-x)*w)^2+((point.y-y)*h)^2<=65^2 and "map" end
        local info=ns.API.Call("C_Map","GetMapInfo",viewed)
        viewed=type(info)=="table" and ns.Safe(info.parentMapID) or nil
    end
end
function T.FlightDiagnostic()
    return ride and (ride.key.." / "..(ride.start and "in flight" or "waiting for takeoff")) or T.lastFlightResult or "No recent flight"
end
local function cancel(reason)
    if ride then T.lastFlightResult=ride.key.." / "..(type(reason)=="string" and reason or "interrupted") end
    ride=nil
    if T.flightLabel then T.flightLabel:Hide() end
end
local function tick()
    if not ride then return end
    if ride.side~=ns.State.faction or not ns.API.Client().supported or tonumber(ns.API.Client().build)~=tonumber(build) then
        cancel("faction or build changed");return
    end
    local now=GetTime()
    local ok,value=pcall(UnitOnTaxi,"player")
    if not ok or type(issecretvalue)=="function" and issecretvalue(value) or type(value)~="boolean" then cancel("taxi state unavailable");return end
    local flying=ns.Safe(value,false)
    if now-ride.click>3600 or now-(ride.tick or ride.click)>10 then cancel("timer interrupted");return end
    ride.tick=now
    if flying then
        if ride.landed then cancel("taxi resumed after dismount");return end
        ride.start=ride.start or now
        local elapsed=now-ride.start
        local left=ride.expected and ride.expected-elapsed
        local text=left and left>0 and (duration(left)..(ride.personal and " left (past rides)" or " left ("..ride.routeSource..")")) or duration(elapsed).." elapsed"
        if ride.report then
            local low,high=ride.report,ride.report
            if type(low)=="table" then low,high=low[1],high[2] end
            local range=duration(low)..(low~=high and "-"..duration(high) or "")
            text=duration(elapsed).." elapsed - "..range.." reported (stops unknown)"
        end
        T.flightLabel:SetText(ride.name.."  -  "..text)
        T.flightLabel:Show()
    elseif ride.start then
        ride.landed=ride.landed or now
        if now-ride.landed<.25 then ns.After("flightTimer",tick,.1);return end
        -- The map can still report the previous position after dismount.
        -- Keep the first landing timestamp and require destination evidence.
        local evidence=arrived(ride.b)
        if not evidence then
            if now-ride.landed<5 then ns.After("flightTimer",tick,.2) else cancel("destination not confirmed") end
            return
        end
        local r=ride
        cancel()
        local elapsed=r.landed-r.start
        if elapsed<5 or elapsed>3600 or not ns.Forever.RideIdentity(r.key) or r.key~=rideKey(r.path,r.a,r.b) then return end
        ns.db.timedFlights=ns.db.timedFlights or {}
        local saved=ns.db.timedFlights[r.key]
        local prior=ns.Forever.Ride(r.key,saved)
        if saved~=nil and not prior then
            ns.db.flightArchive=ns.db.flightArchive or {}
            table.insert(ns.db.flightArchive,{key=r.key,sample=saved})
        end
        local count=prior and prior.count or 0
        local stamp=type(GetServerTime)=="function" and ns.Safe(GetServerTime())
        if type(stamp)=="number" then stamp=math.floor(stamp-(now-r.landed)+.5) else stamp=nil end
        -- Retain individual measurements for review alongside the all-time
        -- summary. No character names or account identifiers in the export.
        local log=ns.db.flightLog or {}
        ns.db.flightLog=log
        log[#log+1]={key=r.key,seconds=elapsed,landed=stamp,evidence=evidence}
        if #log>512 then table.remove(log,1) end
        ns.db.timedFlights[r.key]={count=count+1,last=elapsed,build=build,side=ns.State.faction,
            origin=r.a,destination=r.b,sequence=r.path and table.concat(r.path,">"),
            recordedAt=stamp,
            low=math.min(prior and prior.low or elapsed,elapsed),
            high=math.max(prior and prior.high or elapsed,elapsed),
            seconds=((prior and prior.seconds or 0)*count+elapsed)/(count+1)}
        T.lastFlightResult=r.key.." / "..duration(elapsed).." / "..evidence
        accountByFaction[ns.State.faction]=nil
        T.optionCache=nil
        ns.Message(r.name.." - "..duration(elapsed).." recorded")
        ns.Emit("STATE_CHANGED","journey")
        return
    elseif now-ride.click>10 then cancel("no takeoff");return end
    ns.After("flightTimer",tick,.1)
end
ns.On("PLAYER_LEAVING_WORLD",cancel)
ns.On("LOADING_SCREEN_ENABLED",cancel)
local closedAt
ns.On("TAXIMAP_OPENED",function()
    slots={};names={};destinations={};slotIDs={};nextRecovery=0
    activeOrigin=nil;opened=true;openedSide=ns.State.faction;ambiguousSelection=false
end)
ns.On("TAXIMAP_CLOSED",function() opened=false;closedAt=GetTime() end)
local function nodeName(id)
    local node=(ns.char.travelNodes or {})[id]
    return ns.UI.DisplayText(node and node.name or ns.Data.flightNames[id] or ("#"..id))
end
local function stopsText(path)
    local via={}
    for i=2,#path-1 do via[#via+1]=nodeName(path[i]) end
    return #via>0 and ("Via "..table.concat(via,", ")) or "Direct"
end
-- Index once so map pins only walk departures from the selected node.
local departures={}
for side,routes in pairs(ns.Data.flightRoutes) do
    local origins={}
    departures[side]=origins
    for seq,seconds in pairs(routes) do
        local path={}
        for id in seq:gmatch("%d+") do path[#path+1]=tonumber(id) end
        local origin=path[1]
        origins[origin]=origins[origin] or {}
        table.insert(origins[origin],{path=path,seq=seq,seconds=seconds})
    end
    for _,rows in pairs(origins) do
        table.sort(rows,function(a,b)
            local x=T.RouteConfidence(side,a.seq)=="measured"
            local y=T.RouteConfidence(side,b.seq)=="measured"
            if x~=y then return x end
            if #a.path~=#b.path then return #a.path<#b.path end
            return a.seq<b.seq
        end)
    end
end
-- A previously observed sequence is still useful when the taxi UI hides
-- stops. Keep its itinerary visible and never apply it to a different path.
local function pastTrips(a,b)
    local list,seen={},{}
    local function add(path,time,personal)
        local sequence=table.concat(path,">")
        if seen[sequence] then return end
        seen[sequence]=true
        list[#list+1]={path=path,time=time,personal=personal,sequence=sequence,
            measured=T.RouteConfidence(ns.State.faction,sequence)=="measured"}
    end
    for _,trip in ipairs(T.AccountFlights(ns.State.faction)) do
        local path=trip.nodes
        if not trip.unknown and path[1]==a and path[#path]==b then
            add(path,trip.time.." - past ride",true)
        end
    end
    for _,row in ipairs((departures[ns.State.faction] or {})[a] or {}) do
        if row.path[#row.path]==b then
            add(row.path,T.RouteReport(ns.State.faction,row.seq).." - "..T.RouteSource(ns.State.faction,row.seq),false)
        end
    end
    table.sort(list,function(x,y)
        if x.personal~=y.personal then return x.personal end
        if x.measured~=y.measured then return x.measured end
        if #x.path~=#y.path then return #x.path<#y.path end
        return x.sequence<y.sequence
    end)
    return list
end
priorPath=function(a,b)
    local first=pastTrips(a,b)[1]
    if first then return first.time,first.path end
end
-- A completed trip to an intermediate stop includes its own landing.
-- It is useful for comparison only. Never sum it into a route duration.
local function shorterRide(tip,path)
    if not path or #path<3 then return end
    local prefix={}
    for i=1,#path-1 do prefix[i]=path[i] end
    for i=#path-1,2,-1 do
        local own=sample(prefix)
        local seconds=own and own.seconds or reportedSeconds(prefix,true)
        local time=seconds and duration(seconds) or T.ReportedFlight(ns.State.faction,path[1],path[i])
        if time then
            tip:AddLine("Separate flight to "..nodeName(path[i]).." only - "..time,.76,.86,1,true)
            return
        end
        prefix[i]=nil
    end
end
local function addTime(tip,a,b,path)
    local text=timeForPath(a,b,path)
    if path and not sample(path) and not reportedSeconds(path) and text:find("stops unknown",1,true) then
        tip:AddLine("Current stops untimed - endpoint report only",1,.82,.4,true)
    end
    -- A generic endpoint range can coexist with a timed itinerary.
    -- If the taxi UI hides stops, show the actual recorded itinerary.
    if not path or text=="Not timed" or text=="Stops unknown" then
        local trips=pastTrips(a,b)
        if #trips>0 then
            if path then
                tip:AddLine("Current route untimed - "..stopsText(path),1,.82,.4,true)
            else
                tip:AddLine("Recorded trips - current stops unknown",1,.82,.4,true)
            end
            for _,trip in ipairs(trips) do
                tip:AddLine((path and "Other route " or "")..trip.time.." - "..stopsText(trip.path),.76,.86,1,true)
            end
            return
        end
    end
    if text=="Stops unknown" or text=="Not timed" then
        tip:AddLine("Untimed - fly to this stop to record the trip",.86,.8,.68,true)
        shorterRide(tip,path)
    else
        tip:AddLine("Flight - "..text,1,.82,.4,true)
    end
    if path and #path>2 then tip:AddLine(stopsText(path),.76,.86,1,true) end
end
-- Pin data can arrive after OnEnter. Keep our timing in one wrapped line
-- and only replace it while we still own that exact text on this tooltip.
local function taxiLine(tip,r,historical)
    local signature=r.a..":"..r.b..":"..(historical and "history" or r.path and table.concat(r.path,">") or "pending")
    if tip.tkFlight==signature then return end
    local lines={}
    local function append(_,text,red,green,blue)
        lines[#lines+1]=string.format("|cff%02x%02x%02x%s|r",math.floor(red*255),math.floor(green*255),math.floor(blue*255),text)
    end
    if historical then lines[1]="Past flights from "..nodeName(r.a) end
    addTime({AddLine=append},r.a,r.b,r.path)
    local text=table.concat(lines,"\n")
    if tip.tkFlight then
        local line=tip.tkTimeLine
        if not line or ns.Safe(line:GetText())~=tip.tkTimeText then return end
        line:SetText(text)
    else
        tip:AddLine(text,1,.82,.4,true)
        if tip==GameTooltip then tip.tkTimeLine=_G["GameTooltipTextLeft"..tip:NumLines()] end
    end
    tip.tkFlight,tip.tkTimeText=signature,text
    return true
end
local function showRide(tip,r)
    if not r or not opened or not ns.char then return end
    return taxiLine(tip,r,false)
end
-- A visible node may lack a reachable slot. Its historical duration can
-- still be displayed, but it must never become a selectable or timed ride.
local function showDestination(tip,id)
    if not opened or not ns.char or not activeOrigin or id==activeOrigin then return end
    if destinations[id] then return showRide(tip,destinations[id]) end
    return taxiLine(tip,{a=activeOrigin,b=id},true)
end
-- Map comparisons are session-only. They never supply the actual taxi
-- origin, prove availability, or change the key used to time a ride.
local compareFrom
function T.CompareFlight(id)
    if type(id)~="number" or id<=0 or opened then return end
    if compareFrom==id then compareFrom=nil;ns.Message("Flight comparison cleared.")
    else compareFrom=id;ns.Message("Comparing flights from "..nodeName(id)..".") end
end
local function nearbyDeparture()
    local map,x,y=ns.API.Position()
    if not map or not x or not y or ride then return end
    local w,h=ns.WalkingNavigation.Scale(map)
    if not w or not h or w<=0 or h<=0 then return end
    local found
    for id,node in pairs(ns.char.travelNodes or {}) do
        local p=node.known and T.NodePoint(node,map)
        if p and ((p.x-x)*w)^2+((p.y-y)*h)^2<=30^2 then
            if found then return end
            found=id
        end
    end
    return found
end
function T.FlightHover(tip,id,canChoose)
    if type(id)~="number" or not ns.char or not ns.API.Client().supported then return end
    if opened and id~=activeOrigin then return showDestination(tip,id) end
    if not opened then
        local origin=compareFrom or nearbyDeparture()
        if origin and origin~=id then
            tip:AddLine((compareFrom and "From " or "Nearby departure - ")..nodeName(origin),1,.82,.4,true)
            local prior=T.OfferedPath(origin,id)
            if prior then tip:AddLine("Last offered itinerary",.76,.86,1,true) end
            addTime(tip,origin,id,prior)
        end
        if canChoose and ns.TooltipDetails() then
            tip:AddLine(compareFrom==id and "Shift-click to clear departure" or "Shift-click to compare from here",.75,.87,1,true)
        end
        if origin and origin~=id and (compareFrom or not ns.TooltipDetails()) then return true end
    end
    -- With no selected destination show departures from the hovered node.
    local side=ns.State.faction
    local rows,seen={},{}
    local function add(to,time,detail)
        if not time or seen[to] then return end
        seen[to]=true
        local text=time
        if ns.TooltipDetails() then text=text.." - "..detail
        elseif detail:find("resumed",1,true) then text=text.." (resumed)"
        elseif detail:find("stops unknown",1,true) then text=text.." (stops unknown)" end
        rows[#rows+1]={name=nodeName(to),text=ns.UI.DisplayText(text)}
    end
    for _,trip in ipairs(T.AccountFlights(side)) do
        local path=trip.nodes
        if path[1]==id then add(path[#path],trip.time,trip.unknown and "stops unknown" or stopsText(path)) end
    end
    for _,row in ipairs((departures[side] or {})[id] or {}) do
        local path=row.path
        add(path[#path],T.RouteReport(side,row.seq),stopsText(path))
    end
    for dest in pairs((ns.Data.foreverTimes[side] or {})[id] or {}) do
        local source=T.FlightSource(side,id,dest)
        add(dest,T.ReportedFlight(side,id,dest),source:find("resumed",1,true) and "resumed, stops unknown" or source.." / stops unknown")
    end
    if #rows==0 then tip:AddLine("No recorded departures here",.86,.8,.68,true);return end
    table.sort(rows,function(a,b) return a.name<b.name end)
    tip:AddLine("Recorded departures",1,.82,.4,true)
    local limit=IsShiftKeyDown and IsShiftKeyDown() and 15 or 3
    for i=1,math.min(limit,#rows) do
        tip:AddDoubleLine(rows[i].name:match("^[^,]+"),rows[i].text,.9,.86,.74,.65,.9,1)
    end
    if #rows>limit then
        local more=limit==3 and "Shift for more routes"
            or ("Open Flight times in Journey for %d more."):format(#rows-limit)
        tip:AddLine(more,.8,.8,.8,true)
    end
end
local flightPins=setmetatable({},{__mode="k"})
function T.ClearFlightPins()
    for button in pairs(flightPins) do flightPins[button]=false end
end
function T.BindFlightPin(button,id)
    if not button or not button.HookScript then return end
    if flightPins[button]==nil then
        button:HookScript("OnEnter",function(self)
            local node=flightPins[self]
            if not node or not GameTooltip or not GameTooltip:IsOwned(self) then return end
            -- Native map pins are recycled between zones before the next
            -- layer refresh. Prefer the current identity when available.
            local data=ns.Safe(self.taxiNodeData)
            local live=ns.Safe(self.nodeID) or type(data)=="table" and ns.Safe(data.nodeID)
            if type(live)=="number" and live>0 then node=live end
            T.FlightHover(GameTooltip,node)
            GameTooltip:Show()
        end)
    end
    flightPins[button]=id
end
local function recoverOnHover()
    if not opened or not T.CaptureFlights or GetTime()<nextRecovery then return end
    nextRecovery=GetTime()+1
    T.CaptureFlights()
end
local function append(slot)
    if not opened or not GameTooltip or not ns.API.Client().supported then return end
    if type(slot)=="number" and (not slots[slot] or not slots[slot].path) then recoverOnHover() end
    if showRide(GameTooltip,slots[slot]) then GameTooltip:Show() end
end
-- FlightMapFrame recycles its pins. Resolve the live node on every hover,
-- independently of the pin's frame ID or any previous tooltip title.
local function hoverPin(pin)
    if not opened or not GameTooltip or not GameTooltip:IsOwned(pin) or not ns.API.Client().supported then return end
    local data=ns.Safe(pin.taxiNodeData)
    local id=type(data)=="table" and ns.Safe(data.nodeID)
    if type(id)~="number" or id<=0 or id==activeOrigin then return end
    if not destinations[id] or not destinations[id].path then recoverOnHover() end
    local r=destinations[id]
    local states=Enum and Enum.FlightPathState
    if (not r or not r.slot or not r.path) and activeOrigin and states and T.TaxiState(data,states)==states.Reachable then
        local slot=ns.Safe(data.slotIndex)
        if ns.char and type(slot)=="number" and slot>0 and (slotIDs[slot]==nil or slotIDs[slot]==id) then
            T.FlightSlots(activeOrigin,{data},states)
            r=destinations[id]
        end
        r=r or {a=activeOrigin,b=id}
    end
    if showRide(GameTooltip,r) or showDestination(GameTooltip,id) then GameTooltip:Show() end
end
local function hoverButton(button)
    if not opened or not button or not GameTooltip or not GameTooltip:IsOwned(button) then return end
    local slot=button.GetID and ns.Safe(button:GetID())
    local direct=ns.Safe(button.slotIndex)
    if direct and slots[direct] then slot=direct end
    local id=ns.Safe(button.nodeID)
    if type(id)=="number" and id>0 then
        if not destinations[id] or not destinations[id].path then recoverOnHover() end
        if showDestination(GameTooltip,id) then GameTooltip:Show() end
        return
    end
    append(slot)
end
local hooked,attached={},false
-- A character can open a flight master before exploring its destination
-- zones. Index full names only from this faction's recorded Forever trips.
-- Neutral stops may share a label with another faction's distinct node.
local recordedNames={}
local function knownNames(side)
    if not side then return {} end
    if recordedNames[side] then return recordedNames[side] end
    local index={}
    local function note(id)
        local name=ns.Data.flightNames[id]
        if not name or name=="" then return end
        if index[name]==nil then index[name]=id
        elseif index[name]~=id then index[name]=false end
    end
    for id,p in pairs(ns.Data.flightLandings or {}) do
        if type(p)=="table" and ns.Forever.Landing(id,side) then note(id) end
    end
    for origin,rows in pairs(ns.Data.foreverTimes[side] or {}) do
        note(origin)
        for dest in pairs(rows) do note(dest) end
    end
    for _,rows in pairs(departures[side] or {}) do
        for _,row in ipairs(rows) do
            for _,id in ipairs(row.path) do note(id) end
        end
    end
    recordedNames[side]=index
    return index
end
-- Some taxi frames publish button names before the map node list is
-- ready. Prefer the live slot, then character data, then a unique full
-- name from a recorded trip. Never manufacture a reachable slot.
local function recoverSlots()
    if not opened or not ns.char or not ns.API.Client().supported or type(NumTaxiNodes)~="function"
        or type(TaxiNodeName)~="function" or type(TaxiNodeGetType)~="function" then return end
    local count=ns.Safe(NumTaxiNodes())
    if type(count)~="number" or count<2 or count>512 then return end
    local nodes={}
    for id,node in pairs(ns.char.travelNodes or {}) do
        if type(node.name)=="string" and node.name~="" then
            if nodes[node.name]~=nil then nodes[node.name]=false else nodes[node.name]=id end
        end
    end
    local states=Enum and Enum.FlightPathState
    if not states then return end
    local fallback=knownNames(ns.State.faction)
    local origin,rows=nil,{}
    for i=1,count do
        local name=ns.Safe(TaxiNodeName(i))
        local id=nodes[name]
        if id==nil then id=fallback[name] end
        if slotIDs[i]~=nil then id=slotIDs[i] end
        local kind=ns.Safe(TaxiNodeGetType(i))
        if id and (kind=="CURRENT" or kind=="REACHABLE") then
            if kind=="CURRENT" then
                if origin then return end
                origin=id
            end
            rows[#rows+1]={slotIndex=i,name=name,nodeID=id,state=kind=="CURRENT" and states.Current or states.Reachable}
        end
    end
    if origin or activeOrigin then T.FlightSlots(origin or activeOrigin,rows,states) end
end
local function attachButtons()
    local frame=FlightMapFrame
    if opened and frame and type(frame.EnumeratePinsByTemplate)=="function" then
        local states=Enum and Enum.FlightPathState
        local rows,origin,ambiguous={}
        for pin in frame:EnumeratePinsByTemplate("FlightMap_FlightPointPinTemplate") do
            local data=ns.Safe(pin.taxiNodeData)
            if states and type(data)=="table" then
                local id=ns.Safe(data.nodeID)
                if type(id)=="number" and id>0 then
                    rows[#rows+1]=data
                    if T.TaxiState(data,states)==states.Current then
                        if origin and origin~=id then ambiguous=true end
                        origin=id
                    end
                end
            end
            if pin.HookScript and not hooked[pin] then
                hooked[pin]=hoverPin
                pin:HookScript("OnEnter",hoverPin)
            end
        end
        if origin and not ambiguous and ns.char then T.FlightSlots(origin,rows,states) end
    end
    recoverSlots()
    if not attached and type(TaxiNodeOnButtonEnter)=="function" and type(hooksecurefunc)=="function" then
        hooksecurefunc("TaxiNodeOnButtonEnter",hoverButton)
        attached=true
    end
    for slot in pairs(slots) do
        local button=_G["TaxiButton"..slot]
        if button and button.HookScript and not hooked[button] then
            hooked[button]=hoverButton
            button:HookScript("OnEnter",hoverButton)
        end
    end
end
local function refreshPins()
    if not opened then return end
    attachButtons()
    -- The pointer may already be over a pin when its data arrives.
    local owner=GameTooltip and GameTooltip:IsShown() and GameTooltip:GetOwner()
    if owner and hooked[owner] then hooked[owner](owner)
    elseif owner and GameTooltipTextLeft1 then
        local title=ns.Safe(GameTooltipTextLeft1:GetText())
        if type(title)=="string" then append(names[title:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")]) end
    end
end
ns.On("TAXIMAP_OPENED",function()
    ns.After("flightPinsReady",refreshPins,1)
    ns.After("flightHover",refreshPins,.05)
    ns.After("flightHoverRetry",refreshPins,.4)
end)
ns.On("PLAYER_LOGIN",function()
    if type(hooksecurefunc)~="function" then return end
    if GameTooltip and GameTooltip.HookScript then
        GameTooltip:HookScript("OnTooltipCleared",function(self)
            self.tkFlight,self.tkTimeLine,self.tkTimeText=nil,nil,nil
        end)
        GameTooltip:HookScript("OnShow",function()
            if opened and GameTooltipTextLeft1 then
                local owner=GameTooltip:GetOwner()
                if owner and owner.taxiNodeData then hoverPin(owner)
                elseif owner and hooked[owner] then hooked[owner](owner) end
                if GameTooltip.tkFlight then return end
                local title=ns.Safe(GameTooltipTextLeft1:GetText())
                if type(title)=="string" then
                    title=title:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
                    append(names[title])
                end
            end
        end)
    end
    attachButtons()
    if type(TakeTaxiNode)~="function" or type(UnitOnTaxi)~="function" then return end
    T.flightLabel=UIParent:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    T.flightLabel:SetPoint("TOP",0,-92);T.flightLabel:Hide()
    if type(TaxiRequestEarlyLanding)=="function" then hooksecurefunc("TaxiRequestEarlyLanding",function() cancel("early landing requested") end) end
    hooksecurefunc("TakeTaxiNode",function(slot)
        local r=slots[ns.Safe(slot)]
        if ambiguousSelection or not ns.char or (not opened and (not closedAt or GetTime()-closedAt>.3)) then return end
        if ride then
            if r and ride.key==rideKey(r.path,r.a,r.b) then return end
            ambiguousSelection=true
            cancel("conflicting taxi selections")
            return
        end
        if not r then return end
        if ns.State.faction~=openedSide or not ns.API.Client().supported then return end
        local identity=rideKey(r.path,r.a,r.b)
        if not ns.Forever.RideIdentity(identity) then return end
        local previous=sample(r.path)
        ride={a=r.a,b=r.b,path=r.path,key=identity,side=openedSide,name=nodeName(r.b),click=GetTime(),expected=previous and previous.seconds or reportedSeconds(r.path,true),personal=previous~=nil}
        if ride.expected and not previous then ride.routeSource=T.RouteSource(ns.State.faction,table.concat(r.path,">")) end
        if not ride.expected then
            local prior=personalEndpoint(r.a,r.b)
            ride.report=prior and {prior.low,prior.high} or endpoint(ns.State.faction,r.a,r.b)
            ride.source=prior and "past rides" or T.FlightSource(ns.State.faction,r.a,r.b)
            -- Reject legacy interrupted trip records even if an older atlas is present.
            if ride.source:find("resumed",1,true) then ride.report=nil end
        end
        ns.After("flightTimer",tick,.1)
    end)
end)
