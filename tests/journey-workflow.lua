local ns=dofile("tests/load.lua")
local J,T=ns.Journey,ns.Travel
ns.State.level,ns.State.faction,ns.State.class,ns.State.race=45,"Alliance","PALADIN","Human"
ns.State.classID=2;ns.State.quests={};ns.State.owned={}
ns.char.dungeonJourney={enabled=true}
ns.char.route="plan:razorfen-downs:6626:dungeon:razorfen-downs:6626:accept"
ns.char.routeMode="manual"
local map=1434
ns.API.Position=function() return map,.43,.54 end
C_Map={GetBestMapForUnit=function()return map end,GetMapInfo=function(id)return {name=({[1434]="Stranglethorn Vale",[1413]="The Barrens"})[id] or ("Map "..id)}end}
local r=J.Get(ns.char.route)

assert(r and r.planMinimum==37 and r.planMaximum==46 and r.planQuest==6626)
local previous="polestar:forever/alliance/40-50/01-stranglethorn-vale"
ns.char.routeReturn={id=previous,mode="auto"}
ns.char.itinerary={route="unrelated",family="uldaman"}
local original=ns.char.route
local v=J.View()
assert(v.route.id==original and v.goal.quest==6626 and v.resumeRoute.id==previous)
assert(v.destination.map==1413 and v.transport.kind=="boat" and v.point.map==1434)
assert(v.travelInstructions:find("Booty Bay") and v.travelInstructions:find("Ratchet"))
assert(not v.connectionMissing and #(v.upcoming or {})==0)
assert(T.Transport({map=1434},1413).target=="Booty Bay")
assert(not T.Transport({map=1411},1434))
ns.State.faction="Horde"
assert(T.Transport({map=1411},1434).kind=="zeppelin")
assert(not T.Transport({map=1445},1437))
ns.State.faction="Alliance"
-- Missing crossings never imply an actionable path. A local log quest can
-- be previewed without silently switching or marking anything complete.
ns.char.preferWalking=true
ns.State.quests={{id=12345,title="Local objective"}}
C_QuestLog={GetNextWaypoint=function(id) if id==12345 then return 1434,.3,.45 end end}
v=J.View()
assert(v.connectionMissing and v.status=="Destination only" and v.nearby[1].id==12345)
assert(v.travelInstructions:find("Direct bearing only",1,true))
local compact=J.View(true)
assert(compact.connectionMissing and compact.nearby[1].id==12345 and compact.nearby[1].point.x==.3)
assert(ns.char.route==original and ns.char.routeMode=="manual")
local P=ns.DungeonJourney
local choose=P.ChooseTrip
local picked
P.ChooseTrip=function(candidates)
    for _,candidate in ipairs(candidates) do
        if candidate.route.id==original then picked=true end
    end
end
P.Next()
assert(not picked)
ns.char.preferWalking=false
P.Next()
assert(not picked,"remote pickup interrupted local work")
ns.State.quests={}
P.Next()
assert(picked,"the sourced boat should keep remote picks available")
ns.char.preferWalking=true;picked=false
P.Next()
assert(not picked,"remote pickup without a supported route")
P.ChooseTrip=choose
ns.State.quests={{id=12345,title="Local objective"}}
ns.char.preferWalking=false
local M,U,C=ns.Main,ns.UI,ns.Connected
-- Exercise the actual pane, map tile, widget pool, Journey, tooltip and
-- click implementations with just the rendering API replaced.
local noop=function() end
local frame={}
function frame:SetPoint(anchor,to,side,x,y)
    if type(to)=="number" then x,y=to,side end
    self.points[anchor]={x=x or 0,y=y or 0}
end
function frame:GetPoint(i)
    if i==2 and self.points.BOTTOMRIGHT then
        local p=self.points.BOTTOMRIGHT
        return "BOTTOMRIGHT",self.parent,"BOTTOMRIGHT",p.x,p.y
    end
end
function frame:ClearAllPoints() self.points={} end
function frame:SetScript(name,fn) self.scripts[name]=fn end
function frame:SetWidth(w) assert(w>=0);self.w=w end
function frame:SetHeight(h) assert(h>=0);self.h=h end
function frame:SetSize(w,h) self:SetWidth(w); self:SetHeight(h) end
function frame:GetHeight() return self.h or 395 end
function frame:GetWidth() return self.w or 0 end
function frame:GetStringHeight() return math.max(1,math.ceil(#(self.text or "")*6/math.max(1,self:GetWidth())))*14 end
function frame:GetFrameLevel() return 2 end
function frame:GetVerticalScroll() return 0 end
function frame:SetText(t) self.text=t end
function frame:CreateTexture() return CreateFrame("Texture",nil,self) end
function frame:CreateFontString() return CreateFrame("Font",nil,self) end
function frame:GetFontString() return nil end
function frame:Hide() self.hidden=true end
function frame:Show() self.hidden=false end
function frame:IsShown() return not self.hidden end
function frame:EnableMouseWheel(v) assert(not v,"Journey must use pages") end
local meta={__index=function(_,k)
    if frame[k] then return frame[k] end
    if k:find("^%u") then return noop end
end}
function CreateFrame(kind,name,parent)
    return setmetatable({parent=parent,points={},scripts={},kind=kind},meta)
end
U.StyleLabel=noop
U.ClientTexture=function() return true end
local hover
U.AppendQuestParty=function(_,id) hover=id end
GameTooltip=CreateFrame("tooltip")
local preview
ns.World.PreviewStop=function(p,title) preview={point=p,title=title} end
C_Map.GetMapArtLayers=function()return {{layerWidth=1024,layerHeight=768,tileWidth=256,tileHeight=256}}end
C_Map.GetMapArtLayerTextures=function()return {1,2,3,4,5,6,7,8,9,10,11,12}end
M.body=CreateFrame("Frame")
M.body._managed=true
M.scroll=CreateFrame("Frame")
M.journeyPage="Now"
local widgets={}
local create=U.New
U.New=function(kind,parent,template,role)
    local b=create(kind,parent,template,role)
    if role then
        widgets[role]=widgets[role] or {}
        table.insert(widgets[role],b)
    end
    return b
end
local function render(width,height)
    widgets={}
    U.Release(M.body);M.scroll:SetHeight(height)
    M.width=width;M.y=0
    M.Journey()
    local task,guide=widgets.journeyCurrent[1],widgets.journeyGuide[1]
    assert(task.parchment and task.points.TOPLEFT.x+task.w<guide.points.TOPLEFT.x)
    assert(guide.points.TOPLEFT.x+guide.w<=width)
    if width>=916 then
        local outline=widgets.journeyOutline[1]
        assert(outline.points.TOPLEFT.x+outline.w<task.points.TOPLEFT.x)
    else assert(not widgets.journeyOutline) end
end
for _,size in ipairs({{1920,1080},{1600,900},{1280,720}}) do
    for _,scale in ipairs({.8,1,1.15}) do
        render(math.min(1160,math.floor(size[1]/scale)-96),math.min(690,math.floor(size[2]/scale)-130))
        assert(#widgets.mapTile==12 and #widgets.journeyPosition==2)
        assert(#widgets.journeyAction==4 and widgets.journeyActiveStep)
        local title=widgets.journeyCurrentAction[1]
        title.scripts.OnEnter(title);assert(hover==6626)
        local nearby=widgets.journeyNearby[1]
        nearby.scripts.OnEnter(nearby);assert(hover==12345)
        nearby.scripts.OnClick(nearby)
        assert(preview.point.x==.3 and ns.char.route==original)
    end
end
ns.char.preferWalking=true
render(1160,690)
assert(#widgets.journeyPosition==1 and widgets.journeyNearby)
render(850,500)
M.journeySection="steps";render(850,500)
assert(widgets.journeyActiveStep and not widgets.mapTile)
M.journeySection="next"
C_Map.GetMapArtLayers=nil
render(1160,690)
assert(not widgets.mapTile and widgets.journeyActiveStep)
map=1413;ns.char.preferWalking=false
v=J.View()
assert(v.goal.quest==6626 and not v.approach and not v.transport)
render(1160,690)
assert(ns.char.route==original and ns.char.routeReturn.id==previous)
-- A chosen return must not trigger another automatic pickup immediately,
-- even when the saved segment is older than the current character level.
local emit,renderMain=ns.Emit,M.Render
ns.Emit,M.Render=noop,noop
map=1434;ns.State.quests={}
render(1160,690)
widgets.journeyReturn[1].scripts.OnClick()
assert(J.View().route.id==previous and ns.char.routeMode=="manual")
ns.Emit,M.Render=emit,renderMain
ns.char.route=original;ns.char.routeMode="manual";ns.char.routeReturn={id=previous,mode="auto"}
-- Legacy guide preference remains selectable and cannot overwrite an
-- unrelated manual route, the current quest, its parent or speedrun state.
assert(J.GuideSource()=="polestar")
local polestar=J.Campaign()
J.SetGuideSource("toonkit")
local circuits=J.Campaign()
assert(#circuits>1 and circuits~=polestar and J.Get("toonkit:forever:tanaris:wastewander"))
for _,route in ipairs(circuits) do
    assert(route.original and ns.Rules.RouteAvailable(route))
    assert(not route.faction or route.faction==ns.State.faction)
end
assert(J.Get(previous),"existing Polestar data must stay available")
assert(J.View().route.id==original and ns.char.routeReturn.id==previous)
J.SetGuideSource("polestar")
assert(J.Campaign()[1].id==polestar[1].id and ns.char.route==original)
local circuit="toonkit:forever:tanaris:wastewander"
ns.char.journeyGuideSource="toonkit";ns.char.route=circuit
ns.char.polestarCampaignRevision="earlier"
ns.char.journeyGoalRoutes={casual={id=circuit,mode="manual"},speedrun={id="solo:stale"}}
ns.char.routes["polestar:stale"]={[1]="confirmed"}
ns.char.routes[circuit]={[1]="skipped"}
J.Routes()
assert(ns.char.route==circuit and ns.char.routeMode=="manual" and ns.char.routes[circuit][1]=="skipped")
assert(ns.char.journeyGuideSource=="toonkit" and ns.char.journeyGoalRoutes.casual.id==circuit)
assert(ns.char.polestarCampaignArchive.steps["polestar:stale"][1]=="confirmed")
assert(ns.char.polestarCampaignArchive.byGoal.speedrun.id=="solo:stale")
J.SetGuideSource("polestar")
assert(J.Get(circuit) and J.View().route.id==circuit,"do not interrupt a selected circuit")

-- Same-map relocation, points on separate floors and mixed-edition
-- alternatives must not reuse a previous quest contact.
local x,y=.1,.1
ns.API.Position=function() return map,x,y end
local N=ns.Navigation
local goal={id="test",t="accept",map=map,x=.2,y=.2,z=1,
    locations={{map=map,x=.1,y=.1,classic=true},{map=map,x=.6,y=.7}}}
assert(N.FinalLocation(goal)==goal)
x,y=.6,.7
assert(N.FinalLocation(goal)==goal.locations[2])
local other=ns.Copy(goal);other.locations[2].z=33
assert(N.FinalLocation(other)==other.locations[2])
ns.State.quests={{id=12345,title="Quest"}}
local pin,_,destination=N.Location({quest=12345,t="complete"})
assert(pin==destination and destination.x==.3)
local objective={{text="First",finished=false},{text="Second",finished=false}}
C_QuestLog.GetQuestObjectives=function()return objective end
C_QuestLog.ReadyForTurnIn=function()return true end
local turnin={quest=12345,t="turnin",title="Quest",map=1413,x=.4,y=.4}
local recover=J.RecoverTurnIn(turnin,{},1)
assert(recover and not N.Destination(recover),"quest-wide marker must not stand in for two targets")
objective[2].finished=true
recover=J.RecoverTurnIn(turnin,{},1)
assert(recover and N.Destination(recover).x==.3 and not J.ReadyToTurnIn(12345))
objective[1].finished=true
assert(not J.RecoverTurnIn(turnin,{},1) and J.ReadyToTurnIn(12345))
assert(N.Destination(turnin).map==map and not J.GoalDone(turnin),"ready is not turned in")

-- Current-origin taxi observations are directional. A taxi map may show
-- destinations inside a neighbouring map texture. Inspect the new context
-- and ensure no measurement or saved route is consumed by previewing it.
ns.char.preferWalking=false
local taxiRows={{nodeID=11,name="Departure",state=1},{nodeID=22,name="Landing",state=2}}
Enum={FlightPathState={Current=1,Reachable=2}}
C_TaxiMap={GetAllTaxiNodes=function(id) if id==map then return taxiRows end end}
ns.Emit=noop;T.FlightSlots=noop;T.TaxiState=function(row) return row.state end
T.FlightTime=function(a,b) assert(a==11 and b==22);return "test measurement" end
ns.State.faction="Horde"
assert(T.CaptureFlights())
assert(ns.char.travelFlightContext[11].zone==map)
local target={map=1429,x=.7,y=.3}
ns.char.travelNodes[22].points[target.map]=target
assert(T.Transport(target,map).kind=="fly")
assert(not T.Transport({map=map},target.map))
ns.State.faction="Alliance";assert(not T.Transport(target,map))
ns.State.faction="Horde";local client=ns.API.Client
ns.API.Client=function()return {supported=true,build="99999"} end
assert(not T.Transport(target,map))
ns.API.Client=client
assert(T.Transport(target,map).to==22)
taxiRows[2].state=3
T.CaptureFlights()
assert(not T.Transport(target,map))
assert(ns.char.route==circuit and ns.char.routeMode=="manual")
print("Journey source switching, saved preferences, manual detour, faction ports, local priorities, missing connection, responsive panels and callbacks passed")
