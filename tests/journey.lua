local map,x,y=1436,.59,.49
local ns
ns={Data={},char={preferWalking=true,routeMode="auto",route="test"},Journey={},State={level=33,faction="Alliance"},
 On=function() end,Safe=function(v) return v end,Copy=function(t) local c={};for k,v in pairs(t) do c[k]=v end;return c end,
 API={Client=function()return {supported=true,build=71427}end,Position=function()return map,x,y end,
 Call=function(_,f) if f=="GetBestMapForUnit" then return map elseif f=="GetMapInfo" then return {mapType=3,name="zone"} end end},
 WalkingNavigation={Scale=function(id) local f=ns.Data.doorFrames[id];return f.w,f.h end}}
local function loadPart(file) assert(loadfile("ToonKit/"..file..".lua"))("ToonKit",ns) end
for _,file in ipairs({"Data/TravelAtlas","Core/Forever","Systems/Travel","Systems/TransportOptions"}) do loadPart(file) end
local T=ns.Travel
local dusk={map=1431,x=.5,y=.5}
local d,h=T.Connection(dusk)
assert(d.map==1436 and d.x==.679 and d.y==.628 and d.approach and not d.arrival and not d.connection,h)
assert(h:find("unverified"))
assert(T.Connection({map=1429,x=.5,y=.5}).x==.62)
assert(T.Connection({map=1434,x=.3,y=.3}).map==1434)
assert(T.Connection(dusk,{t="boat"})==dusk)
map=1431;assert(T.Connection({map=1436,x=.5,y=.5}).x==.079)
map=1426
for _,p in ipairs(T.MapExits(map)) do assert(p.to~=1437) end
map=1436
ns.char.zoneCrossings={[map]={{map=map,x=.67,y=.62,to=1431,build=71427,arrival={map=1431,x=.08,y=.62}}}}
T.connectionRevision=1
assert(T.Connection(dusk).observed)
local J=ns.Journey
local route={id="test",category="Leveling"}
local blocked={quest=1,t="accept",map=map,x=.5,y=.5}
local steps={{goals={blocked}}}
for i=2,5 do steps[i]={goals={{id="goal"..i,quest=i,t="turnin",map=map,x=.6+i*.01,y=.5}}} end
J.Action=function()return blocked,steps[1],1 end
J.OnQuest=function(id)return id>1 end
J.Blocked=function(g) if g.quest==1 or g.quest==5 then return "prerequisite" end end
J.ReadyToTurnIn=function()return true end
J.Status=function()end
J.Applies=function()return true end
J.OptionalDeferred=function()return false end
J.GoalDone=function()return false end
ns.Rules={ForeverContent=function()return true end}
ns.WalkingNavigation.DetourCosts=function()return {false,40,70},{20,220,10} end
loadPart("Systems/JourneyRecovery")
local goal,step,index,saved=J.Action(route,steps)
assert(index==4 and saved.index==1 and saved.goal==blocked)
ns.char.customWaypoint={map=map,x=.2,y=.1}
assert(J.Action(route,steps)==blocked)
ns.char.customWaypoint=nil;ns.char.routeMode="manual";assert(J.Action(route,steps)==blocked)
-- A remote automatic step has no verified crossing. Only already held,
-- eligible work with a genuinely local destination may be substituted.
ns.char.routeMode="auto"
blocked.map=1434
local observed=ns.char.zoneCrossings
ns.char.zoneCrossings=nil;T.connectionRevision=2
J.Blocked=function() end
ns.Navigation={Destination=function(g)
    if g.quest==4 then return {map=1434,x=.5,y=.2} end
    return g
end}
ns.WalkingNavigation.DetourCosts=function()return {false,40,false},{20,220,10} end
local original=ns.char.route
goal,step,index,saved=J.Action(route,steps)
assert(index==3 and saved.index==1 and saved.reason:find("No verified connection"))
assert(ns.char.route==original and steps[1].goals[1]==blocked)
ns.char.journeyGoal="speedrun"
assert(J.Action(route,steps)==blocked)
ns.char.journeyGoal="casual"
ns.char.questFocus=1
assert(J.Action(route,steps)==blocked)
ns.char.questFocus=nil
ns.char.routeReturn={id="preserve"}
assert(J.Action(route,steps)==blocked)
ns.char.routeReturn=nil
ns.char.zoneCrossings=observed;T.connectionRevision=3
local resumed=T.Connection(blocked)
assert(resumed.observed and #resumed.stages>1)
assert(J.Action(route,steps)==blocked,"the full observed and recorded connection resumes the original task")
blocked.map=1431
assert(J.Action(route,steps)==blocked,"verified crossing resumes the original task")
blocked.map=1434
ns.char.zoneCrossings=nil;T.connectionRevision=4
ns.char.preferWalking=false
local transport=T.Transport
T.Transport=function()return {point={map=map,x=.3,y=.5},kind="boat",text="Take the boat"} end
assert(J.Action(route,steps)==blocked,"do not interrupt an available transport")
T.Transport=transport
