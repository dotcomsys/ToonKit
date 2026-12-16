local ns=dofile("tests/load.lua")
local E,X,P=ns.ExperienceDisplay,ns.Experience,ns.Preferences
local s=ns.db.settings
assert(s.xpProgress==false and s.xpProgressWidth==230 and s.xpProgressOffset==110)
local combat=false
function InCombatLockdown() return combat end
local noop=function() end
GameFontHighlightSmall={GetFont=function() return "font",11,"" end}
local frame={}
function frame:CreateTexture() return CreateFrame("texture") end
function frame:CreateFontString() return CreateFrame("font") end
function frame:SetText(text) self.text=text end
function frame:SetMinMaxValues(low,high) self.low,self.high=low,high end
function frame:SetValue(value) self.value=value end
function frame:GetStringHeight() return self.size or 13 end
function frame:SetFont(_,size) self.size=size end
function frame:SetPoint(anchor,other,_,x,y) self.anchor,self.other,self.y=anchor,other,y end
function frame:Show() self.shown=true end
function frame:Hide() self.shown=false end
function frame:IsVisible() return self.shown end
function CreateFrame(kind)
    return setmetatable({kind=kind},{__index=function(_,k)
        return frame[k] or ((k:match("^Set") or k=="ClearAllPoints" or k=="EnableMouse" or k=="HookScript" or k=="HasScript") and noop or nil)
    end})
end
X.xp,X.maximum,X.level,ns.State.level=250,1000,45,45
E.UpdateProgress()
assert(not E.standalone)
-- Simulate loading saved values from a build before the standalone bar was removed.
s.xpProgress,s.xpProgressWidth,s.xpProgressOffset=true,312,173
s.xpDisplay,s.xpBarText=false,false
ns.LoadStore();P.Normalize()
E.UpdateProgress()
local bar=E.standalone
assert(bar and bar.kind=="StatusBar" and bar.shown and bar.width==312 and bar.y==173)
assert(bar.value==250 and bar.high==1000 and bar.label.text:find("25.0%%"))
assert(not E.progress)
MainMenuExpBar=CreateFrame("native")
MainMenuExpBar:Show();s.xpBarText=true
E.UpdateProgress()
assert(E.progress.shown and E.progress.bar==MainMenuExpBar and bar.shown)
s.xpProgress=false;E.UpdateProgress()
assert(not bar.shown and E.progress.shown)
s.xpProgress=true;s.xpProgressValues=false;s.xpProgressPercent=false
E.UpdateProgress()
assert(not E.progress.shown and bar.label.text=="XP")
s.barHideCombat=true;combat=true;E.UpdateProgress();assert(not bar.shown)
combat=false;s.xpProgressOffset=999;s.xpProgressWidth=-1
P.Normalize();E.UpdateProgress()
assert(bar.shown and bar.width==230 and bar.y==110)
X.maximum=0;E.UpdateProgress();assert(not bar.shown)
X.maximum=1000;ns.State.level=ns.Rules.Cap();E.UpdateProgress()
assert(not bar.shown)
print("Optional XP bar preserves prior preferences and coexists with native text")
