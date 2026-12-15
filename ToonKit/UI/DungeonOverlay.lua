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
        panel.line=panel:CreateLine(nil,"OVERLAY");panel.line:SetColorTexture(1,.79,.2,1);panel.line:SetThickness(3)
    end
    local scale=2/arch.scale
    local function xy(a,b)return 122+(a-x)*1002*scale,95+(b-y)*668*scale end
    local function near(a,b,c,d,h,t)
        if z<h-3*arch.scale or z>t+2*arch.scale then return false end
        local i,j=xy(a,b);local k,l=xy(c,d)
        return math.min(i,k)>2 and math.max(i,k)<242 and math.min(j,l)>3 and math.max(j,l)<164
    end
    R.Edges(panel,floor,xy,150,near)
    local view=ns.DungeonView
    local path=view.followFloor==floor and view.followPath
    local u,v=R.Next(floor,x,y,z,path,view.followPart,view.followDungeon)
    panel.line:Hide()
    if u then
        local a,b=xy(u,v)
        local dx,dy=a-122,b-95
        local len=math.sqrt(dx*dx+dy*dy)
        local k=math.min(1,61/math.max(1,len))
        panel.line:SetStartPoint("CENTER",panel,0,0);panel.line:SetEndPoint("CENTER",panel,k*dx,-k*dy);panel.line:Show()
    end
    panel.icon:SetRotation((ns.Safe(GetPlayerFacing()) or 0)-math.rad(ns.Data.floorNorth[floor] or 0))
    panel.text:SetText(u and "Gold - next surveyed turn" or "Local floor - no safe bearing")
    panel:Show()
end
local function update()
    if ticker then ticker:Cancel();ticker=nil end
    if panel then panel:Hide() end
    if ns.db and ns.db.settings.modules.dungeons~=false and ns.db.settings.dungeonOverlay and R.Current() and type(IsInInstance)=="function" and ns.Safe(IsInInstance()) and C_Timer and C_Timer.NewTicker then
        ticker=C_Timer.NewTicker(.25,function() ns.Invoke("dungeonOverlay",refresh) end)
    end
end
ns.On("PLAYER_ENTERING_WORLD",update)
ns.On("PLAYER_LEAVING_WORLD",function()
    local view=ns.DungeonView
    view.followPath,view.followPart,view.followDungeon=nil,nil,nil
    if ticker then ticker:Cancel();ticker=nil end
    if panel then panel:Hide() end
    ns.Navigation.UpdateTicker()
end)
ns.Listen("SETTINGS_CHANGED",update)
