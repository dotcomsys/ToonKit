-- Exercise the live view functions and callbacks with inert widgets. No client required.
local ns=dofile("tests/load.lua")
local D,M,U,C,V=ns.Journal,ns.Main,ns.UI,ns.Connected,ns.DungeonView
ns.State.class,ns.State.level,ns.State.faction="SHAMAN",33,"Alliance"
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id) return id==8143 or id==8184 end}
local noop=function()end
local function widget()
 return {SetPoint=noop,SetEnabled=noop,GetHeight=function()return 22 end,GetWidth=function()return 930 end,
 GetStringHeight=function()return 16 end,SetVerticalScroll=noop,ClearAllPoints=noop,LockHighlight=noop,SetTextColor=noop}
end
U.Button,U.Cycle,U.Label,U.Edit,U.Tooltip,U.Placeholder=widget,widget,widget,widget,noop,noop
local tab,lines,actions=nil,{},{}
U.Options=function(parent,options,current,width,callback)
 for _,option in ipairs(options)do if option.label=="Totems" then tab=function() callback("preparation")end end end
 return widget()
end
M.body=widget()
M.scroll=widget()
M.scroll.GetHeight=function()return 760 end
M.width=1160
M.y=0
M.OpenPage=function(name,fn) fn() end
M.Line=function(text) lines[#lines+1]=text;return widget() end
M.Heading=M.Line
M.Action=function(name,fn) actions[#actions+1]={name,fn};return widget() end
C.Read=function(_,render) render() end
C.Pane=function()local p=widget();p.scroll=widget();return p end
C.UpdateScroll,C.ItemTiles,C.JournalList=noop,noop,noop
ns.Travel.RecordedDoors=function()return {}end
ns.SpecItemAdvice.ProfileForSpec=noop
D.Drops=function()return {}end
V.dungeon="hall-of-thanes"
V.tab="loot"
M.Dungeons()
assert(tab)
tab()
M.Dungeons()
assert(V.tab=="preparation" and #actions==2)
assert(table.concat(lines," "):find("Fire Resistance Totem"))
actions[2][2]()
lines={}
M.Dungeons()
assert(V.tab=="loot" and table.concat(lines," "):find("Tremor Totem"))
print("Totems tab and boss navigation passed")
M.professionPage="reagents"
M.reagentRecord={query="2589"}
lines={};actions={}
M.Choose=function(rows,key,caption,label) for _,v in ipairs(rows) do M.Line(label(v)) end;return 1 end
M.Render=noop
M.Professions()
assert(table.concat(lines," "):find("Rough Copper Bomb"))
assert(actions[1][1]=="Hide references")
local auctionItem
M.OpenAuctionItem=function(id) auctionItem=id end
assert(actions[2][1]=="Check auctions")
actions[2][2]()
assert(auctionItem=="2589")
actions[1][2]()
lines={}
M.Professions()
assert(table.concat(lines," "):find("Only references"))
print("Guide lookup and opt-out passed")
