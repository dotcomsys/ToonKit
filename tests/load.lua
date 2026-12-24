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
assert(ns.Brand.version=="2.00" and ns.Gathering)
function UnitGUID() return "fixture" end
AdventureCompanionDB={schema=1,characters={fixture={foreverIntegration=1,waypoint={map=1436,x=.2,y=.3},routes={westfall=7},builds={sample={level=33}},playstyle="melee"}},
    settings={scale=1.15,mapWalkExits=false,flightMapPins=false,foreverIntegration=1,bagColumns=13},
    previousMapLayers={},zoneArrowsRestored=true,flightLayerRestored=true}
ToonKitDB={settings={bagColumns=8,bagSort="name"}}
for pass=1,2 do
    ns.LoadStore();ns.LoadCharacterStore()
    assert(ns.db.settings.bagColumns==13 and ns.db.settings.bagSort=="name" and not ns.db.settings.mapWalkExits and not ns.db.settings.flightMapPins)
    assert(not ns.db.settings.healingFrames and not ns.db.settings.rotationGuide and ns.db.settings.totemGuide==true and not ns.db.settings.questSparkles)
    assert(ns.db.settings.rotationUnits and ns.db.settings.totemClick)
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
-- Simulate the longest label with an icon and a mix of tab widths. The
-- journal never lets Professions expand independently from its row.
local function tab(n)
    local text={SetWordWrap=function(self,v) self.wrap=v end,SetWidth=function(self,v) self.width=v end,
        GetStringWidth=function()return n end,GetStringHeight=function()return 14 end}
    return {text=text,ClearAllPoints=function()end,SetPoint=function(self,anchor,x,y)self.x,self.y=x,y end,
        SetSize=function(self,w,h)self.width,self.height=w,h end,SetHeight=function(self,h)self.height=h end}
end
local header={nav={},bags=tab(69),help=tab(34)}
for i,n in ipairs({51,63,37,43,72,46,86,51}) do header.nav[i]=tab(n) end
for _,width in ipairs({1240,1040,1240}) do
    local h=ns.Main.LayoutJournalTabs(header,width)
    assert(h==(width==1240 and 34 or 72))
    local last={}
    for _,b in ipairs(header.nav) do
        assert(not b.text.wrap and b.text.width>=b.text:GetStringWidth())
        assert(b.height==34 and b.height==header.help.height and b.height==header.bags.height)
        assert(b.x>=(last[b.y] or 14) and b.x+b.width<=width-225)
        last[b.y]=b.x+b.width+6
    end
end
return ns
