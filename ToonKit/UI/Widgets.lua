local addonName, ns = ...
local U={labels={},themes={forever={.105,.085,.06,.88,.80,.66},bronze={.16,.12,.075,.88,.84,.72},slate={.10,.13,.18,.65,.73,.85},umber={.18,.095,.05,.80,.63,.48}},accents={gold={1,.82,.42},copper={1,.66,.39},ivory={.94,.90,.76}}}; ns.UI=U
-- Replace unsupported punctuation only in display text. Never alter player
-- names in storage, quest lookups, route IDs or hyperlink payloads.
local punctuation={
    ["\194\160"]=" ",["\194\176"]=" deg",["\194\183"]="-",["\195\151"]="x",
    ["\226\128\147"]="-",["\226\128\148"]="-",["\226\128\153"]="'",
    ["\226\128\166"]="...",["\226\134\146"]="->",["\226\137\136"]="~",
    ["\226\134\145"]="Up",["\226\134\147"]="Down",
    ["\226\128\152"]="'",["\226\128\156"]='"',["\226\128\157"]='"',
    ["\226\128\162"]="-",["\226\128\186"]="-",["\226\128\185"]="-",
    ["\226\134\144"]="<-",["\226\134\148"]="to",["\226\136\146"]="-",
    ["\226\128\139"]="",["\226\128\175"]=" ",["\226\150\161"]="-",
    ["\226\150\182"]=">",["\226\150\186"]=">",["\226\151\143"]="*",
    ["\226\156\147"]="Done",["\226\156\148"]="Done",["\226\156\151"]="X",
    ["\226\135\146"]="->",["\226\158\156"]="->",["\226\152\133"]="*",
    ["\226\150\160"]="-",["\226\150\175"]="-",["\226\150\184"]=">",
    ["\239\191\189"]="",["\239\184\143"]="",
}
local function plain(text)
    text=text:gsub("[\194\195][\128-\191]",punctuation)
    return (text:gsub("[\226\239][\128-\191][\128-\191]",punctuation))
end
function U.DisplayText(text)
    if type(text)~="string" or not ns.Safe(text) or not text:find("[\194\195\226\239]") then return text end
    if not text:find("|H",1,true) then return plain(text) end
    local parts,start={},1
    while true do
        local a,b=text:find("|H.-|h",start)
        if not a then break end
        parts[#parts+1]=plain(text:sub(start,a-1))
        parts[#parts+1]=text:sub(a,b)
        start=b+1
    end
    parts[#parts+1]=plain(text:sub(start))
    return table.concat(parts)
end
function U.StyleLabel(label)
    local settings=ns.db and ns.db.settings;if not settings then return end
    local fontName=label.baseFont or "GameFontNormal"
    local font=_G[fontName] or GameFontNormal
    label:SetFontObject(font)
    local path,size,flags=font:GetFont()
    if path and size then label:SetFont(path,math.max(size,fontName:find("Small") and 11 or 13)*(settings.textScale or 1),flags) end
    label:SetTextColor(.90,.87,.79,1)
    local accent=U.accents[settings.accent] or U.accents.gold
    if fontName:find("Large") then label:SetTextColor(accent[1],accent[2],accent[3],1) end
end
function U.Restyle()
    for _,label in ipairs(U.labels) do U.StyleLabel(label) end
    for _,frame in ipairs(U.windows or {}) do U.Skin(frame) end
end
-- Render pools keep event-driven redraws from allocating permanent WoW frames.
function U.New(kind,parent,template,role)
    if not parent._managed then return CreateFrame(kind,nil,parent,template) end
    parent._frames=parent._frames or {}; parent._indices=parent._indices or {}
    local key=kind..":"..(template or "")..":"..(role or ""); local i=(parent._indices[key] or 0)+1; parent._indices[key]=i
    parent._frames[key]=parent._frames[key] or {}; local f=parent._frames[key][i]
    if not f then f=CreateFrame(kind,nil,parent,template); f._managed=true; parent._frames[key][i]=f end
    f:ClearAllPoints(); f:SetAlpha(1);if f.UnlockHighlight then f:UnlockHighlight() end;if f.Enable then f:Enable() end; f:SetScript("OnEnter",nil); f:SetScript("OnLeave",nil); f:Show(); return f
end
function U.Release(parent)
    if U.choiceOwner==parent and U.choiceWindow then U.choiceWindow:Hide();U.choiceOwner=nil end
    parent._indices={}; parent._fontIndices={}
    for _,pool in pairs(parent._frames or {}) do for _,f in ipairs(pool) do U.Release(f); f:Hide() end end
    for _,pool in pairs(parent._fonts or {}) do for _,f in ipairs(pool) do f:Hide() end end
end
function U.Label(parent,text,x,y,width,font)
    local label; font=font or "GameFontNormal"
    if parent._managed then
        parent._fonts=parent._fonts or {}; parent._fontIndices=parent._fontIndices or {}
        local i=(parent._fontIndices[font] or 0)+1; parent._fontIndices[font]=i; parent._fonts[font]=parent._fonts[font] or {}
        label=parent._fonts[font][i]
        if not label then label=parent:CreateFontString(nil,"OVERLAY",font); parent._fonts[font][i]=label end
        label:ClearAllPoints(); label:SetHeight(0); label:Show()
    else label=parent:CreateFontString(nil,"OVERLAY",font) end
    if not label.baseFont then U.labels[#U.labels+1]=label end;label.baseFont=font;label:SetAlpha(1);U.StyleLabel(label)
    if label.SetMaxLines then label:SetMaxLines(0) end
    label:SetPoint("TOPLEFT",x,y);label:SetWidth(width or 700);label:SetWordWrap(true)
    if label.SetNonSpaceWrap then label:SetNonSpaceWrap(false) end
    label:SetJustifyH("LEFT");label:SetText(U.DisplayText(text))
    return label
end
-- Fit captions against the actual native font, including later menu caption changes.
function U.FitCaption(button)
    if button.captionFitting or not button.GetFontString then return end
    local text=button:GetFontString();if not text then return end
    button.captionFitting=true
    local path,size,flags=text:GetFont()
    if path and size then
        text:SetFont(path,12*(ns.db and ns.db.settings.textScale or 1),flags)
        text:SetWidth(math.max(20,button:GetWidth()-(button.menuArrow and 34 or 16)));text:SetWordWrap(true)
        if text.SetNonSpaceWrap then text:SetNonSpaceWrap(false) end
        local minimum=type(button.captionMinimum)=="number" and button.captionMinimum or 28
        local height=math.max(minimum,math.ceil(text:GetStringHeight())+10)
        if button:GetHeight()~=height then button:SetHeight(height) end
    end
    button.captionFitting=nil
end
-- The small brass rule stays visible when a different option is hovered.
-- It belongs to the pooled control and is reset on each render.
local function selectionRule(button,selected)
    if selected and not button.rule then
        button.rule=button:CreateTexture(nil,"OVERLAY")
        button.rule:SetPoint("BOTTOMLEFT",6,3);button.rule:SetPoint("BOTTOMRIGHT",-6,3)
        button.rule:SetHeight(2)
    end
    if button.rule then
        local accent=U.accents[ns.db.settings.accent] or U.accents.gold
        button.rule:SetColorTexture(accent[1],accent[2],accent[3],.96)
        button.rule:SetShown(selected)
    end
end

-- Journal actions share the same border, typography and state treatment as
-- the main tabs. Reserve the native red command for a primary action.
local function journalControl(parent,role)
    local button=U.New("Button",parent,"BackdropTemplate",role)
    if not button.journalSkin then
        button.journalSkin=true
        button:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize=8,insets={left=2,right=2,top=2,bottom=2}})
        button:SetNormalFontObject(GameFontNormal)
        button:SetHighlightFontObject(GameFontHighlight)
        button:SetDisabledFontObject(GameFontDisable)
        button:SetPushedTextOffset(1,-1)
        local function inset(r,g,b,a)
            local tex=button:CreateTexture(nil,"ARTWORK")
            tex:SetPoint("TOPLEFT",3,-3);tex:SetPoint("BOTTOMRIGHT",-3,3)
            tex:SetColorTexture(r,g,b,a)
            return tex
        end
        button:SetPushedTexture(inset(.25,.12,.035,.83))
        button:SetDisabledTexture(inset(.025,.016,.008,.6))
        button:SetHighlightTexture(inset(.78,.47,.1,.26),"ADD")
    end
    local settings=ns.db and ns.db.settings or {}
    local theme=U.themes[settings.theme] or U.themes.forever
    button:SetBackdropColor(theme[1]+.05,theme[2]+.025,theme[3],.98)
    button:SetBackdropBorderColor(theme[4]*.75,theme[5]*.62,theme[6]*.43,1)
    return button
end
function U.Button(parent,text,width,callback,role)
    local b=role=="primary" or role=="followNext"
    b=b and U.New("Button",parent,"UIPanelButtonTemplate","action:"..role)
        or journalControl(parent,"action:"..(role or ""))
    if not b.captionHooks then
        b.captionHooks=true
        b:HookScript("OnSizeChanged",U.FitCaption);b:HookScript("OnShow",U.FitCaption)
        if hooksecurefunc then hooksecurefunc(b,"SetText",U.FitCaption) end
    end
    b:SetSize(width or 110,26);b:SetText(U.DisplayText(text))
    b:Enable();b:UnlockHighlight();b:SetAlpha(1)
    U.FitCaption(b);b:SetScript("OnClick",callback); return b
end
function U.IconButton(parent,icon,title,callback,size)
    local b=journalControl(parent,"iconAction");b:SetSize(size or 24,size or 24);b:SetText("");b:SetScript("OnClick",callback)
    b.icon=b.icon or b:CreateTexture(nil,"ARTWORK");b.icon:SetSize((size or 24)-6,(size or 24)-6);b.icon:SetPoint("CENTER")
    if not U.ClientTexture(b.icon,icon) then b.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark") end
    U.Tooltip(b,title);return b
end
function U.Multiline(edit,scroll,minimum)
    if edit.scrollSizing then return end;edit.scrollSizing=true
    scroll:EnableMouseWheel(false)
    edit:EnableMouseWheel(false)
    edit:SetMultiLine(true)
    edit:HookScript("OnTextChanged",function(self)
        local lines=self.GetNumLines and self:GetNumLines() or 1
        local _,size=self:GetFont();size=size or 12
        self:SetHeight(math.max(minimum or 80,lines*(size+2)+20))
    end)
    edit:HookScript("OnCursorChanged",function(_,_,y,_,height)
        if type(y)~="number" then return end
        local offset=math.max(0,-y);local top=scroll:GetVerticalScroll();local viewport=scroll:GetHeight()
        if offset<top then scroll:SetVerticalScroll(offset) elseif offset+(height or 16)>top+viewport then scroll:SetVerticalScroll(math.max(0,offset+(height or 16)-viewport)) end
    end)
end
function U.Edit(parent,width,text,callback)
    local e=U.New("EditBox",parent,"InputBoxTemplate"); e:SetSize(width or 180,24); e:SetAutoFocus(false);e:SetMaxLetters(0)
    if e.placeholder then e.placeholder:SetText("");e.placeholder:Hide() end
    e:SetText(text or "")
    e:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    e:SetScript("OnEditFocusLost",function()
        if ns.Main and ns.Main.pendingRefresh then ns.Main.pendingRefresh=nil;ns.Main.QueueJournalRefresh(.15) end
    end)
    e:SetScript("OnEnterPressed",callback and function(self) local value=self:GetText();self:ClearFocus();callback(value) end or nil)
    return e
end
function U.ResizeSkin(frame)
    if not frame.solid then return end
    -- Leave the outer transparent pixels of the gold frame clear.
    local inset=3
    frame.solid:ClearAllPoints()
    frame.solid:SetPoint("TOPLEFT",frame,"TOPLEFT",inset,-inset)
    frame.solid:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",-inset,inset)
    frame.paper:ClearAllPoints();frame.paper:SetAllPoints(frame.solid)
    local width,height=math.max(1,frame:GetWidth()-inset*2),math.max(1,frame:GetHeight()-inset*2)
    if frame.preferenceKey=="bags" or frame.preferenceKey=="guide" then
        -- Crop the square background proportionally; never repeat marble
        -- veins or use tiled UVs on this independently sized bag surface.
        local x,y=math.min(1,width/height),math.min(1,height/width)
        frame.paper:SetTexCoord((1-x)/2,(1+x)/2,(1-y)/2,(1+y)/2)
    else frame.paper:SetTexCoord(0,width/256,0,height/256) end
end
function U.FinishChrome(frame)
    if not frame.header then return end
    local theme=U.themes[ns.db.settings.theme] or U.themes.forever
    local accent=U.accents[ns.db.settings.accent] or U.accents.gold
    local r,g,b=theme[1],theme[2],theme[3]
    local header=frame.header
    header:SetColorTexture(1,1,1,1)
    header:SetGradient("VERTICAL",CreateColor(r*.72,g*.7,b*.68,1),CreateColor(r*2.5,g*2.25,b*1.85,1))
    if not frame.headerRim then
        frame.headerRim=frame:CreateTexture(nil,"ARTWORK",nil,1)
        frame.headerRim:SetPoint("TOPLEFT",header,"TOPLEFT",0,0)
        frame.headerRim:SetPoint("TOPRIGHT",header,"TOPRIGHT",0,0)
        frame.headerRim:SetHeight(1)
    end
    frame.headerRim:SetColorTexture(accent[1]*.57,accent[2]*.52,accent[3]*.43,.85)
    frame.divider:SetColorTexture(accent[1]*.56,accent[2]*.49,accent[3]*.40,1)
    if frame.title then
        frame.title:SetTextColor(1,.88,.65)
        frame.title:SetShadowColor(0,0,0,1);frame.title:SetShadowOffset(1,-1)
    end
end
function U.Skin(frame)
    if not frame.solid then
        frame.solid=frame:CreateTexture(nil,"BACKGROUND",nil,-8)
        frame.solid:SetColorTexture(.09,.065,.04,1)
        frame.paper=frame:CreateTexture(nil,"BACKGROUND",nil,-7)
        frame.paper:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background")
        frame.paper:SetHorizTile(true);frame.paper:SetVertTile(true);frame.paper:SetVertexColor(.85,.77,.62,1)
        frame:HookScript("OnSizeChanged",U.ResizeSkin)
    end
    local theme=U.themes[ns.db.settings.theme] or U.themes.bronze
    local accent=U.accents[ns.db.settings.accent] or U.accents.gold
    frame.solid:SetColorTexture(theme[1],theme[2],theme[3],1)
    local art=ns.db.settings.theme=="forever" and "Interface\\FrameGeneral\\UI-Background-Marble" or "Interface\\DialogFrame\\UI-DialogBox-Background"
    local compactSurface=frame.preferenceKey=="bags" or frame.preferenceKey=="guide"
    if compactSurface then art="Interface\\DialogFrame\\UI-DialogBox-Background" end
    frame.paper:SetHorizTile(not compactSurface);frame.paper:SetVertTile(not compactSurface)
    if not U.ClientTexture(frame.paper,art) then frame.paper:SetTexture("Interface\\DialogFrame\\UI-DialogBox-Background") end
    frame.paper:SetVertexColor(theme[4],theme[5],theme[6],1)
    frame.paper:SetAlpha(compactSurface and .13 or .24)
    frame:SetBackdrop({edgeFile="Interface\\DialogFrame\\UI-DialogBox-Gold-Border",edgeSize=frame.preferenceKey=="main" and 22 or 16})
    frame:SetBackdropBorderColor(accent[1]*.87,accent[2]*.83,accent[3]*.76,1);frame:SetAlpha(1)
    U.FinishChrome(frame)
    U.ResizeSkin(frame)
end
function U.NavigationButton(parent,text,callback,icon,journalTab)
    local b=journalTab and U.New("Button",parent,"BackdropTemplate","navigation") or journalControl(parent,"navigationOption")
    b:SetSize(150,34)
    if journalTab then
        b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize=8,insets={left=2,right=2,top=2,bottom=2}})
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
    else b:SetText("") end
    b.text=U.Label(b,text,12,-9,132,"GameFontNormal")
    b.text:ClearAllPoints();b.text:SetPoint("LEFT",icon and 33 or 12,0)
    if icon then
        b.icon=b.icon or b:CreateTexture(nil,"OVERLAY");b.icon:SetSize(20,20);b.icon:SetPoint("LEFT",8,0);b.icon:SetTexture(icon)
        b.icon:SetTexCoord(.07,.93,.07,.93);b.icon:Show()
    elseif b.icon then
        b.icon:Hide()
    end
    local function fitNavigation(self)
        local inset=self.icon and self.icon:IsShown() and 42 or 24
        self.text:SetWidth(math.max(20,self:GetWidth()-inset));self.text:SetWordWrap(true)
        local height=math.max(34,self.text:GetStringHeight()+12)
        if self:GetHeight()~=height then self:SetHeight(height) end
    end
    if not journalTab and not b.navigationFit then b.navigationFit=true;b:HookScript("OnSizeChanged",fitNavigation) end
    if not journalTab then fitNavigation(b) end
    b:SetScript("OnClick",callback)
    b.SetSelected=function(self,selected)
        local settings=ns.db.settings
        local theme=U.themes[settings.theme] or U.themes.forever
        local accent=U.accents[settings.accent] or U.accents.gold
        selectionRule(self,selected)
        if journalTab then
            local brightness=selected and 1.9 or .75
            self:SetBackdropColor(theme[1]*brightness,theme[2]*brightness,theme[3]*brightness,1)
            local edge=selected and .88 or .38
            self:SetBackdropBorderColor(accent[1]*edge,accent[2]*edge,accent[3]*edge,1)
            if self.icon then self.icon:SetVertexColor(1,1,1,selected and 1 or .86) end
        else
            if selected then self:LockHighlight() else self:UnlockHighlight() end
        end
        if selected then self.text:SetTextColor(accent[1],accent[2],accent[3])
        else self.text:SetTextColor(.95,.89,.76) end
    end
    b:SetSelected(false);return b
end
function U.Dependency(parent,x1,y1,x2,y2,met)
    local middle=(y1+y2)/2
    local function segment(ax,ay,bx,by)
        local f=U.New("Frame",parent);f:EnableMouse(false);f:SetFrameLevel(parent:GetFrameLevel()+1)
        f:SetPoint("TOPLEFT",math.min(ax,bx),math.max(ay,by));f:SetSize(math.max(2,math.abs(bx-ax)),math.max(2,math.abs(by-ay)))
        f.color=f.color or f:CreateTexture(nil,"ARTWORK");f.color:SetAllPoints();f.color:SetColorTexture(met and .35 or .6,met and .75 or .5,.18,1)
    end
    segment(x1,y1,x1,middle);segment(x1,middle,x2,middle);segment(x2,middle,x2,y2)
end
function U.PreferredScale(frame)
    local scale=(ns.db.settings.windowScales or {})[frame.preferenceKey] or ns.db.settings.scale
    if type(scale)~="number" or scale~=scale or scale<=0 or scale==math.huge then scale=1 end
    return scale
end
function U.Fit(frame)
    if frame.embedded then
        -- Keep child pages at the journal's own text scale. Long reviews
        -- scroll inside its borders instead of obscuring the second tab row.
        local viewport=frame.viewport
        local top=U.main.bodyTop or 94
        viewport:ClearAllPoints()
        viewport:SetPoint("TOP",U.main,"TOP",0,-top)
        viewport:SetSize(frame:GetWidth(),math.max(1,math.min(frame:GetHeight(),U.main:GetHeight()-top-17)))
        viewport:UpdateScrollChildRect()
        viewport:SetVerticalScroll(math.min(viewport:GetVerticalScroll(),math.max(0,frame:GetHeight()-viewport:GetHeight())))
        return
    end
    local scale=U.PreferredScale(frame)
    local width,height=UIParent:GetWidth(),UIParent:GetHeight()
    if width>24 and height>24 and frame:GetWidth()>0 and frame:GetHeight()>0 then
        scale=math.min(scale,(width-24)/frame:GetWidth(),(height-24)/frame:GetHeight())
    end
    frame:SetScale(math.max(.1,scale))
end
-- Window positions belong to the player. Keep this compatibility entry point
-- side-effect free; opening bags must not move or hide the journal.
function U.ArrangePlayWindows() end
function U.FitWindows()
    for _,frame in ipairs(U.windows or {}) do U.Fit(frame) end
    if U.openMenu then U.Fit(U.openMenu) end
    U.ArrangePlayWindows(U.main)
end
function U.RaisePlayWindow(frame)
    if frame.Raise and (not InCombatLockdown() or not frame:IsProtected()) then frame:Raise() end
end
function U.Window(width,height,title,key)
    local playWindow=key=="main" or key=="bags"
    local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate"); f:SetSize(width,height); f:SetPoint("CENTER"); f:SetFrameStrata(playWindow and "HIGH" or "MEDIUM");f:SetFrameLevel(10)
    if playWindow then
        f:SetToplevel(true)
        f:HookScript("OnShow",U.RaisePlayWindow)
    end
    f.preferenceKey=key;U.Skin(f); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton"); f:SetClampedToScreen(true)
    f.header=f:CreateTexture(nil,"ARTWORK");f.header:SetColorTexture(.18,.115,.055,1)
    f.header:SetPoint("TOPLEFT",12,-10);f.header:SetPoint("TOPRIGHT",-12,-10);f.header:SetHeight(32)
    f.divider=f:CreateTexture(nil,"ARTWORK");f.divider:SetColorTexture(.45,.34,.16,1)
    f.divider:SetPoint("TOPLEFT",15,-42);f.divider:SetPoint("TOPRIGHT",-15,-42);f.divider:SetHeight(1)
    f:SetScript("OnDragStart",function(self) if not ns.db.settings.locked then self:StartMoving() end end)
    f:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing(); local point,_,relative,x,y=self:GetPoint()
        ns.db.settings.positions[key]={point=point,relative=relative,x=x,y=y}
    end)
    local p=ns.db.settings.positions[key]
    if p then f:ClearAllPoints(); f:SetPoint(p.point,UIParent,p.relative,p.x,p.y) end
    U.Fit(f)
    U.windows=U.windows or {};U.windows[#U.windows+1]=f
    f.title=U.Label(f,title,22,-18,width-65,"GameFontNormalLarge")
    U.FinishChrome(f)
    f:HookScript("OnSizeChanged",function(self) if self.title then self.title:SetWidth(math.max(1,self:GetWidth()-(self.titleRightInset or 65))) end end)
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-5,-5)
    f.close=close
    local embeddedKeys={inventoryActions=true,makeRoom=true,choiceWorkspace=true,organizer=true,bagDestinations=true,assignGroup=true,itemCompare=true,diagnostics=true,confirmation=true,buildCode=true,encounterNotes=true}
    if U.main and embeddedKeys[key] then
        local viewport=CreateFrame("ScrollFrame",nil,U.main,"UIPanelScrollFrameTemplate")
        viewport:SetFrameLevel(U.main:GetFrameLevel()+28);viewport:Hide()
        f.embedded=true;f.viewport=viewport;f:SetParent(viewport);f:SetFrameStrata(U.main:GetFrameStrata());f:SetFrameLevel(U.main:GetFrameLevel()+30)
        f:SetMovable(false);f:SetScript("OnDragStart",nil);f:SetScript("OnDragStop",nil)
        f:SetClampedToScreen(false);f:ClearAllPoints();f:SetScale(1)
        viewport:SetScrollChild(f);f:HookScript("OnSizeChanged",U.Fit)
        U.Fit(f)
        local show=f.Show
        f.Show=function(self)
            if U.subpage~=self then
                local previous=U.subpage;local cursor=previous;local found=false;local depth=0
                while cursor and depth<8 do
                    if cursor==self then found=true;break end
                    cursor=cursor.previousPage;depth=depth+1
                end
                if found then
                    U.subpage=self
                    while previous and previous~=self do local nextPage=previous.previousPage;previous.previousPage=nil;previous:Hide();previous=nextPage end
                else
                    if depth>=8 then U.CloseSubpage();previous=nil end
                    self.previousPage=previous;U.subpage=self
                    if previous then previous:Hide() end
                end
            end
            self.pageTab=ns.Main.tab;self.pageSub=ns.Main.sub
            if U.main:IsShown() then U.RaisePlayWindow(U.main) else U.main:Show() end
            if ns.Main.scroll then ns.Main.scroll:Hide() end
            if ns.Main.pageTitle then ns.Main.pageTitle:Hide() end
            U.Fit(self);viewport:Show();show(self)
        end
        f:HookScript("OnHide",function(self)
            if self:IsShown() then return end -- Parent hidden. Preserve the page on reopen.
            viewport:Hide();viewport:SetVerticalScroll(0)
            if U.subpage~=self then return end
            if not U.main:IsShown() then return end
            U.subpage=nil
            local previous=self.previousPage;self.previousPage=nil
            if previous then previous:Show() elseif ns.Main.scroll then ns.Main.scroll:Show();if ns.Main.pageTitle then ns.Main.pageTitle:Show() end;ns.Main.Render() end
        end)
        close:SetScript("OnClick",function() f:Hide() end)
        local back=U.Button(f,"Back",75,function() f:Hide() end);back:SetPoint("RIGHT",f.header,"RIGHT",-25,0)
        f.titleRightInset=130;f.title:SetWidth(width-150)
    end
    f:Hide(); return f
end
function U.CloseSubpage()
    local f=U.subpage;U.subpage=nil
    while f do local previous=f.previousPage;f.previousPage=nil;f:Hide();f=previous end
    if ns.Main.scroll then ns.Main.scroll:Show() end
    if ns.Main.pageTitle then ns.Main.pageTitle:Show() end
end
ns.Listen("SETTINGS_CHANGED",function() U.Restyle();U.FitWindows() end)
ns.On("UI_SCALE_CHANGED",U.FitWindows)
ns.On("DISPLAY_SIZE_CHANGED",U.FitWindows)
function U.CompactChrome(frame)
    frame.header:ClearAllPoints();frame.header:SetPoint("TOPLEFT",8,-5);frame.header:SetPoint("TOPRIGHT",-8,-5);frame.header:SetHeight(23)
    frame.divider:ClearAllPoints();frame.divider:SetPoint("TOPLEFT",9,-30);frame.divider:SetPoint("TOPRIGHT",-9,-30)
    frame.title:ClearAllPoints();frame.title:SetPoint("TOPLEFT",12,-10);frame.title.baseFont="GameFontNormalSmall";U.StyleLabel(frame.title)
    frame.close:ClearAllPoints();frame.close:SetPoint("TOPRIGHT",-1,-1);frame.close:SetSize(26,26)
    U.FinishChrome(frame)
end
function U.Confirm(title,message,accept)
    if not U.confirmation then
        local f=U.Window(470,220,"Confirm","confirmation");U.confirmation=f
        f.message=U.Label(f,"",22,-57,425,"GameFontHighlight");f.message:SetWordWrap(true)
        local yes=U.Button(f,"Delete",150,function() local callback=f.accept;f:Hide();if callback then callback() end end);yes:SetPoint("BOTTOMLEFT",22,24)
        local no=U.Button(f,"Cancel",150,function() f:Hide() end);no:SetPoint("BOTTOMRIGHT",-22,24)
        f:SetScript("OnHide",function() f.accept=nil end)
    end
    local f=U.confirmation;f.title:SetText(U.DisplayText(title));f.message:SetText(U.DisplayText(message));f.accept=accept
    f:SetHeight(math.max(220,f.message:GetStringHeight()+125));f:Show();U.Fit(f)
end
local hover
function U.AppendQuestParty(tooltip,questID,owner)
    return ns.PartyQuests.Append(tooltip,questID,owner)
end
ns.Listen("PARTY_QUEST_CHANGED",function()
    local frame=hover
    if not frame or not GameTooltip or not GameTooltip:IsOwned(frame) or not GameTooltip:IsShown() then hover=nil;return end
    local show=frame:GetScript("OnEnter")
    if show then show(frame) end
end)
function U.Tooltip(button,title,lines,link,questID)
    button:SetScript("OnEnter",function(self)
        hover=questID and self or nil
        GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
        if link then GameTooltip:SetHyperlink(link) else GameTooltip:SetText(U.DisplayText(title or "")) end
        for _,line in ipairs(lines or {}) do GameTooltip:AddLine(U.DisplayText(line),1,.82,.5,true) end
        if questID then U.AppendQuestParty(GameTooltip,questID) end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave",function(self) if hover==self then hover=nil end;GameTooltip:Hide() end)
end
function U.Item(parent,id,x,y,size,link)
    local b=U.New("Button",parent); b:SetSize(size or 30,size or 30); b:SetPoint("TOPLEFT",x,y)
    local info=ns.API.Item(link or id); b.icon=b.icon or b:CreateTexture(nil,"ARTWORK");local icon=b.icon;icon:ClearAllPoints(); icon:SetAllPoints(); icon:SetTexture(info and info.icon or 134400)
    U.Tooltip(b,info and info.name or tostring(id),nil,link or ("item:"..id))
    b:SetScript("OnClick",function() if HandleModifiedItemClick then HandleModifiedItemClick(link or ("item:"..id)) end end)
    return b
end
-- Named choices use the journal workspace, never a floating dropdown.
-- Inline choices reserve their measured height; no picker page for small sets.
function U.Options(parent,values,current,width,onChange,columns)
    local frame=U.New("Frame",parent,nil,"inlineOptions");frame:SetWidth(width)
    columns=columns or math.min(#values,math.max(1,math.floor(width/130)))
    columns=math.max(1,columns)
    local measure=frame.optionMeasure or frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    frame.optionMeasure=measure;measure:Hide()
    local path,_,flags=GameFontNormal:GetFont()
    local y,line,x=0,0,0
    local rowButtons,rowWidths,used={},{},0
    local function placeRow()
        if #rowButtons==0 then return end
        local extra=math.max(0,math.floor((width-used)/#rowButtons))
        for index,button in ipairs(rowButtons) do
            local buttonWidth=rowWidths[index]+extra
            button:SetWidth(buttonWidth);button:SetPoint("TOPLEFT",x,-y)
            x=x+buttonWidth+6;line=math.max(line,button:GetHeight())
        end
    end
    for _,row in ipairs(values) do
        measure:SetFont(path,(row.icon and 13 or 12)*(ns.db.settings.textScale or 1),flags)
        measure:SetText(U.DisplayText(tostring(row.label)))
        local minimum=math.min(width,math.ceil(measure:GetStringWidth())+(row.icon and 46 or 20))
        if #rowButtons>0 and (#rowButtons>=columns or used+6+minimum>width) then
            placeRow()
            y=y+line+6;line,x=0,0
            rowButtons,rowWidths,used={},{},0
        end
        local value=row.value
        local button
        if row.icon then
            button=U.NavigationButton(frame,row.label,function() onChange(value) end,row.icon)
            button:SetSelected(value==current)
        else
            button=U.Button(frame,tostring(row.label),minimum,function() onChange(value) end,"option")
            if value==current then button:LockHighlight() end
            selectionRule(button,value==current)
        end
        if row.tooltip then U.Tooltip(button,row.label,row.tooltip) end
        used=used+(#rowButtons>0 and 6 or 0)+minimum
        rowButtons[#rowButtons+1]=button;rowWidths[#rowWidths+1]=minimum
    end
    placeRow()
    frame:SetHeight(math.max(26,y+line));return frame
end
-- A searchable roster stays beside its detail panel. Height is bounded, and
-- oversized catalogs ask for a narrower search rather than shrinking text.
function U.Roster(parent,values,current,width,height,onChange,key,externalSearch)
    local frame=U.New("Frame",parent,nil,"roster:"..(key or "choices"));frame:SetSize(width,height)
    frame.query=externalSearch and "" or frame.query or ""
    local function draw()
        U.Release(frame);local y=0;local filtered={}
        if not externalSearch and (#values>3 or frame.query~="") then
            local search=U.Edit(frame,width-8,frame.query,function(v) frame.query=v:lower();draw() end)
            search:SetPoint("TOPLEFT",4,0);U.Placeholder(search,"Find by name, then Enter");y=36
        end
        for _,row in ipairs(values) do if tostring(row.label):lower():find(frame.query,1,true) then filtered[#filtered+1]=row end end
        local capacity=0;local columns=math.min(3,math.max(1,math.floor(width/260)))
        local cw=math.floor(width/columns);local rowHeight=0;local exhausted=false
        for i,row in ipairs(filtered) do
            if exhausted then break end
            local col=(i-1)%columns
            if col==0 and i>1 then y=y+rowHeight+6;rowHeight=0 end
            local value=row.value
            local b=U.Button(frame,(value==current and "|cffffd16a" or "")..row.label,cw-8,function() onChange(value) end)
            local h=math.max(30,b:GetHeight());rowHeight=math.max(rowHeight,h)
            if exhausted or y+h>height-48 then b:Hide();exhausted=true else
                b:SetPoint("TOPLEFT",4+col*cw,-y);capacity=capacity+1
                if value==current then b:LockHighlight() else b:UnlockHighlight() end
            end
        end
        y=math.min(height-48,y+rowHeight+6)
        if capacity<#filtered then U.Label(frame,(#filtered-capacity)..(externalSearch and " more. Refine the search above." or " more. Search by name."),4,-y,width-8,"GameFontHighlightSmall")
        elseif #filtered==0 then U.Label(frame,#values==0 and "No entries available." or "No matches. Clear the search to see all names.",4,-y,width-8,"GameFontHighlightSmall") end
    end
    draw();return frame
end
-- One pooled chooser for all named selections. Search stays outside the
-- result pool, so redraws do not steal keyboard focus or reset the cursor.
function U.FlatRoster(parent,values,current,width,height,onChange,key,context)
    local frame=U.New("Frame",parent,nil,"flatRoster:"..(key or "items"));frame:SetSize(width,height)
    if frame.context~=context then frame.query="";frame.context=context end
    frame.query=frame.query or ""
    if not frame.results then
        frame.results=CreateFrame("Frame",nil,frame);frame.results._managed=true
        frame.search=U.Edit(frame,width,"",nil)
        frame.search:SetPoint("TOPLEFT",4,0)
        U.Placeholder(frame.search,"Search names")
        frame.search:SetScript("OnTextChanged",function(self,userInput)
            if not userInput then return end
            frame.query=(self:GetText() or ""):lower();frame.serial=(frame.serial or 0)+1;local serial=frame.serial
            C_Timer.After(.12,function() if frame:IsShown() and frame.serial==serial and frame.draw then frame.draw() end end)
        end)
    end
    frame.search:SetWidth(width-8);frame.search:SetText(frame.query)
    frame.draw=function()
        U.Release(frame.results)
        local searching=#values>8 or frame.query~=""
        frame.search:SetShown(searching)
        local inset=searching and 34 or 0
        frame.results:ClearAllPoints();frame.results:SetPoint("TOPLEFT",0,-inset);frame.results:SetSize(width,math.max(1,height-inset))
        local matches={};for _,entry in ipairs(values) do if tostring(entry.label):lower():find(frame.query,1,true) then matches[#matches+1]=entry end end
        local columns=math.min(3,math.max(1,math.floor(width/260)));local cw=math.floor(width/columns)
        local y,line,shown=0,0,0
        for index,entry in ipairs(matches) do
            local col=(index-1)%columns
            if col==0 and index>1 then y=y+line+4;line=0 end
            local value=entry.value
            local button=U.New("Button",frame.results,nil,"listItem");button:SetWidth(cw-6)
            button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
            local title=U.Label(button,entry.label,6,-5,cw-18,"GameFontNormal")
            if value==current then title:SetTextColor(1,.82,.3) else title:SetTextColor(.86,.85,.8) end
            local h=math.max(28,title:GetStringHeight()+10)
            if y+h>height-inset-28 then button:Hide();break end
            button:SetHeight(h);button:SetPoint("TOPLEFT",col*cw,-y);button:SetScript("OnClick",function() onChange(value) end)
            U.Tooltip(button,entry.label)
            line=math.max(line,h);shown=shown+1
        end
        local hint=#values==0 and "No entries available." or #matches==0 and "No matches. Clear your search." or shown<#matches and (#matches-shown).." more. Narrow the search." or ""
        U.Label(frame.results,hint,4,-math.min(height-inset-24,y+line+4),width-8,"GameFontHighlightSmall")
    end
    frame.draw();return frame
end
function U.Cycle(parent,values,current,width,onChange,label)
    local b=U.Button(parent,"",width)
    b.choiceValue=current
    local function choices() return type(values)=="function" and values() or values end
    local function caption()
        for _,v in ipairs(choices()) do if v.value==current then return (label or "")..tostring(v.label) end end
        return label or "Choose"
    end
    b:SetText(U.DisplayText(caption()))
    b:SetScript("OnClick",function()
        current=b.choiceValue
        local rows=choices();if #rows==0 then return end
        if not U.choiceWindow then
            local page=U.Window(900,620,"Choose an option","choiceWorkspace");U.choiceWindow=page
            page.content=CreateFrame("Frame",nil,page);page.content._managed=true
            page.content:SetPoint("TOPLEFT",18,-90)
            page.search=U.Edit(page,850,"",nil);page.search:SetPoint("TOPLEFT",24,-48)
            U.Placeholder(page.search,"Search by name")
            page.search:SetScript("OnEscapePressed",function() page:Hide() end)
            page.search:SetScript("OnTextChanged",function(self,userInput)
                if not userInput then return end
                page.searchRevision=(page.searchRevision or 0)+1;local revision=page.searchRevision
                C_Timer.After(.12,function()
                    if page:IsShown() and page.searchRevision==revision and page.draw then page.draw() end
                end)
            end)
            page:HookScript("OnHide",function()
                page.search:ClearFocus();page.searchRevision=(page.searchRevision or 0)+1
                page.draw=nil;U.choiceOwner=nil
            end)
        end
        local page=U.choiceWindow;U.choiceOwner=b
        page.searchRevision=(page.searchRevision or 0)+1
        page.title:SetText(U.DisplayText(b.choiceTitle or label or "Choose an option"));page.search:SetText("")
        page.draw=function()
            U.Release(page.content)
            local w=#rows<=6 and 548 or 864
            local available=U.main:GetHeight()-(U.main.bodyTop or 94)-17
            local height=math.max(180,math.min(490,available-112))
            local query=(page.search:GetText() or ""):lower()
            page.search:SetWidth(w-14)
            local filtered={};for _,row in ipairs(rows) do if tostring(row.label):lower():find(query,1,true) then filtered[#filtered+1]=row end end
            local columns=#filtered>8 and 3 or #filtered>4 and 2 or 1
            local cw=math.floor(w/columns);local y,line,shown=0,0,0
            for i,row in ipairs(filtered) do
                local col=(i-1)%columns
                if col==0 and i>1 then y=y+line+10;line=0 end
                local value=row.value
                local choice=U.Button(page.content,tostring(row.label),cw-12,function()
                    current=value;b.choiceValue=value;b:SetText(U.DisplayText(caption()));page:Hide();onChange(value)
                end,"choice")
                selectionRule(choice,value==current)
                if row.tooltip then U.Tooltip(choice,row.label,row.tooltip) end
                local h=choice:GetHeight()
                if y+h>height-44 then choice:Hide();break end
                choice:SetPoint("TOPLEFT",col*cw,-y);line=math.max(line,h);shown=shown+1
                if value==current then choice:LockHighlight() end
            end
            local message=#filtered==0 and "No matches. Clear the search or try part of a name." or shown<#filtered and (#filtered-shown).." more matches. Keep typing to narrow the list." or #filtered..(#filtered==1 and " choice" or " choices")
            local hintTop=math.min(height-26,y+line+12)
            local hint=U.Label(page.content,message,0,-hintTop,w,"GameFontHighlightSmall")
            local used=hintTop+math.ceil(hint:GetStringHeight())+8
            page.content:SetSize(w,used)
            page:SetSize(w+36,used+108)
        end
        page:Show();page.draw();U.Fit(page)
        if #rows>6 then page.search:SetFocus() end
    end)
    return b
end
function U.CommandMenu(parent,values,width,caption,callback)
    local b
    b=U.Cycle(parent,values,nil,width,function(value) b:SetText(U.DisplayText(caption));callback(value) end,caption)
    b.choiceTitle=caption;b:SetText(U.DisplayText(caption));return b
end
function U.IconMenu(parent,values,icon,title,size,callback)
    local b
    b=U.Cycle(parent,values,nil,size,function(value) b:SetText("");callback(value) end,title)
    b.choiceTitle=title;b:SetText("");b:SetSize(size,size)
    b.icon=b:CreateTexture(nil,"ARTWORK");b.icon:SetSize(size-6,size-6);b.icon:SetPoint("CENTER");b.icon:SetTexture(icon)
    U.Tooltip(b,title);return b
end

function U.Check(parent,label,value,callback)
    local c=U.New("CheckButton",parent,"UICheckButtonTemplate"); c:SetSize(26,26)
    c.text=U.Label(c,label,30,-5,650); c:SetChecked(value)
    c:SetScript("OnClick",function(self) callback(self:GetChecked() and true or false) end); return c
end

function U.Placeholder(edit,text)
    if not edit.placeholder then
        edit.placeholder=edit:CreateFontString(nil,"OVERLAY","GameFontDisableSmall");edit.placeholder:SetPoint("LEFT",6,0);edit.placeholder:SetJustifyH("LEFT")
        edit:HookScript("OnTextChanged",function(self) self.placeholder:SetShown(self:GetText()=="") end)
        edit:HookScript("OnEditFocusGained",function(self) self.placeholder:Hide() end)
        edit:HookScript("OnEditFocusLost",function(self) self.placeholder:SetShown(self:GetText()=="") end)
        edit:HookScript("OnSizeChanged",function(self) self.placeholder:SetWidth(math.max(1,self:GetWidth()-12)) end)
    end
    edit.placeholder:SetWidth(math.max(1,edit:GetWidth()-12));edit.placeholder:SetText(text);edit.placeholder:SetShown(edit:GetText()=="")
end

function U.ClientTexture(texture,path)
    if type(path)=="string" and path:lower():find("interface\\addons\\",1,true)==1 then return texture:SetTexture(path)~=false end
    if type(GetFileIDFromPath)=="function" then
        local ok,id=pcall(GetFileIDFromPath,path);id=ok and ns.Safe(id)
        if type(id)~="number" or id<=0 then return false end
        texture:SetTexture(id);return true
    end
    return texture:SetTexture(path)~=false
end
