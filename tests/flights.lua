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
for _,file in ipairs({"Data/TravelAtlas","Core/Forever","Systems/FlightTimes"}) do assert(loadfile("ToonKit/"..file..".lua"))("ToonKit",ns) end
function UnitPosition()
 local row=assert(ns.Data.flightLandings[landing]);return row[2],row[3],0,row[1]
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
for _,side in ipairs({"Horde","Alliance"}) do
    for path,seconds in pairs(ns.Data.flightRoutes[side]) do
        assert(ns.Forever.Flight(side,path)==seconds and T.RouteClock(side,path))
        assert((T.RouteConfidence(side,path)=="measured")== (tonumber(ns.Data.routeBuilds[side..":"..path])==71427))
    end
    for a,rows in pairs(ns.Data.foreverTimes[side]) do
        for b in pairs(rows) do assert(T.ReportedFlight(side,a,b)) end
    end
end
