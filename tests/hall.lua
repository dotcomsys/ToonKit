-- Execute against the shipped survey and actual route services.
local callbacks,signals={},{}
local ready,on,done,blocked,kills=false,false,false,false,{}
local floor,instance,build=1030651,3065,71427
local ns={Data={},State={level=15},DungeonView={},char={},db={settings={modules={dungeons=true},guideArrow=true}},
    On=function(key,f) callbacks[key]=f end, Listen=function(key,f) signals[key]=f end,
    Changed=function() return true end, After=function() end, Safe=function(v) return v end,
    API={Client=function() return {supported=true,build=build} end,Position=function() end,
        Call=function(_,name)
            if name=="IsOnQuest" then return on elseif name=="IsQuestFlaggedCompleted" then return done end
        end},
    Journey={OnQuest=function() return on end,ReadyToTurnIn=function() return ready end,
        MissingPrerequisites=function() return {} end},
    Forever={Point=function(f,x,y) return f and x and y end,Quest=function() end,
        PickupRestriction=function() return blocked end},
    Journal={VisitKills=function() return kills end,Mechanics=function() end,QuestAccess=function(q) return q.id==96395 end},
    Navigation={UpdateTicker=function() end}}
local player={40,0,0}
function UnitPosition() return player[1],player[2],player[3],instance end
function IsInInstance() return true,"party" end
function GetPlayerFacing() return 0 end
local function loadfileInto(name) assert(loadfile("ToonKit/"..name..".lua"))("ToonKit",ns) end
for _,name in ipairs({"Data/LiveForever","Data/DungeonMinimaps","Data/DungeonSurveys","Data/Editorial","Data/DungeonDirections",
        "Systems/DungeonCrossings","Systems/DungeonModel"}) do loadfileInto(name) end
local paths=ns.Data.dungeonFloorRoutes[floor]
local R,C=ns.DungeonModel,ns.DungeonCrossings
local d={instanceID=instance,slug="hall"}
local function xy(x,y,z)
    local a,b,c,g,h,i=unpack(ns.Data.pictureProjection[floor])
    return a*x+b*y+c,g*x+h*y+i,R.LocalZ(floor,z)
end
local function nextAt(leg,x,y,z)
    local u,v,w=xy(x,y,z)
    return R.Next(floor,u,v,w,paths[leg],nil,d)
end
-- Use only the surveyed surface here. The route itself cannot certify
-- a drawable floor on the narrow part of the north bridge.
for n=207,234 do
    local u,v=xy(n,0,0)
    local z=R.Height({},{x=u,y=v},ns.Data.floorRelief[floor])
    assert(z and math.abs(z)<.05,"Unsupported bridge panel at "..n)
end
local pin=ns.Data.dungeonBossPins[floor][1]
ready,on=true,true
print("Faldrim return",R.State(96395),"at leg end",nextAt(1,40,0,0),"at pin",R.Next(floor,pin.x,pin.y,0,paths[1],nil,d))
assert(nextAt(1,40,0,0))
assert(R.Rejoin,"Missing Faldrim rejoin")
local leg=paths[1]
local reverse=R.Directed(leg)
assert(reverse.returning and reverse.instance==3065 and reverse.floor==floor and reverse.route==15)
assert(R.FollowNext(paths,d)==1 and R.Following())
assert(not R.Target(floor,pin.x,pin.y,0))
assert(R.Status():find("west aisle"))
local aisle=R.Rejoin(leg)
local rx,ry=R.Target(floor,aisle.x,aisle.y,0)
local tx,ty=xy(82,15,0)
assert(aisle and math.abs(rx-tx)+math.abs(ry-ty)<.000002,"upper aisle must continue north")
assert(select(2,R.Status()):find("second doors"),R.Status())
local u,v=nextAt(1,40,15,0)
assert(u==aisle.x and v==aisle.y,"follow aisle north on return")
assert(not R.Target(floor,aisle.x,aisle.y,5))
assert(nextAt(1,26,15,0))
assert(not nextAt(1,40,0,6))
local function bearing(x,y,z)
    player={x,y,z}
    return R.Bearing()
end
assert(bearing(40,0,0))
assert(bearing(40,15,0) and bearing(58,15,0))
assert(bearing(82,50,-5.7) and not bearing(82,56,-9.6) and R.Status():find("Second doors"))
assert(not bearing(82,56.5,-10.1) and bearing(82,66,-10.6))
assert(not bearing(58,6.5,1.57))
assert(not bearing(58,6.5,4.8))
assert(not bearing(26,54,-8.3))
assert(R.Status():find("attendant"),R.Status())
assert(not bearing(26,59,-10.6))
assert(not R.Target(291,0,0,0))
ns.char.customWaypoint={map=1426}
assert(not R.Following() and not R.Target(floor,aisle.x,aisle.y,0))
ns.char.customWaypoint=nil
R.Stop()
assert(not R.Following() and not R.Status())
local q=96395
R.Defer(q);assert(R.State(q)=="deferred")
R.Defer(q);assert(R.State(q)=="return")
ready=false;assert(R.State(q)=="active")
on=nil;assert(R.State(q)=="unknown")
on=false;blocked=true;assert(R.State(q)=="blocked")
blocked=false;assert(R.State(q)=="pickup")
ns.State.level=9;assert(R.State(q)=="blocked");ns.State.level=15
R.Defer(q);assert(R.State(q)=="skipped")
on=true;assert(R.State(q)=="active")
ready=true;assert(R.State(q)=="return")
done=true;assert(R.State(q)=="done")
on,ready,done=false,false,false
for i,id in ipairs({3493,3495,3494,3496}) do
    assert(paths[i].encounter==id and paths[i].leg==i and paths[i].floor==floor and paths[i].route==15)
end
for i=1,#leg-3,2 do
    local ax,bx,c,ay,by,f=unpack(ns.Data.pictureProjection[floor])
    local north=((leg[i]-c)*by-(leg[i+1]-f)*bx)/(ax*by-ay*bx)
    local west=((leg[i+1]-f)*ax-(leg[i]-c)*ay)/(ax*by-ay*bx)
    assert(not (math.abs(north-26)<2 and west>=35 and west<70),"first doors still in route")
    if math.abs(north-10)<1 then assert(west>6,"closed entry") end
end
local a,b
for i,tag in pairs(paths[3].doors) do if tag=="A" then a=i elseif tag=="B" then b=i end end
assert(a and b and a<b)
assert(not R.CanFollow(paths[4],d))
assert(R.Steps(paths,d)[4]:find("Plunder"))
assert(R.FollowNext(paths,d)==1)
assert(not bearing(-12,30,-6.8) and R.Status():find("West entrance"))
assert(bearing(-12,35,-10.7))
assert(not bearing(26,59,-10.6) and R.Status():find("Second doors"))
assert(not bearing(26,54,-8.3))
assert(bearing(82,59,-10.6) and not bearing(82,57,-10.7) and R.Status():find("Second doors"))
assert(not bearing(82,56.5,-10.1) and bearing(82,50,-5.7))
local doors,splits={},0
local edges=ns.Data.architecture[floor].edges
for i=7,#edges,7 do doors[edges[i]]=true end
assert(doors[5] and doors[8] and leg.gallery==reverse.gallery and #leg.gallery>15)
for _,point in ipairs(leg.gallery) do if point.gap then splits=splits+1 end end
assert(splits==1,"stair seam must remain open")
assert(leg.gates==reverse.gates and R.Instruction(leg,d):find("second doors"))
local x,y,z=xy(81.74996,58.78694,-10.64762)
assert(math.abs(leg.gates.lower.x-x)+math.abs(leg.gates.lower.y-y)+math.abs(leg.gates.lower.z-z)<.001)
assert(bearing(58,15,0),"rejoin the surveyed west aisle")
local gx,gy=nextAt(1,26,73,-10.6)
local dx,dy=xy(82,73,-10.6)
assert(math.abs(gx-dx)+math.abs(gy-dy)<.000002,"walk past the first doors to the second")
assert(bearing(26,73,-10.6) and select(2,R.Status()):find("second opening"))
kills[3493]=true;on,ready=true,true;signals.STATE_CHANGED("quests")
assert(ns.DungeonView.followPath==leg)
done=true;signals.STATE_CHANGED("quests")
assert(ns.DungeonView.followPath==paths[2])
assert(bearing(-12,73,-10.7),"return from quest room")
assert(R.GuidingPath(floor,xy(26,59,-10.6))==leg)
assert(R.GuidingPath(floor,xy(82,59,-10.6))==leg)
assert(R.GuidingPath(floor,xy(26,-59,-10.6))==paths[2])
assert(not bearing(26,-54,-8.3) and R.Status():find("Southeast"))
assert(bearing(26,-59,-10.6))
kills[3495]=true;signals.STATE_CHANGED("encounters")
assert(ns.DungeonView.followPath==paths[3])
kills[3494]=true;signals.STATE_CHANGED("encounters")
assert(ns.DungeonView.followPath==paths[4] and R.CanFollow(paths[4],d))
kills={};assert(not R.CanFollow(paths[4],d))
assert(not nextAt(4,149,5,0))
R.Stop()
-- Simulate a continuous visit to one missing stair. Test isolation of
-- direction, floor, height, instance and build, plus a malformed restore.
function UnitIsDeadOrGhost() return false end
function UnitOnTaxi() return false end
function IsMounted() return false end
local now=0
function GetTime() return now end
local function observe(x,y,z)
    player={x,y,z}
    now=now+.25
    C.Observe()
end
local stair,back=leg.doorGap,reverse.doorGap
assert(stair and back and not C.Trace(leg,stair))
assert(stair==135 and leg.breaks[stair] and not leg.breaks[stair-2] and not leg.breaks[stair+2])
assert(leg.crossingKeys[stair]=="71427:3065:15:1:1:3493:1030651::0:1:0.429483:0.718922:0.4935568549848:0.666247377329:-11.525:0")
assert(reverse.crossingKeys[back]=="71427:3065:15:1:1:3493:1030651::0:1:0.4935568549848:0.666247377329:0.429483:0.718922:0:-11.525:return")
assert(R.Follow(leg,floor,nil,d))
-- Synthetic positions test the recorder only. They are never shipped as a route.
local function simulate(n,reverseWalk,passNear)
    local samples={{26,73,-10.6},{n,73,-10.6},{n,59,-10.6},{n,40,.06},{n,15,0},{58,15,0}}
    if passNear then
        table.insert(samples,2,{26,62,-10.6})
        table.insert(samples,3,{30,62,-10.6})
    end
    for k=1,#samples-1 do
        local a,b=samples[k],samples[k+1]
        if reverseWalk then a,b=samples[#samples+1-k],samples[#samples-k] end
        local count=math.max(1,math.ceil(math.max(math.abs(b[1]-a[1]),math.abs(b[2]-a[2]))/1.5))
        for i=0,count do
            observe(a[1]+(b[1]-a[1])*i/count,a[2]+(b[2]-a[2])*i/count,a[3]+(b[3]-a[3])*i/count)
        end
    end
end
simulate(26,false)
assert(not C.Trace(leg,stair) and C.Status():find("discarded"),C.Status())
simulate(82,false,true)
assert(C.Trace(leg,stair),C.Status())
assert(bearing(82,56.5,-10.1),"recorded ascent must bridge only the observed direction")
assert(bearing(82,50,-5.55),"personal ascent")
assert(not C.Trace(reverse,back))
assert(not C.Trace(paths[2],stair))
assert(not leg.personal or leg.personal~=leg)
done=false;ready,on=true,true
simulate(82,true,true)
assert(C.Trace(reverse,back),C.Status())
assert(bearing(82,56.5,-10.1),"recorded return must cross the seam in reverse")
assert(bearing(82,50,-5.55),"personal return")
local recorded=ns.char.floorWalks[reverse.crossingKeys[back]]
assert(recorded.floor==floor and recorded.direction=="return" and recorded.build==71427 and recorded.encounter==3493)
assert(not C.Points({build=71427,instance=3065,points={1,2,3}}))
recorded.floor=291;assert(not C.Trace(reverse,back))
recorded.floor=floor;recorded.direction="forward";assert(not C.Trace(reverse,back))
instance=3066;assert(not nextAt(1,40,0,0))
instance=3065;build=71139;assert(not C.Trace(leg,stair) and not R.Following())
build=71427
-- Exercise the actual pulse and tracker source with frame primitives only.
ns.UI={DisplayText=function(s) return s end}
ns.Main={}
ns.WalkingNavigation={Reset=function() end}
ns.Gathering={Target=function() return {passage="Herbs"} end}
C_Timer={NewTicker=function() return {Cancel=function() end} end}
loadfileInto("Systems/Navigation")
loadfileInto("UI/Journey")
local function noop() end
local function widget()
    return {SetText=function(self,s) self.text=s end,SetShown=function(self,b) self.visible=b end,
        Show=function(self) self.visible=true end,Hide=function(self) self.visible=false end,
        SetHeight=noop,SetPoint=noop,ClearAllPoints=noop,SetVertexColor=noop,GetStringHeight=function() return 12 end}
end
local frame=widget()
frame.arrow,frame.elevation,frame.arrowCaption,frame.navigation=widget(),widget(),widget(),widget()
ns.Navigation.frame=frame
ready,on=false,false
assert(R.Follow(leg,floor,nil,d))
player={-12,30,-6.8}
ns.Navigation.Pulse()
assert(frame.visible and not frame.arrow.visible and frame.arrowCaption.text:find("West entrance"))
local title,hint=ns.Main.GuideDetour()
assert(title==frame.arrowCaption.text and hint==frame.navigation.text and hint:find("attendant"))
player={-12,35,-10.7}
ns.Navigation.Pulse()
assert(frame.arrow.visible and frame.targetRotation and ns.Main.GuideDetour()==frame.arrowCaption.text)
ns.char.customWaypoint={map=1426,x=.5,y=.5}
assert(ns.Main.GuideDetour():find("Custom waypoint") and not R.Following())
ns.char.customWaypoint=nil
R.Stop()
assert(ns.Main.GuideDetour()=="Herbs")
print("Hall events, quest, rejoin, gates, gap handoff and directional capture verified in mocks")
