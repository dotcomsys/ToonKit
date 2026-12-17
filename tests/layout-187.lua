-- Exercise the production sizing, typography, action and page controls.
local ns=dofile("tests/load.lua")
local M,U=ns.Main,ns.UI
local settings=ns.db.settings
local noop=function() end
local function tab(n,scale)
    local text={SetWordWrap=noop,SetWidth=function(self,x) self.w=x end,
        GetStringHeight=function() return math.ceil(14*scale) end,
        GetUnboundedStringWidth=function() return n*scale end}
    return {text=text,ClearAllPoints=noop,SetPoint=function(self,_,x,y) self.x,self.y=x,y end,
        SetSize=function(self,w,h) self.w,self.h=w,h end,SetHeight=function(self,h)self.h=h end}
end
local passes=0
for _,mode in ipairs({{3840,2160},{2560,1440},{1920,1080},{1600,900},{1280,720}}) do
    for _,ui in ipairs({.8,1,1.15}) do
        UIParent={GetWidth=function()return mode[1]/ui end,GetHeight=function()return mode[2]/ui end}
        for _,scale in ipairs({.65,1,1.15,1.5}) do
            settings.windowScales.main=scale
            for _,fonts in ipairs({.85,1,1.3}) do
                local f={nav={},help=tab(42,fonts),bags=tab(90,fonts),preferenceKey="main",
                    GetWidth=function(s)return s.w end,GetHeight=function(s)return s.h end,SetScale=function(s,v)s.s=v end}
                for _,n in ipairs({51,63,37,43,72,46,86,51}) do f.nav[#f.nav+1]=tab(n,fonts) end
                f.w,f.h=M.JournalSize(f)
                U.Fit(f)
                assert(f.w*f.s+23.99<=UIParent:GetWidth() and f.h*f.s+23.99<=UIParent:GetHeight())
                local height=M.LayoutJournalTabs(f,f.w)
                local row={}
                for _,b in ipairs(f.nav) do
                    assert(b.x>=(row[b.y] or 14) and b.x+b.w<=f.w-225)
                    assert(b.text.w>=b.text:GetUnboundedStringWidth() and -b.y+b.h<=48+height)
                    row[b.y]=b.x+b.w+6
                end
                assert(f.bags.x+f.bags.w<=f.w and f.h-height>490)
                assert(f.bags.text.w>=f.bags.text:GetUnboundedStringWidth(),"Open bags clipped")
                passes=passes+1
            end
        end
    end
end
assert(settings.partyQuestSync==false and settings.questTrackerScroll==false)
settings.rememberPage=false
for name in pairs(ns.Preferences.choices.startPage) do
    settings.startPage=name
    M.StartPage()
    assert(M.tab==name or M.sub==name)
end
local calls={}
local function stub()return setmetatable({},{__index=function(_,key)return function()calls[key]=true end end}) end
local text=stub()
text.GetFont=function()return "mock",12 end
text.GetStringHeight=function()return 39 end
local b=stub()
b.CreateTexture=stub;b.GetFontString=function()return text end
b.GetWidth=function()return 100 end;b.GetHeight=function()return b.h end
b.SetHeight=function(_,v)b.h=v end
b.SetSize=function(_,_,v)b.h=v end
b.SetScript=function(_,key,fn)b[key]=fn end
b.captionFitting,b.journalSkin,b.captionHooks,b.menuArrow=false,false,false,false
U.New=function()return b end
M.y=0;M.body={}
local clicked
M.Action("View the next objective",function()clicked=true end,100)
assert(calls.SetBackdrop and calls.SetPushedTexture and calls.SetDisabledTexture and calls.SetHighlightTexture)
assert(b.h>=49 and -M.y>b.h)
b.OnClick();assert(clicked)
U.main={GetWidth=function() return 1040 end,GetHeight=function() return 610 end,GetEffectiveScale=function() return 1.15 end}
ns.EquipmentView.job={pending={[240]=true},profile={fallback=true},unknownSlots={[240]=true}}
ns.Main.reagentRecord={itemID=2589}
ns.PartyQuests.status={id=800,units=2}
local summary=table.concat(U.ReviewSummary()," ")
assert(summary:find("1040 x 610") and summary:find("waiting 1") and summary:find("native lines unavailable") and summary:find("2589"))
print("Journal fit, navigation, remembered pages and wrapped actions",passes)
