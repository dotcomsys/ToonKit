local addonName, ns = ...
local X={};ns.ObjectiveExtras=X
local U=ns.UI
local function label(parent,text,x,y,w,font)
    local t=U.Label(parent,text,x,-y,w,font or "GameFontHighlightSmall")
    t:SetShadowColor(0,0,0,1);t:SetShadowOffset(1,-1)
    return t
end
local function right(t,x,y)
    t:ClearAllPoints();t:SetPoint("TOPRIGHT",-x,-y)
    t:SetJustifyH("RIGHT");t:SetWordWrap(false)
end
local function browse() ns.Main.OpenTrackedRecipes() end
function X.Create(f)
    local sleep=CreateFrame("Frame",nil,f);f.sleep=sleep
    sleep:SetPoint("TOPLEFT");sleep:SetPoint("TOPRIGHT")
    sleep:Hide()
    local shade=sleep:CreateTexture(nil,"BACKGROUND")
    shade:SetAllPoints();shade:SetColorTexture(.05,.07,.09,.82)
    sleep.icon=sleep:CreateTexture(nil,"ARTWORK")
    sleep.icon:SetPoint("TOPLEFT",4,-4);sleep.icon:SetSize(18,18)
    sleep.title=label(sleep,"Sleeping bag",28,5,140,"GameFontNormal")
    sleep.time=label(sleep,"1:00",0,0,65,"GameFontNormal");right(sleep.time,7,5)
    sleep.progress=sleep:CreateTexture(nil,"ARTWORK")
    sleep.progress:SetPoint("BOTTOMLEFT");sleep.progress:SetHeight(3)

    local p=CreateFrame("Frame",nil,f);f.professions=p;p.dirty=true
    p:Hide()
    local header=CreateFrame("Button",nil,p);p.header=header
    header:SetPoint("TOPLEFT");header:SetPoint("TOPRIGHT",-46,0)
    header.mark=header:CreateTexture(nil,"ARTWORK")
    header.mark:SetSize(13,13);header.mark:SetPoint("LEFT")
    header.title=label(header,"Professions",17,3,180,"GameFontNormal")
    local trim=header:CreateTexture(nil,"BACKGROUND")
    trim:SetPoint("BOTTOMLEFT");trim:SetPoint("BOTTOMRIGHT");trim:SetHeight(1)
    trim:SetColorTexture(.68,.50,.27,.8)
    header:SetScript("OnClick",function()
        ns.char.professionsCollapsed=not ns.char.professionsCollapsed
        ns.QuestWorkspace.UpdateTracker()
    end)
    U.Tooltip(header,"Professions",{"Click to collapse or expand. Use + to track another recipe."})
    p.add=CreateFrame("Button",nil,p);p.add:SetSize(22,22);p.add:SetPoint("TOPRIGHT",-22,0)
    p.add:SetNormalTexture("Interface\\Buttons\\UI-PlusButton-UP")
    p.add:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight","ADD")
    p.add:SetScript("OnClick",browse)
    U.Tooltip(p.add,"Track a recipe",{"Browse recipes from your professions."})
    p.list=CreateFrame("Frame",nil,p)
    p.scroll=CreateFrame("ScrollFrame",nil,p.list)
    p.scroll.journalWheel=true
    p.scroll:SetPoint("TOPLEFT");p.scroll:SetPoint("BOTTOMRIGHT",0,0)
    p.scroll:EnableMouseWheel(true)
    p.body=CreateFrame("Frame",nil,p.scroll);p.body._managed=true
    p.scroll:SetScrollChild(p.body)
end

-- Only a transition into or out of the bag changes the quest viewport.
function X.Tick(f)
    local s=f.sleep
    local seconds=ns.SleepingBag.Remaining()
    local active=seconds~=nil
    local changed=active~=s:IsShown()
    s:SetShown(active)
    if active then
        local width=f:GetWidth()
        s.icon:SetTexture(ns.SleepingBag.Icon() or "Interface\\Icons\\Spell_Nature_Sleep")
        s.title:SetWidth(width-106);s.title:SetTextColor(.98,.86,.62)
        s.time:SetText(("%d:%02d"):format(math.floor(seconds/60),seconds%60))
        s.time:SetTextColor(seconds==0 and .52 or .90,1,.85)
        s.progress:SetColorTexture(seconds==0 and .44 or .32,.83,.76,1)
        s.progress:SetWidth(math.max(1,width*(60-seconds)/60))
        s:SetHeight(math.max(28,s.title:GetStringHeight()+11))
    end
    return changed
end

local function remove(r)
    local ok,reason=ns.RecipeTracking.Untrack(r.id,r.recraft)
    if not ok and reason then ns.Message(reason) end
end
local function drawRecipe(p,r,y,width)
    local row=U.New("Button",p.body,nil,"trackedRecipe")
    ns.Connected.TrackerRow(row,p.scroll)
    row:SetPoint("TOPLEFT",0,-y);row:SetWidth(width)
    row:RegisterForClicks("LeftButtonUp","RightButtonUp")
    row.icon=row.icon or row:CreateTexture(nil,"ARTWORK")
    row.icon:SetPoint("TOPLEFT",1,-1);row.icon:SetSize(18,18)
    row.icon:SetTexture(r.icon or "Interface\\Icons\\INV_Scroll_03")
    row.icon:SetTexCoord(.07,.93,.07,.93)
    local name=r.name..(r.recraft and " (Recraft)" or "")
    local title=label(row,name,25,1,width-27,"GameFontNormal")
    title:SetTextColor(.97,.88,.67)
    local h=math.max(21,title:GetStringHeight()+4)
    local function open() ns.Main.OpenTrackedRecipe(r.id,r.recraft) end
    row:SetScript("OnClick",function(self,button)
        if button=="RightButton" then
            ns.QuestWorkspace.Menu(self,{{"View recipe",open},{"Untrack recipe",function() remove(r) end}})
        elseif IsShiftKeyDown() then remove(r)
        else open() end
    end)
    U.Tooltip(row,name,{r.profession or "Professions","Click for details. Shift-click to untrack."})
    for _,m in ipairs(r.materials) do
        local b=U.New("Button",row,nil,"trackedMaterial")
        ns.Connected.TrackerRow(b,p.scroll)
        b:SetPoint("TOPLEFT",24,-h);b:SetWidth(width-24)
        local counts=tostring(m.have or "?").." / "..tostring(m.need or "?")
        local count=label(b,counts,0,0,width-28);right(count,2,0)
        local measured=count.GetUnboundedStringWidth and count:GetUnboundedStringWidth() or count:GetStringWidth()
        local digits=math.min(math.floor(width*.55),math.ceil(measured)+2)
        count:SetWordWrap(measured>digits)
        count:SetWidth(digits)
        local material=label(b,m.name,0,0,width-32-digits)
        if m.need and m.have and m.have>=m.need then
            count:SetTextColor(.54,.91,.55);material:SetTextColor(.70,.85,.68)
        else count:SetTextColor(1,.81,.46) end
        b:SetHeight(math.max(material:GetStringHeight(),count:GetStringHeight())+3)
        local item=m.id
        if item then p.items[item]=true end
        U.Tooltip(b,m.name,{"In bags / required    "..counts},item and "item:"..item)
        b:SetScript("OnClick",open)
        h=h+b:GetHeight()
    end
    if r.note or #r.materials==0 then
        local hint=label(row,r.note or "Open this profession to load materials.",24,h,width-26)
        hint:SetTextColor(.74,.80,.87);h=h+hint:GetStringHeight()+3
    end
    row:SetHeight(h)
    return y+h+6
end
local function recipes(p,width)
    if not p.dirty and p.width==width then return end
    local rows=ns.RecipeTracking.Rows()
    p.items={}
    U.Release(p.body);p.body:SetWidth(width)
    local height=0
    for _,r in ipairs(rows) do height=drawRecipe(p,r,height,width) end
    p.body:SetHeight(math.max(1,height))
    -- Reveal the first new watch. Keep a saved collapse for existing watches on login.
    if p.count==0 and #rows>0 then
        ns.char.professionsCollapsed=nil
        p.scroll:SetVerticalScroll(0)
    end
    p.count=#rows;p.width=width;p.dirty=nil
    if p.count==0 then return end
    p.header.title:SetText("Professions ("..#rows..")")
    p.header.title:SetWidth(width-66)
end

function X.Layout(f)
    local settings,p=ns.db.settings,f.professions
    local width=f:GetWidth()
    X.Tick(f)
    recipes(p,width)
    local tracked=p.count>0
    local show=tracked and not ns.char.professionsCollapsed
    p:SetShown(tracked)
    p.list:SetShown(show)
    local ph=0
    if tracked then
        p.header.title:SetTextColor(1,.88,.65)
        p.header.mark:SetTexture(show and "Interface\\Buttons\\UI-MinusButton-UP" or "Interface\\Buttons\\UI-PlusButton-UP")
        ph=math.max(24,p.header.title:GetStringHeight()+7)
        p.header:SetHeight(ph)
    end
    local timer=f.sleep:IsShown() and f.sleep:GetHeight()+3 or 0
    local collapsed=settings.questTrackerCollapsed
    local headerOnly=collapsed and not tracked
    local top=timer+27
    local height=math.max(settings.questTrackerHeight or 480,top+ph+(show and 152 or 88))
    -- Short quest lists leave room for more materials. With two long lists
    -- each keeps an independent viewport and reading position.
    -- Only a collapsed recipe header can share its row with the resize handle.
    local inset=tracked and not show and 4 or 21
    local gap=tracked and 3 or 0
    local room=height-top-ph-gap-inset
    local quests=collapsed and 0 or f.body:GetHeight()
    local reserved=show and math.min(p.body:GetHeight(),math.max(64,math.floor(room*.4))) or 0
    local questHeight=math.min(quests,room-reserved)
    local start=top+questHeight+gap
    local listHeight=show and math.min(p.body:GetHeight(),height-start-ph-inset) or 0
    f:SetHeight(headerOnly and top or collapsed and start+ph+listHeight+inset or height)
    f.header:ClearAllPoints();f.header:SetPoint("TOPLEFT",0,-timer);f.header:SetPoint("TOPRIGHT",headerOnly and -22 or 0,-timer)
    f.viewport:ClearAllPoints();f.viewport:SetPoint("TOPLEFT",0,-top)
    f.viewport:SetSize(width,math.max(1,questHeight))
    if not tracked then return end
    p:ClearAllPoints();p:SetPoint("TOPLEFT",0,-start);p:SetSize(width,ph+listHeight)
    if show then
        p.list:ClearAllPoints();p.list:SetPoint("TOPLEFT",0,-ph-2);p.list:SetSize(width,listHeight)
        ns.Connected.TrackerScroll(p.scroll,p.body)
    end
end

