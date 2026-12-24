-- Shared frame harness for journal and objective tracker regressions.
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
return methods
