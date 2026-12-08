local addonName, ns = ...
local C={};ns.Connected=C
local U,M=ns.UI,ns.Main
function C.UpdateScroll(pane)
    pane.scroll:UpdateScrollChildRect()
    local range=math.max(0,pane.content:GetHeight()-pane.scroll:GetHeight())
    pane.scroll:SetVerticalScroll(math.min(pane.scroll:GetVerticalScroll(),range))
    pane.scroll:EnableMouseWheel(range>1)
    local bar=pane.scroll.ScrollBar or pane.scroll.scrollBar
    if bar then bar:SetShown(range>1) end
end
function C.Footer(pane,actions,summary,minButtonWidth)
    local offset=16
    if #actions>0 then
        local columns=math.max(1,math.min(#actions,math.floor((pane:GetWidth()-22)/(minButtonWidth or 134))))
        local width=(pane:GetWidth()-28-(columns-1)*6)/columns
        local buttons,heights={},{}
        for index,action in ipairs(actions) do
            local button=U.Button(pane,action.label,width,action.run)
            button:SetEnabled(action.enabled~=false)
            local row=math.floor((index-1)/columns)+1
            heights[row]=math.max(heights[row] or 0,button:GetHeight())
            buttons[index]=button
        end
        local bottoms={};local bottom=12
        for row=#heights,1,-1 do bottoms[row]=bottom;bottom=bottom+heights[row]+6 end
        for index,button in ipairs(buttons) do
            button:SetPoint("BOTTOMLEFT",14+((index-1)%columns)*(width+6),bottoms[math.floor((index-1)/columns)+1])
        end
        offset=bottom+4
    end
    if summary then
        local label=U.Label(pane,summary,0,0,pane:GetWidth()-40,"GameFontHighlightSmall")
        label:ClearAllPoints();label:SetPoint("BOTTOMLEFT",20,offset-6)
        offset=offset+label:GetStringHeight()+4
    end
    pane.scroll:ClearAllPoints()
    pane.scroll:SetPoint("TOPLEFT",16,-16);pane.scroll:SetPoint("BOTTOMRIGHT",-32,offset)
    C.UpdateScroll(pane)
end
function C.Pane(parent,width,height,x,y,role,parchment)
    local f=U.New("Frame",parent,"BackdropTemplate",role)
    f:SetPoint("TOPLEFT",x,y);f:SetSize(width,height)
    f.parchment=parchment==true
    f:SetBackdrop({bgFile=parchment and "Interface\\Buttons\\WHITE8X8" or "Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=not parchment,tileSize=32,edgeSize=12,insets={left=5,right=5,top=5,bottom=5}})
    f:SetBackdropColor(parchment and .84 or .66,parchment and .75 or .61,parchment and .59 or .51,1)
    f:SetBackdropBorderColor(.57,.43,.26,1)
    if parchment then
        -- Use a separately anchored texture: this client does not stretch the
        -- QuestBG backdrop to the full pane, leaving text over dark space.
        f.paper=f.paper or f:CreateTexture(nil,"BACKGROUND",nil,1)
        f.paper:ClearAllPoints();f.paper:SetPoint("TOPLEFT",5,-5);f.paper:SetPoint("BOTTOMRIGHT",-5,5)
        local atlas=QuestTextContrast and type(QuestTextContrast.GetDefaultBackgroundAtlas)=="function" and QuestTextContrast.GetDefaultBackgroundAtlas()
        local nativeAtlas=atlas and ns.API.Call("C_Texture","GetAtlasInfo",atlas)
        if nativeAtlas then f.paper:SetAtlas(atlas,false)
        else f.paper:SetTexture("Interface\\QuestFrame\\QuestBG");f.paper:SetTexCoord(0,1,0,1) end
        f.lightText=nativeAtlas and QuestTextContrast and type(QuestTextContrast.UseLightText)=="function" and QuestTextContrast.UseLightText() or false
        if f.lightText then f.paper:SetVertexColor(1,1,1,1)
        else f.paper:SetVertexColor(.94,.90,.80,1) end
        f.paper:Show()
    elseif f.paper then f.paper:Hide();f.lightText=false end
    if not f.scroll then
        f.scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate");f.scroll:SetPoint("TOPLEFT",12,-12);f.scroll:SetPoint("BOTTOMRIGHT",-30,12)
        f.content=CreateFrame("Frame",nil,f.scroll);f.content._managed=true;f.scroll:SetScrollChild(f.content)
    end
    if role and M.visiblePanes and parent==M.body then M.visiblePanes[role]=f end
    f.drawVisibleRows=nil
    U.Release(f.content);f.content:SetWidth(width-48);return f
end
function C.Read(pane,render,key)
    local body,width,y=M.body,M.width,M.y
    M.body=pane.content;M.width=pane.content:GetWidth();M.y=0
    local ok,err=pcall(render);local height=math.max(1,-M.y+8)
    M.body=body;M.width=width;M.y=y;pane.content:SetHeight(height)
    if pane.parchment then
        for font,pool in pairs(pane.content._fonts or {}) do
            for _,label in ipairs(pool) do
                if label:IsShown() then
                    if pane.lightText then label:SetTextColor(.94,.88,.73)
                    elseif font:find("Large") then label:SetTextColor(.27,.13,.035) else label:SetTextColor(.15,.10,.055) end
                    label:SetShadowColor(0,0,0,0)
                end
            end
        end
    end
    C.UpdateScroll(pane)
    if pane.context~=key then pane.scroll:SetVerticalScroll(0);pane.context=key end
    if not ok then error(err) end
end
function C.Badges(parent,badges,x,y,width)
    if (not badges or #badges==0) and not parent.journalBadges then return 0 end
    local columns=math.max(1,math.floor(width/21))
    parent.journalBadges=parent.journalBadges or {}
    for i,badge in ipairs(badges or {}) do
        local icon=parent.journalBadges[i] or parent:CreateTexture(nil,"ARTWORK")
        parent.journalBadges[i]=icon
        icon:ClearAllPoints();icon:SetSize(17,17)
        icon:SetPoint("TOPLEFT",x+(i-1)%columns*21,y-math.floor((i-1)/columns)*21)
        if badge.atlas then icon:SetAtlas(badge.atlas,false)
        else icon:SetTexture(badge.texture);icon:SetTexCoord(unpack(badge.coords or {0,1,0,1})) end
        icon:Show()
    end
    for i=(badges and #badges or 0)+1,#parent.journalBadges do parent.journalBadges[i]:Hide() end
    return badges and math.ceil(#badges/columns)*21 or 0
end
local function journalRow(pane,row,selected,callback,y,width)
        local b=U.New("Button",pane.content,"BackdropTemplate","journalSelection")
        b:SetPoint("TOPLEFT",0,-y);b:SetWidth(width)
        b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8,insets={left=2,right=2,top=2,bottom=2}})
        local active=row.value==selected
        b:SetBackdropColor(active and .29 or .12,active and .18 or .088,active and .069 or .052,1)
        b:SetBackdropBorderColor(active and .83 or .27,active and .64 or .21,active and .32 or .14,1)
        b.symbol=b.symbol or b:CreateTexture(nil,"ARTWORK");b.symbol:SetSize(row.iconSize or 19,row.iconSize or 19);b.symbol:SetPoint("TOPLEFT",8,-10)
        b.symbol:SetTexture(row.icon or "Interface\\GossipFrame\\AvailableQuestIcon")
        local inset=(row.iconSize or 19)+15
        local title=U.Label(b,row.label,inset,-9,width-inset-10,"GameFontNormal")
        title:SetTextColor(1,active and .85 or .91,active and .48 or .74)
        local h=title:GetStringHeight()+18
        h=h+C.Badges(b,row.badges,inset,-h+3,width-inset-10)
        if row.subtitle then
            local note=U.Label(b,row.subtitle,inset,-h+3,width-inset-10,"GameFontHighlightSmall");note:SetTextColor(.87,.82,.72)
            h=h+note:GetStringHeight()+7
        end
        b:SetHeight(math.max(45,h))
        if not b.rowHover then
            b.rowHover=b:CreateTexture(nil,"HIGHLIGHT")
            b.rowHover:SetPoint("TOPLEFT",3,-3);b.rowHover:SetPoint("BOTTOMRIGHT",-3,3)
            b.rowHover:SetColorTexture(1,.76,.42,.12);b:SetHighlightTexture(b.rowHover)
        end
        b:RegisterForClicks("LeftButtonUp","RightButtonUp")
        b:SetScript("OnClick",function(_,mouse)
            if row.link and mouse=="RightButton" then ns.ItemCompare.Show(row.link);return end
            if row.link and HandleModifiedItemClick and HandleModifiedItemClick(row.link) then return end
            callback(row.value)
        end)
        if row.link then
            b:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetHyperlink(row.link);GameTooltip:Show() end)
            b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        end
        return b:GetHeight()
end
local function sectionLabel(pane,section,y,width)
    local label=U.Label(pane.content,section,4,-y,width-8,"GameFontNormal")
    label:SetTextColor(1,.82,.33)
    return label:GetStringHeight()
end
local function revealRow(pane,top,height)
    if not top then return end
    local scroll=pane.scroll:GetVerticalScroll();local viewport=pane.scroll:GetHeight()
    if top<scroll or height>=viewport then pane.scroll:SetVerticalScroll(top)
    elseif top+height>scroll+viewport then pane.scroll:SetVerticalScroll(math.max(top+height-viewport,0)) end
end
function C.JournalList(pane,rows,selected,callback,reveal)
    local y=0;local width=pane.content:GetWidth();local section
    local selectedTop,selectedHeight
    for _,row in ipairs(rows) do
        if row.section and row.section~=section then
            section=row.section;y=y+sectionLabel(pane,section,y,width)+12
        end
        local height=journalRow(pane,row,selected,callback,y,width)
        if row.value==selected then selectedTop=y;selectedHeight=height end
        y=y+height+6
    end
    if #rows==0 then U.Label(pane.content,"No entries available.",0,0,width,"GameFontHighlightSmall");y=30 end
    pane.content:SetHeight(math.max(1,y));C.UpdateScroll(pane)
    if reveal then revealRow(pane,selectedTop,selectedHeight) end
end
function C.ScrollJournalList(pane,rows,selected,callback,reveal)
    if #rows==0 then return C.JournalList(pane,rows,selected,callback) end
    local width=pane.content:GetWidth()
    local scale=ns.db.settings.textScale or 1
    local function measureLabel(field,font)
        local label=pane[field]
        if not label then
            label=pane:CreateFontString(nil,"OVERLAY",font);pane[field]=label
            label.baseFont=font;label:SetWordWrap(true);label:SetNonSpaceWrap(false);label:Hide()
        end
        U.StyleLabel(label)
        return label
    end
    local title=measureLabel("measureTitle","GameFontNormal")
    local subtitle=measureLabel("measureSubtitle","GameFontHighlightSmall")
    if pane.measureWidth~=width or pane.measureScale~=scale or (pane.measureCount or 0)>8000 then
        pane.measureWidth,pane.measureScale=width,scale
        pane.measureCache={};pane.measureCount=0
    end
    local function textHeight(label,text,available)
        local key=label.baseFont.."\030"..available.."\030"..text
        local height=pane.measureCache[key]
        if not height then
            label:SetWidth(available);label:SetText(text);height=label:GetStringHeight()
            pane.measureCache[key]=height;pane.measureCount=pane.measureCount+1
        end
        return height
    end
    local entries={};local section;local y,selectedTop,selectedHeight=0,nil,nil
    for _,row in ipairs(rows) do
        if row.section and row.section~=section then
            section=row.section
            local height=textHeight(title,section,width-8)+12
            entries[#entries+1]={section=section,y=y,height=height}
            y=y+height
        end
        local available=math.max(1,width-(row.iconSize or 19)-25)
        local rowHeight=textHeight(title,row.label,available)+18
        if row.badges then rowHeight=rowHeight+math.ceil(#row.badges/math.max(1,math.floor(available/21)))*21 end
        if row.subtitle then rowHeight=rowHeight+textHeight(subtitle,row.subtitle,available)+7 end
        rowHeight=math.max(45,rowHeight)
        entries[#entries+1]={row=row,y=y,height=rowHeight+6}
        if row.value==selected then selectedTop,selectedHeight=y,rowHeight end
        y=y+rowHeight+6
    end
    local previousFirst,previousLast
    pane.drawVisibleRows=function()
        local top=pane.scroll:GetVerticalScroll()
        local overscan=96
        local bottom=top+pane.scroll:GetHeight()+overscan
        local first,last=1,#entries
        while first<last do
            local middle=math.floor((first+last)/2)
            local entry=entries[middle]
            if entry.y+entry.height<top-overscan then first=middle+1 else last=middle end
        end
        last=first
        while entries[last+1] and entries[last+1].y<=bottom do last=last+1 end
        if previousFirst==first and previousLast==last then return end
        previousFirst,previousLast=first,last
        U.Release(pane.content)
        for i=first,last do
            local entry=entries[i]
            if entry.section then sectionLabel(pane,entry.section,entry.y,width)
            else journalRow(pane,entry.row,selected,callback,entry.y,width) end
        end
    end
    if not pane.scrollObserved then
        pane.scrollObserved=true
        pane.scroll:HookScript("OnVerticalScroll",function()
            if pane.drawVisibleRows and pane:IsVisible() then pane.drawVisibleRows() end
        end)
    end
    pane.content:SetHeight(math.max(1,y));C.UpdateScroll(pane)
    if reveal then revealRow(pane,selectedTop,selectedHeight) end
    pane.drawVisibleRows()
end
function C.ItemTiles(items,callback,secondary,showDecision,profile)
    local top=M.y;local columns=M.width>=400 and 2 or 1;local gap=8
    local width=(M.width-16-(columns-1)*gap)/columns;local y=0;local lineHeight=0;local line={}
    for index,entry in ipairs(items) do local item=entry
        if (index-1)%columns==0 and index>1 then
            for _,tile in ipairs(line) do tile:SetHeight(lineHeight) end
            y=y+lineHeight+gap;line={};lineHeight=0
        end
        local info=ns.API.Item(item.link or item.id)
        local b=U.New("Button",M.body,"BackdropTemplate","journalItem")
        b:SetPoint("TOPLEFT",8+((index-1)%columns)*(width+gap),top-y);b:SetWidth(width)
        b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8,insets={left=2,right=2,top=2,bottom=2}})
        b:SetBackdropColor(.13,.085,.035,.96);b:SetBackdropBorderColor(.47,.34,.16,1)
        b.icon=b.icon or b:CreateTexture(nil,"ARTWORK");b.icon:SetSize(36,36);b.icon:SetPoint("TOPLEFT",8,-8)
        b.icon:SetTexture(info and info.icon or item.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        local text=U.Label(b,info and info.link or item.name or ("Item "..item.id),52,-12,width-62,"GameFontNormal")
        text:SetTextColor(.94,.87,.66)
        local height=text:GetStringHeight()+24
        if showDecision then
            local dungeonGear=item.encounter or item.dungeon and profile
            local status,advice,requirement
            if dungeonGear then status,advice,requirement=ns.ItemComparison.GearDecision(item,info,nil,profile)
            else status,advice=ns.ItemComparison.ItemDecision(item.id,item.link,info,nil,profile) end
            local price=ns.ItemComparison.VendorValue(info,1)
            local sourceNote
            if dungeonGear then
                if not status then status="Non-equipment loot" end
                if item.referenceOnly then sourceNote="Source reference"
                elseif not requirement and item.actionable==false and item.reason~=status and (not advice or item.reason~=advice.reason) then
                    sourceNote=item.reason
                end
                if requirement then sourceNote=requirement..(sourceNote and " · "..sourceNote or "") end
            elseif item.referenceOnly then status="Source reference"
            elseif item.actionable==false and item.reason then status=item.reason;advice=nil end
            if status or price~=nil then
                local detail=status or ""
                if price~=nil then detail=detail..(status and " · " or "").."Vendor each "..ns.Gold.Format(price) end
                local label=U.Label(b,detail,52,-height+7,width-62,"GameFontHighlightSmall")
                if advice and advice.kind=="upgrade" and not item.referenceOnly then label:SetTextColor(.4,.95,.45) end
                if dungeonGear and advice and advice.kind=="noUpgrade" and not advice.effectsUnresolved
                    and not advice.effectsPending and not advice.profileFallback then
                    label:SetTextColor(1,.68,.49)
                end
                height=height+label:GetStringHeight()+4
            end
            if sourceNote then
                local note=U.Label(b,sourceNote,52,-height+7,width-62,"GameFontHighlightSmall")
                note:SetTextColor(.74,.79,.86)
                height=height+note:GetStringHeight()+4
            end
        end
        lineHeight=math.max(lineHeight,52,height);line[#line+1]=b
        b:RegisterForClicks("LeftButtonUp","RightButtonUp");b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        b:SetScript("OnClick",function(_,mouse)
            if mouse=="LeftButton" and info and info.link and HandleModifiedItemClick and HandleModifiedItemClick(info.link) then return end
            if mouse=="RightButton" and secondary then secondary(item) elseif callback then callback(item) end
        end)
        b:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetHyperlink(info and info.link or "item:"..item.id);GameTooltip:Show() end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    end
    for _,tile in ipairs(line) do tile:SetHeight(lineHeight) end
    M.y=top-y-lineHeight-10
end
function C.List(pane,rows,selected,callback)
    local y=0
    for _,record in ipairs(rows) do
        local row=record
        local b=U.Button(pane.content,row.label,pane.content:GetWidth(),function() callback(row.value) end)
        b:SetPoint("TOPLEFT",0,-y)
        if row.value==selected then b:LockHighlight() end
        y=y+b:GetHeight()+4
    end
    if #rows==0 then U.Label(pane.content,"No source records available.",0,0,pane.content:GetWidth(),"GameFontHighlightSmall");y=28 end
    pane.content:SetHeight(math.max(1,y));C.UpdateScroll(pane)
end
function C.Map(point)
    if not point or not point.map or not point.x or not point.y then ns.Message("No precise sourced destination available.");return end
    local x,y=point.x,point.y;if x>1 or y>1 then x=x/100;y=y/100 end
    return ns.API.MapPoint(point.map,x,y,true)
end
function C.Item(record)
    local info=record.info or ns.API.Item(record.link or record.id,true)
    record.info=info
    M.Line(info and info.link or record.name or ("Item "..record.id),"GameFontNormal")
    M.Line(record.source or "Current Forever authored source","GameFontHighlightSmall")
    local advice=ns.ItemComparison.Compare(record.id,record.link or info and info.link)
    if advice then M.Line(advice.text);if advice.reason then M.Line(advice.reason,"GameFontHighlightSmall") end end
    M.Action("Compare",function() ns.ItemCompare.Show(record) end,180)
    local target=ns.char.farming[record.id]
    if target then
        M.Action("Remove target",function() ns.Gear.UntrackHunt(record.id) end,180)
        if ns.char.activeHunt==record.id then M.Action("Return to route",ns.Gear.StopFollowing,180)
        elseif not target.obtained then M.Action("Start hunt",function() if not ns.Gear.FollowHunt(record.id) then ns.Message("This hunt cannot start yet.") end end,180) end
    else
        local b=M.Action("Track target",function()
            local ok=ns.Gear.PlanReference(record);if not ok then ns.Message("Load item data and confirm current eligibility before tracking.") end
        end,180)
        b:SetEnabled(info~=nil and record.referenceOnly~=true)
    end
    if record.map and record.x and record.y then
        M.Action("Map",function() C.Map(record) end,180)
        M.Action("Set destination",function()
            local x,y=record.x,record.y;if x>1 or y>1 then x=x/100;y=y/100 end
            ns.char.questFocus=nil;ns.char.customWaypoint={map=record.map,x=x,y=y};ns.Navigation.Refresh();ns.Emit("STATE_CHANGED")
        end,180)
    end
end
