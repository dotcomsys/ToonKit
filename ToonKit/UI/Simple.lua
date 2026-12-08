local addonName, ns = ...
local M,U=ns.Main,ns.UI
U.revision="functional-ui-20261117"
local settings=M.Settings
local journey=M.Journey

local function campaign(J)
    local C=ns.Connected
    local categories={{value="Leveling",label="Leveling"},{value="Class",label="Class quests"},{value="Dungeon",label="Dungeons"}}
    local category=M.guideCategory or "Leveling"
    local current=J.Get(ns.char.route)
    local back=U.Button(M.body,"Current action",124,function() M.OpenJourneyPage("Now") end)
    back:SetPoint("TOPLEFT",8,M.y)
    local tabs=U.Options(M.body,categories,category,330,function(value)
        M.guideCategory=value;M.guideSelection=nil;M.Render()
    end,3)
    tabs:SetPoint("LEFT",back,"RIGHT",8,0)
    local search=U.Edit(M.body,265,M.guideQuery or "",function(query)
        M.guideQuery=query:lower():match("^%s*(.-)%s*$");M.guideSelection=nil;M.Render()
    end)
    search:SetPoint("LEFT",tabs,"RIGHT",12,0)
    U.Placeholder(search,"Find a guide by name or zone")
    M.y=M.y-math.max(tabs:GetHeight(),back:GetHeight())-10

    local rows,selected,recommended={},nil,nil
    local source=category=="Leveling" and J.Campaign() or J.Routes()
    local model={}
    for _,route in ipairs(source) do if route.category==category then model[#model+1]=route end end
    if category~="Leveling" then
        table.sort(model,function(a,b)
            if (a.min or 1)~=(b.min or 1) then return (a.min or 1)<(b.min or 1) end
            if a.name~=b.name then return a.name<b.name end
            return a.id<b.id
        end)
    end
    local query=M.guideQuery or ""
    for _,route in ipairs(model) do
        if query=="" or (route.name.." "..(route.zoneName or "")):lower():find(query,1,true) then
            local active=current and route.id==current.id
            local minimum,maximum=route.min or 1,route.max or 60
            local label=minimum==maximum and ("Level "..minimum) or ("Levels "..minimum.."–"..maximum)
            local section=category=="Leveling" and ("Levels "..(math.floor((minimum-1)/10)*10+1).."–"..(math.floor((minimum-1)/10)*10+10)) or category
            rows[#rows+1]={value=route.id,label=route.name,section=section,subtitle=label..(active and " · Current guide" or ""),route=route}
            if route.id==M.guideSelection then selected=route end
            if active or not recommended and minimum<=ns.State.level and maximum>=ns.State.level then recommended=route end
        end
    end
    if #rows==0 then M.Line("No guides match. Try another name or choose a different category.");return end
    selected=selected or recommended or rows[1].route
    local top=M.y
    local height=math.max(240,M.scroll:GetHeight()+top-30)
    local width=math.floor((M.width-24)*.52)
    local list=C.Pane(M.body,width,height,8,top,"journeyBrowseList")
    local preview=C.Pane(M.body,M.width-width-24,height,width+16,top,"journeyBrowsePreview",true)
    local key=category..":"..query
    local reveal=list.context~=key
    if reveal then list.context=key;list.scroll:SetVerticalScroll(0) end
    C.ScrollJournalList(list,rows,selected.id,function(id) M.guideSelection=id;M.Render() end,reveal)
    local ready=ns.State.level>=(selected.min or 1)
    C.Read(preview,function()
        M.Heading(selected.name)
        local minimum,maximum=selected.min or 1,selected.max or 60
        M.Line(minimum==maximum and ("Level "..minimum) or ("Levels "..minimum.."–"..maximum),"GameFontNormal")
        if selected.zoneName then M.Line(selected.zoneName) end
        if selected.source then M.Line(selected.source,"GameFontHighlightSmall") end
        local complete,total,turnedIn,quests=J.GuideProgress(selected)
        M.Heading("Guide progress")
        if quests>0 then M.Line(turnedIn.." / "..quests.." guide quests turned in") end
        M.Line(complete.." / "..total.." guide steps complete")
        local nextID=J.NextID(selected)
        local nextRoute=nextID and J.Get(nextID)
        if nextRoute then M.Line("Next guide · "..nextRoute.name,"GameFontHighlightSmall") end
        if not ready then M.Line("Available at level "..selected.min..".","GameFontHighlightSmall") end
    end,"journeyBrowse:"..selected.id)
    C.Footer(preview,{{label="Follow guide",enabled=ready,run=function()
        if J.Select(selected.id,"manual",true) then
            M.OpenJourneyPage("Now")
        end
    end}})
    M.y=top-height-8
end

function M.Journey()
    local J=ns.Journey
    if M.journeyPage=="Campaign" and ns.db.settings.modules.journey then return campaign(J) end
    if ns.db.settings.modules.journey and (M.routePicker or not M.journeyPage or M.journeyPage=="Now" or M.journeyPage=="Campaign") then
        local withDungeons=(ns.char.dungeonJourney or {}).enabled==true
        local free=ns.char.route=="live" and ns.char.routeMode=="manual"
        local current=free and "free" or J.Speedrunning() and "speedrun" or withDungeons and "dungeons" or "questing"
        local mode=U.Options(M.body,{
            {value="questing",label="Questing",tooltip={"Follow the questing campaign. Individually included dungeon quests can still appear."}},
            {value="dungeons",label="Questing + dungeons",tooltip={"Keep your questing progress and include eligible dungeon quests by default."}},
            {value="speedrun",label="Speedrun",tooltip={"Follow outdoor leveling without automatic dungeon detours."}},
            {value="free",label="Free Questing",tooltip={"Choose work from your quest log without following a campaign route."}},
        },current,600,function(value)
            if value=="free" then
                ns.char.journeyFreeReturn={id=ns.char.route,mode=ns.char.routeMode}
                J.Select("live","manual");M.Render();return
            end
            if free then
                local previous=ns.char.journeyFreeReturn
                ns.char.journeyFreeReturn=nil
                ns.char.route,ns.char.routeMode=previous and previous.id,previous and previous.mode
            end
            if value=="speedrun" then
                local sameMode=J.Speedrunning()
                J.SetGoal("speedrun")
                if free and sameMode and not ns.char.route then J.Automatic() end
            else
                ns.DungeonJourney.Configure(value=="dungeons",true)
                if J.Speedrunning() then J.SetGoal("casual") else J.Advance();ns.Emit("STATE_CHANGED") end
            end
            M.Render()
        end,4)
        local browse=U.Button(M.body,"Browse guides",136,function() M.OpenJourneyPage("Campaign") end)
        browse:SetPoint("TOPLEFT",8,M.y)
        local review=U.Button(M.body,"Route steps",112,function() M.OpenJourneyPage("Review") end)
        review:SetPoint("LEFT",browse,"RIGHT",8,0)
        mode:SetPoint("TOPRIGHT",-8,M.y);M.y=M.y-math.max(mode:GetHeight(),browse:GetHeight(),review:GetHeight())-10
    end
    if M.routePicker or M.journeyPage and M.journeyPage~="Now" then
        return journey()
    end
    M.preparationOpen=false;M.journeyPage="Now"
    if not ns.db.settings.modules.journey then
        M.Line("Journey is off.");M.Action("Enable Journey",function() ns.db.settings.modules.journey=true;ns.Emit("STATE_CHANGED") end,200);return
    end
    local view=J.View();local C=ns.Connected
    if M.JourneyBranchChoices(view) then return end
    local goalKey=view.goal and view.goal.id or view.title
    if M.journeyGoalKey~=goalKey then M.journeyGoalKey=goalKey;M.journeyNotes=false end
    local top=M.y;local height=math.max(240,M.scroll:GetHeight()+top-32)
    local leftWidth=math.floor((M.width-24)*.55)
    local task=C.Pane(M.body,leftWidth,height,8,top,"journeyCurrent")
    local guide=C.Pane(M.body,M.width-leftWidth-24,height,leftWidth+16,top,"journeyGuide",true)
    C.Read(task,function()
        local routeName=view.route.name or "Journey"
        M.Line(view.route.planSlug and routeName:match("^[^:]+") or routeName,"GameFontNormal")
        M.DungeonPreparationLink(view.route,view.goal)
        local leveling=view.route.category=="Leveling"
        local source=leveling and (view.route.source or "ToonKit")
        local levels=leveling and view.route.min and view.route.max and " · Levels "..view.route.min.."–"..view.route.max or ""
        if source then
            local selection=ns.char.routeMode=="manual" and " · Manually selected" or ""
            M.Line(source.." leveling guide"..levels..selection,"GameFontHighlightSmall")
        end
        if view.step then M.Line(view.progress,"GameFontHighlightSmall") end
        M.y=M.y-14
        local row=U.New("Button",M.body,nil,"journeyCurrentAction");row:SetPoint("TOPLEFT",8,M.y);row:SetWidth(M.width-16)
        row.icon=row.icon or row:CreateTexture(nil,"ARTWORK");row.icon:SetPoint("TOPLEFT",0,-2);row.icon:SetSize(20,20)
        local detail=J.ObjectiveDetail(view.goal)
        M.JourneyRowDetail(row,view.goal,false,nil,M.width-16,0,-2);row.source:Hide()
        local inset=detail.item and 54 or 28
        local title=U.Label(row,view.title,inset,-2,M.width-inset-26,"GameFontNormalLarge")
        local headerHeight=math.max(34,title:GetStringHeight()+10)
        local membersHeight=M.RenderTaskMembers(row,view.bundle, M.width-28,headerHeight)
        row:SetHeight(headerHeight+membersHeight);M.y=M.y-row:GetHeight()-6
        row:SetScript("OnClick",function() J.Destination(J.View()) end)
        U.Tooltip(row,view.title,{view.actionNote or view.travelInstructions or view.hint})
        if view.amount then M.Line(M.JourneyObjectiveAmount(view.title,view.amount),"GameFontNormal") end
        if view.quest then M.Line(view.quest,"GameFontHighlightSmall") end
        local point=view.pickup or view.point
        local mapInfo=point and point.map and ns.API.Call("C_Map","GetMapInfo",point.map)
        local destination=type(mapInfo)=="table" and ns.Safe(mapInfo.name)
        if view.approachCaption then M.Line(view.approachCaption,"GameFontHighlightSmall")
        elseif type(destination)=="string" and destination~="" then M.Line(destination,"GameFontHighlightSmall") end
        if view.pickup then M.Line("First: "..J.GoalText(view.pickup),"GameFontNormal")
        elseif view.contact then M.Line(view.contact,"GameFontNormal") end
        local note
        if view.blocked then note=view.hint
        elseif view.route.live or ns.db.settings.guideNotes~=false then
            note=view.approach and view.actionNote or (not view.approach and (view.travelInstructions or view.actionNote or view.hint))
        end
        if note and note~="" and note~=view.title and note~=view.contact then
            M.Line(note,"GameFontHighlightSmall")
        end
        if view.paused then M.Line("Paused","GameFontNormal") end
        if ns.char.customWaypoint then
            M.Action("Resume guide destination",function() ns.Navigation.ClearCustomWaypoint();ns.char.questFocus=nil;ns.Navigation.Refresh();ns.Emit("STATE_CHANGED") end,230)
        end
    end,"task:"..tostring(goalKey))
    task.scroll:ClearAllPoints();task.scroll:SetPoint("TOPLEFT",14,-14);task.scroll:SetPoint("BOTTOMRIGHT",-32,87);C.UpdateScroll(task)
    local buttons={{label=view.pickup and "Prerequisite" or "Map",run=function() J.Destination(J.View()) end,enabled=view.point~=nil or view.pickup~=nil or view.goal and view.goal.quest~=nil},
        {label="Undo",run=J.Undo},{label=view.paused and "Resume" or "Pause",run=J.Pause},
        {label="Skip task",run=function() J.Skip(J.View()) end,enabled=view.goal~=nil and not view.paused}}
    local width=(task:GetWidth()-34)/4
    for index,action in ipairs(buttons) do
        local b=U.Button(task,action.label,width,action.run);b:SetPoint("BOTTOMLEFT",12+(index-1)*(width+3),46);b:SetEnabled(action.enabled~=false)
    end
    local play=U.Button(task,"Show floating guide",task:GetWidth()-24,function() ns.SetSetting("guide",true);U.main:Hide() end);play:SetPoint("BOTTOMLEFT",12,12)
    if view.manual and not view.paused and not view.blocked then
        local done=U.Button(task,view.travel and "Arrived" or "Done",130,function() J.Confirm(J.View()) end)
        done:SetPoint("TOPRIGHT",-14,-12)
        -- Keep manual acknowledgment separate from Skip; native quest actions
        -- never gain a synthetic Done control.
        task.scroll:SetPoint("TOPLEFT",14,-48);C.UpdateScroll(task)
    end
    C.Read(guide,function()
        M.Heading("Route ahead")
        if view.manualNext and not view.paused then M.Action("Continue to next guide",J.NextRoute,200) end
        if view.stopPreview and #view.stopPreview>0 then
            M.Line("At this stop","GameFontNormal")
            for _,text in ipairs(view.stopPreview) do M.Line(text,"GameFontHighlightSmall") end
        end
        if view.tripChecklist then
            M.Heading("Dungeon preparation")
            M.Line(view.tripChecklist,"GameFontHighlightSmall")
        end
        if view.route.live then
            M.Line("Quest log mode follows accepted quests. Resume automatic leveling for a route with ordered pickups and travel.","GameFontHighlightSmall")
        end
        local shown=0
        if view.index and view.route.steps then
            for i=view.index+1,#view.route.steps do
                local step=view.route.steps[i]
                if not step.superseded and J.Applies(step.only) and not J.Status(view.route,i) then
                    M.Line(step.text or step.title or "Continue guide")
                    shown=shown+1
                    if shown==4 then break end
                end
            end
        end
        if shown==0 and view.nextTitle and view.nextTitle~="" then M.Line(view.nextTitle,"GameFontNormal") end
        local width=(M.width-29)/2
        local automatic=U.Button(M.body,ns.char.routeMode=="manual" and "Resume automatic leveling" or "Find next guide",width,J.Automatic)
        local tools=M.JourneyTools(M.body,width,true)
        automatic:SetPoint("TOPLEFT",8,M.y);tools:SetPoint("TOPLEFT",width+15,M.y)
        M.y=M.y-math.max(automatic:GetHeight(),tools:GetHeight())-8
        M.y=M.y-10
        local instructions=view.travelInstructions or view.actionNote or view.hint
        if instructions and instructions~="" then
            M.Action(M.journeyNotes and "Hide instructions" or view.approach and "Travel directions" or "Full instructions",function() M.journeyNotes=not M.journeyNotes;M.Render() end,200)
        end
        if M.journeyNotes then
            M.y=M.y-8;M.Line(instructions or "")
            local detail=J.ObjectiveDetail(view.goal);if detail.source then M.Line(detail.source,"GameFontHighlightSmall") end
        end
    end,"guide:"..tostring(goalKey))
    M.y=top-height-8
end

local function toggle(key,label,detail)
    M.Row(label..(detail and "\n"..detail or ""),ns.db.settings[key] and "Turn off" or "Turn on",function()
        ns.SetSetting(key,not ns.db.settings[key])
    end,detail and {detail})
end

-- Keep everyday choices together. Detailed tools remain available on request.
function M.Settings()
    if M.helpOpen then
        M.Heading("Getting started")
        M.Line("Take one task at a time. You can always come back here using the Help button.")
        M.Row("What should I do next?\nOpen Journey to see your current task and directions.","Open Journey",function() M.OpenJourneyPage("Now") end)
        M.Row("Where are my quests?\nYour quest log shows the quests you have already accepted.","My quests",function() ns.QuestWorkspace.OpenLog() end)
        M.Row("Where are my items?\nOpen your bags to search for an item or see your free space.","Open bags",function() ns.Inventory.Toggle() end)
        M.Row("Is this equipment useful?\nPick a slot to find items, compare them and see their sources.","Find equipment",function() M.OpenQuickGear() end)
        M.Heading("A few useful things to know")
        M.Line("Quest progress updates as you play. For travel or other manual tasks, press Done only after you have finished. Skip leaves a task unfinished; Undo reverses your last supported guide change.")
        M.Line("Show destination marks a known location on your map. The arrow points toward it; follow the terrain and roads yourself.")
        M.Line("Press Escape to close the journal. To open it again, click the ToonKit minimap button or type /tk in chat.")
        M.Action("Back to settings",function() M.helpOpen=false;M.Render() end,230)
        return
    end
    local tabs=U.Options(M.body,{{value="everyday",label="Everyday settings"},{value="advanced",label="Advanced settings"}},M.advancedSettings and "advanced" or "everyday",M.width-16,function(value)
        M.advancedSettings=value=="advanced";M.Render()
    end)
    tabs:SetPoint("TOPLEFT",8,M.y);M.y=M.y-tabs:GetHeight()-12
    if M.advancedSettings then
        return settings()
    end
    M.Heading("Make yourself comfortable")
    M.Line("Choose what you want to see while playing. Your quests, routes and saved plans stay intact.")
    toggle("guide","Route guide","Show your current route action while playing.")
    toggle("questTrackerEnabled","Quest tracker","Show tracked quests by zone and difficulty.")
    toggle("xpDisplay","XP and status bar","Show the XP and utility bar.")
    toggle("inventory","ToonKit bags","Organize your carried items in one bag window.")
    toggle("mapPins","Guide and book map markers")
    toggle("questMapPins","Quest map markers")
    toggle("minimap","Minimap button")
    toggle("locked","Lock window positions")
    M.Heading("Reading size")
    local sizes=U.Options(M.body,{{value=1,label="Normal"},{value=1.15,label="Larger"},{value=1.3,label="Largest"}},
        ns.db.settings.textScale,M.width-16,function(value)
            if value==ns.db.settings.textScale then return end
            if ns.Preferences.Set("textScale",value) then M.Render() end
        end)
    sizes:SetPoint("TOPLEFT",8,M.y);M.y=M.y-sizes:GetHeight()-12
    M.Heading("My role")
    M.Line("Used for gear advice. This does not change your talents.","GameFontHighlightSmall")
    local roles=U.Options(M.body,{{value="auto",label="Detect from talents"},{value="tank",label="Tank"},{value="healer",label="Healer"},{value="melee",label="Melee"},{value="ranged",label="Ranged"},{value="caster",label="Caster"}},ns.char.playstyle,M.width-16,function(value)
        ns.char.playstyle=value;ns.Talents.Detect();ns.Emit("STATE_CHANGED")
    end)
    roles:SetPoint("TOPLEFT",8,M.y);M.y=M.y-roles:GetHeight()-12
    M.Action("Center my windows",function()
        ns.db.settings.positions={};ns.Preferences.ApplyPositions()
    end,230)
    M.Heading("More options")
    M.Line("Appearance, bag categories, map layers and other detailed preferences are available when you need them.","GameFontHighlightSmall")
    M.Action("Open advanced settings",function() M.advancedSettings=true;M.Render() end,230)
    M.Action("Copy troubleshooting report",ns.ShowDiagnostics,250)
end
