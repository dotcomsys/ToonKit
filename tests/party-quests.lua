local ns=dofile("tests/load.lua")
local grouped,now,active=true,10,true
local names={{"Ash","Red","g1",true},{"Ash","Blue","g2",false},{"Bex","Red","g3",nil},{"Fox","Red","g4",false}}
function IsInGroup() return grouped end
function IsInRaid() return false end
local function member(unit) return names[tonumber(unit:sub(-1))] end
function UnitExists(unit) return member(unit)~=nil end
function UnitIsConnected(unit) return unit~="party4" end
function UnitFullName(unit) return member(unit)[1],member(unit)[2] end
function UnitGUID(unit) return member(unit)[3] end
function GetTime() return now end
local native
C_TooltipInfo={GetQuestPartyProgress=function(id,a,b) assert(id==800 and a and b);return native end}
C_QuestLog={IsUnitOnQuest=function(unit,id) assert(id==800);return member(unit)[4] end,
    IsOnQuest=function()return active end, ReadyForTurnIn=function()return true end,
    GetQuestObjectives=function()return {{finished=true},{numFulfilled=2,numRequired=4}} end}
ns.db.settings.partyQuestSync=false
local tip={lines={}}
function tip:GetName()return "PartyTest"end
function tip:NumLines() return #self.lines end
function tip:AddDoubleLine(l,r)
    self.lines[#self.lines+1]=l.." "..(r or "")
    _G["PartyTestTextLeft"..#self.lines]={GetText=function()return l end}
    _G["PartyTestTextRight"..#self.lines]={GetText=function()return r end,SetText=function(_,text) r=text end}
end
tip.AddLine=function(self,l) self:AddDoubleLine(l) end
local function show()
    tip.lines={}
    ns.UI.AppendQuestParty(tip,800)
    return table.concat(tip.lines,"|")
end
local function event(name,...)
    for _,f in ipairs(ns.events[name] or {}) do
        if debug.getinfo(f,"S").source:find("PartyQuests",1,true) then f(...) end
    end
end
local s=show()
assert(s:find("Ash-Red On quest",1,true) and s:find("Ash-Blue Not on quest",1,true))
assert(s:find("Progress unavailable") and s:find("Offline"))
native={lines={{leftText="Ash",rightText="1/3"},{leftText="Ash",rightText="2/3"},{leftText="Ash",rightText="1/3"}}}
s=show()
assert(s:find("Ash 1/3|Ash 2/3",1,true))
local n=#tip.lines
assert(not ns.UI.AppendQuestParty(tip,800) and #tip.lines==n)
native.lines[1].rightText="3/3"
assert(show():find("3/3"))
native=nil
local wire={}
C_ChatInfo={SendAddonMessage=function(tag,payload,channel)
    assert(tag=="TKQuest187" and channel=="PARTY")
    wire[#wire+1]=payload
end}
show();assert(#wire==0)
ns.db.settings.partyQuestSync=true
show();assert(wire[1]=="Q:800:1")
local function receive(body,who)event("CHAT_MSG_ADDON","TKQuest187",body,"PARTY",who or "Ash-Red") end
receive("Q:800:4")
assert(wire[2]=="P:800:4:R,1=done,2=2/4",wire[2])
receive("P:800:1:D","Ash");receive("P:800:1:D","Unknown");receive("P:800:1:D","Ash-Blue")
receive("P:800:1:R,1=done,2=2/4")
s=show()
assert(s:find("Ash-Blue Completed",1,true) and s:find("Ready to turn in  #1 done  #2 2/4",1,true))
receive("P:800:1:A,1=9/3");assert(show()==s)
now=16;assert(not show():find("Ready to turn in"))
grouped=false;event("GROUP_ROSTER_UPDATE");assert(show()=="")
grouped=true;names[1][3]="new";event("GROUP_ROSTER_UPDATE");show()
receive("P:800:1:D");assert(not show():find("Completed"))
names[1][4]=false;assert(show():find("Ash-Red Not on quest",1,true))
local hooks={}
EventRegistry={RegisterCallback=function(_,key,fn,owner) hooks[key]=function(...)fn(owner,...)end end}
for _,f in ipairs(ns.events.PLAYER_LOGIN) do if debug.getinfo(f,"S").source:find("QuestWorkspace",1,true) then f() end end
GameTooltip=tip
local owner={}
tip.IsOwned=function(_,x)return x==owner end
tip.Show=function(self) self.shown=true end
tip.IsShown=function(self) return self.shown end
for _,key in ipairs({"OnQuestBlockHeader.OnEnter","QuestMapLogTitleButton.OnEnter","MapCanvas.QuestPin.OnEnter"}) do
    tip.lines={};tip.shown=false;hooks[key](owner,800);assert(tip.shown and #tip.lines==5)
end
local sequence=wire[#wire]:match("^Q:800:(%d+)$")
assert(sequence)
receive("P:800:"..sequence..":R,1=done,2=3/4")
ns.Emit("PARTY_QUEST_CHANGED")
assert(PartyTestTextRight2:GetText()=="Ready to turn in  #1 done  #2 3/4")
PartyTestTextRight2:SetText("Reused by another tooltip")
event("GROUP_ROSTER_UPDATE")
ns.Emit("PARTY_QUEST_CHANGED")
assert(PartyTestTextRight2:GetText()=="Reused by another tooltip")
print("Quest progress, realm identity, native hooks, opt-in sync, stale packets and group changes passed")
