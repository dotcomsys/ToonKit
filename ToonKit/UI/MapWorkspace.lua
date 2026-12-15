local addonName, ns = ...
local A={worldPoints={}};ns.MapWorkspace=A
local layers={
    {"mapPins","Show ToonKit map layers"},
    {"mapGuidePins","Current guide destination"},
    {"questMapPins","Quests in my log"},
    {"questPickupPins","Eligible quest pickups"},
    {"flightMapPins","Green flight masters (both maps)"},
    {"mapBoatPins","Boats and ferries (both maps)"},
    {"mapTransportPins","Airships and zeppelins"},
    {"mapWalkExits","Zone arrows (both maps)"},
    {"mapPassagePins","Caves, crypts and exits (both maps)"},
    {"mapAccessPins","Passes, gates, lifts and buildings"},
    {"mapDungeonPins","Dungeon and raid entrances (both maps)"},
    {"mapBookPins","Books and discoveries"},
    {"gearHuntPins","Tracked gear hunts"},
    {"journeyMinimap","Quest minimap pins"},
}
local function zoneLevels(mapID)
    local low,high=ns.API.Call("C_Map","GetMapLevels",mapID)
    low,high=ns.Safe(low),ns.Safe(high)
    if type(low)=="number" and type(high)=="number" and low>0 and high>=low then return low,high end
    local suggested=ns.Data.mapLevels[mapID]
    if suggested then return suggested[1],suggested[2],true end
end
local function fileDimension(pixels,tileSize)
    local size=16
    while size<pixels do size=size*2 end
    return math.min(size,tileSize)
end
local unexploredBrightness=.74
local function revealPool(map)
    if type(map.EnumeratePinsByTemplate)=="function" then
        for pin in map:EnumeratePinsByTemplate("MapExplorationPinTemplate") do
            if pin~=A.nativeRevealPin then
                A.nativeRevealPin=pin
                -- Use Blizzard's exploration plane so these tiles stay below its normal artwork at every zoom.
                A.nativeRevealTiles=CreateTexturePool(pin,"BACKGROUND")
            end
            return A.nativeRevealTiles,true
        end
    end
    return A.zoneArt.tiles,false
end
function A.RefreshZoneMap()
    local map=WorldMapFrame
    if not A.zoneRange or not map:IsShown() then return end
    if A.revealTiles then A.revealTiles:ReleaseAll() end
    A.zoneRange:Hide()
    local mapID=ns.Safe(map:GetMapID())
    if type(mapID)~="number" then return end
    local info=ns.API.Call("C_Map","GetMapInfo",mapID)
    if type(info)~="table" or not Enum or not Enum.UIMapType or ns.Safe(info.mapType)~=Enum.UIMapType.Zone then return end
    local low,high,suggested=zoneLevels(mapID)
    if low then
        local levels=low==high and tostring(low) or ("%d-%d"):format(low,high)
        A.zoneLabel:SetText((suggested and "Suggested " or "Level ")..levels)
        A.zoneRange:SetWidth(A.zoneLabel:GetStringWidth()+14)
        A.zoneRange:Show()
    end
    -- OpenMap owns the art and coordinate system in stitched mode.
    if not A.zoneArt or A.Stitched() then return end
    local artID=ns.Safe(ns.API.Call("C_Map","GetMapArtID",mapID))
    local overlays=artID and ns.Data.mapReveal[artID]
    if not overlays then return end
    local explored=ns.Safe(ns.API.Call("C_MapExplorationInfo","GetExploredMapTextures",mapID))
    local artLayers=ns.Safe(ns.API.Call("C_Map","GetMapArtLayers",mapID))
    if type(artLayers)~="table" or #artLayers~=1 then return end
    local layer=artLayers[1]
    local tileWidth,tileHeight=ns.Safe(layer.tileWidth),ns.Safe(layer.tileHeight)
    local artWidth,artHeight=ns.Safe(layer.layerWidth),ns.Safe(layer.layerHeight)
    if type(tileWidth)~="number" or type(tileHeight)~="number"
        or type(artWidth)~="number" or type(artHeight)~="number"
        or math.min(tileWidth,tileHeight,artWidth,artHeight)<=0 then return end
    local scaleX,scaleY=A.zoneArt:GetWidth()/artWidth,A.zoneArt:GetHeight()/artHeight
    if scaleX<=0 or scaleY<=0 then return end
    local tiles,nativeDrawsExplored=revealPool(map)
    A.revealTiles=tiles
    local discovered={}
    for _,overlay in ipairs(type(explored)=="table" and explored or {}) do
        local width,height=ns.Safe(overlay.textureWidth),ns.Safe(overlay.textureHeight)
        local x,y=ns.Safe(overlay.offsetX),ns.Safe(overlay.offsetY)
        if type(width)=="number" and type(height)=="number" and type(x)=="number" and type(y)=="number" then
            local bounds=("%d:%d:%d:%d"):format(width,height,x,y)
            discovered[bounds]=nativeDrawsExplored and ns.Safe(overlay.isShownByMouseOver)~=true and "native" or "normal"
        end
    end
    local ordered={}
    for bounds in pairs(overlays) do ordered[#ordered+1]=bounds end
    table.sort(ordered)
    for _,bounds in ipairs(ordered) do
        local width,height,x,y=bounds:match("^(%d+):(%d+):(%-?%d+):(%-?%d+)$")
        if width and discovered[bounds]~="native" then
            width,height,x,y=tonumber(width),tonumber(height),tonumber(x),tonumber(y)
            local columns, index=math.ceil(width/tileWidth),0
            local brightness=discovered[bounds] and 1 or unexploredBrightness
            for fileID in overlays[bounds]:gmatch("%d+") do
                local dx,dy=index%columns*tileWidth,math.floor(index/columns)*tileHeight
                local w,h=math.min(width-dx,tileWidth),math.min(height-dy,tileHeight)
                fileID=tonumber(fileID)
                if w>0 and h>0 and fileID>0 then
                    local tile=tiles:Acquire()
                    tile:SetPoint("TOPLEFT",A.zoneArt,"TOPLEFT",(x+dx)*scaleX,-(y+dy)*scaleY)
                    tile:SetSize(w*scaleX,h*scaleY)
                    tile:SetTexture(fileID,nil,nil,"TRILINEAR")
                    tile:SetTexCoord(0,w/fileDimension(w,tileWidth),0,h/fileDimension(h,tileHeight))
                    tile:SetDrawLayer("BACKGROUND",brightness==1 and 1 or 0)
                    tile:SetVertexColor(brightness,brightness,brightness,1)
                    tile:Show()
                end
                index=index+1
            end
        end
    end
end
function A.Provider()
    local api=OpenMapAPI
    return type(api)=="table" and api.major==1 and api or nil
end
function A.Stitched()
    local api=A.Provider()
    if not api or type(api.IsStitched)~="function" then return false end
    local ok,value=pcall(api.IsStitched);return ok and ns.Safe(value)==true
end
function A.Supported()
    local api=A.Provider()
    return api and type(api.version)=="number" and api.version>=2 and type(api.CanvasFromWorldPos)=="function"
        and type(api.ArtTopLevel)=="function"
end
function A.Project(point,map)
    if A.Stitched() then return point end
    return ns.Travel.Project(point,map)
end
function A.CanvasPoint(point,map)
    if not A.Stitched() then
        local p=ns.Travel.Project(point,map);return p and p.x,p and p.y
    end
    if not ns.db.settings.openMapIntegration or not A.Supported() or not CreateVector2D then return end
    local key=table.concat({point.map,point.x,point.y},":")
    local world=A.worldPoints[key]
    if not world then
        local continent,pos=ns.API.Call("C_Map","GetWorldPosFromMapPos",point.map,CreateVector2D(point.x,point.y))
        continent=ns.Safe(continent)
        if type(continent)~="number" or not pos or type(pos.GetXY)~="function" then return end
        local ok,x,y=pcall(pos.GetXY,pos);x,y=ns.Safe(x),ns.Safe(y)
        if not ok or type(x)~="number" or type(y)~="number" then return end
        world={continent=continent,x=x,y=y};A.worldPoints[key]=world
    end
    local good,mx,my=pcall(A.Provider().CanvasFromWorldPos,world.continent,world.x,world.y)
    mx,my=ns.Safe(mx),ns.Safe(my)
    -- Coordinates outside 0..1 are intentional: OpenMap shows neighbouring maps.
    if good and type(mx)=="number" and type(my)=="number" then return mx,my end
end
-- Use OpenMap's registered AceConfig option, exactly as its own settings UI does.
-- Never write OpenMapDB, patch its methods, or replace the M binding.
function A.EnabledOption()
    if not LibStub then return end
    local registry=LibStub("AceConfigRegistry-3.0",true)
    if not registry or type(registry.GetOptionsTable)~="function" then return end
    local ok,options=pcall(registry.GetOptionsTable,registry,"OpenMap","dialog","ToonKit")
    local option=ok and type(options)=="table" and options.args and options.args.enabled
    if type(option)=="table" and type(option.get)=="function" and type(option.set)=="function" then return option end
end
function A.OpenMapEnabled()
    local option=A.EnabledOption();if not option then return end
    local ok,value=pcall(option.get,{"enabled"})
    if ok and type(value)=="boolean" then return value end
end
function A.SetOpenMap(value)
    if InCombatLockdown() then ns.Message("Change seamless map mode after combat.");return end
    local option=A.EnabledOption();if not option then ns.Message("The seamless map control is unavailable.");return end
    local ok,err=pcall(option.set,{"enabled"},value==true)
    if not ok then ns.errors.openMapToggle=tostring(err);ns.Message("The seamless map mode could not be changed. See /tk diagnostics.");return end
    A.reloadPending=true;A.Refresh()
end
function A.Refresh()
    if not A.panel or not A.panel:IsShown() then return end
    for _,check in ipairs(A.checks) do check:SetChecked(ns.db.settings[check.key]~=false) end
    A.compat:SetChecked(ns.db.settings.openMapIntegration~=false)
    local enabled=A.OpenMapEnabled()
    A.enable:SetChecked(enabled==true);A.enable:SetEnabled(enabled~=nil and not InCombatLockdown())
    local text=A.reloadPending and "Map mode saved. Type /reload to apply."
        or enabled==nil and "No compatible seamless map is loaded."
        or A.Stitched() and "Seamless view is active." or "Seamless map mode applies after /reload."
    if not A.reloadPending then
        if (A.Provider() or enabled~=nil) and not A.Supported() then text="The installed map provider lacks seamless pin support."
        elseif A.Stitched() and ns.db.settings.openMapIntegration==false then text="Seamless view is active. ToonKit pins are turned off for this provider."
        elseif A.Stitched() and ns.db.settings.mapPins==false then text="Seamless view is active. ToonKit map layers are turned off." end
    end
    if not A.reloadPending and not A.Stitched() then
        local summary=ns.World.pinSummary
        if ns.db.settings.mapPins==false then text="ToonKit map layers are off."
        elseif summary and summary.map==ns.Safe(WorldMapFrame:GetMapID()) then
            text=string.format("%d markers · %d openings · %d landmarks",summary.pins,summary.openings,summary.landmarks)
        else text="Waiting for the selected map." end
    end
    A.status:SetText(text)
    local y=40
    local function place(check)
        check:ClearAllPoints()
        check:SetPoint("TOPLEFT",A.panel,"TOPLEFT",12,-y)
        y=y+math.max(24,check.label:GetStringHeight()+8)
    end
    for _,check in ipairs(A.checks) do place(check) end
    local providerAvailable=enabled~=nil or A.Provider()~=nil
    A.compat:SetShown(providerAvailable)
    A.enable:SetShown(enabled~=nil)
    if providerAvailable then
        y=y+5
        place(A.compat)
        if enabled~=nil then place(A.enable) end
    end
    A.status:ClearAllPoints()
    A.status:SetPoint("TOPLEFT",A.panel,"TOPLEFT",16,-y-7)
    y=y+A.status:GetStringHeight()+18
    local optionsAvailable=SlashCmdList and type(SlashCmdList.OPENMAP)=="function"
    A.options:SetShown(optionsAvailable==true)
    if optionsAvailable then
        A.options:ClearAllPoints()
        A.options:SetPoint("TOPLEFT",A.panel,"TOPLEFT",14,-y)
        y=y+A.options:GetHeight()+9
    end
    A.panel:SetHeight(y)
end
function A.Connect()
    local api=A.Provider();if not api or A.connected==api then return end
    if type(api.RegisterCallback)=="function" then
        local function changed() ns.After("openMapView",function() ns.World.RefreshPins();A.Refresh();A.RefreshZoneMap() end) end
        api.RegisterCallback(A,"OpenMap_ViewChanged",changed)
        api.RegisterCallback(A,"OpenMap_StitchedChanged",changed)
    end
    if type(api.RegisterMenuToggle)=="function" then
        for _,definition in ipairs(layers) do local key,label=definition[1],definition[2]
            api.RegisterMenuToggle("ToonKit",{id=key,label=label,section="ToonKit",tab="show",
                get=function() return ns.db and ns.db.settings[key]~=false end,
                set=function(on) ns.SetSetting(key,on==true) end})
        end
    end
    A.connected=api
end
function A.Create()
    ns.World.AttachMap()
    A.Connect()
    if A.button or not WorldMapFrame then return end
    local map=WorldMapFrame
    local button=CreateFrame("Button",nil,map,"UIPanelButtonTemplate");A.button=button
    button:SetSize(132,24);button:SetText("ToonKit layers");button:SetPoint("BOTTOMLEFT",map,"BOTTOMLEFT",16,38)
    button:SetFrameLevel(map:GetFrameLevel()+40)
    local zoneRange=CreateFrame("Frame",nil,map,"BackdropTemplate");A.zoneRange=zoneRange
    zoneRange:SetPoint("TOP",map.ScrollContainer or map,"TOP",0,map.ScrollContainer and -10 or -80)
    zoneRange:SetHeight(18)
    zoneRange:SetFrameLevel(button:GetFrameLevel())
    zoneRange:EnableMouse(false)
    zoneRange:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=10})
    zoneRange:SetBackdropColor(.045,.038,.027,.95);zoneRange:SetBackdropBorderColor(.55,.43,.24,1)
    A.zoneLabel=zoneRange:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    A.zoneLabel:SetPoint("CENTER")
    zoneRange:Hide()
    local canvas=type(map.GetCanvas)=="function" and map:GetCanvas()
    if canvas then
        local art=CreateFrame("Frame",nil,canvas);A.zoneArt=art
        art:SetAllPoints(canvas)
        art.tiles=CreateTexturePool(art,"ARTWORK")
        local function refresh() ns.After("zoneMapArt",A.RefreshZoneMap,0) end
        art:SetScript("OnSizeChanged",refresh)
        map:HookScript("OnShow",refresh)
        if type(map.OnMapChanged)=="function" then hooksecurefunc(map,"OnMapChanged",refresh) end
        refresh()
    end
    local panel=CreateFrame("Frame",nil,map,"BackdropTemplate");A.panel=panel
    panel:SetSize(308,320);panel:SetPoint("BOTTOMLEFT",button,"TOPLEFT",0,5);panel:SetClampedToScreen(true)
    panel:SetFrameStrata("FULLSCREEN_DIALOG")
    panel:SetFrameLevel(button:GetFrameLevel()+10);panel:EnableMouse(true)
    panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=12})
    panel:SetBackdropColor(.070,.054,.036,1);panel:SetBackdropBorderColor(.72,.55,.30,1)
    panel.header=panel:CreateTexture(nil,"BACKGROUND")
    panel.header:SetPoint("TOPLEFT",6,-6);panel.header:SetPoint("TOPRIGHT",-6,-6);panel.header:SetHeight(31)
    panel.divider=panel:CreateTexture(nil,"ARTWORK")
    panel.divider:SetPoint("TOPLEFT",panel.header,"BOTTOMLEFT");panel.divider:SetPoint("TOPRIGHT",panel.header,"BOTTOMRIGHT");panel.divider:SetHeight(1)
    panel.title=ns.UI.Label(panel,"Map layers",14,-14,240,"GameFontNormalLarge")
    ns.UI.FinishChrome(panel)
    local close=CreateFrame("Button",nil,panel,"UIPanelCloseButton");close:SetPoint("TOPRIGHT",-2,-2)
    close:SetScript("OnClick",function() panel:Hide() end)
    A.checks={}
    for _,definition in ipairs(layers) do local key,label=definition[1],definition[2]
        local check=CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate");check:SetSize(24,24)
        check.label=ns.UI.Label(check,label,28,-4,246,"GameFontHighlight");check.key=key
        check:SetScript("OnClick",function(self) ns.SetSetting(key,self:GetChecked()==true) end)
        A.checks[#A.checks+1]=check
    end
    A.compat=CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate");A.compat:SetSize(24,24)
    A.compat.label=ns.UI.Label(A.compat,"ToonKit layers on seamless maps",28,-4,246,"GameFontHighlight")
    A.compat:SetScript("OnClick",function(self) ns.SetSetting("openMapIntegration",self:GetChecked()==true) end)
    A.enable=CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate");A.enable:SetSize(24,24)
    A.enable.label=ns.UI.Label(A.enable,"Enable seamless map (requires reload)",28,-4,246,"GameFontHighlight")
    A.enable:SetScript("OnClick",function(self) A.SetOpenMap(self:GetChecked()==true) end)
    A.status=ns.UI.Label(panel,"",16,-40,276,"GameFontHighlightSmall")
    local options=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate");A.options=options
    options:SetSize(160,25);options:SetText("Seamless map settings")
    options:SetScript("OnClick",function()
        if SlashCmdList and type(SlashCmdList.OPENMAP)=="function" then SlashCmdList.OPENMAP("") else ns.Message("No compatible seamless map is loaded.") end
    end)
    panel:Hide();panel:SetScript("OnShow",A.Refresh)
    button:SetScript("OnClick",function() panel:SetShown(not panel:IsShown()) end)
    map:HookScript("OnHide",function() panel:Hide() end)
end
ns.On("PLAYER_LOGIN",function() ns.After("mapWorkspace",A.Create) end)
ns.On("PLAYER_ENTERING_WORLD",function() A.worldPoints={} end)
ns.On("MAP_EXPLORATION_UPDATED",function() ns.After("zoneMapArt",A.RefreshZoneMap,0) end)
ns.On("ADDON_LOADED",function(name) if name=="OpenMap" or name=="Blizzard_WorldMap" then ns.After("mapWorkspace",A.Create) end end)
ns.Listen("SETTINGS_CHANGED",A.Refresh)
ns.Listen("SETTINGS_CHANGED",A.RefreshZoneMap)
