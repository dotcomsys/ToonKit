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
-- Source roots are instance/GameMap IDs. NativeMaps converts them to UIMap
-- roots before group/floor lookup; entrance zones never stand in for interiors.
function V.MapPages(d)
    local current=D.Current and D.Current()
    local floor=current and current.slug==d.slug and ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    if V.mapFloor~=floor then
        V.mapFloor=floor;V.maps={};V.artChecked=false
        if not V.mapChosen and type(floor)=="number" then V.mapID=floor end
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
            if uiMapID and U.MapArtwork(uiMapID) then
                add(uiMapID)
                if seen[uiMapID] then seen[uiMapID].sourceOrder=sourceOrder end
            else
                local label=floorArt and floorArt.name or (#floors>1 and (wingName.." · Floor "..index) or wingName)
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
                    if id and seen[id] then seen[id].heightIndex=ns.Safe(member.relativeHeightIndex,0) end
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
    panel.mapArea=nil
    if not page.route or type(panel.CreateLine)~="function" then
        U.Label(panel,"No floor artwork is available for this level.",16,-20,width-32,"GameFontHighlight")
        return panel
    end
    local scale=math.min((width-12)/1002,(height-12)/668)
    local w,h=1002*scale,668*scale
    local x,y=(width-w)/2,(height-h)/2
    panel.mapArea={x=x,y=y,width=w,height=h}
    panel.routeLines=panel.routeLines or {}
    local count=0
    for _,path in ipairs(page.route) do
        for i=1,#path-3,2 do
            count=count+1
            local line=panel.routeLines[count] or panel:CreateLine(nil,"ARTWORK")
            panel.routeLines[count]=line
            line:SetThickness(3)
            line:SetColorTexture(.9,.72,.36,1)
            line:SetStartPoint("TOPLEFT",panel,x+path[i]*w,-y-path[i+1]*h)
            line:SetEndPoint("TOPLEFT",panel,x+path[i+2]*w,-y-path[i+3]*h)
            line:Show()
        end
    end
    for i=count+1,#panel.routeLines do panel.routeLines[i]:Hide() end
    return panel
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
        U.Label(panel,loaded==0 and "The client could not load this floor’s tiles." or "Some map tiles are unavailable in this client.",16,-20,width-32,"GameFontHighlight")
    end
    return panel
end
local function bossMapPins(d,page)
    local nativeByID,nativeByName,routeByID,routeByName={},{},{},{}
    local function nameKey(name)
        return type(name)=="string" and name:lower():gsub("^the ",""):gsub("[^%w]","") or ""
    end
    local nativeFloor=page.nativeFloor or (not page.tiles and page.id)
    local native=nativeFloor and D.NativeMapEncounters(nativeFloor) or {}
    for _,pin in ipairs(native) do
        nativeByID[pin.id]=pin
        if pin.name then nativeByName[nameKey(pin.name)]=pin end
    end
    local floor=page.floor or page.id
    local route=(ns.Data.dungeonBossPins or {})[floor] or {}
    for _,pin in ipairs(route) do
        routeByName[nameKey(pin.name)]=pin
        for _,id in ipairs(pin.ids or {}) do routeByID[id]=routeByID[id] or pin end
    end
    local rows,seen={},{}
    local function add(pin,name,index,approximate)
        if not name or name=="" then return end
        rows[#rows+1]={index=index,name=name,x=pin.x,y=pin.y,approximate=approximate}
        seen[nameKey(name)]=true
    end
    for index,boss in ipairs(d.encounters or {}) do
        local key=nameKey(boss.name)
        local nativePin=nativeByID[boss.id] or nativeByName[key]
        local routePin=routeByID[boss.id] or routeByName[key]
        local position=nativePin or routePin
        if position then
            add(position,boss.name,index,not nativePin)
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
    return rows
end
local function mapView(d,top,height)
    local pages=V.MapPages(d);local lookup,rows={},{}
    for index,page in ipairs(pages) do
        lookup[page.id]=page;page.listIndex=index
        rows[#rows+1]={value=page.id,label=page.name,subtitle=page.id==V.mapFloor and "Your current floor" or nil,
            icon="Interface\\Icons\\INV_Misc_Map_01"}
    end
    local selected=lookup[V.mapID] or pages[1]
    if selected and not V.mapChosen and not V.artChecked then
        V.artChecked=true
        local current=selected.id==V.mapFloor
        local hasArt=selected.tiles or U.MapArtwork(selected.id)
        if not hasArt or not current and #bossMapPins(d,selected)==0 then
            local firstWithArt
            for _,page in ipairs(pages) do
                if page.tiles or U.MapArtwork(page.id) then
                    firstWithArt=firstWithArt or page
                    if #bossMapPins(d,page)>0 then firstWithArt=page;break end
                end
            end
            selected=firstWithArt or selected
        end
    end
    V.mapID=selected and selected.id
    local leftWidth=214
    local left=C.Pane(M.body,leftWidth,height,8,top,"dungeonFloors")
    left.scroll:ClearAllPoints();left.scroll:SetPoint("TOPLEFT",12,-42);left.scroll:SetPoint("BOTTOMRIGHT",-30,12)
    U.Label(left,#pages>1 and ("Floors & wings ("..#pages..")") or "Dungeon map",12,-12,leftWidth-32,"GameFontNormal")
    if left.context~=d.slug then left.scroll:SetVerticalScroll(0);left.context=d.slug end
    local function chooseFloor(id)
        V.mapID=id;V.mapChosen=true;V.zoom=1;V.panX=0;V.panY=0;M.Render()
    end
    C.JournalList(left,rows,V.mapID,chooseFloor,true)
    local panel=U.Panel(M.body,M.width-leftWidth-24,height,leftWidth+16,top,"dungeonMapPanel")
    U.Label(panel,selected and selected.name or d.name,16,-14,panel:GetWidth()-225,"GameFontNormalLarge")
    local vw,vh=panel:GetWidth()-24,height-97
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
    local fit=U.Button(panel,"Fit",55,function() V.zoom=1;V.panX=0;V.panY=0;M.Render() end);fit:SetPoint("TOPRIGHT",-16,-10)
    local viewport=U.New("ScrollFrame",panel,nil,"dungeonMapViewport")
    viewport:SetPoint("TOPLEFT",12,-47);viewport:SetPoint("BOTTOMRIGHT",-12,50)
    viewport:EnableMouse(true);viewport:EnableMouseWheel(true)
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
        if selected.tiles then art=clientTiles(viewport,selected.tiles,vw*factor,vh*factor)
        elseif type(selected.id)=="number" and U.MapArtwork(selected.id) then art=U.LocationMap(viewport,selected.id,vw*factor,vh*factor)
        else art=routeSketch(viewport,selected,vw*factor,vh*factor) end
        art:ClearAllPoints();viewport:SetScrollChild(art);art:SetPoint("TOPLEFT",0,0)
        local area=art.mapArea
        local pins=bossMapPins(d,selected)
        if area then
            for _,boss in ipairs(pins) do
                local pin=U.IconButton(art,"Interface\\TargetingFrame\\UI-TargetingFrame-Skull",boss.name,function()
                    if not boss.index then return end
                    V.boss=boss.index;V.item=nil;V.requestedItem=nil;V.reveal=true;V.tab="loot";M.Render()
                end,26)
                pin:SetFrameLevel(art:GetFrameLevel()+5)
                U.Tooltip(pin,boss.name,{boss.approximate and "Approximate location from Forever Dungeon Routes" or "Native encounter location",
                    boss.index and "Click to see loot." or "Loot entry unavailable."})
                pin:SetPoint("CENTER",art,"TOPLEFT",area.x+boss.x*area.width,-area.y-boss.y*area.height)
            end
        end
        if #pins==0 then U.Label(panel,"No sourced boss positions for this floor.",16,-height+43,panel:GetWidth()-220,"GameFontHighlightSmall") end
        viewport:SetHorizontalScroll(math.max(0,math.min(V.panX or 0,vw*(factor-1))))
        viewport:SetVerticalScroll(math.max(0,math.min(V.panY or 0,vh*(factor-1))))
        viewport:SetScript("OnMouseWheel",function(self,delta)
            local x,y=GetCursorPosition()
            local scale=self:GetEffectiveScale()
            zoom(delta>0 and .25 or -.25,x/scale-self:GetLeft(),self:GetTop()-y/scale)
        end)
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
            local index=selected.listIndex
            local previous=U.Button(panel,"<",30,function() chooseFloor(pages[index-1].id) end)
            local following=U.Button(panel,">",30,function() chooseFloor(pages[index+1].id) end)
            previous:SetPoint("BOTTOMLEFT",14,12);following:SetPoint("LEFT",previous,"RIGHT",52,0)
            previous:SetEnabled(index>1);following:SetEnabled(index<#pages)
            U.Tooltip(previous,"Previous floor or wing");U.Tooltip(following,"Next floor or wing")
            U.Label(panel,index.." / "..#pages,48,-height+30,48,"GameFontHighlightSmall"):SetJustifyH("CENTER")
        elseif type(selected.id)=="number" and not selected.tiles then
            local open=U.Button(panel,"Open full map",155,function()
                if not ns.API.OpenMap(selected.id) then ns.Message("The client could not open this dungeon map.") end
            end)
            open:SetPoint("BOTTOMLEFT",14,12)
        elseif selected.route then
            U.Label(panel,"Approximate route sketch · floor artwork unavailable",16,-height+30,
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
                    V.boss=bossIndex;V.item=nil;V.requestedItem=nil;V.reveal=true;V.tab="loot";M.Render()
                end}
            end
            ns.QuestWorkspace.Menu(self,choices,285)
        end)
        bosses:SetPoint("BOTTOMRIGHT",d.entrance and -178 or -14,12)
    end
    if d.entrance then local entrance=U.Button(panel,"Entrance area",155,function() C.Map(d.entrance) end);entrance:SetPoint("BOTTOMRIGHT",-14,12) end
    M.y=top-height-8
end
-- Retained journal callers use the same interior-first map surface too.
function M.DungeonMap(d,height)
    V.dungeon=d.slug;V.tab="map"
    mapView(d,M.y,height or math.max(200,M.scroll:GetHeight()+M.y-32))
end
local function questView(d,left,right)
    local rows,lookup={},{}
    local grouped={{},{},{},{},{},{}}
    local states,reasons={},{}
    local filter=V.questFilter or "character"
    for _,q in ipairs(d.questSource or {}) do if not q.classic then
        local state,reason=questState(q)
        lookup[q.id]=q;states[q.id]=state;reasons[q.id]=reason
        grouped[state][#grouped[state]+1]=q
    end end
    if V.reveal and states[V.quest] and (states[V.quest]==6 or filter=="ready" and states[V.quest]>3) then
        V.questFilter="all";filter="all"
    end
    for state,quests in ipairs(grouped) do
        local group=questGroups[state]
        table.sort(quests,function(a,b)
            if (a.req or 0)~=(b.req or 0) then return (a.req or 0)<(b.req or 0) end
            return a.title<b.title
        end)
        if filter=="all" or filter=="ready" and state<=3 or filter=="character" and state<6 then
        for _,q in ipairs(quests) do
            local badges,restrictions=questBadges(q)
            local subtitle=restrictions~="" and (restrictions..(reasons[q.id] and " · "..reasons[q.id] or "")) or reasons[q.id]
            rows[#rows+1]={value=q.id,label=q.title,badges=badges,subtitle=subtitle,section=group.name.." ("..#quests..")",icon=group.icon}
        end end
    end
    local q=rows[1] and lookup[rows[1].value]
    for _,row in ipairs(rows) do if row.value==V.quest then q=lookup[row.value];break end end
    V.quest=q and q.id
    local filters=U.Options(left,{{value="character",label="For you"},{value="ready",label="Do now"},{value="all",label="All"}},filter,left:GetWidth()-24,function(value)
        V.questFilter=value;left.scroll:SetVerticalScroll(0);M.Render()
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
        M.Line(q.title,"GameFontNormalLarge")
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
                local title=previous and previous.title or ns.Safe(ns.API.Call("C_QuestLog","GetTitleForQuestID",id)) or ns.QuestSupplies.Name(id)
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
local function bossView(d,left,right)
    local trash=D.Trash(d)
    local rows={{value=0,label=trash.name,subtitle=#trash.loot.." drops",section="Zone-wide loot",
        icon="Interface\\Icons\\INV_Misc_Bag_10"}}
    for index,boss in ipairs(d.encounters or {}) do
        local wing=boss.wing and boss.wing~="" and boss.wing~=d.name and boss.wing or "Encounters"
        local count=#(boss.loot or {})
        rows[#rows+1]={value=index,label=index..". "..boss.name,subtitle=count>0 and count.." drops" or nil,
            section=wing,icon="Interface\\TargetingFrame\\UI-TargetingFrame-Skull"}
    end
    if V.boss~=0 and not (d.encounters or {})[V.boss or 1] then V.boss=#rows>1 and 1 or 0 end
    V.boss=V.boss or 1
    U.Label(left,"Bosses & Loot",12,-12,left:GetWidth()-40,"GameFontNormal")
    C.JournalList(left,rows,V.boss,function(index) V.boss=index;V.item=nil;M.Render() end,V.reveal)
    V.reveal=nil
    local boss=D.LootGroup(d,V.boss);local selected
    local profile=ns.SpecItemAdvice.ProfileForSpec(ns.char.equipmentSpec)
    C.Read(right,function()
        if not boss then M.Line("No sourced encounters for this dungeon.");return end
        M.Line(boss.name,"GameFontNormalLarge")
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
                C.ItemTiles(items,function(item) V.item=item;M.Render() end,function(item) ns.ItemCompare.Show(item) end,true,profile)
            end
        end
        if #drops==0 then M.Line(boss.trash and "No sourced trash drops for this dungeon." or "No source-listed drops.") end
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
    if boss and not boss.trash then actions[#actions+1]={label="Dungeon map",run=function()
        local target
        for _,page in ipairs(V.MapPages(d)) do
            for _,pin in ipairs(bossMapPins(d,page)) do
                if pin.index==V.boss then target=page.id;break end
            end
            if target then break end
        end
        M.OpenPage("Dungeons",function()
            V.mapID=target or D.UIMapForInstance(boss.instanceID or d.instanceID)
            V.mapChosen=target~=nil;V.artChecked=false;V.tab="map";V.zoom=1;V.panX=0;V.panY=0
        end)
    end} end
    footer(right,actions,summary)
end
local function openDungeon(slug,tab,prepare)
    return M.OpenPage("Dungeons",function()
        V.dungeon=slug;V.quest=nil;V.boss=nil;V.item=nil;V.requestedItem=nil;V.mapID=nil
        V.tab=tab or "quests"
        V.reveal=prepare~=nil
        if prepare then prepare() end
    end)
end
function M.OpenDungeonSource(dungeon,item)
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
        V.context=d.slug;V.mapChosen=false;V.artChecked=false;V.zoom=1;V.panX=0;V.panY=0;V.item=nil;V.maps[d.slug]=nil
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
    left.scroll:ClearAllPoints();left.scroll:SetPoint("TOPLEFT",12,-42);left.scroll:SetPoint("BOTTOMRIGHT",-30,12)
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
    local entries=D.Entries()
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
        local name=U.Label(b,record.name,10,-8,width-20,"GameFontNormal");name:SetTextColor(1,.82,.3);name:SetShadowColor(0,0,0,1);name:SetShadowOffset(1,-1)
        local questCount=0
        for _,q in ipairs(record.questSource or {}) do if not q.classic then questCount=questCount+1 end end
        local count=U.Label(b,questCount.." quests",width-82,-cardHeight+22,72,"GameFontHighlightSmall");count:SetTextColor(1,.86,.42);count:SetJustifyH("RIGHT")
        U.Label(b,D.LevelText(record),10,-cardHeight+22,width-100,"GameFontHighlightSmall")
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        b:SetScript("OnClick",function() openDungeon(record.slug) end)
    end
    M.y=top-rows*cardHeight-(rows-1)*gap
end
