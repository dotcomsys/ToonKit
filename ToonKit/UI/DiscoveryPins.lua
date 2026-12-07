local addonName, ns = ...
local P={buttons={},points={}};ns.DiscoveryPins=P
function P.Stop()
    P.lastX=nil
    if P.ticker then P.ticker:Cancel();P.ticker=nil end
    for _,button in ipairs(P.buttons) do button:Hide() end
end
function P.Pulse()
    if not Minimap or not Minimap:IsShown() or not ns.char or not (ns.db.settings.discoveryMinimap or ns.db.settings.journeyMinimap) then P.Stop();return end
    local map,x,y=ns.API.Position()
    local radius=ns.Safe(ns.API.Call("C_Minimap","GetViewRadius"))
    local w,h
    if map then
        local now=GetTime()
        if P.worldMap~=map or ((not P.worldWidth or not P.worldHeight) and now>=(P.worldRetry or 0)) then
            P.worldRetry=now+1
            P.worldMap=map;P.worldWidth,P.worldHeight=ns.API.Call("C_Map","GetMapWorldSize",map)
            P.worldWidth,P.worldHeight=ns.Safe(P.worldWidth),ns.Safe(P.worldHeight)
        end
        w,h=P.worldWidth,P.worldHeight
    end
    w,h=ns.Safe(w),ns.Safe(h)
    local rotate=ns.Safe(ns.API.Call("C_CVar","GetCVarBool","rotateMinimap"),false)
    local facing=0
    if rotate then facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing()) or nil end
    if not map or not x or not y or not radius or radius<=0 or not w or not h or w<=0 or h<=0 or rotate and facing==nil then
        P.lastX=nil;for _,button in ipairs(P.buttons) do button:Hide() end;return
    end
    local pixels=math.min(Minimap:GetWidth(),Minimap:GetHeight())*.5
    if P.lastMap==map and P.lastX==x and P.lastY==y and P.lastFacing==facing and P.lastRadius==radius and P.lastPixels==pixels then return end
    P.lastMap,P.lastX,P.lastY,P.lastFacing,P.lastRadius,P.lastPixels=map,x,y,facing,radius,pixels
    local cosine,sine=math.cos(facing),math.sin(facing)
    for i,entry in ipairs(P.points) do
        local button=P.buttons[i];local point=entry.point
        if point.map==map then
            local dx,dy=(point.x-x)*w,-(point.y-y)*h
            local px=(dx*cosine+dy*sine)/radius*pixels
            local py=(-dx*sine+dy*cosine)/radius*pixels
            -- Never clamp an off-map point onto the edge as though its position were exact.
            if px*px+py*py<(pixels-10)^2 then
                px,py=math.floor(px+.5),math.floor(py+.5)
                if button.pinX~=px or button.pinY~=py then
                    button:ClearAllPoints();button:SetPoint("CENTER",Minimap,"CENTER",px,py)
                    button.pinX,button.pinY=px,py
                end
                button:Show()
            else button:Hide() end
        else button:Hide() end
    end
end
function P.Rebuild()
    if not ns.char or not (ns.db.settings.discoveryMinimap or ns.db.settings.journeyMinimap) or not Minimap or not Minimap:IsShown() or not C_Minimap or type(C_Minimap.GetViewRadius)~="function" then P.Stop();return end
    local previous=P.points
    P.points={}
    local map=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"));P.map=map
    if map and ns.db.settings.discoveryMinimap and ns.db.settings.modules.world then
        local world=ns.World
        for _,entry in ipairs(world.LocationsOnMap(map)) do
            if not world.Status(entry.record) then P.points[#P.points+1]=entry end
        end
    end
    if ns.db.settings.journeyMinimap and map then
        local filters=Enum and Enum.MinimapTrackingFilter
        local taxiFilter=filters and filters.TaxiNode
        local nativeFlights=type(taxiFilter)=="number"
            and ns.Safe(ns.API.Call("C_Minimap","IsFilteredOut",taxiFilter))==false
        for _,marker in ipairs(ns.QuestMarkers.Markers(map,false,true)) do
            if marker.point.map==map and (marker.goal.t~="getfp" or not nativeFlights) then
                P.points[#P.points+1]={record={name=marker.name,detail=marker.source},point=marker.point,icon=marker.icon,journey=true}
            end
        end
    end
    if #P.points==0 then P.Stop();return end
    for i=#P.points+1,#previous do P.buttons[i]:Hide() end
    for i,entry in ipairs(P.points) do
        local button=P.buttons[i]
        if not button then
            button=CreateFrame("Button",nil,Minimap);button:SetSize(18,18);button:SetFrameLevel(Minimap:GetFrameLevel()+4)
            button.icon=button:CreateTexture(nil,"ARTWORK");button.icon:SetAllPoints();button.icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
            button:SetScript("OnEnter",function(self)
                local e=self.entry;GameTooltip:SetOwner(self,"ANCHOR_LEFT");GameTooltip:SetText(e.record.name)
                GameTooltip:AddLine(e.record.detail or "Library book",1,.82,.5,true)
                GameTooltip:AddLine(e.journey and "Click: waypoint" or "Click: location   |   Shift-click: book details",.8,.8,.8,true);GameTooltip:Show()
            end)
            button:SetScript("OnLeave",function() GameTooltip:Hide() end)
            button:SetScript("OnClick",function(self)
                if self.entry.journey then
                    local p=self.entry.point;ns.API.MapPoint(p.map,p.x,p.y)
                elseif IsShiftKeyDown() then
                    ns.Main.tab="Adventure";ns.Main.sub="World";ns.Main.bookSelection=self.entry.record.id;ns.Main.query="";ns.Main.zoneOnly=false;ns.Main.hideDone=false
                    ns.UI.main:Show();ns.Main.Render()
                else ns.World.Waypoint(self.entry.record,self.entry.point) end
            end)
            P.buttons[i]=button
        end
        button.entry=entry
        local icon=entry.icon or "Interface\\Icons\\INV_Misc_Book_09"
        if button.iconKey~=icon then button.icon:SetTexture(icon);button.iconKey=icon end
        local old=previous[i] and previous[i].point
        local point=entry.point
        if not old or old.map~=point.map or old.x~=point.x or old.y~=point.y then P.lastX=nil end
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
    P.hooked=true;Minimap:HookScript("OnShow",P.Refresh);Minimap:HookScript("OnHide",P.Stop);P.Refresh()
end
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"location") and not ns.Changed(kind,"quests","identity","journey","books") then
        if P.map~=ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player")) then P.Refresh() end
    elseif ns.Changed(kind,"quests","identity","journey","books") then P.Refresh() end
end)
ns.Listen("SETTINGS_CHANGED",P.Refresh)
ns.On("MINIMAP_UPDATE_ZOOM",P.Pulse)
ns.On("MINIMAP_UPDATE_TRACKING",P.Refresh)
