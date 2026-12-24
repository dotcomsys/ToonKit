-- Exercise wheel hit targets and Slider callbacks on the real journal.
-- The fixture models anchors, UI events and uncached item data only.
local ns=dofile("tests/load.lua")
local M,U,C,D,V=ns.Main,ns.UI,ns.Connected,ns.Journal,ns.DungeonView
local function noop() end
local methods={}
local meta={__index=function(_,name)
    if methods[name] then return methods[name] end
    if name:match("^%u") then return noop end
end}
function CreateFrame(kind,_,parent)
    return setmetatable({kind=kind,parent=parent,scripts={},points={}},meta)
end
function methods:SetPoint(key,x,y)
    if type(x)=="number" then self.points[key]={x,y} end
end
function methods:ClearAllPoints() self.points={} end
function methods:SetWidth(w) self.w=w end
function methods:SetHeight(h) self.h=h end
function methods:SetSize(w,h) self.w,self.h=w,h end
function methods:GetHeight()
    if self.h then return self.h end
    local a,b=self.points.TOPLEFT,self.points.BOTTOMRIGHT
    if a and b then return self.parent.h+a[2]-b[2] end
    return 16
end
function methods:GetWidth() return self.w end
function methods:SetScript(key,fn) self.scripts[key]=fn end
function methods:Fire(key,...)
    if self.scripts[key] then self.scripts[key](self,...) end
end
function methods:HookScript(key,fn)
    local prior=self.scripts[key]
    self.scripts[key]=function(...) if prior then prior(...) end;fn(...) end
end
function methods:EnableMouseWheel(enabled) self.wheel=enabled end
function methods:SetVerticalScroll(y)
    self.offset=y;self:Fire("OnVerticalScroll",y)
end
function methods:GetVerticalScroll() return self.offset or 0 end
function methods:SetMinMaxValues(lo,hi) self.lo,self.hi=lo,hi end
function methods:SetValue(y) self.value=y;self:Fire("OnValueChanged",y) end
function methods:CreateTexture() return CreateFrame("Texture",nil,self) end
function methods:SetShown(shown) self.hidden=not shown end
function methods:GetStringHeight() return 16 end
function methods:IsShown() return not self.hidden end
function U.Label(parent) return CreateFrame("FontString",nil,parent) end
function U.Button(parent,_,width,callback)
    local b=U.New("Button",parent,"BackdropTemplate","action:")
    b:SetSize(width,26);b:SetScript("OnClick",callback);return b
end
U.Options,U.Cycle,U.Tooltip=function()return CreateFrame("Frame") end,function()return CreateFrame("Frame") end,noop
ns.State.class,ns.State.level,ns.State.faction="SHAMAN",33,"Alliance"
ns.Travel.RecordedDoors=function()return {}end
ns.SpecItemAdvice.ProfileForSpec=noop
ns.API.Item=noop
ns.ItemComparison.ItemDecision,ns.ItemComparison.GearDecision=noop,noop
local journal,zul=D.Entries(),assert(D.Get("zul-farrak"))
local dungeon={slug="sample",name="Journal fixture",encounters={},questSource={}}
local drops={}
for i=1,36 do
    drops[i]={id=i,name="Uncached item "..i}
    dungeon.encounters[i]={name="Boss "..i,loot=drops}
    dungeon.questSource[i]={id=900000+i,title="Journal quest "..i,goal="Read the instructions",from="Giver",turnIn="Receiver"}
end
D.Entries=function()return {dungeon}end
D.ClassPreparation,D.ClassAdvice=noop,noop
D.Drops=function()return drops end
D.QuestAccess=function()return true end
D.QuestRestrictions=function()return nil,{} end
D.LevelText=function()return "Level range" end
M.tab,M.sub,M.width="Adventure","Dungeons",1050
M.scroll=CreateFrame("ScrollFrame");M.scroll:SetHeight(315)
M.Render=function() M.Clear();M.Dungeons() end
V.dungeon,V.tab=dungeon.slug,"loot";M.Render()
local left,right=M.visiblePanes.dungeonSelection,M.visiblePanes.dungeonDetails
local row=left.content._frames["Button:BackdropTemplate:journalSelection"][2]
local tile=right.content._frames["Button:BackdropTemplate:journalItem"][1]
local a,b=left.scroll,right.scroll
local bar=b.journalBar
assert(row.wheel and tile.wheel and a.wheel and b.wheel and bar.wheel and not bar.hidden)
row:Fire("OnMouseWheel",-1)
assert(a:GetVerticalScroll()==52 and b:GetVerticalScroll()==0)
tile:Fire("OnMouseWheel",-1000)
assert(b:GetVerticalScroll()==b.limit and bar.hi==b.limit and bar.value==b.limit)
local last=b.limit
M.Render()
assert(b:GetVerticalScroll()==last and b.journalBar==bar,"footer redraw lost the last loot row")
bar:SetValue(43)
assert(b:GetVerticalScroll()==43 and a:GetVerticalScroll()==52)
right:Fire("OnMouseWheel",1)
assert(bar.value==0 and b:GetVerticalScroll()==0)
tile:Fire("OnMouseWheel",-1);row:Fire("OnClick","LeftButton")
assert(V.boss==2 and b:GetVerticalScroll()==0 and a:GetVerticalScroll()==52)
V.tab="quests";M.Render()
assert(a:GetVerticalScroll()==0 and b:GetVerticalScroll()==0)
row:Fire("OnMouseWheel",-1);b:Fire("OnMouseWheel",-1)
assert(a:GetVerticalScroll()==52 and b:GetVerticalScroll()>0)
row:Fire("OnClick","LeftButton")
assert(V.quest and b:GetVerticalScroll()==0 and a:GetVerticalScroll()==52)
for _,role in ipairs({"dungeonPreparation","dungeonSearch","raidEncounters","raidItems","professionReagentList"}) do
    local pane=C.Pane(M.body,400,200,0,0,role)
    pane.content:SetHeight(600);C.UpdateScroll(pane)
    local view=pane.scroll
    view:Fire("OnMouseWheel",-1)
    assert(view:GetVerticalScroll()==52 and view.journalBar.value==52,role)
    pane:SetHeight(800);view:Fire("OnSizeChanged")
    assert(view:GetVerticalScroll()==0 and view.journalBar.hidden,role)
end
local card=U.New("Button",M.body,"BackdropTemplate","dungeonCard")
M.body:SetHeight(900)
C.Pages(M.scroll,M.body,CreateFrame("Frame"),true)
card:Fire("OnMouseWheel",-1)
assert(M.scroll.wheel and M.scroll:GetVerticalScroll()==52)
M.tab="Journey";C.Pages(M.scroll,M.body,CreateFrame("Frame"),true)
assert(not M.scroll.wheel and not M.scroll.scripts.OnMouseWheel)
print("Dungeon and raid scroll, independent panels, drag, redraw, context and resize passed")

-- Use the real Zul'Farrak quest, encounter and selected floor. The native
-- counter alone omits the pyramid event and the name of the encounter.
local live=2768
local quest
for _,q in ipairs(zul.questSource) do if q.id==live then quest=ns.Copy(q) end end
assert(quest and quest.note:find("Sergeant Bly",1,true))
dungeon=ns.Copy(zul)
dungeon.questSource={quest}
ns.State.quests={{id=live,title=quest.title}}
ns.State.questRevision=(ns.State.questRevision or 0)+1
ns.State.level=47
C_QuestLog={GetQuestObjectives=function(id)
    if id==live then return {{text="Divino-matic Rod: 0/1",finished=false}} end
end}
local lines,buttons={},{}
local line,button=M.Line,U.Button
M.Line=function(text,...) lines[#lines+1]=text;return line(text,...) end
U.Button=function(parent,text,...)
    local b=button(parent,text,...);buttons[text]=b;return b
end
ns.Journey.QuestSourceLines=function(id,itemsOnly)
    assert(id==live and itemsOnly)
    return {quest.note or "", "Extra source detail.", "Extra source detail"}
end
M.tab,M.sub="Adventure","Dungeons"
M.scroll:SetHeight(650)
V.dungeon,V.tab,V.quest=dungeon.slug,"quests",live
local function renderQuest()
    lines,buttons={},{}
    M.Render()
    return table.concat(lines,"\n")
end
local text=renderQuest()
assert(text:find("Divino-matic Rod: 0/1",1,true) and text:find(quest.goal,1,true),text)
assert(select(2,text:gsub("Sergeant Bly",""))==1 and select(2,text:gsub("Extra source detail",""))==1,text)
local open=assert(buttons["Show Sergeant Bly on map"])
U.main=CreateFrame("Frame")
U.RaisePlayWindow,U.CloseSubpage=noop,noop
function methods:GetFrameLevel() return 1 end
function methods:GetParent() return self.parent end
C_Timer={After=noop}
ns.db.dungeonModelSeen=true
ns.db.settings.dungeonMapMode="map"
open:Fire("OnClick","LeftButton")
assert(V.tab=="map" and V.mapID==219 and dungeon.encounters[V.highlight].name=="Sergeant Bly")
assert(V.view=="map" and ns.db.settings.dungeonMapMode=="map" and V.quest==live)
assert(M.history[#M.history].dungeon.quest==live and M.history[#M.history].dungeon.tab=="quests")
V.tab="quests"
for _,note in ipairs({"Sergeant Blythe", "Sergeant Bly and Gahz'rilla", "Ruuzlu", "",
    "Introductory step leading to Gahz'rilla.", "Deliver a letter about Sergeant Bly."}) do
    quest.note=note
    renderQuest()
    for label in pairs(buttons) do assert(not label:match("^Show .+ on map$"),label) end
end
quest.note="Look in Theka the Martyr's room."
renderQuest()
assert(buttons["Show Theka the Martyr on map"])
print("Dungeon quest sources, duplicate suppression, ambiguous and missing pins and encounter focus passed")

-- Every exposed encounter link must actually focus its named pin, including
-- dungeons with a picture map but no 3D survey. No native pins are supplied.
ns.State.quests={}
ns.State.questRevision=ns.State.questRevision+1
local total,links,covered=0,0,0
for _,entry in ipairs(journal) do if entry.kind~="raid" then
    local previous=links
    dungeon=ns.Copy(entry)
    V.dungeon,V.tab=entry.slug,"quests"
    for _,q in ipairs(entry.questSource or {}) do if not q.classic then
        total=total+1
        V.quest=q.id;dungeon.questSource={q}
        renderQuest()
        if q.objectiveAt and q.objectiveAt.x then
            local point
            C.Map=function(p)point=p end
            buttons["Show objective on map"]:Fire("OnClick","LeftButton")
            assert(point==q.objectiveAt)
        end
        for label,b in pairs(buttons) do
            if label:match("^Show .+ on map$") and label~="Show objective on map" then
                links=links+1
                b:Fire("OnClick","LeftButton")
                assert(V.mapChosen and V.mapID and V.highlight,entry.slug.." "..q.id)
                assert(label=="Show "..dungeon.encounters[V.highlight].name.." on map")
                V.tab="quests"
            end
        end
    end end
    if links>previous then covered=covered+1 end
end end
assert(total>=704 and links>=107 and covered>=28)
print("Dungeon quest entries, focused encounter links and dungeons",total,links,covered)
