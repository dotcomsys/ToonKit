-- Exercise the actual journal, tab callbacks, pooled controls and page
-- renderers. Font metrics are deliberately approximate, not client evidence.
local ns=dofile("tests/load.lua")
local U,M,S=ns.UI,ns.Main,ns.State
local function noop() end
local methods={}
local meta={__index=function(_,key)
    if methods[key] then return methods[key] end
    if key:match("^%u") then return noop end
end}
function CreateFrame(kind,_,parent)
    return setmetatable({kind=kind,parent=parent,points={},scripts={},size=13},meta)
end
function methods:CreateTexture() return CreateFrame("Texture",nil,self) end
function methods:CreateFontString(_,_,font)
    local text=CreateFrame("FontString",nil,self)
    text.size=font and font:find("Large") and 16 or 13
    return text
end
function methods:GetFontString()
    self.caption=self.caption or self:CreateFontString()
    return self.caption
end
function methods:GetFont() return "test",self.size end
function methods:SetFont(_,size) self.size=size end
function methods:GetFrameLevel() return self.level or 1 end
function methods:GetParent() return self.parent end
function methods:SetParent(p) self.parent=p end
function methods:SetText(s)
    self.value=tostring(s or "")
    if self.kind=="Button" then self:GetFontString():SetText(s) end
end
function methods:GetText() return self.value or "" end
function methods:GetUnboundedStringWidth() return #self:GetText():gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")*self.size*.56 end
methods.GetStringWidth=methods.GetUnboundedStringWidth
function methods:GetStringHeight()
    local lines=0
    for line in (self:GetText().."\n"):gmatch("(.-)\n") do
        lines=lines+math.max(1,self.w and self.w>0 and math.ceil(#line*self.size*.56/self.w) or 1)
    end
    return math.ceil((self.size+1)*lines)
end
function methods:SetScript(key,cb) self.scripts[key]=cb end
function methods:GetScript(key) return self.scripts[key] end
function methods:HookScript(key,cb)
    local old=self.scripts[key]
    self.scripts[key]=function(...) if old then old(...) end;cb(...) end
end
function methods:Fire(key,...) if self.scripts[key] then self.scripts[key](self,...) end end
function methods:SetEnabled(v) self.disabled=not v end
function methods:IsShown() return not self.hidden end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:Show() if self.hidden then self.hidden=false;self:Fire("OnShow") end end
function methods:Hide() if not self.hidden then self.hidden=true;self:Fire("OnHide") end end
function methods:SetSize(w,h)
    if self.w~=w or self.h~=h then self.w=w;self.h=h;self:Fire("OnSizeChanged",w,h) end
end
function methods:SetWidth(w) self:SetSize(w,self.h) end
function methods:SetHeight(h) self:SetSize(self.w,h) end
function methods:SetScale(s) self.scale=s end
function methods:GetEffectiveScale() return self.scale or 1 end
function methods:SetVerticalScroll(y) self.scrollY=y end
function methods:GetVerticalScroll() return self.scrollY or 0 end
function methods:ClearAllPoints() self.points={} end
function methods:SetPoint(key,p,a,x,y)
    if type(p)=="number" then x,y,p,a=p,a,nil,nil end
    self.points[key]={key,p or self.parent,a or key,x or 0,y or 0}
end
function methods:GetPoint(n)
    local point=self.points[n==2 and "BOTTOMRIGHT" or "TOPLEFT"]
    if point then return unpack(point) end
end
function methods:GetWidth()
    local a,b=self.points.TOPLEFT,self.points.BOTTOMRIGHT
    return self.w or a and b and self.parent:GetWidth()+b[4]-a[4] or 0
end
function methods:GetHeight()
    local a,b=self.points.TOPLEFT,self.points.BOTTOMRIGHT
    return self.h or a and b and self.parent:GetHeight()+a[5]-b[5] or 0
end
GameFontNormal=CreateFrame("Font")
GameFontNormalLarge=CreateFrame("Font");GameFontNormalLarge.size=16
GameFontHighlight,GameFontDisable=GameFontNormal,GameFontNormal
CreateColor=noop;InCombatLockdown=function() return false end
C_Timer={After=noop}
UIParent=CreateFrame("Frame");UIParent:SetSize(1280,720)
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
assert(#main.nav==10)
local routes={Journey=true,Dungeons=true,Raids=true,Books=true,Equipment=true,Talents=true,
    Farming=true,Professions=true,Auctions=true,Settings=true}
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
local selected
local trigger=U.Cycle(M.body,{{value=1,label="First"},{value=2,label="Second"}},1,220,function(v) selected=v end)
trigger:Fire("OnClick")
local page=U.choiceWindow
assert(page.w<600 and page.h<250 and not M.scroll:IsShown())
page.content._frames["Button:BackdropTemplate:action:choice"][2]:Fire("OnClick")
assert(selected==2 and M.scroll:IsShown() and page.viewport.hidden)
print(count.." journal renders, ten tabs, eight settings sections, Help, Back, Open bags and embedded review")
