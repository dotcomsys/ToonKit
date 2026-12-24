local addonName, ns = ...

local partyTooltipHooks={}
local function appendSources(tooltip,quest)
    if not ns.db or not ns.db.settings.modules.journey then return end
    local lines=ns.Journey.QuestSourceLines(quest)
    if #lines==0 then return end
    local seen,added={}
    local name=tooltip.GetName and ns.Safe(tooltip:GetName())
    if type(name)=="string" and tooltip.NumLines then
        for i=1,ns.Safe(tooltip:NumLines(),0) do
            local left=_G[name.."TextLeft"..i]
            local text=left and left.GetText and ns.Safe(left:GetText())
            if type(text)=="string" then seen[text]=true end
        end
    end
    for _,line in ipairs(lines) do
        if not seen[line] then tooltip:AddLine(line,.72,.86,1,true);seen[line]=true;added=true end
    end
    return added
end
local function addNativePartyProgress(owner,quest)
    quest=ns.Safe(quest)
    if not owner or type(quest)~="number" then return end
    for _,tooltip in pairs({GameTooltip,WorldMapTooltip}) do
        if tooltip.IsOwned and tooltip:IsOwned(owner) then
            local added=appendSources(tooltip,quest)
            if ns.UI.AppendQuestParty(tooltip,quest,owner) or added then tooltip:Show();return end
        end
    end
end
local function observeNativeQuestTooltips()
    -- The Forever tracker and map pins dispatch these after setting their tooltip owner.
    if not partyTooltipHooks.registry and EventRegistry and EventRegistry.RegisterCallback then
        for _,event in ipairs({"OnQuestBlockHeader.OnEnter","MapCanvas.QuestPin.OnEnter","QuestMapLogTitleButton.OnEnter"}) do
            EventRegistry:RegisterCallback(event,function(_,button,id) addNativePartyProgress(button,id) end,partyTooltipHooks)
        end
        partyTooltipHooks.registry=true
    end
    if type(hooksecurefunc)~="function" then return end
    if not partyTooltipHooks.registry and QuestObjectiveTracker and type(QuestObjectiveTracker.OnBlockHeaderEnter)=="function" and not partyTooltipHooks.tracker then
        hooksecurefunc(QuestObjectiveTracker,"OnBlockHeaderEnter",function(_,block)
            if block then addNativePartyProgress(block,block.id) end
        end)
        partyTooltipHooks.tracker=true
    end
    if not partyTooltipHooks.registry and not partyTooltipHooks.log and type(QuestMapLogTitleButton_OnEnter)=="function" then
        hooksecurefunc("QuestMapLogTitleButton_OnEnter",function(button)
            if not button then return end
            local info=ns.Safe(button.info)
            local quest=ns.Safe(button.questID) or type(info)=="table" and ns.Safe(info.questID)
            local index=ns.Safe(button.questLogIndex)
            if type(quest)~="number" and type(index)=="number" then
                quest=ns.Safe(ns.API.Call("C_QuestLog","GetQuestIDForLogIndex",index))
            end
            addNativePartyProgress(button,quest)
        end)
        partyTooltipHooks.log=true
    end
    if not partyTooltipHooks.map and type(TaskPOI_OnEnter)=="function" then
        hooksecurefunc("TaskPOI_OnEnter",function(pin)
            if pin then addNativePartyProgress(pin,ns.Safe(pin.questID)) end
        end)
        partyTooltipHooks.map=true
    end
end
ns.On("PLAYER_LOGIN",observeNativeQuestTooltips)
ns.On("ADDON_LOADED",function(name)
    if name=="Blizzard_WorldMap" or name=="Blizzard_QuestLog" or name=="Blizzard_ObjectiveTracker" or name=="Blizzard_UIPanels_Game" then observeNativeQuestTooltips() end
end)
local V={};ns.QuestWorkspace=V
local U=ns.UI
local function combat() return type(InCombatLockdown)=="function" and InCombatLockdown() end
local function native(name,...) return ns.API.Call("C_QuestLog",name,...) end
local function difficulty(q)
    local value=ns.Safe(ns.API.Call("C_PlayerInfo","GetContentDifficultyQuestForPlayer",q.id))
    if value~=nil and type(GetDifficultyColor)=="function" then
        local color=GetDifficultyColor(value)
        if type(color)=="table" then return ns.Safe(color.r,.9),ns.Safe(color.g,.87),ns.Safe(color.b,.79) end
    end
    return .9,.87,.79
end
local function records()
    local count=ns.Safe(native("GetNumQuestWatches"))
    if type(count)~="number" then return {},false end
    local byID={};for _,q in ipairs(ns.State.quests or {}) do byID[q.id]=q end
    local rows={}
    local current=ns.db.settings.questTrackerZone and ns.Safe(ns.API.Call("C_Map","GetBestMapForUnit","player"))
    local function zone(map)
        for _=1,5 do
            if type(map)~="number" or map<=0 then return end
            local info=ns.API.Call("C_Map","GetMapInfo",map)
            if type(info)~="table" or not Enum or not Enum.UIMapType then return map end
            local mapType=ns.Safe(info.mapType)
            if mapType==Enum.UIMapType.Zone or mapType==Enum.UIMapType.Dungeon then return map end
            local parent=ns.Safe(info.parentMapID)
            if type(parent)~="number" or parent<=0 or parent==map then return map end
            map=parent
        end
        return map
    end
    current=zone(current)
    for index=1,count do
        local id=ns.Safe(native("GetQuestIDForQuestWatchIndex",index))
        if type(id)=="number" then
            local q=byID[id] or {id=id,title=ns.Safe(native("GetTitleForQuestID",id),"Quest details loading"),objectives={}}
            if not current or zone(ns.Safe(native("GetMapForQuestPOIs",id)) or q.map)==current then rows[#rows+1]={
                quest=q,
                objectives=ns.Safe(native("GetQuestObjectives",id),q.objectives),
                complete=ns.Journey.ReadyToTurnIn(id),
                level=ns.Safe(native("GetQuestDifficultyLevel",id),q.level or 0),
                zone=q.header or "Other quests",
            } end
        end
    end
    table.sort(rows,function(a,b)
        if a.zone~=b.zone then return a.zone<b.zone end
        if a.level~=b.level then return a.level<b.level end
        return (a.quest.title or "")<(b.quest.title or "")
    end)
    return rows,true
end
function V.ClearFocus(id)
    if not id or ns.char.questFocus~=id then return false end
    if ns.char.customWaypoint and ns.char.customWaypoint.owner=="quest:"..id then ns.char.customWaypoint=nil end
    ns.char.questFocus=nil;ns.Navigation.Refresh();ns.Emit("STATE_CHANGED","journey")
    return true
end
function V.Untrack(q)
    if not C_QuestLog or type(C_QuestLog.RemoveQuestWatch)~="function" then return end
    ns.char.manuallyUntracked=ns.char.manuallyUntracked or {};ns.char.manuallyUntracked[q.id]=true
    C_QuestLog.RemoveQuestWatch(q.id);V.ClearFocus(q.id);V.UpdateTracker()
end
function V.Focus(q)
    if V.ClearFocus(q.id) then return end
    local point=ns.Navigation.QuestLocation(q.id)
    if not point then ns.Message("No native objective destination is available.");return end
    point.owner="quest:"..q.id;ns.char.customWaypoint=point;ns.char.questFocus=q.id
    ns.Navigation.Refresh();ns.Emit("STATE_CHANGED")
end
function V.Details(q)
    if type(QuestMapFrame_OpenToQuestDetails)=="function" then QuestMapFrame_OpenToQuestDetails(q.id)
    elseif type(OpenQuestLog)=="function" then OpenQuestLog() end
end
function V.OpenLog() if type(OpenQuestLog)=="function" then OpenQuestLog() end end
function V.Menu(anchor,items,width)
    width=width or 235
    if not V.menu then
        V.menu=CreateFrame("Frame",nil,UIParent,"BackdropTemplate");V.menu._managed=true;V.menu:SetFrameStrata("DIALOG")
        V.menu:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
    end
    local f=V.menu;U.Release(f);f.owner=anchor
    if not anchor.tkMenuHide then
        anchor.tkMenuHide=true;anchor:HookScript("OnHide",function(self) if V.menu and V.menu.owner==self then V.menu:Hide() end end)
    end
    f:ClearAllPoints();f:SetPoint("TOPRIGHT",anchor,"BOTTOMRIGHT");f:SetSize(width,#items*23+14)
    local y=7
    for i,entry in ipairs(items) do local action=entry
        local button=U.New("Button",f,nil,"questMenuEntry");button:SetWidth(width-16);button:SetPoint("TOPLEFT",8,-y)
        local label=U.Label(button,action[1],7,-4,width-30,"GameFontHighlightSmall")
        button:SetHeight(math.max(23,label:GetStringHeight()+8));y=y+button:GetHeight()
        button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        button:SetScript("OnClick",function() f:Hide();action[2]() end)
    end
    f:SetHeight(y+7);f:SetClampedToScreen(true);f:Show()
end
function V.QuestMenu(anchor,q,expanded)
    local id=q.id
    local actions={{"Show on map",function() V.Details(q) end},
        {ns.char.questFocus==id and "Unfocus quest" or "Focus quest destination",function() V.Focus(q) end}}
    if ns.db.settings.modules.journey then
        local J=ns.Journey
        for _,stop in ipairs(J.QuestSearchStops(id)) do
            local key=stop.key
            actions[#actions+1]={stop.name,function()
                -- A quest update may complete or reorder the objectives while
                -- this menu is open. Resolve by item again before moving a pin.
                for _,current in ipairs(J.QuestSearchStops(id)) do
                    if current.key==key then return ns.Navigation.FollowMarker(current,true) end
                end
                ns.Message("That objective is no longer active or could not be matched.")
            end}
        end
        local _,dungeon=J.ActiveDungeonQuest(id)
        if dungeon then
            actions[#actions+1]={"Quest guide - "..dungeon.name,function()
                local _,current=J.ActiveDungeonQuest(id)
                if current then ns.Main.OpenDungeonSource(current,{quest=id}) end
            end}
        end
    end
    actions[#actions+1]={"Untrack quest",function() V.Untrack(q) end}
    actions[#actions+1]={expanded and "Collapse objectives" or "Expand objectives",function()
        ns.char.questTrackerCollapsed[id]=expanded;V.UpdateTracker()
    end}
    V.Menu(anchor,actions)
end
local function collapse(onlyObjectives)
    ns.char.questTrackerCollapsed=ns.char.questTrackerCollapsed or {};ns.char.questTrackerZones=ns.char.questTrackerZones or {}
    for _,entry in ipairs(records()) do
        if onlyObjectives then ns.char.questTrackerCollapsed[entry.quest.id]=true else ns.char.questTrackerZones[entry.zone]=true end
    end
    V.UpdateTracker()
end
function V.AnchorTracker(f)
    local left,top=f:GetLeft(),f:GetTop();if not left or not top then return end
    f:ClearAllPoints();f:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",left,top)
end
local function trackerButton(f,parent,role)
    local b=U.New("Button",parent,nil,role)
    if role=="quest" or role=="zone" then ns.Connected.TrackerRow(b,f.viewport)
    else ns.Connected.RelayWheel(b,f.viewport) end
    f.wheelTargets[#f.wheelTargets+1]=b
    return b
end
function V.CreateTracker()
    if V.tracker then return end
    local f=CreateFrame("Frame",nil,UIParent);V.tracker=f;f:SetSize(320,480);f:SetMovable(true);f:SetResizable(true);f:SetClampedToScreen(true)
    f.background=f:CreateTexture(nil,"BACKGROUND");f.background:SetAllPoints();f.background:SetColorTexture(.04,.031,.02,.90)
    f:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-180,-250)
    local pos=ns.db.settings.positions.questTracker
    if pos then f:ClearAllPoints();f:SetPoint(pos.point,UIParent,pos.relative,pos.x,pos.y) end
    local header=CreateFrame("Button",nil,f);f.header=header
    header:SetHeight(24);header:RegisterForClicks("LeftButtonUp","RightButtonUp");header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart",function() if not combat() and (not ns.db.settings.locked or IsControlKeyDown()) then f:StartMoving() end end)
    header:SetScript("OnDragStop",function() f:StopMovingOrSizing();V.AnchorTracker(f);local a,_,b,x,y=f:GetPoint();ns.db.settings.positions.questTracker={point=a,relative=b,x=x,y=y} end)
    header:SetScript("OnClick",function(self,button)
        if button=="LeftButton" then ns.SetSetting("questTrackerCollapsed",not ns.db.settings.questTrackerCollapsed);return end
        V.Menu(self,{{"Collapse objectives",function() collapse(true) end},{"Collapse zones",function() collapse(false) end},{"Expand all",function() ns.char.questTrackerCollapsed={};ns.char.questTrackerZones={};V.UpdateTracker() end},{"Close menu",function() end}})
    end)
    local trim=header:CreateTexture(nil,"BACKGROUND")
    trim:SetPoint("BOTTOMLEFT",0,1);trim:SetPoint("BOTTOMRIGHT",0,1);trim:SetHeight(1)
    trim:SetColorTexture(.68,.50,.27,.8)
    f.title=U.Label(header,"Quests",0,-3,300,"GameFontNormal")
    f.title:SetTextColor(1,.88,.65);f.title:SetShadowColor(0,0,0,1);f.title:SetShadowOffset(1,-1)
    f.viewport=CreateFrame("ScrollFrame",nil,f)
    f.viewport.journalWheel=true
    f.body=CreateFrame("Frame",nil,f.viewport);f.body._managed=true;f.viewport:SetScrollChild(f.body)
    ns.ObjectiveExtras.Create(f)
    local size=CreateFrame("Button",nil,f);size:SetPoint("BOTTOMRIGHT");size:SetSize(20,20);size:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    size:SetScript("OnMouseDown",function() if not combat() and IsControlKeyDown() then f:StartSizing("BOTTOMRIGHT") end end)
    size:SetScript("OnMouseUp",function()
        f:StopMovingOrSizing()
        ns.db.settings.questTrackerWidth=math.max(240,f:GetWidth())
        if not ns.db.settings.questTrackerCollapsed then ns.db.settings.questTrackerHeight=math.max(140,f:GetHeight()) end
        V.UpdateTracker()
    end)
    U.Tooltip(size,"Resize tracker",{"Ctrl-drag. Header right-click: collapse and layout options."});V.AnchorTracker(f)
end
function V.ShowTracker(resetPosition)
    ns.db.settings.questTrackerEnabled=true
    ns.db.settings.questTrackerCollapsed=false
    if resetPosition then
        ns.db.settings.positions.questTracker=nil
        if V.tracker then
            V.tracker:ClearAllPoints()
            V.tracker:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-180,-250)
            V.AnchorTracker(V.tracker)
        end
    end
    V.UpdateTracker()
end
local nativeMask
local function syncNativeVisibility()
    local frame=_G.ObjectiveTrackerFrame
    if not frame or type(frame.GetAlpha)~="function" or type(frame.SetAlpha)~="function" then return end
    if not nativeMask or nativeMask.frame~=frame then
        local state={frame=frame}
        nativeMask=state
        if type(hooksecurefunc)=="function" then
            hooksecurefunc(frame,"SetAlpha",function(_,value)
                if nativeMask~=state or state.writing or state.restore==nil then return end
                value=ns.Safe(value)
                if type(value)=="number" and value~=0 then
                    state.restore=value
                    ns.After("questTrackerVisibility",syncNativeVisibility,0)
                end
            end)
        end
        if type(frame.HookScript)=="function" then
            frame:HookScript("OnShow",function()
                if nativeMask==state then ns.After("questTrackerVisibility",syncNativeVisibility,0) end
            end)
        end
    end
    local alpha=ns.Safe(frame:GetAlpha())
    if type(alpha)~="number" then return end
    local active=V.tracker and V.tracker:IsShown() and ns.db.settings.questTrackerEnabled~=false
    local requested
    if active then
        if nativeMask.restore==nil then nativeMask.restore=alpha end
        requested=0
    elseif nativeMask.restore~=nil then
        if alpha==0 then requested=nativeMask.restore end
        nativeMask.restore=nil
    end
    -- Opacity does not move the tracker or change Blizzard's module layout.
    if requested~=nil and alpha~=requested then
        nativeMask.writing=true
        local ok,err=pcall(frame.SetAlpha,frame,requested)
        nativeMask.writing=false
        if not ok then
            V.nativeTrackerMasked=false
            error(err)
        end
    end
    V.nativeTrackerMasked=active and nativeMask.restore~=nil or false
end
local function stopQuestTimers(frame)
    if frame.questTimerTicker then frame.questTimerTicker:Cancel();frame.questTimerTicker=nil end
end
local function updateQuestTimers(frame)
    if not frame:IsVisible() or not frame.viewport:IsShown() then stopQuestTimers(frame);return end
    local now,active=GetTime(),false
    for quest,label in pairs(frame.questTimerLabels or {}) do
        local deadline=frame.questDeadlines[quest]
        if deadline then
            local left=math.max(0,math.ceil(deadline-now))
            label:SetText(left>=3600 and string.format("%d:%02d:%02d",math.floor(left/3600),math.floor(left/60)%60,left%60)
                or string.format("%d:%02d",math.floor(left/60),left%60))
            if left<=30 then label:SetTextColor(1,.35,.25) else label:SetTextColor(1,.78,.35) end
            active=active or left>0
        end
    end
    if active and not frame.questTimerTicker then
        frame.questTimerTicker=C_Timer.NewTicker(1,function() updateQuestTimers(frame) end)
    elseif not active then stopQuestTimers(frame) end
end

-- The timer and recipe pane stay outside the scrolling quest body. Layout
-- may change even while the watched quests and their deadlines stay put.
local function reflow(f)
    ns.ObjectiveExtras.Layout(f)
    local view=f.viewport
    if view:IsShown() then
        ns.Connected.TrackerScroll(view,f.body)
        local wheel=view.limit>1 and ns.db.settings.questTrackerScroll==true
        if f.wheelEnabled~=wheel then
            view:EnableMouseWheel(wheel)
            for _,button in ipairs(f.wheelTargets) do button:EnableMouseWheel(wheel) end
            f.wheelEnabled=wheel
        end
    end
end
function V.UpdateTracker()
    if not ns.db or not ns.char then return end
    if not combat() then
        V.CreateTracker()
    end
    local f=V.tracker
    if not f then return end
    f:SetShown(ns.db.settings.questTrackerEnabled~=false)
    syncNativeVisibility()
    if not f:IsShown() then stopQuestTimers(f);return end
    f.background:SetShown(ns.db.settings.trackerTransparent==false)
    local width=math.max(240,ns.db.settings.questTrackerWidth or 320);local height=math.max(140,ns.db.settings.questTrackerHeight or 480)
    f:SetWidth(width);f.title:SetWidth(width-20)
    f:SetScale((ns.db.settings.windowScales or {}).questTracker or ns.db.settings.scale or 1)
    local rows,known=records();f.title:SetText((ns.db.settings.questTrackerCollapsed and "+ " or "- ").."Quests ("..(known and #rows or "?")..")")
    f.viewport:SetShown(not ns.db.settings.questTrackerCollapsed)
    if ns.db.settings.questTrackerCollapsed then
        f.drawSignature=nil;stopQuestTimers(f);reflow(f);return
    end
    ns.char.questTrackerCollapsed=ns.char.questTrackerCollapsed or {};ns.char.questTrackerZones=ns.char.questTrackerZones or {}
    local settings=ns.db.settings
    local signature={width,height,settings.textScale or 1,f:GetScale(),ns.State.level or 0,ns.char.questFocus or 0,
        tostring(settings.questTrackerZone),tostring(settings.questTrackerScroll),tostring(known)}
    f.questDeadlines={}
    local now=GetTime()
    for _,entry in ipairs(rows) do
        local q=entry.quest
        local zoneClosed=ns.char.questTrackerZones[entry.zone]
        local questClosed=ns.char.questTrackerCollapsed[q.id]
        if not zoneClosed then
            local total,elapsed=ns.API.Call("C_QuestLog","GetTimeAllowed",q.id)
            total,elapsed=ns.Safe(total),ns.Safe(elapsed)
            if type(total)=="number" and total>0 and total<math.huge and type(elapsed)=="number" and elapsed>=0 and elapsed<math.huge then
                f.questDeadlines[q.id]=now+math.max(0,total-elapsed)
            end
        end
        signature[#signature+1]=table.concat({q.id,q.title,entry.zone,entry.level,tostring(entry.complete),tostring(zoneClosed),tostring(questClosed),tostring(f.questDeadlines[q.id]~=nil)},"\030")
        if not zoneClosed and not questClosed and not entry.complete then
            for _,objective in ipairs(entry.objectives or {}) do
                signature[#signature+1]=tostring(ns.Safe(objective.finished))..":"..ns.Safe(objective.text,"")
            end
        end
    end
    signature=table.concat(signature,"\031")
    if f.drawSignature==signature then reflow(f);updateQuestTimers(f);return end
    f.drawSignature=nil
    f.wheelTargets={};f.wheelEnabled=nil
    U.Release(f.body);f.body:SetWidth(width)
    f.questTimerLabels={}
    local zones,order={},{}
    for _,entry in ipairs(rows) do if not zones[entry.zone] then zones[entry.zone]={};order[#order+1]=entry.zone end;table.insert(zones[entry.zone],entry) end
    local y=0
    for _,zone in ipairs(order) do local name=zone
        local closed=ns.char.questTrackerZones[name]
        local z=trackerButton(f,f.body,"zone");z:SetPoint("TOPLEFT",0,-y);z:SetSize(width,24)
        z.symbol=z.symbol or z:CreateTexture(nil,"ARTWORK");z.symbol:SetSize(12,12);z.symbol:SetPoint("TOPLEFT",0,-2)
        z.symbol:SetTexture(closed and "Interface\\Buttons\\UI-PlusButton-UP" or "Interface\\Buttons\\UI-MinusButton-UP")
        local heading=U.Label(z,name.." ("..#zones[name]..")",17,0,width-20,"GameFontNormal");heading:SetTextColor(1,.82,.3);heading:SetShadowColor(0,0,0,1);heading:SetShadowOffset(1,-1)
        local headingHeight=math.max(24,heading:GetStringHeight()+4)
        z:SetHeight(headingHeight)
        z:SetScript("OnClick",function() ns.char.questTrackerZones[name]=not ns.char.questTrackerZones[name];V.UpdateTracker() end);y=y+headingHeight+2
        if not closed then for _,entry in ipairs(zones[name]) do
            local q=entry.quest;local expanded=not ns.char.questTrackerCollapsed[q.id]
            local b=trackerButton(f,f.body,"quest");b:SetPoint("TOPLEFT",15,-y);b:SetWidth(width-15);b:RegisterForClicks("LeftButtonUp","RightButtonUp")
            local timerWidth=f.questDeadlines[q.id] and math.min(width/3,64*(settings.textScale or 1)) or 0
            local title=U.Label(b,"["..(entry.level>0 and entry.level or "?").."] "..q.title..(entry.complete and " (Complete)" or ""),32,0,width-62-timerWidth,"GameFontNormal")
            title:SetTextColor(difficulty(q));title:SetShadowColor(0,0,0,1);title:SetShadowOffset(1,-1)
            if timerWidth>0 then
                local timer=U.Label(b,"",0,0,timerWidth,"GameFontHighlightSmall")
                timer:ClearAllPoints();timer:SetPoint("TOPRIGHT",-5,0)
                timer:SetJustifyH("RIGHT");timer:SetWordWrap(false)
                timer:SetShadowColor(0,0,0,1);timer:SetShadowOffset(1,-1)
                f.questTimerLabels[q.id]=timer
            end
            local h=title:GetStringHeight()+4
            local chevron=trackerButton(f,b,"collapse");chevron:SetPoint("TOPLEFT",0,-2);chevron:SetSize(12,12)
            chevron:SetNormalTexture(expanded and "Interface\\Buttons\\UI-MinusButton-UP" or "Interface\\Buttons\\UI-PlusButton-UP")
            local focus=trackerButton(f,b,"focusQuest");focus:SetPoint("TOPLEFT",14,-1);focus:SetSize(15,15)
            focus:SetNormalTexture("Interface\\Buttons\\UI-RadioButton")
            local focused=ns.char.questFocus==q.id
            focus:GetNormalTexture():SetTexCoord(focused and .5 or 0,focused and .75 or .25,0,1)
            focus:SetScript("OnClick",function() V.Focus(q) end)
            U.Tooltip(focus,focused and "Unfocus quest" or "Focus quest destination",nil,nil,q.id)
            chevron:SetScript("OnClick",function() ns.char.questTrackerCollapsed[q.id]=not ns.char.questTrackerCollapsed[q.id];V.UpdateTracker() end)
            if expanded then
                local lines={};for _,o in ipairs(entry.objectives or {}) do
                    lines[#lines+1]=(ns.Safe(o.finished)==true and "|cff80c080" or "|cffdeded0")..ns.Safe(o.text,"Objectives loading").."|r"
                end
                local t=U.Label(b,entry.complete and "Ready to turn in" or #lines>0 and table.concat(lines,"\n") or "Objectives loading",44,-h,width-74,"GameFontHighlightSmall");t:SetShadowColor(0,0,0,1);t:SetShadowOffset(1,-1);h=h+t:GetStringHeight()+3
            end
            b:SetHeight(h)
            b:SetScript("OnClick",function(self,button)
                if button=="RightButton" then V.QuestMenu(self,q,expanded)
                elseif IsShiftKeyDown() then
                    local chat=type(ChatEdit_GetActiveWindow)=="function" and ChatEdit_GetActiveWindow()
                    local link=native("GetQuestLink",q.id)
                    if chat then
                        if not link and type(GetQuestLink)=="function" then link=ns.Safe(GetQuestLink(q.id)) end
                        if link then chat:Insert(link) else ns.Message("The native quest link is unavailable.") end
                    else V.Untrack(q) end
                else V.Details(q) end
            end)
            U.Tooltip(b,q.title,{"Drag to scroll. Click for quest details. Right-click for directions and options. Shift-click to untrack or link in chat."},nil,q.id)
            -- Resolve current objectives at hover time. Replacing the pooled
            -- button's script avoids accumulating hooks as the tracker redraws.
            local enter=b:GetScript("OnEnter")
            b:SetScript("OnEnter",function(self)
                enter(self)
                if GameTooltip:IsOwned(self) and appendSources(GameTooltip,q.id) then GameTooltip:Show() end
            end)
            y=y+h+5
        end end
    end
    if #rows==0 then
        local empty=ns.db.settings.questTrackerZone and "No watched quests mapped to this area." or "No watched quests."
        U.Label(f.body,known and empty or "Native watched quests are unavailable.",0,0,width,"GameFontHighlightSmall");y=24
    end
    f.body:SetHeight(math.max(1,y))
    reflow(f)
    f.drawSignature=signature
    updateQuestTimers(f)
end
ns.Listen("SLEEPING_BAG_CHANGED",function()
    local f=V.tracker
    if f and f:IsShown() and ns.ObjectiveExtras.Tick(f) then reflow(f) end
end)
local function refreshRecipes()
    local f=V.tracker
    if not f then return end
    f.professions.dirty=true
    ns.After("recipeTrackerRefresh",function()
        if f:IsShown() and f.professions.dirty then reflow(f) end
    end,.12)
end
ns.Listen("TRACKED_RECIPES_CHANGED",refreshRecipes)
ns.Listen("PROFESSION_DATA_CHANGED",refreshRecipes)
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"inventory","identity") then refreshRecipes() end
end)
ns.Listen("ITEM_DATA_READY",function(ids)
    local p=V.tracker and V.tracker.professions
    if p and p.items and type(ids)=="table" then
        for id in pairs(ids) do if p.items[id] then refreshRecipes();return end end
    end
end)
for _,event in ipairs({"PLAYER_REGEN_ENABLED","PLAYER_ENTERING_WORLD","QUEST_LOG_UPDATE","QUEST_WATCH_LIST_CHANGED","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED"}) do ns.On(event,function() ns.After("questTrackerRefresh",V.UpdateTracker) end) end
ns.On("ADDON_LOADED",function(loaded)
    if loaded=="Blizzard_ObjectiveTracker" then ns.After("questTrackerRefresh",V.UpdateTracker) end
end)
local function refreshWatchedObjectives()
    if V.tracker and V.tracker:IsShown() then ns.After("questTrackerRefresh",V.UpdateTracker,.35) end
end
ns.On("QUEST_WATCH_UPDATE",refreshWatchedObjectives)
local function refreshWatchedZone()
    if ns.db and ns.db.settings.questTrackerZone then refreshWatchedObjectives() end
end
ns.On("ZONE_CHANGED_NEW_AREA",refreshWatchedZone)
ns.On("ZONE_CHANGED",refreshWatchedZone)
ns.On("QUEST_REMOVED",function(id) if ns.char then V.ClearFocus(ns.Safe(id)) end end)
ns.On("UNIT_QUEST_LOG_CHANGED",function(unit)
    if ns.Safe(unit)=="player" then refreshWatchedObjectives() end
end)
ns.Listen("SETTINGS_CHANGED",function()
    if V.tracker then V.tracker.professions.dirty=true;V.tracker.drawSignature=nil end
    ns.After("questTrackerRefresh",V.UpdateTracker)
end)
ns.Listen("STATE_CHANGED",function(kind) if ns.Changed(kind,"quests","identity","watch") then ns.After("questTrackerRefresh",V.UpdateTracker,0.25) end end)

ns.On("QUEST_ACCEPTED",function(first,second)
    if not ns.char or ns.db.settings.questTrackerAutoWatch==false then return end
    local id=ns.Safe(second) or ns.Safe(first)
    if type(id)=="number" and C_QuestLog and C_QuestLog.AddQuestWatch then
        ns.char.manuallyUntracked=ns.char.manuallyUntracked or {};ns.char.manuallyUntracked[id]=nil
        C_QuestLog.AddQuestWatch(id)
    end
end)

ns.On("QUEST_WATCH_LIST_CHANGED",function(id,added)
    if not ns.char then return end
    if ns.Safe(added)==false then V.ClearFocus(ns.Safe(id)) end
    ns.Emit("STATE_CHANGED","watch")
end)

-- The client controls which world objects sparkle. Only touch the native
-- fallback effect, leaving outline mode and other highlights to the player.
do
    local effect="outlineModeShowLootEffectWhenDisabled"
    local writing,preset
    local function readEffect()
        local get=C_CVar and C_CVar.GetCVar or GetCVar
        if not ns.API.Client().supported or type(get)~="function" then return end
        local ok,value=pcall(get,effect)
        value=ok and ns.Safe(value)
        if value=="0" or value=="1" then return value end
    end
    local function writeEffect(value)
        local set=C_CVar and C_CVar.SetCVar or SetCVar
        if type(set)~="function" then return false end
        writing=true
        local ok=pcall(set,effect,value)
        writing=nil
        return ok and readEffect()==value
    end
    local function disable(message)
        ns.db.settings.questSparkles=false
        ns.Message(message)
        ns.Emit("STATE_CHANGED","questSparkles")
    end
    local function apply()
        local enabled=ns.db.settings.questSparkles==true
        local prior=ns.db.questSparklesPrior
        local refresh=preset
        preset=nil
        if not enabled and not prior then return end
        local current=readEffect()
        if not enabled then
            -- Restore only a value we actually replaced and still own.
            if prior=="0" and (not current or current=="1" and not writeEffect("0")) then
                ns.Message("Unable to restore the previous quest sparkle setting. ToonKit will retry on login.")
                return
            end
            ns.db.questSparklesPrior=nil
        elseif prior and current=="0" and not refresh then
            -- A separate change to this effect takes precedence over ToonKit.
            ns.db.questSparklesPrior=nil
            disable("Quest sparkles were turned off outside ToonKit. Keeping that choice.")
        elseif current=="1" or current=="0" and writeEffect("1") then
            -- Keep the original value across reloads and graphics presets.
            ns.db.questSparklesPrior=prior or current
        else
            disable("Quest sparkles are unavailable. The game could not read or enable the effect.")
        end
    end
    local function update()
        if ns.db and (ns.db.settings.questSparkles or ns.db.questSparklesPrior) then
            ns.OutOfCombat("questSparkles",apply)
        end
    end
    ns.On("PLAYER_LOGIN",update)
    ns.Listen("SETTINGS_CHANGED",function(key)
        if not key or key=="questSparkles" then update() end
    end)
    ns.On("CVAR_UPDATE",function(name)
        if writing or not ns.db or not ns.db.settings.questSparkles then return end
        name=ns.Safe(name)
        if type(name)~="string" then return end
        name=name:lower():gsub("_","")
        -- Presets can reset the effect and publish several events together.
        if name=="graphicsquality" or name=="raidgraphicsquality" then preset=true
        elseif name~=effect:lower() then return end
        ns.After("questSparkles",update,.35)
    end)
end
