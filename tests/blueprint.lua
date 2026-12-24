-- Offline Lua 5.1, no client or addon globals. The real model and journal
-- operate on the shipped Forever survey. Only rendering and live state are mocked.
local function noop() end
local ns={Data={},On=noop,Listen=noop,After=noop,Safe=function(v)return v end,State={},
    API={Client=function() return {supported=true,build=71427} end,Call=noop,Position=noop},
    DungeonCrossings={Index=noop,Trace=noop},Forever={Conflict=error},
    Journey={OnQuest=noop,ReadyToTurnIn=noop},Journal={VisitKills=noop,Mechanics=noop,NativeMaps=function()return {}end,NativeMapEncounters=noop},
    UI={},Main={},Connected={},Navigation={UpdateTicker=noop},db={settings={dungeonBlueprint=true}}}
local function load(name) assert(loadfile("ToonKit/"..name..".lua"))("ToonKit",ns) end
load("Data/DungeonMinimaps")
load("Data/DungeonSurveys")
load("Data/Editorial")
load("Data/DungeonDirections")
load("Systems/DungeonModel")
local R,D=ns.DungeonModel,ns.Data
local function line()
    return {SetStartPoint=function(self,_,_,x,y) self.x,self.y=x,-y end,
        SetEndPoint=function(self,_,_,u,v) self.u,self.v=u,-v end,
        SetColorTexture=function(self,r,g,b) self.color={r,g,b} end,
        SetThickness=noop,Show=function(self) self.visible=true end,Hide=function(self) self.visible=false end}
end
local function identity(x,y)return x,y end
local clip={left=0,top=0,right=100,bottom=100,flat=true}
-- A hidden edge used to starve a later on-screen door even with plenty
-- of geometry at the selected elevation. Crossing both sides must clip.
D.architecture[999999]={scale=1,edges={-90,20,-65,20,1,3,-1, 5,1,20,10,90,99,2,
    5,25,90,20,1,4,-1, -30,40,160,40,1,4,0}}
local frame={CreateLine=line}
R.Edges(frame,999999,identity,1,nil,{lo=1,hi=5},clip)
local door=frame.archLines[1]
assert(door and door.x==0 and door.u==100 and door.y==40 and door.v==40,
    "An offscreen wall displaced the visible doorway")
assert(#frame.archLines==1,"Line budget exceeded")
R.Edges(frame,999999,identity,1,nil,{lo=7,hi=9},clip)
assert(not door.visible,"Pooled line retained outside the elevation band")
-- Two measured collinear walls can merge. Do not close a doorway or
-- join nearly adjacent segments across an unsurveyed opening.
D.architecture[999999]={scale=1,edges={
    0,.5,.1,.5,1,4,-1, .1,.5,.2,.5,1,4,-1, .2,.5,.3,.5,1,4,5,
    .3,.5,.4,.5,1,4,-1, .401,.5,.5,.5,1,4,-1}}
clip.contours=true;clip.detail=true
local _,total,essential,merged=R.Edges(frame,999999,function(x,y)return x*100,y*100 end,1,nil,nil,clip)
assert(total==4 and essential==4 and merged==1 and #frame.archLines==4)
assert(frame.archLines[1].u==20 and frame.archLines[2].color[1]==1)
D.architecture[999999]=nil
local frames,features={},{}
local scale=1
local methods={}
local mt={__index=methods}
local function new(parent,role)
    local item=setmetatable({parent=parent,role=role,scripts={},w=1,h=1},mt)
    if features.lines then item.CreateLine=line end
    if features.partialLine then item.CreateLine=function()return {Hide=noop} end end
    frames[#frames+1]=item
    return item
end
function methods:CreateTexture()
    local t=new(self)
    if features.offset then
        function t:SetVertexOffset(idx,x,y)
            if features.broken then error("offsets not supported") end
            assert(type(idx)=="number")
            self.indices=self.indices or {}
            self.indices[idx]={x,y}
        end
    end
    return t
end
function methods:SetSize(w,h) assert(w>0 and h>0);self.w,self.h=w,h end
function methods:SetWidth(w) self.w=w end
function methods:SetHeight(h) self.h=h end
function methods:GetWidth()return self.w end
function methods:GetHeight()return self.h end
function methods:SetAllPoints() self.w,self.h=self.parent.w,self.parent.h end
function methods:GetFrameLevel()return self.level or 1 end
function methods:SetFrameLevel(n)self.level=n end
function methods:GetEffectiveScale()return scale end
function methods:SetPoint(key,a,b,c,d)
    self.key=key
    if type(a)=="number" then self.x,self.y=a,b
    else self.x,self.y=c or 0,d or 0 end
end
function methods:GetStringHeight()
    local n=math.ceil(#(self.text or "")*5.9/self.w)
    return math.max(1,math.min(self.maxLines or 20,n))*13
end
function methods:SetText(text)self.text=text end
function methods:SetMaxLines(n)self.maxLines=n end
function methods:GetParent()return self.parent end
function methods:SetShown(show) self.hidden=not show end
function methods:Show() self.hidden=false end
function methods:Hide() self.hidden=true end
function methods:IsVisible()return not self.hidden end
function methods:SetScript(k,v)self.scripts[k]=v end
function methods:SetEnabled(v)self.disabled=not v end
for _,k in ipairs({"SetScrollChild","SetBackdrop","SetBackdropColor","SetBackdropBorderColor","SetAlpha","SetRotation",
    "SetHorizontalScroll","SetVerticalScroll","UpdateScrollChildRect","EnableMouseWheel","EnableMouse","LockHighlight",
    "SetHighlightTexture","RegisterForClicks","ClearAllPoints","SetDrawLayer","SetTexture","SetTexCoord","SetColorTexture",
    "SetVertexColor","SetJustifyH","SetTextColor","SetShadowOffset","SetShadowColor","SetWordWrap","SetFrameStrata"}) do methods[k]=noop end
local function find(role,text,index)
    local n=0
    for _,f in ipairs(frames) do
        if (not role or role==f.role) and (not text or f.text==text) then n=n+1;if n==(index or 1) then return f end end
    end
end
local U,M=ns.UI,ns.Main
local recycle
function U.New(_,parent,_,role)
    if recycle and (role=="stackArt" or role=="floorStackCanvas" or role=="routeSurface") then
        if recycle[role] then
            local f=recycle[role];f.parent=parent
            frames[#frames+1]=f;return f
        end
        recycle[role]=new(parent,role);return recycle[role]
    end
    return new(parent,role)
end
function U.Panel(parent,w,h,x,y,role)
    local f=new(parent,role);f:SetSize(w,h);f:SetPoint("TOPLEFT",x,y);return f
end
function U.Label(parent,text,x,y,w)
    local f=new(parent,"label");f:SetSize(w,12);f:SetText(text);f:SetPoint("TOPLEFT",x,y);return f
end
function U.Button(parent,text,w,cb,role)
    local f=new(parent,role or "button")
    f:SetSize(w,26);f:SetText(text);f.click=cb
    return f
end
function U.Cycle(parent,opts,value,w,cb)
    local f=U.Button(parent,"choice",w,cb,"choice")
    f.choices=opts;f.value=value;return f
end
function U.Tooltip(f,title,body)f.tip=title;f.body=body end
function U.DisplayText(s)return s end
U.MapArtwork=noop
ns.Message=noop
ns.DungeonCrossings.Status=function()return "Walk on foot to record." end
ns.Forever.Floor=function(id)return D.floorFrames[id],D.floorRelief[id],D.floorDetails[id],D.dungeonFloorRoutes[id]end
ns.Forever.Point=function(id,x,y)return x and y end
ns.char={}
ns.db.settings.modules={dungeons=true}
ns.db.settings.guideArrow=true
ns.Preferences={Set=function(key,v)ns.db.settings[key]=v end}
C_Timer={After=noop}
Enum={}
local hall={slug="hall",name="The Hall of Thanes",instanceID=3065,encounters={}}
for i,id in ipairs({3493,3495,3494,3496}) do hall.encounters[i]={id=id,name=D.routeInstructions[id].name} end
local spire={slug="spire",name="Blackrock Spire",instanceID=229,encounters={}}
local vertex={UpperLeft=1,UpperRight=2,LowerLeft=3,LowerRight=4}
local d,ph
local V
function M.Render()
    frames={};M.body=new(nil,"body");M.body:SetSize(M.width,ph)
    M.InstanceMap(d,0,ph)
    -- The modeled window dimensions mirror Main.lua; these bounds checks
    -- flag controls that would fall outside either journal pane.
    local badges={}
    local badgeRoles={stackBoss=true,stackNote=true,faldrimDoor=true,closedDoor=true,rejoinAisle=true,questRoom=true,
        passageDoor=true,planeJump=true,floorContinuation=true,bossNumber=true,routeInfo=true}
    for _,f in ipairs(frames) do
        if badgeRoles[f.role] then
            for _,other in ipairs(badges) do
                assert(math.abs(f.x-other.x)*2>=f.w+other.w or math.abs(f.y-other.y)*2>=f.h+other.h,
                    f.role.." overlaps "..other.role.." on "..V.render.floor)
            end
            badges[#badges+1]=f
        end
        if f.parent and (f.parent.role=="dungeonFloors" or f.parent.role=="dungeonMapPanel" or f.parent.role=="dungeonScene") then
            if f.key=="TOPLEFT" then
                assert(f.x>=0 and f.x+f.w<=f.parent.w, (f.text or f.role).." exceeds rail width")
                assert(-f.y+f.h<=ph,(f.text or f.role).." exceeds height "..(-f.y+f.h).."/"..ph)
            elseif f.key=="BOTTOMLEFT" then assert(f.x+f.w<=f.parent.w,(f.text or f.role).." exceeds footer") end
        end
    end
end
local function open(kind,dungeon,w,h,keep)
    features=kind
    if not keep then
        ns.db.settings.dungeonBlueprint=true
        ns.db.settings.dungeonMapMode="auto"
        ns.db.settings.dungeonCamera={}
    end
    Enum.VertexIndex=kind.indices
    load("UI/DungeonSimple")
    V=ns.DungeonView
    M.width=math.max(1040,math.min(1240,w/scale-24))-36
    ph=math.max(610,math.min(800,h/scale-24))-254
    d=dungeon
    M.Render()
end

local full={offset=true,indices=vertex,lines=true}
open(full,hall,1920,1080)
print(V.RendererStatus())
assert(V.render.mode=="3D blueprint" and V.render.used>650 and V.render.used<=3000)
assert(V.render.used>=V.render.essential and V.render.essential>650,"visible wall bases and portals must survive")
print("Essential edges",V.render.essential,"merged",V.render.merged)
local bounded={CreateLine=line}
local used,total=R.Edges(bounded,1030651,function(x,y,z)return 1002*x,668*y-z end,650)
assert(used==650 and total>used and #bounded.archLines==650,"legacy fixed line budget")
assert(find("stackBoss") and find("closedDoor") and find("planeControl","Tilt +"))
assert(find("faldrimDoor","Skip 1") and find("faldrimDoor","Use 2"))
local surface=find("routeSurface")
local mesh=D.floorRelief[1030651]
local facets=R.Facets(mesh)
local samples=0
for i=1,#facets,8 do samples=samples+facets[i+6]*facets[i+7] end
assert(samples==#mesh.cells/6 and samples>=1723 and #facets/8<samples,"missing or unmerged chamber samples")
local hole=R.Facets({axes={1,0,0,1},cells={0,0,1,1,1,1, 1,0,1,1,1,1, 0,1,1,1,1,1, 1,1,1,2,1,2}})
assert(#hole==24,"a sloping cell filled the flat surface")
print("Hall surface cells",samples,"drawn with",#facets/8,"facets")
assert(surface.wallCount>0 and surface.wallCount<=300 and surface.wallFaces[1].indices[4])
assert(find("floorPaths").gallerySegments>=20,"second gallery and stair segments not drawn")
find("followNext").click()
assert(V.followPath and V.followPath.encounter==3493 and V.leg==1)
find("routeLeg","View all").click()
assert(V.followPath and not V.leg)
find("stopFollowing").click()
assert(not V.followPath)
find("routeLeg","4").click()
assert(not V.followPath,"Locked gate offered guidance")
assert(find("stackNote","Gate").tip:find("Plunder required",1,true))
find("routeLeg","3").click()
assert(find("passageDoor","A") and find("passageDoor","B"))
assert(V.followPath.encounter==3494)
find("planeControl","Turn left").click()
assert(V.yaw~=nil)
find("planeControl","Tilt +").click()
assert(V.pitch~=nil)
find("planeControl","Fit").click()
assert(not V.pitch and not V.yaw and not V.stackZoom)
local function east()
    V.stackZoom=5;V.stackFocus={x=.706,y=.5127,z=-14};M.Render()
    print("East cave",V.RendererStatus())
    assert(V.render.used>10 and V.render.used==V.render.visible)
    local surface,viewport=find("routeSurface"),find("stackViewport")
    for _,edge in ipairs(surface.archLines) do
        assert(math.min(edge.x,edge.u)>=V.stackX-.001 and math.min(edge.y,edge.v)>=V.stackY-.001)
        assert(math.max(edge.x,edge.u)<=V.stackX+viewport.w+.001 and math.max(edge.y,edge.v)<=V.stackY+viewport.h+.001)
    end
end
east()
-- The client keeps frame pools between redraws. Material toggling must
-- clear every image and rim before showing the architectural plan.
recycle={}
open(full,hall,1920,1080)
find("mapMode","3D Textured").click()
assert(V.render.mode=="3D textures" and not recycle.stackArt.images[1].hidden)
find("mapMode","3D Blueprint").click()
for _,t in pairs(recycle.stackArt.images) do assert(t.hidden) end
for _,t in pairs(recycle.stackArt.rims) do assert(t.hidden) end
assert(V.render.mode=="3D blueprint" and not recycle.floorStackCanvas.paper.hidden)
recycle=nil
open({lines=true},hall,1280,720)
print(V.RendererStatus())
-- No texture enum is required for the interactive surveyed model. A
-- client with only lines and solid rectangles must have true elevation.
assert(V.render.mode=="3D blueprint" and V.render.walls>0 and V.render.patches>0)
assert(not find("mapMode","3D Blueprint").disabled and find("mapMode","3D Textured").disabled)
local model=find("routeSurface")
assert(model.wallCount<=300 and #model.wallFaces<=1200 and not model.wallFaces[1].indices)
local x,y=model.archLines[1].x,model.archLines[1].y
find("planeControl","Turn left").click()
find("planeControl","Tilt +").click()
local turned=find("routeSurface").archLines[1]
assert(V.yaw==3 and V.pitch==50 and (x~=turned.x or y~=turned.y))
find("mapMode","Blueprint").click()
assert(V.render.mode=="Overhead blueprint" and not find("planeControl","Turn left") and not find("planeControl","Tilt +"))
assert(find("stackBoss") and find("closedDoor"))
assert(find("faldrimDoor","Skip 1") and find("faldrimDoor","Use 2"))
east()
local vp=find("stackViewport")
vp.scripts.OnMouseWheel(vp,-1)
assert(V.stackZoom==4.5)
vp=find("stackViewport")
local old=V.stackX
local cursorX,down=25,true
GetCursorPosition=function() return cursorX,30 end
IsMouseButtonDown=function()return down end
vp.scripts.OnMouseDown(vp,"LeftButton")
cursorX=0
vp.scripts.OnUpdate(vp,.05)
assert(V.stackX==old+25 and V.render.used>0)
down=false
vp.scripts.OnUpdate(vp,.05)
assert(not vp.scripts.OnUpdate)
vp.scripts.OnMouseDown(vp,"MiddleButton")
assert(V.stackZoom==1)
local function selector(title)
    for _,f in ipairs(frames) do if f.choiceTitle==title then return f end end
end
local prior=V.mapID
local room=selector("Highlight a room")
room.click(room.choices[2].value)
assert(V.room==room.choices[2].value and V.stackZoom==2)
selector("Height slices within this floor").click(2)
assert(V.mapID==prior and V.sliceFloor==1030651 and V.slice==2)
find("planeControl","Fit").click()
assert(not V.slice)
open({lines=true,indices={UpperLeft=1},offset=true},hall,1280,720)
assert(V.RendererStatus():find("Incomplete VertexIndex",1,true))
assert(V.render.mode=="3D blueprint" and V.render.walls>0)
open({lines=true,offset=true,indices={UpperLeft=0,LowerLeft=0,UpperRight=0,LowerRight=0}},hall,1280,720)
assert(V.render.mode=="3D blueprint" and V.render.walls>0)
find("mapMode","Blueprint").click()
assert(V.render.mode=="Overhead blueprint")
open({lines=true,offset=true,indices=vertex,broken=true},hall,1280,720)
assert(V.RendererStatus():find("Vertex offset call failed",1,true))
assert(V.render.mode=="3D blueprint" and V.render.walls>0)
open({offset=true,indices=vertex,partialLine=true},hall,1280,720)
assert(V.render.mode=="3D blueprint" and V.RendererStatus():find("No line support",1,true))
open({lines=false},hall,1280,720)
assert(V.render.mode=="2D" and V.RendererStatus():find("No line support",1,true))
assert(find("mapMode","3D Blueprint").disabled and find("mapMode","3D Textured").disabled)
assert(find("mapMode","Blueprint").body[1]:find("cannot draw"))
local function allModes(expected)
    for _,label in ipairs({"2D Map","Blueprint","3D Blueprint","3D Textured"}) do
        local button=find("mapMode",label)
        assert(button and not button.disabled and button.tip==label,"missing persistent control "..label)
    end
    assert(V.render.mode==expected,V.render.mode.." != "..expected)
end
for _,case in ipairs({{"2D Map","2D"},{"Blueprint","Overhead blueprint"},
    {"3D Blueprint","3D blueprint"},{"3D Textured","3D textures"}}) do
    open(full,hall,1600,900)
    find("mapMode",case[1]).click()
    allModes(case[2])
    local turn=find("planeControl","Turn right")
    if turn then turn.click();find("planeControl","Tilt +").click() end
    open(full,hall,1920,1080,true)
    if turn then assert(V.yaw==33 and V.pitch==50,"camera lost on reopen") end
    allModes(case[2])
    V.targetBoss=2
    M.Render()
    allModes(case[2])
    assert(V.highlight==2 and V.leg==2 and V.stackZoom==2)
    local boss=find(V.stack and "stackBoss" or "bossNumber")
    assert(boss and boss.scripts.OnClick)
    M.OpenPage=function(tab,enter) assert(tab=="Dungeons");enter() end
    boss.scripts.OnClick(boss,"LeftButton")
    assert(V.tab=="loot" and V.boss==1)
    V.tab="map";V.targetBoss=V.boss;M.Render()
    allModes(case[2])
    assert(V.highlight==1)
    boss=find(V.stack and "stackBoss" or "bossNumber")
    boss.scripts.OnClick(boss,"RightButton")
    assert(V.followPath and V.followPath.encounter==3493)
    allModes(case[2])
    local menu=selector("Highlight a room")
    menu.click(menu.choices[2].value)
    assert(V.room==menu.choices[2].value and V.zoom==2 and V.stackZoom==2)
    allModes(case[2])
    local stop=find("mapStop")
    if stop then stop.scripts.OnClick(stop,"RightButton");allModes(case[2]) end
    R.Stop()
end
-- On a client without offsets the plan must remain available. A temporary
-- fallback never changes the explicit choice stored for another client.
open({lines=true},hall,1600,900,true)
assert(V.render.mode=="3D blueprint" and ns.db.settings.dungeonMapMode=="textured")
open(full,hall,1600,900,true)
allModes("3D textures")
ns.db.settings.dungeonMapMode="auto"
ns.db.settings.dungeonBlueprint=false
open(full,hall,1280,720,true)
assert(V.render.mode=="2D","legacy preference lost")
-- A saved 2D choice from the previous renderer gets one reference preview.
-- Changing floors without a survey cannot consume it or erase the choice.
ns.db.dungeonModelSeen=nil
ns.db.settings.dungeonMapMode="map"
local savedClient=ns.API.Client
ns.API.Client=function() return {supported=true,build=71542} end
open({lines=true},{slug="hyjal",name="Hyjal",instanceID=2981,encounters={}},1280,720,true)
assert(not ns.db.dungeonModelSeen and V.render.mode=="2D" and find("mapMode","3D Blueprint").disabled)
open({lines=true},hall,1280,720,true)
assert(V.previewModel and ns.db.dungeonModelSeen and V.render.mode=="3D blueprint" and V.render.walls>0)
assert(ns.db.settings.dungeonMapMode=="map" and not R.Current())
assert(not R.CanFollow(D.dungeonFloorRoutes[1030651][1],hall))
assert(find("mapCaption").tip:find("Reference 71427",1,true))
find("mapMode","2D Map").click()
open(full,hall,1280,720,true)
assert(V.render.mode=="2D" and not V.previewModel)
ns.API.Client=savedClient
local function multilevel(kind)
    open(kind,spire,1280,720)
    local floor=find("choice")
    assert(#floor.choices==9)
    floor.click(250)
    assert(V.render.floor==250)
    print("Spire",V.RendererStatus())
    assert(find("planeJump","Up 2",2),"Second stair suppressed")
    find("planeJump","Up 2",2).click()
    assert(V.render.floor==251)
    assert(find("planeJump","Dn 1",2))
    assert(not V.landing,"Ambiguous landing paired without evidence")
    assert(find("planeJump","Up 3"))
    find("planeJump","Dn 1").click()
    assert(V.render.floor==250)
    find("floorNav","Back").click()
    assert(V.render.floor==251)
    if kind.offset or kind.lines then
        find("planeControl","All floors").click()
        assert(V.layers and find("planeIndex"))
        assert(find("contextContours"),"stacked blueprint did not include the other surveyed floors")
        find("planeControl","Separate").click()
        assert(V.spread and ns.db.settings.dungeonCamera.spread and ns.db.settings.dungeonCamera.layers)
        find("planeControl","One floor").click()
        assert(V.layers==false)
    else assert(not find("planeControl","One floor")) end
end
multilevel(full)
multilevel({lines=true})
-- Current visit state, compact layout and the live marker.
ns.Journal.Current=function()return hall end
local kills={}
ns.Journal.VisitKills=function()return kills end
ns.Journey.OnQuest=function()return true end
ns.Journey.ReadyToTurnIn=function()return true end
UnitPosition=function() return 58,15,0,3065 end
GetPlayerFacing=function()return .3 end
local function live(kind)
    open(kind,hall,1280,720)
    assert(find("stackPlayer") and not V.player.icon.hidden)
    find("mapMode","2D Map").click()
    find("mapFind","Find me").click()
    assert(V.zoom==2.5 and V.render.mode=="2D")
    find("mapMode",kind.offset and "3D Blueprint" or "Blueprint").click()
    find("planeControl","Find me").click()
    assert(V.stackZoom==2.5)
    assert(find("rejoinAisle") and find("questRoom","?"))
    assert(find("deferQuest","Defer turn-in"))
    find("followNext").click()
    assert(V.followPath.encounter==3493)
    kills[3493]=true
    find("deferQuest","Defer turn-in").click()
    assert(V.followPath.encounter==3495)
    UnitPosition=function()return 5,22,0,3065 end
    M.Render()
    assert(V.handoff and V.handoff.encounter==3493 and find("closedDoor"))
    UnitPosition=function()return 58,15,0,3065 end
    local refreshed=false
    M.QueueJournalRefresh=function()refreshed=true end
    local status=find("routeState")
    status.scripts.OnUpdate(status,.4)
    assert(not refreshed and V.handoff,"Keep the player on the west aisle")
    UnitPosition=function()return 40,0,0,3065 end
    status.scripts.OnUpdate(status,.4)
    assert(refreshed)
    M.Render()
    assert(not V.handoff and not find("closedDoor"))
    find("deferQuest","Resume quest").click()
    assert(V.followPath.encounter==3493)
    kills[3494]=true
    find("routeLeg","4").click()
    assert(V.followPath.encounter==3496)
    assert(find("stackNote","Gate").tip:find("Plunder defeated",1,true))
    kills={}
end
live(full)
live({lines=true})
-- The separate walking overlay runs the same capability check and wall
-- selection at local scale and must release its ticker on world exit.
local callbacks,tick={},nil
ns.On=function(event,fn)callbacks[event]=fn end
ns.Invoke=function(_,fn)fn()end
ns.db.settings.dungeonOverlay=true
IsInInstance=function()return true end
C_Timer.NewTicker=function(_,fn)
    tick=fn
    return {Cancel=function() tick=nil end}
end
UIParent=new(nil,"world")
CreateFrame=function(_,_,parent)return new(parent,"overlay") end
function methods:CreateFontString()return new(self,"font")end
load("UI/DungeonOverlay")
callbacks.PLAYER_ENTERING_WORLD()
tick()
local overlay=find("overlay")
assert(overlay and not overlay.hidden and #overlay.archLines>0 and #overlay.archLines<=150)
for _,edge in ipairs(overlay.archLines) do assert(edge.y<=145.001 and edge.v<=145.001) end
ns.char.customWaypoint={}
tick()
assert(not overlay.line.visible and overlay.text.text:find("Manual waypoint",1,true))
callbacks.PLAYER_LEAVING_WORLD()
assert(not tick and overlay.hidden)
ns.char.customWaypoint=nil
UnitPosition=nil
ns.Journal.Current=nil
ns.Journal.VisitKills=noop
ns.Journey.OnQuest=noop
ns.Journey.ReadyToTurnIn=noop

local function atlas(kind)
    local catalog,total,surveys,models,rails=0,0,0,0,0
    for instance,ids in pairs(D.dungeonMinimapFloors) do
        local dungeon={name="Instance "..instance,slug="map-"..instance,instanceID=instance,encounters={}}
        catalog=catalog+1
        open(kind,dungeon,1280,720)
        for _,id in ipairs(ids) do
            V.mapID=id>=1000000 and "client:"..id or id
            V.mapChosen=true;V.routeVisit=nil
            ns.db.settings.dungeonMapMode="blueprint"
            M.Render()
            assert(V.render.floor==id)
            if D.architecture[id] and #D.architecture[id].edges>0 then
                assert(V.render.used>0,"No visible detail for floor "..id)
                assert(V.render.used>=V.render.essential and V.render.used<=3000,"lost essential contours on "..id)
                surveys=surveys+1
            end
            if D.floorRelief[id] or D.architecture[id] then
                assert(V.render.mode=="3D blueprint" and (V.render.used>0 or V.render.patches>0),
                    "Missing 3D model on surveyed floor "..id)
                models=models+1
            else
                assert(find("mapMode","3D Blueprint").disabled and find("mapCaption").tip:find("No 3D survey",1,true),
                    "Unsurveyed floor should keep its map and explain the limitation "..id)
            end
            local stop=find("mapStop")
            if stop and stop.scripts.OnMouseWheel then
                local prior=V.mapID
                stop.scripts.OnMouseWheel(stop,-1)
                assert(V.pinStart==2 and V.mapID==prior)
                local rail=find("dungeonFloors")
                rail.scripts.OnMouseWheel(rail,1)
                assert(V.pinStart==1 and V.mapID==prior)
                rails=rails+1
            end
            if not kind.offset then find("mapMode","2D Map").click();assert(V.render.mode=="2D") end
            total=total+1
        end
    end
    print("Survey views",kind.offset and "3D" or "Projected 3D",catalog,total,surveys,models,rails)
    assert(catalog>=37 and total>=93 and surveys>=72 and models>=73 and rails>0)
end
atlas(full)
atlas({lines=true})
