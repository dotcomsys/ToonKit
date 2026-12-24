local addonName, ns = ...
-- Project native rectangles onto UIParent. No protected frame is changed,
-- hooked or used as a layout dependency, even during roster changes.
local B,H={badges={}},ns.TotemHUD
ns.TotemBadges=B
local units={"target","boss1","boss2","boss3","boss4","boss5","player","party1","party2","party3","party4"}
local function read(fn,...)
    if type(fn)~="function" then return nil end
    local ok,value=pcall(fn,...)
    if ok then return ns.Safe(value) end
end
local function inspect(frame,expected)
    if frame.IsForbidden and frame:IsForbidden() then return end
    if read(frame.IsVisible,frame)~=true then return end
    local unit
    for _,key in ipairs({"displayedUnit","unit","unitToken"}) do
        local value=frame[key]
        if issecretvalue and issecretvalue(value) then return end
        if type(value)=="string" and value~="" then unit=value;break end
    end
    -- Only fixed named frames have an unambiguous default token.
    if expected and unit and unit~=expected then return end
    unit=unit or expected
    if not unit or not (unit=="target" or unit=="player" or unit:match("^boss[1-5]$") or unit:match("^party[1-4]$")) then return end
    local ratio,scale=read(frame.GetEffectiveScale,frame),read(UIParent.GetEffectiveScale,UIParent)
    if type(ratio)~="number" or type(scale)~="number" or scale<=0 then return end
    ratio=ratio/scale
    local l,r,b,t=read(frame.GetLeft,frame),read(frame.GetRight,frame),read(frame.GetBottom,frame),read(frame.GetTop,frame)
    if type(l)~="number" or type(r)~="number" or type(t)~="number" or type(b)~="number" then return end
    if r<=l or t<=b or ratio<=0 then return end
    return unit,{l=l*ratio,r=r*ratio,t=t*ratio,b=b*ratio}
end
local function child(object,key)
    if not ns.Safe(object) then return nil end
    local ok,value=pcall(function() return object[key] end)
    if ok then return ns.Safe(value) end
end
local function nativeFrames()
    local anchors,occupied={},{}
    local function add(frame,expected)
        if not ns.Safe(frame) then return end
        local ok,token,rect=pcall(inspect,frame,expected)
        if ok and token and not anchors[token] then
            anchors[token]=rect;occupied[#occupied+1]=rect
        end
    end
    add(PlayerFrame,"player")
    add(TargetFrame,"target")
    local bosses=child(BossTargetFrameContainer,"BossTargetFrames")
    local compact=child(CompactPartyFrame,"memberUnitFrames")
    for i=1,5 do
        add(child(bosses,i) or _G["Boss"..i.."TargetFrame"],"boss"..i)
        -- Compact frames may be sorted. Never infer identity by slot.
        add(child(compact,i) or _G["CompactPartyFrameMember"..i])
    end
    for i=1,4 do
        local party=child(PartyFrame,"MemberFrame"..i) or read(child(PartyFrame,"GetPartyMemberFrame"),PartyFrame,i)
        add(party or _G["PartyMemberFrame"..i])
    end
    return anchors,occupied
end
local function badge(unit)
    local f=CreateFrame("Frame",nil,UIParent)
    f:EnableMouse(false);f:SetFrameStrata("MEDIUM");f:SetFrameLevel(18)
    f.icons={}
    for i=1,4 do f.icons[i]=H.Icon(f,20) end
    f.caption=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    f.caption:SetShadowOffset(1,-1);f.caption:SetShadowColor(0,0,0,1)
    f.caption:SetPoint("LEFT");f.caption:SetJustifyH("RIGHT");f.caption:SetWordWrap(false)
    f.shade=f:CreateTexture(nil,"BACKGROUND");f.shade:SetAllPoints()
    f.shade:SetColorTexture(.035,.026,.018,.83)
    B.badges[unit]=f
    return f
end
local function beside(f,rect,width,occupied,leftFirst,height,below)
    if not rect then return false end
    height=height or 22
    local function try(x,y)
        if x<2 or x+width>UIParent:GetWidth()-2 or y<2 or y+height>UIParent:GetHeight()-2 then return false end
        for _,r in ipairs(occupied) do
            if x<r.r+1 and x+width>r.l-1 and y<r.t+1 and y+height>r.b-1 then return false end
        end
        occupied[#occupied+1]={l=x,r=x+width,b=y,t=y+height}
        f:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",x,y)
        return true
    end
    local l,r,y=rect.l-width-5,rect.r+5,(rect.b+rect.t-height)*.5
    local center=(rect.l+rect.r-width)*.5
    if below and try(center,rect.b-height-5) then return true end
    return try(leftFirst and l or r,y) or try(leftFirst and r or l,y)
        or try(center,rect.b-height-5) or try(center,rect.t+5)
end
-- Share the same coordinate conversion and collision checks with class cooldowns.
local playerStrip,playerRect
function B.PlacePlayer(frame,width,height)
    playerStrip,playerRect=nil,nil
    local anchors,occupied=nativeFrames()
    if not anchors.player then return false end
    frame:ClearAllPoints()
    if not beside(frame,anchors.player,width,occupied,true,height,true) then return false end
    playerStrip,playerRect=frame,occupied[#occupied]
    -- Account for a newly placed strip on the very first badge layout.
    frame:Show()
    if H.live then B.Draw(ns.TotemGuide.frame) end
    return true
end
function B.Hide()
    for _,f in pairs(B.badges) do f:Hide() end
end
function B.Draw(panel)
    B.Hide()
    if not H.live or not panel or ns.db.settings.totemUnits==false then return end
    local rows=panel.unitRows
    local anchors,occupied=nativeFrames()
    if playerRect and playerStrip:IsShown() then occupied[#occupied+1]=playerRect end
    local offset=ns.ActiveTotems and ns.ActiveTotems.offset or 0
    local function display(unit,row,mirror)
        if not row or not row:IsShown() or row.state=="Dead" or row.state=="Offline" then return end
        local actions=row.actions or {}
        local warning=not row.enemy and (row.mask~=0 or row.state=="Hurt") and row.status
        if #actions==0 and not warning then return end
        local f=B.badges[unit] or badge(unit)
        f:ClearAllPoints()
        local showText=warning and (#actions==0 or row.mask~=0)
        local note=showText and warning or ""
        f.caption:SetText(note)
        local w=showText and math.ceil(f.caption:GetUnboundedStringWidth())+8 or 0
        local width=w+#actions*23+2
        f.attached=beside(f,anchors[unit],width,occupied,unit:match("^boss") or unit=="player")
        if not f.attached then
            if mirror then return end
            -- Name the unit explicitly if its rectangle or token is private.
            f.caption:SetText(row.fullName..(showText and " - "..note or ""))
            w=math.min(172,math.ceil(f.caption:GetUnboundedStringWidth())+8)
            width=w+#actions*23+2
            f:SetPoint("TOP",H.frame,"BOTTOM",0,-3-offset)
            offset=offset+25
        end
        f.caption:SetWidth(math.max(1,w-4))
        f.caption:SetTextColor(1,.87,.53)
        f.caption:SetShown(w>0)
        f.shade:SetShown(w>0)
        for i,b in ipairs(f.icons) do
            H.SetIcon(b,actions[i],i==1)
            b:ClearAllPoints();b:SetPoint("LEFT",f,"LEFT",w+2+(i-1)*23,0)
        end
        f:SetSize(width,22);f:Show()
    end
    for _,unit in ipairs(units) do
        local row=rows[unit]
        display(unit,row)
        -- A targeted boss has two real frames but only one detail row.
        if row and row:IsShown() and row.enemy and row.selected and unit~="target" then
            display("target",row,true)
        end
    end
end
-- Re-evaluate after the native layout settles. Never scan on every tick.
local function settled()
    if H.live then B.Draw(ns.TotemGuide.frame) end
end
local function layout()
    if H.live and ns.db.settings.totemUnits~=false then
        ns.After("totemNativePlacement",settled,.12)
    end
end
for _,event in ipairs({"GROUP_ROSTER_UPDATE","PLAYER_TARGET_CHANGED","INSTANCE_ENCOUNTER_ENGAGE_UNIT",
    "PLAYER_ENTERING_WORLD","EDIT_MODE_LAYOUTS_UPDATED","DISPLAY_SIZE_CHANGED","UI_SCALE_CHANGED",
    "PLAYER_REGEN_ENABLED","UNIT_PET"}) do
    ns.On(event,layout)
end
ns.On("CVAR_UPDATE",function(key)
    key=ns.Safe(key)
    if type(key)=="string" and key:lower():find("party",1,true) then layout() end
end)
