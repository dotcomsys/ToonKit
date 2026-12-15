-- Compile every manifest and execute the main addon in client load order.
local ns={}
function GetBuildInfo() return "1.60.1","71427","",16001 end
local widget={SetScript=function()end,RegisterEvent=function()end,Hide=function()end,Show=function()end}
function CreateFrame() return setmetatable({},{__index=widget}) end
function GetTime() return 1 end
function GetServerTime() return 1 end
function GetLocale() return "enUS" end
function UnitName() return "Player" end
function GetRealmName() return "Realm" end
SlashCmdList={}
local count=0
for _,suffix in ipairs({"","_WalkingEngine","_WalkingEK","_WalkingKalimdor","_WalkingZephras"}) do
    local name="ToonKit"..suffix
    local filename=name.."/"..name..".toc"
    local n=0
    for line in io.lines(filename) do
        local path=line:match("^%s*([^#]+%.lua)%s*$")
        if path then
            local chunk=assert(loadfile(name.."/"..path:gsub("\\","/")))
            n=n+1
            if suffix=="" then chunk(name,ns) end
        end
    end
    assert(n>0,name)
    count=count+n
end
print(count.." Lua chunks, five manifests")
assert(ns.Brand.version=="1.84" and ns.Gathering)
function UnitGUID() return "fixture" end
AdventureCompanionDB={schema=1,characters={fixture={foreverIntegration=1,waypoint={map=1436,x=.2,y=.3},routes={westfall=7},builds={sample={level=33}},playstyle="melee"}},
    settings={scale=1.15,mapWalkExits=false,flightMapPins=false,foreverIntegration=1,bagColumns=13},
    previousMapLayers={},zoneArrowsRestored=true,flightLayerRestored=true}
ToonKitDB={settings={bagColumns=8,bagSort="name"}}
for pass=1,2 do
    ns.LoadStore();ns.LoadCharacterStore()
    assert(ns.db.settings.bagColumns==13 and ns.db.settings.bagSort=="name" and not ns.db.settings.mapWalkExits and not ns.db.settings.flightMapPins)
    assert(ns.char.waypoint.map==1436 and ns.char.routes.westfall==7 and ns.char.builds.sample.level==33)
end
for _,size in ipairs({{1920,1080},{1280,720}}) do
    for _,scale in ipairs({.8,1,1.15}) do
        UIParent={GetWidth=function()return size[1]/scale end,GetHeight=function()return size[2]/scale end}
        local frame={preferenceKey="main",GetWidth=function()return 1240 end,GetHeight=function()return 800 end,SetScale=function(self,s)self.scale=s end}
        ns.UI.Fit(frame)
        assert(frame.scale*scale*1240<=size[1]-23.99*scale and frame.scale*scale*800<=size[2]-23.99*scale)
    end
end
return ns
