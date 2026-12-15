local events,hooks,queue={},{},{}
local now,flying,landing=0,false,66
function GetTime() return now end
function GetServerTime() return 1700000000+now end
function GetBuildInfo() return "1.60.1","71427" end
function UnitOnTaxi() return flying end
function TakeTaxiNode() end
function TaxiRequestEarlyLanding() end
function hooksecurefunc(name,f) hooks[name]=f end
function GetNumRoutes(slot) return slot-1 end
function TaxiGetNodeSlot(slot,i,from) return from and i or i+1 end
local function noop() end
local frame={SetPoint=noop,Hide=noop,Show=noop,SetText=function(self,s) self.text=s end}
UIParent={CreateFontString=function() return frame end}
local ns={Travel={},State={faction="Alliance"},char={},db={},Data={},API={Client=function() return {supported=true,build=71427} end},
 Safe=function(v,d) if v~=nil then return v else return d end end, UI={DisplayText=function(x)return x end},Emit=noop,Message=noop,
 On=function(k,f) events[k]=events[k] or {};table.insert(events[k],f) end,After=function(k,f) queue[k]=f end}
for _,file in ipairs({"Data/TravelAtlas","Data/FlightRevisions","Core/Forever","Systems/FlightTimes"}) do assert(loadfile("ToonKit/"..file..".lua"))("ToonKit",ns) end
function UnitPosition()
 local row=assert(ns.Data.flightLandings[landing]);return row[2],row[3],0,row[1]
end
local function samplePosition() return .48,.35 end
local report=true
ns.API.Position=function()return 1415,samplePosition() end
ns.WalkingNavigation={Scale=function()return 26000,17000 end}
ns.API.Call=function(_,name,map)
    if name=="GetTaxiNodesForMap" and map==1415 and report then
        return {{nodeID=landing,position={GetXY=samplePosition}}}
    end
end
local function event(s) for _,fn in ipairs(events[s]) do fn() end end
local T=ns.Travel
local function open(path)
 event("TAXIMAP_OPENED")
 local nodes={}
 for i,id in ipairs(path) do nodes[i]={nodeID=id,name=tostring(id),slotIndex=i,state=i==1 and 1 or 2} end
 T.FlightSlots(path[1],nodes,{Current=1,Reachable=2})
end
event("PLAYER_LOGIN")
open({14,66})
local tip={AddLine=function(self,line) self.line=line end}
T.FlightHover(tip,66)
assert(tip.line:find("1:21") and tip.line:lower():find("estimate"),tip.line)
assert(T.RouteConfidence("Alliance","7>6")=="measured")
assert(T.RouteConfidence("Alliance","12>2")=="earlier build")
assert(T.FlightTime(111111,222222):find("unknown"))
local function tick(dt,on)
 now=now+dt;flying=on;local f=assert(queue.flightTimer);queue.flightTimer=nil;f()
end
local function start(slot)
 hooks.TakeTaxiNode(slot);tick(.1,true)
end
start(2);assert(not frame.text:find("left"))
hooks.TaxiRequestEarlyLanding();tick(6,false);assert(not ns.db.flightLog)
start(2);event("LOADING_SCREEN_ENABLED");tick(6,false);assert(not ns.db.flightLog)
start(2);ns.State.faction="Horde";tick(6,true);assert(not queue.flightTimer and not ns.db.flightLog)
ns.State.faction="Alliance"
open({7,14,66});start(3);tick(11,true);assert(not queue.flightTimer)
open({7,14,66});start(3);landing=14;tick(7,false);tick(6,false);assert(not ns.db.flightLog)
open({7,14,66});start(3);landing=66;tick(7,true);tick(8,false);tick(.3,false)
assert(#ns.db.flightLog==1 and ns.db.flightLog[1].key=="71427:Alliance:7>14>66")
assert(T.FlightTime(7,66):find("0:15"))
open({7,66});assert(not T.FlightTime(7,66):find("0:15"))
open({7,6});start(2);assert(frame.text:find("left"))
event("PLAYER_LEAVING_WORLD")

ns.State.faction="Horde"
open({23,40})
tip={AddLine=tip.AddLine}
T.FlightHover(tip,40);assert(tip.line:find("6:57") and tip.line:find("estimate"),tip.line)
start(2);assert(not frame.text:find("left"))
landing=40;tick(9,true);tick(4,false);tick(.5,false)
assert(ns.db.flightLog[2].key=="71427:Horde:23>40")
open({23,40});assert(T.FlightTime(23,40):find("0:13"))
start(2);assert(frame.text:find("left"));event("PLAYER_LEAVING_WORLD")
open({38,79});assert(T.FlightTime(38,79):find("stops unknown"))
open({76,17,3203})
tip={AddLine=tip.AddLine}
T.FlightHover(tip,3203)
assert(tip.line:find("6:58") and tip.line:find("Via") and tip.line:find("estimate"),tip.line)
start(3);assert(not frame.text:find("left"));event("PLAYER_LEAVING_WORLD")
assert(T.ReportedFlight("Horde",20,21)=="5:27")
open({77,22});assert(T.FlightTime(77,22):find("2:27") and T.FlightTime(77,22):find("stops unknown"))
assert(T.RouteConfidence("Horde","77>22")=="untimed")
local saved=#ns.db.flightLog
-- A new taxi state after dismount must never join two rides together.
open({23,40});start(2);tick(6,false);tick(.4,true)
assert(not queue.flightTimer and #ns.db.flightLog==saved,"resumed taxi was allowed to continue")
open({23,40,22});hooks.TakeTaxiNode(2);hooks.TakeTaxiNode(3);tick(.2,true)
assert(not queue.flightTimer and #ns.db.flightLog==saved,"ambiguous destination")
-- Missing start slots, loops, partial itineraries and damaged saved
-- sequences are endpoint-only. The complete stop list is never inferred.
local hops=TaxiGetNodeSlot
TaxiGetNodeSlot=function(slot,i,from) if not from then return i+1 end end
open({23,40});assert(not T.OfferedPath(23,40))
TaxiGetNodeSlot=hops
local prior=ns.char.offeredFlights["71427:Horde"][23]
prior[40]={23,22,23,40};assert(not T.OfferedPath(23,40))
prior[40]={23,{},40};assert(not T.OfferedPath(23,40))
ns.State.faction="Alliance"
for _,seq in ipairs({"4>2>6","6>2>4","6>2","4>12","2>6"}) do
    assert(T.RouteConfidence("Alliance",seq)=="measured")
end
open({4,2,6})
tip={AddLine=tip.AddLine}
T.FlightHover(tip,6)
assert(tip.line:find("5:26") and tip.line:find("measured") and tip.line:find("Via"),tip.line)
start(3);assert(frame.text:find("left"));event("PLAYER_LEAVING_WORLD")
-- A staged package uses MIT OpenMap build 70245. Its coordinates and
-- historic saved pins are ineligible on 71427, even when they coincide.
local original=ns.Data.flightLandings.build
ns.Data.flightLandings.build=70245
assert(not ns.Forever.Landing(6,"Alliance"))
landing=6
ns.char.travelNodes={[6]={name="Ironforge",points={[1415]={x=.48,y=.35,native=true}}}}
report=false
open({4,2,6});start(3);tick(7,false);tick(5.5,false)
assert(#ns.db.flightLog==saved,"stale landing was accepted")
report=true
open({4,2,6});start(3);tick(7,true);tick(8,false);tick(.3,false)
assert(#ns.db.flightLog==saved+1 and ns.db.flightLog[saved+1].evidence=="map")
ns.Data.flightLandings.build=original
for _,flag in ipairs({"resumed","simulated","estimated","synthetic","interrupted","test"}) do
    local r={seconds=15,last=15,low=15,high=15,count=1,[flag]=true}
    assert(not ns.Forever.Ride("71427:Alliance:4>2>6",r),flag)
end
for _,side in ipairs({"Horde","Alliance"}) do
    for path,seconds in pairs(ns.Data.flightRoutes[side]) do
        assert(ns.Forever.Flight(side,path)==seconds and T.RouteClock(side,path))
        assert((T.RouteConfidence(side,path)=="measured")== (tonumber(ns.Data.routeBuilds[side..":"..path])==71427))
    end
    for a,rows in pairs(ns.Data.foreverTimes[side]) do
        for b in pairs(rows) do assert(T.ReportedFlight(side,a,b)) end
    end
end
