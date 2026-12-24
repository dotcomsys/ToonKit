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
local R=ns.DungeonModel
local picturePosition=R.Picture
-- Probe on a real texture. Some client builds expose the enum without
-- implementing offsets, or expose the method without a usable index set.
function V.Capabilities(frame)
    if V.capabilities then return V.capabilities end
    local tex=frame:CreateTexture(nil,"BACKGROUND")
    tex:SetSize(8,8);tex:Hide()
    local v=Enum and Enum.VertexIndex
    local caps={method=type(tex.SetVertexOffset)=="function",
        indices=type(v)=="table" and type(v.UpperLeft)=="number" and type(v.UpperRight)=="number"
            and type(v.LowerLeft)=="number" and type(v.LowerRight)=="number" or false}
    if caps.method and caps.indices then
        local seen={}
        caps.vertex=true
        for _,index in ipairs({v.UpperLeft,v.UpperRight,v.LowerLeft,v.LowerRight}) do
            if seen[index] then caps.indices=false;caps.vertex=false;break end
            seen[index]=true
            local ok,value=pcall(tex.SetVertexOffset,tex,index,.25,-.25)
            if not ok or value==false then caps.vertex=false;break end
        end
    end
    if type(frame.CreateLine)=="function" then
        local ok=pcall(function()
            local line=frame:CreateLine(nil,"ARTWORK")
            line:Hide()
            line:SetStartPoint("TOPLEFT",frame,0,0)
            line:SetEndPoint("TOPLEFT",frame,1,-1)
            line:SetThickness(1)
            line:SetColorTexture(1,1,1,1)
        end)
        caps.lines=ok
    end
    if not caps.method then caps.reason="No SetVertexOffset"
    elseif not caps.indices then caps.reason="Incomplete VertexIndex"
    elseif not caps.vertex then caps.reason="Vertex offset call failed" end
    if not caps.lines then caps.reason=(caps.reason and caps.reason.." / " or "").."No line support" end
    V.capabilities=caps
    return caps
end
function V.RendererStatus()
    local c=V.capabilities
    if not c then return "Open a dungeon map to check renderer support." end
    local function yn(t) return t and "yes" or "no" end
    local state=V.render or {}
    return table.concat({state.mode or "Map closed","floor "..tostring(state.floor or "?"),
        "offset "..yn(c.method),"indices "..yn(c.indices),"lines "..yn(c.lines),
        "edges "..(state.used or 0).."/"..(state.visible or 0),
        "walls "..(state.walls or 0)..", floor patches "..(state.patches or 0),
        state.reason or c.reason or "ready"}," - ")
end
local function follow(path,page,part,d)
    if not path then return end
    local ok,reason=R.Follow(path,page.floor or page.id,part,d)
    if not ok and reason then ns.Message(reason) end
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
        if not V.mapChosen then
            if floor and V.followFloor and floor~=V.followFloor and floor~="client:"..V.followFloor then
                V.trace=nil
            end
            V.mapID=floor;V.zoom=1;V.panX=0;V.panY=0
            V.stackZoom=1;V.stackX=nil;V.stackY=nil;V.stackFocus=nil
        end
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

local function focusPassage()
    local center={x=.611,y=.51}
    V.zoom=2.5;V.focusPoint=center
    V.stackZoom=2.5;V.stackFocus=center
end
-- A route may visit one floor several times. Keep its individual visits
-- separate and order them by the source's progress along the route.
local runNames={full="Full clear",tribute="Tribute run",purple="Purple side",orange="Orange side",
    both="Both sides",living="Living side",undead="Undead side",efficient="Efficient"}
local function prepareRun(page,preferred)
    local id=page.floor or page.id
    local paths=ns.Data.dungeonFloorRoutes[id]
    local runs,found={},{}
    for _,path in ipairs(paths or {}) do
        if path.variant and path.route and not found[path.variant] then
            found[path.variant]=true
            runs[#runs+1]={value=path.variant,label=runNames[path.variant] or path.variant}
        end
    end
    local run=found[preferred] and preferred or runs[1] and runs[1].value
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
            if not path.leg and path.route and path.route>0 and path.first and path.last and #path>=4 then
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
-- After the western hand-in, the next boss is Magmatus but the player
-- still has to climb back to the tomb. Use the follower's own handoff.
local function galleryHandoff(page)
    if not page or page.floor~=1030651 or not V.followPath or V.followPath.encounter~=3495
        or ns.char and ns.char.customWaypoint then return end
    local floor,x,y=R.Player()
    if floor~=page.floor then return end
    local path=R.GuidingPath(floor,x,y)
    if path and path~=V.followPath then return path,{x=x,y=y} end
end
local function floorRoutes(page)
    if V.leg and page.id==V.mapID then
        for _,path in ipairs(page.paths or {}) do
            if path.leg==V.leg then
                if V.handoff and path==V.followPath then return {V.handoff,path} end
                return {path}
            end
        end
    end
    if V.routeVisit and page.id==V.mapID then
        for _,path in ipairs(page.paths or {}) do if path==V.routeVisit then return {path} end end
    end
    return page.paths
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
    if path.returning or path==V.handoff then return 0,#path-1 end
    if not pins or path.side or V.trace then return end
    if path.leg then
        if V.leg then return end
        local pin=R.Pin(pins,path.encounter)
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
-- A rotated stair landing can project onto the same few pixels as a boss
-- and its return trip. Keep the real anchor for links and navigation, and
-- move only the clickable badge. White leaders are never route segments.
local function markerLayout(layer,width,height,inset)
    local placed,ink={},{}
    -- Reserve the visible trail in eight-pixel cells. Labels prefer the
    -- nearest clear shoulder. Links retain their real waypoint coordinates.
    local function reserve(paths,project,band)
        if not V.Capabilities(layer).lines then return end
        local function segment(x,y,z,u,v,t)
            if band and z and t and (math.max(z,t)<band.lo or math.min(z,t)>band.hi) then return end
            x,y=project(x,y,z)
            u,v=project(u,v,t)
            local steps=math.max(1,math.ceil(math.max(math.abs(x-u),math.abs(y-v))/6))
            for i=0,steps do
                ink[math.floor((x+(u-x)*i/steps)/8)*65536+math.floor((y+(v-y)*i/steps)/8)]=true
            end
        end
        for _,original in ipairs(paths or {}) do
            local path=R.Directed(original)
            local heights=path.heights or {}
            for i=3,#path-1,2 do
                if not path.breaks or not path.breaks[i] then
                    segment(path[i-2],path[i-1],heights[i-2],path[i],path[i+1],heights[i])
                end
            end
        end
    end
    local lines=layer.badgeLines or {}
    layer.badgeLines=lines
    for _,edge in ipairs(lines) do edge:Hide() end
    local used=0
    local supports=V.Capabilities(layer).lines
    return function(mark,x,y,dx,dy)
        local w,h=mark:GetWidth()/2,mark:GetHeight()/2
        local desiredX,desiredY=x+(dx or 0),y+(dy or 0)
        local a,b,best
        local function try(u,v)
            u=math.min(width-w-2,math.max(w+(inset or 2),u))
            v=math.min(height-h-2,math.max(h+2,v))
            local score=(u-desiredX)^2+(v-desiredY)^2
            if best and score>=best then return end
            for _,box in ipairs(placed) do
                if math.abs(u-box.x)<w+box.w+2 and math.abs(v-box.y)<h+box.h+2 then return end
            end
            if supports and (dx or dy or w>14) then
                for i=math.floor((u-w)/8),math.floor((u+w)/8) do
                    for j=math.floor((v-h)/8),math.floor((v+h)/8) do
                        if ink[i*65536+j] then score=score+900 end
                    end
                end
            end
            if not best or score<best then a,b,best=u,v,score end
        end
        try(desiredX,desiredY)
        if supports and (not best or best>0) then
            for _,side in ipairs({-1,1}) do
                try(x+side*(w+10),y);try(x,y+side*(h+10))
                try(x+side*(w+10),y+h+10);try(x+side*(w+10),y-h-10)
            end
        end
        if not best then
            for _,box in ipairs(placed) do
                local left,right=box.x-box.w-w-3,box.x+box.w+w+3
                local top,bottom=box.y-box.h-h-3,box.y+box.h+h+3
                try(left,desiredY);try(right,desiredY)
                try(desiredX,top);try(desiredX,bottom)
                try(left,top);try(right,top);try(left,bottom);try(right,bottom)
            end
        end
        a,b=a or x,b or y
        mark:SetPoint("CENTER",mark:GetParent(),"TOPLEFT",a,-b)
        placed[#placed+1]={x=a,y=b,w=w,h=h}
        if supports and (math.abs(x-a)>w or math.abs(y-b)>h) then
            used=used+1
            local edge=lines[used] or layer:CreateLine(nil,"ARTWORK")
            lines[used]=edge
            local trim=math.min(w/math.max(.01,math.abs(x-a)),h/math.max(.01,math.abs(y-b)))
            edge:SetStartPoint("TOPLEFT",layer,x,-y)
            edge:SetEndPoint("TOPLEFT",layer,a+(x-a)*trim,-b-(y-b)*trim)
            edge:SetThickness(1);edge:SetColorTexture(.97,.97,.88,.93);edge:Show()
        end
    end,reserve
end
local function drawPaths(parent,paths,project,overview,stacked,pins,band,dungeon,badge)
    local layer=U.New("Frame",parent,nil,"floorPaths")
    layer:SetAllPoints();layer:SetFrameLevel(parent:GetFrameLevel()+3)
    local canDraw=V.Capabilities(layer).lines
    layer.lines=layer.lines or {}
    local n=0
    local function line(x,y,u,v,side)
        if not canDraw then return end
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
        elseif side=="closed" then edge:SetColorTexture(1,.25,.16,1);edge:SetThickness(4)
        elseif side then edge:SetColorTexture(.25,.86,1,.9) else edge:SetColorTexture(1,.74,.19,.95) end
        edge:SetStartPoint("TOPLEFT",layer,x,-y);edge:SetEndPoint("TOPLEFT",layer,u,-v)
        edge:Show()
    end
    -- Draw the actual gallery and both supported parts of the stairs.
    -- The recorder deliberately spans more ground than the terrain gap.
    local function gallery(path,muted)
        local points=path.gallery
        local direction=path.returning and -1 or 1
        local emitted=0
        for j=2,#points do
            local a,b=points[j-1],points[j]
            if not band or math.max(a.z,b.z)>=band.lo and math.min(a.z,b.z)<=band.hi then
                local x,y=project(a.x,a.y,a.z)
                local u,v=project(b.x,b.y,b.z)
                local length=math.sqrt((x-u)^2+(y-v)^2)
                if b.gap then
                    local mx,my=(x+u)/2,(y+v)/2
                    line(mx-4,my-4,mx+4,my+4,"guide")
                    line(mx+4,my-4,mx-4,my+4,"guide")
                elseif length>.05 then
                    emitted=emitted+1
                    local tone=muted and "muted" or "active"
                    line(x,y,u,v,tone)
                    local dx,dy=direction*(u-x)/length,direction*(v-y)/length
                    if not muted and length>24 then
                        local mx,my=(x+u)/2+dx*3,(y+v)/2+dy*3
                        line(mx,my,mx-6*dx+4*dy,my-6*dy-4*dx)
                        line(mx,my,mx-6*dx-4*dy,my-6*dy+4*dx)
                    end
                    -- Ticks indicate the direction of elevation change.
                    if not muted and not overview and length>2 and math.abs(a.z-b.z)>.45 then
                        line(u-4*dy,v+4*dx,u+4*dy,v-4*dx,"gate")
                    end
                end
            end
        end
        layer.gallerySegments=emitted
    end
    layer.gallerySegments=0
    for _,original in ipairs(paths or {}) do
        if #original>=4 then
            local path=R.Directed(original)
            local section=not overview and V.trace and V.trace.path==path and V.trace
            if path.floor==1030651 and path.encounter==3493 and not overview then
                if path.gates and (not V.leg or V.leg==1 or V.leg==0 or V.handoff==original) then
                    local function doorway(point,label,tip)
                        if band and (point.z<band.lo or point.z>band.hi) then return end
                        local x,y=project(point.x,point.y,point.z)
                        local mark=U.Button(layer,label,54,function()
                            V.leg=1;V.stackFocus=point;V.focusPoint=point
                            V.stackX=nil;V.stackY=nil;V.stackZoom=3;V.zoom=3;M.Render()
                        end,"faldrimDoor")
                        badge(mark,x,y,-30,0)
                        U.Tooltip(mark,label,{tip,"Gold shows surveyed ground. The orange cross marks a break. Follow the doors until your walk is recorded."})
                    end
                    local doors=ns.Data.faldrimDoors
                    local tip=path.returning and doors.back or doors.outward
                    doorway(path.gates.skip,"Skip 1","Pass the first opening in the west gallery.")
                    doorway(path.gates.lower,"Use 2",tip)
                    if band or path.returning then doorway(path.gates.upper,"Top 2",tip) end
                end
                -- The owner confirmed the straight entry is shut. Mark the
                -- surveyed frame of portal 0, independently of the north gate.
                local arch=ns.Data.architecture[path.floor]
                local edges=arch and arch.edges or {}
                for i=1,#edges,7 do
                    if edges[i+6]==0 then
                        local z=edges[i+4]
                        local a,b=project(edges[i],edges[i+1],z)
                        local c,d=project(edges[i+2],edges[i+3],z)
                        line(a,b,c,d,"closed")
                        local mark=U.Button(layer,"Closed",59,function()
                            local point={x=(edges[i]+edges[i+2])/2,y=(edges[i+1]+edges[i+3])/2,z=z}
                            V.stackFocus=point;V.focusPoint=point;V.stackZoom=3;V.zoom=3;M.Render()
                        end,"closedDoor")
                        badge(mark,(a+c)/2,(b+d)/2,math.abs(c-a)/2+33,0)
                        U.Tooltip(mark,"Closed door",{"Take the west corridor past the Ghostly Attendant."})
                        break
                    end
                end
            end
            local cleared,upcoming=routeProgress(path,pins)
            local tip,state=R.Instruction(path,dungeon)
            local locked=state=="locked"
            local x,y=project(path[1],path[2],path.heights and path.heights[1])
            local distance=path.doors and 18 or 40
            local stemX,stemY,phase=x,y,0
            for i=3,#path-1,2 do
                local u,v=project(path[i],path[i+1],path.heights and path.heights[i])
                local door=path.doors and path.doors[i]
                local gap=(x-u)^2+(y-v)^2
                local outside=band and (not path.heights or math.max(path.heights[i-2],path.heights[i])<band.lo
                    or math.min(path.heights[i-2],path.heights[i])>band.hi)
                if not outside and (door=="A" or door=="B") and not overview and V.leg==3 then
                    local dy=door=="A" and (stacked and -44 or -22) or 28
                    local marker=U.Button(layer,door,26,function() focusPassage();M.Render() end,"passageDoor")
                    badge(marker,u,v,0,dy)
                    U.Tooltip(marker,door=="A" and "West cave opening" or "Pillared hall entrance",
                        {door=="A" and "Follow the rising tunnel west to B."
                            or "Bear left through the opening, then west to the patrol before the bridge.",
                         "Click to center the passage."})
                end
                local dim=outside or locked or section and (i<=section.first or i>section.last)
                local done=cleared and i<=cleared
                if section and i==section.first+2 then distance=12 end
                if path.galleryStart and i>path.galleryStart and i<=path.galleryEnd and i~=path.doorGap then
                    -- Render this measured span once, with elevation ticks
                    -- or the validated directional recording at doorGap.
                    x,y=u,v;distance=24
                elseif not path.heights or path.breaks and path.breaks[i] then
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
                    if not walk and path.gallery and i==path.doorGap then
                        gallery(path,locked or done or section and (i<=section.first or i>section.last))
                    elseif path.breaks and not dim and not overview then
                        -- Intermediate guide guesses in a single gap are
                        -- neither landings nor places to start a capture.
                        if not path.breaks[i-2] and not walk then
                            line(x-3,y-3,x+3,y+3,"guide");line(x+3,y-3,x-3,y+3,"guide")
                        end
                        if not path.breaks[i+2] then
                            local first=i
                            while path.breaks[first-2] do first=first-2 end
                            if not ns.DungeonCrossings.Trace(path,first) then
                                line(u-3,v-3,u+3,v+3,"guide");line(u+3,v-3,u-3,v+3,"guide")
                            end
                        end
                    end
                    if walk or path.breaks then length=0 end
                    for at=-phase,length-0.01,9 do
                        if length>0 and at+5>0 then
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
            local rule=ns.Data.routeInstructions[path.encounter]
            if rule and rule.quest and not overview and (state=="active" or state=="return") then
                local join=R.Rejoin(original)
                if join then
                    local x,y=project(join.x,join.y,join.z)
                    local marker=U.Button(layer,"Aisle",49,function()
                        V.focusPoint=join;V.stackFocus=join;V.zoom=3;V.stackZoom=3
                        V.room=nil;V.trace=nil;V.stackX=nil;V.stackY=nil;M.Render()
                    end,"rejoinAisle")
                    -- A leader identifies the measured join, never an invented
                    -- path from the patrol marker through the sarcophagus.
                    badge(marker,x,y,-43,17)
                    U.Tooltip(marker,join.label,{join.hint})
                end
            end
            if rule and rule.quest and not overview and (state=="pickup" or state=="return" or state=="unknown") then
                for i,kind in pairs(path.doors or {}) do
                    if kind=="questRoom" then
                        local x,y=project(path[i],path[i+1],path.heights[i])
                        local quest=U.Button(layer,state=="pickup" and "!" or "?",22,function()
                            V.leg=path.leg;V.room=nil;V.trace=nil
                            V.focusPoint={x=path[i],y=path[i+1],z=path.heights[i]}
                            V.stackFocus=V.focusPoint;V.zoom=3;V.stackZoom=3;V.stackX=nil;V.stackY=nil;M.Render()
                        end,"questRoom")
                        badge(quest,x,y,-14,0)
                        U.Tooltip(quest,"An Ancient Grudge",{"Ghostly Attendant - west room, approximate",tip},nil,rule.quest)
                    end
                end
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
        local encounter=source.ids and source.ids[1]
        if floor==1030651 and encounter==3495 then name=ns.Data.routeInstructions[3495].name or name end
        rows[#rows+1]={encounter=encounter,sequence=order[source] or (#route+#rows+1),index=index,name=name,x=pin.x,y=pin.y,approximate=approximate,kind=source.kind,note=source.note}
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
        if floor==1030651 and pin.encounter then
            pin.cleared=R.Cleared(d,pin.encounter)
        elseif kills and boss then
            local mechanic=D.Mechanics(d,boss)
            pin.cleared=kills[pin.encounter] or kills[boss.eventID] or mechanic and kills[mechanic.encounterID]
                or not boss.eventID and not (mechanic and mechanic.encounterID) and kills[boss.name]
        end
        if not first and not pin.cleared and pin.kind~="rare" and pin.kind~="optional" then
            first=pin
        end
    end
    if V.routeVisit and page.id==V.mapID then
        local _,_,upcoming=routeProgress(V.routeVisit,rows)
        first=upcoming
    end
    if first and not V.trace and not V.leg then first.upcoming=true end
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
    local lines=pinTip(pin)
    local advice=pin.index and D.ClassAdvice and D.ClassAdvice(d,d.encounters[pin.index])
    for _,row in ipairs(advice or {}) do
        local status=row.learnedID and "" or " ("..row.status..")"
        lines[#lines+1]=row.reason.." - "..row.name..status
    end
    U.Tooltip(button,pin.name,lines)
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
        if p.room and V.Capabilities(layer).lines and (schematic or V.room==p.room or live==p.room) then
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
local function continuations(art,project,paths,pages,selected,choose,links,badge)
    for _,path in ipairs(paths or {}) do
        if not path.leg and path.route and path.route>0 and path.first and path.last and #path>=4 then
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
                                local label=(forward and "To " or "From ")..page.listIndex
                                local jump=U.Button(art,label,60,function() choose(page.id,other) end,"floorContinuation")
                                jump:SetFrameLevel(art:GetFrameLevel()+7)
                                badge(jump,x,y)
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
local function routeNote(page,p,d)
    if (page.floor or page.id)==1030651 then
        local text,state=R.Instruction({encounter=3496},d)
        return state=="locked" and "North gate - Plunder required" or "North gate - Plunder defeated",{text}
    end
    return "Route note",{p.text}
end
local function markers(parent,page,area,lookup,choose,badge,d)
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
            badge(b,area.x+p.x*area.width,area.y+p.y*area.height)
            if target then
                landingMark(parent,b,p)
                links[#links+1]={area.x+p.x*area.width,area.y+p.y*area.height,target,onward(page,p,target)}
                U.Tooltip(b,"To "..target.name,{"Mapped transition · Click to open that floor."})
            else U.Tooltip(b,routeNote(page,p,d)) end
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
local function traceControls(left,width,y,path,page,pins,d)
    if not path or path.leg or #path<4 then V.trace=nil;return y end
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
        local insideGap=path.breaks and path.breaks[i] and path.breaks[i+2]
        if not insideGap and (boundary or length>=185 or stops[i] or i==#path-1) then
            sections[#sections+1]={path=path,first=start,last=i,index=#sections+1,length=length,missing=missing}
            start,length,missing=i,0,false
        end
    end
    if #sections==0 or #sections<2 and not next(stops) and not path.heights then V.trace=nil;return y end
    R.LinkSections(sections)
    if V.trace and V.trace.path~=path then V.trace=nil end
    local index=V.trace and V.trace.index or 0
    local function go(n)
        local part=sections[n]
        V.trace=part;V.room=nil;V.slice=nil;V.sliceFloor=nil
        if part and path.heights then follow(path,page,part,d) end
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
        hint=R.CrossingHint(path,part.first+2).." Walk between the orange marks to record your path."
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
    left:SetScript("OnMouseWheel",nil);left:EnableMouseWheel(false)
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
                    V.trace=nil;V.leg=nil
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
    do
        local main
        for _,path in ipairs(floorRoutes(selected) or {}) do
            if not path.side and (not path.leg or V.leg==path.leg) then main=path;break end
        end
        y=traceControls(left,width,y,main,selected,pins,d)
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
            V.room=value or nil;V.zoom=1;V.panX=0;V.panY=0;V.slice=nil;V.sliceFloor=nil
            V.stackX=nil;V.stackY=nil
            for _,p in ipairs(details) do
                if p.room and p.room==value and (not V.stackFocus or p.w*p.h>V.stackFocus.w*V.stackFocus.h) then V.stackFocus=p end
            end
            V.focusPoint=V.stackFocus
            V.stackZoom=V.stackFocus and 2 or 1;V.zoom=V.stackZoom
            M.Render()
        end)
        b.choiceTitle="Highlight a room";b:SetPoint("TOPLEFT",12,-y);y=y+34
    end
    local legs=selected.paths
    local hall=legs and legs[1] and legs[1].leg
    local function halt()
        R.Stop()
        M.Render()
    end
    if hall then
        local steps=R.Steps(legs,d)
        local _,state=R.Instruction(legs[1],d)
        local function inspect(i)
            V.leg=i>0 and i or nil
            V.slice=nil;V.sliceFloor=nil
            V.routeVisit=nil;local target=legs[i] and R.Pin(pins,legs[i].encounter);V.highlight=target and target.index
            V.zoom=1;V.panX=0;V.panY=0;V.room=nil;V.focusPoint=nil
            V.stackFocus=nil;V.stackZoom=1;V.stackX=nil;V.stackY=nil
            if i==3 then
                focusPassage()
            elseif i>0 then
                local path=legs[i]
                local endPoint=path.gates and path.gates.lower or {x=path[#path-1],y=path[#path]}
                local center={x=(path[1]+endPoint.x)/2,y=(path[2]+endPoint.y)/2}
                local _,gallery=galleryHandoff(selected)
                V.stackFocus=gallery or center;V.stackZoom=2
                V.focusPoint=gallery or center;V.zoom=2
            end
            M.Render()
        end
        local function leg(i)
            if legs[i] then
                local ok,reason=R.CanFollow(legs[i],d)
                if ok then follow(legs[i],selected,nil,d)
                elseif reason then ns.Message(reason) end
            end
            inspect(i)
        end
        local function nextStop()
            local i,reason=R.FollowNext(legs,d)
            if not i and reason then ns.Message(reason) end
            inspect(i or 0)
        end
        local w=math.floor((width-72-4*#legs)/#legs)
        local h=0
        for i=0,#legs do
            local step=i
            local target=legs[i] and R.Pin(pins,legs[i].encounter)
            if target then target.approach=function() leg(step) end end
            local b=U.Button(left,i==0 and "View all" or tostring(i),i==0 and 72 or w,function() leg(step) end,"routeLeg")
            b:SetPoint("TOPLEFT",12+(i==0 and 0 or 76+(i-1)*(w+4)),-y)
            h=math.max(h,b:GetHeight())
            if (V.leg or 0)==i then b:LockHighlight() end
            local desc="Fit every leg without changing guidance."
            if i>0 then
                local ok,reason=R.CanFollow(legs[i],d)
                desc=ok and "Follow the surveyed turns to this stop." or reason or "Preview only."
            end
            U.Tooltip(b,target and target.name or "Show the full route",{desc,steps[i]})
        end
        y=y+h+4
        local auto=U.Button(left,"Follow next stop",width*.54,nextStop,"followNext")
        auto:SetPoint("TOPLEFT",12,-y)
        U.Tooltip(auto,"Follow next stop",{"Use current visit kills and the quest state. Guidance pauses at unverified gaps."})
        local stop=U.Button(left,"Stop following",width*.46-4,halt,"stopFollowing")
        stop:SetPoint("LEFT",auto,"RIGHT",4,0);stop:SetEnabled(V.followPath~=nil)
        U.Tooltip(stop,"Stop following",{"End dungeon guidance. Keep the selected map view."})
        y=y+math.max(auto:GetHeight(),stop:GetHeight())+5
        local active=V.leg or (V.followFloor==(selected.floor or selected.id) and V.followPath and V.followPath.leg) or 1
        if not V.leg and state~="return" and V.followFloor~=(selected.floor or selected.id) then
            for i,path in ipairs(legs) do
                local pin=R.Pin(pins,path.encounter)
                if pin and pin.upcoming then active=i end
            end
        end
        if state=="return" and not V.leg then active=1 end
        if state=="pickup" or state=="return" or state=="skipped" or state=="deferred" then
            local id=ns.Data.routeInstructions[legs[1].encounter].quest
            local b=U.Button(left,state=="pickup" and "Skip pickup" or state=="return" and "Defer turn-in" or "Resume quest",width,function()
                R.Defer(id)
                if V.followFloor==(selected.floor or selected.id) then nextStop() else inspect(0) end
            end,"deferQuest")
            b:SetPoint("TOPLEFT",12,-y);y=y+b:GetHeight()+4
        end
        local target=R.Pin(pins,legs[active].encounter)
        local body=U.New("Frame",left,nil,"legHint")
        body:SetPoint("TOPLEFT",12,-y);body:EnableMouse(true)
        local tip=U.Label(body,steps[active],0,0,width,"GameFontHighlightSmall")
        tip:SetWordWrap(true);tip:SetMaxLines(left:GetHeight()-y<190 and 3 or 5)
        local height=tip:GetStringHeight()
        body:SetSize(width,height)
        U.Tooltip(body,target and target.name or "Route",{steps[active]})
        y=y+height+5
    elseif V.followPath then
        local stop=U.Button(left,"Stop following",width,halt,"stopFollowing")
        stop:SetPoint("TOPLEFT",12,-y);y=y+stop:GetHeight()+5
    end
    if V.followPath or hall then
        local status=U.New("Frame",left,nil,"routeState")
        status:SetPoint("TOPLEFT",12,-y);status:SetSize(width,34);status:EnableMouse(true)
        local caption=U.Label(status,"",0,-1,width,"GameFontNormalSmall")
        caption:SetMaxLines(2);caption:SetWordWrap(true);caption:SetTextColor(1,.81,.32)
        local last,elapsed=nil,1
        local function update(_,dt)
            elapsed=elapsed+dt
            if elapsed<.35 then return end
            elapsed=0
            if galleryHandoff(selected)~=V.handoff then M.QueueJournalRefresh() end
            local title,hint=R.Status()
            local capture=R.Capture()
            local text=title or (V.Capabilities(left).lines and "Orange crosses mark gaps." or "Follow the numbered stops.")
            local active=V.followPath and ns.Data.routeInstructions[V.followPath.encounter]
            if active and V.followPath.leg~=V.leg and title then text=active.name.." - "..title end
            if capture and capture:match("^Recording ") then text=capture end
            if text~=last then caption:SetText(ns.UI.DisplayText(text));last=text end
            status.detail[1]=hint or "Cross on foot between the marked ends to record a personal walk."
            status.detail[2]=capture~=text and capture or nil
        end
        status.detail={}
        U.Tooltip(status,"Dungeon guidance",status.detail)
        update(status,0);status:SetScript("OnUpdate",update)
        y=y+35
    end
    local n=#pins+#notes
    local step=32
    -- Leave room for the complete instruction on compact journal layouts.
    -- A named picker retains every boss and note when rows would clip.
    if left:GetHeight()-y<154 then
        local options={}
        for i,pin in ipairs(pins) do options[#options+1]={value=i,label=i..". "..pin.name} end
        for i,note in ipairs(notes) do options[#options+1]={value=#pins+i,label=note.text} end
        if #options>0 then
            local list=U.Cycle(left,options,nil,width,function(i)
                local pin=pins[i]
                if pin and pin.index then showLoot(d,pin.index);return end
                local point=pin or notes[i-#pins]
                V.focusPoint=point;V.stackFocus=point;V.zoom=2;V.stackZoom=2;M.Render()
            end,"Stops and notes")
            list.choiceTitle="Stops and notes";list:SetPoint("TOPLEFT",12,-y)
            y=y+list:GetHeight()+7
        end
        if left:GetHeight()-y>=38 then
            U.Label(left,V.Capabilities(left).lines and "Gold - route     X - gap     Green - your walk"
                or "Lines unavailable. Follow numbered markers.",12,-y,width,"GameFontHighlightSmall")
        end
        return
    end
    local capacity=math.max(1,math.floor((left:GetHeight()-y-120)/step))
    if focus then
        for i,pin in ipairs(pins) do
            if pin.index==focus then V.pinStart=1+math.floor((i-1)/capacity)*capacity;break end
        end
    end
    local start=math.max(1,math.min(V.pinStart or 1,n-capacity+1))
    local function scrollStops(_,delta)
        local nextStart=math.max(1,math.min(start+(delta<0 and 1 or -1),n-capacity+1))
        if nextStart~=start then V.pinStart=nextStart;M.Render() end
    end
    if n>capacity then left:EnableMouseWheel(true);left:SetScript("OnMouseWheel",scrollStops) end
    U.Label(left,"On this floor  ·  "..#pins.." stops",13,-y,width,"GameFontNormal")
    y=y+24
    for i=start,math.min(n,start+capacity-1) do
        local pin=pins[i];local note=notes[i-#pins]
        local b=U.New("Button",left,nil,"mapStop")
        b:EnableMouseWheel(n>capacity);b:SetScript("OnMouseWheel",n>capacity and scrollStops or nil)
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
            if button~="RightButton" and pin and pin.index then showLoot(d,pin.index);return end
            V.highlight=pin and pin.index;V.slice=nil;V.room=nil
            V.focusPoint=pin or note;V.stackFocus=V.focusPoint
            V.zoom=2;V.stackZoom=2;M.Render()
        end)
        local hints=pin and pinTip(pin) or {note.text,"Click to center the map."}
        hints[#hints+1]="Right-click to zoom to this point."
        U.Tooltip(b,pin and pin.name or "Route note",hints)
        y=y+step
    end
    if n>capacity then
        local prev=U.Button(left,"Prev stops",width/2-2,function() V.pinStart=math.max(1,start-capacity);M.Render() end)
        local nextPage=U.Button(left,"Next stops",width/2-2,function() V.pinStart=math.min(n-capacity+1,start+capacity);M.Render() end)
        prev:SetPoint("TOPLEFT",12,-y);nextPage:SetPoint("LEFT",prev,"RIGHT",4,0)
        prev:SetEnabled(start>1);nextPage:SetEnabled(start+capacity<=n)
    end
    if not V.Capabilities(left).lines then
        U.Label(left,"Route lines unsupported. Use numbered markers and floor links.",12,-left:GetHeight()+50,width,"GameFontHighlightSmall")
        return
    end
    local surveyed=false
    for _,path in ipairs(floorRoutes(selected) or {}) do
        if path.breaks then surveyed=true;break end
    end
    U.Label(left,surveyed and "|cffffce65Floor|r    |cffff8a49X - gap|r    |cff60ff88Your walk|r"
        or "|cffff8a49Dashed|r  Approximate guide only",12,-left:GetHeight()+51,width,"GameFontHighlightSmall")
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
local function paintPlane(layer,tiles,project,depth,deform)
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
                if deform then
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
local routeHeight=R.Height
-- Half-width of the largest screen-aligned square, centered at the sample
-- centroid, that stays inside this projected edge. A slope can make the
-- far side of a cell much narrower than its near side.
local function sampleInset(x,y,u,v,cx,cy)
    local dx,dy=u-x,v-y
    local span=math.abs(dx)+math.abs(dy)
    if span==0 then return 0 end
    return (dx*(cy-y)-dy*(cx-x))/span
end
-- Survey cells use two local axes, including on rotated picture maps.
-- Each vertex has its own height. Leave unsupported cells transparent.
local function reliefLayer(layer,mesh,project,enabled,band,window)
    local pool=layer.facets or {}
    layer.facets=pool
    local n=0
    local v=Enum and Enum.VertexIndex
    if enabled and mesh then
        local a0,a1,b0,b1=unpack(mesh.axes)
        -- On clients without vertex offsets, preserve the original inscribed
        -- sample in every cell instead of collapsing a long run to one square.
        local cells=window.deform and R.Facets(mesh) or mesh.cells
        for i=1,#cells,window.deform and 8 or 6 do
            local sx,sy=window.deform and cells[i+6] or 1,window.deform and cells[i+7] or 1
            local ax,ay,bx,by=a0*sx,a1*sx,b0*sy,b1*sy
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
            if l<=window.right and r>=window.left and t<=window.bottom and u>=window.top
                and (not band or math.max(z,h,k,m)>=band.lo and math.min(z,h,k,m)<=band.hi)
                and r-l>.6 and u-t>.6 and cross*other>0 then
                if cross<0 then c,d,e,f=e,f,c,d end
                n=n+1
                local face=pool[n] or layer:CreateTexture(nil,"BORDER")
                pool[n]=face
                face:ClearAllPoints();face:SetSize(r-l,u-t);face:SetPoint("TOPLEFT",l,-t)
                local light=math.max(.45,math.min(1.25,.87+(z-m)*.09))
                if math.max(z,h,k,m)-math.min(z,h,k,m)>1 then face:SetColorTexture(.12,.73*light,.72*light,.84)
                else face:SetColorTexture(.35*light,.57*light,.77*light,.77) end
                if not window.deform then
                    -- Inscribe a sample in this projected cell. Even for
                    -- rotated picture maps it cannot cover an adjacent gap.
                    local cx,cy=(a+c+e+g)/4,(b+d+f+j)/4
                    local side=2*math.min(sampleInset(a,b,c,d,cx,cy),sampleInset(c,d,g,j,cx,cy),
                        sampleInset(g,j,e,f,cx,cy),sampleInset(e,f,a,b,cx,cy))
                    if side>0 then
                        face:ClearAllPoints();face:SetSize(side,side)
                        face:SetPoint("CENTER",layer,"TOPLEFT",cx,-cy)
                        face:Show()
                    else face:Hide();n=n-1 end
                else
                    face:SetVertexOffset(v.UpperLeft,a-l,t-b)
                    face:SetVertexOffset(v.UpperRight,c-r,t-d)
                    face:SetVertexOffset(v.LowerLeft,e-l,u-f)
                    face:SetVertexOffset(v.LowerRight,g-r,u-j)
                    face:Show()
                end
            end
        end
    end
    for i=n+1,#pool do pool[i]:Hide() end
    return n
end
-- Coarse screen-space priority, rebuilt only on a camera change. The
-- entire floor remains eligible; detail follows the selected room or run.
local function priorities(page,paths,pins,xy,band)
    local weights={}
    local function favor(x,y,z,score)
        if not x or not y or band and z and (z<band.lo or z>band.hi) then return end
        local a,b=xy(x,y,z)
        local c,r=math.floor(a/42),math.floor(b/42)
        for i=c-1,c+1 do
            for j=r-1,r+1 do
                local key=i*65536+j
                local value=score-50*(math.abs(c-i)+math.abs(r-j))
                weights[key]=math.max(weights[key] or 0,value)
            end
        end
    end
    for _,p in ipairs(page.notes) do
        favor(p.x,p.y,p.z,p.to and 640 or p.room and (p.room==V.room and 600 or 230) or 460)
    end
    for _,pin in ipairs(pins) do favor(pin.x,pin.y,pin.z,360) end
    for _,path in ipairs(paths or {}) do
        local active=path==V.followPath or path==V.handoff or V.leg==path.leg and V.leg
        for i=1,#path-1,2 do
            local z=path.heights and path.heights[i]
            local landing=path.breaks and (path.breaks[i] or path.breaks[i+2]) or path.doors and path.doors[i]
            favor(path[i],path[i+1],z,landing and 690 or active and 480 or 190)
        end
    end
    return function(x,y)
        return weights[math.floor(x/42)*65536+math.floor(y/42)] or 0
    end
end
local movePlayer
local function saveCamera()
    -- Store camera preferences, never the transient boss, floor or quest.
    ns.db.settings.dungeonCamera={yaw=V.yaw,pitch=V.pitch,layers=V.layers,spread=V.spread}
    V.camera=ns.db.settings.dungeonCamera
end
local function restoreCamera()
    local camera=ns.db.settings.dungeonCamera
    if camera==V.camera then return end
    V.camera=camera
    if type(camera)~="table" then camera={} end
    V.yaw=type(camera.yaw)=="number" and camera.yaw>=0 and camera.yaw<360 and camera.yaw or nil
    V.pitch=type(camera.pitch)=="number" and camera.pitch>=15 and camera.pitch<=82 and camera.pitch or nil
    V.layers=nil
    if type(camera.layers)=="boolean" then V.layers=camera.layers end
    V.spread=camera.spread==true or nil
end
local function paintStack(panel,d,pages,choose,width,height,selected,lookup,turning)
    local floor=selected.floor or selected.id
    local _,mesh=ns.Forever.Floor(floor)
    local arch=ns.Data.architecture and ns.Data.architecture[floor]
    local caps=V.Capabilities(panel)
    -- Projection uses measured XYZ positions and the camera, independent
    -- of the optional texture deformation API. Only map tiles need it.
    local rotate=V.view=="blueprint" or V.view=="textured" and caps.vertex
    local hasWalls=arch and arch.edges and #arch.edges>0 and caps.lines
    local canPlan=hasWalls or mesh and (caps.lines or caps.vertex)
    local plan=V.blueprint and canPlan
    local mode=plan and (rotate and "3D blueprint" or "Overhead blueprint")
        or (rotate and "3D textures" or "Overhead textures")
    local reason=caps.reason
    if not canPlan then reason="No blueprint available"..(reason and " / "..reason or "") end
    V.render={mode=mode,floor=floor,reason=reason}

    local viewport=U.New("ScrollFrame",panel,nil,"stackViewport")
    viewport:SetPoint("TOPLEFT",12,-48);viewport:SetSize(width,height)
    viewport:EnableMouse(true);viewport:EnableMouseWheel(true)
    local canvas=U.New("Frame",viewport,nil,"floorStackCanvas")
    local zoom=V.stackZoom or 1
    local vw,vh=width,height
    width,height=width*zoom,height*zoom
    canvas:SetSize(width,height);viewport:SetScrollChild(canvas);canvas:SetPoint("TOPLEFT")
    local yaw=math.rad(rotate and (V.yaw or 18) or 0)
    local degrees=rotate and (V.pitch or 40) or 90
    local pitch=math.rad(degrees)
    local tilt,lift=math.sin(pitch),rotate and math.cos(pitch) or 0
    -- Project north with the same rotation and pitch as the floor tiles.
    local compass=U.New("Frame",panel,nil,"floorCompass")
    compass:SetPoint("TOPRIGHT",panel,"TOPRIGHT",-16,-52);compass:SetSize(62,62)
    compass:SetFrameLevel(viewport:GetFrameLevel()+360)
    local northAngle=yaw+math.rad(rotate and 0 or ns.Data.floorNorth[selected.floor or selected.id] or 0)
    local nx,ny=math.sin(northAngle),math.cos(northAngle)*tilt
    local norm=math.sqrt(nx*nx+ny*ny)
    nx,ny=nx/norm,ny/norm
    if caps.lines then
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
    -- A full stack can shrink a selected room to less than a single
    -- badge. Open the surveyed floor at readable scale; all linked floors
    -- remain one click away in the deformable view.
    local showAll=rotate and multiple and (V.layers==true or V.layers==nil and not plan)
    if not showAll then layers={selected};level={[selected]=0} end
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
        if plan and not showAll then
            -- Fit surveyed geometry, not the transparent atlas margins.
            -- Include both ends of tall walls as pitch changes.
            for j=1,hasWalls and #arch.edges or 0,7 do
                local u,v,a,b,z,h=unpack(arch.edges,j,j+5)
                h=math.min(h,z+6*arch.scale)
                include(page,u,v,z);include(page,a,b,z)
                include(page,u,v,h);include(page,a,b,h)
            end
            if mesh then
                local ax,ay,bx,by=unpack(mesh.axes)
                for j=1,#mesh.cells,6 do
                    local x,y,a,b,c,e=unpack(mesh.cells,j,j+5)
                    include(page,x,y,a);include(page,x+ax,y+ay,b)
                    include(page,x+bx,y+by,c);include(page,x+ax+bx,y+ay+by,e)
                end
            end
            if x0==math.huge then include(page,0,0);include(page,1,1) end
        else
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
    local redraw={}
    local function refreshGeometry()
        for _,update in ipairs(redraw) do update() end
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
                if released then saveCamera() end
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
        self.panU,self.panV=nil,nil
        local elapsed=.045
        self:SetScript("OnUpdate",function(frame,dt)
            if not IsMouseButtonDown("LeftButton") then
                frame:SetScript("OnUpdate",nil)
                if refreshGeometry then refreshGeometry() end
                return
            end
            elapsed=elapsed+dt
            if elapsed<.045 then return end
            elapsed=0
            local u,v=GetCursorPosition()
            if u==frame.panU and v==frame.panV then return end
            frame.panU,frame.panV=u,v
            pan(sx+(x-u)/unit,sy+(v-y)/unit)
            if refreshGeometry then refreshGeometry() end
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
    local band
    if plan and mesh and arch then
        local heights=R.Bands(floor,mesh)
        if heights and #heights>2 then
            local index=V.sliceFloor==floor and V.slice and heights[V.slice] and V.slice or 1
            band=index>1 and heights[index] or nil
            local selector=U.Cycle(panel,heights,index,110,function(value)
                V.sliceFloor=floor;V.slice=value;M.Render()
            end)
            selector:SetPoint("TOPRIGHT",-82,-10)
            selector.choiceTitle="Height slices within this floor"
            U.Tooltip(selector,"Blueprint cutaway",{"These eight-yard slices belong to the selected floor.",
                "Bosses and links stay visible for context.",caps.lines and "Dim paths leave the slice." or nil})
        end
    end
    local links=U.New("Frame",canvas,nil,"floorLinks")
    V.viewCenter=viewCenter
    local front=canvas:GetFrameLevel()+(last-first+1)*5+1
    links:SetAllPoints();links:SetFrameLevel(front+5)
    local badge,reserve=markerLayout(links,width,height,last>1 and 58 or 2)
    links.lines=links.lines or {}
    local used=0
    if plan then
        canvas.paper=canvas.paper or canvas:CreateTexture(nil,"BACKGROUND")
        canvas.paper:SetAllPoints();canvas.paper:SetColorTexture(.022,.063,.107,.98);canvas.paper:Show()
    elseif canvas.paper then canvas.paper:Hide() end
    for i=first,last do
        local page=layers[i]
        local active=page==selected
        local layer=U.New("Frame",canvas,nil,"stackArt")
        layer:SetAllPoints();layer:SetFrameLevel(active and front or canvas:GetFrameLevel()+(i-first)*5+1)
        layer:SetAlpha(active and 1 or .57)
        local function xy(x,y,z) return project(page,x,y,z) end
        local pageKey=page.floor or page.id
        local contextArch=not active and plan and caps.lines and ns.Data.architecture[pageKey]
        local outline=contextArch and #contextArch.edges>0
        local blueprint=plan and (active or outline)
        -- A previous render may have left visible textures in this pooled
        -- layer. Clear those images even when the plan needs no tiles.
        local painted=paintPlane(layer,not blueprint and caps.vertex and tilesByPage[page],xy,active and rotate and 7*lift,rotate)
        local paths=floorRoutes(page)
        local pins=active and bossMapPins(d,page)
        if active and (blueprint or mesh and rotate and not turning and V.relief~=false) then
            local surface=U.New("Frame",canvas,nil,"routeSurface")
            surface:SetAllPoints();surface:SetFrameLevel(front+1)
            local window={flat=not rotate,deform=caps.vertex,cutaway=rotate and blueprint and not turning,
                priority=priorities(page,paths,pins,xy,band),contours=true,detail=not turning}
            local limit=blueprint and hasWalls and (turning and 300 or math.max(650,math.floor(vw*vh/145))) or 0
            local function refresh()
                window.left,window.top=V.stackX,V.stackY
                window.right,window.bottom=window.left+vw,window.top+vh
                V.render.patches=reliefLayer(surface,mesh,xy,(rotate or blueprint) and not turning,band,window)
                V.render.used,V.render.visible,V.render.essential,V.render.merged=R.Edges(surface,floor,xy,limit,nil,band,window)
                V.render.walls=surface.wallCount
            end
            redraw[#redraw+1]=refresh
            refresh()
        elseif outline then
            -- Recess adjacent surveyed levels into the same navy scene.
            -- No invented room plates or routes on unmeasured levels.
            local surface=U.New("Frame",layer,nil,"contextContours")
            surface:SetAllPoints()
            local window={flat=true,contours=true}
            local limit=math.floor((turning and 300 or 1100)/(last-first))
            local function refresh()
                window.left,window.top=V.stackX,V.stackY
                window.right,window.bottom=window.left+vw,window.top+vh
                R.Edges(surface,pageKey,xy,limit,nil,nil,window)
            end
            redraw[#redraw+1]=refresh
            refresh()
        end
        if not blueprint or V.room or V.liveRoom then
            roomPlan(layer,page,xy,not painted and not blueprint,not active or not V.room,not blueprint and rotate and 22*scale*lift)
        end
        if active then
            reserve(paths,xy,band)
            drawPaths(layer,paths,xy,false,true,pins,band,d,badge)
        elseif V.routeVisit and V.routeVisit.route then
            local context={}
            for _,path in ipairs(paths or {}) do
                if not path.side and sameRun(path,V.routeVisit) then context[#context+1]=path end
            end
            if #context>0 then drawPaths(layer,context,xy,true,true,nil,nil,d,badge) end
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
            if not blueprint and not painted and not paths and #details(page)==0 and #pins==0 then
                U.Label(layer,"No mapped features for this floor.",width/2-125,-mid,260,"GameFontHighlight")
            end
            for ordinal,pin in ipairs(pins) do
                local levelZ=routeHeight(page.paths,pin,mesh)
                local x,y=xy(pin.x,pin.y,levelZ)
                local mark=U.New("Button",links,"BackdropTemplate","stackBoss")
                mark:SetSize(24,24);badge(mark,x,y)
                mark:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=9})
                mark:SetAlpha(1)
                if pin.cleared then mark:SetBackdropColor(.14,.16,.17,1);mark:SetAlpha(.65)
                elseif pin.upcoming or pin.index and pin.index==V.highlight then mark:SetBackdropColor(.72,.28,.02,1)
                else mark:SetBackdropColor(.1,.05,.02,1) end
                mark:SetBackdropBorderColor(1,.8,.31,1)
                local num=U.Label(mark,(levelZ or not mesh) and tostring(ordinal) or "?",0,0,24,"GameFontNormalSmall")
                num:ClearAllPoints();num:SetPoint("CENTER");num:SetJustifyH("CENTER")
                bossActions(mark,d,pin)
            end
            local occupied={}
            for _,p in ipairs(details(page)) do
                local target=p.to and lookup[p.to]
                if p.text and not target and p.x and p.y then
                    local x,y=xy(p.x,p.y,routeHeight(paths,p))
                    local caption=moveLabel(page,p)
                    local note=U.Button(links,caption,caption=="!" and 23 or 54,function()
                        V.stackFocus=p;V.stackZoom=math.max(2,V.stackZoom or 1)
                        V.slice=nil;V.trace=nil;V.room=nil;M.Render()
                    end,"stackNote")
                    badge(note,x,y)
                    U.Tooltip(note,routeNote(page,p,d))
                end
                if target and target~=page then
                    local x,y=xy(p.x,p.y,routeHeight(paths,p))
                    occupied[#occupied+1]={x,y,target,onward(page,p,target)}
                    local direction=p.label=="v" and "Dn " or p.label=="^" and "Up " or "To "
                    local jump=U.Button(links,direction..target.listIndex,48,function() choose(target.id,onward(page,p,target),p) end,"planeJump")
                    badge(jump,x,y)
                    landingMark(links,jump,p)
                    U.Tooltip(jump,target.name,{"Follow this floor link."})
                    local other=uniqueDoor(target,page)
                    if other and uniqueDoor(page,target) and caps.lines and level[target] then
                        local u,v=project(target,other.x,other.y,routeHeight(floorRoutes(target),other))
                        -- A dashed connector means a paired transition,
                        -- never a walkable segment in world space.
                        local length=math.sqrt((u-x)^2+(v-y)^2)
                        if length>1 then
                            local n=math.min(40,math.max(1,math.ceil(length/10)))
                            for dash=0,n-1 do
                                local a,b=dash/n,(dash+.6)/n
                                used=used+1
                                local line=links.lines[used] or links:CreateLine(nil,"OVERLAY")
                                links.lines[used]=line
                                line:SetStartPoint("TOPLEFT",links,x+(u-x)*a,-y-(v-y)*a)
                                line:SetEndPoint("TOPLEFT",links,x+(u-x)*b,-y-(v-y)*b)
                                line:SetColorTexture(.42,1,.68,.95);line:SetThickness(2);line:Show()
                            end
                        end
                    end
                end
            end
            continuations(links,xy,paths,pages,page,choose,occupied,badge)
            if tracksPlayer(page) then
                local marker=U.New("Frame",links,nil,"stackPlayer")
                marker:SetSize(23,23);marker:SetFrameLevel(links:GetFrameLevel()+10)
                marker.icon=marker.icon or marker:CreateTexture(nil,"OVERLAY")
                marker.icon:SetAllPoints();marker.icon:SetTexture("Interface\\Minimap\\Rotating-MinimapArrow")
                marker:EnableMouse(false);marker.map=page.id
                marker.rooms=details(page);marker.plane=xy
                marker.project=function(x,y,facing,z)
                    -- A flat projection needs no guessed elevation. On an angled
                    -- view, do not snap the player to an ambiguous stacked path.
                    local height=not rotate and 0 or R.LocalZ(page.floor or page.id,z) or routeHeight(nil,{x=x,y=y},mesh)
                    if not height then return end
                    local u,v=xy(x,y,height)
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
            local pivot=viewCenter()
            update();V.stackX=nil;V.stackY=nil
            if label~="Find me" then saveCamera() end
            if V.trace then
                V.stackFocus=V.trace.center
            elseif not V.stackFocus and (V.stackZoom or 1)>1 then
                V.stackFocus=pivot
            end
            M.Render()
        end,"planeControl")
        button:SetPoint("BOTTOMLEFT",offset,10);offset=offset+w+4
        return button
    end
    if rotate then
        control("Turn left",74,function() V.yaw=(math.deg(yaw)-15)%360 end)
        control("Turn right",80,function() V.yaw=(math.deg(yaw)+15)%360 end)
        control("Tilt -",60,function() V.pitch=math.max(15,degrees-10) end):SetEnabled(degrees>15)
        control("Tilt +",60,function() V.pitch=math.min(82,degrees+10) end):SetEnabled(degrees<82)
    end
    if multiple and rotate then
        control(showAll and "One floor" or "All floors",90,function()
            V.layers=not showAll;V.stackZoom=1;V.trace=nil
        end)
        if showAll then control(V.spread and "Closer" or "Separate",78,function() V.spread=not V.spread end) end
    end
    control("Fit",56,function()
        V.trace=nil;V.stackFocus=nil;V.focusPoint=nil;V.zoom=1;V.panX=0;V.panY=0
        V.yaw=nil;V.pitch=nil;V.spread=nil;V.layers=nil;V.slice=nil;V.sliceFloor=nil
        V.stackZoom=nil;V.stackX=nil;V.stackY=nil
    end)
    if tracksPlayer(selected) then
        local find=control("Find me",72,function()
            local map,x,y=mapPosition(selected.id)
            if map==selected.id and x and y then
                V.trace=nil;V.room=nil;V.layers=false
                local floor,a,b,h=R.Player()
                local key=selected.floor or selected.id
                if floor~=key then h=nil end
                V.sliceFloor=key;V.slice=1
                if h and V.blueprint then
                    for _,row in ipairs(R.Bands(key,mesh) or {}) do
                        if row.lo and h>=row.lo and h<row.hi then V.slice=row.value;break end
                    end
                end
                V.stackFocus={x=x,y=y,z=h};V.stackZoom=2.5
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
    local legend
    if V.previewModel and plan and rotate then
        legend="3D preview. Click 3D Blueprint to keep it."
    elseif not caps.lines then
        legend="Line drawing unavailable. Use floor markers."
    elseif plan then
        legend=band and "Height slice. Blank areas have no survey here."
            or "Blank areas have no survey."
    elseif not canPlan then legend="No architectural survey. Use mapped landmarks." end
    if legend then
        local w=panel:GetWidth()-offset-10
        if w>=140 then
            local note=U.Label(panel,legend,offset+3,-panel:GetHeight()+38,w-3,"GameFontHighlightSmall")
            note:SetMaxLines(2)
        else
            local more=U.Button(panel,"?",28,function() end,"blueprintHelp")
            more:SetPoint("BOTTOMLEFT",offset,10)
            U.Tooltip(more,mode,{legend,reason})
        end
    end
    local function magnify(delta)
        local nextZoom=math.max(1,math.min(6,zoom+delta))
        if nextZoom==zoom then return end
        V.stackX=(V.stackX+vw/2)*nextZoom/zoom-vw/2
        V.stackY=(V.stackY+vh/2)*nextZoom/zoom-vh/2
        V.stackZoom=nextZoom;M.Render()
    end
    local minus=U.Button(panel,"-",28,function() magnify(-.5) end,"stackZoom")
    minus:SetPoint("TOPRIGHT",-48,-10);minus:SetEnabled(zoom>1)
    local plus=U.Button(panel,"+",28,function() magnify(.5) end,"stackZoom")
    plus:SetPoint("TOPRIGHT",-14,-10);plus:SetEnabled(zoom<6)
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
    if not marker.plane or not V.Capabilities(marker).lines then return end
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
    local map,x,y,picture,z=mapPosition(marker.map)
    local area=marker.area
    if map==marker.map and type(x)=="number" and type(y)=="number" and x>=0 and x<=1 and y>=0 and y<=1 then
        marker:ClearAllPoints()
        local facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing(),0) or 0
        local px,py
        if marker.project then
            if not picture and type(UnitPosition)=="function" then
                local ok,_,_,height=pcall(UnitPosition,"player")
                if ok then z=ns.Safe(height) end
            end
            px,py,facing=marker.project(x,y,facing,z)
            if not px then
                marker.icon:Hide();currentRoom(marker,x,y);ns.After("instanceMapPlayer",movePlayer,.2);return
            end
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
    restoreCamera()
    V.viewCenter=nil
    V.mapPinCache={}
    V.player=nil
    local firstView=V.mapContext~=d.slug
    if firstView then
        V.highlight=nil;V.focusPoint=nil;V.trace=nil
        V.leg=nil;V.routeVisit=nil;V.backVisit=nil;V.backFloor=nil;V.mapContext=d.slug;V.room=nil;V.pinStart=nil
        V.run=nil;V.landing=nil;V.slice=nil
        V.zoom=1;V.panX=0;V.panY=0;V.artChecked=false
        V.mapID=nil;V.mapChosen=false;V.stackZoom=nil;V.stackFloor=nil;V.stackFocus=nil
    end
    local pages=V.MapPages(d);local lookup,rows={},{}
    for index,page in ipairs(pages) do
        prepareRun(page,V.run)
        lookup[page.id]=page;page.listIndex=index
        if page.floor then lookup[page.floor]=page end
        rows[#rows+1]={value=page.id,label=index..". "..page.name,subtitle=page.id==V.mapFloor and "Your current floor" or nil,
            icon="Interface\\Icons\\INV_Misc_Map_01"}
    end
    local selected=lookup[V.mapID] or lookup[V.mapFloor] or pages[1]
    local focus,focusPin=V.targetBoss
    if focus then V.routeVisit=nil end
    if V.targetBoss then
        V.room=nil;V.pinStart=nil;V.mapChosen=false;V.zoom=1;V.panX=0;V.panY=0;V.slice=nil
        V.stackX=nil;V.stackY=nil;V.stackFocus=nil;V.stackZoom=1
        for _,page in ipairs(pages) do
            for _,pin in ipairs(bossMapPins(d,page)) do
                if pin.index==V.targetBoss then selected=page;focusPin=pin;V.mapChosen=true;break end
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
        V.leg=nil;V.routeVisit=path;V.focusPoint=nil;V.targetBoss=nil;V.trace=nil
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
        if focusPin then
            V.focusPoint=focusPin;V.stackFocus=focusPin;V.zoom=2;V.stackZoom=2
        end
        if selected and selected.paths and selected.paths[1] and selected.paths[1].leg then
            V.leg=nil
            for i,path in ipairs(selected.paths) do
                local pin=R.Pin(bossMapPins(d,selected),path.encounter)
                if pin and pin.index==focus then
                    V.leg=i
                    if i==3 then focusPassage() end
                    break
                end
            end
        end
    end
    local caps=V.Capabilities(left)
    local key=selected and (selected.floor or selected.id)
    local arch=key and ns.Data.architecture and ns.Data.architecture[key]
    local canPlan=(caps.lines and arch and arch.edges and #arch.edges>0)
        or ((caps.lines or caps.vertex) and ns.Data.floorRelief[key])
    -- Resolve the requested view for this floor only. Visiting an unsurveyed
    -- wing must not overwrite the preferred view for the next mapped room.
    local preferred=ns.db.settings.dungeonMapMode
    -- Older flat-only clients could leave the journal pinned in 2D. Offer
    -- one surveyed dungeon preview, without changing that saved preference.
    if firstView then V.previewModel=nil end
    if canPlan and d.kind~="raid" and not ns.db.dungeonModelSeen then
        ns.db.dungeonModelSeen=true
        if preferred=="map" then V.previewModel=true end
    end
    if V.previewModel and canPlan and preferred=="map" then preferred="blueprint" end
    if not preferred or preferred=="auto" then preferred=ns.db.settings.dungeonBlueprint~=false and "blueprint" or "map" end
    local textured=selected and caps.vertex and #(floorTiles(selected) or {})>0
    local available={map=true,plan=canPlan,blueprint=canPlan,textured=textured}
    local actual=available[preferred] and preferred or canPlan and "blueprint"
        or textured and "textured" or "map"
    V.view=actual
    V.blueprint=actual=="plan" or actual=="blueprint"
    V.stack=actual~="map" and d.slug or nil
    V.handoff=galleryHandoff(selected)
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
    if not stacked then
        local reason=not canPlan and ("No blueprint available"..(caps.reason and " / "..caps.reason or "")) or caps.reason
        V.render={mode="2D",floor=key,reason=reason}
    end
    if selected and not arch and not ns.Data.floorRelief[key] then title="No 3D survey - "..title
    elseif selected and not R.Current() then title="Reference "..ns.Data.surveyBuild.." - "..title end
    local vw,vh=panel:GetWidth()-24,height-97
    if step and #steps>1 then
        itinerary(panel,vw,steps,step,chooseFloor)
        vh=vh-45
    end
    local x=12
    local choices={
        {"map","2D Map",76,"Overhead map with floor and route markers."},
        {"plan","Blueprint",90,"Overhead floor survey. Teal marks changes in elevation."},
        {"blueprint","3D Blueprint",112,"Right-drag to turn and tilt. Floor spacing is schematic."},
        {"textured","3D Textured",110,"Tilt the client's map tiles and view linked floors."}
    }
    for _,row in ipairs(choices) do
        local id,label,w=row[1],row[2],row[3]
        local enabled=selected and available[id] and true or false
        local button=U.Button(panel,label,w,function()
            if not enabled then return end
            local pivot=V.trace and V.trace.center or V.viewCenter and V.viewCenter()
            if pivot then V.stackFocus=pivot;V.focusPoint=pivot end
            V.stackX=nil;V.stackY=nil
            if stacked then V.zoom=math.min(3,V.stackZoom or 1) else V.stackZoom=V.zoom end
            ns.db.dungeonModelSeen=true;V.previewModel=nil
            ns.db.settings.dungeonBlueprint=id=="plan" or id=="blueprint"
            ns.Preferences.Set("dungeonMapMode",id)
            M.Render()
        end,"mapMode")
        button:SetPoint("TOPLEFT",x,-10);x=x+w+4
        button:SetEnabled(enabled)
        if not enabled and button.SetMotionScriptsWhileDisabled then button:SetMotionScriptsWhileDisabled(true) end
        if enabled and id==actual then button:LockHighlight() end
        local help={row[4]}
        if not enabled then
            help[1]=not selected and "No interior map for this instance."
                or id=="textured" and not caps.vertex and "This client cannot tilt map tiles. Use 3D Blueprint on surveyed floors."
                or id=="textured" and "No map tiles for this floor."
                or not caps.lines and "This client cannot draw the surveyed outlines."
                or "No surveyed geometry for this floor."
        else
            help[2]="Wheel to zoom. Drag to pan. Middle-click to fit."
            if id=="plan" or id=="blueprint" then
                help[3]="Amber frames mark openings, not access. Blank areas are unsurveyed."
            end
        end
        U.Tooltip(button,label,help)
    end
    local right=stacked and (V.blueprint and 200 or 82) or 145
    local headingWidth=math.max(15,panel:GetWidth()-x-right-4)
    local titlePanel=U.New("Frame",panel,nil,"mapCaption")
    titlePanel:SetPoint("TOPLEFT",x+4,-10);titlePanel:SetSize(headingWidth,26);titlePanel:EnableMouse(true)
    local heading=U.Label(titlePanel,title,0,-5,headingWidth,"GameFontNormalSmall")
    heading:SetMaxLines(1)
    U.Tooltip(titlePanel,title,{"Choose a floor or inspect a marked approach from the boss pin.",
        preferred~=actual and "Preferred view unavailable here. It returns on supported floors." or nil})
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
    viewport:SetPoint("TOPLEFT",12,-47);viewport:SetPoint("BOTTOMRIGHT",-12,50+(step and #steps>1 and 45 or 0))
    viewport:EnableMouse(true);viewport:EnableMouseWheel(true)
    viewport:SetScript("OnMouseWheel",function(_,delta) zoom(delta*.25) end)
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
        local badge,reserve=markerLayout(art,vw*factor,vh*factor)
        if area then
            roomPlan(art,selected,function(x,y) return area.x+x*area.width,area.y+y*area.height end,art.schematic)
            links=markers(art,selected,area,lookup,chooseFloor,badge,d)
        end
        if area and paths then
            reserve(paths,function(x,y) return area.x+x*area.width,area.y+y*area.height end)
            drawPaths(art,paths,function(x,y) return area.x+x*area.width,area.y+y*area.height end,false,false,pins,nil,d,badge)
            continuations(art,function(x,y)
                return area.x+math.max(32,math.min(area.width-32,x*area.width)),
                    area.y+math.max(16,math.min(area.height-16,y*area.height))
            end,paths,pages,selected,chooseFloor,links,badge)
            local survey=paths[1] and paths[1].heights
            local hint=not caps.lines and "Route lines unavailable. Use numbered markers and floor links."
                or survey and "Gold follows surveyed terrain. Orange crosses mark gaps. Check doors in game."
                or "Dashed segments are guide references only."
            U.Tooltip(fit,"Fit route",{hint,"Start and Resume mark the direction of travel."})
        end
        if area and tracksPlayer(selected) then
            local marker=U.New("Frame",art,nil,"dungeonPlayer")
            marker:SetSize(20,20);marker:SetFrameLevel(art:GetFrameLevel()+10)
            marker.icon=marker.icon or marker:CreateTexture(nil,"OVERLAY")
            marker.icon:SetAllPoints();marker.icon:SetTexture("Interface\\Minimap\\Rotating-MinimapArrow")
            marker:EnableMouse(false);marker.map=selected.id;marker.area=area
            marker:SetPoint("CENTER");marker.icon:Hide();V.player=marker
            ns.After("instanceMapPlayer",movePlayer,0)
            local find=U.Button(panel,"Find me",76,function()
                local id,x,y=mapPosition(selected.id)
                if id~=selected.id or not x or not y then
                    ns.Message("No player position reported for this floor.");return
                end
                V.trace=nil;V.room=nil;V.zoom=2.5;V.focusPoint={x=x,y=y};M.Render()
            end,"mapFind")
            find:SetPoint("TOPLEFT",16,-51);find:SetFrameLevel(art:GetFrameLevel()+14)
            U.Tooltip(find,"Find me",{"Center on the player arrow."})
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
                badge(pin,area.x+boss.x*area.width,area.y+boss.y*area.height)
            end
        end
        if art.schematic and area then U.Label(art,"Approximate room layout",12,-10,vw-30,"GameFontHighlightSmall") end
        viewport:SetHorizontalScroll(math.max(0,math.min(V.panX or 0,vw*(factor-1))))
        viewport:SetVerticalScroll(math.max(0,math.min(V.panY or 0,vh*(factor-1))))
        viewport:SetScript("OnMouseDown",function(self,button)
            if button=="MiddleButton" then
                V.trace=nil;V.focusPoint=nil;V.zoom=1;V.panX=0;V.panY=0;M.Render();return
            end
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
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"quests") then refreshFloor() end
end)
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
-- A quest may refer to an encounter's room, an event or the boss itself.
-- Link the landmark only when the text and the selected run are unambiguous.
-- Looking up the authored stops must not move the player's current map.
local function questEncounter(d,q)
    local text=((q.goal or "").."\n"..(q.note or "")):lower()
    -- Introductions name the next quest. A report about a boss or a stack
    -- of items bearing its name also gives no reason to visit that boss.
    if text:find("introductory step leading to ",1,true) or text:find("leads to ",1,true) then return end
    local target,boss
    for index,b in ipairs(d.encounters or {}) do
        local name=b.name
        local first=name and name~="" and text:find("%f[%w]"..name:lower():gsub("(%W)","%%%1").."%f[%W]")
        if first then
            local before=text:sub(1,first-1)
            if target or before:match("about $") or before:match("don't kill $") or before:match("collect %d+ [^%.\n]+ of $") then return end
            target,boss=index,b
        end
    end
    if not target then return end
    local match
    for _,floor in ipairs(ns.Data.dungeonMinimapFloors[boss.instanceID or d.instanceID] or {}) do
        local page={id=floor}
        prepareRun(page,V.mapContext==d.slug and V.run or nil)
        for _,pin in ipairs(page.stops) do
            local same=pin.name==boss.name and not (pin.ids and pin.ids[1])
            for _,id in ipairs(pin.ids or {}) do
                if id==boss.id or id==boss.eventID then same=true end
            end
            if same then
                if match then return end
                match=pin
            end
        end
    end
    if match then return target,boss.name,match.note end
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
                rows[#rows+1]={value=id,questID=id,label=labels[id],badges=badges,subtitle=subtitle,section=heading,icon=questGroups[state].icon}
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
        for encounter,rule in pairs(ns.Data.routeInstructions) do
            if rule.quest==q.id then
                local fact=ns.Data.editorial.quests[q.id]
                local tip,stage=R.Instruction({encounter=encounter})
                if fact and fact.objective==encounter then
                    local context=stage=="done" and "Turned in" or stage=="deferred" and "Return deferred"
                        or stage=="skipped" and "Pickup skipped" or stage=="blocked" and "Check requirements"
                        or "Turn-in - "..fact.returnNPC
                    M.Line("Wowhead Forever - "..fact.count.." kill. "..context..".","GameFontNormalSmall")
                end
                if stage~="done" and stage~="blocked" then M.Line(tip,"GameFontHighlightSmall") end
            end
        end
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
        local fresh=ns.Journey.NoteFilter()
        local function instruction(text,font)
            local line=fresh(text)
            if line then M.Line(line,font) end
        end
        local shown=false
        if state==1 or state==2 then
            local objectives=ns.API.Call("C_QuestLog","GetQuestObjectives",q.id)
            for _,objective in ipairs(type(objectives)=="table" and objectives or {}) do
                local text=ns.Safe(objective.text)
                if type(text)=="string" and text~="" then
                    M.Line((ns.Safe(objective.finished)==true and "Completed · " or "")..text)
                    fresh(text);shown=true
                end
            end
        end
        if q.goal then instruction(q.goal,shown and "GameFontHighlightSmall" or nil)
        elseif not shown then M.Line("Objective details unavailable.") end
        instruction(q.note,"GameFontHighlightSmall")
        instruction(ns.Data.questFieldTips[q.id],"GameFontHighlightSmall")
        if state==2 then
            for _,line in ipairs(ns.Journey.QuestSourceLines(q.id,true)) do instruction(line,"GameFontHighlightSmall") end
        end
        local point=q.objectiveAt
        if point then
            instruction(point.place or point.zone,"GameFontHighlightSmall")
            if point.map and point.x and point.y then M.Action("Show objective on map",function() C.Map(point) end,210) end
        end
        local index,name,hint=questEncounter(d,q)
        if index then
            local button=M.Action("Show "..name.." on map",function()
                M.OpenPage("Dungeons",function()
                    V.targetBoss=index;V.artChecked=false;V.tab="map"
                end)
            end,math.min(M.width-24,380))
            U.Tooltip(button,name,{"Open the encounter marker for this quest reference.",hint})
        end
        if state~=1 then questLocation("Turn-in",q.turnIn,q.turnInAt,"Show turn-in") end
        local fixed={}
        for _,r in ipairs(q.rewards or {}) do
            if type(r)=="table" and r.id then fixed[#fixed+1]=ns.Forever.DungeonReward(q,r,d.slug,"fixed") end
        end
        if #fixed>0 then
            section(q.rewardLayoutUnknown and "Listed rewards" or "Fixed rewards")
            C.ItemTiles(fixed,function(item) ns.ItemCompare.Show(item) end,nil,states[q.id]~=6,
                ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec))
        end
        local rewards={}
        for _,r in ipairs(q.choice or {}) do
            rewards[#rewards+1]=ns.Forever.DungeonReward(q,r,d.slug,"choice")
        end
        local listedFallback=#rewards==0 and #fixed==0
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
local function showClassAdvice(rows)
    for _,row in ipairs(rows) do
        section(row.title)
        M.Line(row.text,"GameFontHighlight")
    end
end
local function totemPlan(d,boss)
    if ns.State.class=="SHAMAN" and ns.API.Client().supported then return ns.TotemPlans.Get(d,boss) end
end
local function showTotemPlan(plan,pack)
    M.Line(ns.TotemPlans.Summary(plan,pack),"GameFontNormal")
    M.Line(plan[4],"GameFontHighlight")
end
-- A manual what-if pull. Keep selections in this visit to the journal,
-- independent of the live guide, character settings and encounter state.
local function totemPull(d)
    local P=ns.TotemPlans
    local options,names,bosses={},{},{}
    for _,boss in ipairs(d.encounters) do if boss.npc then bosses[boss.npc]=true end end
    for id in pairs(ns.Data.totemCasts[d.instanceID] or {}) do
        if not bosses[id] and not P.Alias(d,id) and P.Selectable(id) then
            options[#options+1]={value=id,label=ns.Data.totemNpcNames[id].." ("..id..")"}
        end
    end
    table.sort(options,function(a,b) return a.label<b.label end)
    local selected=V.totemPull or {}
    for i,mob in ipairs(selected) do names[i]=ns.Data.totemNpcNames[mob.id] end
    local pack=P.Pull(d,selected)
    M.Heading("Trash pulls")
    M.Line("Preview a pull by adding observed creatures. Verify which ones are hostile and grouped. The live guide checks your learned spells.","GameFontHighlightSmall")
    if #selected<40 and #options>0 then
        local choose=U.Cycle(M.body,options,nil,math.min(294,M.width-18),function(id)
            if V.context~=d.slug then return end
            selected[#selected+1]={id=id}
            V.totemPull=selected;M.Render()
        end,"Add a creature")
        choose.choiceTitle="Observed in "..d.name
        choose:SetPoint("TOPLEFT",8,M.y);M.y=M.y-choose:GetHeight()-4
    end
    if pack then
        M.Action("Clear pull",function() V.totemPull=nil;M.Render() end,120)
        M.Line(table.concat(names,", "))
    end
    return pack
end
local function totemPreparation(d)
    local P=ns.TotemPlans
    local pack=totemPull(d)
    showTotemPlan(P.Get(d),pack)
    for _,item in ipairs(pack or {}) do
        M.Line(item.source.." - "..item.reason..". "..item.tip,"GameFontHighlightSmall")
    end
    if pack and not pack[1] then M.Line("No specific cast advice for this group. Use the dungeon setup.","GameFontHighlightSmall") end
    for i,boss in ipairs(d.encounters) do
        local plan=P.Get(d,boss)
        if plan then
            local index=i
            M.Heading(i..". "..boss.name)
            showTotemPlan(plan)
            local advice=D.ClassAdvice(d,boss)
            if advice then showClassAdvice(advice) end
            M.Action("Bosses & Loot",function() showLoot(d,index) end,166)
        end
    end
end
-- A reference preview may show a spell the character has not learned.
-- Use the same element priorities as the pull planner, but keep that status
-- explicit and leave the live HUD and its role selection untouched.
local function previewSpell(spell)
    local bank=Enum and Enum.SpellBookSpellBank and ns.Safe(Enum.SpellBookSpellBank.Player)
    local complete=type(bank)=="number"
    if complete then
        for i=#spell,4,-1 do
            local known=ns.Safe((ns.API.Call("C_SpellBook","IsSpellKnown",spell[i],bank)))
            if known==true then return spell[i],"Learned" end
            if known~=false then complete=false end
        end
    end
    return spell[4],complete and "Not learned" or "Check spellbook"
end
local function previewRole(mode,plan,pack,x,width)
    local P=ns.TotemPlans
    local entries,slots={},{}
    P.Offer(plan,mode,pack,function(key,reason,tip)
        local spell=P.spells[key]
        if slots[spell[1]] then return end
        slots[spell[1]]=true
        entries[#entries+1]={spell=spell,reason=reason or spell[3],tip=tip}
    end)
    local damage=mode=="dps"
    local panel=U.Panel(M.body,width,160,x,M.y,"totemPreview")
    if damage then panel:SetBackdropColor(.15,.084,.04,1);panel:SetBackdropBorderColor(.85,.53,.22,1)
    else panel:SetBackdropColor(.035,.115,.105,1);panel:SetBackdropBorderColor(.25,.67,.55,1) end
    local title=U.Label(panel,damage and "DPS" or "Healing",10,-12,width-20,"GameFontNormalLarge")
    title:SetJustifyH("CENTER")
    if damage then title:SetTextColor(1,.75,.42) else title:SetTextColor(.55,.95,.79) end
    local columns=math.max(1,math.min(#entries,math.floor((width-16)/(120*ns.db.settings.textScale))))
    local y=title:GetStringHeight()+25
    for first=1,#entries,columns do
        local count=math.min(columns,#entries-first+1)
        local w=math.floor((width-16)/count)
        local h=0
        for i=1,count do
            local entry=entries[first+i-1]
            local spell=entry.spell
            local id,status=previewSpell(spell)
            local tile=U.New("Frame",panel,nil,"totemIcon")
            tile:SetPoint("TOPLEFT",8+(i-1)*w,-y);tile:SetWidth(w);tile:EnableMouse(true)
            tile.rim=tile.rim or tile:CreateTexture(nil,"BACKGROUND")
            tile.rim:SetSize(50,50);tile.rim:SetPoint("TOP",0,0)
            if status=="Learned" then tile.rim:SetColorTexture(.93,.72,.35,1)
            else tile.rim:SetColorTexture(.44,.43,.4,1) end
            tile.icon=tile.icon or tile:CreateTexture(nil,"ARTWORK")
            tile.icon:SetSize(46,46);tile.icon:SetPoint("TOP",0,-2);tile.icon:SetTexCoord(.07,.93,.07,.93)
            local icon=ns.Safe((ns.API.Call("C_Spell","GetSpellTexture",id)))
            tile.icon:SetTexture(icon or 134400)
            tile.icon:SetDesaturated(status=="Not learned")
            local name=U.Label(tile,spell[2]:gsub(" Totem$",""),3,-57,w-6,"GameFontHighlight")
            name:SetJustifyH("CENTER")
            local top=60+name:GetStringHeight()
            local note=U.Label(tile,status,3,-top,w-6,"GameFontHighlightSmall")
            note:SetJustifyH("CENTER")
            if status=="Learned" then note:SetTextColor(.58,.93,.64)
            else note:SetTextColor(.95,.77,.49) end
            tile:SetHeight(top+note:GetStringHeight()+4)
            h=math.max(h,tile:GetHeight())
            U.Tooltip(tile,spell[2],{spell[1].." - "..status,entry.reason,entry.tip})
            C.RelayWheel(tile,M.body.journalScroll)
        end
        y=y+h+10
    end
    return panel,y+3
end
local function totemPreview(d)
    local index=V.totemBoss or 1
    local choices={{value=0,label="Trash pulls"}}
    for i,boss in ipairs(d.encounters) do choices[#choices+1]={value=i,label=i..". "..boss.name} end
    local plan=ns.TotemPlans.Get(d,d.encounters[index])
    M.Line(ns.db.settings.totemGuide==false
        and "Enable Dungeon totem HUD in Settings to show it in party dungeons."
        or "The Shaman HUD appears automatically in party dungeons.","GameFontHighlightSmall")
    local width=M.width-16
    local wrap=width<744
    local chooser=U.Cycle(M.body,choices,index,wrap and width or width-500,function(i)
        if V.context~=d.slug then return end
        V.totemBoss=i;M.Render()
    end)
    chooser.choiceTitle="Choose a boss or trash pulls"
    chooser:SetPoint("TOPLEFT",8,M.y)
    if wrap then M.y=M.y-chooser:GetHeight()-5 end
    local right=U.Button(M.body,"All encounter notes",wrap and math.floor(width*.38) or 184,function()
        V.totemNotes=true;M.Render()
    end)
    right:SetPoint("TOPRIGHT",-8,M.y)
    local position=U.Button(M.body,"Position HUD",wrap and math.floor(width*.28) or 140,function()
        ns.TotemHUD.PositionDemo()
    end)
    position:SetPoint("TOPRIGHT",right,"TOPLEFT",-6,0)
    U.Tooltip(position,"Position HUD",{"Drag the HUD into place. Outside a dungeon, the preview lasts 20 seconds."})
    local loot=U.Button(M.body,"Bosses & Loot",wrap and math.floor(width*.34)-12 or 158,function() showLoot(d,index) end)
    loot:SetPoint("TOPRIGHT",position,"TOPLEFT",-6,0)
    if index==0 and #D.Trash(d).loot==0 then
        loot:SetEnabled(false)
        U.Tooltip(loot,"No zone-wide loot listed")
    end
    M.y=M.y-math.max(wrap and 0 or chooser:GetHeight(),right:GetHeight(),position:GetHeight(),loot:GetHeight())-12
    local pack=index==0 and totemPull(d) or nil
    local w=math.floor((width-12)/2)
    local left,lh=previewRole("dps",plan,pack,8,w)
    local healing,rh=previewRole("healer",plan,pack,20+w,w)
    local height=math.max(lh,rh)
    left:SetHeight(height);healing:SetHeight(height)
    M.y=M.y-height-12
    local lead=pack and pack[1]
    M.Line(lead and lead.source.." - "..lead.reason..". "..lead.tip or plan[4],"GameFontHighlight")
end
local function classPreparation(d,plan,top,height)
    local shaman=totemPlan(d)
    local preview=shaman and not V.totemNotes
    local pane=C.Pane(M.body,M.width-16,height,8,top,"dungeonPreparation",not preview)
    C.Read(pane,function()
        M.Line(plan.title.." - "..d.name,"GameFontNormalLarge")
        if preview then return totemPreview(d) end
        if shaman then
            local back=U.Button(M.body,"Back to HUD preview",190,function() V.totemNotes=nil;M.Render() end)
            back:SetPoint("TOPLEFT",8,M.y)
            M.y=M.y-back:GetHeight()-6
        end
        if not plan.tools then return totemPreparation(d) end
        local summary="Learned "..plan.learned.." of "..plan.tools.." listed spells"
        if plan.unknown==plan.tools then summary="Spellbook unavailable. Check your spells before the pull."
        elseif plan.unknown>0 then summary=summary.."  -  "..plan.unknown.." unconfirmed" end
        M.Line(summary,"GameFontHighlightSmall")
        if shaman then return totemPreparation(d) end
        for _,entry in ipairs(plan) do
            local index=entry.index
            M.Heading(index..". "..entry.name)
            showClassAdvice(entry.rows)
            M.Action("Bosses & Loot",function() showLoot(d,index) end,166)
        end
    end,d.slug..(preview and ":totemPreview:"..(V.totemBoss or 1) or ":classPreparation"))
    M.y=top-height-8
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
            local extra=#D.RaidEvidence(d,boss,true)
            if extra>0 then subtitle=(count>0 and count.." listed + " or "")..extra.." additional" end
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
    local requested=V.requestedItem
    local profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)
    C.Read(right,function()
        if not boss then M.Line("No sourced encounters for this dungeon.");return end
        M.Line(boss.name,"GameFontNormalLarge")
        if boss.eventName and boss.eventName~=boss.name then
            M.Line("Encounter - "..ns.UI.DisplayText(boss.eventName),"GameFontHighlightSmall")
        end
        if boss.wing and boss.wing~=d.name then M.Line(boss.wing,"GameFontHighlightSmall") end
        local tactics=totemPlan(d,boss)
        if tactics then showTotemPlan(tactics) end
        local advice=D.ClassAdvice and D.ClassAdvice(d,boss)
        if advice then showClassAdvice(advice) end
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
        if state and boss.eventID then
            M.RaidLootEvidence(d,boss,section,requested)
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
local function hasSurvey(d)
    local function measured(instance)
        for _,floor in ipairs(ns.Data.dungeonMinimapFloors[instance] or {}) do
            if ns.Data.floorRelief[floor] or ns.Data.architecture[floor] then return true end
        end
    end
    if measured(d.instanceID) then return true end
    for _,wing in ipairs(d.maps or {}) do if measured(wing.instanceID) then return true end end
    for _,boss in ipairs(d.encounters or {}) do if measured(boss.instanceID) then return true end end
end
local function detail(d,entries,position)
    if V.context~=d.slug then
        V.totemPull,V.totemNotes,V.totemBoss=nil,nil,nil
        V.context=d.slug;V.mapContext=nil;V.mapChosen=false;V.artChecked=false;V.zoom=1;V.panX=0;V.panY=0;V.item=nil;V.maps[d.slug]=nil
    end
    local heading=M.y
    local tab=V.tab or "quests"
    local plan=D.ClassPreparation and D.ClassPreparation(d)
    if not plan and totemPlan(d) then plan={title="Shaman totems",label="Totems"} end
    if tab=="preparation" and not plan then tab="loot";V.tab=tab end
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
    local surveyed=hasSurvey(d)
    local options={
        {value="quests",label="Quests",icon="Interface\\Icons\\INV_Misc_Book_09"},
        {value="loot",label="Bosses & Loot",icon="Interface\\Icons\\INV_Misc_Bag_10"},
        {value="map",label=surveyed and "Map & 3D" or "Map",icon="Interface\\Icons\\INV_Misc_Map_01",
            tooltip={surveyed and "Choose 3D Blueprint on surveyed floors. Right-drag to turn and tilt."
                or "No surveyed 3D model. Check the available maps and landmarks."}},
    }
    if plan then options[#options+1]={value="preparation",label=plan.label} end
    local width=math.min(#options*150,M.width-150)
    local tabs=U.Options(M.body,options,tab,width,function(value)
        if value~=V.tab then M.OpenPage("Dungeons",function() V.tab=value end) end
    end,#options)
    local tabsTop=heading-math.max(back:GetHeight(),choose:GetHeight())-8
    tabs:SetPoint("TOPLEFT",8,tabsTop)
    local level=U.Label(M.body,D.LevelText(d),width+22,tabsTop-10,M.width-width-36,"GameFontHighlightSmall")
    local top=tabsTop-math.max(tabs:GetHeight(),level:GetStringHeight()+8)-8
    local height=math.max(200,M.scroll:GetHeight()+top-32)
    if tab=="preparation" then return classPreparation(d,plan,top,height) end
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
