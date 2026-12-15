local addonName, ns = ...
local M,U,D,C=ns.Main,ns.UI,ns.Journal,ns.Connected
local V={maps={},preloaded={}};ns.DungeonView=V
local function section(text)
    M.y=M.y-10;M.Line(text,"GameFontNormal")
end
local footer=C.Footer
local function prerequisites(q)
    if q.prerequisites or q.needsId then return q.prerequisites or {q.needsId},{} end
    local meta=ns.Data.questSupport and ns.Data.questSupport.meta[q.id]
    return meta and meta.preAll or {},meta and meta.pre or {},meta and meta.parent
end
local function questBadges(q)
    local faction,classes=D.QuestRestrictions(q)
    local icons,names={},{}
    if faction then
        names[#names+1]=faction=="alliance" and "Alliance" or "Horde"
        local atlas="communities-icon-faction-"..faction
        if ns.API.Call("C_Texture","GetAtlasInfo",atlas) then
            icons[#icons+1]={atlas=atlas}
        else
            icons[#icons+1]={texture="Interface\\PVPFrame\\PVP-Currency-"..names[#names]}
        end
    end
    for _,class in ipairs(classes) do
        local name=LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[class] or class
        names[#names+1]=name
        local coords=CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
        local atlas="classicon-"..class:lower()
        if ns.API.Call("C_Texture","GetAtlasInfo",atlas) then
            icons[#icons+1]={atlas=atlas}
        elseif coords then
            icons[#icons+1]={texture="Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes",coords=coords}
        else icons[#icons+1]={texture="Interface\\Icons\\ClassIcon_"..class} end
    end
    return icons,table.concat(names," · ")
end
local questGroups={
    {name="Turn in",icon="Interface\\GossipFrame\\ActiveQuestIcon"},
    {name="In progress",icon="Interface\\GossipFrame\\ActiveQuestIcon"},
    {name="Pick up",icon="Interface\\GossipFrame\\AvailableQuestIcon"},
    {name="Locked",icon="Interface\\GossipFrame\\UnavailableQuestIcon"},
    {name="Completed",icon="Interface\\Buttons\\UI-CheckBox-Check"},
    {name="Other characters",icon="Interface\\GossipFrame\\UnavailableQuestIcon"},
}
local function questState(q)
    local allowed,reason=D.QuestAccess(q)
    if not allowed then return 6,reason end
    if ns.Journey.QuestDone(q.id) then return 5 end
    if ns.Journey.OnQuest(q.id) then
        return ns.Journey.ReadyToTurnIn(q.id) and 1 or 2
    end
    if q.req and q.req>ns.State.level then return 4,"Requires level "..q.req end
    local all,any,parent=prerequisites(q)
    if parent and not ns.Journey.OnQuest(parent) then return 4,"Parent quest must be in your log" end
    for _,id in ipairs(all) do if not ns.Journey.QuestDone(id) then return 4,"Prerequisite required" end end
    if #any>0 then
        for _,id in ipairs(any) do if ns.Journey.QuestDone(id) then return 3 end end
        return 4,"Complete one of the prerequisites"
    end
    return 3
end
local function questLocation(title,npc,point,action)
    local place=point and (point.place or point.zone)
    local text=npc or place or "Location unavailable"
    if npc and place and npc~=place then text=text.."\n"..place end
    section(title)
    if point and point.map and point.x and point.y then
        M.Line(text)
        M.Action(action,function() C.Map(point) end,140)
    else
        M.Line(text)
    end
end
-- A drawn floor has no UIMap ID. Resolve it only from the active instance
-- and a unique in-bounds projection. Overlapping floors need room evidence.
local function picturePosition()
    if type(UnitPosition)~="function" or not ns.Data.pictureProjection then return end
    local ok,north,west,_,instance=pcall(UnitPosition,"player")
    if not ok then return end
    north,west,instance=ns.Safe(north),ns.Safe(west),ns.Safe(instance)
    if type(north)~="number" or type(west)~="number" or not instance or (north==0 and west==0) then return end
    local floors=ns.Data.dungeonMinimapFloors[instance]
    if not floors then return end
    local room=type(GetSubZoneText)=="function" and ns.Safe(GetSubZoneText())
    local best,x,y,score,tie
    for _,id in ipairs(floors) do
        local f=ns.Data.pictureProjection[id]
        if f then
            local u=f[1]*north+f[2]*west+f[3]
            local v=f[4]*north+f[5]*west+f[6]
            if u>=0 and u<=1 and v>=0 and v<=1 then
                local rank=#floors==1 and 1 or 0
                for _,p in ipairs(ns.Data.floorDetails[id] or {}) do
                    if p.room and room==p.room and p.w and p.h then
                        local dx,dy=(u-p.x)*1002,(v-p.y)*668
                        local c,s=math.cos(p.angle),math.sin(p.angle)
                        if math.abs(dx*c+dy*s)<=p.w/2 and math.abs(dy*c-dx*s)<=p.h/2 then rank=2;break end
                    end
                end
                if not score or rank>score then best,x,y,score,tie=id,u,v,rank,false
                elseif rank==score then tie=true end
            end
        end
    end
    if best and score>0 and not tie then return "client:"..best,x,y,best end
end
ns.DungeonCrossings.picture=function()
    local _,x,y,floor=picturePosition()
    return floor,x,y
end
local function mapPosition(id)
    if type(id)=="string" then return picturePosition() end
    return ns.API.Position()
end
local function tracksPlayer(page)
    return page.id==V.mapFloor and (type(page.id)=="string" or not page.tiles or page.nativeFloor)
end
-- A room name can identify the level even where player coordinates are
-- unavailable. Never put an arrow at the center of a room as a substitute.
local function roomFloor(instance,room)
    local floors=ns.Data.dungeonMinimapFloors[instance]
    if not floors then return end
    local match
    for _,id in ipairs(floors) do
        for _,p in ipairs(ns.Data.floorDetails[id] or {}) do
            if room and p.room==room then
                if match and match~=id then return end
                match=id
            end
        end
    end
    local id=match or #floors==1 and floors[1]
    if id then return id>=1000000 and "client:"..id or id,match and room end
end
-- Source roots are instance/GameMap IDs. NativeMaps converts them to UIMap
-- roots before group/floor lookup; entrance zones never stand in for interiors.
function V.MapPages(d)
    local current=D.Current and D.Current()
    local floor
    V.liveRoom=nil
    if current and current.slug==d.slug then
        local id=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
        local info=id and ns.API.Call("C_Map","GetMapInfo",id)
        local kind=info and ns.Safe(info.mapType)
        if kind and Enum and Enum.UIMapType and (kind==Enum.UIMapType.Dungeon or kind==Enum.UIMapType.Micro) then floor=id end
        local instance=type(GetInstanceInfo)=="function" and ns.Safe((select(8,GetInstanceInfo())))
        local room=type(GetSubZoneText)=="function" and ns.Safe(GetSubZoneText())
        local named,label=roomFloor(instance,room)
        local picture=picturePosition()
        floor=picture or named or floor
        if floor==named then V.liveRoom=label end
    end
    if V.mapFloor~=floor then
        V.mapFloor=floor;V.maps={};V.artChecked=false
        if not V.mapChosen then V.mapID=floor;V.zoom=1;V.panX=0;V.panY=0 end
    end
    if V.maps[d.slug] then return V.maps[d.slug] end
    local pages,seen={},{}
    local function add(id,name)
        id=ns.Safe(id);if type(id)~="number" or id<=0 then return end
        if seen[id] then
            if type(name)=="string" and name~="" then seen[id].name=name end
            return
        end
        if #pages>=64 then return end
        local info=ns.API.Call("C_Map","GetMapInfo",id)
        local page={id=id,name=type(name)=="string" and name or info and ns.Safe(info.name) or d.name}
        seen[id]=page;pages[#pages+1]=page
    end
    for _,id in ipairs(D.NativeMaps(d)) do add(id) end
    local minimapFloors=ns.Data.dungeonMinimapFloors
    local mappedInstances={}
    local sourceOrder=0
    local function addMinimapFloors(id,wingName)
        if type(id)~="number" or mappedInstances[id] then return end
        mappedInstances[id]=true
        local floors=minimapFloors[id] or {}
        for index,floor in ipairs(floors) do
            sourceOrder=sourceOrder+1
            local uiMapID=floor<1000000 and floor or nil
            local floorArt=ns.Data.dungeonFloorArt[floor]
            -- Keep the live native map for the player marker. For browsing,
            -- prefer the tile set registered to the authored route rectangle.
            if uiMapID and (uiMapID==V.mapFloor or not ns.Data.dungeonMinimapTiles[floor]) and U.MapArtwork(uiMapID) then
                add(uiMapID)
                if seen[uiMapID] then seen[uiMapID].sourceOrder=sourceOrder end
            else
                local label=ns.Data.floorNames[floor] or floorArt and floorArt.name or (#floors>1 and (wingName.." · Floor "..index) or wingName)
                local minimap=ns.Data.dungeonMinimapTiles[floor]
                local tiles=minimap or floorArt and floorArt.tiles
                local key=uiMapID or "client:"..floor
                local page=seen[key]
                if not page then
                    page={id=key,name=label};seen[key]=page;pages[#pages+1]=page
                end
                page.tiles=tiles;page.floor=floor;page.sourceOrder=sourceOrder
                page.route=not tiles and ns.Data.dungeonFloorRoutes[floor] or nil
                page.nativeFloor=not minimap and uiMapID or nil
            end
        end
    end
    for _,wing in ipairs(d.maps or {}) do addMinimapFloors(wing.instanceID,wing.name or d.name) end
    addMinimapFloors(d.instanceID,d.name)
    for _,boss in ipairs(d.encounters or {}) do addMinimapFloors(boss.instanceID,d.name) end
    local groups={}
    local types=Enum and Enum.UIMapType
    for _,page in ipairs(pages) do
        if type(page.id)=="number" then
            local group=ns.Safe(ns.API.Call("C_Map","GetMapGroupID",page.id))
            if type(group)=="number" and group>0 and not groups[group] then
                groups[group]=true
                local members=ns.API.Call("C_Map","GetMapGroupMembersInfo",group)
                local ordered={}
                for _,member in ipairs(type(members)=="table" and members or {}) do ordered[#ordered+1]=member end
                table.sort(ordered,function(a,b) return ns.Safe(a.relativeHeightIndex,0)<ns.Safe(b.relativeHeightIndex,0) end)
                for _,member in ipairs(ordered) do
                    local id=ns.Safe(member.mapID)
                    add(id,ns.Safe(member.name))
                    if id and seen[id] then
                        seen[id].heightIndex=ns.Safe(member.relativeHeightIndex)
                        seen[id].mapGroup=group
                    end
                end
            end
            local children=types and ns.API.Call("C_Map","GetMapChildrenInfo",page.id,nil,true)
            for _,child in ipairs(type(children)=="table" and children or {}) do
                local kind=ns.Safe(child.mapType)
                if kind and (kind==types.Dungeon or kind==types.Micro) then add(child.mapID) end
            end
        end
    end
    table.sort(pages,function(a,b)
        local orderA,orderB=a.sourceOrder or math.huge,b.sourceOrder or math.huge
        if orderA~=orderB then return orderA<orderB end
        local heightA,heightB=a.heightIndex or 0,b.heightIndex or 0
        if heightA~=heightB then return heightA<heightB end
        return tostring(a.id)<tostring(b.id)
    end)
    local counts,ordinal={},{}
    for _,page in ipairs(pages) do counts[page.name]=(counts[page.name] or 0)+1 end
    for _,page in ipairs(pages) do
        local name=page.name
        if counts[name]>1 then
            ordinal[name]=(ordinal[name] or 0)+1
            page.name=name.." · Floor "..ordinal[name]
        end
    end
    if #pages>0 then V.maps[d.slug]=pages end
    return pages
end
local function routeSketch(parent,page,width,height)
    local panel=U.Panel(parent,width,height,0,0,"dungeonRouteSketch")
    panel.mapArea=nil;panel.schematic=true
    if not ns.Data.dungeonFloorRoutes[page.floor or page.id] and not ns.Data.floorDetails[page.floor or page.id] and not ns.Data.dungeonBossPins[page.floor or page.id] then
        U.Label(panel,"No floor artwork is available for this level.",16,-20,width-32,"GameFontHighlight")
        return panel
    end
    local scale=math.min((width-12)/1002,(height-12)/668)
    panel.mapArea={x=(width-1002*scale)/2,y=(height-668*scale)/2,width=1002*scale,height=668*scale}
    return panel
end

-- West corridor to Faldrim first, then east stairs to Magmatus.
local thanesSteps={
    "1. Turn left before the closed door. Descend the west corridor to the Ghostly Attendant. Pick up An Ancient Grudge. Go north, take the first stairs on the right and circle the tomb for Faldrim.",
    "2. Stay south of the tomb. Descend the southeast stairs. Walk into the gallery, turn left, then right through the middle door. Turn left before the rubble to enter the cave.",
    "3. Face west at Magmatus. Angle left (SW) to A. Avoid the south passage back to the tomb. Climb west, then bear left through B. Head west between the pillars. Pull Plunder back to the tunnel.",
    "4. From Plunder's hall head north through the central arch. Cross the bridge, continue through both aligned doorways and enter the Reliquary of Kings for Durgen.",
}
-- Forever 71346, WMO 7732775. Floor samples in local yards via portals
-- 14 and 21. Keep the two doorways even at low zoom. See SOURCES.md.
local function hallPoint(x,y,z)
    -- Hall frame from Forever Dungeon Routes, north=-x and west=-y.
    return .509038392-.0000164361006*x+.00109565539*y,
        .760488028+.00162749129*x-.0000102562766*y,z*1.09
end
-- Each row is a section across the climb (y, north x/z, south x/z).
-- Interior edges follow contiguous floor samples, not wall thickness.
local passageSections={
    {120,-164,-13.7,-143,-12.9},{110,-162,-11.9,-139,-11},
    {105,-161,-11.7,-138,-11.3},{100,-174,-9.8,-136,-11.6},
    {95,-165,-10.6,-136,-11.8},{90,-176,-10.3,-136,-11.6},
    {85,-176,-9.7,-142,-11.9},{80,-173,-7.3,-148,-10.5},
    {75,-169,-7.9,-140,-10},{70,-168,-7.3,-141,-8.8},
    {65,-162,-6.5,-136,-6.2},{60,-160,-5.5,-136,-5.2},
    {55,-157,-4.6,-137,-5},{50,-155,-3.1,-134,-3.4},
    {44,-149,-1.7,-138,-1.3},
}
-- Group 1 descends east into group 11. Show the lower gallery even
-- where the upper tomb tiles obscure the stair landing.
local function westStairs(project,line)
    local function flight(l,r,steps)
        local a,b,c,d
        for _,step in ipairs(steps) do
            local x,y=project(hallPoint(l,step[1],step[2]))
            local u,v=project(hallPoint(r,step[1],step[2]))
            if a then line(a,b,x,y,"edge");line(c,d,u,v,"edge") end
            line(x,y,u,v,"edge")
            a,b,c,d=x,y,u,v
        end
    end
    flight(9,15,{{-19,0},{-23,-2.2},{-27,-4.8},{-31,-7.5},{-35,-10.7},{-55,-10.6}})
    flight(-29,-24,{{-59,-10.6},{-54,-8.3},{-47,-3.7},{-40,0}})
end
local function galleryOutline(project,line)
    local function edge(x,y,z,u,v,w)
        local a,b=project(hallPoint(x,y,z))
        local c,d=project(hallPoint(u,v,w))
        line(a,b,c,d,"edge")
    end
    for _,x in ipairs({-29,-24}) do edge(x,40,0,x,59,-10.6) end
    for _,step in ipairs({{40,0},{47,-3.7},{54,-8.3},{59,-10.6}}) do
        edge(-29,step[1],step[2],-24,step[1],step[2])
    end
    edge(-31,59,-10.6,-35,62,-10.6)
    edge(-35,62,-10.6,-69,62,-10.6)
    edge(-22,85,-10.6,-50,85,-10.6)
    edge(-50,85,-10.6,-50,88,-10.6)
    edge(-58,88,-10.6,-58,85,-10.6)
    edge(-58,85,-10.6,-69,85,-10.6)
end
local function passageOutline(project,line)
    local a,b,c,d
    for _,row in ipairs(passageSections) do
        local x,y=project(hallPoint(row[2],row[1],row[3]))
        local u,v=project(hallPoint(row[4],row[1],row[5]))
        if a then line(a,b,x,y,"edge");line(c,d,u,v,"edge") end
        a,b,c,d=x,y,u,v
    end
    local function opening(x,y,u,v,base,top)
        local l,bottom=project(hallPoint(x,y,base))
        local r,other=project(hallPoint(u,v,base))
        local p,q=project(hallPoint(x,y,top))
        local s,t=project(hallPoint(u,v,top))
        line(l,bottom,p,q,"gate");line(p,q,s,t,"gate");line(s,t,r,other,"gate")
    end
    opening(-165.4,118.4,-140,120.6,-14.9,-.9)
    opening(-156.5,44.1,-134.4,44.1,-2.5,17.2)
end
local function plunderPath()
    local leg={first=1,leg=3,heights={},doors={}}
    local function point(x,y,z,door)
        local i=#leg+1
        leg[i],leg[i+1],leg.heights[i]=hallPoint(x,y,z)
        leg.doors[i]=door
    end
    point(-170,187,-13.8);point(-168,182,-13.8);point(-167,177,-13.8)
    point(-162,172,-13.8);point(-160,167,-13.8);point(-160,162,-13.9)
    point(-160,157,-14);point(-157,152,-14);point(-157,142,-13.9)
    point(-156,137,-14.2);point(-154,132,-14.8);point(-153,127,-14.9)
    point(-153,120,-14.8,"A")
    point(-153,115,-13.8);point(-153,110,-13);point(-153,105,-12.4)
    point(-153,95,-12.3);point(-153,90,-12.2);point(-153,85,-11.7)
    point(-153,80,-10.9);point(-152,75,-9.9);point(-152,70,-8.6)
    point(-152,65,-7.3);point(-150,60,-6.5);point(-150,55,-5.5)
    point(-149,50,-3.9);point(-145,44,-2.4,"B")
    point(-145,39,-.9);point(-145,34,1.3);point(-146,29,.9)
    point(-146,24,0);point(-146,-1,0);point(-149,-5,0)
    return leg
end
local function focusPassage()
    local center={x=.611,y=.51}
    V.zoom=2.5;V.focusPoint=center
    V.stackZoom=2.5;V.stackFocus=center
end
local function surveyedLeg(number,samples)
    local leg={first=number==1 and 0 or 1,leg=number,heights={}}
    for _,point in ipairs(samples) do
        local i=#leg+1
        leg[i],leg[i+1],leg.heights[i]=hallPoint(point[1],point[2],point[3])
    end
    return leg
end
local thanesLegs={
    surveyedLeg(1,{
        {108,-3,10.9},{92,-3,10.9},{88,-3,9.6},{80,-3,6.5},{68,-3,1.9},
        {65,0,.7},{63,-4,0},{60,-8,0},{58,-10,0},{54,-10,0},{50,-10,.5},
        {26,-10,.5},{22,-10,0},{17,-10,0},{12,-10,0},
        -- West descent through 17/18, north via 23, then east up 4/7.
        -- Portal 0 is closed on approach. Do not cross the central door.
        {12,-19,0},{12,-23,-2.2},{12,-27,-4.8},{12,-31,-7.5},
        {12,-35,-10.7},{12,-55,-10.6},{12,-73,-10.6},
        {-12,-73,-10.6},{-26,-73,-10.6},{-26,-59,-10.6},
        {-26,-54,-8.3},{-26,-47,-3.7},{-26,-40,.1},{-26,-25,0},
        {-38,-17,0},{-40,0,0},
    }),
    surveyedLeg(2,{
        {-40,0,0},{-38,8,0},{-36,16,0},{-31,21,0},{-26,24,0},
        {-26,40,.1},{-26,47,-3.7},{-26,54,-8.3},{-26,59,-10.6},
        -- Clear the stair jamb before heading north. Portal 1 lies
        -- midway down the gallery's east wall, not opposite the stairs.
        {-26,74,-10.6},{-54,74,-10.6},{-54,88,-10.6},
        {-57,98,-10.8},{-57,109,-12.8},{-57,140,-12.8},{-57,160,-12.8},
        {-70,160,-12.8},{-72,160,-12.8},{-74,160,-11.3},{-81,160,-11.2},
        {-88,165,-11.3},{-95,165,-10.5},{-102,165,-10.8},
        {-109,171,-12.2},{-116,178,-12.2},{-123,178,-12.8},{-130,178,-13.3},
        {-137,180,-13.8},{-144,181,-13.8},{-151,182,-13.8},{-165,182,-13.8},{-170,187,-13.8},
    }),
    plunderPath(),
    surveyedLeg(4,{
        {-149,-5,0},{-177,-5,0},{-184,-3,0},{-187,0,0},{-252,0,0},
        {-266,0,0},{-273,0,.1},{-294,0,.1},{-301,0,0},{-314,0,0},
        {-335,0,0},{-342,0,.6},{-356,0,.6},{-363,-3,.6},{-366,-6,0},
    }),
}
-- Replace only the surveyed main visit. Leave side trips, progress
-- boundaries and repeated-floor identities intact.
local function installTrace(path,samples)
    path.entry={x=path[1],y=path[2]}
    path.exit={x=path[#path-1],y=path[#path]}
    for i=#path,1,-1 do path[i]=nil end
    path.heights={};path.breaks={}
    for i=1,#samples,4 do
        local j=#path+1
        path[j],path[j+1]=samples[i],samples[i+1]
        path.heights[j]=samples[i+2]
        if j>1 and samples[i+3]==1 then path.breaks[j]=true end
    end
end
for floor,samples in pairs(ns.Data.floorSurveys) do
    for _,path in ipairs(ns.Data.dungeonFloorRoutes[floor] or {}) do
        if path.route and not path.side then
            installTrace(path,samples)
            ns.Data.floorSurveys[floor]=true
            break
        end
    end
end
-- Several runs can share both an entrance and the same progress range.
-- Consume the native surveys once, in the source's authored run order.
for floor,surveys in pairs(ns.Data.nativeSurveys) do
    local cursor=1
    for _,path in ipairs(ns.Data.dungeonFloorRoutes[floor] or {}) do
        local row=surveys[cursor]
        if path.route and not path.side and row then
            cursor=cursor+1
            if path.first==row.first and path.last==row.last and path[1]==row.startX and path[2]==row.startY
                and #row.points>=8 then installTrace(path,row.points) end
        end
    end
end
ns.Data.nativeSurveys=nil
for floor,paths in pairs(ns.Data.dungeonFloorRoutes) do
    for _,path in ipairs(paths) do
        if path.breaks then ns.DungeonCrossings.Index(floor,path) end
    end
end
-- A route may visit one floor several times. Keep its individual visits
-- separate and order them by the source's progress along the route.
local runNames={full="Full clear",tribute="Tribute run",purple="Purple side",orange="Orange side",
    both="Both sides",living="Living side",undead="Undead side",efficient="Efficient"}
local function prepareRun(page)
    local id=page.floor or page.id
    local paths=ns.Data.dungeonFloorRoutes[id]
    local runs,found={},{}
    for _,path in ipairs(paths or {}) do
        if path.variant and path.route and not found[path.variant] then
            found[path.variant]=true
            runs[#runs+1]={value=path.variant,label=runNames[path.variant] or path.variant}
        end
    end
    local run=found[V.run] and V.run or runs[1] and runs[1].value
    local function filter(rows)
        if not run or not rows then return rows end
        local list={}
        for _,row in ipairs(rows) do
            if not row.variant or row.variant==run then list[#list+1]=row end
        end
        return list
    end
    page.runs,page.run=runs,run
    page.paths=filter(paths)
    page.notes=filter(ns.Data.floorDetails[id]) or {}
    page.stops=filter(ns.Data.dungeonBossPins[id]) or {}
end
local function sameRun(a,b)
    return a and b and a.route==b.route and a.variant==b.variant
end
local function routeVisits(pages,selected,boss)
    local visits={}
    for _,page in ipairs(pages) do
        for _,path in ipairs(page.paths or {}) do
            if path.route and path.route>0 and path.first and path.last and #path>=4 then
                visits[#visits+1]={page=page,path=path}
            end
        end
    end
    table.sort(visits,function(a,b)
        if a.path.route~=b.path.route then return a.path.route<b.path.route end
        if a.path.variant~=b.path.variant then return (a.path.variant or "")<(b.path.variant or "") end
        return a.path.first<b.path.first
    end)
    local current,nearest,dist,previous
    for i,v in ipairs(visits) do
        if v.page==selected and (not current or v.path==V.routeVisit) then current=i end
        if v.path==V.routeVisit then previous=i end
        if boss and v.page==selected then
            for j=1,#v.path-1,2 do
                local delta=((boss.x-v.path[j])*1002)^2+((boss.y-v.path[j+1])*668)^2
                if not dist or delta<dist then nearest,dist=i,delta end
            end
        end
    end
    -- A native floor change can return to a previously visited map. Only
    -- use a consecutive visit to disambiguate, never mark a boss complete.
    if previous and not V.mapChosen and selected and selected.id==V.mapFloor then
        for _,offset in ipairs({1,-1}) do
            local adjacent=visits[previous+offset]
            if adjacent and adjacent.page==selected and visits[previous].page~=selected
                and sameRun(adjacent.path,V.routeVisit) then
                current=previous+offset
                break
            end
        end
    end
    return visits,nearest or current
end
local function floorRoutes(page)
    local floor=page.floor or page.id
    local paths=page.paths
    if floor~=1030651 and V.routeVisit and page.id==V.mapID then
        for _,path in ipairs(paths or {}) do if path==V.routeVisit then return {path} end end
    end
    if floor~=1030651 or not paths or not paths[1] then return paths end
    return V.thanesStep and {thanesLegs[V.thanesStep]} or thanesLegs
end
-- Use distance along this visit rather than encounter table order. A
-- boss in a different wing must not advance the line on this floor.
local function nearestStop(path,pin)
    local nearest,limit=nil,26*26
    for i=1,#path-1,2 do
        local dist=((path[i]-pin.x)*1002)^2+((path[i+1]-pin.y)*668)^2
        if dist<limit then nearest,limit=i,dist end
    end
    return nearest
end
local function routeProgress(path,pins)
    if not pins or path.side or V.trace then return end
    if path.leg then
        if V.thanesStep then return end
        local pin=pins[path.leg]
        if pin and pin.cleared then return #path-1 end
        if pin and pin.upcoming then return 0,#path-1 end
        return
    end
    if pins[path] then return pins[path].from,pins[path].to,pins[path].nextPin end
    local stops={}
    for _,pin in ipairs(pins) do
        if pin.kind~="rare" and pin.kind~="optional" then
            local nearest=nearestStop(path,pin)
            if nearest then stops[#stops+1]={at=nearest,pin=pin} end
        end
    end
    table.sort(stops,function(a,b)
        if a.at==b.at then return a.pin.sequence<b.pin.sequence end
        return a.at<b.at
    end)
    local reached=0
    for _,stop in ipairs(stops) do
        if not stop.pin.cleared then
            pins[path]={from=reached,to=stop.at,nextPin=stop.pin}
            return reached,stop.at,stop.pin
        end
        reached=stop.at
    end
    pins[path]={from=reached}
    return reached
end
local function drawPaths(parent,paths,project,overview,stacked,pins)
    local layer=U.New("Frame",parent,nil,"floorPaths")
    layer:SetAllPoints();layer:SetFrameLevel(parent:GetFrameLevel()+3)
    if not layer.CreateLine then return end
    layer.lines=layer.lines or {}
    local n=0
    local function line(x,y,u,v,side)
        n=n+1
        local edge=layer.lines[n] or layer:CreateLine(nil,"ARTWORK")
        layer.lines[n]=edge
        edge:SetThickness(overview and 2 or side and 2 or 3)
        if side=="walk" then edge:SetColorTexture(.38,1,.55,1);edge:SetThickness(3)
        elseif overview and side~="guide" then edge:SetColorTexture(.64,.84,1,.78)
        elseif side=="cleared" then edge:SetColorTexture(.6,.64,.66,.72)
        elseif side=="height" then edge:SetColorTexture(1,.87,.62,.45);edge:SetThickness(1)
        elseif side=="muted" then edge:SetColorTexture(.89,.74,.48,.36)
        elseif side=="active" then edge:SetColorTexture(1,.85,.29,1);edge:SetThickness(4)
        elseif side=="guide" then edge:SetColorTexture(.97,.54,.29,.95)
        elseif side=="edge" then edge:SetColorTexture(.96,.79,.52,.55)
        elseif side=="gate" then edge:SetColorTexture(1,.93,.74,.95)
        elseif side then edge:SetColorTexture(.25,.86,1,.9) else edge:SetColorTexture(1,.74,.19,.95) end
        edge:SetStartPoint("TOPLEFT",layer,x,-y);edge:SetEndPoint("TOPLEFT",layer,u,-v)
        edge:Show()
    end
    for _,path in ipairs(paths or {}) do
        if #path>=4 then
            local section=not overview and V.trace and V.trace.path==path and V.trace
            local cleared,upcoming=routeProgress(path,pins)
            if path.leg==1 and not overview then westStairs(project,line) end
            if path.leg==2 and not overview then galleryOutline(project,line) end
            if path.doors and V.thanesStep==3 then passageOutline(project,line) end
            local x,y=project(path[1],path[2],path.heights and path.heights[1])
            local distance=path.doors and 18 or 40
            local stemX,stemY,phase=x,y,0
            for i=3,#path-1,2 do
                local u,v=project(path[i],path[i+1],path.heights and path.heights[i])
                local door=path.doors and path.doors[i]
                local gap=(x-u)^2+(y-v)^2
                if door and not overview and V.thanesStep==3 then
                    local dy=door=="A" and (stacked and -44 or -22) or 28
                    line(u,v,u,v+dy)
                    local marker=U.Button(layer,door,26,function() focusPassage();M.Render() end,"passageDoor")
                    marker:SetPoint("CENTER",layer,"TOPLEFT",u,-v-dy)
                    U.Tooltip(marker,door=="A" and "West cave opening" or "Pillared hall entrance",
                        {door=="A" and "Climb west about 75 yards. The tunnel rises 12 yards."
                            or "Bear left through the opening, then west to the patrol before the bridge.",
                         "Click to center the passage."})
                end
                local dim=section and (i<=section.first or i>section.last)
                local done=cleared and i<=cleared
                if section and i==section.first+2 then distance=12 end
                if path.breaks and path.breaks[i] then
                    local walk=ns.DungeonCrossings.Trace(path,i)
                    if walk and not dim then
                        local ax,ay=project(walk[1],walk[2],walk[3])
                        for j=4,#walk,3 do
                            local bx,by=project(walk[j],walk[j+1],walk[j+2])
                            line(ax,ay,bx,by,"walk")
                            ax,ay=bx,by
                        end
                    end
                    local length=math.sqrt(gap)
                    for at=-phase,length-0.01,9 do
                        if at+5>0 then
                            local a,b=math.max(0,at/length),math.min(1,(at+5)/length)
                            line(x+(u-x)*a,y+(v-y)*a,x+(u-x)*b,y+(v-y)*b,dim and "muted" or "guide")
                        end
                    end
                    phase=(phase+length)%9
                    x,y=u,v;distance=24
                elseif gap>0 and (door or i==#path-1 or (section and (i==section.first or i==section.last))
                    or path.leg==1 or path.leg==2 or (path.breaks and path.breaks[i+2]) or gap>((overview or path.breaks) and 16 or 4)) then
                    phase=0
                    if stacked and not overview and path.breaks and not dim and (u-stemX)^2+(v-stemY)^2>60^2 then
                        local _,base=project(path[i],path[i+1],0)
                        if math.abs(base-v)>8 then
                            line(u,base,u,v,"height")
                            stemX,stemY=u,v
                        end
                    end
                    line(x,y,u,v,done and "cleared" or dim and "muted" or (section or upcoming and i<=upcoming) and "active" or path.side)
                    if not overview and not path.side and not dim and not done then
                        local length=math.sqrt(gap)
                        local dx,dy=(u-x)/length,(v-y)/length
                        while distance<length do
                            local a,b=x+dx*distance,y+dy*distance
                            line(a,b,a-7*dx+4*dy,b-7*dy-4*dx)
                            line(a,b,a-7*dx-4*dy,b-7*dy+4*dx)
                            distance=distance+(section and 52 or path.doors and 44 or path.leg and path.leg<=2 and 50 or 86)
                        end
                        distance=distance-length
                    end
                    x,y=u,v
                end
            end
            if path.leg==1 and not overview then
                -- Room marker, not an exact spawn point. Leave the turn visible.
                local x,y=project(hallPoint(12,-73,-10.6))
                local dx=x>32 and -22 or 22
                line(x,y,x+dx,y,"gate")
                local quest=U.Button(layer,"!",22,function()
                    V.thanesStep=1;V.room=nil;V.trace=nil
                    local center={x=.461,y=.757}
                    V.focusPoint=center;V.stackFocus=center;V.zoom=3;V.stackZoom=3
                    V.stackX=nil;V.stackY=nil;M.Render()
                end,"attendantRoom")
                quest:SetPoint("CENTER",layer,"TOPLEFT",x+dx,-y)
                U.Tooltip(quest,"An Ancient Grudge",{"Ghostly Attendant - west room","Turn north, then take the right stairs to Faldrim.","Click to focus the west corridor."})
            end
            if section then
                local i=section.first
                local a,b=project(path[i],path[i+1],path.heights and path.heights[i])
                local label=U.Label(layer,"Start",a+4,-b+17,46,"GameFontNormalSmall")
                label:SetTextColor(.52,1,.67)
            elseif not path.side and not overview and (not path.leg or path.leg==1) then
                local a,b=project(path[1],path[2],path.heights and path.heights[1])
                local tag=path.first and path.first>0 and "Resume" or "Start"
                U.Label(layer,tag,a+4,-b+15,56,"GameFontNormalSmall")
            end
        end
    end
    for i=n+1,#layer.lines do layer.lines[i]:Hide() end
end
local function clientTiles(parent,tiles,width,height)
    local panel=U.Panel(parent,width,height,0,0,"dungeonClientTiles")
    panel.tiles=panel.tiles or {}
    local scale=math.min((width-12)/1002,(height-12)/668)
    local x,y=(width-1002*scale)/2,(height-668*scale)/2
    local loaded=0
    for index,tile in ipairs(tiles) do
        local image=panel.tiles[index] or panel:CreateTexture(nil,"ARTWORK")
        panel.tiles[index]=image
        image:ClearAllPoints()
        image:SetSize(tile[4]*scale,tile[5]*scale)
        image:SetPoint("TOPLEFT",x+tile[2]*scale,-y-tile[3]*scale)
        image:SetDrawLayer("ARTWORK",math.max(-8,math.min(7,tile[14])))
        local applied=image:SetTexture(tile[1],"CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE","TRILINEAR")
        image:SetTexCoord(unpack(tile,6,13))
        image:SetShown(applied~=false)
        if applied~=false then loaded=loaded+1 end
    end
    for index=#tiles+1,#panel.tiles do panel.tiles[index]:Hide() end
    panel.mapArea=loaded>0 and {x=x,y=y,width=1002*scale,height=668*scale} or nil
    if loaded<#tiles then
        U.Label(panel,loaded==0 and "The client could not load this floor's tiles." or "Some map tiles are unavailable in this client.",16,-20,width-32,"GameFontHighlight")
    end
    return panel
end
local function bossMapPins(d,page)
    if V.mapPinCache[page] then return V.mapPinCache[page] end
    local nativeByID,nativeByName,routeByID,routeByName={},{},{},{}
    local function nameKey(name)
        return type(name)=="string" and name:lower():gsub("^the ",""):gsub("[^%w]","") or ""
    end
    local nativeFloor=page.nativeFloor or (not page.tiles and type(page.id)=="number" and page.id)
    local native=nativeFloor and D.NativeMapEncounters(nativeFloor) or {}
    for _,pin in ipairs(native) do
        nativeByID[pin.id]=pin
        if pin.name then nativeByName[nameKey(pin.name)]=pin end
    end
    local floor=page.floor or page.id
    local route=page.stops or (ns.Data.dungeonBossPins or {})[floor] or {}
    local order={}
    for n,pin in ipairs(route) do
        order[pin]=n
        routeByName[nameKey(pin.name)]=pin
        for _,id in ipairs(pin.ids or {}) do routeByID[id]=routeByID[id] or pin end
    end
    local rows,seen={},{}
    local function add(pin,name,index,approximate,source)
        if not name or name=="" then return end
        source=source or pin
        rows[#rows+1]={sequence=order[source] or (#route+#rows+1),index=index,name=name,x=pin.x,y=pin.y,approximate=approximate,kind=source.kind,note=source.note}
        seen[nameKey(name)]=true
    end
    for index,boss in ipairs(d.encounters or {}) do
        local key=nameKey(boss.name)
        local nativePin=nativeByID[boss.id] or nativeByID[boss.eventID] or nativeByName[key]
        local routePin=routeByID[boss.id] or routeByID[boss.eventID] or routeByName[key]
        local position=nativePin or routePin
        if position then
            add(position,boss.name,index,not nativePin,routePin)
            if nativePin then seen[nameKey(nativePin.name)]=true end
            if routePin then seen[nameKey(routePin.name)]=true end
        end
    end
    for _,pin in ipairs(native) do
        if not seen[nameKey(pin.name)] then add(pin,pin.name) end
    end
    for _,pin in ipairs(route) do
        local duplicate=seen[nameKey(pin.name)]
        for _,id in ipairs(pin.ids or {}) do if nativeByID[id] and nativeByID[id].name then duplicate=true;break end end
        if not duplicate then add(pin,pin.name,nil,true) end
    end
    table.sort(rows,function(a,b) return a.sequence<b.sequence end)
    local kills=D.VisitKills(d)
    local first
    for _,pin in ipairs(rows) do
        local boss=pin.index and d.encounters[pin.index]
        if kills and boss then
            local mechanic=D.Mechanics(d,boss)
            pin.cleared=kills[boss.eventID] or mechanic and kills[mechanic.encounterID]
                or not boss.eventID and not (mechanic and mechanic.encounterID) and kills[boss.name]
        end
        if not first and not pin.cleared and pin.kind~="rare" and pin.kind~="optional" then
            first=pin
        end
    end
    if V.routeVisit and page.id==V.mapID and floor~=1030651 then
        local _,_,upcoming=routeProgress(V.routeVisit,rows)
        first=upcoming
    end
    if first and not V.trace and not V.thanesStep then first.upcoming=true end
    V.mapPinCache[page]=rows
    return rows
end
local function showLoot(d,index)
    if not index then return end
    V.highlight=index
    if d.kind=="raid" then M.OpenRaid(d,nil,index);return end
    M.OpenPage("Dungeons",function()
        V.boss=index;V.item=nil;V.requestedItem=nil;V.reveal=true;V.tab="loot"
    end)
end
local function pinTip(pin)
    local state=pin.cleared and "Defeated this visit" or pin.upcoming and "First uncleared stop on this floor" or nil
    local kind=pin.kind=="rare" and "Rare" or pin.kind=="optional" and "Optional" or "Encounter"
    return {state or kind..(pin.approximate and " · Approximate position" or " · Client position"),
        pin.note or "",pin.index and "Click for loot." or "No linked loot table.",
        pin.approach and "Right-click the map pin to see the approach." or nil}
end
local function bossActions(button,d,pin)
    button:RegisterForClicks("LeftButtonUp","RightButtonUp")
    button:SetScript("OnClick",function(_,key)
        if key=="RightButton" then
            if pin.approach then pin.approach() end
        else showLoot(d,pin.index) end
    end)
    U.Tooltip(button,pin.name,pinTip(pin))
end
-- The source supplies oriented room bounds, not walls or walkable polygons.
local function roomPlan(parent,page,project,schematic,small,rise)
    local details=page.notes
    local live=page.id==V.mapFloor and not V.room and V.liveRoom
    local layer=U.New("Frame",parent,nil,"mapRooms")
    layer:SetAllPoints();layer:SetFrameLevel(parent:GetFrameLevel()+1)
    layer.edges=layer.edges or {}
    local used,largest=0,{}
    for _,p in ipairs(details) do
        if p.room and layer.CreateLine and (schematic or V.room==p.room or live==p.room) then
            local old=largest[p.room]
            if not old or old.w*old.h<p.w*p.h then largest[p.room]=p end
            local c,s=math.cos(p.angle),math.sin(p.angle)
            local ax,ay
            for k=0,4 do
                local dx=(k%4==0 or k%4==3) and -p.w/2 or p.w/2
                local dy=k%4<2 and -p.h/2 or p.h/2
                local x,y=project(p.x+(dx*c-dy*s)/1002,p.y+(dx*s+dy*c)/668)
                if ax then
                    used=used+1
                    local line=layer.edges[used] or layer:CreateLine(nil,"ARTWORK")
                    layer.edges[used]=line
                    line:SetStartPoint("TOPLEFT",layer,ax,-ay);line:SetEndPoint("TOPLEFT",layer,x,-y)
                    if live==p.room then line:SetColorTexture(1,.73,.12,.95);line:SetThickness(2)
                    elseif V.room==p.room then line:SetColorTexture(.28,1,.77,1);line:SetThickness(3)
                    else line:SetColorTexture(.8,.7,.49,.55);line:SetThickness(1) end
                    line:Show()
                    if rise then
                        for j=1,2 do
                            used=used+1
                            local side=layer.edges[used] or layer:CreateLine(nil,"ARTWORK")
                            layer.edges[used]=side
                            side:SetStartPoint("TOPLEFT",layer,ax,rise-ay)
                            side:SetEndPoint("TOPLEFT",layer,j==1 and ax or x,j==1 and -ay or rise-y)
                            side:SetColorTexture(.93,.81,.56,V.room==p.room and .95 or .36)
                            side:SetThickness(1);side:Show()
                        end
                    end
                end
                ax,ay=x,y
            end
        end
    end
    for i=used+1,#layer.edges do layer.edges[i]:Hide() end
    if small or not schematic and not V.room then return end
    local occupied={}
    for _,p in ipairs(details) do
        if p.room and largest[p.room]==p and (not V.room or V.room==p.room) then
            local x,y=project(p.x,p.y)
            local clear=true
            for _,pos in ipairs(occupied) do
                if math.abs(pos.x-x)<120 and math.abs(pos.y-y)<34 then clear=false;break end
            end
            if clear and p.x>.1 and p.x<.9 and p.y>.07 and p.y<.93 then
                local label=U.Label(layer,p.room,x-60,-y+22,120,"GameFontHighlightSmall")
                label:SetJustifyH("CENTER");label:SetMaxLines(2)
                label:SetShadowColor(0,0,0,1);label:SetShadowOffset(1,-1)
                occupied[#occupied+1]={x=x,y=y}
            end
        end
    end
end
-- Match a stair to the visit that actually leaves here. A repeated floor
-- can have several distinct sections in the same route.
local function onward(page,door,target)
    local candidate
    for _,path in ipairs(floorRoutes(page) or {}) do
        if path.route and path.first and path.last and #path>=4 then
            local entry=path.entry or {x=path[1],y=path[2]}
            local exit=path.exit or {x=path[#path-1],y=path[#path]}
            local forward=path.last<1 and math.abs(exit.x-door.x)<.012 and math.abs(exit.y-door.y)<.018
            local prior=path.first>0 and math.abs(entry.x-door.x)<.012 and math.abs(entry.y-door.y)<.018
            for _,nextPath in ipairs(target.paths or {}) do
                if sameRun(nextPath,path) and #nextPath>=4 and
                    ((forward and nextPath.first==path.last) or (prior and nextPath.last==path.first)) then
                    if candidate then return end
                    candidate=nextPath
                end
            end
        end
    end
    return candidate
end
-- Some maps have a continuous guide across floors without door records.
-- Only connect matching progress values. "From" is map history.
local function continuations(art,project,paths,pages,selected,choose,links)
    for _,path in ipairs(paths or {}) do
        if path.route and path.route>0 and path.first and path.last and #path>=4 then
            for _,page in ipairs(pages) do
                if page~=selected then
                    for _,other in ipairs(page.paths or {}) do
                        local forward=path.last<1 and path.last==other.first
                        local prior=path.first>0 and path.first==other.last
                        if sameRun(path,other) and (forward or prior) and #other>=4 then
                            local i=forward and #path-1 or 1
                            local x,y=project(path[i],path[i+1],path.heights and path.heights[i])
                            local covered=false
                            for _,pos in ipairs(links) do
                                if pos[3]==page and pos[4]==other and math.abs(x-pos[1])<56 and math.abs(y-pos[2])<24 then
                                    covered=true;break
                                end
                            end
                            if not covered then
                                -- Distinct return visits may share the same staircase.
                                local shift=y<art:GetHeight()/2 and 26 or -26
                                for n=1,#links+1 do
                                    local free=true
                                    for _,pos in ipairs(links) do
                                        if math.abs(x-pos[1])<60 and math.abs(y-pos[2])<25 then free=false;break end
                                    end
                                    if free then break end
                                    y=y+shift
                                end
                                local label=(forward and "To " or "From ")..page.listIndex
                                local jump=U.Button(art,label,60,function() choose(page.id,other) end,"floorContinuation")
                                jump:SetFrameLevel(art:GetFrameLevel()+7)
                                jump:SetPoint("CENTER",art,"TOPLEFT",x,-y)
                                U.Tooltip(jump,page.name,{forward and "Continue on this floor." or "View the previous section. Return travel is unconfirmed."})
                                links[#links+1]={x,y,page,other}
                            end
                        end
                    end
                end
            end
        end
    end
end
local function landingMark(parent,button,door)
    if door~=V.landing then return end
    local label=U.Label(parent,"Arrival",0,0,64,"GameFontNormalSmall")
    label:ClearAllPoints();label:SetJustifyH("CENTER")
    label:SetPoint("BOTTOM",button,"TOP",0,2)
    label:SetTextColor(.42,1,.68)
    button:LockHighlight()
end
-- Keep special moves tied to their original guide note, even when
-- there is no walkable surface between the two route samples.
local function moveLabel(page,p)
    if (page.floor or page.id)==1030651 then return "Gate" end
    local text=(p.text or ""):lower()
    if text:find("swim",1,true) then return "Swim" end
    if text:find("jump",1,true) then return "Jump" end
    if text:find("elevator",1,true) then return "Lift" end
    if text:find("portal",1,true) then return "Portal" end
    if text:find("stairs",1,true) then return "Stairs" end
    return "!"
end
local function markers(parent,page,area,lookup,choose)
    local details=page.notes
    local links={}
    for _,p in ipairs(details) do
        local target=p.to and lookup[p.to]
        if target or p.text then
            local caption=target and ((p.label=="v" and "Dn" or p.label=="^" and "Up" or "To").." "..target.listIndex) or moveLabel(page,p)
            local b=U.Button(parent,caption,caption=="!" and 23 or 54,function(self)
                if target then choose(target.id,onward(page,p,target),p) end
            end,"routeInfo")
            b:SetHeight(23);b:SetFrameLevel(parent:GetFrameLevel()+8)
            b:SetPoint("CENTER",parent,"TOPLEFT",area.x+p.x*area.width,-area.y-p.y*area.height)
            if target then
                landingMark(parent,b,p)
                links[#links+1]={area.x+p.x*area.width,area.y+p.y*area.height,target,onward(page,p,target)}
                U.Tooltip(b,"To "..target.name,{"Mapped transition · Click to open that floor."})
            else U.Tooltip(b,"Route note",{p.text}) end
        end
    end
    return links
end
-- Use identical bounds for the flat map and the rotated camera. A local
-- crossing can curve well outside the two endpoints of a guide gap.
local function tracePoints(part,visit)
    local path=part.path
    for i=part.first,part.last,2 do
        visit(path[i],path[i+1],path.heights and path.heights[i])
        if i>part.first and path.crossingKeys and path.crossingKeys[i] then
            local walk=ns.DungeonCrossings.Trace(path,i)
            if walk then
                for j=1,#walk,3 do visit(walk[j],walk[j+1],walk[j+2]) end
            end
        end
    end
end
-- Divide a long guide at existing samples, retaining every bend and the
-- visit's original direction. This is manual inspection, not live tracking.
local function traceControls(left,width,y,path,page,pins)
    if not path or #path<6 then V.trace=nil;return y end
    local stops={}
    for _,pin in ipairs(pins) do
        local i=nearestStop(path,pin)
        if i and i>1 then
            stops[i]=stops[i] or {}
            table.insert(stops[i],pin)
        end
    end
    local sections={}
    local start,length,missing=1,0,false
    for i=3,#path-1,2 do
        local dz=path.heights and ((path.heights[i] or 0)-(path.heights[i-2] or 0)) or 0
        if path.breaks and path.breaks[i] then missing=true end
        length=length+math.sqrt(((path[i]-path[i-2])*1002)^2+((path[i+1]-path[i-1])*668)^2+dz^2)
        -- Isolate unsupported spans so the step buttons never skip from
        -- one side of an unverified crossing into the next room.
        local boundary=path.breaks and path.breaks[i]~=path.breaks[i+2]
        if boundary or length>=185 or stops[i] or i==#path-1 then
            sections[#sections+1]={path=path,first=start,last=i,index=#sections+1,length=length,missing=missing}
            start,length,missing=i,0,false
        end
    end
    if #sections<2 and not next(stops) then V.trace=nil;return y end
    if V.trace and V.trace.path~=path then V.trace=nil end
    local index=V.trace and V.trace.index or 0
    local function go(n)
        local part=sections[n]
        V.trace=part;V.room=nil
        V.panX=0;V.panY=0;V.stackX=nil;V.stackY=nil
        V.zoom=part and 2.5 or 1;V.stackZoom=V.zoom
        local center
        if part then
            local l,r,t,b=1,0,1,0
            tracePoints(part,function(x,y)
                l=math.min(l,x);r=math.max(r,x)
                t=math.min(t,y);b=math.max(b,y)
            end)
            V.zoom=math.max(1,math.min(2.5,.78/math.max(r-l,b-t,.01)))
            V.stackZoom=V.zoom
            center={x=(l+r)/2,y=(t+b)/2}
            part.center=center
        end
        V.focusPoint=center;V.stackFocus=center
        M.Render()
    end
    for i,part in ipairs(sections) do
        local target=i
        for _,pin in ipairs(stops[part.last] or {}) do
            pin.approach=function()
                V.highlight=pin.index
                go(target)
            end
        end
    end
    local prev=U.Button(left,"<",36,function() go(index-1) end,"tracePrev")
    prev:SetPoint("TOPLEFT",12,-y);prev:SetEnabled(index>1)
    local part=sections[index]
    local walk=part and part.missing and ns.DungeonCrossings.Trace(path,part.first+2)
    local kind=walk and "Your walk" or part and part.missing and "Gap" or "Part"
    local middle=U.Button(left,index==0 and "Trace route" or (kind.." "..index.."/"..#sections.." - All"),
        width-80,function() go(index==0 and 1 or 0) end,"traceToggle")
    middle:SetPoint("LEFT",prev,"RIGHT",4,0)
    local frame=ns.Data.floorFrames[page.floor or page.id]
    local hint="Step through this floor in guide order. Click again to fit the full route."
    if walk and frame then
        local length=0
        for i=4,#walk,3 do
            length=length+math.sqrt(((walk[i]-walk[i-3])*1002)^2+((walk[i+1]-walk[i-2])*668)^2+(walk[i+2]-walk[i-1])^2)
        end
        hint=("Your recorded walk is about %d yards. Check gates on this run."):format(math.floor(length*frame[3]+.5))
    elseif part and part.missing then
        hint="Unconfirmed crossing. Orange dashes mark a gap in the survey. Check the terrain before continuing."
    elseif part and frame and path.breaks then
        local rise=(path.heights[part.last]-path.heights[part.first])*frame[3]
        hint=("Floor trace about %d yards. "):format(math.floor(part.length*frame[3]+.5))
            ..(math.abs(rise)<2 and "Ends near its starting height."
            or ("Ends %d yards %s."):format(math.floor(math.abs(rise)+.5),rise>0 and "higher" or "lower"))
    end
    U.Tooltip(middle,"Route inspection",{hint})
    local nextPart=U.Button(left,">",36,function() go(index+1) end,"traceNext")
    nextPart:SetPoint("LEFT",middle,"RIGHT",4,0);nextPart:SetEnabled(index<#sections)
    return y+31
end
local function mapRail(d,left,pages,rows,selected,choose,pins,focus,back,visits,visit)
    local width=left:GetWidth()-24
    local y=12
    if #pages>1 then
        local index=selected.listIndex
        local w=math.floor((width-8)/3)
        local function nav(label,page,x)
            local b=U.Button(left,label,w,function() if page then choose(page.id,label=="Back" and V.backVisit or nil) end end,"floorNav")
            b:SetPoint("TOPLEFT",12+x,-y)
            b:SetEnabled(page~=nil)
            if page then U.Tooltip(b,label.." - "..page.name,{"View floor "..page.listIndex.." of "..#pages}) end
        end
        local before=visit and visits[visit-1]
        local after=visit and visits[visit+1]
        local function stepButton(text,item,x)
            local enabled=item and sameRun(item.path,V.routeVisit)
            local b=U.Button(left,text,w,function()
                if enabled then choose(item.page.id,item.path) end
            end,"floorNav")
            b:SetPoint("TOPLEFT",12+x,-y);b:SetEnabled(enabled==true)
            if enabled then U.Tooltip(b,item.page.name,{"View this part of the route."}) end
        end
        if V.routeVisit then stepButton("Previous",before,0)
        else nav("Previous",pages[index-1],0) end
        nav("Back",back,w+4)
        if V.routeVisit then stepButton("Next",after,2*(w+4))
        else nav("Next",pages[index+1],2*(w+4)) end
        y=y+31
        local menu=U.Cycle(left,rows,selected.id,width,choose)
        menu.choiceTitle=d.name.." · Floors and wings"
        menu:SetPoint("TOPLEFT",12,-y);y=y+34
    end
    if V.mapFloor then
        for _,page in ipairs(pages) do
            if page.id==V.mapFloor then
                local current=U.Button(left,V.mapChosen and "Follow my floor" or "Following your floor",width,function()
                    V.backVisit=V.routeVisit;V.routeVisit=nil;V.backFloor=selected.id;V.mapID=V.mapFloor;V.mapChosen=false;V.room=nil;V.zoom=1;V.stackZoom=1;V.stackX=nil;V.stackY=nil;V.panX=0;V.panY=0;M.Render()
                end)
                current:SetPoint("TOPLEFT",12,-y);y=y+32
                break
            end
        end
    end
    if #selected.runs>1 then
        local selector=U.Cycle(left,selected.runs,selected.run,width,function(value)
            V.run=value;V.routeVisit=nil;V.trace=nil;V.backVisit=nil;V.backFloor=nil
            V.pinStart=nil;V.room=nil;V.highlight=nil;V.focusPoint=nil;V.stackFocus=nil
            V.zoom=1;V.panX=0;V.panY=0;V.stackZoom=1;V.stackX=nil;V.stackY=nil
            M.Render()
        end,"Run - ")
        selector.choiceTitle="Choose a run";selector:SetPoint("TOPLEFT",12,-y);y=y+32
    end
    if selected.floor~=1030651 then
        local main
        for _,path in ipairs(floorRoutes(selected) or {}) do
            if not path.side then main=path;break end
        end
        y=traceControls(left,width,y,main,selected,pins)
    end
    local details=selected.notes
    local rooms,seen,notes={}, {},{}
    for _,p in ipairs(details) do
        if p.room and not seen[p.room] then
            seen[p.room]=true;rooms[#rooms+1]={value=p.room,label=p.room}
        elseif p.text then notes[#notes+1]=p end
    end
    if #rooms>0 then
        table.sort(rooms,function(a,b) return a.label<b.label end)
        table.insert(rooms,1,{value=false,label="Find a room"})
        local b=U.Cycle(left,rooms,V.room or false,width,function(value)
            V.trace=nil;V.focusPoint=nil;V.stackFocus=nil
            V.room=value or nil;V.zoom=1;V.panX=0;V.panY=0
            if V.stack==d.slug then
                V.stackX=nil;V.stackY=nil;V.stackFocus=nil
                for _,p in ipairs(details) do
                    if p.room and p.room==value and (not V.stackFocus or p.w*p.h>V.stackFocus.w*V.stackFocus.h) then V.stackFocus=p end
                end
                V.stackZoom=V.stackFocus and 2 or 1
            end
            M.Render()
        end)
        b.choiceTitle="Highlight a room";b:SetPoint("TOPLEFT",12,-y);y=y+34
    end
    if selected.floor==1030651 then
        local function leg(i)
            V.thanesStep=i>0 and i or nil
            V.routeVisit=nil;V.highlight=pins[i] and pins[i].index
            V.zoom=1;V.panX=0;V.panY=0;V.room=nil;V.focusPoint=nil
            V.stackFocus=nil;V.stackZoom=1;V.stackX=nil;V.stackY=nil
            if i==3 then
                focusPassage()
            elseif i>0 then
                local path=thanesLegs[i]
                local center=i==1 and {x=.468,y=.804} or {x=(path[1]+path[#path-1])/2,y=(path[2]+path[#path])/2}
                V.stackFocus=center;V.stackZoom=2
                V.focusPoint=center;V.zoom=2
            end
            M.Render()
        end
        local w=math.floor((width-16)/5)
        for i=0,4 do
            local step=i
            if pins[step] then pins[step].approach=function() leg(step) end end
            local b=U.Button(left,i==0 and "All" or tostring(i),w,function() leg(step) end,"thanesLeg")
            b:SetPoint("TOPLEFT",12+i*(w+4),-y)
            if (V.thanesStep or 0)==i then b:LockHighlight() end
            U.Tooltip(b,thanesSteps[i] or "Show the full route")
        end
        y=y+30
        local tip=U.Label(left,thanesSteps[V.thanesStep] or "Start left through the west corridor. Pick up An Ancient Grudge before Faldrim. Select 1 for the turns.",12,-y,width,"GameFontHighlightSmall")
        y=y+tip:GetStringHeight()+8
        local key=U.Label(left,V.thanesStep==3 and "A - West tunnel     B - Hall entrance\nAbout 75 yards uphill, rising 12 yards."
            or V.thanesStep==2 and "From the last stair go about 15 yards east, 28 north, then east through the door."
            or "Gold follows the floor. Boss patrol positions can vary.",12,-y,width,"GameFontHighlightSmall")
        y=y+key:GetStringHeight()+8
    end
    local n=#pins+#notes
    local step=32
    local capacity=math.max(1,math.floor((left:GetHeight()-y-120)/step))
    if focus then
        for i,pin in ipairs(pins) do
            if pin.index==focus then V.pinStart=1+math.floor((i-1)/capacity)*capacity;break end
        end
    end
    local start=math.max(1,math.min(V.pinStart or 1,1+math.floor(math.max(0,n-1)/capacity)*capacity))
    U.Label(left,"On this floor  ·  "..#pins.." stops",13,-y,width,"GameFontNormal")
    y=y+24
    for i=start,math.min(n,start+capacity-1) do
        local pin=pins[i];local note=notes[i-#pins]
        local b=U.New("Button",left,nil,"mapStop")
        b:SetSize(width,step-1);b:SetPoint("TOPLEFT",12,-y)
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        local tag=pin and tostring(i) or "!"
        local number=U.Label(b,tag,1,-6,26,"GameFontNormal");number:SetJustifyH("CENTER")
        local label=U.Label(b,pin and ((pin.cleared and "Done - " or pin.upcoming and "Next - " or "")..pin.name) or note.text,30,-4,width-32,"GameFontHighlightSmall")
        if pin and pin.cleared then b:SetAlpha(.6)
        elseif pin and pin.upcoming then label:SetTextColor(1,.81,.32) end
        label:SetMaxLines(2);label:SetWordWrap(true)
        if pin and pin.index and pin.index==V.highlight then label:SetTextColor(1,.8,.32) end
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        b:SetScript("OnClick",function(_,button)
            if button=="RightButton" and V.stack==d.slug then
                V.stackFocus=pin or note;V.stackZoom=2;V.highlight=pin and pin.index
                M.Render();return
            end
            if pin and pin.index then showLoot(d,pin.index);return end
            V.focusPoint=pin or note;V.stack=nil;V.zoom=2;M.Render()
        end)
        local hints=pin and pinTip(pin) or {note.text,"Click to center the map."}
        if V.stack==d.slug then hints[#hints+1]="Right-click to zoom here in 3D." end
        U.Tooltip(b,pin and pin.name or "Route note",hints)
        y=y+step
    end
    if n>capacity then
        local prev=U.Button(left,"Prev stops",width/2-2,function() V.pinStart=math.max(1,start-capacity);M.Render() end)
        local nextPage=U.Button(left,"Next stops",width/2-2,function() V.pinStart=start+capacity;M.Render() end)
        prev:SetPoint("TOPLEFT",12,-y);nextPage:SetPoint("LEFT",prev,"RIGHT",4,0)
        prev:SetEnabled(start>1);nextPage:SetEnabled(start+capacity<=n)
    end
    local surveyed=false
    for _,path in ipairs(floorRoutes(selected) or {}) do
        if path.breaks then surveyed=true;break end
    end
    U.Label(left,surveyed and "|cffffce65Floor|r    |cffff8a49Dashed - gap|r    |cff60ff88Your walk|r"
        or "|cffffce65Gold|r  Main path     |cff56dbffBlue|r  Side trip",12,-left:GetHeight()+51,width,"GameFontHighlightSmall")
    U.Label(left,"!  Route note      Up / Dn  Floor link",12,-left:GetHeight()+29,width,"GameFontHighlightSmall")
end
-- Each floor has its own local XY coordinates. Elevation separates pages
-- in the journal. Only paired, explicit transitions connect the planes.
local function floorTiles(page)
    local id=page.id
    local tiles=page.tiles or (ns.Data.dungeonFloorArt[id] or {}).tiles or ns.Data.dungeonMinimapTiles[id]
    if tiles or type(id)~="number" then return tiles end
    local art=U.MapArtwork(id)
    if not art then return end
    local w,h,tw,th=art.width,art.height,art.tileWidth,art.tileHeight
    local columns=math.ceil(w/tw)
    tiles={}
    for i=0,columns*math.ceil(h/th)-1 do
        local file=ns.Safe(art.textures[i+1])
        if type(file)=="number" and file>0 then
            local x,y=i%columns*tw,math.floor(i/columns)*th
            local u,v=math.min(1,(w-x)/tw),math.min(1,(h-y)/th)
            tiles[#tiles+1]={file,x*1002/w,y*668/h,u*tw*1002/w,v*th*668/h,0,0,0,v,u,0,u,v,0}
        end
    end
    return tiles
end
local function paintPlane(layer,tiles,project,depth)
    layer.images=layer.images or {}
    layer.rims=layer.rims or {}
    for _,rim in pairs(layer.rims) do rim:Hide() end
    local v=Enum and Enum.VertexIndex
    local painted=false
    for i,t in ipairs(tiles or {}) do
        local image=layer.images[i] or layer:CreateTexture(nil,"BACKGROUND")
        layer.images[i]=image
        image:Hide();image:ClearAllPoints()
        local x,y=t[2]/1002,t[3]/668
        local a,b=project(x,y)
        local c,e=project(x+t[4]/1002,y)
        local f,g=project(x,y+t[5]/668)
        -- The far corner can lie on any side of the origin on rotated floors.
        local r,farY=c+f-a,e+g-b
        local left,top=math.min(a,c,f,r),math.min(b,e,g,farY)
        local right,bottom=math.max(a,c,f,r),math.max(b,e,g,farY)
        local w,h=right-left,bottom-top
        if w>0 and h>0 then
            local function place(tex,offset)
                if tex.tileID~=t[1] then
                    if tex:SetTexture(t[1],"CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE","TRILINEAR")==false then
                        tex.tileID=nil;return false
                    end
                    tex.tileID=t[1]
                end
                tex:ClearAllPoints();tex:SetSize(w,h);tex:SetPoint("TOPLEFT",left,-top-offset)
                tex:SetTexCoord(unpack(t,6,13))
                if tex.SetVertexOffset and v then
                    tex:SetVertexOffset(v.UpperLeft,a-left,top-b)
                    tex:SetVertexOffset(v.UpperRight,c-right,top-e)
                    tex:SetVertexOffset(v.LowerLeft,f-left,bottom-g)
                    tex:SetVertexOffset(v.LowerRight,r-right,bottom-farY)
                end
                tex:Show();return true
            end
            image:SetDrawLayer("BACKGROUND",math.max(-7,math.min(7,t[14] or 0)))
            if place(image,0) then
                painted=true
                if depth then
                    local rim=layer.rims[i] or layer:CreateTexture(nil,"BACKGROUND",nil,-8)
                    layer.rims[i]=rim
                    rim:SetVertexColor(.43,.32,.19,.94)
                    place(rim,depth)
                end
            end
        end
    end
    for i=#(tiles or {})+1,#layer.images do layer.images[i]:Hide() end
    return painted
end
-- Align nearby encounter icons with the elevated line. Never change the
-- pin's horizontal location or pull it across a guide-only gap.
local function routeHeight(paths,pin,mesh)
    local limit,height=12*12,nil
    for _,path in ipairs(paths or {}) do
        if path.breaks then
            for i=1,#path-1,2 do
                if not path.breaks[i] and not path.breaks[i+2] then
                    local dist=((pin.x-path[i])*1002)^2+((pin.y-path[i+1])*668)^2
                    if dist<limit then height=path.heights[i];limit=dist end
                end
            end
        end
    end
    if mesh then
        local ax,ay,bx,by=unpack(mesh.axes)
        local det=ax*by-ay*bx
        local cells=mesh.cells
        local match,delta=nil,math.huge
        for i=1,#cells,6 do
            local dx,dy=pin.x-cells[i],pin.y-cells[i+1]
            local u,v=(dx*by-dy*bx)/det,(dy*ax-dx*ay)/det
            if u>=0 and u<=1 and v>=0 and v<=1 then
                local z=((1-u)*cells[i+2]+u*cells[i+3])*(1-v)+((1-u)*cells[i+4]+u*cells[i+5])*v
                if not height and match and math.abs(z-match)>1 then return 0 end
                local diff=height and math.abs(height-z) or 0
                if diff<delta then match,delta=z,diff end
            end
        end
        if match then return match end
    end
    return height or 0
end
-- Survey cells use two local axes, including on rotated picture maps.
-- Each vertex has its own height. Leave unsupported cells transparent.
local function reliefLayer(layer,mesh,project,enabled)
    local pool=layer.facets or {}
    layer.facets=pool
    local n=0
    local v=Enum and Enum.VertexIndex
    if enabled and mesh and v then
        local ax,ay,bx,by=unpack(mesh.axes)
        local cells=mesh.cells
        for i=1,#cells,6 do
            local x,y,z,h,k,m=cells[i],cells[i+1],cells[i+2],cells[i+3],cells[i+4],cells[i+5]
            local a,b=project(x,y,z)
            local c,d=project(x+ax,y+ay,h)
            local e,f=project(x+bx,y+by,k)
            local g,j=project(x+ax+bx,y+ay+by,m)
            local l,r=math.min(a,c,e,g),math.max(a,c,e,g)
            local t,u=math.min(b,d,f,j),math.max(b,d,f,j)
            -- Skip edge-on or folded quads. The route line stays visible.
            local cross=(c-a)*(f-b)-(d-b)*(e-a)
            local other=(e-g)*(d-j)-(f-j)*(c-g)
            if r-l>.6 and u-t>.6 and cross*other>0 then
                if cross<0 then c,d,e,f=e,f,c,d end
                n=n+1
                local face=pool[n] or layer:CreateTexture(nil,"BORDER")
                pool[n]=face
                face:ClearAllPoints();face:SetSize(r-l,u-t);face:SetPoint("TOPLEFT",l,-t)
                local light=math.max(.45,math.min(1.25,.87+(z-m)*.09))
                face:SetColorTexture(.42*light,.65*light,.69*light,.68)
                face:SetVertexOffset(v.UpperLeft,a-l,t-b)
                face:SetVertexOffset(v.UpperRight,c-r,t-d)
                face:SetVertexOffset(v.LowerLeft,e-l,u-f)
                face:SetVertexOffset(v.LowerRight,g-r,u-j)
                face:Show()
            end
        end
    end
    for i=n+1,#pool do pool[i]:Hide() end
end
local movePlayer
local function paintStack(panel,d,pages,choose,width,height,selected,lookup,turning)
    local _,mesh=ns.Forever.Floor(selected.floor or selected.id)
    local viewport=U.New("ScrollFrame",panel,nil,"stackViewport")
    viewport:SetPoint("TOPLEFT",12,-48);viewport:SetSize(width,height)
    viewport:EnableMouse(true);viewport:EnableMouseWheel(true)
    local canvas=U.New("Frame",viewport,nil,"floorStackCanvas")
    local zoom=V.stackZoom or 1
    local vw,vh=width,height
    width,height=width*zoom,height*zoom
    canvas:SetSize(width,height);viewport:SetScrollChild(canvas);canvas:SetPoint("TOPLEFT")
    canvas.probe=canvas.probe or canvas:CreateTexture()
    local rotate=canvas.probe.SetVertexOffset and Enum and Enum.VertexIndex
    local yaw=math.rad(rotate and (V.yaw or 18) or 0)
    local degrees=V.pitch or 40
    local pitch=math.rad(degrees)
    local tilt,lift=math.sin(pitch),math.cos(pitch)
    -- Project north with the same rotation and pitch as the floor tiles.
    local compass=U.New("Frame",panel,nil,"floorCompass")
    compass:SetPoint("TOPRIGHT",panel,"TOPRIGHT",-16,-52);compass:SetSize(62,62)
    compass:SetFrameLevel(viewport:GetFrameLevel()+360)
    local northAngle=yaw+math.rad(rotate and 0 or ns.Data.floorNorth[selected.floor or selected.id] or 0)
    local nx,ny=math.sin(northAngle),math.cos(northAngle)*tilt
    local norm=math.sqrt(nx*nx+ny*ny)
    nx,ny=nx/norm,ny/norm
    if compass.CreateLine then
        local needle=compass.needle or compass:CreateLine(nil,"ARTWORK")
        compass.needle=needle
        needle:SetThickness(3);needle:SetColorTexture(1,.78,.32,1)
        needle:SetStartPoint("CENTER",compass,-nx*10,-ny*10)
        needle:SetEndPoint("CENTER",compass,nx*15,ny*15)
        needle:Show()
    end
    local north=U.Label(compass,"N",0,0,20,"GameFontNormal")
    north:ClearAllPoints();north:SetPoint("CENTER",compass,"CENTER",nx*24,ny*24)
    north:SetJustifyH("CENTER")
    -- The native group orders levels. On picture maps, walk only explicit
    -- stair links. A route can revisit a floor or branch into parallel wings.
    local level={[selected]=0}
    local layers={selected}
    local function place(page,z)
        if not page or level[page] then return end
        level[page]=z
        layers[#layers+1]=page
    end
    if selected.mapGroup and selected.heightIndex then
        local indices,seen={},{}
        for _,page in ipairs(pages) do
            local h=page.heightIndex
            if page.mapGroup==selected.mapGroup and h and not seen[h] then
                seen[h]=true;indices[#indices+1]=h
            end
        end
        table.sort(indices)
        for i,h in ipairs(indices) do seen[h]=i end
        for _,page in ipairs(pages) do
            if page.mapGroup==selected.mapGroup and page.heightIndex and #indices>1 then
                place(page,seen[page.heightIndex]-seen[selected.heightIndex])
            end
        end
    end
    local cursor=1
    while cursor<=#layers do
        local page=layers[cursor]
        cursor=cursor+1
        for _,door in ipairs(page.notes) do
            if door.to and (door.label=="^" or door.label=="v") then
                place(lookup[door.to],level[page]+(door.label=="^" and 1 or -1))
            end
        end
        if page==lookup[1029591] then place(lookup[1029592],level[page]-1)
        elseif page==lookup[1029592] then place(lookup[1029591],level[page]+1) end
    end
    table.sort(layers,function(a,b)
        if level[a]==level[b] then return a.listIndex<b.listIndex end
        return level[a]<level[b]
    end)
    local multiple=#layers>1
    if V.layers==false then layers={selected};level={[selected]=0} end
    local gap=V.spread and 690 or (#layers>3 and 305 or 435)
    local first,last=1,#layers
    local transforms={}
    local origin=ns.Data.floorFrames[selected.floor or selected.id]
    local cyaw,syaw=math.cos(yaw),math.sin(yaw)
    for i=first,last do
        local page=layers[i]
        local angle=yaw-math.rad(rotate and ns.Data.floorNorth[page.floor or page.id] or 0)
        local frame=ns.Data.floorFrames[page.floor or page.id]
        local dx,dy,ratio=0,0,1
        if origin and frame and (rotate or (not ns.Data.floorNorth[page.floor or page.id]
            and not ns.Data.floorNorth[selected.floor or selected.id])) then
            dx,dy=(frame[1]-origin[1])/origin[3],(frame[2]-origin[2])/origin[3]
            ratio=frame[3]/origin[3]
        end
        transforms[page]={math.cos(angle)*ratio,math.sin(angle)*ratio,
            dx*cyaw-dy*syaw,dx*syaw+dy*cyaw,ratio}
    end
    local function rotated(page,x,y,z)
        local tr=transforms[page]
        local c,s=tr[1],tr[2]
        local dx,dy=(x-.5)*1002,(y-.5)*668
        local up=level[page]*gap+(z or 0)*tr[5]
        return dx*c-dy*s+tr[3],(dx*s+dy*c+tr[4])*tilt-up*lift
    end
    local function details(page) return page.notes end
    -- Fit the rotated tiles and stops, excluding unused atlas margins.
    local tilesByPage={}
    local x0,y0,x1,y1=math.huge,math.huge,-math.huge,-math.huge
    local function include(page,x,y,z)
        local u,v=rotated(page,x,y,z)
        x0,y0=math.min(x0,u),math.min(y0,v)
        x1,y1=math.max(x1,u),math.max(y1,v)
    end
    for i=first,last do
        local page=layers[i]
        local tiles=floorTiles(page) or {}
        tilesByPage[page]=tiles
        if #tiles==0 then
            include(page,0,0);include(page,1,0);include(page,1,1);include(page,0,1)
        end
        for _,t in ipairs(tiles) do
            local l,r=t[2]/1002,(t[2]+t[4])/1002
            local a,b=t[3]/668,(t[3]+t[5])/668
            include(page,l,a);include(page,l,b);include(page,r,a);include(page,r,b)
        end
        for _,p in ipairs(details(page)) do if p.x and p.y then include(page,p.x,p.y) end end
        for _,p in ipairs(bossMapPins(d,page)) do include(page,p.x,p.y) end
        for _,path in ipairs(floorRoutes(page) or {}) do
            for j=1,#path-1,2 do include(page,path[j],path[j+1],path.heights and path.heights[j]) end
        end
    end
    local scale=math.min((width-64)/math.max(1,x1-x0),(height-54)/math.max(1,y1-y0))
    local function project(page,x,y,z)
        local u,v=rotated(page,x,y,z)
        return width/2+scale*(u-(x0+x1)/2),height/2+scale*(v-(y0+y1)/2)
    end
    local function pan(x,y)
        V.stackX=math.max(0,math.min(width-vw,x))
        V.stackY=math.max(0,math.min(height-vh,y))
        viewport:SetHorizontalScroll(V.stackX);viewport:SetVerticalScroll(V.stackY)
    end
    viewport:UpdateScrollChildRect()
    if V.stackFloor~=selected.id then V.stackX=nil;V.stackY=nil;V.stackFloor=selected.id end
    local cx,cy=project(selected,.5,.5)
    if V.stackFocus then
        local part=V.trace
        if part and V.stackFocus==part.center then
            -- Re-fit in camera space so an elevated bend stays in view after a turn.
            local l,r,t,b=math.huge,-math.huge,math.huge,-math.huge
            tracePoints(part,function(x,y,z)
                local u,v=project(selected,x,y,z)
                l,r,t,b=math.min(l,u),math.max(r,u),math.min(t,v),math.max(b,v)
            end)
            cx,cy=(l+r)/2,(t+b)/2
        else
            cx,cy=project(selected,V.stackFocus.x,V.stackFocus.y,V.stackFocus.z or routeHeight(floorRoutes(selected),V.stackFocus,mesh))
        end
        V.stackFocus=nil;V.stackX=nil;V.stackY=nil
    end
    pan(V.stackX or cx-vw/2,V.stackY or cy-vh/2)
    -- Invert the selected plane at the viewport center once per gesture.
    -- A nearby elevated route supplies the pivot height on ramps and bridges.
    local function viewCenter()
        if zoom<=1 then return end
        local px,py=V.stackX+vw/2,V.stackY+vh/2
        local z,limit=0,32*32
        for _,path in ipairs(floorRoutes(selected) or {}) do
            if path.heights then
                for i=1,#path-1,2 do
                    local u,v=project(selected,path[i],path[i+1],path.heights[i])
                    local dist=(u-px)^2+(v-py)^2
                    if dist<limit then z,limit=path.heights[i] or 0,dist end
                end
            end
        end
        local ox,oy=project(selected,.5,.5,z)
        local dx,dy=(px-ox)/scale,(py-oy)/(scale*tilt)
        local c,s=transforms[selected][1],transforms[selected][2]
        return {x=.5+(dx*c+dy*s)/1002,y=.5+(dy*c-dx*s)/668,z=z}
    end
    viewport:SetScript("OnMouseDown",function(self,button)
        if button=="MiddleButton" then
            V.stackZoom=1;V.stackX=nil;V.stackY=nil;V.stackFocus=nil;V.trace=nil
            M.Render();return
        end
        if button=="RightButton" and rotate then
            local pivot=viewCenter()
            local x,y=GetCursorPosition()
            local unit=self:GetEffectiveScale()
            local elapsed=0
            panel:SetScript("OnUpdate",function(host,dt)
                local released=not IsMouseButtonDown("RightButton")
                elapsed=elapsed+dt
                if elapsed<.045 and not released then return end
                elapsed=0
                if released then host:SetScript("OnUpdate",nil) end
                local u,v=GetCursorPosition()
                local turn=(math.deg(yaw)+(u-x)*.38/unit)%360
                local angle=math.max(15,math.min(82,degrees+(v-y)*.28/unit))
                if not released and V.yaw==turn and V.pitch==angle then return end
                V.yaw=turn;V.pitch=angle
                V.stackFocus=pivot
                -- Recycle only the scene, keeping the journal and rail in place.
                U.Release(host)
                paintStack(host,d,pages,choose,vw,vh,selected,lookup,not released)
            end)
            return
        end
        if button~="LeftButton" or zoom<=1 then return end
        local x,y=GetCursorPosition()
        local sx,sy,unit=V.stackX,V.stackY,self:GetEffectiveScale()
        self:SetScript("OnUpdate",function(frame)
            if not IsMouseButtonDown("LeftButton") then frame:SetScript("OnUpdate",nil);return end
            local u,v=GetCursorPosition()
            pan(sx+(x-u)/unit,sy+(v-y)/unit)
        end)
    end)
    viewport:SetScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    local function uniqueDoor(page,target)
        local door
        for _,p in ipairs(details(page)) do
            if p.to and lookup[p.to]==target then
                if door then return end
                door=p
            end
        end
        return door
    end
    local links=U.New("Frame",canvas,nil,"floorLinks")
    if mesh and rotate then
        local toggle=U.Button(panel,V.relief==false and "Relief off" or "Relief on",88,function()
            V.relief=V.relief==false;M.Render()
        end,"reliefToggle")
        toggle:SetPoint("TOPRIGHT",-176,-10)
        U.Tooltip(toggle,"Floor relief",{"Blue surfaces show sampled terrain near routes. Gaps can include stairs, jumps or missing floor data."})
    end
    local front=canvas:GetFrameLevel()+(last-first+1)*5+1
    links:SetAllPoints();links:SetFrameLevel(front+5)
    links.lines=links.lines or {}
    local used=0
    for i=first,last do
        local page=layers[i]
        local active=page==selected
        local layer=U.New("Frame",canvas,nil,"stackArt")
        layer:SetAllPoints();layer:SetFrameLevel(active and front or canvas:GetFrameLevel()+(i-first)*5+1)
        layer:SetAlpha(active and 1 or .57)
        local function xy(x,y,z) return project(page,x,y,z) end
        local painted=paintPlane(layer,tilesByPage[page],xy,active and 7*lift)
        if active and mesh and rotate and V.relief~=false and not turning then
            -- One pool across all floor indices. Rotation uses the lighter
            -- route view until release, then projects the terrain once.
            local surface=U.New("Frame",canvas,nil,"routeSurface")
            surface:SetAllPoints();surface:SetFrameLevel(front+1)
            reliefLayer(surface,mesh,xy,true)
        end
        local paths=floorRoutes(page)
        roomPlan(layer,page,xy,not painted,not active or not V.room,22*scale*lift)
        local pins=active and bossMapPins(d,page)
        if active then
            drawPaths(layer,paths,xy,false,true,pins)
        elseif V.routeVisit and V.routeVisit.route then
            local context={}
            for _,path in ipairs(paths or {}) do
                if not path.side and sameRun(path,V.routeVisit) then context[#context+1]=path end
            end
            if #context>0 then drawPaths(layer,context,xy,true,true) end
        end
        local _,mid=xy(.5,.5)
        if last>1 then
            local label=(active and "> " or "")..page.listIndex
            local tag=U.Button(panel,label,40,function() if not active then choose(page.id) end end,"planeIndex")
            tag:SetFrameLevel(links:GetFrameLevel()+1)
            tag:SetPoint("LEFT",panel,"TOPLEFT",14,-48-vh/2-(i-(last+1)/2)*math.min(31,(vh-12)/last))
            if active then tag:LockHighlight() end
            U.Tooltip(tag,page.name,{"Focus this floor or wing."})
        end
        if active then
            if not painted and not paths and #details(page)==0 and #pins==0 then
                U.Label(layer,"No mapped features for this floor.",width/2-125,-mid,260,"GameFontHighlight")
            end
            for ordinal,pin in ipairs(pins) do
                local cave=(page.floor or page.id)==1030651 and ordinal==2
                local x,y=xy(pin.x,pin.y,cave and -13.8*1.09 or routeHeight(paths,pin,mesh))
                local mark=U.New("Button",links,"BackdropTemplate","stackBoss")
                mark:SetSize(24,24);mark:SetPoint("CENTER",links,"TOPLEFT",x,-y)
                mark:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=9})
                if pin.cleared then mark:SetBackdropColor(.14,.16,.17,1);mark:SetAlpha(.65)
                elseif pin.upcoming or pin.index and pin.index==V.highlight then mark:SetBackdropColor(.72,.28,.02,1)
                else mark:SetBackdropColor(.1,.05,.02,1) end
                mark:SetBackdropBorderColor(1,.8,.31,1)
                local num=U.Label(mark,tostring(ordinal),0,0,24,"GameFontNormalSmall")
                num:ClearAllPoints();num:SetPoint("CENTER");num:SetJustifyH("CENTER")
                bossActions(mark,d,pin)
            end
            local occupied={}
            for _,p in ipairs(details(page)) do
                local target=p.to and lookup[p.to]
                if p.text and not target and p.x and p.y then
                    local x,y=xy(p.x,p.y,routeHeight(paths,p))
                    local caption=moveLabel(page,p)
                    local note=U.Button(links,caption,caption=="!" and 23 or 54,function() end,"stackNote")
                    note:SetPoint("CENTER",links,"TOPLEFT",x,-y)
                    U.Tooltip(note,"Route note",{p.text})
                end
                if target and target~=page then
                    local x,y=xy(p.x,p.y,routeHeight(paths,p))
                    occupied[#occupied+1]={x,y,target,onward(page,p,target)}
                    local direction=p.label=="v" and "Dn " or p.label=="^" and "Up " or "To "
                    local jump=U.Button(links,direction..target.listIndex,48,function() choose(target.id,onward(page,p,target),p) end,"planeJump")
                    jump:SetPoint("CENTER",links,"TOPLEFT",x,-y)
                    landingMark(links,jump,p)
                    U.Tooltip(jump,target.name,{"Follow this floor link."})
                    local other=uniqueDoor(target,page)
                    if other and uniqueDoor(page,target) and links.CreateLine and level[target] then
                        local u,v=project(target,other.x,other.y,routeHeight(floorRoutes(target),other))
                        if math.abs(u-x)+math.abs(v-y)>1 then
                            used=used+1
                            local line=links.lines[used] or links:CreateLine(nil,"OVERLAY")
                            links.lines[used]=line
                            line:SetStartPoint("TOPLEFT",links,x,-y);line:SetEndPoint("TOPLEFT",links,u,-v)
                            line:SetColorTexture(.42,1,.68,.95);line:SetThickness(2);line:Show()
                        end
                    end
                end
            end
            continuations(links,xy,paths,pages,page,choose,occupied)
            if tracksPlayer(page) then
                local marker=U.New("Frame",links,nil,"stackPlayer")
                marker:SetSize(23,23);marker:SetFrameLevel(links:GetFrameLevel()+10)
                marker.icon=marker.icon or marker:CreateTexture(nil,"OVERLAY")
                marker.icon:SetAllPoints();marker.icon:SetTexture("Interface\\Minimap\\Rotating-MinimapArrow")
                marker:EnableMouse(false);marker.map=page.id
                marker.rooms=details(page);marker.plane=xy
                marker.project=function(x,y,facing)
                    local u,v=xy(x,y,routeHeight(paths,{x=x,y=y},mesh))
                    local angle=northAngle-facing
                    return u,v,math.atan2(-math.sin(angle),math.cos(angle)*tilt)
                end
                V.player=marker;movePlayer()
            end
        end
    end
    for i=used+1,#links.lines do links.lines[i]:Hide() end
    local offset=12
    local function control(label,w,update)
        local button=U.Button(panel,label,w,function()
            update();V.stackX=nil;V.stackY=nil
            if V.trace then
                V.stackFocus=V.trace.center
            elseif selected.floor==1030651 and V.thanesStep==3 and (V.stackZoom or 1)>1 then
                V.stackFocus={x=.611,y=.51}
            end
            M.Render()
        end,"planeControl")
        button:SetPoint("BOTTOMLEFT",offset,10);offset=offset+w+4
        return button
    end
    if rotate then
        control("Turn left",74,function() V.yaw=(math.deg(yaw)-15)%360 end)
        control("Turn right",80,function() V.yaw=(math.deg(yaw)+15)%360 end)
    end
    control("Tilt -",54,function() V.pitch=math.max(15,degrees-10) end):SetEnabled(degrees>15)
    control("Tilt +",54,function() V.pitch=math.min(82,degrees+10) end):SetEnabled(degrees<82)
    if multiple then
        control(V.layers~=false and "One floor" or "All floors",90,function()
            V.layers=V.layers==false;V.stackZoom=1;V.trace=nil
        end)
        if V.layers~=false then control(V.spread and "Closer" or "Separate",78,function() V.spread=not V.spread end) end
    end
    control("Reset",64,function()
        V.trace=nil;V.stackFocus=nil;V.focusPoint=nil;V.zoom=1;V.panX=0;V.panY=0
        V.yaw=nil;V.pitch=nil;V.spread=nil;V.layers=nil
        V.stackZoom=nil;V.stackX=nil;V.stackY=nil
    end)
    if tracksPlayer(selected) then
        local find=control("Find me",72,function()
            local map,x,y=mapPosition(selected.id)
            if map==selected.id and x and y then
                V.trace=nil;V.room=nil;V.layers=false
                V.stackFocus={x=x,y=y};V.stackZoom=2.5
            elseif V.liveRoom then
                for _,room in ipairs(selected.notes) do
                    if room.room==V.liveRoom then
                        V.trace=nil;V.room=nil;V.layers=false
                        V.stackFocus=room;V.stackZoom=2
                        break
                    end
                end
            else
                ns.Message("No player position or unique room reported for this floor.")
            end
        end)
        U.Tooltip(find,"Find me",{"Center on the player arrow or the current room if only its name is known."})
    end
    local function magnify(delta)
        local nextZoom=math.max(1,math.min(6,zoom+delta))
        if nextZoom==zoom then return end
        V.stackX=(V.stackX+vw/2)*nextZoom/zoom-vw/2
        V.stackY=(V.stackY+vh/2)*nextZoom/zoom-vh/2
        V.stackZoom=nextZoom;M.Render()
    end
    local minus=U.Button(panel,"-",28,function() magnify(-.5) end,"stackZoom")
    minus:SetPoint("TOPRIGHT",-140,-10);minus:SetEnabled(zoom>1)
    local plus=U.Button(panel,"+",28,function() magnify(.5) end,"stackZoom")
    plus:SetPoint("TOPRIGHT",-106,-10);plus:SetEnabled(zoom<6)
    viewport:SetScript("OnMouseWheel",function(_,delta) magnify(delta*.5) end)
    U.Tooltip(plus,"Zoom in",{"Wheel to zoom. Drag to pan. Middle-click to fit."})
end
local function floorStack(panel,d,pages,choose,width,height,selected,lookup)
    local scene=U.New("Frame",panel,nil,"dungeonScene")
    scene._managed=true
    scene:SetAllPoints()
    scene:SetScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    paintStack(scene,d,pages,choose,width,height,selected,lookup)
end
-- Only identify a room if the native point is inside its oriented bounds.
local function currentRoom(marker,x,y)
    if not marker.plane or not marker.CreateLine then return end
    local best
    for _,p in ipairs(marker.rooms) do
        if x and p.room and not V.room and not V.liveRoom then
            local dx,dy=(x-p.x)*1002,(y-p.y)*668
            local c,s=math.cos(p.angle),math.sin(p.angle)
            if math.abs(dx*c+dy*s)<=p.w/2 and math.abs(dy*c-dx*s)<=p.h/2
                and (not best or p.w*p.h<best.w*best.h) then best=p end
        end
    end
    local p=best
    marker.bounds=marker.bounds or {}
    for _,edge in ipairs(marker.bounds) do edge:Hide() end
    if not p then return end
    local c,s=math.cos(p.angle),math.sin(p.angle)
    local a,b
    for i=0,4 do
        local dx=(i%4==0 or i%4==3) and -p.w/2 or p.w/2
        local dy=i%4<2 and -p.h/2 or p.h/2
        local u,v=marker.plane(p.x+(dx*c-dy*s)/1002,p.y+(dx*s+dy*c)/668)
        if a then
            local line=marker.bounds[i] or marker:CreateLine(nil,"BACKGROUND")
            marker.bounds[i]=line
            line:SetStartPoint("TOPLEFT",marker:GetParent(),a,-b)
            line:SetEndPoint("TOPLEFT",marker:GetParent(),u,-v)
            line:SetThickness(2);line:SetColorTexture(1,.73,.12,.95);line:Show()
        end
        a,b=u,v
    end
end
-- No retained position when the client stops providing a usable sample.
movePlayer=function()
    local marker=V.player
    if not marker or not marker:IsVisible() then return end
    local map,x,y,picture=mapPosition(marker.map)
    local area=marker.area
    if map==marker.map and type(x)=="number" and type(y)=="number" and x>=0 and x<=1 and y>=0 and y<=1 then
        marker:ClearAllPoints()
        local facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing(),0) or 0
        local px,py
        if marker.project then px,py,facing=marker.project(x,y,facing)
        else
            px,py=area.x+x*area.width,area.y+y*area.height
            if picture then facing=facing-math.rad(ns.Data.floorNorth[picture] or 0) end
        end
        marker:SetPoint("CENTER",marker:GetParent(),"TOPLEFT",px,-py)
        marker.icon:SetRotation(facing)
        marker.icon:Show()
        currentRoom(marker,x,y)
    else
        marker.icon:Hide()
        currentRoom(marker)
        if map and map~=marker.map then
            V.player=nil;M.QueueJournalRefresh();return
        end
    end
    ns.After("instanceMapPlayer",movePlayer,.2)
end
-- Each button is a visit, not a floor. A return to an earlier map gets
-- its own button, path and history position.
local function itinerary(panel,width,steps,active,choose)
    local count=#steps
    local shown=math.min(count,math.max(2,math.min(5,math.floor(width/146))))
    local first=math.max(1,math.min(count-shown+1,active-math.floor(shown/2)))
    local w=math.floor((width-8*(shown-1))/shown)
    for i=first,first+shown-1 do
        local step=steps[i]
        local b=U.Button(panel,"",w,function() choose(step.page.id,step.path) end,"routeStep")
        b:SetHeight(39);b:SetPoint("BOTTOMLEFT",12+(i-first)*(w+8),46)
        local stage=i==active and "Viewing" or i==active+1 and "Next" or i==active-1 and "Previous" or "Step"
        local heading=U.Label(b,stage.." "..i.." / "..count,7,-5,w-14,"GameFontNormalSmall")
        heading:SetJustifyH("CENTER")
        local floor=U.Label(b,step.page.name,7,-19,w-14,"GameFontHighlightSmall")
        floor:SetMaxLines(1);floor:SetJustifyH("CENTER")
        if i==active then b:LockHighlight() end
        local hint="Open this route section."
        for j=1,i-1 do
            if steps[j].page==step.page then hint="Return visit. Open this section of the route.";break end
        end
        U.Tooltip(b,i..". "..step.page.name,{hint})
    end
end
local function mapView(d,top,height)
    V.mapPinCache={}
    V.player=nil
    if V.mapContext~=d.slug then
        V.highlight=nil;V.focusPoint=nil;V.trace=nil
        V.thanesStep=nil;V.routeVisit=nil;V.backVisit=nil;V.backFloor=nil;V.mapContext=d.slug;V.stack=nil;V.room=nil;V.pinStart=nil
        V.run=nil;V.layers=nil;V.landing=nil
        V.zoom=1;V.panX=0;V.panY=0;V.artChecked=false
        V.mapID=nil;V.mapChosen=false;V.stackZoom=nil;V.stackFloor=nil;V.stackFocus=nil
    end
    local pages=V.MapPages(d);local lookup,rows={},{}
    for index,page in ipairs(pages) do
        prepareRun(page)
        lookup[page.id]=page;page.listIndex=index
        if page.floor then lookup[page.floor]=page end
        rows[#rows+1]={value=page.id,label=index..". "..page.name,subtitle=page.id==V.mapFloor and "Your current floor" or nil,
            icon="Interface\\Icons\\INV_Misc_Map_01"}
    end
    local selected=lookup[V.mapID] or lookup[V.mapFloor] or pages[1]
    local focus,focusPin=V.targetBoss
    if focus then V.routeVisit=nil end
    if V.targetBoss then
        V.stack=nil;V.room=nil;V.pinStart=nil;V.mapChosen=false;V.zoom=1;V.panX=0;V.panY=0
        for _,page in ipairs(pages) do
            for _,pin in ipairs(bossMapPins(d,page)) do
                if pin.index==V.targetBoss then selected=page;focusPin=pin;V.mapChosen=true;V.stack=nil;break end
            end
            if V.mapChosen then break end
        end
        V.targetBoss=nil
    end
    if selected and not V.mapChosen and not V.artChecked then
        V.artChecked=true
        local current=selected.id==V.mapFloor
        local hasArt=selected.tiles or selected.route or ns.Data.floorDetails[selected.floor or selected.id] or type(selected.id)=="number" and U.MapArtwork(selected.id)
        if not hasArt or not current and #bossMapPins(d,selected)==0 then
            local firstWithArt
            for _,page in ipairs(pages) do
                if page.tiles or page.route or ns.Data.floorDetails[page.floor or page.id] or type(page.id)=="number" and U.MapArtwork(page.id) then
                    firstWithArt=firstWithArt or page
                    if #bossMapPins(d,page)>0 then firstWithArt=page;break end
                end
            end
            selected=firstWithArt or selected
        end
    end
    local visits,visit=routeVisits(pages,selected,focusPin)
    if not V.mapChosen and not V.mapFloor and not V.mapID and not focus and visits[1] then
        selected=visits[1].page
        visit=1
    end
    if V.routeVisit and (not visit or visits[visit].path~=V.routeVisit) then V.routeVisit=nil end
    if visit and not V.routeVisit then
        for _,v in ipairs(visits) do
            if v~=visits[visit] and sameRun(v.path,visits[visit].path) then
                V.routeVisit=visits[visit].path
                break
            end
        end
    end
    V.mapID=selected and selected.id
    local leftWidth=math.min(288,math.floor(M.width*.26))
    local left=U.Panel(M.body,leftWidth,height,8,top,"dungeonFloors")
    local function chooseFloor(id,path,door)
        -- A stair can open a floor with multiple arrivals. Keep the
        -- adjacent guide visit even if the doorway and line end differ.
        if not path and visit and V.routeVisit and id~=V.mapID then
            for _,offset in ipairs({1,-1}) do
                local neighbor=visits[visit+offset]
                if neighbor and neighbor.page.id==id and sameRun(neighbor.path,V.routeVisit) then
                    path=neighbor.path
                    break
                end
            end
        end
        if not lookup[id] or id==V.mapID and path==V.routeVisit then return end
        V.landing=nil
        if type(door)=="table" and door.to and lookup[door.to]==lookup[id] then
            local count=0
            for _,other in ipairs(selected.notes) do
                if other.to and lookup[other.to]==lookup[id] then count=count+1 end
            end
            if count==1 then
                for _,other in ipairs(lookup[id].notes) do
                    if other.to and lookup[other.to]==selected then
                        if V.landing then V.landing=nil;break end
                        V.landing=other
                    end
                end
            end
        end
        V.backFloor=V.mapID;V.backVisit=V.routeVisit
        V.routeVisit=path;V.focusPoint=nil;V.targetBoss=nil;V.trace=nil
        V.stackFocus=nil;V.stackX=nil;V.stackY=nil
        if path and #path>=4 then
            local fromEnd=visit and sameRun(visits[visit].path,path) and visits[visit].path.first>=path.last
            local i=fromEnd and #path-1 or 1
            V.stackFocus={x=path[i],y=path[i+1]}
        end
        if V.landing then V.stackFocus=V.landing;V.focusPoint=V.landing end
        V.mapID=id;V.mapChosen=true;V.zoom=1;V.stackZoom=1;V.panX=0;V.panY=0;V.room=nil;V.pinStart=nil;M.Render()
    end
    if V.lastFloor~=V.mapID then V.room=nil;V.pinStart=nil;V.highlight=nil;V.lastFloor=V.mapID end
    if focus then
        V.trace=nil;V.highlight=focus
        if selected and selected.floor==1030651 then
            V.thanesStep=nil
            for i,pin in ipairs(bossMapPins(d,selected)) do
                if pin.index==focus and thanesSteps[i] then
                    V.thanesStep=i
                    if i==3 then focusPassage() end
                    break
                end
            end
        end
    end
    local pins=selected and bossMapPins(d,selected) or {}
    if selected then mapRail(d,left,pages,rows,selected,chooseFloor,pins,focus,(V.backFloor~=V.mapID or V.backVisit~=V.routeVisit) and lookup[V.backFloor] or nil,visits,visit)
    else U.Label(left,d.name,12,-12,leftWidth-24,"GameFontNormal") end
    local panel=U.Panel(M.body,M.width-leftWidth-24,height,leftWidth+16,top,"dungeonMapPanel")
    local stacked=V.stack==d.slug and selected
    local title=selected and selected.name or d.name
    local steps,step={},nil
    if V.routeVisit then
        for i,v in ipairs(visits) do
            if sameRun(v.path,V.routeVisit) then
                steps[#steps+1]=v
                if i==visit then step=#steps end
            end
        end
        if step then title="Step "..step.." of "..#steps.."  -  "..title end
    end
    if selected and selected.id==V.mapFloor and V.liveRoom and V.liveRoom~=selected.name then
        title=title.."  -  "..V.liveRoom
    end
    if stacked then title="3D  -  "..title end
    local heading=U.Label(panel,title,16,-14,panel:GetWidth()-(stacked and 290 or 275),"GameFontNormal")
    heading:SetMaxLines(1)
    local vw,vh=panel:GetWidth()-24,height-97
    if step and #steps>1 then
        itinerary(panel,vw,steps,step,chooseFloor)
        vh=vh-45
    end
    if selected then
        local button=U.Button(panel,stacked and "2D" or "3D",78,function()
            V.stack=not stacked and d.slug or nil
            if V.trace then V.stackFocus=V.trace.center;V.focusPoint=V.trace.center end
            if selected.floor==1030651 and V.thanesStep==3 then focusPassage() end
            M.Render()
        end)
        button:SetPoint("TOPRIGHT",stacked and -14 or -145,-10)
        U.Tooltip(button,"Floor view",{"Use the numbered steps to follow the route. Use the floor menu to browse independently.",
            selected.floor==1030651 and "Choose 1 for the west corridor and Ghostly Attendant. Choose 3 for the climb to Plunder."
                or "Gold follows the main route. Blue shows side trips. Green joins paired entrances.",
            "Right-drag to rotate and tilt. Wheel to zoom. Middle-click to fit. Floor spacing is schematic."})
    end
    if stacked then
        floorStack(panel,d,pages,chooseFloor,vw,vh,selected,lookup)
        M.y=top-height-8
        return
    end
    local function zoom(delta,x,y)
        local old=V.zoom or 1
        local new=math.max(1,math.min(3,old+delta))
        if new==old then return end
        x,y=x or vw/2,y or vh/2
        V.panX=math.max(0,math.min(vw*(new-1),((V.panX or 0)+x)*new/old-x))
        V.panY=math.max(0,math.min(vh*(new-1),((V.panY or 0)+y)*new/old-y))
        V.zoom=new;M.Render()
    end
    local minus=U.Button(panel,"-",28,function() zoom(-.25) end);minus:SetPoint("TOPRIGHT",-111,-10)
    local plus=U.Button(panel,"+",28,function() zoom(.25) end);plus:SetPoint("TOPRIGHT",-77,-10)
    local fit=U.Button(panel,"Fit",55,function()
        V.trace=nil;V.stackFocus=nil;V.stackZoom=1;V.stackX=nil;V.stackY=nil
        V.focusPoint=nil;V.zoom=1;V.panX=0;V.panY=0;M.Render()
    end)
    fit:SetPoint("TOPRIGHT",-16,-10)
    local viewport=U.New("ScrollFrame",panel,nil,"dungeonMapViewport")
    viewport:SetPoint("TOPLEFT",12,-47);viewport:SetPoint("BOTTOMRIGHT",-12,50)
    viewport:EnableMouse(true);viewport:EnableMouseWheel(false)
    local factor=V.zoom or 1
    if selected then
        if type(selected.id)=="number" and not V.preloaded[selected.id] then
            V.preloaded[selected.id]=true;ns.API.Call("C_Map","RequestPreloadMap",selected.id)
            for attempt=1,2 do local expected=selected.id
                C_Timer.After(attempt*.4,function()
                    if U.main and U.main:IsShown() and M.tab=="Adventure" and M.sub=="Dungeons"
                        and V.dungeon==d.slug and V.tab=="map" and V.mapID==expected then
                        V.maps[d.slug]=nil;M.Render()
                    end
                end)
            end
        end
        local art
        if selected.tiles then
            art=clientTiles(viewport,selected.tiles,vw*factor,vh*factor)
            if not art.mapArea then art:Hide();art=routeSketch(viewport,selected,vw*factor,vh*factor) end
        elseif type(selected.id)=="number" and U.MapArtwork(selected.id) then art=U.LocationMap(viewport,selected.id,vw*factor,vh*factor)
        else art=routeSketch(viewport,selected,vw*factor,vh*factor) end
        art:ClearAllPoints();viewport:SetScrollChild(art);art:SetPoint("TOPLEFT",0,0)
        local area=art.mapArea
        if V.focusPoint and area then
            V.panX=area.x+V.focusPoint.x*area.width-vw/2
            V.panY=area.y+V.focusPoint.y*area.height-vh/2
        end
        V.focusPoint=nil
        local paths=floorRoutes(selected)
        local links={}
        if area then
            roomPlan(art,selected,function(x,y) return area.x+x*area.width,area.y+y*area.height end,art.schematic)
            links=markers(art,selected,area,lookup,chooseFloor)
        end
        if area and paths then
            drawPaths(art,paths,function(x,y) return area.x+x*area.width,area.y+y*area.height end,false,false,pins)
            continuations(art,function(x,y)
                return area.x+math.max(32,math.min(area.width-32,x*area.width)),
                    area.y+math.max(16,math.min(area.height-16,y*area.height))
            end,paths,pages,selected,chooseFloor,links)
            U.Tooltip(fit,"Fit route",{selected.floor==1030651 and "Gold follows the client floor geometry. Patrols can move."
                or "Gold follows the approximate main route, blue marks side trips.","Start and Resume mark the direction of travel."})
        end
        if area and tracksPlayer(selected) then
            local marker=U.New("Frame",art,nil,"dungeonPlayer")
            marker:SetSize(20,20);marker:SetFrameLevel(art:GetFrameLevel()+10)
            marker.icon=marker.icon or marker:CreateTexture(nil,"OVERLAY")
            marker.icon:SetAllPoints();marker.icon:SetTexture("Interface\\Minimap\\Rotating-MinimapArrow")
            marker:EnableMouse(false);marker.map=selected.id;marker.area=area
            marker:SetPoint("CENTER");marker.icon:Hide();V.player=marker
            ns.After("instanceMapPlayer",movePlayer,0)
        end
        if area then
            for ordinal,boss in ipairs(pins) do
                local pin=U.New("Button",art,"BackdropTemplate","bossNumber")
                pin:SetSize(23,23);pin:SetFrameLevel(art:GetFrameLevel()+6)
                pin:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=9})
                if boss.cleared then pin:SetBackdropColor(.14,.16,.17,1);pin:SetAlpha(.65)
                elseif boss.upcoming or boss.index and V.highlight==boss.index then pin:SetBackdropColor(.71,.31,.04,1)
                else pin:SetBackdropColor(.12,.055,.02,.98) end
                if boss.kind=="rare" then pin:SetBackdropBorderColor(.86,.62,1,1)
                elseif boss.kind=="optional" then pin:SetBackdropBorderColor(.35,.85,1,1)
                else pin:SetBackdropBorderColor(1,.8,.31,1) end
                local num=U.Label(pin,tostring(ordinal),0,0,23,"GameFontNormalSmall")
                num:ClearAllPoints();num:SetPoint("CENTER");num:SetJustifyH("CENTER")
                pin:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
                bossActions(pin,d,boss)
                pin:SetPoint("CENTER",art,"TOPLEFT",area.x+boss.x*area.width,-area.y-boss.y*area.height)
            end
        end
        if art.schematic and area then U.Label(art,"Approximate room layout",12,-10,vw-30,"GameFontHighlightSmall") end
        viewport:SetHorizontalScroll(math.max(0,math.min(V.panX or 0,vw*(factor-1))))
        viewport:SetVerticalScroll(math.max(0,math.min(V.panY or 0,vh*(factor-1))))
        viewport:SetScript("OnMouseDown",function(self,button)
            if button~="LeftButton" or (V.zoom or 1)<=1 then return end
            local x,y=GetCursorPosition();local sx,sy=self:GetHorizontalScroll(),self:GetVerticalScroll();local scale=self:GetEffectiveScale()
            self:SetScript("OnUpdate",function(frame)
                if not IsMouseButtonDown("LeftButton") then frame:SetScript("OnUpdate",nil);return end
                local cx,cy=GetCursorPosition()
                V.panX=math.max(0,math.min(vw*((V.zoom or 1)-1),sx+(x-cx)/scale))
                V.panY=math.max(0,math.min(vh*((V.zoom or 1)-1),sy+(cy-y)/scale))
                frame:SetHorizontalScroll(V.panX);frame:SetVerticalScroll(V.panY)
            end)
        end)
        viewport:SetScript("OnMouseUp",function(self) self:SetScript("OnUpdate",nil) end)
        viewport:SetScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
        if #pages>1 then
            local caption="Floor "..selected.listIndex.." / "..#pages
            if V.routeVisit then caption=caption.."   -   Showing one route section" end
            U.Label(panel,caption,14,-height+30,panel:GetWidth()-315,"GameFontHighlightSmall")
        elseif type(selected.id)=="number" and not selected.tiles then
            local open=U.Button(panel,"Open full map",155,function()
                if not ns.API.OpenMap(selected.id) then ns.Message("The client could not open this dungeon map.") end
            end)
            open:SetPoint("BOTTOMLEFT",14,12)
        elseif art.schematic and area then
            U.Label(panel,"Room bounds and routes are approximate",16,-height+30,
                panel:GetWidth()-190,"GameFontHighlightSmall")
        end
    else
        minus:Disable();plus:Disable();fit:Disable()
        local entrance=d.entrance
        if entrance and entrance.map then
            local art=U.LocationMap(viewport,entrance.map,vw,vh,entrance)
            art:ClearAllPoints();viewport:SetScrollChild(art);art:SetPoint("TOPLEFT",0,0)
            U.Label(panel,"Entrance map · interior preview unavailable",16,-height+37,panel:GetWidth()-36,"GameFontHighlightSmall")
        else
            U.Label(panel,"No interior preview or entrance map is available.",18,-65,panel:GetWidth()-36,"GameFontHighlight")
        end
        if type(V.mapFloor)=="number" then
            local currentMap=V.mapFloor
            local open=U.Button(panel,"Open current map",155,function()
                if not ns.API.OpenMap(currentMap) then ns.Message("The client could not open the current map.") end
            end)
            open:SetPoint("BOTTOMLEFT",14,12)
        end
    end
    if #(d.encounters or {})>0 then
        local bosses=U.Button(panel,"Boss loot",105,function(self)
            local choices={}
            for index,boss in ipairs(d.encounters) do
                local bossIndex=index
                choices[#choices+1]={index..". "..boss.name,function()
                    showLoot(d,bossIndex)
                end}
            end
            ns.QuestWorkspace.Menu(self,choices,285)
        end)
        bosses:SetPoint("BOTTOMRIGHT",d.entrance and d.kind~="raid" and -178 or -14,12)
    end
    if d.entrance and d.kind~="raid" then local entrance=U.Button(panel,"Entrance area",155,function() C.Map(d.entrance) end);entrance:SetPoint("BOTTOMRIGHT",-14,12) end
    M.y=top-height-8
end
-- Retained journal callers use the same interior-first map surface too.
M.InstanceMap=mapView
local function refreshFloor()
    if not U.main or not U.main:IsShown() then return end
    if M.tab=="Adventure" and M.sub=="Dungeons" and V.dungeon and V.tab=="map"
        or M.tab=="Raids" and M.raidTab=="map" then M.QueueJournalRefresh() end
end
ns.On("ZONE_CHANGED",refreshFloor)
ns.On("ENCOUNTER_END",refreshFloor)
ns.On("ZONE_CHANGED_INDOORS",refreshFloor)
ns.On("ZONE_CHANGED_NEW_AREA",refreshFloor)
function M.DungeonMap(d,height)
    V.dungeon=d.slug;V.tab="map"
    mapView(d,M.y,height or math.max(200,M.scroll:GetHeight()+M.y-32))
end
-- Keep the journal order independent of live completion state. Group linked
-- quests first, then number by dependency depth so parallel branches can
-- share a step. Only count quests listed for this dungeon.
local function questOrder(lookup)
    local edges,previous,depth,visiting={},{},{},{}
    for id in pairs(lookup) do edges[id]={};previous[id]={} end
    for id,q in pairs(lookup) do
        local all,any,parent=prerequisites(q)
        for _,list in ipairs({all,any,{parent}}) do
            for _,pre in ipairs(list) do
                if lookup[pre] and pre~=id then
                    edges[id][pre]=true;edges[pre][id]=true;previous[id][pre]=true
                end
            end
        end
    end
    local function rank(id)
        if depth[id] then return depth[id] end
        if visiting[id] then return 0 end
        visiting[id]=true
        local step=1
        for pre in pairs(previous[id]) do step=math.max(step,rank(pre)+1) end
        visiting[id]=nil;depth[id]=step
        return step
    end
    local function before(a,b)
        if depth[a]~=depth[b] then return depth[a]<depth[b] end
        local x,y=lookup[a],lookup[b]
        if (x.req or 0)~=(y.req or 0) then return (x.req or 0)<(y.req or 0) end
        if x.title~=y.title then return x.title<y.title end
        return a<b
    end
    local groups,seen={},{}
    local function collect(id,group)
        if seen[id] then return end
        seen[id]=true;group[#group+1]=id
        rank(id)
        for nextID in pairs(edges[id]) do collect(nextID,group) end
    end
    for id in pairs(lookup) do
        if not seen[id] then
            local group={}
            collect(id,group);table.sort(group,before)
            groups[#groups+1]=group
        end
    end
    table.sort(groups,function(a,b)
        if (#a>1)~=(#b>1) then return #a>1 end
        return before(a[1],b[1])
    end)
    return groups,depth
end
local function questView(d,left,right)
    local rows,lookup,labels={},{},{}
    local states,reasons={},{}
    local filter=V.questFilter or "character"
    for _,q in ipairs(d.questSource or {}) do if not q.classic then
        local state,reason=questState(q)
        lookup[q.id]=q;states[q.id]=state;reasons[q.id]=reason
    end end
    if V.reveal and states[V.quest] and (states[V.quest]==6 or filter=="ready" and states[V.quest]>3) then
        V.questFilter="all";filter="all"
    end
    local groups,depth=questOrder(lookup)
    local single=0
    for number,group in ipairs(groups) do
        local chain=#group>1
        local heading=chain and ("Chain "..number.." - "..lookup[group[#group]].title) or "Other quests"
        for _,id in ipairs(group) do
            local q,state=lookup[id],states[id]
            if not chain then single=single+1 end
            if filter=="all" or filter=="ready" and state<=3 or filter=="character" and state<6 then
                local badges,restrictions=questBadges(q)
                local subtitle=questGroups[state].name
                if restrictions~="" then subtitle=subtitle.." - "..restrictions end
                if reasons[id] then subtitle=subtitle.." - "..reasons[id] end
                local prefix=chain and ("Step "..depth[id].." of "..depth[group[#group]]) or ("Quest "..single)
                labels[id]=prefix.." - "..q.title
                rows[#rows+1]={value=id,label=labels[id],badges=badges,subtitle=subtitle,section=heading,icon=questGroups[state].icon}
            end
        end
    end
    local q=rows[1] and lookup[rows[1].value]
    for _,row in ipairs(rows) do if row.value==V.quest then q=lookup[row.value];break end end
    V.quest=q and q.id
    local filters=U.Options(left,{{value="character",label="For you"},{value="ready",label="Do now"},{value="all",label="All"}},filter,left:GetWidth()-24,function(value)
        V.questFilter=value;V.quest=nil;left.scroll:SetVerticalScroll(0);M.Render()
    end,3)
    filters:SetPoint("TOPLEFT",12,-10)
    left.scroll:SetPoint("TOPLEFT",12,-filters:GetHeight()-17)
    C.JournalList(left,rows,V.quest,function(id) V.quest=id;M.Render() end,V.reveal)
    V.reveal=nil
    C.Read(right,function()
        if not q then
            M.Line(filter=="all" and "No sourced Forever quests for this dungeon." or "No quests match this filter.")
            return
        end
        local state=states[q.id]
        M.Line(labels[q.id],"GameFontNormalLarge")
        local badges,restrictions=questBadges(q)
        if restrictions~="" then
            local strip=U.New("Frame",M.body,nil,"questRestrictionIcons")
            strip:SetPoint("TOPLEFT",8,M.y)
            strip:SetSize(M.width-16,C.Badges(strip,badges,0,0,M.width-16))
            M.y=M.y-strip:GetHeight()
            M.Line(restrictions,"GameFontHighlightSmall")
        end
        M.Line(questGroups[state].name..(q.req and " · Level "..q.req.." required" or ""),"GameFontHighlightSmall")
        if reasons[q.id] and (state==4 or state==6) then M.Line(reasons[q.id],"GameFontHighlightSmall") end
        if state==1 then questLocation("Turn-in",q.turnIn,q.turnInAt,"Show turn-in") end
        local all,any,parent=prerequisites(q)
        if state==3 or state==4 then
            local function showRequirement(id)
                local previous=lookup[id]
                local title=labels[id] or previous and previous.title or ns.Safe(ns.API.Call("C_QuestLog","GetTitleForQuestID",id)) or ns.QuestSupplies.Name(id)
                local progress=ns.Journey.QuestDone(id) and "Completed" or ns.Journey.OnQuest(id) and "In quest log" or "Required"
                M.Line(title.." · "..progress)
                if previous and previous.id~=q.id then
                    M.Action("Open prerequisite",function() M.OpenPage("Dungeons",function() V.quest=id;V.reveal=true end) end,155)
                end
            end
            if parent then section("Must be in your quest log");showRequirement(parent) end
            if #all>0 then section("Complete before pickup");for _,id in ipairs(all) do showRequirement(id) end end
            if #any>0 then section("Complete any one");for _,id in ipairs(any) do showRequirement(id) end end
        end
        if state==3 or state==4 then questLocation("Pickup",q.from,q.startAt,"Show pickup") end
        section("Dungeon objectives")
        local shown=false
        if state==1 or state==2 then
            local objectives=ns.API.Call("C_QuestLog","GetQuestObjectives",q.id)
            for _,objective in ipairs(type(objectives)=="table" and objectives or {}) do
                local text=ns.Safe(objective.text)
                if type(text)=="string" and text~="" then
                    M.Line((ns.Safe(objective.finished)==true and "Completed · " or "")..text);shown=true
                end
            end
        end
        if not shown then M.Line(q.goal or "Objective details unavailable.") end
        if q.note and q.note~=q.goal then M.Line(q.note,"GameFontHighlightSmall") end
        if state~=1 then questLocation("Turn-in",q.turnIn,q.turnInAt,"Show turn-in") end
        local rewards={}
        for _,r in ipairs(q.choice or {}) do rewards[#rewards+1]={id=r.id,name=r.name,quest=q.id,dungeon=d.slug,source=d.name..": "..q.title,sourceKnown=true,foreverLive=true} end
        local listedFallback=#rewards==0
        local support=listedFallback and ns.Data.questSupport and ns.Data.questSupport.quests[q.id]
        local seen={}
        for _,id in ipairs(support and support.rewards or {}) do
            if type(id)=="number" and id>0 and not seen[id] then
                seen[id]=true
                rewards[#rewards+1]={id=id,quest=q.id,dungeon=d.slug,source="Quest reward reference · "..q.title,referenceOnly=true}
            end
        end
        if #rewards>0 then
            section((listedFallback or q.rewardLayoutUnknown) and "Listed rewards" or "Choose one reward")
            local inspectSource
            if not listedFallback and state~=6 and state~=5 then
                inspectSource=function(item) M.OpenGearCandidate(nil,item.id,item) end
            end
            C.ItemTiles(rewards,function(item) ns.ItemCompare.Show(item) end,inspectSource,states[q.id]~=6,
                ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec))
        end
    end,d.slug..":quest:"..tostring(V.quest))
    local actions={}
    if q then
        if states[q.id]~=6 and ns.Journey.OnQuest(q.id) then
            actions[#actions+1]={label="Open quest log",run=function() ns.QuestWorkspace.Details(q) end}
            local watched=ns.Safe(ns.API.Call("C_QuestLog","GetQuestWatchType",q.id))~=nil
            actions[#actions+1]={label=watched and "Untrack quest" or "Track quest",run=function()
                if watched then ns.QuestWorkspace.Untrack(q)
                elseif C_QuestLog and C_QuestLog.AddQuestWatch then
                    ns.char.manuallyUntracked=ns.char.manuallyUntracked or {};ns.char.manuallyUntracked[q.id]=nil;C_QuestLog.AddQuestWatch(q.id)
                end
                ns.Emit("STATE_CHANGED")
            end}
        end
        if states[q.id]~=5 and states[q.id]~=6 and not ns.Journey.Speedrunning() then
            local included=ns.DungeonJourney.Included(d.slug,q.id)
            actions[#actions+1]={label=included and "Leave out of Journey" or "Include in Journey",run=function()
                ns.DungeonJourney.Toggle(d.slug,q.id);ns.Journey.Advance();M.Render()
            end}
        end
    end
    footer(right,actions)
end
local function bossView(d,left,right,state)
    local V=state or V
    local trash=D.Trash(d)
    local rows={}
    if #trash.loot>0 then rows[1]={value=0,label=trash.name,subtitle=#trash.loot.." drops",section="Zone-wide loot",icon="Interface\\Icons\\INV_Misc_Bag_10"} end
    for index,boss in ipairs(d.encounters or {}) do
        local wing=boss.wing and boss.wing~="" and boss.wing~=d.name and boss.wing or "Encounters"
        local count=#(boss.loot or {})
        local subtitle=count>0 and count.." drops" or state and "Loot unlisted" or nil
        if state then
            local extra=#D.ObservedRaidDrops(d,boss,true)
            if extra>0 then subtitle=(count>0 and count.." listed · " or "")..extra.." seen in group" end
        end
        rows[#rows+1]={value=index,label=index..". "..boss.name,subtitle=subtitle,
            section=wing,icon="Interface\\TargetingFrame\\UI-TargetingFrame-Skull"}
    end
    if V.boss==0 and #trash.loot==0 or V.boss~=0 and not (d.encounters or {})[V.boss or 1] then V.boss=#d.encounters>0 and 1 or 0 end
    V.boss=V.boss or 1
    U.Label(left,"Bosses & Loot",12,-12,left:GetWidth()-40,"GameFontNormal")
    C.JournalList(left,rows,V.boss,function(index) V.boss=index;V.item=nil;if state then M.raidBoss=index;M.raidItem=nil end;M.Render() end,V.reveal)
    V.reveal=nil
    local boss=D.LootGroup(d,V.boss);local selected
    local profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)
    C.Read(right,function()
        if not boss then M.Line("No sourced encounters for this dungeon.");return end
        M.Line(boss.name,"GameFontNormalLarge")
        if boss.eventName and boss.eventName~=boss.name then
            M.Line("Encounter - "..ns.UI.DisplayText(boss.eventName),"GameFontHighlightSmall")
        end
        if boss.wing and boss.wing~=d.name then M.Line(boss.wing,"GameFontHighlightSmall") end
        local drops=D.Drops(d,"",boss)
        local categories={{"Equipment",{}},{"Recipes",{}},{"Consumables",{}},{"Quest items",{}},{"Other drops",{}},{"Loading item details",{}}}
        for _,item in ipairs(drops) do
            if V.requestedItem==item.id or V.item and V.item.id==item.id then selected=item end
            local info=item.info
            local kind=not info and 6 or ns.Data.equipSlots[info.equip] and 1
                or info.classID==9 and 2 or info.classID==0 and 3 or info.classID==12 and 4 or 5
            local group=categories[kind][2];group[#group+1]=item
        end
        if selected then V.item=selected end
        V.requestedItem=nil
        for _,category in ipairs(categories) do
            local label,items=unpack(category)
            if #items>0 then
                section(label.." ("..#items..")")
                C.ItemTiles(items,function(item) V.item=item;if state then M.raidItem=item.id end;M.Render() end,function(item) ns.ItemCompare.Show(item) end,true,profile)
            end
        end
        if state then
            local observed=D.ObservedRaidDrops(d,boss)
            if #observed>0 then
                section("Group drops seen in this raid · "..#observed)
                M.Line("Seen by a character on this account. Group drops may have gone to another player.","GameFontHighlightSmall")
                C.ItemTiles(observed,function(item) ns.ItemCompare.Show(item) end)
            end
        end
        if state and #drops==0 then
            if boss.position and boss.position.locked then
                M.Line("PytteRaidGuide marked this encounter as locked. Current access is unconfirmed.","GameFontNormal")
            end
            M.Line("No published Forever loot table yet. Group drops recorded for this boss in this raid appear here separately.")
        elseif #drops==0 then M.Line(boss.trash and "No sourced trash drops for this dungeon." or "No source-listed drops.") end
    end,d.slug..":boss:"..V.boss)
    local actions,summary={}
    if selected then
        local item=selected;local target=ns.char.farming[item.id]
        local status,advice,requirement=ns.ItemComparison.GearDecision(item,item.info,nil,profile)
        summary=(item.link or item.name)..(status and " · "..status or "")
        if requirement then summary=summary.."\n"..requirement end
        if advice and advice.comparisonLimit then summary=summary.."\n"..advice.comparisonLimit end
        if item.trash then
            local location=item.wing and item.wing~="" and item.wing~=d.name and (item.wing.." · ") or ""
            summary=summary.."\n"..location..(item.provenance or "Forever dungeon data")
        end
        if item.reason and not item.actionable and not requirement then summary=summary.."\n"..item.reason end
        actions[#actions+1]={label="Compare",run=function() ns.ItemCompare.Show(item) end}
        local equipment=item.info and ns.Data.equipSlots[item.info.equip]
        if equipment then actions[#actions+1]={label="Equipment",run=function() M.OpenGearCandidate(nil,item.id,item) end} end
        if not item.trash and (equipment or target) then
            actions[#actions+1]={label=target and "Remove target" or "Track item",enabled=target~=nil or item.actionable==true,run=function()
                if target then ns.Gear.UntrackHunt(item.id) elseif not ns.Gear.PlanReference(item) then ns.Message("Current usable item data is required to track this item.") end
            end}
        end
    end
    if state and boss and not boss.trash then actions[#actions+1]={label="Raid map",run=function() ns.DungeonView.targetBoss=V.boss;ns.DungeonView.mapChosen=false;M.raidTab="map";M.Render() end}
    elseif boss and not boss.trash then actions[#actions+1]={label="Dungeon map",run=function()
        M.OpenPage("Dungeons",function()
            V.targetBoss=V.boss;V.artChecked=false;V.tab="map"
        end)
    end} end
    footer(right,actions,summary)
end
M.RaidLoot=bossView
local function openDungeon(slug,tab,prepare)
    return M.OpenPage("Dungeons",function()
        V.dungeon=slug;V.quest=nil;V.boss=nil;V.item=nil;V.requestedItem=nil;V.mapID=nil
        V.tab=tab or "quests"
        V.reveal=prepare~=nil
        if prepare then prepare() end
    end)
end
function M.OpenInstanceMap(catalog)
    if InCombatLockdown() then ns.Message("Open the journal map after combat.");return end
    for _,entry in ipairs(D.Entries()) do
        if entry.key==catalog.key then
            if WorldMapFrame and WorldMapFrame:IsShown() then WorldMapFrame:Hide() end
            if entry.kind=="raid" then
                return M.OpenPage("Raids",function()
                    M.raidSlug=entry.slug;M.raidTab="map";M.raidBoss=1;M.raidItem=nil
                    V.mapContext=nil
                end)
            end
            return openDungeon(entry.slug,"map",function() V.mapContext=nil end)
        end
    end
end
function M.OpenDungeonSource(dungeon,item)
    if dungeon.kind=="raid" then return M.OpenRaid(dungeon,item) end
    return openDungeon(dungeon.slug,item.quest and "quests" or "loot",function()
        if item.quest then V.quest=item.quest;return end
        if item.trash or item.boss==D.Trash(dungeon).name then V.boss=0;V.requestedItem=item.id;return end
        local bossKey=item.bossKey or item.encounter and item.encounter.id
        for i,boss in ipairs(dungeon.encounters or {}) do
            if bossKey and boss.id==bossKey or not bossKey and boss.name==item.boss then
                V.boss=i;V.requestedItem=item.id;break
            end
        end
    end)
end
local function detail(d,entries,position)
    if V.context~=d.slug then
        V.context=d.slug;V.mapContext=nil;V.mapChosen=false;V.artChecked=false;V.zoom=1;V.panX=0;V.panY=0;V.item=nil;V.maps[d.slug]=nil
    end
    local heading=M.y
    local tab=V.tab or "quests"
    local choices={}
    for _,entry in ipairs(entries) do choices[#choices+1]={value=entry.slug,label=entry.name} end
    local back=U.Button(M.body,V.query and V.query~="" and "Search results" or "All dungeons",116,function()
        M.OpenPage("Dungeons",function() V.dungeon=nil end)
    end)
    back:SetPoint("TOPLEFT",8,heading)
    local previous=U.Button(M.body,"<",32,function() openDungeon(entries[position-1].slug,tab) end)
    previous:SetPoint("LEFT",back,"RIGHT",8,0);previous:SetEnabled(position>1)
    U.Tooltip(previous,"Previous dungeon")
    local choose=U.Cycle(M.body,choices,d.slug,math.min(370,M.width-230),function(slug) openDungeon(slug,tab) end)
    choose.choiceTitle="Choose a dungeon";choose:SetPoint("LEFT",previous,"RIGHT",4,0)
    local following=U.Button(M.body,">",32,function() openDungeon(entries[position+1].slug,tab) end)
    following:SetPoint("LEFT",choose,"RIGHT",4,0);following:SetEnabled(position<#entries)
    U.Tooltip(following,"Next dungeon")
    local entry=ns.Travel.RecordedDoors(d.instanceID or (d.encounters[1] and d.encounters[1].instanceID))
    if #entry>0 then
        local routes={}
        for i,p in ipairs(entry) do
            routes[i]={value=i,label=p.label..string.format(" · %.1f, %.1f",p.x*100,p.y*100)}
        end
        local travel=U.Cycle(M.body,routes,nil,208,function(i)
            local p=entry[i]
            ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,z=p.z,passage=p.label},true)
        end,"Navigate to entrance")
        travel.choiceTitle=d.name.." · Recorded approaches and portals"
        travel:SetPoint("LEFT",following,"RIGHT",12,0)
    end
    local tabs=U.Options(M.body,{
        {value="quests",label="Quests",icon="Interface\\Icons\\INV_Misc_Book_09"},
        {value="loot",label="Bosses & Loot",icon="Interface\\Icons\\INV_Misc_Bag_10"},
        {value="map",label="Map",icon="Interface\\Icons\\INV_Misc_Map_01"},
    },tab,450,function(value)
        if value~=V.tab then M.OpenPage("Dungeons",function() V.tab=value end) end
    end,3)
    local tabsTop=heading-math.max(back:GetHeight(),choose:GetHeight())-8
    tabs:SetPoint("TOPLEFT",8,tabsTop)
    local level=U.Label(M.body,D.LevelText(d),472,tabsTop-10,M.width-486,"GameFontHighlightSmall")
    local top=tabsTop-math.max(tabs:GetHeight(),level:GetStringHeight()+8)-8
    local height=math.max(200,M.scroll:GetHeight()+top-32)
    if tab=="map" then
        mapView(d,top,height);return
    end
    local leftWidth=math.max(270,math.min(330,math.floor(M.width*.27)))
    local left=C.Pane(M.body,leftWidth,height,8,top,"dungeonSelection")
    local right=C.Pane(M.body,M.width-leftWidth-24,height,leftWidth+16,top,"dungeonDetails",true)
    left.scroll:ClearAllPoints();left.scroll:SetPoint("TOPLEFT",12,-42);left.scroll:SetPoint("BOTTOMRIGHT",-14,12)
    local key=d.slug..":"..tab
    if left.context~=key then left.scroll:SetVerticalScroll(0);left.context=key end
    if tab=="quests" then questView(d,left,right) else bossView(d,left,right) end
    M.y=top-height-8
end
local function dungeonSearch()
    local top=M.y
    local search=U.Edit(M.body,math.min(400,M.width-140),V.query or "",function(query)
        V.query=query:match("^%s*(.-)%s*$");V.searchResult=nil;V.resultQuery=nil;M.Render()
    end)
    search:SetMaxLetters(120);search:SetPoint("TOPLEFT",8,top)
    U.Placeholder(search,"Dungeon, quest, boss, loot or ID · Enter")
    local library=U.Button(M.body,"Library books",130,function() M.OpenPage("Books") end)
    library:SetPoint("TOPRIGHT",M.body,"TOPRIGHT",-8,top)
    if V.query and V.query~="" then
        local clear=U.Button(M.body,"Clear search",110,function() V.query=nil;V.searchResult=nil;M.Render() end)
        clear:SetPoint("LEFT",search,"RIGHT",8,0)
    end
    M.y=top-search:GetHeight()-10
    if not V.query or V.query=="" then return false end
    if V.resultQuery~=V.query then
        V.resultQuery=V.query;V.results,V.resultCount=D.Search(V.query,100)
    end
    if V.resultCount==0 then M.Line("No matches. Try a shorter name or an exact item or quest ID.");return true end
    if V.resultCount>#V.results then M.Line("Showing "..#V.results.." of "..V.resultCount.." matches. Refine the search to narrow results.","GameFontHighlightSmall") end
    local pane=C.Pane(M.body,M.width-16,math.max(220,M.scroll:GetHeight()+M.y-28),8,M.y,"dungeonSearch")
    if pane.context~=V.query then pane.context=V.query;pane.scroll:SetVerticalScroll(0) end
    local rows,lookup={},{}
    for i,match in ipairs(V.results) do
        local badges,restriction
        if match.record then badges,restriction=questBadges(match.record) end
        rows[#rows+1]={value=i,label=match.name,badges=badges,section=match.dungeon.name,
            subtitle=restriction and restriction~="" and ("Quest · "..restriction)
                or match.kind=="quest" and "Quest" or match.bossName or match.kind=="boss" and "Boss" or D.LevelText(match.dungeon)}
        lookup[i]=match
    end
    C.JournalList(pane,rows,V.searchResult,function(index)
        local match=lookup[index]
        if match.dungeon.kind=="raid" then return M.OpenRaid(match.dungeon,{id=match.item},match.boss) end
        openDungeon(match.dungeon.slug,match.boss and "loot" or "quests",function()
            V.searchResult=index;V.boss=match.boss;V.quest=match.quest;V.requestedItem=match.item
        end)
    end)
    M.y=M.y-pane:GetHeight()-8
    return true
end
function M.Dungeons()
    if ns.db.settings.modules.dungeons==false then
        M.Line("Dungeon Journal is off.")
        M.Action("Enable Dungeon Journal",function()
            ns.db.settings.modules.dungeons=true;ns.Emit("SETTINGS_CHANGED");M.Render()
        end,220)
        return
    end
    local entries={}
    for _,entry in ipairs(D.Entries()) do if entry.kind~="raid" then entries[#entries+1]=entry end end
    for index,d in ipairs(entries) do if d.slug==V.dungeon then detail(d,entries,index);return end end
    V.dungeon=nil
    if dungeonSearch() then return end
    local top=M.y;local columns=4;local gap=8;local count=#entries;local rows=math.max(1,math.ceil(count/columns))
    local available=math.max(1,M.scroll:GetHeight()+top-24)
    local cardHeight=math.max(67*(ns.db.settings.textScale or 1),(available-(rows-1)*gap)/rows)
    local width=(M.width-16-(columns-1)*gap)/columns
    for i,d in ipairs(entries) do local record=d
        local b=U.New("Button",M.body,"BackdropTemplate","dungeonCard");b:SetSize(width,cardHeight);b:SetPoint("TOPLEFT",8+((i-1)%columns)*(width+gap),top-math.floor((i-1)/columns)*(cardHeight+gap))
        b:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
        b.art=b.art or b:CreateTexture(nil,"BACKGROUND");b.art:ClearAllPoints();b.art:SetPoint("TOPLEFT",4,-4);b.art:SetPoint("BOTTOMRIGHT",-4,4)
        b.art:SetTexture(record.background or "Interface\\QuestFrame\\QuestBG");b.art:SetAlpha(.95)
        local crop=record.backgroundCoords
        b.art:SetTexCoord(crop and crop[1] or 0,crop and crop[2] or 1,crop and crop[3] or .15,crop and crop[4] or .85)
        b.shade=b.shade or b:CreateTexture(nil,"BORDER");b.shade:ClearAllPoints();b.shade:SetPoint("TOPLEFT",4,-4);b.shade:SetPoint("TOPRIGHT",-4,-4);b.shade:SetHeight(math.min(48,math.max(20,cardHeight-26)));b.shade:SetColorTexture(.035,.025,.012,.55)
        b.footer=b.footer or b:CreateTexture(nil,"BORDER");b.footer:ClearAllPoints();b.footer:SetPoint("BOTTOMLEFT",4,4);b.footer:SetPoint("BOTTOMRIGHT",-4,4);b.footer:SetHeight(22);b.footer:SetColorTexture(.035,.025,.012,.6)
        b:SetBackdropBorderColor(.57,.41,.19,1)
        local name=U.Label(b,record.name,10,-8,width-48,"GameFontNormal");name:SetTextColor(1,.82,.3);name:SetShadowColor(0,0,0,1);name:SetShadowOffset(1,-1)
        local questCount=0
        for _,q in ipairs(record.questSource or {}) do if not q.classic then questCount=questCount+1 end end
        local count=U.Label(b,questCount.." quests",width-82,-cardHeight+22,72,"GameFontHighlightSmall");count:SetTextColor(1,.86,.42);count:SetJustifyH("RIGHT")
        U.Label(b,D.LevelText(record),10,-cardHeight+22,width-100,"GameFontHighlightSmall")
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        b:SetScript("OnClick",function() openDungeon(record.slug) end)
        local map=U.IconButton(b,"Interface\\Icons\\INV_Misc_Map_01","Open "..record.name.." map",function() openDungeon(record.slug,"map") end,26)
        map:SetPoint("TOPRIGHT",-7,-6)
    end
    M.y=top-rows*cardHeight-(rows-1)*gap
end
