local addonName, ns = ...

local U,M,J=ns.UI,ns.Main,ns.Journey

local actionIcons

local function at(widget,x,y) widget:SetPoint("TOPLEFT",x,y);return widget end
function M.JourneyObjectiveAmount(title,amount)
    if type(title)~="string" or type(amount)~="string" then return amount end
    local count,objective=amount:match("^%s*(%d+%s*/%s*%d+)%s+(.+)$")
    if not count then return amount end
    local key=title:lower():gsub("[^%w]","")
    local target=objective:lower():gsub("[^%w]","")
    for _,verb in ipairs({"complete","defeat","kill","collect","obtain"}) do
        if key:sub(1,#verb)==verb then key=key:sub(#verb+1);break end
    end
    for _,suffix in ipairs({"slain","killed","defeated","collected","obtained"}) do
        if target:sub(-#suffix)==suffix then target=target:sub(1,-#suffix-1);break end
    end
    return key~="" and key==target and count or amount
end

function M.OpenJourneyPage(page,query,section)
    return M.OpenPage("Journey",function()
        M.journeyPage=page=="Routes" and "Now" or page or "Now"
        M.routePicker=page=="Routes";M.routeStep=nil;M.preparationOpen=false
        if page=="Routes" then M.routeQuery=query or "";M.routePreview=ns.char.route end
        if page=="Campaign" then M.campaignBand=nil end
        if page=="Planning" and section then M.tripPlanningSection=section end
    end)
end

function M.DungeonPreparationLink(route,goal)
    local access,grouped=ns.TripPlanning.UpperPreparation(goal)
    if access then
        M.Heading("Prepare for Upper Blackrock Spire")
        M.Line("One group member with a finished Seal of Ascension can open the door.","GameFontHighlightSmall")
        for _,action in ipairs(access) do M.Line(action,"GameFontHighlightSmall") end
        if grouped then M.Action("Our group can open UBRS",ns.TripPlanning.ConfirmUpperAccess,220) end
        M.Action("View Blackrock Spire quest chains",function()
            M.tripPriorityDungeon="blackrock-spire"
            M.tripPrepSelection=nil;M.tripPrepSelectionIdentity=nil
            M.OpenJourneyPage("Planning",nil,"Dungeon trips")
        end,260)
        return
    end
    local slug=ns.TripPlanning.DungeonRouteSlug(route)
    local nextRow=ns.TripPlanning.DungeonNext(slug,route.planQuest or goal and goal.quest)
    if nextRow then
        local row=M.Row("Dungeon prep - "..nextRow.action,"View quest chains",function()
            M.tripPriorityDungeon=slug
            M.tripPrepSelection=nil;M.tripPrepSelectionIdentity=nil
            M.OpenJourneyPage("Planning",nil,"Dungeon trips")
        end)
        if row and nextRow.goal and nextRow.goal.quest then
            row:EnableMouse(true)
            U.Tooltip(row,nextRow.action,{nextRow.blocked or nextRow.note or "View the full quest chain."},nil,nextRow.goal.quest)
        end
    end
end

local function openJourney()
    local view=J.View()
    M.OpenPage("Journey",function()
        M.journeyPage="Now";M.routePicker=false;M.routeStep=nil;M.preparationOpen=false
        M.journeyGoalKey=view.goal and view.goal.id or view.title
        M.journeyNotes=true
    end)
end

function M.JourneyOptions(command)

    if command=="routes" or command=="dungeons" then return M.OpenJourneyPage("Routes",command=="dungeons" and "dungeon" or "") end
    if command=="review" then return M.OpenJourneyPage("Review") end
    if command=="timing" then return M.OpenJourneyPage("Timing") end
    if command=="history" then return M.OpenJourneyPage("History") end
    if command=="planning" then return M.OpenJourneyPage("Planning") end
    local view=J.View()

    if view.paused and (command=="skip" or command=="confirm") then ns.Message("Resume Journey before changing the current action.");return end

    if command=="automatic" then M.routePicker=false;M.journeyPage="Now";J.Automatic()

    elseif command=="skip" then if view.goal then J.Skip(view) elseif view.index then J.Mark(view.index,"skipped") end

    elseif command=="retrack" then J.Retrack()

    elseif command=="undo" then J.Undo()

    elseif command=="confirm" then J.Confirm(view)

    elseif command=="refresh" then ns.State.Refresh("all") end

    if command=="guide" then ns.SetSetting("guide",true) end

    M.Render()

end

local commands={{value="timing",label="My route timings"},{value="planning",label="Plan class quests and dungeon trips"},{value="guide",label="Show floating guide"},{value="review",label="Review route steps"},{value="history",label="My recorded quest history"},{value="routes",label="Choose a different route"},{value="dungeons",label="Dungeon quest routes"},{value="automatic",label="Choose automatically for my character"},{value="skip",label="Skip this action"},{value="undo",label="Undo my last action"},{value="retrack",label="Retrack skipped actions in this guide"},{value="confirm",label="Confirm current action manually"},{value="refresh",label="Refresh game data"}}

function M.JourneyTools(parent,width,floating,icon)
    local function openTools(button)
        local choices={}
        local function add(label,command)
            choices[#choices+1]={label,function() M.JourneyOptions(command) end}
        end
        if floating then
            add("Undo last manual action","undo")
            add("Review route","review")
            add("Choose a guide","routes")
        end
        if ns.Travel.returnDoor then
            choices[#choices+1]={"Return to the entrance",function()
                local p=ns.Travel.returnDoor
                if p then ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,z=p.z,passage=p.label,returnToDoor=true},false) end
            end}
        end
        local crossing=ns.Travel.pendingOpening
        if crossing and (crossing==ns.Travel.returnDoor or GetTime()-crossing.observed<=90) then
            local caption=crossing.kind=="exit" and "Save last exit" or "Save last entrance"
            choices[#choices+1]={caption..string.format(" - %.1f, %.1f",crossing.x*100,crossing.y*100),
                function() ns.Travel.SaveOpening(crossing) end}
        end
        choices[#choices+1]={"Zone entrances and flight times",function() M.OpenJourneyPage("Travel") end}
        add("Quest priorities and raid preparation","planning")
        add("Quest history","history")
        add("Route timings","timing")
        add("Retrack skipped actions","retrack")
        choices[#choices+1]={"Guide settings",function() M.OpenSettings("Journey","Guide") end}
        ns.QuestWorkspace.Menu(button,choices,250)
    end
    if icon then return U.IconButton(parent,icon,"Guide tools",openTools,width) end
    return U.Button(parent,"Guide tools",width,openTools)
end

-- Share the same quest-state markers in the journal and floating guide.

function M.JourneyIcon(goal,done,evidence)

    if evidence=="skipped" then return "Interface\\Buttons\\UI-GroupLoot-Pass-Up" end

    local kind=goal and goal.t

    if kind=="accept" then return evidence=="native-accepted" and "Interface\\GossipFrame\\IncompleteQuestIcon" or "Interface\\GossipFrame\\AvailableQuestIcon" end

    if kind=="turnin" then

        local ready=done or goal.quest and ns.Safe(ns.API.Call("C_QuestLog","IsComplete",goal.quest),false)

        return ready and "Interface\\GossipFrame\\ActiveQuestIcon" or "Interface\\GossipFrame\\IncompleteQuestIcon"

    end

    if done then return "Interface\\RaidFrame\\ReadyCheck-Ready" end

    if (kind=="kill" or kind=="collect" or kind=="interact") and actionIcons and actionIcons[kind] then return actionIcons[kind] end
    if goal and goal.quest then return "Interface\\GossipFrame\\IncompleteQuestIcon" end

    return actionIcons and actionIcons[kind] or "Interface\\Icons\\INV_Misc_Map_01"

end

function M.JourneyRowDetail(row,goal,done,evidence,width,iconX,iconY)

    local detail=J.ObjectiveDetail(goal)

    row.icon:SetTexture(M.JourneyIcon(goal,done,evidence))

    if not row.itemButton then

        row.itemButton=CreateFrame("Button",nil,row);row.itemButton:SetSize(22,22)

        row.itemButton.art=row.itemButton:CreateTexture(nil,"ARTWORK");row.itemButton.art:SetAllPoints()

    end

    row.itemButton:ClearAllPoints();row.itemButton:SetPoint("TOPLEFT",iconX+21,iconY)

    row.itemButton:SetShown(detail.item~=nil)

    if detail.item then

        row.itemButton.art:SetTexture(detail.icon or "Interface\\Icons\\INV_Misc_Bag_08")

        U.Tooltip(row.itemButton,detail.name,{detail.fullSource or detail.source or "Required by this route action."},detail.link,goal and goal.quest)

    end

    local inset=iconX+(detail.item and 50 or 24)

    row.source=row.source or U.Label(row,"",inset,0,width-inset,"GameFontHighlightSmall")

    row.source:SetWidth(math.max(40,width-inset));row.source:SetText(ns.UI.DisplayText(detail.source or ""));row.source:SetShown(detail.source~=nil)

    return inset,detail.source and row.source:GetStringHeight()+5 or 0

end

function M.JourneyBranchChoices(view)
    local conditions=view.goal and view.goal.soloWhen or view.step and view.step.soloWhen or {}
    for _,condition in ipairs(conditions) do
        if condition.k=="group" or condition.k=="dungeon" and not J.Speedrunning() then
            local key=condition.k..":"..tostring(condition.q or condition.map)
            if (ns.char.sourceRouteChoices or {})[key]==nil and ns.SoloRoutes.Condition(condition)==nil then
                M.Line(condition.k=="group" and "This guide has an optional group quest (#"..condition.q..")." or "This guide offers an optional dungeon branch: "..(condition.name or "Dungeon #"..condition.map),"GameFontNormal")
                M.Line("Choose whether to include it. Your choice does not complete any quests.","GameFontHighlightSmall")
                local controls=U.Options(M.body,{{value=true,label="Include this branch"},{value=false,label="Leave it out"}},nil,M.width-16,function(value)
                    ns.char.sourceRouteChoices=ns.char.sourceRouteChoices or {};ns.char.sourceRouteChoices[key]=value;ns.Emit("STATE_CHANGED")
                end)
                controls:SetPoint("TOPLEFT",8,M.y);M.y=M.y-controls:GetHeight()-12
                return true
            end
        end
    end
    return false
end

function M.Journey()

    if not ns.db.settings.modules.journey then M.Line("Journey is turned off.");M.Action("Enable Journey",function() ns.db.settings.modules.journey=true;ns.Emit("SETTINGS_CHANGED");ns.Emit("STATE_CHANGED") end,190);return end

    if M.journeyPage=="Planning" then

        M.Action("Back to my current action",function() M.journeyPage="Now";M.Render() end,240)

        M.RoutePlanning();return

    end

    if M.journeyPage=="History" then

        M.Action("Back to my current action",function() M.journeyPage="Now";M.Render() end,240)

        M.Line("My recorded quest history","GameFontNormalLarge")

        M.Line("Recorded locally from acceptance and turn-in events while ToonKit is running. Locations are your position at the event.","GameFontHighlightSmall")

        local history=ns.char.questHistory or {}

        local selected=M.Choose(history,"questHistorySelection","Choose a quest event",function(r) return (r.kind=="turnedIn" and "Turned in: " or "Accepted: ")..ns.QuestSupplies.Name(r.id) end)

        if not selected then M.Line("No events recorded yet. Older completion flags do not contain dates or order.") else

            local r=history[selected];M.Heading(ns.QuestSupplies.Name(r.id))

            M.Line((r.time and type(date)=="function" and date("%Y-%m-%d %H:%M",r.time) or "Time unavailable").." | Level "..(r.level or "?").." | Quest #"..r.id)

        end

        return

    end

    if M.routePicker or M.journeyPage=="Review" then

        M.Action("Back to my current action",function() M.routePicker=false;M.journeyPage="Now";M.scroll:SetVerticalScroll(0);M.Render() end,240)

        M.JourneyReview();return

    end

    local view=J.View()

    M.Line(view.route.name,"GameFontNormalLarge")

    M.Line(ns.State.className.."  |  "..view.progress.."  |  "..view.status,"GameFontHighlightSmall")

    M.DungeonPreparationLink(view.route,view.goal)

    if ns.SoloRoutes then
        for _,route in ipairs(J.Routes()) do
            if route.id~=view.route.id then
                local pickup=ns.SoloRoutes.CampingPickup(route)
                if pickup then
                    M.Row(pickup.title.." - "..route.name,"Open guide",function() J.Select(route.id,"manual") end)
                    break
                end
            end
        end
    end

    if M.journeyDetails then
    M.Line(view.route.live and "Live quest log" or "Source guide: "..(view.route.source or "Unrecorded source"),"GameFontHighlightSmall")
    if view.classRoute then local detour=view.classRoute

        M.Row(view.classReminder,"Follow class quest",function() J.Select(detour.id) end)

    end

    local gaps=not J.Speedrunning() and ns.TripPlanning.ZoneGaps(view.route) or {}

    local preparationShown=M.preparationOpen==true or (not ns.db.settings.simpleUI and M.preparationOpen~=false)
    if not J.Speedrunning() and (not ns.db.settings.simpleUI or #gaps>0) then
        M.Row("Optional preparation: "..#gaps.." quest(s) to review.",preparationShown and "Hide preparation" or "Show preparation",function() M.preparationOpen=not preparationShown;M.Render() end)
    end

    local outside=J.QuestsOutsideRoute(view.route)

    if #outside>0 then

        M.Row(#outside.." quest(s) in your log are not covered by the remaining route. First: "..outside[1].title,"Follow quest log",function() J.Select("live") end)

    end

    M.y=M.y-12

    if view.route.category~="Dungeon" then

        local dungeon,count=J.DungeonSuggestion()

        if dungeon then M.Row(dungeon.name.." | "..count.." in your quest log","Follow quests",function() J.Select(dungeon.id) end) end

    end

    end -- Optional route suggestions
    if not view.bundle and view.step and view.step.text and view.step.text~=view.title then M.Line(view.step.text,"GameFontNormalLarge") end

    local objectives={};for i,objective in ipairs(view.objectives or {}) do if i<=3 then objectives[#objectives+1]=objective end end

    if #objectives==0 then M.Heading(view.title) end

    for i,objective in ipairs(objectives) do

        local row=U.New("Button",M.body,"BackdropTemplate","journeyObjective");row:SetPoint("TOPLEFT",8,M.y);row:SetSize(M.width-16,38)

        row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8});row:SetBackdropColor(objective.current and .16 or .055,objective.current and .12 or .05,.035,1);row:SetBackdropBorderColor(.35,.27,.12,1)

        row.icon=row.icon or row:CreateTexture(nil,"ARTWORK");row.icon:SetSize(16,16);row.icon:SetPoint("TOPLEFT",10,-12);row.icon:SetTexture(M.JourneyIcon(objective.goal,objective.done,objective.evidence))

        local inset,sourceHeight=M.JourneyRowDetail(row,objective.goal,objective.done,objective.evidence,M.width-32,10,-10)

        local label=U.Label(row,(objective.evidence=="skipped" and "Skipped: " or "")..(objective.taskTitle or objective.text)..(objective.amount and "  "..objective.amount or ""),inset,-10,M.width-inset-(objective.bundled and 122 or 108),objective.current and "GameFontNormalLarge" or "GameFontHighlight");label:SetWordWrap(true)

        local members=M.RenderTaskMembers(row,objective.bundled and objective or nil,M.width-40,label:GetStringHeight()+18)

        row.source:ClearAllPoints();row.source:SetPoint("TOPLEFT",inset,-14-label:GetStringHeight()-members)

        local height=math.max(40,label:GetStringHeight()+20+sourceHeight+members);row:SetHeight(height);M.y=M.y-height-3

        row:SetScript("OnClick",function() if objective.current then J.Destination() else J.GoalWaypoint(objective.goal) end end)

        local skip=U.Button(row,objective.bundled and "Skip task" or "Skip",objective.bundled and 100 or 58,function() local current=J.View();if current.goal and current.goal.id==objective.goal.id then J.Skip(current) end end)

        skip:SetPoint("TOPRIGHT",-8,-8);skip:SetShown(objective.current and not objective.done);skip:SetEnabled(not view.paused)

        if objective.bundled then U.Tooltip(skip,"Skip task",{"Skip the unfinished objectives in this task. Quests stay in your quest log. Undo restores the task."})

        else U.Tooltip(skip,"Skip, not complete",{"Move on without marking this quest completed. Unaccepted dependent quests in this route are skipped too. Undo restores this action."}) end

        U.Tooltip(row,objective.text,{objective.done and (objective.evidence=="skipped" and "Skipped manually; this is not a completed objective." or objective.evidence=="manual" and "Marked manually." or objective.evidence=="native-accepted" and "Quest accepted; its objectives and turn-in are separate route actions." or "Completion recorded by the existing quest/route evidence.") or objective.current and view.hint or "Upcoming objective. Click to show its destination."},nil,objective.goal and objective.goal.quest)

    end

    M.y=M.y-10

    if view.contact then M.Line(view.contact) end

    if view.quest then M.Line(view.quest,"GameFontHighlightSmall") end

    if view.amount then M.Line("Progress: "..view.amount,"GameFontNormal") end

    local fresh=J.NoteFilter(view.title,view.contact,view.quest)
    local instructions=fresh(view.travelInstructions or view.note)
    if instructions then M.Line(instructions) end

    if view.travelItinerary then M.Line("Travel itinerary","GameFontNormal");M.Line(view.travelItinerary) end

    local hint=fresh(view.hint)
    if hint then M.Line(hint,"GameFontHighlightSmall") end

    if M.journeyDetails and #(view.scheduledLater or {})>0 then

        M.Line("Accepted quests scheduled for later","GameFontNormal")

        for i=1,math.min(2,#view.scheduledLater) do M.Line(view.scheduledLater[i].text,"GameFontHighlightSmall") end

    end

    if M.journeyDetails and view.tripReminder then M.Line(view.tripReminder,"GameFontNormal") end

    if M.journeyDetails and view.serviceReminder and not view.service then M.Line(view.serviceReminder,"GameFontNormal") end
    if view.goal and view.goal.t=="vendor" and ns.InventoryActions.merchantOpen then
        M.Action("Review gray-item sales",function() ns.InventoryActionView.Show("sell",{query="junk"}) end,240)
        M.Action("Open bags to choose items",function() ns.Inventory.Show() end,240)
    end

    if view.prerequisite then M.Line("Pickup: "..J.GoalText(view.pickup),"GameFontNormal") end

    M.y=M.y-10

    local point=view.point

    if point then

        local info=ns.API.Call("C_Map","GetMapInfo",point.map)

        M.Line((point.handoff and "Travel handoff: " or point.native and "Quest area: " or "Destination: ")..(info and ns.Safe(info.name) or "Map #"..point.map)..string.format("  %.1f, %.1f",point.x*100,point.y*100),"GameFontNormalSmall")

    end

    local map=at(U.Button(M.body,view.pickup and "Show prerequisite" or point and "Show destination" or view.goal and view.goal.quest and "Open quest" or "Written directions",180,function() J.Destination() end),10,M.y)

    map:SetEnabled(not view.paused and (point~=nil or view.pickup~=nil or view.goal and view.goal.quest~=nil))

    local confirm=at(U.Button(M.body,view.paused and "Resume Journey" or J.SkipControl(view) and J.SkipLabel(view) or view.manual and ((view.goal or view.confirmStep) and "Done, next" or "Next step") or view.atCap and "At level cap" or not view.step and "Find my next route" or "Tracking automatically",205,function() J.Act(view) end),205,M.y)

    confirm:SetEnabled(view.paused or not view.atCap and not view.blocked and (view.manual or not view.step))

    M.y=M.y-42

    if #objectives<2 and view.nextTitle~="" then M.Line("Then: "..view.nextTitle,"GameFontHighlightSmall") end

    M.y=M.y-12

    local actions=U.Options(M.body,{{value="pause",label=view.paused and "Resume" or "Pause"},{value="undo",label="Undo"},{value="review",label="Review"},{value="routes",label="Guides"},{value="history",label="History"}},nil,M.width-20,function(v)

        if v=="pause" then J.Pause() else M.JourneyOptions(v) end

    end,5);actions:SetPoint("TOPLEFT",10,M.y);M.y=M.y-actions:GetHeight()-12

    if ns.char.routeMode=="manual" and not view.route.planSlug then M.Line("You chose this route. Automatic leveling resumes only when you select it.","GameFontHighlightSmall") end

    M.Action(M.journeyDetails and "Hide route suggestions" or "Route suggestions and preparation",function() M.journeyDetails=not M.journeyDetails;M.Render() end,300)
    if not M.journeyDetails then return end
    if not view.route.live or ns.char.routeMode~="manual" then
        M.Action("Follow quests in my log",function() J.Select("live") end,240)
    elseif next(ns.char.liveHidden or {}) then
        M.Action("Restore skipped quests",function() J.Select("live") end,240)
    end

    if ns.char.routeReturn then M.Action("Return to leveling route",J.Return,240)

    elseif view.route.category=="Leveling" then

        local choices={};for _,r in ipairs(J.ClassRoutes()) do choices[#choices+1]={value=r.id,label=r.name} end

        if #choices>0 then

            M.Line("Class quests available for your level","GameFontNormal")

            local detours=U.Options(M.body,choices,nil,M.width-20,function(id) J.Select(id) end)

            detours:SetPoint("TOPLEFT",10,M.y);M.y=M.y-detours:GetHeight()-10

        end

    end

end

local guideActionSize=28
local guideIcons={
    map="Interface\\Icons\\INV_Misc_Map_01",
    done="Interface\\Buttons\\UI-CheckBox-Check",
    skip="Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up",
    undo="Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up",
    pause="Interface\\Icons\\INV_Misc_PocketWatch_01",
    resume="Interface\\Minimap\\MinimapArrow",
    details="Interface\\Icons\\INV_Misc_Book_09",
    tools="Interface\\Icons\\INV_Misc_Gear_01",
}

function M.CreateGuide()

    local f=U.Window(ns.db.settings.guideWidth,210,"Journey","guide");ns.Guide=f;U.CompactChrome(f);f:SetFrameStrata("MEDIUM")

    f.close:SetScript("OnClick",function() ns.SetSetting("guide",false) end)

    if not ns.db.settings.positions.guide then f:ClearAllPoints();f:SetPoint("RIGHT",UIParent,"RIGHT",-35,20) end

    f.titleRightInset=76;f.title:SetWidth(f:GetWidth()-f.titleRightInset);f.title:SetText("Journey");f.title:SetWordWrap(false)
    f.close:ClearAllPoints();f.close:SetPoint("RIGHT",f.header,"RIGHT",-3,0)
    U.Tooltip(f.close,"Hide Journey guide")

    -- The field guide never scrolls. Only complete rows fit below the active task.
    f.content=CreateFrame("Frame",nil,f)
    f.content:SetPoint("TOPLEFT",14,-35)
    f.content:SetSize(ns.db.settings.guideWidth-28,120)

    f.route=U.Label(f.content,"",0,-8,280,"GameFontNormal")

    f.progress=U.Label(f.content,"",0,-30,280,"GameFontHighlightSmall")

    f.unrouted=U.Label(f.content,"",0,0,280,"GameFontNormalSmall")

    f.scheduled=U.Label(f.content,"",0,0,280,"GameFontHighlightSmall")

    f.scheduledHit=CreateFrame("Button",nil,f.content);f.scheduledHit:EnableMouse(true);f.scheduledHit:SetAllPoints(f.scheduled)



    f.stepHeading=U.Label(f.content,"",0,-50,280,"GameFontNormal")

    f.rows={}

    for i=1,5 do

        local row=CreateFrame("Button",nil,f.content,"BackdropTemplate");row:SetSize(280,28)
        row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize=8,insets={left=2,right=2,top=2,bottom=2}})

        row.icon=row:CreateTexture(nil,"ARTWORK");row.icon:SetSize(20,20);row.icon:SetPoint("TOPLEFT",0,-3)
        row.iconWell=row:CreateTexture(nil,"ARTWORK",nil,-1);row.iconWell:SetSize(28,28)
        row.iconWell:SetColorTexture(.16,.105,.055,.94)
        row.state=U.Label(row,"",0,0,120,"GameFontNormalSmall")

        row.text=U.Label(row,"",24,-2,250,"GameFontHighlight");row.text:SetWordWrap(true);row.text:SetJustifyV("TOP")
        row.counter=U.Label(row,"",0,0,52,"GameFontNormal");row.counter:SetJustifyH("RIGHT")
        row.counter:SetWordWrap(false);row.counter:SetNonSpaceWrap(false)
        if row.counter.SetMaxLines then row.counter:SetMaxLines(1) end

        row:SetScript("OnClick",function(self) local view=J.View();if self.goal then J.GoalWaypoint(self.goal) else J.Destination(view) end end)

        row.skip=CreateFrame("Button",nil,row);row.skip:SetSize(24,24);row.skip:SetNormalTexture("Interface\\Buttons\\UI-CheckBox-Up")

        row.skip:SetHighlightTexture("Interface\\Buttons\\UI-CheckBox-Highlight")

        row.skip.mark=row.skip:CreateTexture(nil,"OVERLAY");row.skip.mark:SetAllPoints()

        row.skip:SetScript("OnClick",function() local view=J.View();if row.current and not view.paused then J.Skip(view) end end)

        row.skip:SetPoint("TOPRIGHT",0,0)

        U.Tooltip(row.skip,"Skip, not complete",{"Move on now. Unaccepted dependent route actions are dismissed too. Use Undo to restore them."})

        f.rows[i]=row

    end

    f.text=f.rows[1].text

    f.note=U.Label(f.content,"",0,-95,280,"GameFontHighlightSmall")

    f.noteHit=CreateFrame("Button",nil,f.content);f.noteHit:SetAllPoints(f.note);f.noteHit:EnableMouse(true)
    f.noteHit:SetScript("OnClick",openJourney)
    f.nearby=U.Label(f.content,"",0,0,280,"GameFontHighlightSmall")
    f.nearbyHit=CreateFrame("Button",nil,f.content);f.nearbyHit:SetAllPoints(f.nearby);f.nearbyHit:EnableMouse(true)

    f.serviceReminder=U.Label(f.content,"",0,0,280,"GameFontNormalSmall")
    f.talent=U.Label(f.content,"",0,0,280,"GameFontNormalSmall")
    f.talentHit=CreateFrame("Button",nil,f.content);f.talentHit:SetAllPoints(f.talent)
    f.talentHit:SetScript("OnClick",function()
        M.talentPage=ns.char.activeBuild and "Guide" or "Library"
        M.OpenPage("Talents")
    end)

    f.navigation=U.Label(f.content,"",0,-130,250,"GameFontNormalSmall")

    f.arrow=f.content:CreateTexture(nil,"ARTWORK");f.arrow:SetSize(20,20);f.arrow:SetTexture("Interface\\Minimap\\MinimapArrow")

    f.arrowCaption=U.Label(f.content,"",0,0,1,"GameFontHighlightSmall");f.arrowCaption:Hide()

    f.map=U.IconButton(f,guideIcons.map,"Map",function() J.Destination(J.View()) end,guideActionSize)

    f.done=U.IconButton(f,guideIcons.done,"Continue",function() J.Confirm(J.View()) end,guideActionSize)

    f.more=U.IconButton(f,guideIcons.details,"Open Journey details",openJourney,guideActionSize)
    f.skipTask=U.IconButton(f,guideIcons.skip,"Skip task",function() local view=J.View();if view.goal and not view.paused then J.Skip(view) end end,guideActionSize)

    f.next=U.Label(f.content,"",0,-155,280,"GameFontHighlightSmall")


    f.pause=U.IconButton(f,guideIcons.pause,"Pause Journey",J.Pause,guideActionSize)
    f.undo=U.IconButton(f,guideIcons.undo,"Undo Journey action",J.Undo,guideActionSize)

    f.progressTrack=f.content:CreateTexture(nil,"BACKGROUND");f.progressTrack:SetColorTexture(.34,.29,.20,.5)

    f.progressFill=f.content:CreateTexture(nil,"ARTWORK")
    f.progressFill:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    f.progressFill:SetVertexColor(.92,.70,.30)
    f.footerRule=f:CreateTexture(nil,"ARTWORK")
    f.footerRule:SetColorTexture(.59,.43,.22,.7)

    f.options=M.JourneyTools(f,guideActionSize,true,guideIcons.tools)
    for _,button in ipairs({f.map,f.done,f.more,f.skipTask,f.pause,f.undo,f.options}) do
        if button.SetMotionScriptsWhileDisabled then button:SetMotionScriptsWhileDisabled(true) end
        button:HookScript("OnEnable",function(self) self.icon:SetDesaturated(false);self.icon:SetAlpha(1) end)
        button:HookScript("OnDisable",function(self) self.icon:SetDesaturated(true);self.icon:SetAlpha(.45) end)
    end

    f.collapse=CreateFrame("Button",nil,f);f.collapse:SetSize(22,22);f.collapse:SetNormalTexture("Interface\\Buttons\\UI-MinusButton-UP")
    f.collapse:SetPoint("RIGHT",f.close,"LEFT",-2,0)

    f.collapse:SetScript("OnClick",function() ns.SetSetting("guideCollapsed",not ns.db.settings.guideCollapsed) end);U.Tooltip(f.collapse,"Collapse / expand tracker")

    f:SetScript("OnHide",function() ns.Navigation.Pulse(true);ns.Navigation.UpdateTicker() end)

end

actionIcons={accept="Interface\\GossipFrame\\AvailableQuestIcon",turnin="Interface\\GossipFrame\\ActiveQuestIcon",interact="Interface\\GossipFrame\\GossipGossipIcon",

    kill="Interface\\Icons\\Ability_DualWield",collect="Interface\\Icons\\INV_Misc_Bag_08",buy="Interface\\Icons\\INV_Misc_Coin_01",vendor="Interface\\Icons\\INV_Misc_Coin_01",

    goto="Interface\\Icons\\INV_Misc_Map_01",learn="Interface\\Icons\\INV_Misc_Book_09",note="Interface\\Icons\\INV_Misc_Book_09",fly="Interface\\Icons\\Ability_Mount_Wyvern_01",getfp="Interface\\Minimap\\Tracking\\FlightMaster",hearth="Interface\\Icons\\INV_Misc_Rune_01",sethome="Interface\\Icons\\INV_Misc_Rune_01",boat="Interface\\Icons\\INV_Misc_Map_01",zeppelin="Interface\\Icons\\INV_Misc_Map_01",portal="Interface\\Icons\\Spell_Arcane_PortalStormWind"}

-- Keep the tracker in the same priority order as the moving arrow.
function M.GuideDetour()
    local pin=ns.char.customWaypoint
    if pin then return "Arrow - "..(pin.passage or "Custom waypoint"),pin.contactHint end
    local model=ns.DungeonModel
    if model and model.Status and model.Following() then return model.Status() end
    local gathering=ns.Gathering and ns.Gathering.Target()
    if gathering then return gathering.passage,gathering.contactHint end
end

local function layoutGuide()

    local f=ns.Guide;if not f then return end

    f:SetShown(ns.db.settings.guide and ns.db.settings.modules.journey and not M.GuideObstructed())

    if not f:IsShown() then ns.Navigation.UpdateTicker();return end
    local view=J.View(true);f.view=view;f.goal=view.goal
    local collapsed=ns.db.settings.guideCollapsed;local width=ns.db.settings.guideWidth;local cw=width-28
    local anchor=f:GetPoint()
    if anchor~="TOPLEFT" and not IsMouseButtonDown("LeftButton") then
        local left,top=f:GetLeft(),f:GetTop()
        if left and top then f:ClearAllPoints();f:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",left,top) end
    end

    local destination
    if not view.paused and not view.blocked then
        destination=view.bundle and view.bundle.place or J.GoalPlace(view.pickup or view.goal,view.step)
    end
    local detour,hint=M.GuideDetour()
    local heading=destination or view.title or "Journey"
    local titleWidth=width-f.titleRightInset
    f:SetWidth(width);f.title:ClearAllPoints();f.title:SetPoint("LEFT",f.header,"LEFT",6,0)
    f.title:SetJustifyV("MIDDLE")
    f.title:SetWidth(titleWidth);f.title:SetHeight(0);f.title:SetWordWrap(true)
    local routeTitle=view.route.name or "Journey"
    if view.route.planSlug then routeTitle=routeTitle:match("^[^:]+") or routeTitle end
    f.title:SetText(ns.UI.DisplayText(collapsed and (detour or heading) or routeTitle))
    f.title:Show()
    local headerHeight=math.max(29,math.ceil(f.title:GetStringHeight())+14)
    if not f.routeHit then
        f.routeHit=CreateFrame("Button",nil,f);f.routeHit:RegisterForDrag("LeftButton")
        f.routeHit:SetScript("OnDragStart",function() local handler=f:GetScript("OnDragStart");if handler then handler(f) end end)
        f.routeHit:SetScript("OnDragStop",function() local handler=f:GetScript("OnDragStop");if handler then handler(f) end end)
        f.routeHit:SetScript("OnClick",function() M.OpenJourneyPage("Routes") end)
    end
    f.routeHit:ClearAllPoints();f.routeHit:SetPoint("LEFT",f.header,"LEFT",6,0);f.routeHit:SetSize(titleWidth,headerHeight);f.routeHit:SetShown(not collapsed)
    U.Tooltip(f.routeHit,view.route.name or "Journey",{"Choose a guide",view.progress})

    f.header:ClearAllPoints();f.header:SetPoint("TOPLEFT",8,-6);f.header:SetPoint("TOPRIGHT",-8,-6);f.header:SetHeight(headerHeight)

    f.divider:ClearAllPoints();f.divider:SetPoint("TOPLEFT",f.header,"BOTTOMLEFT",0,0);f.divider:SetPoint("TOPRIGHT",f.header,"BOTTOMRIGHT",0,0)

    U.FinishChrome(f)

    U.ClientTexture(f.pause.icon,view.paused and guideIcons.resume or guideIcons.pause)
    U.Tooltip(f.pause,view.paused and "Resume Journey" or "Pause Journey")

    f.collapse:SetNormalTexture(collapsed and "Interface\\Buttons\\UI-PlusButton-UP" or "Interface\\Buttons\\UI-MinusButton-UP")

    f.content:ClearAllPoints();f.content:SetPoint("TOPLEFT",14,-headerHeight-10)

    local guideHeight=ns.db.settings.guideHeight or 240
    local viewHeight=math.max(1,guideHeight-headerHeight-27-guideActionSize)
    local y=3
    local hasMore=false
    local reserve=82

    local function measure(label,text,w,singleLine)

        label:SetWidth(w);label:SetHeight(0);label:SetWordWrap(not singleLine)
        if label.SetMaxLines then label:SetMaxLines(singleLine and 1 or 0) end

        if label.SetNonSpaceWrap then label:SetNonSpaceWrap(false) end

        label:SetJustifyV("TOP");label:SetText(ns.UI.DisplayText(text or ""))

        local h=math.max(16,math.ceil(label:GetStringHeight())+3);label:SetHeight(h);return h

    end

    local function place(label,text,font,availableWidth,singleLine)

        if font then label.baseFont=font;U.StyleLabel(label) end

        label:ClearAllPoints();label:SetPoint("TOPLEFT",0,-y)

        local height=measure(label,text,availableWidth or cw,singleLine)+2
        if y+height>viewHeight-reserve then hasMore=true;label:Hide();return false end
        y=y+height
        label:SetShown(not collapsed)
        return not collapsed

    end

    local zone=type(GetZoneText)=="function" and ns.Safe(GetZoneText()) or nil

    f.route:Hide()

    U.Tooltip(f.options,"Guide tools",{view.context,view.progress})

    if detour then
        f.detour=f.detour or U.Label(f.content,"",0,0,cw,"GameFontNormalSmall")
        place(f.detour,detour,"GameFontNormalSmall")
        U.Tooltip(f.options,detour,{hint or view.context,view.progress})
    elseif f.detour then f.detour:Hide() end
    if ns.db.settings.guideProgress and y+10<=viewHeight-reserve-18 and
        place(f.progress,view.paused and "Paused" or view.route.planSlug and "Preparation" or view.progress,"GameFontHighlightSmall",cw,true) then

        f.progressTrack:ClearAllPoints();f.progressTrack:SetPoint("TOPLEFT",0,-y);f.progressTrack:SetSize(cw,5)

        f.progressFill:ClearAllPoints();f.progressFill:SetPoint("TOPLEFT",0,-y)

        local total,index=view.displayTotal or view.total,view.displayIndex or view.index

        local fraction=total>0 and math.max(0,math.min(1,((index or total)-1)/total)) or 0

        f.progressFill:SetSize(math.max(1,cw*fraction),5)

        f.progressTrack:SetShown(not collapsed and not view.route.planSlug)
        f.progressFill:SetShown(not collapsed and not view.route.planSlug and fraction>0)

        if not view.route.planSlug then y=y+10 end

    else f.progress:Hide();f.progressTrack:Hide();f.progressFill:Hide() end

    local placed
    if destination and (not view.bundle or view.bundle.mixedStops) and destination~=view.title then
        placed=place(f.stepHeading,"Destination - "..destination,"GameFontNormalSmall")
        f.stepHeading:SetTextColor(.91,.78,.55)
    else f.stepHeading:Hide() end

    reserve=0
    local objectives=view.stepObjectives or view.objectives or {};local first=1

    for i,o in ipairs(objectives) do if o.current then first=i;break end end

    local limit=view.bundle and 1 or ns.db.settings.guideObjectives or 1

    local count=math.min(math.max(0,#objectives-first+1),limit)
    hasMore=hasMore or first>1 or first+count<=#objectives
    local fresh=J.NoteFilter(view.title,placed and destination)
    local bearing=view.bearingZone and not view.paused and not view.recovery
    local status=bearing and "No verified route" or view.status

    for i,row in ipairs(f.rows) do

        local visible=i<=count or i==1 and count==0;row:SetShown(not collapsed and visible)

        if visible then

            local o=objectives[first+i-1];row.current=o and o.current or count==0;row.goal=o and o.goal or view.goal

            local detail=J.ObjectiveDetail(row.goal)

            local title=o and (o.taskTitle or o.text) or view.title

            local amount=M.JourneyObjectiveAmount(title,o and o.amount or row.current and view.amount)
            local counter=type(amount)=="string" and amount:match("^%s*(%d+%s*/%s*%d+)%s*$") or nil
            local text=(o and o.evidence=="skipped" and "Skipped: " or "")..title..(amount and not counter and "  "..amount or "")

            row:ClearAllPoints();row:SetPoint("TOPLEFT",0,-y);row:SetWidth(cw)

            row:SetBackdropColor(.16,.11,.063,row.current and 1 or .3)
            row:SetBackdropBorderColor(.68,.49,.24,row.current and .85 or 0)

            row.iconWell:ClearAllPoints();row.iconWell:SetPoint("TOPLEFT",9,-10);row.iconWell:SetShown(row.current)
            row.icon:ClearAllPoints();row.icon:SetPoint("TOPLEFT",row.current and 13 or 8,row.current and -14 or -8);row.icon:SetSize(20,20)

            M.JourneyRowDetail(row,row.goal,o and o.done,o and o.evidence,cw,9,-10)

            row.itemButton:ClearAllPoints();row.itemButton:SetPoint("TOPLEFT",row.current and 43 or 32,-9);row.itemButton:SetSize(24,24)

            local inset=detail.item and (row.current and 74 or 63) or (row.current and 46 or 36)

            local bundled=o and o.bundled
            if bundled then
                row.itemButton:Hide()
                row.iconWell:Hide()
                row.icon:ClearAllPoints();row.icon:SetPoint("TOPLEFT",11,-8);row.icon:SetSize(16,16)
                inset=36
            end

            row.text.baseFont=row.current and not bundled and "GameFontNormalLarge" or "GameFontHighlight";U.StyleLabel(row.text)

            if row.current then row.text:SetTextColor(1,.87,.60)
            elseif o and o.done then row.text:SetTextColor(.56,.58,.53)
            else row.text:SetTextColor(.90,.85,.73) end

            local showState=row.current and (view.paused or view.blocked or view.approach or not view.step)
            local textTop=8
            row.state:SetShown(showState==true)
            if showState then
                fresh(status)
                row.state:ClearAllPoints();row.state:SetPoint("TOPLEFT",inset,-7)
                textTop=textTop+measure(row.state,status,cw-inset-12)
                if view.blocked then row.state:SetTextColor(1,.66,.39)
                elseif view.approach then row.state:SetTextColor(.65,.83,1)
                else row.state:SetTextColor(.84,.76,.62) end
            end
            row.text:ClearAllPoints();row.text:SetPoint("TOPLEFT",inset,-textTop)

            local h=measure(row.text,text,cw-inset-(counter and 66 or 12))
            row.counter:ClearAllPoints();row.counter:SetPoint("TOPRIGHT",-8,-textTop)
            row.counter:SetText(ns.UI.DisplayText(counter or ""))
            row.counter:SetTextColor(1,.83,.46)
            row.counter:SetShown(counter~=nil)

            row.source:Hide()
            if row.current and not view.approach and detail.source and detail.source~=title then
                row.source:ClearAllPoints();row.source:SetPoint("TOPLEFT",inset,-textTop-h-2)
                local sourceHeight=measure(row.source,detail.source,cw-inset-12)+3
                if detail.unmatched then row.source:SetTextColor(1,.58,.34)
                else row.source:SetTextColor(.72,.86,1) end
                if y+textTop+h+sourceHeight+9<=viewHeight then h=h+sourceHeight;row.source:Show();fresh(detail.source) else hasMore=true end
            end

            row.skip:ClearAllPoints();row.skip:SetPoint("TOPRIGHT",1,-1);row.skip:Hide()

            row.skip:SetEnabled(row.current and not view.paused and not (o and o.done))

            row.skip.mark:SetTexture(o and o.evidence=="skipped" and "Interface\\Buttons\\UI-GroupLoot-Pass-Up" or "Interface\\Buttons\\UI-CheckBox-Check")

            row.skip.mark:SetShown(o and o.done and true or false)

            local headingHeight=math.max(bundled and 32 or row.current and 49 or 34,textTop+h+7)
            local members,overflow=M.RenderTaskMembers(row,bundled and o or nil,cw-8,headingHeight,true,math.max(0,viewHeight-y-headingHeight-5))
            hasMore=hasMore or overflow
            row:SetHeight(headingHeight+members+(members>0 and 3 or 0))

            local lines={detail.fullSource or detail.source or "",row.current and (view.travelInstructions or view.actionNote or view.hint) or "Another action in this route group.","Click to show the destination. Skip task leaves it unfinished."}
            if row.current and view.approachCaption and not bearing then table.insert(lines,1,view.approachCaption) end

            if o and o.bundled then

                lines={view.actionNote or view.hint}

                for _,detail in ipairs(o.details or {}) do lines[#lines+1]=detail end

            end

            if o and o.done then lines={o.evidence=="skipped" and "Skipped manually, not completed." or o.evidence=="manual" and "Acknowledged manually." or "Recorded from existing quest evidence."} end

            U.Tooltip(row,title,J.NoteLines(title,lines),nil,row.goal and row.goal.quest)

            row.skip:Hide()
            local bottom=y+row:GetHeight()+2
            if i>1 and bottom>viewHeight then
                row:Hide();count=i-1;hasMore=true
            else
                -- Keep the active title readable even at maximum text scale.
                if bottom>viewHeight then guideHeight=guideHeight+bottom-viewHeight;viewHeight=bottom end
                y=bottom
            end
        end
    end

    local fullNote=view.paused and view.hint or view.blocked and view.hint or view.travel and view.travelInstructions or view.actionNote

    local showDirections=ns.db.settings.guideNotes~=false or view.blocked or view.route.live or view.connectionMissing
    local note=not view.paused and view.approachCaption or (showDirections and fullNote) or ""
    if bearing then
        -- The row and note tooltips retain the full direct-bearing warning.
        -- Keep the caption if the destination heading did not fit.
        if placed and destination==view.bearingZone then note=view.contact or view.actionNote or "" end
    elseif view.approachCaption and showDirections and fullNote and fullNote~="" and not view.paused then
        note=fullNote:find(view.approachCaption,1,true) and fullNote or view.approachCaption.."\n"..fullNote
    end
    local entrance=not view.paused and not view.blocked and not view.approach
        and not ns.char.customWaypoint and not (view.goal and ns.Navigation.goal and (ns.Navigation.goal.id or ns.Navigation.goal)==(view.goal.id or view.goal) and ns.Navigation.passedMouth) and ns.Travel.QuestApproach(view.goal)
    if entrance and ns.Travel.returnDoor and not (entrance.access or entrance.z) then entrance=nil end
    if entrance then
        if entrance.hint and not entrance.trailID then note=entrance.hint..(note~="" and "\n"..note or "") end
        note=(entrance.trailID and entrance.hint or entrance.label)..string.format(" - %.1f, %.1f",entrance.x*100,entrance.y*100)..(note~="" and "\n"..note or "")
    end
    local direction=not view.paused and not view.blocked and ns.Travel.ContactHint(view.goal)
    if direction and not note:find(direction,1,true) then note=direction..(note~="" and "\n"..note or "") end
    local notesEnabled=showDirections or view.approachCaption or view.contact or entrance or direction

    note=fresh(note) or notesEnabled and fresh(view.contact) or ""

    if notesEnabled and note~="" then

        local available=math.min(ns.db.settings.guideNoteHeight or 60,viewHeight-y-2)
        local expandable=measure(f.note,note,cw)>available
        local long=expandable
        local noteVisible
        if available<16 then
            f.note:Hide();hasMore=true
        elseif long then
            -- Keep the first actionable sentence visible, with the original
            -- paragraph available on hover even when it is the only note.
            local brief=note:match("^[^\n]+") or note
            brief=brief:match("^(.-[.!?])%s") or brief
            for attempt=1,32 do
                if measure(f.note,brief.." ...",cw)<=available then break end
                local shorter=brief:match("^(.-)%s+%S+%s*$")
                if not shorter or shorter=="" then break end
                brief=shorter
            end
            noteVisible=place(f.note,brief.." ...","GameFontHighlightSmall")
            f.note:SetTextColor(1,.83,.47)
        else
            noteVisible=place(f.note,note,"GameFontHighlightSmall")
        end

        local extra={}
        for _,line in ipairs({view.contact or "",fullNote or view.hint or "",view.tripChecklist or ""}) do
            local text=fresh(line)
            if text then extra[#extra+1]=text end
        end
        if long then table.insert(extra,1,note) end
        if expandable then hasMore=true;if not entrance then extra[#extra+1]="Click for Journey details." end end
        if entrance then
            extra[#extra+1]=entrance.trailID and "Click to follow the trail from the entrance. Right-click the arrow to stop." or "Click to follow the entrance. Journey resumes nearby. Right-click the arrow to resume early."
            f.noteHit:SetScript("OnClick",function()
                ns.Navigation.FollowEntrance(entrance,view.goal,false)
            end)
        else f.noteHit:SetScript("OnClick",openJourney) end
        f.noteHit:SetShown(noteVisible==true and #extra>0)
        if #extra>0 then U.Tooltip(f.noteHit,long and "Full instructions" or "More about this step",extra,nil,view.goal and view.goal.quest) end

    else f.note:Hide();f.noteHit:Hide() end

    local localQuest=view.nearby and view.nearby[1]
    f.nearbyHit:SetScript("OnClick",nil)
    if not view.paused and (view.connectionMissing or view.blocked) and localQuest then
        local label=(localQuest.ready and "Turn in - " or "")..localQuest.title
        local visible=place(f.nearby,"|cffffd58aNearby|r  "..label,"GameFontHighlightSmall")
        f.nearbyHit:SetShown(visible==true)
        f.nearbyHit:SetScript("OnClick",function() ns.World.PreviewStop(localQuest.point,label) end)
        U.Tooltip(f.nearbyHit,label,{"Preview this quest on the map. Your guide stays selected."},nil,localQuest.id)
    elseif not view.paused and view.stopPreview and #view.stopPreview>0 then
        local lines={}
        for index=1,math.min(3,#view.stopPreview) do lines[#lines+1]=view.stopPreview[index] end
        local nearbyVisible=place(f.nearby,"|cffffd58aAt this stop|r\n"..table.concat(lines,"\n"),"GameFontHighlightSmall")
        local more={}
        for index=4,#view.stopPreview do more[#more+1]=view.stopPreview[index] end
        f.nearbyHit:SetShown(nearbyVisible and #more>0)
        if #more>0 then U.Tooltip(f.nearbyHit,"More at this stop",more) end
    else f.nearby:Hide();f.nearbyHit:Hide() end

    f.scheduled:Hide();f.scheduledHit:Hide();f.unrouted:Hide();f.serviceReminder:Hide()
    if not collapsed and not view.paused and not view.approach and (view.followup or view.supplySummary) then
        local reminder=fresh(view.supplySummary,view.followup)
        if reminder then place(f.serviceReminder,reminder,"GameFontHighlightSmall") end
    end
    if not collapsed and not view.paused then
        local slug=ns.TripPlanning.DungeonRouteSlug(view.route)
        local nextRow=ns.TripPlanning.DungeonNext(slug,view.route.planQuest or view.goal and view.goal.quest)
        local dungeon=slug and (view.route.planSlug or view.route.category=="Dungeon") and ns.Journal.Get(slug)
        if dungeon then
            local title="|cffffd58aOpen map|r  "..dungeon.name
            f.scheduledHit:SetShown(place(f.scheduled,title,"GameFontHighlightSmall"))
            f.scheduledHit:SetScript("OnClick",function() M.OpenInstanceMap(dungeon) end)
            U.Tooltip(f.scheduledHit,dungeon.name,{"Open floors, routes and encounters.",nextRow and nextRow.action or ""},nil,nextRow and nextRow.goal and nextRow.goal.quest)
        elseif nextRow then
            f.scheduledHit:SetScript("OnClick",function()
                M.tripPriorityDungeon=slug
                M.OpenJourneyPage("Planning",nil,"Dungeon trips")
            end)
            f.scheduledHit:SetShown(place(f.scheduled,"Dungeon prep - "..nextRow.action,"GameFontHighlightSmall"))
            U.Tooltip(f.scheduledHit,"Dungeon preparation",{nextRow.blocked or nextRow.note or nextRow.action,"Open Journey for the full quest chain."},nil,nextRow.goal and nextRow.goal.quest)
        end
    end

    local focus=ns.char.questFocus
    local custom=ns.char.customWaypoint
    if focus then
        f.focus=f.focus or U.Label(f.content,"",0,0,cw,"GameFontNormalSmall")
        local title=ns.Safe(ns.API.Call("C_QuestLog","GetTitleForQuestID",focus)) or ns.QuestSupplies.Name(focus)
        place(f.focus,"Focused quest - "..title,"GameFontNormalSmall")
    elseif f.focus then f.focus:Hide() end
    -- Map previews are temporary and never change the guide cursor.
    f.previewRows=f.previewRows or {}
    for _,row in ipairs(f.previewRows) do row:Hide() end
    local previews=0
    local function preview(title,point,detail,quest)
        previews=previews+1
        local row=f.previewRows[previews]
        if not row then
            row=CreateFrame("Button",nil,f.content)
            f.previewRows[previews]=row
            row.label=U.Label(row,"",7,-5,cw-14,"GameFontHighlightSmall")
            row.rule=row:CreateTexture(nil,"BACKGROUND")
            row.rule:SetPoint("TOPLEFT");row.rule:SetPoint("TOPRIGHT");row.rule:SetHeight(1)
            row.rule:SetColorTexture(.68,.48,.24,.38)
            local hover=row:CreateTexture(nil,"HIGHLIGHT")
            hover:SetAllPoints();hover:SetColorTexture(.91,.69,.32,.16)
            row:SetScript("OnClick",function(self)
                if self.point then ns.World.PreviewStop(self.point,self.caption) else openJourney() end
            end)
        end
        row.point=point;row.caption=title
        row:ClearAllPoints();row:SetPoint("TOPLEFT",0,-y)
        row:SetSize(cw,measure(row.label,title,cw-14)+10)
        U.Tooltip(row,title,{detail or "",point and "Preview on the map without changing your task." or "Open Journey details."},nil,quest)
        if y+row:GetHeight()>viewHeight then row:Hide();hasMore=true;return end
        row:SetShown(not collapsed);y=y+row:GetHeight()
    end
    f.next:Hide()
    if not view.paused and not focus then
        if ns.Travel.returnDoor then
            local door=ns.Travel.returnDoor
            preview("|cffffd58aWay out|r  Preview your entry point",door,door.source)
        end
        if view.crossings then
            for i=1,math.min(3,#view.crossings) do
                local p=view.crossings[i]
                local name=p.label or p.name or "Zone crossing"
                preview("|cff9cd5ff"..i.."/"..#view.crossings.."|r  "..name..string.format(" - %.1f, %.1f",p.x*100,p.y*100)..
                    (p.farSide and " (far side)" or ""),p,p.provenance)
            end
        end
        if ns.db.settings.guideNext and not view.blocked then
            local visible={}
            for i=first,first+count-1 do
                local o=objectives[i]
                if o and o.goal then visible[o.goal]=true end
            end
            for _,entry in ipairs(view.upcoming or {}) do
                if not visible[entry.goal] then
                    local tag=entry.step==view.index and "Next" or "Step "..entry.step
                    local title="|cffffd58a"..tag.."|r  "..entry.title
                    if entry.progress then title=title.."  "..entry.progress end
                    if entry.reason or entry.place then title=title.."\n"..(entry.reason or entry.place) end
                    preview(title,entry.point,entry.detail,entry.goal and entry.goal.quest)
                end
            end
            if not (view.upcoming and view.upcoming[1]) and view.nextTitle and view.nextTitle~="" and count<2 then
                place(f.next,"Then - "..view.nextTitle,"GameFontHighlightSmall")
            end
        end
    end

    local talent=not view.paused and ns.db.settings.modules.talents and ns.db.settings.talentPointReminder and ns.Talents.PointAdvice()
    if talent then
        local visible=place(f.talent,talent.points..(talent.points==1 and " talent point: " or " talent points: ")..(talent.name or "review your build"),"GameFontNormalSmall")
        f.talentHit:SetShown(visible);U.Tooltip(f.talentHit,"Talent guidance",{talent.text,"Click to open your talent build. Spend points yourself in the native talent window."})
    else f.talent:Hide();f.talentHit:Hide() end
    f.navigation:Hide();f.arrow:Hide();ns.Navigation.Pulse()

    local manual=not view.paused and not view.atCap and not view.waitingForLevel and (view.manual and not view.blocked or not view.step)

    local primary=manual and not focus and not custom and f.done or f.map
    local buttons={primary,f.skipTask,f.undo,f.pause,f.more,f.options}
    f.map:SetShown(false);f.done:SetShown(false)
    f.skipTask:SetEnabled(view.goal~=nil and not view.paused)
    local history=ns.char.journeyUndo or {}
    local last=history[#history]
    f.undo:SetEnabled(last~=nil)
    U.Tooltip(f.undo,"Undo Journey action",{last and last.title or "No manual Journey actions to undo."})

    local upperPrep=view.blocked and ns.TripPlanning.UpperPreparation(view.goal)
    U.ClientTexture(f.map.icon,(focus or custom) and guideIcons.resume or guideIcons.map)
    U.Tooltip(f.map,(focus or custom) and "Resume route" or upperPrep and "UBRS preparation" or view.pickup and "Show prerequisite" or view.point and "Show map destination" or "Open quest")
    f.map:SetScript("OnClick",function()
        if ns.char.customWaypoint then ns.Navigation.ClearCustomWaypoint();ns.Navigation.Refresh()
        elseif ns.char.questFocus then ns.QuestWorkspace.ClearFocus(ns.char.questFocus)
        elseif upperPrep then M.OpenJourneyPage("Now")
        else J.Destination() end
    end)
    f.map:SetEnabled(custom~=nil or focus~=nil or not view.paused and (view.point~=nil or view.pickup~=nil or view.goal and view.goal.quest~=nil))

    U.Tooltip(f.done,view.manualNext and "Next guide" or not view.step and "Find route" or view.travel and "Confirm arrival" or "Mark action done")

    local gap=6
    local stripWidth=#buttons*guideActionSize+(#buttons-1)*gap
    for i,b in ipairs(buttons) do
        b:ClearAllPoints()
        b:SetPoint("BOTTOMLEFT",(width-stripWidth)/2+(i-1)*(guideActionSize+gap),9)
        b:SetShown(not collapsed)
    end

    f.done:SetEnabled(view.paused or not view.atCap and not view.blocked and (view.manual or not view.step))

    local footerHeight=guideActionSize
    f.footerRule:ClearAllPoints();f.footerRule:SetPoint("BOTTOMLEFT",14,footerHeight+14)
    f.footerRule:SetSize(cw,1);f.footerRule:SetShown(not collapsed)
    U.Tooltip(f.more,"Open Journey details",hasMore and {"See the remaining objectives and instructions in the journal."} or nil)
    f.content:SetSize(cw,viewHeight)
    f.content:SetShown(not collapsed)

    f:SetHeight(collapsed and headerHeight+12 or guideHeight)

    -- Preserve readable configured scale. Do not shrink fonts to fit a tall note.

    f:SetScale((ns.db.settings.windowScales or {}).guide or ns.db.settings.scale or 1)

    ns.Navigation.UpdateTicker()

end



function M.UpdateGuide()
    if not ns.db or not ns.char then return end
    if not ns.Guide or M.guideLayingOut then return end

    M.guideLayingOut=true

    if ns.Guide.failure then ns.Guide.failure:Hide() end

    local ok,err=pcall(layoutGuide)

    M.guideLayingOut=false

    if ok then ns.errors.guide=nil;return end

    ns.errors.guide=tostring(err);ns.Navigation.Stop()

    if not ns.db.settings.guide or M.GuideObstructed() then ns.Guide:Hide();return end

    local f=ns.Guide
    f.view,f.goal=nil,nil
    f.content:Hide()
    f.map:Hide()
    f.done:Hide()
    f.skipTask:Hide()
    f.undo:Hide()
    f.pause:Hide()
    f:SetHeight(128)
    f.title:SetText("Journey")
    f.title:Show()

    if f.options then f.options:Hide() end;if f.settings then f.settings:Hide() end

    f.failure=f.failure or U.Label(f,"",12,-40,f:GetWidth()-30,"GameFontHighlightSmall")

    f.failure:SetWidth(f:GetWidth()-30);f.failure:SetText("Tracker layout unavailable. Open Journal or /tk diagnostics.");f.failure:Show()

    f.more:ClearAllPoints();f.more:SetPoint("BOTTOMRIGHT",-12,12);f.more:Show();U.Fit(f)

end

ns.On("UI_SCALE_CHANGED",M.UpdateGuide)

ns.On("DISPLAY_SIZE_CHANGED",M.UpdateGuide)



local guideInteractions={}

local guideCloseEvents={}

function M.GuideObstructed()

    if U.main and U.main:IsShown() then return true end

    if ns.db.settings.guideHideInteraction==false then return false end

    for _,active in pairs(guideInteractions) do if active then return true end end

    for _,frame in ipairs({QuestFrame or false,GossipFrame or false,MerchantFrame or false,ClassTrainerFrame or false,BankFrame or false,FlightMapFrame or false,TaxiFrame or false}) do

        if frame and frame.IsShown and frame:IsShown() then return true end

    end

    return false

end

for _,pair in ipairs({{"quest","QUEST_DETAIL","QUEST_FINISHED"},{"quest","QUEST_GREETING","QUEST_FINISHED"},{"quest","QUEST_PROGRESS","QUEST_FINISHED"},{"quest","QUEST_COMPLETE","QUEST_FINISHED"},{"gossip","GOSSIP_SHOW","GOSSIP_CLOSED"},{"merchant","MERCHANT_SHOW","MERCHANT_CLOSED"},{"trainer","TRAINER_SHOW","TRAINER_CLOSED"},{"bank","BANKFRAME_OPENED","BANKFRAME_CLOSED"},{"flight","TAXIMAP_OPENED","TAXIMAP_CLOSED"}}) do

    local key=pair[1]

    ns.On(pair[2],function() guideInteractions[key]=true;M.UpdateGuide() end)

    if not guideCloseEvents[pair[3]] then

        guideCloseEvents[pair[3]]=true

        ns.On(pair[3],function() guideInteractions[key]=nil;M.UpdateGuide();ns.After("guideInteraction",M.UpdateGuide) end)

    end

end

ns.On("PLAYER_ENTERING_WORLD",function() guideInteractions={};M.UpdateGuide() end)





ns.Listen("SERVICES_CHANGED",function()
    ns.After("guideStateRefresh",M.UpdateGuide,.25)
    if U.main and U.main:IsShown() and M.tab=="Journey" then M.QueueJournalRefresh() end
end)





function M.DungeonPreparation(d)

    M.Heading("Before you go: "..d.name)

    local nextAction=ns.TripPlanning.DungeonNext(d.slug)
    if nextAction then
        M.Line("Next before the run - "..nextAction.action,"GameFontNormal")
        if nextAction.blocked then M.Line(nextAction.blocked,"GameFontHighlightSmall") end
    end

    local rows=ns.TripPlanning.Dungeon(d.slug,true)
    if nextAction then
        for index,row in ipairs(rows) do
            if row.quest==nextAction.targetQuest then
                table.insert(rows,1,table.remove(rows,index))
                break
            end
        end
    end


    for _,part in ipairs(ns.TripPlanning.CollectionGoals(d.slug)) do M.Line(part.text..". "..part.note,"GameFontNormal") end

    local selected=M.Choose(rows,"tripPrepSelection","Quest preparation",function(row) return row.text end)

    if not selected then M.Line("The bundled data has no quest preparation for this dungeon and character.");return end

    local row=rows[selected]

    M.Heading(row.name);M.Line(row.text);M.Line(row.note)

    if row.quest then
        local chain,nextRow=ns.TripPlanning.QuestChain(row.quest)
        M.Heading("Quest chain")
        for _,step in ipairs(chain) do
            local status=step==nextRow and "Next" or step.status
            local label=step.label and (step.label.." - ") or ""
            M.Line(string.rep("  ",math.min(step.depth,6))..label..step.title..(status and (" - "..status) or ""))
        end
        if nextRow then
            M.Line(nextRow.action,"GameFontNormal")
            if nextRow.blocked then M.Line(nextRow.blocked,"GameFontHighlightSmall") end
            if nextRow.note then M.Line(nextRow.note,"GameFontHighlightSmall") end
            local goal=nextRow.goal
            if goal.map and goal.x and goal.y and not nextRow.blocked then
                M.Action("Map next stop",function() J.GoalWaypoint(goal) end,160)
            elseif goal.t~="accept" and J.OnQuest(goal.quest) then
                M.Action("Open quest in log",function() J.GoalWaypoint(goal) end,160)
            end
        elseif row.ready then
            M.Line("This dungeon quest is already in your log.","GameFontHighlightSmall")
        end
        if row.quest==3528 and not row.ready and not row.done then
            M.Line("Pick up The God Hakkar before entering Sunken Temple so you have the Egg of Hakkar for the event.","GameFontHighlightSmall")
        end
    end

end

local function questPriorities()
    local view=J.View()
    M.Heading("Do next")
    M.Line(view.title)
    local note=J.NoteFilter(view.title)(view.actionNote)
    if note then M.Line(note,"GameFontHighlightSmall") end
    if view.route.live then
        M.Action("Resume automatic leveling",function() J.Automatic();M.OpenJourneyPage("Now") end,235)
    elseif view.index then
        local seen,shown={},0
        if view.goal and view.goal.quest then seen[view.goal.quest]=true end
        for index=view.index,math.min(view.total,view.index+16) do
            local step=view.route.steps and view.route.steps[index]
            if ns.Rules.ForeverContent(step) and J.Applies(step.only) then
                for _,goal in ipairs(step.goals or {}) do
                    local id=goal.quest
                    if id and shown<4 and not seen[id] and J.Applies(goal.only) and not J.GoalDone(goal) and not J.OptionalDeferred(goal) then
                        seen[id]=true;shown=shown+1
                        if shown==1 then M.Heading("Coming up on this route") end
                        M.Line(J.GoalText(goal)..(goal.optional and " - Optional" or "").." - "..(step.text or view.route.name))
                    end
                end
            end
            if shown>=4 then break end
        end
    end
    M.Heading("Before your next dungeon")
    if J.Speedrunning() then M.Line("Speedrun mode is active. Switch to Questing + dungeons to plan a trip.","GameFontHighlightSmall") end
    local choices=ns.TripPlanning.RelevantDungeons()
    for i=1,math.min(4,#choices) do
        local entry=choices[i];local d=entry.dungeon;local pickup,active,locked=0,0,0
        for _,quest in ipairs(entry.quests) do
            if quest.ready then active=active+1
            elseif quest.blocked then locked=locked+1
            else pickup=pickup+1 end
        end
        M.Row(d.name.." - "..active.." in your log, "..pickup.." to pick up, "..locked.." to unlock","Prepare trip",function()
            M.tripPlanningSection="Dungeon trips";M.tripPriorityDungeon=d.slug;M.tripPrepSelection=nil;M.tripPrepSelectionIdentity=nil;M.Render()
        end)
    end
    if #choices==0 then M.Line("No unfinished dungeon preparation is documented near your level.") end
    M.Action("Onyxia attunement",function() M.OpenJourneyPage("Planning",nil,"Onyxia") end,200)
end
local function onyxiaPlanning()
    local rows,active,carried=ns.TripPlanning.Onyxia()
    M.Heading("Onyxia's Lair")
    M.Line("Level 60 raid. Carry the Drakefire Amulet in your inventory to enter.")
    if #rows==0 then M.Line("Your faction is unavailable.");return end
    if carried then M.Line("Drakefire Amulet found in your bags.","GameFontNormal")
    else M.Line("Drakefire Amulet hasn't been found in your bags.","GameFontHighlightSmall") end
    local nextStage=active
    if not nextStage then
        local latest=0
        for index,row in ipairs(rows) do if row.done then latest=index end end
        nextStage=rows[latest+1] and latest+1
    end
    if not carried and nextStage then
        local row=rows[nextStage]
        M.Heading((row.quest and "In your log - " or "Next checkpoint - ")..row.name);M.Line(row.note)
        if row.quest then M.Action("Open quest details",function() ns.QuestWorkspace.Details({id=row.quest}) end,200) end
    elseif not carried then
        M.Line("The last tracked quest is complete. Check where you stored the amulet before heading to the raid.")
    end
    M.Heading(ns.State.faction.." checkpoints")
    for _,row in ipairs(rows) do
        local status=row.done and "Complete" or row.quest and "In your log" or row.reference and "Reference" or "Pending"
        M.Line(row.name.." - "..status,"GameFontNormal");M.Line(row.note,"GameFontHighlightSmall")
    end
end
function M.RoutePlanning()

    local route=J.Selected();M.Heading("Route preparation")

    local sections={"Priorities","Class quests","Dungeon trips","Zone coverage","Onyxia"}

    local section=M.tripPlanningSection or "Priorities"

    local choices={};for _,name in ipairs(sections) do choices[#choices+1]={value=name,label=name} end

    local tabs=U.Options(M.body,choices,section,M.width-16,function(v) M.tripPlanningSection=v;M.tripPriorityDungeon=nil;M.Render() end,5)

    tabs:SetPoint("TOPLEFT",8,M.y);M.y=M.y-tabs:GetHeight()-12

    if section=="Priorities" then return questPriorities()
    elseif section=="Onyxia" then return onyxiaPlanning()
    elseif section=="Class quests" then

        local classes=J.ClassRoutes()

        local selected=M.Choose(classes,"tripClassSelection","Class quest routes",function(r) return r.name.." ("..r.min.."-"..r.max..")" end)

        if selected then

            local r=classes[selected];M.Line(r.name)

            for _,reward in ipairs(r.rewards or {}) do

                local info=ns.API.Item(reward.item)

                M.Line("Source-listed class reward: "..(info and info.link or "Item #"..reward.item),"GameFontNormal")

                local slots=info and ns.Data.equipSlots[info.equip]

                if slots and ns.State.role~="unknown" then

                    local comparison=ns.Gear.Compare({id=reward.item,info=info,link=info.link},slots[1])

                    if comparison then M.Line(string.format("Current %s stat estimate: %+.1f. Effects and weapon handling need separate judgment.",ns.State.role,comparison.delta),"GameFontHighlightSmall") end

                end

            end

            M.Line("Prepare its pickups before committing to dungeon trips. Progress uses your actual quest log and collected items.")

            M.Action("Follow this class route",function() J.Select(r.id);M.journeyPage="Now" end,240)

        else M.Line("No unfinished class route is available for your current character and level.") end

    elseif section=="Dungeon trips" then

        if M.tripPriorityDungeon then
            local dungeon=ns.Journal.Get(M.tripPriorityDungeon)
            if dungeon then
                M.Action("Choose another dungeon",function() M.tripPriorityDungeon=nil;M.Render() end,230)
                return M.DungeonPreparation(dungeon)
            end
        end

        local choices=ns.Journal.Entries()

        local picked=M.Choose(choices,"tripDungeonSelection","Prepare a dungeon trip",function(d) return d.name end)

        if picked then M.DungeonPreparation(choices[picked]) else M.Line("No eligible dungeon preparation is documented for this character.") end

    else

        local gaps=ns.TripPlanning.ZoneGaps(route)

        M.Line(#gaps.." eligible, level-relevant quests missing from the selected route in this zone.")

        local gap=M.Choose(gaps,"zoneGapSelection","Eligible quests missing from this route",function(q) return q.name.." (level "..q.level..")" end)

        if gap then M.Line(gaps[gap].name.." | Quest #"..gaps[gap].id.." has source eligibility data but no action in the selected route. Pickup and travel order need verification.")

        else M.Line("No additional gaps found in this zone's bundled metadata. This is not proof of complete live quest coverage.") end

    end

end



ns.Listen("JOURNEY_LOCATION_CHANGED",M.UpdateGuide)

