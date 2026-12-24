-- Exercise the actual journal, tab callbacks, pooled controls and page
-- renderers. Font metrics are deliberately approximate, not client evidence.
local ns=dofile("tests/load.lua")
local U,M,S=ns.UI,ns.Main,ns.State
local function noop() end
dofile("tests/fixtures/ui.lua")
S.name,S.className,S.class,S.level,S.faction="Tester","Shaman","SHAMAN",34,"Alliance"
S.bags,S.equipment,S.quests={},{},{}
-- Exercise both art and text renderings against the same Shaman rows.
-- Icon markers exist only in this fixture. Native matching is in wowhead.lua.
local art={trees={}}
for i,tree in ipairs(ns.Data.referenceTalents.SHAMAN) do
    local t={name=tree.name,talents={}}
    for j,entry in ipairs(tree) do t.talents[j]={name=entry[1],max=entry[4],icon="fixture"} end
    art.trees[i]=t
end
ns.Data.talentGuideTrees.SHAMAN=art
M.UpdateGuide=noop
M.Create()
local main=U.main
local function combatOptions(class)
    local current=ns.State.class
    ns.State.class=class
    local available={}
    M.CombatOptions(function(key) available[key]=true end)
    ns.State.class=current
    return available
end
for _,class in ipairs({"MAGE","WARLOCK","WARRIOR","ROGUE","HUNTER","DRUID","PALADIN","PRIEST","SHAMAN"}) do
    local available=combatOptions(class)
    local healing=class=="DRUID" or class=="PALADIN" or class=="PRIEST" or class=="SHAMAN"
    assert(available.rotationGuide and (available.healingFrames==true)==healing and (available.totemGuide==true)==(class=="SHAMAN"))
    assert((available.totemUnits==true)==(class=="SHAMAN"))
    assert(available.rotationUnits and (available.totemClick==true)==(class=="SHAMAN"))
end
assert(#main.nav==8)
assert(not M.OpenPage("Farming") and not M.OpenPage("Auctions"))
assert(not ns.Preferences.choices.startPage.Farming and not ns.Preferences.choices.startPage.Auctions)
local oldStart,remember=ns.db.settings.startPage,ns.db.settings.rememberPage
ns.db.settings.rememberPage=false
for name,destination in pairs({Farming="Equipment",Auctions="Journey"}) do
    ns.db.settings.startPage=name;ns.Preferences.Normalize();M.StartPage()
    assert((M.tab=="Character" and M.sub or M.tab)==destination)
end
ns.db.settings.startPage=oldStart;ns.db.settings.rememberPage=remember
local routes={Journey=true,Dungeons=true,Raids=true,Books=true,Equipment=true,Talents=true,
    Professions=true,Settings=true}
local function checkTabs()
    local seen,rows={},{}
    for _,b in ipairs(main.nav) do
        local name=b.page[1]
        assert(routes[name] and not seen[name] and b.scripts.OnEnter,name)
        seen[name]=true
        local _,_,_,x,y=b:GetPoint()
        assert(x>=(rows[y] or 14) and x+b.w+6<=main.bags.points.TOPLEFT[4],name)
        assert(b.text.w>=b.text:GetUnboundedStringWidth(),name)
        assert(-y+b.h<=main.bodyTop-10,name)
        rows[y]=x+b.w+6
    end
    local help=main.help
    assert(help.caption.w>=help.caption:GetUnboundedStringWidth())
    assert(main.bags.text.w>=main.bags.text:GetUnboundedStringWidth())
    assert(main.bags.points.TOPLEFT[4]+main.bags.w<=main.w-14)
    assert(M.scroll:GetHeight()>=450)
    assert(main.w*main.scale<=UIParent.w-23.99 and main.h*main.scale<=UIParent.h-23.99)
end
local count=0
local function checkTrees()
    local panel=assert(M.body._frames["Frame:BackdropTemplate:talentGuideReference"])[1]
    local trees=assert(panel._frames["Frame:BackdropTemplate:talentGuideTree"])
    assert(#trees==3)
    local icons,names=0,0
    for _,tree in ipairs(trees) do
        local _,_,_,tx,ty=tree:GetPoint()
        assert(tx>=0 and tx+tree.w<=panel.w and -ty+tree.h<=panel.h-44)
        for _,cell in ipairs(tree._frames["Button:BackdropTemplate:talentGuideNode"] or {}) do
            if cell:IsShown() then
                local _,_,_,x,y=cell:GetPoint()
                assert(cell.h>=36 and x>=0 and x+cell.w<=tree.w and -y+cell.h<=tree.h)
                icons=icons+1
            end
        end
        for _,cell in ipairs(tree._frames["Button::talentGuideName"] or {}) do
            if cell:IsShown() then
                local _,_,_,x,y=cell:GetPoint()
                assert(cell.h>=15*ns.db.settings.textScale+6 and -y+cell.h<=tree.h)
                names=names+1
            end
        end
    end
    if M.talentShowNames then assert(names>0 and icons==0)
    else assert(icons>0,"Shaman guide lost its art") end
end
for _,resolution in ipairs({{1280,720},{1600,900},{1920,1080},{2560,1440},{3840,2160}}) do
    for _,scale in ipairs({.8,1,1.15}) do
        UIParent:SetSize(resolution[1]/scale,resolution[2]/scale)
        for _,font in ipairs({.85,1,1.3}) do
            ns.db.settings.textScale=font
            ns.db.settings.windowScales.main=font
            U.Restyle()
            for _,b in ipairs(main.nav) do
                local name=b.page[1]
                b:Fire("OnClick")
                assert(main:IsShown() and ns.char.lastPage==name and b.rule:IsShown(),name)
                assert(M.y< -8 and M.body:GetHeight()>=M.scroll:GetHeight(),name)
                checkTabs()
                if name=="Talents" then
                    checkTrees()
                    M.talentShowNames=true;M.Render();checkTrees();M.talentShowNames=false
                end
                count=count+1
            end
        end
    end
end
S.displayName="Tester-LongRealmNameWithAnExtraSuffix"
UIParent:SetSize(1280,720);M.Render()
assert(main.title:GetUnboundedStringWidth()<=main.title.w)
main.help:Fire("OnClick");assert(M.helpOpen)
M.backButton:Fire("OnClick");assert(not M.helpOpen)
for _,page in ipairs({"Appearance","Journey","Status bar","Inventory","Character","Maps","About","Profiles"}) do
    M.OpenSettings(page,page=="Inventory" and "Items" or nil)
    assert(M.settingsPage==page and M.y< -100)
end
local bags=0
ns.Inventory.Toggle=function() bags=bags+1 end
main.bags:Fire("OnClick");assert(bags==1)
local long=U.Window(900,990,"Long review","diagnostics")
long:Show()
assert(long.viewport.points.TOP[5]==-main.bodyTop)
assert(long.viewport.h+main.bodyTop<=main.h-17 and long.h>long.viewport.h)
long:Hide();assert(M.scroll:IsShown() and long.viewport.hidden)
local page=ns.char.lastPage
assert(ns.AuctionView.Show() and ns.AuctionView.frame:IsShown() and page==ns.char.lastPage)
ns.AuctionView.frame:Hide()
assert(page==ns.char.lastPage and M.scroll:IsShown())
local selected
local trigger=U.Cycle(M.body,{{value=1,label="First"},{value=2,label="Second"}},1,220,function(v) selected=v end)
trigger:Fire("OnClick")
local page=U.choiceWindow
assert(page.w<600 and page.h<250 and not M.scroll:IsShown())
page.content._frames["Button:BackdropTemplate:action:choice"][2]:Fire("OnClick")
assert(selected==2 and M.scroll:IsShown() and page.viewport.hidden)
print(count.." journal renders, eight tabs, eight settings sections, Help, Back, Open bags and embedded review")
