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

function G.Areas(step,profession,recommended,current)
    local zones,byZone,order={},{},{}
    for name in (recommended or ""):gmatch("[^,]+") do order[name:match("^%s*(.-)%s*$")]=true end
    for _,area in ipairs(step.areas) do
        if G.Allowed(area) then
            local zone=byZone[area.zone]
            if not zone then
                local map=ns.World.MapForZone(area.zone)
                zone={name=area.zone,map=map,areas={},priority=(order[area.zone] and 2 or 0)+(map and map==current and 1 or 0)}
                byZone[area.zone]=zone
                zones[#zones+1]=zone
            end
            local preferred=profession==393 and step.target==200 and area.name=="Near Nesingwary's Expedition"
                and area.zone=="Stranglethorn Vale" and ns.GearRequirements.Faction()=="Alliance"
            if preferred then zone.priority=4 end
            -- Repeated place names may have distinct start points and beasts.
            local _,x,y=mappedStart(area.points,zone.map)
            local row={data=area,name=area.name,id=area.zone.."/"..area.name.."/"..area.points,preferred=preferred}
            row.label=area.name..(x and (" - "..x..", "..y) or "")
            zone.areas[#zone.areas+1]=row
        end
    end
    for _,zone in ipairs(zones) do
        table.sort(zone.areas,function(a,b)
            if a.preferred~=b.preferred then return a.preferred==true end
            if a.data.level~=b.data.level then return a.data.level<b.data.level end
            return a.id<b.id
        end)
    end
    table.sort(zones,function(a,b)
        if (a.map~=nil)~=(b.map~=nil) then return a.map~=nil end
        if a.priority~=b.priority then return a.priority>b.priority end
        return a.name<b.name
    end)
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
function G.Start(route,index)
    local why=blocked()
    if why then ns.Message(why);return false end
    if not route or not route.points[index or 1] or not G.Allowed(route.area) then return false end
    route.index,route.paused=index or 1,false
    G.current=route
    changed()
    return true
end
function G.Focus(index)
    if G.current then return G.Start(G.current,index) end
end
function G.Pause()
    if not G.current or G.current.paused then return end
    G.current.paused=true
    changed()
end
function G.Resume()
    if G.current then return G.Focus(G.current.index) end
end
function G.Stop()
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
    if route.fishing or route.index==#route.points then
        G.Stop()
        ns.Message(route.area.name.." - "..(route.fishing and "Fishing spot reached." or "Last waypoint reached."))
        return
    end
    route.index=route.index+1
    changed()
    return route.points[route.index]
end
ns.On("USER_WAYPOINT_UPDATED",function()
    if G.Target() and ns.Navigation.HasManualWaypoint() then G.Pause() end
end)
