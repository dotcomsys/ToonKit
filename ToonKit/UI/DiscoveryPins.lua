local addonName, ns = ...
local P={buttons={},points={}};ns.DiscoveryPins=P
local function enabled()
    local s=ns.db and ns.db.settings
    if s and s.mapBoatPins~=false then return true end
    return s and (s.mapGuidePins~=false and ns.WalkingNavigation.route or (s.modules.dungeons and s.mapDungeonPins~=false) or s.discoveryMinimap or s.journeyMinimap or s.flightMapPins and s.modules.journey or s.mapWalkExits~=false or s.mapGuidePins~=false and ns.Navigation.mapStop or s.mapPassagePins~=false or s.mapAccessPins~=false)
end
-- Sample only completed terrain segments. Clip in minimap pixel space so
-- the amount of work does not grow with the length of a distant leg.
local dots={}
local function hideTrail()
    for _,dot in ipairs(dots) do dot:Hide() end
end
local function trail(path,index,map,x,y,w,h,scale,limit,cosine,sine)
    local n,ax,ay=0
    local lastX,lastY
    local size=ns.World.PinSize(true)*.66
    local spacing=math.max(20,size*2.4)
    for i=math.max(1,index-1),math.min(#path,index+32) do
        local p=path[i]
        if p.map~=map then break end
        local dx,dy=(p.x-x)*w*scale,(y-p.y)*h*scale
        local bx,by=dx*cosine+dy*sine,-dx*sine+dy*cosine
        if ax then
            local vx,vy=bx-ax,by-ay
            local length=math.sqrt(vx*vx+vy*vy)
            if length>0 then
                vx,vy=vx/length,vy/length
                local center=-(ax*vx+ay*vy)
                local square=limit*limit-(ax*vy-ay*vx)^2
                if square>0 then
                    local offset=math.sqrt(square)
                    local start=math.max(0,center-offset)
                    if i==index then start=math.max(start,center) end
                    for dist=start,math.min(length,center+offset),spacing do
                        local px,py=ax+dist*vx,ay+dist*vy
                        if not lastX or (px-lastX)^2+(py-lastY)^2>=(spacing*.8)^2 then
                            lastX,lastY=px,py
                            n=n+1
                            local dot=dots[n]
                            if not dot then
                                dot=Minimap:CreateTexture(nil,"OVERLAY")
                                dots[n]=dot
                            end
                            ns.World.TrailArrow(dot,size,vx,vy)
                            dot:ClearAllPoints();dot:SetPoint("CENTER",Minimap,"CENTER",px,py);dot:Show()
                            if n>=3 then return end
                        end
                    end
                end
            end
        end
        ax,ay=bx,by
    end
end
function P.Stop()
    hideTrail()
    P.lastX=nil
    if P.motion then P.motion:Hide() end
    if P.ticker then P.ticker:Cancel();P.ticker=nil end
    for _,button in ipairs(P.buttons) do button:Hide() end
end
local function rotates()
    local value=ns.Safe(ns.API.Call("C_CVar","GetCVarBool","rotateMinimap"))
    if value==nil then value=ns.Safe(ns.API.Call("C_CVar","GetCVar","rotateMinimap")) end
    if value==nil and type(GetCVar)=="function" then value=ns.Safe(GetCVar("rotateMinimap")) end
    return (value==true or value=="1" or value==1)
        and not ns.Safe(ns.API.Call("C_Minimap","IsRotateMinimapIgnored"),false)
end
function P.Pulse(motion)
    if not Minimap or not Minimap:IsShown() or not ns.char or not enabled() then P.Stop();return end
    if not motion and ns.db.settings.mapPassagePins~=false and not ns.Navigation.ticker and ns.Navigation.moving~=false then
        ns.Invoke("minimapObserve",ns.Travel.ObserveCrossing)
    end
    local map,x,y=ns.API.Position()
    map=map or ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    if map and map~=P.map and not motion then P.Refresh() end
    local frame=ns.Data.doorFrames[map] or ns.Data.interiorFrames[map]
    if frame and not x and type(UnitPosition)=="function" then
        local north,west,_,c=UnitPosition("player")
        north,west,c=ns.Safe(north),ns.Safe(west),ns.Safe(c)
        if c==frame.c and type(north)=="number" and type(west)=="number" then
            x,y=(frame.left-west)/frame.w,(frame.top-north)/frame.h
        end
    end
    local radius=ns.Safe(ns.API.Call("C_Minimap","GetViewRadius"))
    local w,h
    if map then
        local now=GetTime()
        if P.worldMap~=map or ((not P.worldWidth or not P.worldHeight or P.worldWidth<=0 or P.worldHeight<=0)
            and now>=(P.worldRetry or 0)) then
            P.worldRetry=now+1
            P.worldMap=map;P.worldWidth,P.worldHeight=ns.API.Call("C_Map","GetMapWorldSize",map)
            P.worldWidth,P.worldHeight=ns.Safe(P.worldWidth),ns.Safe(P.worldHeight)
        end
        w,h=P.worldWidth,P.worldHeight
    end
    w,h=ns.Safe(w),ns.Safe(h)
    if frame and (not w or not h or w<=0 or h<=0) then w,h=frame.w,frame.h end
    if not motion then
        P.rotating=rotates()
        if P.motion then P.motion:SetShown(P.rotating) end
    end
    local rotate=P.rotating
    local facing=0
    if rotate then facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing()) or nil end
    if not map or not x or not y or not radius or radius<=0 or not w or not h or w<=0 or h<=0 or type(facing)~="number" then
        hideTrail();P.lastX=nil;for _,button in ipairs(P.buttons) do button:Hide() end;return
    end
    local pixels=math.min(Minimap:GetWidth(),Minimap:GetHeight())*.5
    local route=ns.World.ShowTrail() and ns.WalkingNavigation.route
    local path=route and not route.pending and route.path
    local index=path and route.index
    if P.path==path and P.index==index and P.lastMap==map and P.lastX==x and P.lastY==y
        and P.nearW==w and P.nearH==h and P.lastFacing==facing and P.lastRadius==radius and P.lastPixels==pixels then return end
    P.lastMap,P.lastX,P.lastY,P.lastFacing,P.lastRadius,P.lastPixels=map,x,y,facing,radius,pixels
    local cosine,sine=math.cos(facing),math.sin(facing)
    P.path,P.index=path,index
    hideTrail()
    local occupied={}
    local function overlaps(entry,px,py,size)
        if not entry.instance and not entry.passage and not entry.active then return false end
        for _,p in ipairs(occupied) do
            if (p.x-px)^2+(p.y-py)^2<size^2 then return true end
        end
        occupied[#occupied+1]={x=px,y=py}
        return false
    end
    -- Rotation cannot bring distant points into the circle. Build a nearby
    -- set on the normal pulse so turning never scans the zone's pin list.
    if not motion or not P.nearby or P.nearMap~=map or P.nearRadius~=radius or P.nearW~=w or P.nearH~=h
        or ((x-P.nearX)*w)^2+((y-P.nearY)*h)^2>(radius*.25)^2 then
        P.nearby={};P.nearX,P.nearY,P.nearMap,P.nearRadius,P.nearW,P.nearH=x,y,map,radius,w,h
        for i,entry in ipairs(P.points) do
            local point=entry.point
            if point.map==map and ((point.x-x)*w)^2+((point.y-y)*h)^2<=(radius*1.3)^2 then
                P.nearby[#P.nearby+1]=i
            else P.buttons[i]:Hide() end
        end
    end
    for _,i in ipairs(P.nearby) do
        local button,entry=P.buttons[i],P.points[i]
        local point=entry.point
        local dx,dy=(point.x-x)*w,-(point.y-y)*h
        local px=(dx*cosine+dy*sine)/radius*pixels
        local py=(-dx*sine+dy*cosine)/radius*pixels
        -- Never clamp an off-map point onto the edge as though its position were exact.
        if px*px+py*py<(pixels-button:GetWidth()/2)^2 and not overlaps(entry,px,py,button:GetWidth()) then
            if button.entry.angle then ns.Navigation.RotateCrossing(button.icon,button.entry.angle,facing) end
            px,py=math.floor(px+.5),math.floor(py+.5)
            if button.pinX~=px or button.pinY~=py then
                button:ClearAllPoints();button:SetPoint("CENTER",Minimap,"CENTER",px,py)
                button.pinX,button.pinY=px,py
            end
            button:Show()
        else button:Hide() end
    end
    if path and index then trail(path,index,map,x,y,w,h,pixels/radius,pixels-ns.World.PinSize(true)*.35,cosine,sine) end
end
function P.Rebuild()
    if not ns.char or not enabled() or not Minimap or not Minimap:IsShown() then P.Stop();return end
    P.lastX=nil
    P.points={};P.nearby=nil
    local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"));P.map=map
    if not map then
        P.Stop()
        P.retries=(P.retries or 0)+1
        if P.retries<=8 then P.Refresh() end
        return
    end
    P.retries=nil
    if ns.db.settings.mapBoatPins~=false then
        for _,entry in ipairs(ns.Travel.BoardingPoints(map,false,true)) do
            local r=entry.route
            P.points[#P.points+1]={record={name=r.name,detail=r.description},point=entry.point,
                style="boat",boarding=r,journey=true}
        end
    end
    if map and ns.db.settings.discoveryMinimap and ns.db.settings.modules.world then
        local world=ns.World
        for _,entry in ipairs(world.LocationsOnMap(map)) do
            if not world.Status(entry.record) then P.points[#P.points+1]=entry end
        end
    end
    if ns.db.settings.modules.dungeons and ns.db.settings.mapDungeonPins~=false then
        for _,record in ipairs(ns.Data.journals or {}) do
            for _,p in ipairs(record.entrances or {record.entrance}) do
                if p.map==map then
                    local style=ns.World.InstanceStyle(record)
                    local kind=style=="raid" and "Raid" or "Dungeon"
                    P.points[#P.points+1]={record={name=record.name,
                        detail=kind..string.format(" entrance - %.1f, %.1f",p.x*100,p.y*100)},
                        point=p,instance=record,style=style,journey=true,icon="Interface\\LFGFrame\\LFGIcon-Dungeon"}
                end
            end
        end
    end
    if ns.Gathering and ns.db.settings.mapGuidePins~=false then
        local points,current=ns.Gathering.Points()
        for _,point in ipairs(points or {}) do
            if point.map==map then
                local index=point.gatherIndex
                P.points[#P.points+1]={record={name=point.label,detail=point.contactHint},point=point,
                    icon=index,style=index==current and "gatherNext" or "gather",journey=true,gather=index,passage=true,active=index==current}
            end
        end
    end
    -- Reserve the crossing before optional landmarks can hide its arrow.
    if ns.db.settings.mapWalkExits~=false then
        local shared={}
        for _,p in ipairs(ns.Travel.MapExits(map)) do
            if p.map==map and not p.farSide then
                local key=p.x..":"..p.y
                local entry={record={name=p.label,detail=ns.World.CrossingHint(p)},point=p,
                    style=ns.World.CrossingStyle(p),angle=p.angle,journey=true,passage=true}
                if shared[key] then
                    local first=shared[key]
                    first.branches=first.branches or {ns.Copy(first)}
                    first.branches[#first.branches+1]=entry
                else
                    shared[key]=entry
                    P.points[#P.points+1]=entry
                end
            end
        end
    end
    local function addPassage(p)
        P.points[#P.points+1]={record={name=p.label,detail=p.source..string.format(" - %.1f, %.1f",p.x*100,p.y*100)},point=p,
            style=ns.World.PassageStyle(p),journey=true,passage=true}
    end
    if map and ns.db.settings.mapPassagePins~=false then
        for _,p in ipairs(ns.World.MapPassages(map)) do addPassage(p) end
    end
    if map and ns.db.settings.mapAccessPins~=false then
        for _,p in ipairs(ns.Travel.AccessPoints(map)) do addPassage(p) end
    end
    if map and (ns.db.settings.journeyMinimap or ns.db.settings.flightMapPins) then
        local filters=Enum and Enum.MinimapTrackingFilter
        local taxiFilter=filters and filters.TaxiNode
        local nativeFlights=type(taxiFilter)=="number"
            and ns.Safe(ns.API.Call("C_Minimap","IsFilteredOut",taxiFilter))==false
        local ok,markers=pcall(ns.QuestMarkers.Markers,map,false,true)
        if not ok then ns.errors.minimapMarkers=tostring(markers) end
        for _,marker in ipairs(ok and markers or {}) do
            if marker.point.map==map and (marker.goal.t~="getfp" or not nativeFlights or marker.goal.node) then
                P.points[#P.points+1]={record={name=marker.name,detail=marker.source},point=marker.point,marker=marker,icon=marker.icon,style=ns.World.MarkerStyle(marker.goal),journey=true}
            end
        end
    end
    local stop=ns.db.settings.mapGuidePins~=false and ns.Navigation.mapStop
    if stop and stop.trailID and map and stop.map~=map then
        local projected=ns.Travel.Project(stop,map)
        if projected then
            projected.trailID=stop.trailID
            projected.passage=stop.passage or stop.label
            stop=projected
        end
    end
    if stop and stop.map==map then
        for _,entry in ipairs(P.points) do
            local point=entry.point
            local sameExit=entry.angle and ns.Travel.SameExit(stop,point)
            local samePlace=point.map==stop.map and math.abs(point.x-stop.x)<.0001 and math.abs(point.y-stop.y)<.0001
            if entry.journey and (sameExit or samePlace) then
                entry.active=true
                stop=nil
                break
            end
        end
    end
    if stop and stop.map==map and not stop.gatherIndex then
        local goal=ns.Navigation.goal
        local title=stop.label or stop.passage or (goal and ns.Journey.GoalText(goal)) or "Next stop"
        local style=ns.World.StopStyle(stop) or (not ns.char.customWaypoint and ns.World.MarkerStyle(goal)) or nil
        P.points[#P.points+1]={record={name=title,detail="Current path destination"},point=stop,
            icon=goal and not ns.char.customWaypoint and ns.QuestMarkers.Icon(goal) or "Interface\\Icons\\Ability_Tracking",style=style,angle=stop.crossingAngle,journey=true,active=true}
    end
    -- Prefer the active stop over nearby background markers. Keep observing
    -- crossings even in places that have no previously mapped openings.
    for i,entry in ipairs(P.points) do
        if entry.active then table.insert(P.points,1,table.remove(P.points,i));break end
    end
    if #P.points==0 and ns.db.settings.mapPassagePins==false and not (ns.db.settings.mapGuidePins~=false and ns.WalkingNavigation.route) then P.Stop();return end
    for i=#P.points+1,#P.buttons do P.buttons[i]:Hide() end
    for i,entry in ipairs(P.points) do
        local button=P.buttons[i]
        if not button then
            button=CreateFrame("Button",nil,Minimap);button:SetSize(18,18);button:SetFrameLevel(Minimap:GetFrameLevel()+4)
            button:RegisterForClicks("LeftButtonUp","RightButtonUp")
            button.icon=button:CreateTexture(nil,"ARTWORK");button.icon:SetAllPoints();button.icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
            button:SetScript("OnEnter",function(self)
                local e=self.entry;GameTooltip:SetOwner(self,"ANCHOR_LEFT");GameTooltip:SetText(ns.UI.DisplayText(e.record.name))
                local hint=e.journey and (e.record.detail or "Waypoint") or ns.World.BookHint(e.record,e.point)
                hint=ns.World.PinHint(e.style,hint,e.boarding or e.passage and e.point)
                if hint and hint~=e.record.name then GameTooltip:AddLine(ns.UI.DisplayText(hint),1,.82,.5,true) end
                if self.branches then
                    local nextBranch=self.branches[self.branchIndex%#self.branches+1]
                    GameTooltip:AddLine(ns.UI.DisplayText("Right-click for "..nextBranch.point.name),1,.82,.4,true)
                end
                if e.style=="wing" and e.marker then ns.Travel.FlightHover(GameTooltip,e.marker.goal.node,true) end
                if ns.TooltipDetails() then
                    GameTooltip:AddLine(e.instance and "Shift-click for the interior map" or e.marker and "Click to follow the path" or e.journey and "Click for waypoint" or "Shift-click for details",.8,.8,.8,true)
                end
                GameTooltip:Show()
            end)
            button:SetScript("OnLeave",function() GameTooltip:Hide() end)
            button:SetScript("OnClick",function(self,mouse)
                if mouse=="RightButton" then
                    if self.branches then
                        self.branchIndex=self.branchIndex%#self.branches+1
                        self.entry=self.branches[self.branchIndex]
                        ns.World.SetPinIcon(self,self.entry.icon,self.entry.style,self.entry.angle)
                        self.style=self.entry.style
                        P.lastX=nil
                        P.Pulse()
                        self:GetScript("OnEnter")(self)
                    end
                    return
                end
                if self.entry.style=="wing" and self.entry.marker and self.entry.marker.goal.node and IsShiftKeyDown() then
                    ns.Travel.CompareFlight(self.entry.marker.goal.node)
                    self:GetScript("OnEnter")(self)
                elseif self.entry.boarding then
                    ns.Travel.FollowBoardingPoint(self.entry.boarding)
                elseif self.entry.instance then
                    local e=self.entry
                    if IsShiftKeyDown() then return ns.Main.OpenInstanceMap(e.instance) end
                    ns.Navigation.SetCustomWaypoint({map=e.point.map,x=e.point.x,y=e.point.y,passage=e.instance.name.." entrance"},false)
                elseif self.entry.gather then ns.Gathering.Focus(self.entry.gather)
                elseif self.entry.passage then
                    ns.Travel.FollowPassage(self.entry.point,false)
                elseif self.entry.marker then ns.Navigation.FollowMarker(self.entry.marker,false)
                elseif self.entry.journey then
                    local p=self.entry.point;ns.API.MapPoint(p.map,p.x,p.y)
                elseif IsShiftKeyDown() then
                    ns.Main.tab="Adventure";ns.Main.sub="World";ns.Main.bookSelection=self.entry.record.id;ns.Main.query="";ns.Main.zoneOnly=false;ns.Main.hideDone=false
                    ns.UI.main:Show();ns.Main.Render()
                else ns.World.Waypoint(self.entry.record,self.entry.point) end
            end)
            P.buttons[i]=button
        end
        local prior=button.entry and button.entry.point
        if not entry.branches or not prior or prior.x~=entry.point.x or prior.y~=entry.point.y or prior.map~=entry.point.map
            or not entry.branches[button.branchIndex] then
            button.branchIndex=1
        end
        button.branches=entry.branches
        button.entry=button.branches and button.branches[button.branchIndex] or entry
        local selected=button.entry
        local icon=selected.icon or "Interface\\Icons\\INV_Misc_Book_09"
        local level=entry.active and 25 or entry.style=="exit" and 23 or entry.angle and 22 or entry.instance and 21 or entry.style=="access" and 12 or entry.style and 18 or 4
        button:SetFrameLevel(Minimap:GetFrameLevel()+level)
        local size=ns.World.PinSize(true)
        if button.iconKey~=icon or button.style~=selected.style or button:GetWidth()~=size then
            button:SetSize(size,size)
            ns.World.SetPinIcon(button,icon,selected.style,selected.angle)
            button.iconKey,button.style=icon,selected.style
        end
    end
    P.Pulse()
    if not P.ticker and C_Timer.NewTicker then
        P.ticker=C_Timer.NewTicker(.35,function() ns.Invoke("discoveryPinsPulse",P.Pulse) end)
    end
end
function P.Refresh()
    ns.After("discoveryPinsRefresh",P.Rebuild,0.25)
end
function P.Create()
    if P.hooked or not Minimap then return end
    -- Keep bearings and the walking trail in the same frame. The slow ticker
    -- still owns observations, map changes and checking rotation overrides.
    P.motion=CreateFrame("Frame",nil,Minimap)
    P.motion:Hide()
    local elapsed=0
    P.motion:SetScript("OnUpdate",function(_,delta)
        elapsed=elapsed+delta
        if elapsed<1/60 then return end
        elapsed=elapsed%(1/60)
        ns.Invoke("minimapMotion",P.Pulse,true)
    end)
    P.hooked=true;Minimap:HookScript("OnShow",P.Refresh);Minimap:HookScript("OnHide",P.Stop);P.Refresh()
end
ns.On("CVAR_UPDATE",function(name)
    name=ns.Safe(name)
    if P.hooked and P.ticker and (name=="rotateMinimap" or name=="ROTATE_MINIMAP") then P.Pulse() end
end)
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"location") and not ns.Changed(kind,"quests","identity","journey","books") then
        if P.map~=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player")) then P.Refresh() end
    elseif ns.Changed(kind,"quests","identity","journey","books") then P.Refresh() end
end)
ns.Listen("SETTINGS_CHANGED",P.Refresh)
ns.On("PLAYER_ENTERING_WORLD",function() P.Create();P.Refresh() end)
ns.On("ZONE_CHANGED",P.Refresh)
ns.On("ZONE_CHANGED_INDOORS",P.Refresh)
ns.On("ZONE_CHANGED_NEW_AREA",P.Refresh)
ns.On("MINIMAP_UPDATE_ZOOM",P.Refresh)
ns.On("MINIMAP_UPDATE_TRACKING",P.Refresh)
