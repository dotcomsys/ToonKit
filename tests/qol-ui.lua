-- Exercise the live view functions and callbacks with inert widgets. No client required.
local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
local D,M,U,C,V=ns.Journal,ns.Main,ns.UI,ns.Connected,ns.DungeonView
ns.State.class,ns.State.level,ns.State.faction="SHAMAN",33,"Alliance"
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(id) return id==8143 or id==8184 end}
local noop=function()end
-- Exercise the pooled preview widgets before replacing the journal with inert controls.
do
    local hud,tooltip,spells=ns.TotemHUD,GameTooltip,C_Spell
    local known=C_SpellBook.IsSpellKnown
    local calls,title=0
    ns.TotemHUD={PositionDemo=function() calls=calls+1 end}
    GameTooltip={SetOwner=noop,SetText=function(_,t) title=t end,AddLine=noop,Show=noop}
    C_Spell={GetSpellTexture=function(id) return id end}
    function methods:SetTexture(id) self.art=id end
    M.body=CreateFrame("Frame",nil,UIParent);M.body._managed=true
    M.scroll=CreateFrame("ScrollFrame",nil,UIParent);M.scroll:SetHeight(476)
    M.visiblePanes={}
    M.OpenPage=function(_,fn) fn() end
    function M.Render() U.Release(M.body);M.y=0;M.Dungeons() end
    ns.Travel.RecordedDoors=function() return {} end
    V.dungeon,V.tab="hall-of-thanes","preparation"
    for i,width in ipairs({600,790,1120}) do
        M.width=width
        if i==2 then V.totemBoss=2 elseif i==3 then C_SpellBook.IsSpellKnown=nil end
        M.Render()
        local content=M.visiblePanes.dungeonPreparation.content
        local panels=content._frames["Frame:BackdropTemplate:totemPreview"]
        assert(#panels==2 and panels[1]:GetHeight()==panels[2]:GetHeight())
        assert(panels[1]:GetWidth()+panels[2]:GetWidth()+28<=content:GetWidth())
        local tile=panels[1]._frames["Frame::totemIcon"][1]
        tile:Fire("OnEnter")
        assert(title==(i==1 and "Strength of Earth Totem" or "Fire Resistance Totem"))
        assert(tile.icon.art==(i==1 and 8075 or 8184))
        assert(tile._fonts.GameFontHighlightSmall[1]:GetText()==({"Not learned","Learned","Check spellbook"})[i])
        for _,b in ipairs(content._frames["Button:BackdropTemplate:action:"]) do
            if b:GetText()=="Position HUD" then b:Fire("OnClick") end
        end
        assert(calls==i)
    end
    ns.TotemHUD,GameTooltip,C_Spell=hud,tooltip,spells
    C_SpellBook.IsSpellKnown=known
    V.context,V.totemBoss=nil,nil
    M.Render=noop
end
local function widget()
 return {SetPoint=noop,SetEnabled=noop,GetHeight=function()return 22 end,GetWidth=function()return 930 end,
 GetStringHeight=function()return 16 end,SetVerticalScroll=noop,ClearAllPoints=noop,LockHighlight=noop,SetTextColor=noop,SetJustifyH=noop}
end
U.Button,U.Cycle,U.Label,U.Edit,U.Tooltip,U.Placeholder=widget,widget,widget,widget,noop,noop
local tab,lines,actions=nil,{},{}
local notes
U.Button=function(_,label,_,fn)
 if label=="All encounter notes" then notes=fn end
 return widget()
end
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
assert(notes and #actions==0 and not V.totemNotes)
M.Render=noop
notes()
M.Dungeons()
-- Every encounter is linked in journal order. The original two verified
-- counters still belong to Magmatus and Durgen, respectively.
assert(V.tab=="preparation" and #actions==4)
assert(table.concat(lines," "):find("Fire Resistance Totem"))
local links=actions
for i,name in ipairs({"Faldrim Anvilmar","Magmatus","Plunder","Durgen Dirgehammer"}) do
    assert(links[i][1]=="Bosses & Loot")
    links[i][2]()
    lines={}
    M.Dungeons()
    local text=table.concat(lines," ")
    assert(V.tab=="loot" and V.boss==i and text:find(name,1,true))
    if i==2 then assert(text:find("Fire Resistance Totem")) end
    if i==4 then assert(text:find("Tremor Totem")) end
end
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
