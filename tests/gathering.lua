-- Exercise the profession planner and the walking adapter together.
local map,x,y,clock,combat=11,.1,.1,5,false
local function noop() end
local ns={Data={},API={},Main={tab="Professions",QueueJournalRefresh=noop},Navigation={},World={},
    GearRequirements={},Travel={},Forever={},State={level=45,faction="Alliance",raceToken="Human"},
    char={step=33},Safe=function(v) return v end,After=noop,On=noop,Message=noop}
local maps={Home=11,River=12,Mountain=13,["Stranglethorn Vale"]=14}
function ns.World.MapForZone(zone) return maps[zone] end
function ns.Forever.Point(m,a,b) return m and a>=0 and a<=1 and b>=0 and b<=1 end
function ns.GearRequirements.Faction() return ns.State.faction end
function ns.API.Position() return map,x,y end
function GetTime() return clock end
function InCombatLockdown() return combat end
function UnitPosition() return 100,100,5,0 end
function CreateVector2D(a,b) return {GetXY=function() return a,b end} end
function ns.API.Call(_,method,id,pos)
    if method=="GetMapWorldSize" then return 1000,1000 end
    if method=="GetPlayerMapPosition" then return CreateVector2D(x,y) end
    if method=="GetWorldPosFromMapPos" then
        local a,b=pos:GetXY()
        return 0,CreateVector2D(a*1000,b*1000)
    end
end
function wipe(t) for k in pairs(t) do t[k]=nil end end
local engine={Available=function(id) return id==0 end}
local payload={Path=engine,data={[0]={}},provenGround=function() return 5 end}
local jobs={}
function engine.FindMany(id,from,targets,callback,options,reverse)
    assert(id==0 and from.z==5 and options.profile==ns.State.faction and options.walkLevel==45 and not reverse)
    local job={targets=targets,done=callback}
    jobs[#jobs+1]=job
    return job
end
function engine.Cancel(job) job.cancelled=true end
EventRegistry={}
function EventRegistry:RegisterCallback(_,f,owner) self.ready=f;self.owner=owner end
function EventRegistry:TriggerEvent(_,name) self.ready(self.owner,name,payload) end
function EventRegistry:UnregisterCallback() self.ready=nil end
C_AddOns={LoadAddOn=noop}
local function load(name) assert(loadfile("ToonKit/"..name..".lua"))("ToonKit",ns) end
load("Systems/WalkingNavigation")
load("Systems/Gathering")
load("Data/ProfessionGathering")
local G,W=ns.Gathering,ns.WalkingNavigation
-- The original 184 Skinning case must prefer any suitable local area,
-- even with the old string recommendation present at a legacy call site.
local step
for _,band in ipairs(ns.Data.professionGathering[393]) do
    for _,s in ipairs(band.steps) do if s.target==200 then step=s end end
end
assert(step)
local localName
for _,a in ipairs(step.areas) do
    if a.zone~="Stranglethorn Vale" and G.Allowed(a) and a.level<=45 then
        localName=a.zone;maps[localName]=11;break
    end
end
assert(localName and G.Areas(step,393,"Stranglethorn Vale",11,nil,nil,184)[1].name==localName)
local function site(zone,name,coords,resource)
    return {zone=zone,name=name,level=35,nodes=resource,points=coords or "20,20 30,30"}
end
local a=site("Home","Cliff","10,11 11,10")
local b=site("Home","Trail","20,20 40,35 60,55")
local c=site("Home","Late",nil,"Small Thorium Vein")
local hostile=site("Home","Enemy")
hostile.only={"Horde"}
local remote=site("Mountain","Ridge",nil,"Iron Deposit")
local river=site("River","Shore",nil,"Tin Vein")
local sample={areas={a,b,c,hostile,remote,river}}
local function rank() return G.Areas(sample,186,nil,map,x,y,184) end
local zones=rank()
assert(zones[1].name=="Home" and #zones[1].areas==3 and zones[1].areas[1].data==a)
assert(not jobs[1],"do not load terrain on login")
clock=10
zones=rank()
assert(#jobs==1 and #jobs[1].targets==7)
jobs[1].done({false,false,600,480,500,11,10})
zones=rank()
local localRows=zones[1].areas
assert(#jobs==1 and localRows[1].data==b and localRows[1].walk.index==2)
assert(localRows[2].walk.blocked and localRows[3].skillLow and localRows[3].resources=="Small Thorium Vein (245)")
assert(zones[2].name=="Mountain")
ns.Travel.Transport=function(destination)
    if destination.map==12 then return {title="Fly to River",point={map=11,x=.12,y=.11}} end
end
zones=rank()
assert(zones[2].name=="River" and zones[2].travel.title=="Fly to River")
ns.Travel.WalkExits=function() return {{to=13,x=.101,y=.101}} end
assert(rank()[2].name=="Mountain")
local guide={name="Mining",id=186}
local route=G.Route(guide,b)
local p=route.points
engine.Sight=function(_,_,_,_,_,_,_,faction,walls)
    assert(faction=="Alliance" and not walls);return true
end
assert(W.GatherLine(p[1],p[2])==true)
engine.Sight=function() return false end
assert(W.GatherLine(p[1],p[2])==false)
combat=true
assert(not W.GatherLine(p[1],p[2]) and not G.Nearest(route) and not G.current)
combat=false
assert(G.Nearest(route) and G.Finding(b) and #jobs==2)
jobs[2].done({false,80,45})
assert(G.Target()==p[3] and not G.Finding(b))
G.SetRepeat(route,true)
assert(G.Route(guide,b).loop)
x,y=p[3].x,p[3].y
assert(G.Advance(map,W)==p[1] and ns.char.step==33)
G.Pause()
assert(not G.Target() and G.Resume() and G.Target()==p[1])
G.SetRepeat(route,false)
G.Focus(3)
assert(not G.Advance(map,W) and not G.current)
assert(G.Nearest(route));G.Stop()
assert(jobs[3].cancelled)
jobs[3].done({15,80,100})
assert(not G.current,"late response restarted a stopped route")
assert(G.Nearest(route));x=.12
jobs[4].done({15,80,100})
assert(not G.current,"result calculated from an old location")
assert(G.Nearest(route))
jobs[5].done({false,false,false})
assert(not G.current,"all points blocked")
assert(G.Nearest(route))
jobs[6].done({10,nil,120})
assert(not G.current,"incomplete query must not claim a nearest point")
assert(G.Nearest(route));ns.char.customWaypoint=p[1]
jobs[7].done({10,20,120})
assert(not G.current and ns.char.customWaypoint==p[1])
ns.char.customWaypoint=nil
map=14
assert(not G.Nearest(route) and not G.current)
local spot=G.Route({name="Fishing",id=356},a)
G.SetRepeat(spot,true)
assert(not spot.loop and not ns.char.gatherRepeat[356])
