local addonName, ns = ...
-- One Blizzard secure spell action per learned totem. Buttons are siblings
-- of the movable HUD. No attribute, placement or visibility changes to
-- the secure strip in combat. Live advice then moves only the highlights.
-- https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_FrameXML/SecureTemplates.lua
local C,H={buttons={}},ns.TotemHUD
ns.TotemCast=C
local order={"strength","skin","tremor","earthbind","stream","spring","poison","disease","fireRes",
    "wind","grace","natureRes","grounding","searing","magma","frostRes"}
local index={}
for _,key in ipairs(order) do
    local spell=ns.TotemPlans.spells[key]
    for i=4,#spell do index[spell[i]]=key end
end
local function rank(spell,bank)
    for i=#spell,4,-1 do
        if ns.Safe((ns.API.Call("C_SpellBook","IsSpellKnown",spell[i],bank)))==true then return spell[i] end
    end
end
local function describe(b)
    local e=b.entry
    if not e then return end
    GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
    if GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(e.id) else GameTooltip:SetText(e.name) end
    GameTooltip:AddLine(e.slot.."  -  Left-click to cast",1,.85,.45,true)
    if b.up then GameTooltip:AddLine("Active on the ground",.40,1,.64,true) end
    if b.pick then
        GameTooltip:AddLine("Priority "..b.priority.."  -  "..b.pick.reason,1,.84,.33,true)
        if b.pick.tip then GameTooltip:AddLine(b.pick.tip,.84,.86,.93,true) end
    end
    GameTooltip:Show()
end
local function newButton(key)
    local b=CreateFrame("Button",nil,C.root,"SecureActionButtonTemplate")
    C.buttons[key]=b
    b:Hide()
    b:RegisterForClicks("LeftButtonUp")
    b:SetAttribute("useOnKeyDown",false)
    b.face=H.Icon(b,30)
    b.face:SetPoint("CENTER")
    b.face:EnableMouse(false)
    b.number=b.face:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    b.number:SetPoint("TOPLEFT",2,0);b.number:SetShadowOffset(1,-1);b.number:SetShadowColor(0,0,0,1)
    b.marker=b.face:CreateTexture(nil,"OVERLAY")
    b.marker:SetPoint("BOTTOMRIGHT",1,-1);b.marker:SetSize(15,15)
    b.marker:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.marker:SetVertexColor(.28,1,.46,1)
    local over=b.face:CreateTexture(nil,"OVERLAY")
    over:SetAllPoints();over:SetColorTexture(1,.9,.62,.19);over:Hide()
    b:SetScript("OnEnter",function(self)
        C.hovered=self;over:Show();describe(self)
    end)
    b:SetScript("OnLeave",function(self)
        if C.hovered==self then C.hovered=nil end
        over:Hide();GameTooltip:Hide()
        if C.pending and not InCombatLockdown() then ns.After("totemPointer",ns.TotemGuide.Refresh,.08) end
    end)
    return b
end
local function paint()
    for key,b in pairs(C.buttons) do
        if b.entry then
            local n=b.priority
            local rim=b.face.rim
            if n==1 then rim:SetColorTexture(1,.83,.25,1)
            elseif n then rim:SetColorTexture(.97,.65,.24,1)
            else rim:SetColorTexture(.34,.29,.22,1) end
            b.number:SetText(n and tostring(n) or "")
            b.face.art:SetVertexColor(n and 1 or .69,n and 1 or .69,n and 1 or .69)
            b.marker:SetAlpha(b.up and 1 or 0)
        end
    end
end
function C.UpdateActive()
    if not C.active then return end
    for _,b in pairs(C.buttons) do
        b.up=b.entry and ns.ActiveTotems.Matches(b.entry.id) or false
    end
    paint()
end
local function priorities(rows)
    for _,b in pairs(C.buttons) do b.priority,b.pick=nil,nil end
    for i,entry in ipairs(rows) do
        local b=C.buttons[index[entry.id]]
        if b and b.entry then b.priority,b.pick=i,entry end
    end
    paint()
end
local function defer()
    ns.OutOfCombat("totemCast",function()
        if not H.live or ns.TotemGuide.IsDismissed() then H.Hide()
        else ns.TotemGuide.Refresh() end
    end)
end
local function unbind(b)
    b:Hide();b:SetAttribute("type1",nil);b:SetAttribute("spell1",nil)
    b.entry,b.priority,b.pick,b.up=nil,nil,nil,nil
end
function C.Hide()
    if not C.active then return true end
    if InCombatLockdown() then defer();return false end
    C.active=false;C.pending=nil;C.hovered=nil;C.layout=nil
    C.root:Hide()
    for _,b in pairs(C.buttons) do if b.entry then unbind(b) end end
    return true
end
local function bind(key,id,size,x,y)
    local b=C.buttons[key] or newButton(key)
    local spell=ns.TotemPlans.spells[key]
    if not b.entry or b.entry.id~=id then
        b:SetAttribute("spell1",id);b:SetAttribute("type1","spell")
        b.entry={id=id,slot=spell[1],name=spell[2]}
        H.SetIcon(b.face,b.entry,false)
    end
    b:SetSize(size,size);b.face:SetSize(size,size)
    b:ClearAllPoints();b:SetPoint("LEFT",C.root,"LEFT",x,y)
    b:Show()
end
local function sync(f,rows)
    local bank=Enum and Enum.SpellBookSpellBank and ns.Safe(Enum.SpellBookSpellBank.Player)
    if type(bank)~="number" then C.Hide();return false end
    local learned,main,signature={},{},{}
    for _,key in ipairs(order) do
        local id=rank(ns.TotemPlans.spells[key],bank)
        learned[key]=id
        signature[#signature+1]=id or 0
    end
    local names={}
    for i,entry in ipairs(rows) do
        local key=index[entry.id]
        -- A recommendation is never authority to bind a spell. Resolve it
        -- against a second positive spellbook check, including its rank.
        if not key or learned[key]~=entry.id then C.Hide();return false end
        main[key]=true;names[i]=key;signature[#signature+1]=entry.id
    end
    local point,_,relative,x,y=f:GetPoint(1)
    if not point or not relative or not x or not y then C.Hide();return false end
    local layout=table.concat(signature,"/")..point..relative.."/"..x.."/"..y
    if layout==C.layout then C.pending=nil;return true end
    -- Never move a spell out from underneath a pointer between mouse down
    -- and release. The existing buttons can still show the new priorities.
    if C.active and C.hovered then C.pending=true;return true end
    C.pending=nil
    if not C.root then
        C.root=CreateFrame("Frame",nil,UIParent)
        C.root:Hide();C.root:SetFrameStrata("MEDIUM")
        C.root:SetFrameLevel(f:GetFrameLevel()+5)
        C.root:SetClampedToScreen(true);C.root:SetClampRectInsets(-170,137,0,-36)
        C.root:EnableMouse(false)
    end
    C.root:SetSize(f:GetWidth(),f:GetHeight())
    C.root:ClearAllPoints();C.root:SetPoint(point,UIParent,relative,x,y)
    for key,b in pairs(C.buttons) do if b.entry and not learned[key] then unbind(b) end end
    local start=5+math.floor((4-#names)*18.5)
    for i,key in ipairs(names) do
        bind(key,learned[key],i==1 and 40 or 34,start,-9)
        start=start+(i==1 and 43 or 37)
    end
    -- Reserve wings grouped by element. A counter which becomes relevant
    -- mid-fight is already bound, even if another spell led at pull time.
    local counts={}
    for _,key in ipairs(order) do
        if learned[key] and not main[key] then
            local slot=ns.TotemPlans.spells[key][1]
            local n=counts[slot] or 0
            local left=slot=="Earth" or slot=="Water"
            local upper=slot=="Earth" or slot=="Air"
            bind(key,learned[key],30,left and -34-n*33 or f:GetWidth()+4+n*33,upper and 16.5 or -16.5)
            counts[slot]=n+1
        end
    end
    C.active=true;C.layout=layout
    C.UpdateActive();C.root:Show()
    return true
end
function C.Draw(f,rows)
    local enable=ns.db.settings.totemClick~=false and not H.positioning and not f.moving
        and type(SecureActionButton_OnClick)=="function" and type(InCombatLockdown)=="function"
    if not enable or #rows==0 then
        if C.Hide() then return false end
    elseif InCombatLockdown() then
        defer()
    elseif not sync(f,rows) then return false end
    if C.active then priorities(rows);return true end
    return false
end
