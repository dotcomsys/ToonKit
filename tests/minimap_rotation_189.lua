-- Drive the installed minimap hooks, motion frame and observation timer.
-- A non-square map catches accidental rotations of normalized coordinates.
local ns=dofile("tests/load.lua")
local P=ns.DiscoveryPins
local map,x,y,radius,now=90001,.5,.5,100,1
local facing,rotating,ignored=0,true,false
local measurements,observations,scans,farReads=0,0,0,0
local secret,missingSize={},false
function issecretvalue(v) return v==secret end
function GetPlayerFacing() return facing end
function GetTime() return now end
C_Map={
    GetBestMapForUnit=function() return map end,
    GetPlayerMapPosition=function() return {GetXY=function() return x,y end} end,
    GetMapWorldSize=function()
        measurements=measurements+1
        if missingSize then return 0,0 end
        return 1000,500
    end,
}
C_Minimap={
    GetViewRadius=function() return radius end,
    IsRotateMinimapIgnored=function() return ignored end,
}
C_CVar={GetCVarBool=function(key) if key=="rotateMinimap" then return rotating end end}
local function event(name)
    for _,cb in ipairs(ns.events.CVAR_UPDATE) do cb(name) end
end

local frame={}
frame.__index=frame
function CreateFrame() return setmetatable({shown=true,scripts={},anchors=0},frame) end
function frame:CreateTexture()
    local tex=CreateFrame()
    if self==Minimap then self.trail[#self.trail+1]=tex end
    return tex
end
function frame:SetPoint(_,_,_,px,py) self.x,self.y,self.anchors=px,py,self.anchors+1 end
function frame:SetRotation(value) self.angle=value end
function frame:SetSize(w,h) self.w,self.h=w,h end
function frame:GetWidth() return self.w end
function frame:GetHeight() return self.h end
function frame:GetFrameLevel() return 1 end
function frame:SetScript(name,cb) self.scripts[name]=cb end
frame.HookScript=frame.SetScript
function frame:SetShown(value)
    if self.shown==value then return end
    self.shown=value
    local cb=self.scripts[value and "OnShow" or "OnHide"]
    if cb then cb(self) end
end
function frame:Show() self:SetShown(true) end
function frame:Hide() self:SetShown(false) end
function frame:IsShown() return self.shown end
for method in ("SetFrameLevel RegisterForClicks SetTexture SetAllPoints SetVertexColor SetTexCoord "..
    "ClearAllPoints SetSnapToPixelGrid SetTexelSnappingBias"):gmatch("%S+") do
    frame[method]=function() end
end
Minimap=CreateFrame()
Minimap.trail={}
Minimap:SetSize(200,224)
local queue={}
C_Timer={
    After=function(_,fn) queue[#queue+1]=fn end,
    NewTicker=function(_,fn) return {tick=fn,Cancel=function(self) self.cancelled=true end} end,
}
local function drain()
    local work=queue
    queue={}
    for _,fn in ipairs(work) do fn() end
    local key,err=next(ns.errors)
    assert(not key,err)
end
local function motion(delta)
    assert(P.motion:IsShown())
    P.motion.scripts.OnUpdate(P.motion,delta or .02)
    assert(not ns.errors.minimapMotion,ns.errors.minimapMotion)
end
local function tick()
    assert(P.ticker and not P.ticker.cancelled)
    P.ticker.tick()
    assert(not ns.errors.discoveryPinsPulse,ns.errors.discoveryPinsPulse)
end
local function near(a,b) return math.abs(a-b)<.0001 end
local function at(pin,px,py)
    assert(pin:IsShown() and near(pin.x,px) and near(pin.y,py),
        ("expected %.2f,%.2f got %s,%s (shown %s)"):format(px,py,tostring(pin.x),tostring(pin.y),tostring(pin:IsShown())))
end
local function hidden()
    for _,pin in ipairs(P.buttons) do assert(not pin:IsShown()) end
    for _,dot in ipairs(Minimap.trail) do assert(not dot:IsShown()) end
end
local north={map=map,x=.5,y=.4,label="North exit",angle=math.pi/2}
local east={map=map,x=.56,y=.5,label="East road"}
local far=setmetatable({map=map,y=.5,label="Far road"},{__index=function(_,key)
    if key=="x" then farReads=farReads+1;return .65 end
end})
local exits={north,east,far}
ns.Travel.MapExits=function() scans=scans+1;return exits end
ns.Travel.ObserveCrossing=function() observations=observations+1 end
ns.World.MapPassages=function() return {} end
ns.Gathering.Points=function() return {} end
ns.Navigation.moving=true
ns.char.customWaypoint={map=map,x=.7,y=.5}
ns.WalkingNavigation.route={index=2,path={{map=map,x=.5,y=.5},ns.char.customWaypoint}}
ns.db.settings={modules={},mapBoatPins=false,mapGuidePins=true,mapWalkExits=true,mapPassagePins=true,
    mapAccessPins=false,miniPinSize=18}
P.Create();drain()
local arrow,road,distant=unpack(P.buttons)
local trail=Minimap.trail
assert(observations==1 and scans==1 and measurements==1 and #trail==3)
local initialReads=farReads
local function check(nx,ny,ex,ey)
    at(arrow,nx,ny);at(road,ex,ey)
    assert(not distant:IsShown())
    -- The crossing arrow starts north and the walking trail starts east.
    assert(near(-math.sin(arrow.icon.angle),nx/50) and near(math.cos(arrow.icon.angle),ny/50))
    local dot=trail[2]
    local distance=math.sqrt(dot.x^2+dot.y^2)
    assert(distance>0 and near(math.cos(dot.angle),ex/60) and near(math.sin(dot.angle),ey/60))
    at(dot,distance*ex/60,distance*ey/60)
end
check(0,50,60,0)
facing=math.pi/2
motion(.002);check(0,50,60,0)
motion();check(50,0,0,-60)
facing=math.pi;motion();check(0,-50,-60,0)
facing=math.pi*1.5;motion();check(-50,0,0,60)
facing=0;motion();check(0,50,60,0)
local anchors=arrow.anchors
for i=1,60 do motion() end
assert(arrow.anchors==anchors and farReads==initialReads)
x,y=.51,.52;motion();at(arrow,-10,60);at(road,50,10)
facing=math.pi/2;motion();at(arrow,60,10);at(road,10,-50)
assert(farReads==initialReads)
facing=0
x,y=.57,.5;motion();at(distant,80,0)
assert(farReads>initialReads)
x=.5;motion();check(0,50,60,0)
radius=200;motion();at(arrow,0,25);at(distant,75,0)
radius=100;motion();check(0,50,60,0)
assert(scans==1 and observations==1 and measurements==1,"fast updates performed world observation or catalog work")
tick();assert(observations==2)
ns.Navigation.ticker={};tick();assert(observations==2)
ns.Navigation.ticker=nil
ns.Navigation.moving=false;tick();assert(observations==2)
ns.Navigation.moving=true

-- Native rotation overrides can appear or disappear without a CVar event.
facing=nil;ignored=true;tick()
assert(not P.motion:IsShown());check(0,50,60,0)
facing=math.pi/2
ignored=false;tick();assert(P.motion:IsShown());check(50,0,0,-60)
rotating=false;event("rotateMinimap")
assert(not P.motion:IsShown());check(0,50,60,0)
C_CVar.GetCVarBool=nil
C_CVar.GetCVar=function() return "1" end
event("ROTATE_MINIMAP");assert(P.motion:IsShown());check(50,0,0,-60)
C_CVar=nil
function GetCVar() return "0" end
event("rotateMinimap");assert(not P.motion:IsShown());check(0,50,60,0)
function GetCVar() return "1" end
event("rotateMinimap");assert(P.motion:IsShown());check(50,0,0,-60)
facing=secret;motion();hidden()
facing=nil;motion();hidden()
facing=0;motion();check(0,50,60,0)
ns.WalkingNavigation.route.pending=true;motion()
for _,dot in ipairs(trail) do assert(not dot:IsShown()) end
ns.WalkingNavigation.route.pending=false;motion();check(0,50,60,0)

-- An interrupted rebuild must discard the previous nearby indices, even when
-- the player remains on the same map and turns before the next slow tick.
facing=nil;exits={north};P.Rebuild();hidden()
facing=math.pi/2;motion();at(arrow,50,0);assert(not road:IsShown())
local old=P.ticker
Minimap:Hide();hidden()
assert(old.cancelled and not P.ticker and not P.motion:IsShown())
event("rotateMinimap");assert(not P.motion:IsShown())
Minimap:Show();drain();at(arrow,50,0)
assert(P.buttons[1]==arrow and P.ticker~=old)

-- Some map transitions have a zero world size before the API is ready.
map=90002;north.map=map;missingSize=true
P.Rebuild();hidden()
local count=measurements
missingSize=false
motion();assert(measurements==count)
now=now+2;tick();at(arrow,50,0)
assert(measurements==count+1)

-- Replacing an indoor fallback size must correct the projected bearing
-- immediately, even while the character holds still.
map=90003;north.map=map;missingSize=true
ns.Data.interiorFrames[map]={w=800,h=400}
P.Rebuild();at(arrow,40,0)
missingSize=false;now=now+2;tick();at(arrow,50,0)
P.Stop();hidden();assert(not P.ticker and not P.motion:IsShown())
event("rotateMinimap");hidden();assert(not P.ticker and not P.motion:IsShown())
ns.WalkingNavigation.route=nil;ns.db.settings.mapPassagePins=false;exits={}
P.Rebuild();event("rotateMinimap");hidden();assert(not P.ticker and not P.motion:IsShown())
print("Rotating minimap bearings, trail, movement, zoom, visibility, native overrides, pooling and observation cadence passed")
