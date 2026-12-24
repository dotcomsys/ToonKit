local addonName, ns = ...
-- Independent of the journal and optional details panel. The sibling
-- TotemCast strip owns all protected actions and their visible icons.
local H,U={expanded=false},ns.UI
ns.TotemHUD=H
local elements={Earth={.83,.64,.30},Fire={1,.37,.18},Water={.18,.73,1},Air={.65,.94,.82}}
local function fill(parent,layer,r,g,b,a)
    local t=parent:CreateTexture(nil,layer)
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
local function label(parent,font)
    local l=parent:CreateFontString(nil,"OVERLAY",font)
    l:SetShadowOffset(1,-1);l:SetShadowColor(0,0,0,1)
    l:SetWordWrap(false);l:SetMaxLines(1)
    return l
end
-- Share element stripes and priority rims across both HUD sizes.
function H.Icon(parent,size)
    local b=CreateFrame("Frame",nil,parent)
    b:SetSize(size,size);b:EnableMouse(false)
    local back=fill(b,"BACKGROUND",.035,.025,.016,.98)
    back:SetPoint("TOPLEFT",-1,1);back:SetPoint("BOTTOMRIGHT",1,-1)
    b.rim=fill(b,"BORDER",.56,.43,.27);b.rim:SetAllPoints()
    b.art=b:CreateTexture(nil,"ARTWORK")
    b.art:SetPoint("TOPLEFT",2,-2);b.art:SetPoint("BOTTOMRIGHT",-2,2)
    b.art:SetTexCoord(.075,.925,.075,.925)
    b.line=fill(b,"OVERLAY",1,1,1)
    b.line:SetPoint("BOTTOMLEFT",2,1);b.line:SetPoint("BOTTOMRIGHT",-2,1);b.line:SetHeight(2)
    return b
end
function H.SetIcon(b,entry,primary)
    b.entry=entry
    if not entry then b:Hide();return end
    local color=elements[entry.slot] or elements.Water
    if primary then b.rim:SetColorTexture(1,.81,.33,1)
    else b.rim:SetColorTexture(.32,.27,.21,1) end
    b.line:SetColorTexture(color[1],color[2],color[3],1)
    b.art:SetTexture(ns.Safe((ns.API.Call("C_Spell","GetSpellTexture",entry.id))) or 134400)
    b:Show()
end
local function stop()
    local f=H.frame
    if not f or not f.moving then return end
    f:StopMovingOrSizing();f.moving=nil
    local point,_,relative,x,y=f:GetPoint(1)
    if point and relative and x and y then
        ns.db.settings.positions.totemHUD={point=point,relative=relative,x=x,y=y}
    end
end
local function drag(b)
    b:EnableMouse(true);b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart",function()
        if not ns.db.settings.locked and not InCombatLockdown() then
            H.frame:StartMoving();H.frame.moving=true
            if H.live then ns.TotemGuide.Refresh() end
        end
    end)
    b:SetScript("OnDragStop",function()
        stop()
        if H.live then ns.TotemGuide.Refresh() end
    end)
end
local function place(f)
    f:ClearAllPoints()
    local p=ns.db.settings.positions.totemHUD
    if p then f:SetPoint(p.point,UIParent,p.relative,p.x,p.y)
    else f:SetPoint("BOTTOM",UIParent,"BOTTOM",0,math.max(280,math.floor(UIParent:GetHeight()*.315))) end
end
local function control(f,y)
    local b=CreateFrame("Button",nil,f)
    b:SetPoint("TOPRIGHT",-3,y);b:SetSize(55,19)
    b.text=label(b,"GameFontNormalSmall");b.text:SetPoint("CENTER")
    local bg=fill(b,"BACKGROUND",.065,.05,.04,.87);bg:SetAllPoints()
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
    return b
end
local function create()
    local f=CreateFrame("Frame",nil,UIParent)
    f:Hide();H.frame=f;f:SetSize(222,67)
    f:SetMovable(true);f:SetClampedToScreen(true);f:SetFrameStrata("MEDIUM")
    f:SetClampRectInsets(-170,137,0,-36)
    place(f);drag(f)
    f:SetScript("OnHide",stop)
    local shade=fill(f,"BACKGROUND",.035,.026,.018,.73)
    shade:SetAllPoints()
    local trim=fill(f,"BORDER",.78,.59,.27,.72)
    trim:SetPoint("TOPLEFT");trim:SetPoint("TOPRIGHT");trim:SetHeight(1)
    f.context=label(f,"GameFontHighlightSmall")
    f.context:SetPoint("TOP",0,-5);f.context:SetWidth(210)
    f.empty=label(f,"GameFontNormalSmall");f.empty:SetPoint("LEFT",7,-9);f.empty:SetWidth(150)
    f.icons={}
    for i=1,4 do
        local icon=H.Icon(f,i==1 and 40 or 34)
        f.icons[i]=icon;drag(icon)
    end
    f.role=control(f,-22);f.detail=control(f,-43)
    f.role:SetScript("OnClick",function()
        if H.live then ns.TotemGuide.CycleRole() end
    end)
    f.detail:SetScript("OnClick",function()
        if H.positioning then H.EndDemo()
        elseif H.live then
            H.expanded=not H.expanded
            ns.TotemGuide.Refresh()
        end
    end)
    U.Tooltip(f.role,"Totem role",{"Click to cycle through Auto, DPS and Healing.","Auto uses your assigned role or build."})
    return f
end
local function show(f,rows,caption,context)
    f.context:SetText(U.DisplayText(H.positioning and "Drag to position totems" or caption))
    f.empty:SetShown(#rows==0);f.empty:SetText("Check spellbook")
    f.role.text:SetText(H.positioning and not H.live and "Demo" or f.roleName)
    f.detail.text:SetText(H.positioning and "Done" or H.expanded and "Less" or "Details")
    f.detail.text:SetTextColor(.94,.9,.77)
    f:SetFrameStrata(H.positioning and "DIALOG" or "MEDIUM")
    U.Tooltip(f.detail,H.positioning and "Finish positioning" or "Totem details",
        {H.positioning and "Drag the title or icons. Your HUD position is saved." or "Toggle the full advice and unit health window."})
    U.Tooltip(f,"Shaman totems",{context,"Drag the title outside combat to move the HUD."})
    local x=5+math.floor((4-#rows)*18.5)
    for i,b in ipairs(f.icons) do
        local entry=rows[i]
        H.SetIcon(b,entry,i==1)
        if entry then
            b:ClearAllPoints();b:SetPoint("LEFT",f,"LEFT",x,-9)
            x=x+(i==1 and 43 or 37)
            local tip={entry.slot.." totem"..(i==1 and "  -  First priority" or ""),entry.reason or "","Display only"}
            if entry.tip and entry.tip~=entry.reason then tip[#tip+1]=entry.tip end
            U.Tooltip(b,entry.name,tip)
        end
    end
    f:Show()
end
function H.Draw(panel,rows,role,automatic,caption,context)
    local f=H.frame or create()
    H.live=true
    local short=role=="Healing" and "Heal" or role
    f.roleName=automatic and (role=="Party" and "Auto" or "Auto "..short) or short
    show(f,rows,caption,context)
    ns.ActiveTotems.Show(f)
    if ns.TotemCast.Draw(f,rows) then
        -- Nothing can appear behind a fixed button with a different icon.
        for _,icon in ipairs(f.icons) do icon:Hide() end
        f.empty:Hide()
    end
    panel:SetShown(H.expanded)
    ns.TotemBadges.Draw(panel)
end
function H.Hide()
    H.live=false
    ns.ActiveTotems.Hide()
    local hidden=ns.TotemCast.Hide()
    if H.frame and not H.positioning then
        if hidden then H.frame:Hide()
        else H.frame.context:SetText("Closing after combat") end
    end
    ns.TotemBadges.Hide()
end
local generation=0
function H.EndDemo()
    if not H.positioning then return end
    stop();generation=generation+1;H.positioning=false
    if H.frame then H.frame:SetFrameStrata("MEDIUM");H.frame:Hide() end
    if H.live then ns.TotemGuide.Refresh() end
end
function H.PositionDemo(reset)
    if not ns.db or ns.State.class~="SHAMAN" then ns.Message("The totem HUD is for Shamans.");return end
    if InCombatLockdown() then ns.Message("Position the totem HUD after combat.");return end
    if ns.db.settings.locked then ns.Message("Unlock ToonKit windows before positioning the HUD.");return end
    local f=H.frame or create()
    if reset then ns.db.settings.positions.totemHUD=nil;place(f) end
    generation=generation+1
    local serial=generation
    H.positioning=true
    ns.TotemGuide.Restore()
    if not H.live then
        local sample={}
        for _,key in ipairs({"strength","wind","stream","searing"}) do
            local spell=ns.TotemPlans.spells[key]
            sample[#sample+1]={slot=spell[1],name=spell[2],id=spell[4],reason="Position preview only"}
        end
        show(f,sample,"","Sample icons for positioning. Live advice appears in party dungeons.")
    end
    C_Timer.After(20,function() if serial==generation then H.EndDemo() end end)
end
ns.On("PLAYER_REGEN_DISABLED",function() stop();H.EndDemo() end)
ns.On("PLAYER_LEAVING_WORLD",H.EndDemo)
ns.On("PLAYER_ENTERING_WORLD",H.EndDemo)
