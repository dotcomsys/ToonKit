-- Exercise the actual Talents entry without the legacy art snapshot or a complete trait graph.
local ns=dofile("tests/load.lua")
function GetBuildInfo() return "1.60.1","71542","",16001 end
local M,U,T,S=ns.Main,ns.UI,ns.Talents,ns.State
S.class,S.level="SHAMAN",34
M.width,M.talentPage=1180,"Library"
local function noop() end
local object={}
object.__index=function(_,key) return object[key] or (key:find("^Set") and noop) end
local function frame() return setmetatable({},object) end
object.GetWidth=function() return 350 end
object.GetHeight=function() return 28 end
object.GetStringHeight=function() return 15 end
object.GetFrameLevel=function() return 2 end
object.CreateTexture,object.CreateFontString=frame,frame
object.ClearAllPoints,object.Show,object.Hide=noop,noop,noop
function object:SetTexture(value) self.texture=value end
function object:SetPoint(_,x,y) self.x,self.y=x,y end
local nodes,buttons,edges,trees,names
M.scroll={GetHeight=function() return 680 end}
M.Line=noop
U.New=function(_,_,_,role)
    local widget=frame()
    if role=="talentGuideNode" or role=="learnedTalent" then nodes[#nodes+1]=widget end
    if role=="talentGuideName" then names=names+1 end
    return widget
end
U.Panel=function(_,_,_,_,_,role)
    if role=="talentGuideTree" or role=="learnedTalentTree" then trees=trees+1 end
    return frame()
end
U.Edit,U.Label,U.Cycle=frame,frame,frame
U.Button=function(_,label,_,callback) buttons[label]=callback;return frame() end
U.Options=function(_,values,_,_,callback)
    for _,entry in ipairs(values) do buttons[entry.label]=function() callback(entry.value) end end
    return frame()
end
U.Tooltip=function(widget,label,lines,link)
    widget.title,widget.lines,widget.link=label,table.concat(lines," "),link
end
U.ClientTexture=noop
U.Dependency=function() edges=edges+1 end
M.Render=function()
    nodes,buttons,edges,trees,names,M.y={},{},0,0,0,0
    M.Talents()
end
assert(not next(ns.Data.talentGuideTrees))
local refs=ns.Data.referenceTalents.SHAMAN
local expected=#refs[1]+#refs[2]+#refs[3]
T.Read()
assert(not T.available)
M.Render()
assert(trees==3 and #nodes==expected and names==0,"An empty icon cache must not replace the tree with rows")
assert(nodes[1].x<nodes[2].x and nodes[1].y==nodes[2].y and nodes[3].y<nodes[2].y)
assert(edges>0 and nodes[1].title==refs[1][1][1])
buttons.Names();assert(names==expected and #nodes==0);buttons.Icons()
buttons["WoW Forever Builds"]()
assert(edges>0 and #nodes==expected and not buttons["Save preview"])

-- A single matching ungrouped trait can supply its art. A name lookup must never
-- change learned ranks, substitute a differently named spell, or create a plan.
local first,second,third=refs[1][1][1],refs[1][2][1],refs[1][3][1]
local ready,requests=false,0
C_ClassTalents={GetActiveConfigID=function()return 42 end}
C_Traits={
    GetConfigInfo=function()return {treeIDs={123}} end,
    GetTreeNodes=function()return {987} end,
    GetNodeInfo=function()return {entryIDs={22},maxRanks=refs[1][1][4],ranksPurchased=1} end,
    GetEntryInfo=function()return {definitionID=55} end,
    GetDefinitionInfo=function()return {spellID=11,overrideName=first,overrideIcon=811} end,
}
C_Spell={
    GetSpellInfo=function(arg)
        if arg==second or arg==12 then return {name=second,spellID=12,iconID=ready and 812 or nil} end
        if arg==third then return {name="Other spell",spellID=13,iconID=813} end
    end,
    RequestLoadSpellData=function(id) if id==12 then requests=requests+1 end end,
}
T.Read();M.Render();M.Render()
assert(not T.nativeDefinitions and not T.available and not buttons["Save preview"])
assert(nodes[1].icon.texture==811 and not nodes[2].icon.texture and not nodes[3].icon.texture)
assert(requests==1 and nodes[1].lines:find("Live rank unavailable"))
ready=true
T.Read();M.Render()
assert(nodes[2].icon.texture==812 and #nodes==expected and requests==1)
buttons["My talents"]()
assert(trees==3 and #nodes==expected and nodes[1].lines:find("Live rank unavailable"))

-- Once the graph is readable, use native positions and links in every learned
-- tree, keeping the individual tree controls and the actual purchase counts.
C_Traits.GetGroupDisplayInfoByTreeID=function()
    return {{groupID=1,displayName="Elemental"},{groupID=2,displayName="Enhancement"},{groupID=3,displayName="Restoration"}}
end
C_Traits.GetTreeNodes=function()return {1,2,3} end
C_Traits.GetNodeInfo=function(_,id)
    return {groupIDs={id},entryIDs={id},maxRanks=refs[id][1][4],posX=1,posY=1,ranksPurchased=id==2 and 1 or 0}
end
C_Traits.GetEntryInfo=function(_,id)return {definitionID=id} end
C_Traits.GetDefinitionInfo=function(id)
    return {spellID=100+id,overrideName=refs[id][1][1],overrideIcon=900+id}
end
T.Read();M.Render()
assert(T.available and trees==3 and #nodes==3)
assert(nodes[2].icon.texture==902 and nodes[2].lines:find("Learned 1") and nodes[2].link=="spell:102")
buttons["Enhancement (1)"]()
assert(trees==1 and #nodes==1 and nodes[1].icon.texture==902)
buttons["All trees"]();assert(trees==3 and #nodes==3)

-- Verify every class has all three graphical layouts even before a spell is readable.
C_Spell,C_Traits,C_ClassTalents=nil,nil,nil
buttons["Build guides"]()
for token,source in pairs(ns.Data.referenceTalents) do
    S.class=token;T.Read();M.Render()
    assert(trees==3 and #nodes==#source[1]+#source[2]+#source[3] and names==0 and edges>0,token)
end
print("Verified cold talent grids, native art recovery and all nine character classes")
