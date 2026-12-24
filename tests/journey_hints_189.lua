local ns=dofile("tests/load.lua")
local J=ns.Journey
ns.State.class,ns.State.classID,ns.State.race,ns.State.raceID,ns.State.faction,ns.State.level="PALADIN",2,"Human",1,"Alliance",16
ns.State.owned={}
ns.State.quests={{id=38,title="Westfall Stew"}}
ns.char.route="live"
ns.char.routeMode="manual"
local objectives={{text="Okra: 0/3",finished=false},{text="Murloc Eye: 1/3",finished=false}}
C_QuestLog={GetQuestObjectives=function(id) if id==38 then return objectives end end}
C_Map={GetMapInfo=function(id) if id==1436 then return {name="Westfall"} end end}
local westfall=assert(J.Get("polestar:forever/alliance/02-westfall"))
local okra
for _,entry in ipairs(J.QuestIndex(westfall)[38]) do
    if entry.goal.item==732 then okra=entry.goal end
end
assert(okra and not okra.from and okra.fromNpcs and okra.oi~=1)
local detail=J.ObjectiveDetail(okra)
assert(detail.source and detail.source:find("Harvest Watcher",1,true) and detail.source:find("Harvest Golem",1,true))
local step=J.Steps()[1]
local live=step.goals[1]
assert(live.t=="complete" and live.oi==1 and not live.item)
local hint=J.ObjectiveDetail(live)
assert(hint.item==732 and hint.source:find("Westfall"))
assert(hint.source:find("53.0, 23.1",1,true) and not hint.source:find("Murloc"))
assert(not live.item and not live.map and not J.GoalDone(live))
assert(J.ObjectiveDetail(step.goals[2]).source:find("Murloc Coastrunner"))
local bundle=J.TaskBundle(step,live)
assert(bundle and table.concat(bundle.details,"\n"):find("Harvest Watcher"))
assert(ns.char.route=="live" and ns.char.routeMode=="manual")

-- Native quest, tracker and map hovers use the same evidence, even solo.
local hooks={}
EventRegistry={RegisterCallback=function(_,key,fn,owner) hooks[key]=function(...)fn(owner,...)end end}
for _,f in ipairs(ns.events.PLAYER_LOGIN) do if debug.getinfo(f,"S").source:find("QuestWorkspace",1,true) then f() end end
local owner={}
local tip={lines={}}
function tip:IsOwned(button) return button==owner end
function tip:GetName() return "QuestHintsTest" end
function tip:NumLines() return #self.lines end
function tip:Show() self.shown=true end
function tip:AddLine(text)
    self.lines[#self.lines+1]=text
    _G["QuestHintsTestTextLeft"..#self.lines]={GetText=function() return text end}
end
GameTooltip=tip
for _,key in ipairs({"OnQuestBlockHeader.OnEnter","QuestMapLogTitleButton.OnEnter","MapCanvas.QuestPin.OnEnter"}) do
    tip.lines={};tip.shown=false
    hooks[key]({},38);assert(not tip.shown)
    hooks[key](owner,38);hooks[key](owner,38)
    assert(tip.shown and #tip.lines==2)
    assert(tip.lines[1]:find("Okra") and tip.lines[1]:find("Harvest Watcher") and tip.lines[2]:find("Murloc"))
end
objectives[2].finished=true
tip.lines={};hooks["MapCanvas.QuestPin.OnEnter"](owner,38)
assert(#tip.lines==1 and tip.lines[1]:find("Okra"))
objectives[1].text="|Hitem:730|h[Okra]|h: 1/3"
assert(not J.ObjectiveDetail(live).source,"conflicting or ambiguous identity")
objectives[1].text="Another item: 0/3"
assert(not J.ObjectiveDetail(live).source)
objectives[1].text="Okra: 0/3";objectives[2].text="Okra: 0/3"
assert(not J.ObjectiveDetail(live).source,"duplicate objective")
objectives[2].text="Murloc Eye: 0/3"
local originalItem=ns.API.Item
ns.API.Item=function(id) if id==732 then return {name="Murloc Eye"} end end
assert(not J.ObjectiveDetail(live).source)
assert(J.ObjectiveDetail(okra).unmatched and not J.ObjectiveDetail(okra).source:find("Harvest Watcher"))
ns.API.Item=originalItem
ns.State.faction="Horde"
assert(not J.ObjectiveDetail(live).source,"wrong faction")
ns.State.faction="Alliance"
assert(J.ObjectiveDetail(live).source:find("Harvest Watcher"))
objectives=nil
ns.State.questRevision=(ns.State.questRevision or 0)+1
assert(not J.ObjectiveDetail(live).source,"unavailable native objectives")
ns.State.quests={{id=1141,title="The Family and the Fishing Pole"}}
C_QuestLog.GetQuestObjectives=function() return {{text="Darkshore Grouper: 0/6",finished=false}} end
ns.State.questRevision=ns.State.questRevision+1
local line=J.QuestSourceLines(1141)[1]
assert(line=="Darkshore Grouper: fish from the pier")
assert(J.ObjectiveDetail(J.Steps()[1].goals[1]).source==line)
tip.lines={};ns.db.settings.modules.journey=false
hooks["MapCanvas.QuestPin.OnEnter"](owner,1141)
assert(#tip.lines==0)
ns.db.settings.modules.journey=true
print("Journey item sources, reordered objectives and quest hovers passed")

-- The same route line used to appear as a title, destination, step note,
-- checklist and expanded instruction. Keep distinct numbers and warnings.
local lines=J.NoteLines("Take the boat.",{"Take the boat\nStay on board.","|cff00ff00Stay  on board|r",
    "At the destination: Stay on board.\nTurn left at 42, 17.","Turn left at 41, 17."})
assert(#lines==3 and lines[1]=="Stay on board." and lines[2]=="Turn left at 42, 17." and lines[3]=="Turn left at 41, 17.")
local M,U,C=ns.Main,ns.UI,ns.Connected
local noop=function() end
local frame={}
function frame:SetText(text) self.text=text end
function frame:GetStringHeight() return 14*(1+select(2,(self.text or ""):gsub("\n",""))) end
function frame:GetHeight() return self.h or 402 end
function frame:GetWidth() return self.w or 360 end
function frame:GetPoint() return "TOPLEFT" end
function frame:SetWidth(w) self.w=w end
function frame:SetHeight(h) self.h=h end
function frame:SetSize(w,h) self.w,self.h=w,h end
function frame:CreateTexture() return CreateFrame() end
function frame:Hide() self.shown=false end
function frame:Show() self.shown=true end
function frame:IsShown() return self.shown end
function frame:SetShown(v) self.shown=v end
local meta={__index=function(_,k) return frame[k] or k:find("^%u") and noop or nil end}
function CreateFrame() return setmetatable({},meta) end
U.New,U.Label=CreateFrame,CreateFrame
U.CompactChrome,U.FinishChrome,U.StyleLabel,U.ClientTexture=noop,noop,noop,noop
U.Window=function()
    local f=CreateFrame()
    f.header,f.close,f.divider,f.title=CreateFrame(),CreateFrame(),CreateFrame(),CreateFrame()
    return f
end
U.IconButton=function() local b=CreateFrame();b.icon=CreateFrame();return b end
U.Tooltip=function(b,title,body) b.tip=body end
ns.Navigation.Pulse,ns.Navigation.UpdateTicker=noop,noop
ns.db.settings.guide=true
ns.db.settings.guideNotes=true
ns.db.settings.guideNoteHeight=22
ns.db.settings.guideHeight=390
ns.db.settings.talentPointReminder=false
ns.char.customWaypoint=nil
local view={route={id="test",name="Test route"},index=1,total=1,step={detail="Stay on board."},
    goal={id="test-step",t="note",text="Take the boat."},title="Take the boat.",status="Travel",travel="Boat",
    travelInstructions="Take the boat.\nStay on board.\nAt the destination: Enter the inn.\nEnter the inn.",
    approach=true,approachCaption="Stay on board.",actionNote="Enter the inn.",tripChecklist="Enter the inn.",
    hint="Confirm arrival.",progress="Step 1",nextTitle=""}
local realView=J.View
J.View=function() return view end
M.CreateGuide()
M.UpdateGuide()
assert(not ns.errors.guide,ns.errors.guide)
local function once(s,fragment)
    local first,last=s:find(fragment,1,true)
    assert(first and not s:find(fragment,last+1,true),s)
end
local hover=table.concat(ns.Guide.noteHit.tip,"\n")
once(hover,"Stay on board.");once(hover,"Enter the inn.")
assert(not hover:find("Take the boat.",1,true))
local rowTip=table.concat(ns.Guide.rows[1].tip,"\n")
once(rowTip,"Stay on board.");once(rowTip,"Enter the inn.")
ns.db.settings.guideNoteHeight=120
M.UpdateGuide()
assert(not ns.errors.guide and ns.Guide.note.shown)
once(ns.Guide.note.text,"Stay on board.");once(ns.Guide.note.text,"Enter the inn.")
view.approach=nil;view.approachCaption=nil;view.travel=nil;view.actionNote=view.title
M.UpdateGuide()
assert(not ns.errors.guide and not ns.Guide.note.shown and not ns.Guide.noteHit.shown)

-- Exercise the same surface after clicking the floating guide's Details
-- button, where the two journal panes previously repeated all instructions.
view.approach=true;view.approachCaption="Stay on board.";view.travel="Boat";view.actionNote="Enter the inn."
M.body,M.scroll,M.width,M.y=CreateFrame(),CreateFrame(),840,0
M.journeyGoalKey,M.journeyNotes=view.goal.id,true
C.Pane=function(_,width) local f=CreateFrame();f.w=width;f.scroll=CreateFrame();return f end
C.Read=function(_,render) render() end
C.UpdateScroll=noop
ns.API.Position=noop
local shown={}
M.Action=noop
M.Line=function(text) shown[#shown+1]=text end
M.Journey()
local journal=table.concat(shown,"\n")
once(journal,"Stay on board.");once(journal,"Enter the inn.");once(journal,"Confirm arrival.")
assert(not journal:find("Take the boat.",1,true))
print("Journey guide, expanded note hover and journal instructions rendered once")

-- Dungeon preparation can have a map pin without verified travel directions.
-- Keep an unrelated custom waypoint, the quest contact and full bearing help.
J.View=realView
ns.State.level,ns.State.quests=47,{}
ns.State.questRevision=ns.State.questRevision+1
ns.char.route="plan:zul-farrak:2988:dungeon:zul-farrak:2988:accept"
ns.char.dungeonJourney={enabled=true}
ns.char.customWaypoint={map=1455,x=.601,y=.288,passage="Ironforge, Dun Morogh"}
ns.API.Position=function()return 1446,.48,.30 end
C_QuestLog={}
C_Map={GetMapInfo=function(id)
    return {name=({[1425]="The Hinterlands",[1446]="Tanaris",[1455]="Ironforge"})[id] or ("Map "..id)}
end}
ns.db.settings.guideHeight=240
ns.db.settings.guideNoteHeight=60
M.UpdateGuide()
assert(not ns.errors.guide,ns.errors.guide)
local f=ns.Guide
local row=f.rows[1]
assert(f.view.connectionMissing and f.stepHeading.shown and f.detour.shown)
local function checkPickup()
    local visible=table.concat({f.detour.text,f.stepHeading.text,row.state.text,row.text.text,f.note.shown and f.note.text or ""},"\n")
    once(visible,"The Hinterlands")
    once(visible,"Ironforge")
    once(visible,"Accept Witherbark Cages")
    once(visible,"Gryphon Master Talonaxe")
    assert(row.state.text=="No verified route",visible)
    local help=table.concat(row.tip,"\n")
    once(help,"Direct bearing only")
    once(help,"The Hinterlands")
end
checkPickup()
ns.db.settings.guideNotes=false
M.UpdateGuide()
checkPickup()
ns.db.settings.guideNotes=true
shown={}
M.journeyGoalKey,M.journeyNotes=f.view.goal.id,true
M.Journey()
journal=table.concat(shown,"\n")
once(journal,"The Hinterlands")
once(journal,"Gryphon Master Talonaxe")
once(journal,"Direct bearing only")
print("Witherbark Cages shows one destination, pickup contact and separate waypoint")

-- Specific guide stops are player choices. Opening a menu or a tooltip must
-- not replace the player's waypoint or turn a generic quest POI into a spawn.
local V=ns.QuestWorkspace
local original=ns.char.customWaypoint
local liveObjectives={}
local function watch(id,title)
    ns.State.quests={{id=id,title=title}}
    liveObjectives={{text=title..": 0/1",finished=false}}
    ns.State.questRevision=ns.State.questRevision+1
end
C_QuestLog.GetQuestObjectives=function() return liveObjectives end
local function help(id) return table.concat(J.QuestSourceLines(id),"\n") end
watch(64,"Furlbrow's Pocket Watch")
local watchText=help(64)
once(watchText,"Furlbrow's Wardrobe")
assert(watchText:find("inside") and watchText:find("49.4, 19.1",1,true),watchText)
local function option(id,fragment)
    local items
    V.Menu=function(_,actions) items=actions end
    V.QuestMenu({}, {id=id},false)
    for _,a in ipairs(items) do if a[1]:find(fragment,1,true) then return a[2] end end
end
local go=assert(option(64,"Furlbrow's Pocket Watch"))
assert(ns.char.customWaypoint==original)
local marker
ns.Navigation.FollowMarker=function(m,open) assert(open);marker=m end
go()
assert(marker.goal.item==841 and marker.point.map==1436 and marker.point.x==.4935)
marker=nil;liveObjectives[1].finished=true;go()
assert(not marker and not option(64,"Furlbrow's Pocket Watch") and help(64)=="")
watch(38,"Okra")
liveObjectives[2]={text="Murloc Eye: 0/3",finished=false}
local goOkra=assert(option(38,"Okra"))
local goEye=assert(option(38,"Murloc Eye"))
goEye();assert(marker.goal.item==730)
liveObjectives[1],liveObjectives[2]=liveObjectives[2],liveObjectives[1]
goOkra();assert(marker.goal.item==732 and marker.point.x==.5299)
liveObjectives[1].text="Okra: 0/3"
assert(not option(38,"Okra"))
watch(17,"Magenta Fungus Cap")
assert(help(17):find("below ground",1,true))
watch(2098,"Middle of Gelkak's Key")
assert(help(2098):find("Underwater",1,true))
ns.State.class,ns.State.classID,ns.State.race,ns.State.raceID="DRUID",11,"NightElf",4
watch(6122,"Filled Cliffspring Falls Sampler")
assert(help(6122):find("Approach via Cliffspring Falls 55.1, 33.6",1,true))
ns.State.class,ns.State.classID,ns.State.race,ns.State.raceID="PALADIN",2,"Human",1
watch(2768,"Divino-matic Rod")
local rod=help(2768)
once(rod,"Sergeant Bly")
assert(rod:find("after the pyramid event",1,true) and not rod:find("Gadgetzan"),rod)
assert(not J.QuestSourceLines(2768,true)[1])
local goal={quest=2768,oi=1,t="complete",nativeText=true,title=liveObjectives[1].text}
assert(J.ObjectiveDetail(goal).source:find("Sergeant Bly",1,true))
local journalLink=assert(option(2768,"Zul'Farrak"))
local opened
ns.Main.OpenDungeonSource=function(d,item) opened=d.slug..":"..item.quest end
journalLink();assert(opened=="zul-farrak:2768")
liveObjectives[1].finished=true
assert(help(2768)=="" and not J.ObjectiveDetail(goal).source)
watch(2988,"First cage")
assert(help(2988):find("two Witherbark villages",1,true))
liveObjectives[1].text="Check First Cage: 0/1"
liveObjectives[2]={text="Check Third Cage: 0/1",finished=false}
liveObjectives[3]={text="Check Second Cage: 1/1",finished=true}
assert(not option(2988,"Second cage"))
assert(option(2988,"Third cage"))()
assert(marker.point.map==1425 and marker.point.x==.32 and not marker.goal)
assert(option(2988,"First cage"))()
assert(marker.point.x==.233)
watch(2865,"Uncracked Scarab Shell")
assert(help(2865):find("Loot Scarabs",1,true) and not J.QuestSearchStops(2865)[1])
watch(3042,"Troll Temper")
assert(help(3042):find("Blood Drinkers",1,true))
watch(2770,"Gahz'rilla's Electrified Scale")
assert(help(2770):find("gong",1,true))
watch(2936,"Tablet of Theka")
assert(help(2936)=="")
ns.State.faction,ns.State.race,ns.State.raceID="Horde","Orc",2
assert(help(2936):find("Theka the Martyr's room",1,true))
liveObjectives={}
ns.State.questRevision=ns.State.questRevision+1
assert(help(2936)=="")
assert(ns.char.customWaypoint==original)
print("World object hints, per-item navigation and dungeon quest guidance passed")
