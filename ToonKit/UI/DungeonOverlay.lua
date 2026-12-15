local addonName, ns = ...
local R=ns.DungeonModel
local panel,ticker
local function refresh()
    local floor,x,y,z=R.Player()
    local arch=floor and ns.Data.architecture and ns.Data.architecture[floor]
    if not arch or not z or not arch.edges[1] then if panel then panel:Hide() end;return end
    if not panel then
        panel=CreateFrame("Frame",nil,UIParent);panel:SetSize(244,190);panel:EnableMouse(false)
        panel:SetPoint("RIGHT",-32,-50);panel:SetFrameStrata("LOW")
        panel.bg=panel:CreateTexture(nil,"BACKGROUND");panel.bg:SetAllPoints();panel.bg:SetColorTexture(.015,.055,.09,.63)
        panel.icon=panel:CreateTexture(nil,"OVERLAY");panel.icon:SetSize(20,20);panel.icon:SetPoint("CENTER")
        panel.icon:SetTexture("Interface\\Minimap\\Rotating-MinimapArrow")
        panel.text=panel:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        panel.text:SetPoint("BOTTOM",0,5);panel.text:SetWidth(236)
        panel.text:SetWordWrap(true);panel.text:SetMaxLines(3)
        panel.line=panel:CreateLine(nil,"OVERLAY");panel.line:SetColorTexture(1,.79,.2,1);panel.line:SetThickness(3)
    end
    local scale=2/arch.scale
    local function xy(a,b)return 122+(a-x)*1002*scale,95+(b-y)*668*scale end
    local range={left=3,right=241,top=3,bottom=145,flat=true}
    range.nearby={left=x-120/(1002*scale),right=x+120/(1002*scale),
        top=y-94/(668*scale),bottom=y+52/(668*scale)}
    local band={lo=z-2*arch.scale,hi=z+3*arch.scale}
    if panel.floor~=floor or panel.x~=x or panel.y~=y or panel.z~=z then
        R.Edges(panel,floor,xy,150,nil,band,range)
        panel.floor,panel.x,panel.y,panel.z=floor,x,y,z
    end
    local u,v=R.Target(floor,x,y,z)
    panel.line:Hide()
    if u then
        local a,b=xy(u,v)
        local dx,dy=a-122,b-95
        local len=math.sqrt(dx*dx+dy*dy)
        local k=math.min(1,61/math.max(1,len),48/math.max(1,dy))
        panel.line:SetStartPoint("CENTER",panel,0,0);panel.line:SetEndPoint("CENTER",panel,k*dx,-k*dy);panel.line:Show()
    end
    local facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing()) or 0
    panel.icon:SetRotation(facing-math.rad(ns.Data.floorNorth[floor] or 0))
    local title,hint=R.Status()
    panel.text:SetText(ns.UI.DisplayText(title and (title..(not u and hint and ("\n"..hint) or ""))
        or (u and "Gold - next surveyed turn" or "Local floor - no safe bearing")))
    panel:Show()
end
local function update()
    if ticker then ticker:Cancel();ticker=nil end
    if panel then panel:Hide() end
    if ns.db and ns.db.settings.modules.dungeons~=false and ns.db.settings.dungeonOverlay
        and R.Current() and type(IsInInstance)=="function" and ns.Safe(IsInInstance())
        and C_Timer and C_Timer.NewTicker and ns.DungeonView.Capabilities(UIParent).lines then
        ticker=C_Timer.NewTicker(.25,function() ns.Invoke("dungeonOverlay",refresh) end)
    end
end
ns.On("PLAYER_ENTERING_WORLD",update)
ns.On("PLAYER_LEAVING_WORLD",function()
    R.Stop()
    if ticker then ticker:Cancel();ticker=nil end
    if panel then panel:Hide() end
end)
ns.Listen("SETTINGS_CHANGED",update)
