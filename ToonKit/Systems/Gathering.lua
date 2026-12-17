local addonName, ns = ...
-- Polestar Forever gathering locations are ordered suggestions. Arriving
-- advances only this cursor, never skill, quest completion or Journey.
local G={}
ns.Gathering=G

function G.Allowed(area)
    if not area.only then return true end
    local faction=ns.GearRequirements.Faction()
    local race=ns.State.raceToken or ns.State.race
    if race=="Scourge" then race="Undead" end
    local hasFaction,hasRace,factionMatches,raceMatches
    for _,restriction in ipairs(area.only) do
        if restriction=="Alliance" or restriction=="Horde" then
            hasFaction=true
            factionMatches=factionMatches or restriction==faction
        else
            hasRace=true
            raceMatches=raceMatches or restriction==race
        end
    end
    return (not hasFaction or factionMatches) and (not hasRace or raceMatches)
end

-- A few Hillsbrad herb lists begin outside the mapped zone. Retain
-- only the contiguous in-bounds tail. Never bridge an interior gap.
local function mappedStart(raw,map)
    local first
    for pos,x,y in raw:gmatch("()(%-?%d+%.?%d*)%s*,%s*(%-?%d+%.?%d*)") do
        if not first then first=pos end
        if ns.Forever.Point(map,tonumber(x)/100,tonumber(y)/100) then
            return pos,x,y,pos~=first
        end
    end
end

-- Explicit thresholds in the pinned Polestar Forever mining.guide.
-- Band limits are progression targets, not minimum resource requirements.
local oreSkills={["Tin Vein"]=65,["Iron Deposit"]=125,["Mithril Deposit"]=175,
    ["Truesilver Deposit"]=230,["Small Thorium Vein"]=245,["Rich Thorium Vein"]=275}
local function resources(area,profession,rank)
    local list,unknown,available={},false,0
    for node in (area.nodes or ""):gmatch("[^,]+") do
        node=node:match("^%s*(.-)%s*$")
        local minimum=profession==186 and oreSkills[node]
        if not minimum then unknown=true
        elseif rank and rank>=minimum then available=available+1 end
        list[#list+1]=node..(minimum and (" ("..minimum..")") or "")
    end
    return table.concat(list,", "),rank and #list>0 and not unknown and available==0,available
end
local function distance(a,b,w,h)
    return math.sqrt(((a.x-b.x)*w)^2+((a.y-b.y)*h)^2)
end
local function bestPoint(costs,first,last)
    local best,index,complete=nil,nil,true
    for i=first,last do
        local cost=costs[i]
        if type(cost)=="number" and cost>=0 and cost<math.huge then
            if not best or cost<best then best,index=cost,i-first+1 end
        elseif cost~=false then complete=false end
    end
    return best,index,complete
end

-- Limit the automatic terrain query to nearby whole circuits. Never use
-- partial results or a missing query as proof that a spot is unreachable.
local survey,pending
local nearestSequence=0
local function checkNearby(step,here,rows,w,h)
    local walk=ns.WalkingNavigation
    if not walk.GatherCosts or #rows==0 then return end
    local key=table.concat({tostring(step),here.map,math.floor(here.x*w/40),math.floor(here.y*h/40),
        ns.State.faction or "",ns.State.raceToken or "",ns.State.level or 0},":")
    if not survey or survey.key~=key then
        if survey and survey.cancel then survey.cancel() end
        local batch={key=key,results={}}
        survey=batch
        table.sort(rows,function(a,b)
            if a.distance~=b.distance then return a.distance<b.distance end
            return a.order<b.order
        end)
        local targets,ranges={},{}
        for _,row in ipairs(rows) do
            if #targets+#row.points>64 then break end
            local first=#targets+1
            for _,p in ipairs(row.points) do targets[#targets+1]=p end
            ranges[row.data]={first,#targets}
        end
        batch.cancel=walk.GatherCosts(here,targets,function(costs)
            if survey~=batch or not costs then return end
            for area,r in pairs(ranges) do
                local yards,i,done=bestPoint(costs,r[1],r[2])
                if done then batch.results[area]={yards=yards,index=i,blocked=not i} end
            end
            if ns.Main.tab=="Professions" then ns.Main.QueueJournalRefresh() end
        end)
        if not batch.cancel then survey=nil;return end
    end
    for _,row in ipairs(rows) do row.walk=survey.results[row.data] end
end

local function before(a,b)
    if a.finding~=b.finding then return a.finding end
    if a.active~=b.active then return a.active end
    if a.penalty~=b.penalty then return a.penalty<b.penalty end
    if a.access~=b.access then return a.access<b.access end
    if a.cost~=b.cost then return a.cost<b.cost end
    if a.usable~=b.usable then return a.usable>b.usable end
    if a.data.level~=b.data.level then return a.data.level<b.data.level end
    return a.order<b.order
end
function G.Areas(step,profession,_,current,x,y,rank)
    local zones,byZone,nearby,exits={},{},{},{}
    local here=current and x and y and {map=current,x=x,y=y}
    local w,h
    if here then w,h=ns.WalkingNavigation.Scale(current) end
    if current and ns.Travel.WalkExits then
        for _,exit in ipairs(ns.Travel.WalkExits(current)) do
            local cost=here and w and h and distance(here,exit,w,h) or math.huge
            if not exits[exit.to] or exits[exit.to].cost>cost then exits[exit.to]={point=exit,cost=cost} end
        end
    end
    for i,area in ipairs(step.areas) do
        if G.Allowed(area) then
            local zone=byZone[area.zone]
            if not zone then
                local map=ns.World.MapForZone(area.zone)
                zone={name=area.zone,map=map,areas={}}
                byZone[area.zone]=zone
                zones[#zones+1]=zone
            end
            local start,sx,sy=mappedStart(area.points,zone.map)
            local row={data=area,name=area.name,id=area.zone.."/"..area.name.."/"..area.points,order=i,
                active=G.current~=nil and G.current.area==area,finding=pending~=nil and pending.route.area==area}
            row.label=area.name..(sx and (" - "..sx..", "..sy) or "")
            row.resources,row.skillLow,row.usable=resources(area,profession,rank)
            row.penalty=not (zone.map and start) and 1000 or row.skillLow and 500 or 0
            if ns.State.level then row.penalty=row.penalty+math.max(0,area.level-ns.State.level) end
            if rank and area.skill and area.skill>rank then row.penalty=row.penalty+1 end
            if here and start and zone.map==current and w and h then
                row.points={}
                for px,py in area.points:sub(start):gmatch("(%-?%d+%.?%d*)%s*,%s*(%-?%d+%.?%d*)") do
                    local p={map=current,x=tonumber(px)/100,y=tonumber(py)/100}
                    if not ns.Forever.Point(current,p.x,p.y) then row.penalty=1000;break end
                    row.points[#row.points+1]=p
                    local d=distance(here,p,w,h)
                    if not row.distance or d<row.distance then row.distance=d end
                end
                if row.distance and row.penalty<1000 then nearby[#nearby+1]=row end
            end
            zone.areas[#zone.areas+1]=row
        end
    end
    if here then checkNearby(step,here,nearby,w,h) end
    for _,zone in ipairs(zones) do
        local localMap=current and zone.map==current
        local exit=exits[zone.map]
        local travelCost=exit and exit.cost or math.huge
        if current and zone.map and not localMap and ns.Travel.Transport then
            local _,sx,sy=mappedStart(zone.areas[1].data.points,zone.map)
            if sx then zone.travel=ns.Travel.Transport({map=zone.map,x=sx/100,y=sy/100},current) end
            local p=zone.travel and zone.travel.point
            if p and here and w and h and p.map==current then travelCost=distance(here,p,w,h) end
        end
        zone.exit=exit and exit.point
        for _,row in ipairs(zone.areas) do
            if row.walk and row.walk.blocked then row.penalty=row.penalty+200 end
            row.access=localMap and (row.walk and row.walk.index and 0 or 1) or (zone.travel or exit) and 2 or 3
            row.cost=row.walk and row.walk.yards or row.distance or travelCost
        end
        table.sort(zone.areas,before)
    end
    table.sort(zones,function(a,b) return before(a.areas[1],b.areas[1]) end)
    return zones
end

function G.Route(guide,area)
    local map=ns.World.MapForZone(area.zone)
    if not map or not G.Allowed(area) then return end
    local route={profession=guide.id,name=guide.name,area=area,fishing=guide.id==356,points={},bounds={1,1,0,0,fitRoute=true}}
    local points,bounds=route.points,route.bounds
    local start,_,_,partial=mappedStart(area.points,map)
    if not start then return end
    if partial then
        route.partial=true
        ns.Forever.Limit("Gathering route starts off-map - "..area.zone..", "..area.name)
    end
    for x,y in area.points:sub(start):gmatch("(%-?%d+%.?%d*)%s*,%s*(%-?%d+%.?%d*)") do
        x,y=tonumber(x)/100,tonumber(y)/100
        if not ns.Forever.Point(map,x,y) then return end
        points[#points+1]={map=map,x=x,y=y}
        bounds[1],bounds[2]=math.min(bounds[1],x),math.min(bounds[2],y)
        bounds[3],bounds[4]=math.max(bounds[3],x),math.max(bounds[4],y)
    end
    if #points==0 then return end
    route.loop=not route.fishing and #points>1 and ns.char and ns.char.gatherRepeat and ns.char.gatherRepeat[guide.id]==true
    for i,p in ipairs(points) do
        p.gatherIndex,p.gatherTotal=i,#points
        p.passage=route.name.." "..i.."/"..#points
        p.label=p.passage.." - "..area.name
        p.contactHint=route.fishing and "Fishing spot" or area.beasts and "Skin beasts level "..area.beasts
            or area.nodes or "Gather nearby"
    end
    return route
end

-- The detour has no ownership of native waypoints or SavedVariables.
-- Manual pins preempt it. Pausing restores the ordinary Journey target.
local function blocked()
    if not ns.char then return "Character unavailable." end
    if ns.char.customWaypoint or ns.Navigation.HasManualWaypoint and ns.Navigation.HasManualWaypoint() then
        return "Finish or clear your waypoint before starting a route."
    end
    if ns.DungeonModel and ns.DungeonModel.Following() then return "Stop following the dungeon route first." end
end
local function changed()
    ns.After("gatherRoute",function()
        if G.Target() then
            -- Switching numbered turns does not require a Journey search.
            ns.Navigation.UpdateTicker()
            ns.Navigation.Pulse(true)
        else
            ns.Navigation.Refresh()
        end
        ns.World.RefreshPins()
        if ns.DiscoveryPins then ns.DiscoveryPins.Refresh() end
        if ns.Main.tab=="Professions" then ns.Main.QueueJournalRefresh() end
    end,.05)
end
function G.Points()
    local route=G.current
    if route and not route.paused and ns.char and not ns.char.customWaypoint then return route.points,route.index end
end
function G.Target()
    local points,index=G.Points()
    return points and points[index]
end
function G.CancelNearest()
    local request=pending
    pending=nil
    if request and request.cancel then request.cancel() end
end
function G.Finding(area) return pending and pending.route.area==area end
function G.SetRepeat(route,enabled)
    if not ns.char or not route or route.fishing or #route.points<2 then return end
    ns.char.gatherRepeat=ns.char.gatherRepeat or {}
    ns.char.gatherRepeat[route.profession]=enabled==true
    route.loop=enabled==true
    if G.current and G.current.profession==route.profession then G.current.loop=route.loop end
    if pending and pending.route.profession==route.profession then pending.route.loop=route.loop end
end
function G.Start(route,index)
    local why=blocked()
    if why then ns.Message(why);return false end
    if not route or not route.points[index or 1] or not G.Allowed(route.area) then return false end
    G.CancelNearest()
    route.index,route.paused=index or 1,false
    G.current=route
    changed()
    return true
end
function G.Nearest(route)
    local why=blocked()
    if why then ns.Message(why);return false end
    local map,x,y=ns.API.Position()
    if not route or not x or not y or map~=route.points[1].map then
        ns.Message("Enter the gathering zone first.");return false
    end
    G.CancelNearest()
    local walking=ns.WalkingNavigation
    local request={route=route}
    local start={map=map,x=x,y=y}
    pending=request
    local function ready(costs)
        if pending~=request then return end
        pending=nil
        local current,px,py=ns.API.Position()
        local w,h=walking.Scale(map)
        local _,index,done=bestPoint(costs or {},1,#route.points)
        if current~=map or not px or not py or not w or not h or distance(start,{x=px,y=py},w,h)>40 then
            ns.Message("Position changed. Try Nearest again.")
        elseif not done or not index then
            ns.Message("No verified walk to a nearest point. Choose a number or another area.")
        else G.Start(route,index) end
        if ns.Main.tab=="Professions" then ns.Main.QueueJournalRefresh() end
    end
    request.cancel=walking.GatherCosts and walking.GatherCosts(start,route.points,ready)
    if not request.cancel then ready(nil);return false end
    -- ns.After coalesces equal keys. Restarting a cancelled solve must
    -- schedule a fresh timeout even while the old callback is queued.
    nearestSequence=nearestSequence+1
    ns.After("gatherNearestTimeout"..nearestSequence,function()
        if pending~=request then return end
        G.CancelNearest()
        ns.Message("Walk check timed out. Choose a number or try Nearest again.")
        if ns.Main.tab=="Professions" then ns.Main.QueueJournalRefresh() end
    end,20)
    return true
end
function G.Focus(index)
    if G.current then return G.Start(G.current,index) end
end
function G.Pause()
    G.CancelNearest()
    if not G.current or G.current.paused then return end
    G.current.paused=true
    changed()
end
function G.Resume()
    if G.current then return G.Focus(G.current.index) end
end
function G.Stop()
    G.CancelNearest()
    if not G.current then return end
    G.current=nil
    changed()
end
-- Short, on-demand evidence for a missing map layer or a rejected batch.
-- Only the open preview and active session are inspected here.
function G.Diagnostic()
    local route=G.current or G.preview
    local id=route and route.profession or ns.Main.professionSelection
    if not id then return "Open a profession guide" end
    local name,rank,cap=ns.GearRequirements.ProfessionSkill(id)
    local prefix=(ns.GearRequirements.Faction() or "?").." "..name.." "..(rank or "?").."/"..(cap or "?")
    if route then
        if not route.points then return prefix.." - map unavailable for "..route.area.zone end
        local points=route.points
        local state=G.current and (route.paused and "paused" or "active") or "preview"
        local first,last=points[1],points[#points]
        return prefix.." - "..route.area.name..string.format(" map %d, %s %d/%d, %.1f %.1f to %.1f %.1f",
            first.map,state,route.index or 1,#points,first.x*100,first.y*100,last.x*100,last.y*100)
            ..(route.partial and " - off-map start omitted" or "")
    end
    local record=ns.Main.professionPlan
    local row=record and record.plan and record.plan.review
    if row and row.step then
        return prefix.." - recipe "..tostring(row.step.spell or "?").." - "..(row.why or "Check skill").." - "..(row.basis or "Check quantities")
    end
    return prefix
end
function G.Advance(map,walking)
    local p=G.Target()
    if not p or map~=p.map then return p end
    if type(UnitOnTaxi)=="function" and ns.Safe(UnitOnTaxi("player"),true)
        or type(IsFlying)=="function" and ns.Safe(IsFlying(),true) then return p end
    local here=walking.Position(map)
    local w,h=walking.Scale(map)
    if not here or not w or not h or w<=0 or h<=0 then return p end
    local route=G.current
    local radius=12
    -- Some consecutive turns are only a few yards apart. A broad shared
    -- radius would consume both while the player stands at the first.
    if not route.fishing then
        for j=route.index-1,route.index+1,2 do
            local q=route.points[j]
            if q then
                local gap=math.sqrt(((p.x-q.x)*w)^2+((p.y-q.y)*h)^2)
                if gap>0 then radius=math.min(radius,math.max(1.5,gap*.48)) end
            end
        end
    end
    if ((here.x-p.x)*w)^2+((here.y-p.y)*h)^2>radius^2 then return p end
    if route.fishing or route.index==#route.points and (not route.loop or #route.points==1) then
        G.Stop()
        ns.Message(route.area.name.." - "..(route.fishing and "Fishing spot reached." or "Last waypoint reached."))
        return
    end
    route.index=route.index%#route.points+1
    changed()
    return route.points[route.index]
end
ns.On("USER_WAYPOINT_UPDATED",function()
    if pending and ns.Navigation.HasManualWaypoint() then G.CancelNearest() end
    if G.Target() and ns.Navigation.HasManualWaypoint() then G.Pause() end
end)
