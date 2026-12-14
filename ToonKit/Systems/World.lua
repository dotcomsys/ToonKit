local addonName, ns = ...

local W={ mapNames={}, pins={}, notices={} }; ns.World=W

function W.MapForZone(zone)

    if W.mapNames[zone] then return W.mapNames[zone] end

    if not C_Map or not C_Map.GetMapChildrenInfo then return end

    local function scan(root)

        for _,m in ipairs(ns.API.Call("C_Map","GetMapChildrenInfo",root,nil,true) or {}) do W.mapNames[m.name]=m.mapID end

    end

    local current=ns.API.Call("C_Map","GetBestMapForUnit","player")

    if current then

        local root=current; local visited={}

        while root and not visited[root] do

            visited[root]=true

            local m=ns.API.Call("C_Map","GetMapInfo",root)

            if not m then break end

            W.mapNames[m.name]=m.mapID

            if not m.parentMapID or m.parentMapID==0 then break end

            root=m.parentMapID

        end

        scan(root)

    end

    return W.mapNames[zone]

end

function W.Records()

    local all={}

    for _,r in ipairs(ns.Data.collections) do all[#all+1]=r end

    if ns.char then for _,r in pairs(ns.char.personalDiscoveries) do all[#all+1]=r end end

    table.sort(all,function(a,b) return a.name<b.name end); return all

end
function W.LibraryRecords()
    local rows={}
    for _,record in ipairs(W.Records()) do
        if record.item and record.quest and type(record.id)=="string" and record.id:match("^library:") then
            rows[#rows+1]=record
        end
    end
    return rows
end

function W.Status(record)

    if record.quest and ns.API.QuestDone(record.quest) then return "donated" end

    local recorded=ns.char.collections[record.id]
    if recorded=="donated" then return recorded end

    if record.item and (ns.State.owned[record.item] or 0)>0 then return "collected" end

    return recorded

end

function W.StatusLabel(record)

    local status=W.Status(record)

    return ({donated="Donated",collected="Collected",read="Read in game",manual="Marked found by you"})[status] or (status and "Found" or "Not found")

end

function W.Sync()

    if not ns.char then return end

    for _,r in ipairs(ns.Data.collections) do

        if r.quest and ns.API.QuestDone(r.quest) then ns.char.collections[r.id]="donated"

        elseif r.item and (ns.State.owned[r.item] or 0)>0 then

            if ns.char.collections[r.id]~="donated" then ns.char.collections[r.id]="collected" end

        end

        if not ns.char.collections[r.id] then

            for id,p in pairs(ns.char.personalDiscoveries) do

                if p.name==r.name and ns.char.collections[id]=="read" then ns.char.collections[r.id]="read"; break end

            end

        end

    end

end

function W.Locations(record)

    if record.referenceOnly then return {} end

    if record.locations and #record.locations>0 then return record.locations end

    if record.map and record.x and record.y then return {{map=record.map,x=record.x,y=record.y}} end

    return {}

end

function W.BookHint(record,point)
    local hints=ns.Data.bookHints[record.item]
    return point.hint or (hints and hints[point.map])
        or string.format("%s - %.1f, %.1f",record.zone or "Book",point.x*100,point.y*100)
end

local catalog, catalogSize, locationsByMap
function W.LocationsOnMap(map)
    local records=ns.Data.collections
    if catalog~=records or catalogSize~=#records then
        catalog,catalogSize=records,#records
        locationsByMap={}
        for _,record in ipairs(records) do
            for _,point in ipairs(W.Locations(record)) do
                local entries=locationsByMap[point.map] or {}
                locationsByMap[point.map]=entries
                entries[#entries+1]={record=record,point=point}
            end
        end
    end
    local entries={}
    for _,entry in ipairs(locationsByMap[map] or {}) do entries[#entries+1]=entry end
    for _,record in pairs(ns.char.personalDiscoveries) do
        for _,point in ipairs(W.Locations(record)) do
            if point.map==map then entries[#entries+1]={record=record,point=point} end
        end
    end
    table.sort(entries,function(a,b) return a.record.name<b.record.name end)
    return entries
end

function W.Waypoint(record,location)

    local p=location or W.Locations(record)[1]

    if p then ns.API.MapPoint(p.map,p.x,p.y) else ns.Message("This record has no sourced waypoint.") end

end

function W.Mark(record)

    local status=W.Status(record)

    if status and status~="manual" then ns.Message("This record has automatic collection evidence."); return end

    if status then ns.char.collections[record.id]=nil else ns.char.collections[record.id]="manual" end

    ns.Emit("STATE_CHANGED")

end

function W.Capture()

    if not ns.char or not ns.db.settings.collections then return end

    local title=type(ItemTextGetItem)=="function" and ns.Safe(ItemTextGetItem())

    if not title or title=="" then return end

    for _,r in ipairs(ns.Data.collections) do

        local item=r.item and ns.API.Item(r.item)

        if r.name==title or item and item.name==title then

            if not W.Status(r) then ns.char.collections[r.id]="read" end

            ns.Emit("STATE_CHANGED"); return

        end

    end

    local map,x,y=ns.API.Position()

    -- Reading confirms interaction. Player coordinates are observed location, not surveyed object coordinates.

    local id="read:"..title..":"..tostring(map or 0)

    ns.char.personalDiscoveries[id]={id=id,name=title,map=map,x=x,y=y,source="Read in this client; marker records player position",observed=true}

    ns.char.collections[id]="read"; W.latest=id

    ns.Emit("STATE_CHANGED")

end

function W.Register(name)

    if not ns.char or type(name)~="string" then return end
    name=name:match("^%s*(.-)%s*$")
    if name=="" then ns.Message("Enter a discovery title.");return end

    local map,x,y=ns.API.Position()
    if not map or type(x)~="number" or type(y)~="number" then ns.Message("Current map location is unavailable."); return end

    local id="note:"..name..":"..map

    ns.char.personalDiscoveries[id]={id=id,name=name,map=map,x=x,y=y,source="Player-recorded location",observed=true}

    ns.Emit("STATE_CHANGED","books")
    return true

end

function W.PreviewStop(point,title)
    if not point or not ns.API.OpenMap(point.map) then return end
    W.preview={point=point,title=title}
    if WorldMapFrame and not W.previewHook then
        W.previewHook=true
        WorldMapFrame:HookScript("OnHide",function() W.preview=nil end)
    end
    W.RefreshPins()
end

-- Only draw successive bends from a completed terrain search. Never connect
-- missing projections or span an unknown gap with a straight walking line.
local function walkingTrail(canvas,map,workspace,stitched)
    local route=ns.WalkingNavigation.route
    if not route or route.pending or not route.path or not workspace or not canvas.CreateLine then return end
    local width,height=canvas:GetWidth(),canvas:GetHeight()
    if width<=0 or height<=0 then return end
    local n,x,y=0,nil,nil
    local size=W.PinSize(false)*UIParent:GetEffectiveScale()/math.max(.01,canvas:GetEffectiveScale())
    local arrows,remaining=0,size
    for i=math.max(1,route.index-1),math.min(#route.path,route.index+160) do
        local p=route.path[i]
        local u,v=workspace.CanvasPoint(p,map)
        if u and v and (stitched or u>=0 and v>=0 and u<=1 and v<=1) then
            u,v=u*width,v*height
            if x and (u-x)^2+(v-y)^2>.25 then
                n=n+1
                local line=W.trail[n] or canvas:CreateLine(nil,"OVERLAY")
                W.trail[n]=line
                line:SetThickness(2)
                line:SetColorTexture(1,.79,.26,.9)
                line:SetStartPoint("TOPLEFT",canvas,x,-y)
                line:SetEndPoint("TOPLEFT",canvas,u,-v)
                line:Show()
                local dx,dy=u-x,v-y
                local length=math.sqrt(dx*dx+dy*dy)
                while remaining<length and arrows<5 do
                    arrows=arrows+1
                    local arrow=W.turns[arrows] or canvas:CreateTexture(nil,"OVERLAY",nil,4)
                    W.turns[arrows]=arrow
                    arrow:ClearAllPoints()
                    arrow:SetPoint("CENTER",canvas,"TOPLEFT",x+remaining*dx/length,-y-remaining*dy/length)
                    W.TrailArrow(arrow,size*.75,dx,-dy)
                    remaining=remaining+size*4
                end
                remaining=remaining-length
            end
            x,y=u,v
        else x,y=nil,nil;remaining=size end
    end
end
local media="Interface\\AddOns\\"..addonName.."\\Media\\Pin"
local glyphs={cave="Cave",exit="Exit",crypt="Crypt",access="Gate",road="Road",wing="Wing"}
-- Native UiTextureAtlasMember names from Forever 1.60.1.71346. Only
-- reference the client's art. The bundled glyphs remain the fallback.
local pinAtlas={
    cave="ui-eventpoi-cave",exit="caveunderground-up",wing="flightpath",
    dungeon="dungeon",raid="raid",portal="portalblue",building="poi-door",
    pickup="questnormal",progress="quest-in-progress-icon-brown",turnin="questturnin",
}
local questStyles={
    ["Interface\\GossipFrame\\AvailableQuestIcon"]="pickup",
    ["Interface\\GossipFrame\\IncompleteQuestIcon"]="progress",
    ["Interface\\GossipFrame\\ActiveQuestIcon"]="turnin",
}
local atlasSizes={}
local function nativePin(tex,button,style)
    local name=pinAtlas[style]
    if not name or not tex.SetAtlas then return false end
    local ratio=atlasSizes[name]
    if not ratio then
        local info=ns.Safe(ns.API.Call("C_Texture","GetAtlasInfo",name))
        if type(info)~="table" then return false end
        local w,h=ns.Safe(info.width),ns.Safe(info.height)
        ratio=type(w)=="number" and w>0 and type(h)=="number" and h>0 and w/h or 1
        atlasSizes[name]=ratio
    end
    tex:SetAtlas(name,false)
    local size=button:GetWidth()
    tex:SetSize(size*math.min(1,ratio),size*math.min(1,1/ratio))
    tex:SetPoint("CENTER",button,"CENTER")
    return true
end
function W.InstanceStyle(record)
    return record.kind=="raid" and "raid" or "dungeon"
end
function W.MarkerStyle(goal)
    if not goal then return end
    if goal.t=="getfp" or goal.t=="fly" then return "wing" end
    if goal.t=="portal" then return "portal" end
end
function W.PinSize(mini,overview)
    local size=mini and (ns.db.settings.miniPinSize or 18) or (ns.db.settings.worldPinSize or 22)
    return overview and math.max(10,math.floor(size*.68+.5)) or size
end
function W.TrailArrow(tex,size,dx,dy)
    tex:SetTexture(media.."Turn")
    tex:SetRotation(math.atan2(dy,dx))
    tex:SetSize(size,size)
    tex:Show()
end
-- A surveyed entrance can also be the journal pin. Keep the journal's
-- shift-click action at that position and retain separate side entrances.
function W.ShowPassage(p)
    if not p.instance then
        if p==ns.Travel.pendingOpening then return p==ns.Navigation.mapStop end
        if p==ns.Travel.returnDoor or p.personal or p.observedExit or p==ns.Navigation.mouth then return true end
        local door=p.door and ns.Data.outdoorDoors[p.door]
        if door and (door.candidate or p.unassigned) then return false end
        if p.name=="Wizard's Sanctum" or p.name=="Deeprun Tram" then return false end
        if (p.contacts and #p.contacts>0 and p.kind=="entrance") or (p.kind=="exit" and p.quest==0) then return false end
        return true
    end
    if not ns.db.settings.modules.dungeons or ns.db.settings.mapDungeonPins==false then return false end
    for _,record in ipairs(ns.Data.journals or {}) do
        if record.instanceID==p.instance then
            for _,door in ipairs(record.entrances or {record.entrance}) do
                if door.map==p.map and math.abs(door.x-p.x)<.0001 and math.abs(door.y-p.y)<.0001 then return false end
            end
        end
    end
    return true
end
-- Keep the complete survey in Journey. Suppress repeated labels for the
-- same opening on both maps, preserving distinct surveyed portal faces.
function W.MapPassages(map,stitched)
    local rows,byMap={},{}
    for _,p in ipairs(ns.Travel.Passages(map,stitched)) do
        if W.ShowPassage(p) then
            local bucket=byMap[p.map] or {}
            byMap[p.map]=bucket
            local f=ns.Data.doorFrames[p.map] or ns.Data.interiorFrames[p.map]
            local duplicate=false
            for _,old in ipairs(bucket) do
                -- A return point is sampled outside the door and can be
                -- farther away than the normal label grouping distance.
                if p.door and p.door==old.door then duplicate=true;break end
                if (not p.door or not old.door)
                    and (not p.z or not old.z or math.abs(p.z-old.z)<5)
                    and (p.x==old.x and p.y==old.y or f and ((p.x-old.x)*f.w)^2+((p.y-old.y)*f.h)^2<14^2) then
                    duplicate=true;break
                end
            end
            if not duplicate then
                bucket[#bucket+1]=p
                rows[#rows+1]=p
            end
        end
    end
    return rows
end
function W.ShowTrail()
    if ns.db.settings.mapGuidePins==false then return false end
    local nav=ns.Navigation
    return ns.char.customWaypoint or nav.mouth or ns.Travel.ContactHint(nav.goal) or nav.mapStop and nav.mapStop.connection
end
function W.PassageStyle(p)
    if p==ns.Travel.returnDoor or p.observedExit or p.kind=="exit" then return "exit" end
    if p.instance then
        for _,record in ipairs(ns.Data.journals or {}) do
            if record.instanceID==p.instance then return W.InstanceStyle(record) end
        end
        return "dungeon"
    end
    if p.kind=="bridge" then return "road" end
    if p.access then return p.kind=="building" and "building" or "access" end
    if p.kind=="crypt" or p.name=="The Sepulcher" or p.name=="Raven Hill Cemetery" then return "crypt" end
    return "cave"
end
function W.StopStyle(stop)
    if stop.connection then return "road" end
    local custom=ns.char.customWaypoint
    if stop.trailID or stop==ns.Navigation.mouth or stop.questEntrance or custom and stop==custom.via then
        return W.PassageStyle(stop)
    end
end
function W.SetPinIcon(button,icon,style)
    local tex=button.icon
    -- The same texture can become a cave, book or quest on the next redraw.
    if style=="wing" then tex:SetVertexColor(.34,1,.42) else tex:SetVertexColor(1,1,1) end
    if button.masked then tex:RemoveMaskTexture(button.disc);button.masked=nil end
    if button.rim then button.rim:Hide() end
    tex:ClearAllPoints();tex:SetTexCoord(0,1,0,1);tex:Show()
    if nativePin(tex,button,style or questStyles[icon]) then return end
    if style=="building" then style="access" end
    if style=="dungeon" or style=="raid" then icon="Interface\\LFGFrame\\LFGIcon-Dungeon" end
    if glyphs[style] then
        tex:SetAllPoints(button);tex:SetTexture(media..glyphs[style]);return
    end
    -- Keep transparent quest symbols intact. Crop square item art inside
    -- the same circular bronze rim on both map surfaces.
    local square=type(icon)=="number" or type(icon)=="string" and icon:lower():find("icons",1,true)
    if not square or not button.CreateMaskTexture or not tex.AddMaskTexture or not tex.RemoveMaskTexture then
        tex:SetAllPoints(button);tex:SetTexture(icon);return
    end
    if not button.disc then
        button.rim=button:CreateTexture(nil,"BACKGROUND")
        button.rim:SetAllPoints();button.rim:SetTexture(media.."Rim")
        button.disc=button:CreateMaskTexture()
        button.disc:SetTexture(media.."Mask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
        button.disc:SetAllPoints(tex)
    end
    local inset=button:GetWidth()*.12
    tex:SetPoint("TOPLEFT",inset,-inset);tex:SetPoint("BOTTOMRIGHT",-inset,inset)
    tex:SetTexture(icon);tex:SetTexCoord(.07,.93,.07,.93)
    tex:AddMaskTexture(button.disc);button.masked=true;button.rim:Show()
end
function W.AttachMap()
    local frame=WorldMapFrame
    if not frame or W.attached==frame then return end
    W.attached=frame
    local function changed()
        if W.layer and W.drawnMap~=ns.Safe(frame:GetMapID()) then W.layer:Hide() end
        W.RefreshPins()
    end
    frame:HookScript("OnShow",changed)
    frame:HookScript("OnSizeChanged",changed)
    for _,method in ipairs({"SetMapID","OnMapChanged","RefreshAllDataProviders"}) do
        if type(frame[method])=="function" then hooksecurefunc(frame,method,changed) end
    end
    -- The map canvas can be reused with unchanged dimensions on a zone switch.
    -- Refresh on the native map lifecycle as well as the frame hooks.
    if type(frame.AddDataProvider)=="function" and MapCanvasDataProviderMixin and CreateFromMixins then
        local provider=CreateFromMixins(MapCanvasDataProviderMixin)
        function provider:RemoveAllData()
            if W.layer then W.layer:Hide() end
        end
        function provider:RefreshAllData() changed() end
        function provider:OnMapChanged() changed() end
        function provider:OnCanvasScaleChanged() W.RefreshPins() end
        W.provider=provider
        ns.Invoke("attachWorldPins",frame.AddDataProvider,frame,provider)
    end
    changed()
end

local function pinLayer(frame,canvas,stitched,workspace)
    if not W.layer then
        W.layer=CreateFrame("Frame",nil,canvas)
        W.layer:EnableMouse(false)
    end
    local layer=W.layer
    if layer:GetParent()~=canvas then layer:SetParent(canvas) end
    layer:ClearAllPoints();layer:SetAllPoints(canvas)
    local level=canvas:GetFrameLevel()
    if stitched then
        local art=ns.Safe(workspace.Provider().ArtTopLevel())
        if type(art)=="number" then level=math.max(level,art) end
    elseif type(frame.EnumeratePinsByTemplate)=="function" then
        for pin in frame:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
            level=math.max(level,pin:GetFrameLevel())
        end
    end
    layer:SetFrameLevel(level+15)
    layer:Show()
    return layer
end

function W.DrawPins()
    ns.Travel.ClearFlightPins()
    if W.layer then W.layer:Hide() end
    W.turns=W.turns or {}
    for _,arrow in ipairs(W.turns) do arrow:Hide() end
    W.trail=W.trail or {}
    for _,line in ipairs(W.trail) do line:Hide() end

    for _,p in ipairs(W.pins) do p:Hide() end

    if not ns.char or not ns.db.settings.mapPins then return end

    local mapFrame=WorldMapFrame

    local canvas=mapFrame and (mapFrame.GetCanvas and mapFrame:GetCanvas()
        or mapFrame.ScrollContainer and mapFrame.ScrollContainer.GetScrollChild and mapFrame.ScrollContainer:GetScrollChild())

    if not canvas or not mapFrame:IsShown() then return end

    if W.canvas~=canvas then
        W.canvas=canvas
        canvas:HookScript("OnSizeChanged",W.RefreshPins)
    end
    if canvas:GetWidth()<=0 or canvas:GetHeight()<=0 then return end
    local map=ns.Safe(mapFrame:GetMapID());if type(map)~="number" then return end
    local n=0
    local at={};local questContacts={}
    local workspace=ns.MapWorkspace
    local stitched=workspace and workspace.Stitched()
    if stitched and (not ns.db.settings.openMapIntegration or not workspace.Supported()) then return end
    local info=ns.API.Call("C_Map","GetMapInfo",map)
    local kind=info and ns.Safe(info.mapType)
    local overview=not stitched and (kind==2 or kind==1)
    local zone=not stitched and (kind==3 or ns.Data.doorFrames[map]~=nil) and not overview
    local layer=pinLayer(mapFrame,canvas,stitched,workspace)
    W.drawnMap=map
    local summary={map=map,openings=0,landmarks=0,pins=0}
    W.pinSummary=summary
    local function project(point,target)
        if stitched or point.map==target then return point end
        return ns.Travel.Project(point,target)
    end

    local size=W.PinSize(false,overview)
    local scale=layer:GetEffectiveScale()
    if scale and scale>0 then size=size*UIParent:GetEffectiveScale()/scale end
    -- Group overlapping entrances at the current zoom. Keep the journal
    -- action first and preserve each surveyed destination for right-click.
    local entrances={}
    local function pin(name,source,p,icon,callback,contact,quest,style,node)

        if not p.x or not p.y then return end
        local x,y
        if not stitched and p.map==map then x,y=p.x,p.y
        elseif workspace then x,y=workspace.CanvasPoint(p,map)
        elseif p.map==map then x,y=p.x,p.y end
        if type(x)~="number" or type(y)~="number" then return end
        local key=string.format("%.4f:%.4f",x,y)
        local entry={title=name,source=source or "",action=callback,icon=icon,quest=quest,style=style,node=node}
        local existing=at[key]
        local entrance=style=="cave" or style=="crypt" or style=="exit" or style=="dungeon" or style=="raid" or style=="target"
        if entrance and not existing then
            local px,py=x*canvas:GetWidth(),y*canvas:GetHeight()
            for _,prior in ipairs(entrances) do
                if (prior.x-px)^2+(prior.y-py)^2<size^2 then
                    existing=prior.button;break
                end
            end
        end
        if contact and not existing then
            for _,prior in ipairs(questContacts) do
                if contact==prior.phase and (x-prior.x)^2+(y-prior.y)^2<=.0025^2 then
                    existing=prior.button;break
                end
            end
        end
        if existing then
            at[key]=existing
            existing.entries[#existing.entries+1]=entry
            if node then existing.flightNode=node end
            return true
        end
        if style=="access" or style=="building" then summary.landmarks=summary.landmarks+1
        elseif style=="crypt" or style=="exit" or style=="cave" then summary.openings=summary.openings+1 end

        n=n+1; local button=W.pins[n]

        if not button then

            button=CreateFrame("Button",nil,layer); button:SetSize(20,20)

            button.icon=button:CreateTexture(nil,"ARTWORK"); button.icon:SetAllPoints()

            button:SetScript("OnEnter",function(self)
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetText(ns.UI.DisplayText(self.title))
                GameTooltip:AddLine(ns.UI.DisplayText(self.source),1,.82,.4,true)
                if #self.entries>1 then
                    for i=1,math.min(8,#self.entries) do GameTooltip:AddLine(ns.UI.DisplayText(self.entries[i].title),.85,.85,.75,true) end
                    if #self.entries>8 then GameTooltip:AddLine((#self.entries-8).." more at this location.",.85,.85,.75) end
                    GameTooltip:AddLine("Right-click: cycle markers. Left-click: selected destination.",1,.82,.4,true)
                end
                ns.UI.AppendQuestParty(GameTooltip,self.entries[self.entryIndex].quest)
                ns.Travel.FlightHover(GameTooltip,self.entries[self.entryIndex].node or self.flightNode,self.entries[self.entryIndex].node~=nil)
                GameTooltip:Show()
            end)

            button:SetScript("OnLeave",function() GameTooltip:Hide() end)

            button:RegisterForClicks("LeftButtonUp","RightButtonUp")
            button:SetScript("OnClick",function(self,mouse)
                local node=self.entries[self.entryIndex].node
                if mouse=="LeftButton" and node and IsShiftKeyDown() then
                    ns.Travel.CompareFlight(node)
                    self:GetScript("OnEnter")(self)
                elseif mouse=="RightButton" and #self.entries>1 then
                    self.entryIndex=self.entryIndex%#self.entries+1;local selected=self.entries[self.entryIndex]
                    self.title=selected.title;self.source=selected.source;self.action=selected.action;W.SetPinIcon(self,selected.icon,selected.style)
                    self:GetScript("OnEnter")(self)
                elseif mouse=="LeftButton" then self.action() end
            end)

            W.pins[n]=button

        end

        button.title=name; button.source=source or ""; button.action=callback
        if button:GetParent()~=layer then button:SetParent(layer) end
        if entrance then entrances[#entrances+1]={x=x*canvas:GetWidth(),y=y*canvas:GetHeight(),button=button} end
        button:SetSize(size,size);W.SetPinIcon(button,icon,style)
        button.entries={entry};button.entryIndex=1;button.flightNode=node;at[key]=button
        if contact then questContacts[#questContacts+1]={phase=contact,x=x,y=y,button=button} end
        button:SetFrameLevel(layer:GetFrameLevel()+(style=="exit" and 5 or style=="crypt" and 4 or style=="cave" and 3 or style and 2 or 1))

        button:ClearAllPoints(); button:SetPoint("CENTER",layer,"TOPLEFT",x*canvas:GetWidth(),-y*canvas:GetHeight()); button:Show()
        summary.pins=n
        return true

    end

    local stop=ns.db.settings.mapGuidePins~=false and ns.Navigation.mapStop
    if stop and (stop.connection or stop==ns.Navigation.mouth or ns.char.customWaypoint) then
        local projected=project(stop,map)
        if projected then
            local title=stop.label or stop.passage or "Current destination"
            local style=W.StopStyle(stop) or "target"
            pin(title,"Current walking target - Click to mark it.",projected,"Interface\\GossipFrame\\AvailableQuestIcon",
                function() ns.API.MapPoint(stop.map,stop.x,stop.y) end,nil,nil,style)
        end
    end
    local spans={}
    local function passage(p)
        if zone and p.map~=map then return end
        if stitched and not p.instance and not p.personal and p~=ns.Travel.returnDoor then
            -- Hide local openings when an entire zone occupies only a
            -- small portion of the seamless continent map.
            if spans[p.map]==nil then
                local a=workspace.CanvasPoint({map=p.map,x=.25,y=.5},map)
                local b=workspace.CanvasPoint({map=p.map,x=.75,y=.5},map)
                spans[p.map]=a and b and math.abs(b-a)*canvas:GetWidth()*2 or 0
            end
            if spans[p.map]>0 and spans[p.map]<size*16 then return end
        end
        local projected=project(p,map)
        if not projected then return end
        local text=(p.source or "Forever")..string.format(" - %.1f, %.1f",p.x*100,p.y*100)
        pin(p.label,text.." - Click to navigate.",projected,nil,function()
            ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,z=p.z,passage=p.label,returnToDoor=p==ns.Travel.returnDoor},true)
        end,nil,nil,W.PassageStyle(p))
    end
    local function drawLocations(getPoints)
        for _,p in ipairs(getPoints(map,stitched or overview)) do
            ns.Invoke("mapLocation",passage,p)
        end
    end
    if ns.db.settings.mapAccessPins~=false then ns.Invoke("mapApproaches",drawLocations,ns.Travel.AccessPoints) end
    if not overview and W.ShowTrail() then ns.Invoke("mapTrail",walkingTrail,layer,map,workspace,stitched) end
    if W.preview and W.preview.point.map==map then
        local preview=W.preview
        pin(preview.title,"Route preview - Click to dismiss.",preview.point,"Interface\\Icons\\INV_Misc_Spyglass_03",function()
            W.preview=nil;W.RefreshPins()
        end)
    end
    local browsingBooks=ns.BooksUI and ns.BooksUI.frame and ns.BooksUI.frame:IsVisible()
    if ns.db.settings.modules.world and (browsingBooks or ns.db.settings.mapBookPins~=false) then

        for _,r in ipairs(W.Records()) do if not W.Status(r) then

            for _,p in ipairs(W.Locations(r)) do
                if not zone or p.map==map then
                    local point=p
                    pin(r.name,W.BookHint(r,p),p,"Interface\\Icons\\INV_Misc_Book_09",function() W.Waypoint(r,point) end)
                end
            end

        end end

    end

    if ns.Travel and ns.db.settings.mapWalkExits~=false and map then
        for _,exit in ipairs(ns.Travel.WalkExits(map,stitched or overview)) do
            local p=exit
            local at=p
            if p.farSide and not stitched then at=ns.Travel.Project(p,map) end
            if at then
                local caption=p.provenance..string.format(" - %.1f, %.1f",p.x*100,p.y*100)
                if p.farSide then caption=caption.." on the far side" end
                if p.oneWay then caption=caption.." - Drop only. No return climb." end
                pin(p.label,caption..(p.connection and " - Click to follow this crossing." or " - Road marker only. Click to navigate."),at,"Interface\\Icons\\Ability_Tracking",function()
                    ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,passage=p.label,to=p.to,
                        from=p.from or p.map,arrival=p.arrival,connection=p.connection},true)
                end,nil,nil,"road")
            end
        end
    end
    if ns.Travel and ns.db.settings.mapTransportPins~=false then

        for _,r in ipairs(ns.Travel.Markers()) do if not r.faction or r.faction==ns.State.faction then

            local point=project(r,map)

            if point then local p=point;pin(r.name,r.description~="" and r.description or "Source-listed transport boarding location",p,"Interface\\Icons\\INV_Misc_Map_01",function() ns.API.MapPoint(p.map,p.x,p.y) end) end

        end end


    end

    if ns.db.settings.modules.gear and ns.db.settings.gearHuntPins~=false and ns.Gear.HuntMarkers then
        for _,record in ipairs(ns.Gear.HuntMarkers()) do
            local marker=record;local point=project(marker,map)
            if point then
                local p=point
                pin(marker.name,(marker.active and "Following this hunt. " or "Tracked hunt. ")..(marker.source or "Recorded source")..
                    (marker.reference and " Availability unconfirmed." or "")..(marker.blocked and " "..tostring(marker.blocked) or "")..
                    " Click: waypoint. Shift-click: hunt details.",p,"Interface\\Icons\\INV_Misc_Coin_01",function()
                        if type(IsShiftKeyDown)=="function" and IsShiftKeyDown() then
                            ns.Main.OpenHunt(marker.id)
                        else ns.API.MapPoint(p.map,p.x,p.y) end
                    end)
            end
        end
    end

    if ns.db.settings.modules.dungeons and ns.db.settings.mapDungeonPins~=false then

        for _,d in ipairs(ns.Data.journals or {}) do
            local record=d
            for _,entrance in ipairs(d.entrances or {d.entrance}) do
                local p=entrance
                local point=(not zone or p.map==map) and project(p,map)
                if point then
                    local kind=d.kind=="raid" and "Raid" or "Dungeon"
                    local text=kind..string.format(" entrance - %.1f, %.1f",p.x*100,p.y*100).."\nClick to navigate - Shift-click for the interior map"
                    pin(d.name,text,point,"Interface\\LFGFrame\\LFGIcon-Dungeon",function()
                        if IsShiftKeyDown and IsShiftKeyDown() then return ns.Main.OpenInstanceMap(record) end
                        ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,passage=record.name.." entrance"},true)
                    end,nil,nil,W.InstanceStyle(record))
                end
            end
        end
    end

    if not overview and ns.db.settings.mapPassagePins~=false then ns.Invoke("mapPassages",drawLocations,W.MapPassages) end
    if ns.db.settings.modules.journey and ns.Journey then

        local markers=ns.QuestMarkers
        local native,nativeFlights={},{}
        if map and not stitched then
            local pois=ns.Safe(ns.API.Call("C_QuestLog","GetQuestsOnMap",map))
            if type(pois)=="table" then
                for _,poi in ipairs(pois) do
                    local id,x,y=ns.Safe(poi.questID),ns.Safe(poi.x),ns.Safe(poi.y)
                    if type(id)=="number" and type(x)=="number" and type(y)=="number" then
                        native[id]={map=map,x=x,y=y}
                    end
                end
            end
        end
        if map and not stitched and type(mapFrame.EnumeratePinsByTemplate)=="function" then
            for flight in mapFrame:EnumeratePinsByTemplate("FlightPointPinTemplate") do
                local getPosition=flight.GetGlobalPosition or flight.GetPosition
                if flight:IsShown() and type(getPosition)=="function" then
                    local x,y=getPosition(flight)
                    x,y=ns.Safe(x),ns.Safe(y)
                    if type(x)=="number" and type(y)=="number" then
                        local node=ns.Safe(flight.nodeID)
                        local data=ns.Safe(flight.taxiNodeData)
                        if not node and type(data)=="table" then node=ns.Safe(data.nodeID) end
                        if type(node)=="number" and node>0 then ns.Travel.BindFlightPin(flight,node) end
                        nativeFlights[#nativeFlights+1]={map=map,x=x,y=y,button=flight,node=node}
                    end
                end
            end
        end
        local nativeFlight={t="getfp"}
        local function covered(goal,point)
            if goal.t=="getfp" then
                for _,flight in ipairs(nativeFlights) do
                    if type(goal.node)=="number" then
                        local exact=not stitched and point.map==flight.map and (point.x-flight.x)^2+(point.y-flight.y)^2<.0001^2
                        if flight.node==goal.node or (not flight.node and exact) then
                            ns.Travel.BindFlightPin(flight.button,goal.node)
                            return true
                        end
                    elseif markers.SameFlight(goal,point,nativeFlight,flight) then return true end
                end
            end
            local existing=goal.t=="turnin" and native[goal.quest]
            return existing and markers.NearContact(existing,point)
        end
        local goal=not ns.char.customWaypoint and not (stop and (stop.connection or stop==ns.Navigation.mouth)) and ns.Journey.Action()
        local point=goal and (goal.t=="accept" and markers.PickupEligible(goal) or goal.t~="accept" and not ns.Journey.Blocked(goal)) and ns.Navigation.Location(goal)
        local guidePoint=point and (stitched and point or project(point,map))
        local guideShown
        if guidePoint and ns.db.settings.mapGuidePins~=false and not covered(goal,guidePoint) then
            guideShown=pin(point.connection and point.label or ns.Journey.GoalText(goal),point.connection and ns.Journey.GoalText(goal) or ns.Travel.ContactHint(goal) or "Next route action",guidePoint,markers.Icon(goal),
                function()
                    if markers.Contact(goal) then
                        local dest=ns.Navigation.Destination(goal)
                        if dest then ns.Navigation.FollowMarker({goal=goal,point=dest,name=ns.Journey.GoalText(goal)},true);return end
                    end
                    ns.Journey.GoalWaypoint(goal)
                end,markers.Contact(goal) and goal.t,goal.quest,point.connection and "road" or W.MarkerStyle(goal),goal.t=="getfp" and goal.node or nil)
        end
        for _,marker in ipairs(markers.Markers(map,stitched)) do
            local action=marker.goal
            local sameGuide=guideShown and (markers.SameFlight(goal,guidePoint,action,marker.point)
                or markers.Contact(action) and goal.quest==action.quest
                and goal.t==action.t and markers.NearContact(guidePoint,marker.point))
            if not sameGuide and not covered(action,marker.point) then
                pin(marker.name,marker.source.." Click to follow the path.",marker.point,marker.icon,
                    function() ns.Navigation.FollowMarker(marker,true) end,markers.Contact(action) and action.t,action.quest,
                    W.MarkerStyle(action),action.t=="getfp" and action.node or nil)
            end
        end

    end

end

function W.RefreshPins()
    if WorldMapFrame and WorldMapFrame:IsShown() then
        ns.After("worldMapPins",function()
            W.pinSummary=nil
            ns.Invoke("drawWorldPins",W.DrawPins)
            if ns.MapWorkspace then ns.MapWorkspace.Refresh() end
        end,0)
    end
end

function W.Nearby()

    if not ns.char or not ns.db.settings.nearby or not ns.db.settings.modules.world then return end

    local map,x,y=ns.API.Position(); if not map or not x or not y then return end

    for _,entry in ipairs(W.LocationsOnMap(map)) do
        local record,point=entry.record,entry.point
        if not W.notices[record.id] and (x-point.x)^2+(y-point.y)^2<.0004 and not W.Status(record) then
            W.notices[record.id]=true
            ns.Message("Discovery in this map area: "..record.name)
        end
    end

end

ns.On("ITEM_TEXT_READY",W.Capture)

ns.On("ZONE_CHANGED_NEW_AREA",W.Nearby)

ns.On("PLAYER_STOPPED_MOVING",W.Nearby)

ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"quests","identity","books") then W.Sync() end
    if ns.Changed(kind,"inventory","quests","identity","journey","books","talents","location") then W.RefreshPins() end
end)
ns.Listen("SETTINGS_CHANGED",W.RefreshPins)
ns.On("ADDON_LOADED",function(name)
    if name=="Blizzard_WorldMap" then ns.After("attachTravelMap",W.AttachMap,0) end
end)
ns.On("PLAYER_ENTERING_WORLD",function() W.AttachMap();W.RefreshPins() end)


-- Disputed source identities enter this character's discoveries only on native evidence.
local function discoveredBooks()
    if not ns.char then return end
    for quest,item in pairs({[79953]=215824,[81951]=220347}) do
        if ns.API.QuestDone(quest) then
            local key="library:"..item
            local info=ns.API.Item(item)
            ns.char.personalDiscoveries[key]={id=key,item=item,quest=quest,name=info and info.name or ns.Safe(ns.API.Call("C_QuestLog","GetTitleForQuestID",quest),"Native confirmed library donation"),source="This character's native completed quest",referenceOnly=true,availability="native-character-confirmed"}
        end
    end
end
ns.On("PLAYER_LOGIN",function() ns.After("nativeLibraryDiscoveries",discoveredBooks) end)
ns.On("QUEST_TURNED_IN",function(id) if id==79953 or id==81951 then ns.After("nativeLibraryDiscoveries",function() discoveredBooks();ns.Emit("STATE_CHANGED") end) end end)
