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
            local label=minimum==maximum and ("Level "..minimum) or ("Levels "..minimum.."-"..maximum)
            local section=category=="Leveling" and ("Levels "..(math.floor((minimum-1)/10)*10+1).."-"..(math.floor((minimum-1)/10)*10+10)) or category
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
        M.Line(minimum==maximum and ("Level "..minimum) or ("Levels "..minimum.."-"..maximum),"GameFontNormal")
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

-- Only browse authored checkpoints. Moving through this list cannot advance a quest.
local function trails(zone)
    local choices={}
    for _,record in ipairs(ns.Data.interiorTrails) do
        local trail=ns.Travel.InteriorTrail(record.id)
        local start=trail.steps[1]
        if start.map==zone then
            choices[#choices+1]={value=trail.id,label=trail.name..string.format(" · %.1f, %.1f",start.x*100,start.y*100),trail=trail}
        end
    end
    if #choices==0 then return end
    local selected=choices[1]
    for _,row in ipairs(choices) do if row.value==M.trailID then selected=row end end
    local trail=selected.trail
    local steps=trail.steps
    local index=math.max(1,math.min(#steps,M.trailID==trail.id and M.trailIndex or 1))
    local p=steps[index]
    local function choose(i) M.trailID=trail.id;M.trailIndex=i;M.Render() end
    local picker=U.Cycle(M.body,choices,trail.id,310,function(id) M.trailID=id;M.trailIndex=1;M.Render() end)
    picker.choiceTitle="Interior routes by starting point"
    picker:SetPoint("TOPLEFT",8,M.y)
    local prev=U.Button(M.body,"Previous",92,function() choose(index-1) end)
    prev:SetPoint("LEFT",picker,"RIGHT",6,0);prev:SetEnabled(index>1)
    local nextStep=U.Button(M.body,"Next",80,function() choose(index+1) end)
    nextStep:SetPoint("LEFT",prev,"RIGHT",6,0);nextStep:SetEnabled(index<#steps)
    local text=string.format("%d / %d   ·   %.1f, %.1f   ·   Z %.0f",index,#steps,p.x*100,p.y*100,p.z)
    local navigate=U.Button(M.body,"Follow trail",108,function()
        ns.Navigation.FollowTrail(trail,index)
    end)
    navigate:SetPoint("TOPRIGHT",-8,M.y)
    local label=U.Label(M.body,text,516,M.y-5,M.width-640,"GameFontNormal")
    M.y=M.y-math.max(picker:GetHeight(),label:GetStringHeight()+10,navigate:GetHeight())-7
    M.Line("Follow from the selected point. Stops advance at the right height. Right-click the arrow to stop.","GameFontHighlightSmall")
end
local function travelPage()
    local T=ns.Travel
    M.Action("Back to current action",function() M.journeyPage="Now";M.Render() end,215)
    local tab=M.travelSection or "zones"
    local tabs=U.Options(M.body,{{value="zones",label="Walking entrances"},{value="doors",label="Caves and exits"},
        {value="access",label="Hidden approaches"},{value="air",label="Flight times"}},tab,M.width-20,function(value) M.travelSection=value;M.Render() end,4)
    tabs:SetPoint("TOPLEFT",8,M.y);M.y=M.y-tabs:GetHeight()-10
    local function sort(rows)
        table.sort(rows,function(a,b) return a.name==b.name and a.id<b.id or a.name<b.name end)
        return rows
    end
    if tab=="air" then
        local mode=M.flightMode or (next(ns.char.travelFlights or {}) and "mine" or ns.State.faction=="Horde" and "Horde" or "Alliance")
        local selector=U.Options(M.body,{{value="mine",label="My routes"},{value="Horde",label="Horde reports"},
            {value="Alliance",label="Alliance reports"}},mode,M.width-20,function(value) M.flightMode=value;M.Render() end,3)
        selector:SetPoint("TOPLEFT",8,M.y);M.y=M.y-selector:GetHeight()-10
        if mode~="mine" then
            local origins,byID={},{}
            local function nodeName(id)
                local node=(ns.char.travelNodes or {})[id]
                return node and node.name or ns.Data.flightNames[id] or ("Flight point #"..id)
            end
            local function add(a,b,time,source,path)
                local origin=byID[a]
                if not origin then
                    origin={id=a,value=a,icon="Interface\\Icons\\Ability_Mount_Wyvern_01",name=nodeName(a),label=nodeName(a),rows={}}
                    byID[a]=origin;origins[#origins+1]=origin
                end
                local rows=origin.rows
                rows[#rows+1]={name=nodeName(b),id=path or "",time=time,source=source}
            end
            local reports,itineraries=ns.Forever.FlightCatalog(mode)
            for a,targets in pairs(reports) do
                for b in pairs(targets) do add(a,b,T.ReportedFlight(mode,a,b),T.FlightSource(mode,a,b)) end
            end
            local account=T.AccountFlights(mode)
            local recorded={}
            for _,ride in ipairs(account) do
                if not ride.unknown then recorded[table.concat(ride.nodes,">")]=true end
            end
            local covered={}
            for _,ride in ipairs(account) do covered[ride.nodes[1]..">"..ride.nodes[#ride.nodes]]=true end
            for sequence in pairs(itineraries) do
                local stops,first,last={}
                for token in sequence:gmatch("%d+") do
                    last=tonumber(token);first=first or last
                    stops[#stops+1]=ns.Data.flightNames[last]
                end
                local source=T.RouteSource(mode,sequence)
                covered[first..">"..last]=true
                if not recorded[sequence] or source=="DBM" then
                    add(first,last,T.RouteReport(mode,sequence),source,table.concat(stops," -> "))
                end
            end
            for _,ride in ipairs(account) do
                local stops={}
                for _,id in ipairs(ride.nodes) do stops[#stops+1]=nodeName(id) end
                add(ride.nodes[1],ride.nodes[#ride.nodes],ride.time,
                    ride.count==1 and "Your ride" or "Your average, "..ride.count.." trips",
                    not ride.unknown and table.concat(stops," -> ") or nil)
            end
            local offers=(ns.char.offeredFlights or {})[tostring(ns.API.Client().build)..":"..mode]
            for a,targets in pairs(offers or {}) do
                for b,path in pairs(targets) do
                    local sequence=type(path)=="table" and table.concat(path,">")
                    if sequence and not recorded[sequence] and not ns.Forever.Flight(mode,sequence) then
                        local names={}
                        for _,id in ipairs(path) do names[#names+1]=nodeName(id) end
                        add(a,b,"Untimed","Fly this itinerary to record it",table.concat(names," -> "))
                    elseif path==true and not ns.Forever.Endpoint(mode,a,b) and not covered[a..">"..b] then
                        add(a,b,"Untimed","Offered by the flight master. Fly to record")
                    end
                end
            end
            sort(origins)
            local origin=byID[M.reportOrigin] or byID[T.lastOrigin] or origins[1]
            if not origin then M.Line("No published Forever measurements for this faction.");return end
            local C=ns.Connected
            local height=math.max(225,M.scroll:GetHeight()+M.y-12)
            local w=math.floor(M.width*.32)
            local left=C.Pane(M.body,w,height,8,M.y,"flightOrigins")
            local right=C.Pane(M.body,M.width-w-24,height,w+16,M.y,"flightReports")
            left.scroll:SetPoint("TOPLEFT",12,-42)
            U.Label(left,"Departures  ·  "..#origins,8,-10,w-20,"GameFontNormal")
            for _,row in ipairs(origins) do row.subtitle=#row.rows.." reports" end
            C.JournalList(left,origins,origin.id,function(id) M.reportOrigin=id;M.Render() end,left.mode~=mode)
            left.mode=mode
            C.Read(right,function()
                M.Heading("From "..origin.name)
                M.Line("Times are minutes and seconds. Ranges show differing reports. Your stops and build may differ.","GameFontHighlightSmall")
                for _,row in ipairs(sort(origin.rows)) do
                    local time=U.Label(M.body,row.time,8,M.y,122,"GameFontNormalLarge")
                    local name=U.Label(M.body,row.name,136,M.y,M.width-148,"GameFontNormal")
                    M.y=M.y-math.max(time:GetStringHeight(),name:GetStringHeight(),18)-4
                    local note=U.Label(M.body,row.source.." · "..(row.id~="" and row.id or "Stops unknown"),136,M.y,M.width-148,"GameFontHighlightSmall")
                    M.y=M.y-math.max(14,note:GetStringHeight())-13
                end
            end,mode..origin.id)
            M.y=M.y-height
            return
        end
        local nodes=ns.char.travelNodes or {}
        local origins,total,measured,missing,reports={},0,0,0,0
        for id,targets in pairs(ns.char.travelFlights or {}) do
            if nodes[id] and next(targets) then
                origins[#origins+1]={id=id,name=nodes[id].name}
                for dest in pairs(targets) do
                    total=total+1
                    local time=T.FlightRecord(id,dest)
                    local route=T.OfferedPath(id,dest)
                    if time then measured=measured+1
                    elseif (route and T.RouteReport(ns.State.faction,table.concat(route,">"))) or T.ReportedFlight(ns.State.faction,id,dest) then
                        reports=reports+1
                    end
                    if not route then missing=missing+1 end
                end
            end
        end
        M.Heading((ns.State.faction or "My faction").." · Departure")
        if next(ns.db.timedFlights or {}) then
            local summary=M.Action("Copy recorded flight times",ns.ShowFlightReport,245)
            if next(ns.db.flightLog or {}) then
                local log=U.Button(M.body,"Copy individual trips",190,ns.ShowFlightLog)
                log:SetPoint("LEFT",summary,"RIGHT",8,0)
            end
        end
        if #origins==0 then M.Line("Visit a flight master to load the destinations your character can reach.");return end
        M.Line(measured.." of "..total.." routes timed across "..#origins.." visited departures on this character.")
        M.Line(reports.." with only a community report · "..(total-measured-reports).." without a time.","GameFontHighlightSmall")
        if missing>0 then M.Line(missing.." routes need stop data. Reopen the departure flight map.","GameFontHighlightSmall") end
        sort(origins)
        if not M.travelOriginIdentity then
            for i,row in ipairs(origins) do if row.id==T.lastOrigin then M.travelOrigin=i end end
        end
        local origin=origins[M.Choose(origins,"travelOrigin","Departure",function(r) return r.name end)]
        local rows,timed={},0
        for id in pairs(ns.char.travelFlights[origin.id]) do
            if nodes[id] then
                local path,last,range=T.FlightHistory(origin.id,id)
                local time=T.FlightTime(origin.id,id)
                if last then timed=timed+1 end
                rows[#rows+1]={id=id,name=nodes[id].name,path=path,last=last,time=time,range=range}
            end
        end
        M.Heading(origin.name.." · "..timed.." of "..#rows.." routes timed personally")
        M.Line("Personal times use this build. Only routes with recorded stops can match your exact path.","GameFontHighlightSmall")
        local index=M.Choose(sort(rows),"travelArrival","Destination",function(r) return r.name.." · "..r.time end)
        if index then
            local r=rows[index]
            M.Line(r.path or (origin.name.." -> "..r.name),"GameFontNormal")
            M.Line(r.time..(r.last and (" · Last flight "..r.last) or ""))
            if r.range then M.Line("Observed range "..r.range) end
        end
        return
    end
    local zones,seen={},{}
    local current=ns.API.Position()
    local function addZone(map)
        if not map or seen[map] then return end
        seen[map]=true
        local info=ns.API.Call("C_Map","GetMapInfo",map)
        local name=info and ns.Safe(info.name)
        if name then zones[#zones+1]={id=map,name=name} end
    end
    for map in pairs(ns.Data.doorFrames) do addZone(map) end
    if tab=="doors" then
        addZone(current)
        for _,p in ipairs(ns.Data.recordedEntrances) do addZone(p.map) end
        for map in pairs(ns.char.interiorArrivals or {}) do addZone(map) end
        for map,links in pairs(ns.char.zoneCrossings or {}) do
            addZone(map)
            for _,link in ipairs(links) do addZone(link.to) end
        end
    end
    sort(zones)
    if not M.travelZoneIdentity then
        for i,row in ipairs(zones) do if row.id==current then M.travelZone=i end end
    end
    M.Heading("Choose a zone")
    local selected=M.Choose(zones,"travelZone","Zone",function(r) return r.name end,true)
    if not selected then return end
    local zone=zones[selected]
    if tab=="doors" then trails(zone.id) end
    local list=tab=="zones" and T.WalkExits(zone.id) or tab=="access" and T.AccessPoints(zone.id) or T.Passages(zone.id)
    local rows={}
    for _,p in ipairs(list) do
        local label=p.label..string.format(" · %.1f, %.1f",p.x*100,p.y*100)
        if p.farSide then label=label.." (far side)" end
        if p.unassigned then label=label.." (zone unconfirmed)" end
        rows[#rows+1]={name=label,id=zone.id.."/"..p.x.."/"..p.y.."/"..label,point=p}
    end
    M.Heading(zone.name.." · "..#rows.." map markers")
    if tab=="doors" then M.Line("An approach can be outside the opening. Interior exits require a map link or an observed crossing.","GameFontHighlightSmall") end
    local i=M.Choose(sort(rows),"travelPlace","Location",function(r) return r.name end,true)
    if not i then M.Line("No mapped locations for this selection.");return end
    local p=rows[i].point
    M.Line(rows[i].name,"GameFontNormal")
    M.Line(p.source or p.provenance,"GameFontHighlightSmall")
    M.Action("Preview on map",function() ns.World.PreviewStop(p,p.label) end,180)
    M.Action("Navigate here",function()
        ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,z=p.z,passage=p.label,connection=p.connection,
            from=p.from or p.map,to=p.to,arrival=p.arrival},true)
    end,180)
    if p.personal then
        M.Action("Forget my marker",function() T.ForgetOpening(p);M.travelPlace=nil;M.Render() end,180)
    end
    local others=T.OtherOpenings(p)
    if #others>0 then
        M.Heading((p.instance or p.approachFor) and "Related entrances" or "Other openings")
        M.Line((p.instance or p.approachFor) and "Recorded approaches and entry points for this instance." or "These belong to the same structure. Internal connections and one-way drops may vary.","GameFontHighlightSmall")
        for _,other in ipairs(others) do
            local q=other
            M.Row(q.label..string.format(" · %.1f, %.1f",q.x*100,q.y*100),"Preview",
                function() ns.World.PreviewStop(q,q.label) end,{q.source})
        end
    end
end

function M.Journey()
    if M.journeyPage=="Travel" then return travelPage() end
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
        },current,math.min(670,M.width-425),function(value)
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
        local flights=U.Button(M.body,"Flight times",120,function()
            M.travelSection="air";M.OpenJourneyPage("Travel")
        end)
        flights:SetPoint("LEFT",review,"RIGHT",8,0)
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
        local levels=leveling and view.route.min and view.route.max and " · Levels "..view.route.min.."-"..view.route.max or ""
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
        if detail.source and not view.approach then M.Line(detail.source,"GameFontHighlightSmall") end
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
            note=view.travelInstructions or view.actionNote or view.hint
        end
        if note and note~="" and note~=view.title and note~=view.contact and note~=view.approachCaption then
            M.Line(note,"GameFontHighlightSmall")
        end
        if not view.approach then
            if view.supplySummary then M.Line(view.supplySummary,"GameFontNormal") end
            if view.followup then M.Line(view.followup,"GameFontHighlight") end
        end
        if view.paused then M.Line("Paused","GameFontNormal") end
        local approach=not view.blocked and not view.paused and not view.approach and ns.Travel.QuestApproach(view.goal)
        if approach and (approach.access or approach.z or not ns.Travel.returnDoor) then
            M.Row(approach.label..string.format(" · %.1f, %.1f",approach.x*100,approach.y*100),approach.trailID and "Follow trail" or "Go to entrance",function()
                ns.Navigation.FollowEntrance(approach,view.goal,true)
            end,{approach.source,"Right-click the arrow to resume the quest."})
        end
        if ns.Travel.returnDoor then
            local door=ns.Travel.returnDoor
            M.Row(door.label..string.format(" · %.1f, %.1f",door.x*100,door.y*100),"Guide me out",function()
                if door==ns.Travel.returnDoor then
                    ns.Navigation.SetCustomWaypoint({map=door.map,x=door.x,y=door.y,z=door.z,passage=door.label,returnToDoor=true},false)
                end
            end,{door.source,"Returns to your last entry point without finishing this task."})
        end
        if ns.char.customWaypoint then
            M.Action("Resume guide destination",function() ns.Navigation.ClearCustomWaypoint();ns.char.questFocus=nil;ns.Navigation.Refresh();ns.Emit("STATE_CHANGED") end,230)
        end
    end,"task:"..tostring(goalKey))
    task.scroll.pageInset=nil;task.scroll:ClearAllPoints();task.scroll:SetPoint("TOPLEFT",14,-14);task.scroll:SetPoint("BOTTOMRIGHT",-16,87);C.UpdateScroll(task)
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
    local section=M.journeySection or "next"
    local options=U.Options(guide,{{value="next",label="Ahead"},{value="access",label="Way in"},
        {value="prepare",label="Prepare"},{value="later",label="In log ("..#(view.scheduledLater or {})..")"}},
        section,guide:GetWidth()-24,function(value) M.journeySection=value;M.Render() end,4)
    options:SetPoint("TOPLEFT",12,-12)
    guide.scroll:SetPoint("TOPLEFT",12,-20-options:GetHeight())
    C.Read(guide,function()
        if section=="access" then
            local goal=view.pickup or (not view.blocked and view.goal)
            local dest=goal and ns.Navigation.Destination(goal)
            local approach=goal and ns.Travel.QuestApproach(goal)
            if approach then
                M.Row("Guide approach · "..approach.label,"Preview",function() ns.World.PreviewStop(approach,approach.label) end,{approach.source})
            end
            local w,h
            if dest and dest.map then w,h=ns.WalkingNavigation.Scale(dest.map) end
            if dest and dest.x and dest.y and w and h then
                local info=ns.API.Call("C_Map","GetMapInfo",dest.map)
                M.Heading((info and ns.Safe(info.name) or "Objective")..string.format(" · %.1f, %.1f",dest.x*100,dest.y*100))
                local route=ns.WalkingNavigation.route
                if route and route.path and route.index and route.target.map==dest.map
                    and route.target.x==dest.x and route.target.y==dest.y and route.target.z==dest.z then
                    for i=route.index,#route.path do
                        local bend=route.path[i]
                        if bend.landmark then
                            M.Row("On your walking route · "..bend.landmark,"Preview",function() ns.World.PreviewStop(bend,bend.landmark) end)
                            break
                        end
                    end
                end
                local nearby={}
                for _,list in ipairs({ns.Travel.Passages(dest.map),ns.Travel.AccessPoints(dest.map)}) do
                    for _,p in ipairs(list) do
                        local yards=math.sqrt(((p.x-dest.x)*w)^2+((p.y-dest.y)*h)^2)
                        if p~=approach and yards<=200 then nearby[#nearby+1]={point=p,yards=yards} end
                    end
                end
                table.sort(nearby,function(a,b) return a.yards<b.yards end)
                if #nearby==0 then M.Line("No additional openings or approaches within 200 yards.")
                else M.Line("Distance from the objective on the map. Nearby openings may lead to other floors.","GameFontHighlightSmall") end
                local shown,count={},0
                for _,entry in ipairs(nearby) do
                    local p=entry.point
                    local key=string.format("%.4f/%.4f",p.x,p.y)
                    if not shown[key] then
                        shown[key]=true
                        M.Row(p.label..string.format(" · %.0f yd\n%.1f, %.1f",entry.yards,p.x*100,p.y*100),
                            "Preview",function() ns.World.PreviewStop(p,p.label) end,{p.source})
                        count=count+1
                        if count==5 then break end
                    end
                end
            else M.Line("No mapped objective for this step. Browse openings by zone.") end
            M.Action("Caves and exits",function() M.travelSection="doors";M.OpenJourneyPage("Travel") end,208)
            M.Action("Hidden approaches",function() M.travelSection="access";M.OpenJourneyPage("Travel") end,208)
            return
        elseif section=="later" then
            M.Heading("Scheduled later in this guide")
            if #(view.scheduledLater or {})==0 then M.Line("No earlier pickups are waiting on a later step.") end
            for _,entry in ipairs(view.scheduledLater or {}) do
                local g=entry.goal
                local p=not J.Blocked(g) and ns.Navigation.Destination(g)
                local label="Step "..entry.step.." · "..J.GoalText(g)
                local amount=J.Progress(g)
                if amount then label=label.."  "..amount end
                if entry.place then label=label.."\n"..entry.place end
                if p then M.Row(label,"Preview",function() ns.World.PreviewStop(p,label) end)
                else M.Line(label) end
            end
            if view.outsideCount and view.outsideCount>0 then M.Line(view.outsideCount.." accepted quests outside the current guide.","GameFontNormal") end
            M.Action("Review route steps",function() M.OpenJourneyPage("Review") end,200)
            return
        elseif section=="prepare" then
            M.Heading("Before you move on")
            if view.serviceReminder then M.Line(view.serviceReminder,"GameFontNormal") end
            if view.tripReminder then M.Line(view.tripReminder) end
            if view.tripChecklist then M.Line(view.tripChecklist) end
            if view.classRoute and view.classReminder then
                M.Row(view.classReminder,"Follow class quest",function() J.Select(view.classRoute.id) end)
            end
            local seen={}
            local function supplies(g,label)
                if not g or not g.quest or seen[g.quest] then return end
                local need=ns.RouteContinuity.Supplies(g)
                if need then
                    seen[g.quest]=true
                    M.Line(label.." · "..J.GoalText(g),"GameFontNormal")
                    M.Line(need)
                end
            end
            supplies(view.goal,"Now")
            for _,entry in ipairs(view.upcoming or {}) do
                if not entry.reason then supplies(entry.goal,"Step "..entry.step) end
            end
            if not next(seen) then M.Line("No item shortfalls listed for the visible pickups and returns.","GameFontHighlightSmall") end
            M.Action("Walking entrances",function() M.travelSection="zones";M.OpenJourneyPage("Travel") end,208)
            M.Action("Hidden approaches",function() M.travelSection="access";M.OpenJourneyPage("Travel") end,208)
            M.Action("Caves and exits",function() M.travelSection="doors";M.OpenJourneyPage("Travel") end,208)
            M.Action("Flight times",function() M.travelSection="air";M.OpenJourneyPage("Travel") end,208)
            return
        end
        if view.crossings then
            M.Heading("Walking directions")
            for i,stage in ipairs(view.crossings) do
                local p=stage
                local info=ns.API.Call("C_Map","GetMapInfo",p.map)
                local zone=info and ns.Safe(info.name) or "Map "..p.map
                local target=p.label or p.name or "Next crossing"
                M.Row(i..". "..target.."\n"..zone..string.format(" · %.1f, %.1f",p.x*100,p.y*100),
                    "Show crossing",function() ns.World.PreviewStop(p,target) end,{p.provenance or "",p.oneWay and "One-way drop. No return climb." or "Preview without changing your current task."})
            end
        end
        if view.approach or ns.char.preferWalking then
            M.Action(ns.char.preferWalking and "Allow flight and hearth options" or "Prefer walking",function()
                ns.char.preferWalking=not ns.char.preferWalking
                ns.Navigation.Refresh();ns.Emit("STATE_CHANGED","journey");M.Render()
            end,260)
        end
        if view.serviceReminder and not view.service then M.Line(view.serviceReminder,"GameFontNormal") end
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
        for i,entry in ipairs(view.upcoming or {}) do
            local p=entry.point
            local caption=i..". "..entry.title
            if entry.progress then caption=caption.."  "..entry.progress end
            local where=entry.place or ""
            if p then where=where..string.format("  %.1f, %.1f",p.x*100,p.y*100) end
            if entry.reason then where=where.." · "..entry.reason end
            if where~="" then caption=caption.."\n"..where end
            if p then
                M.Row(caption,"Preview",function() ns.World.PreviewStop(p,caption) end,{entry.detail or entry.title,"Open this zone without changing guide progress."})
            else M.Line(caption,"GameFontHighlightSmall") end
            shown=shown+1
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
    end,"guide:"..section..":"..tostring(goalKey))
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
    M.Row("Map icons and pathways","Adjust sizes",function() M.OpenSettings("Maps","Markers") end)
    toggle("mapPins","World map markers")
    toggle("flightMapPins","Green flight master icons","Show on both maps. Hover for recorded times.")
    toggle("mapPassagePins","Caves, tombs and exits","Gold entrances, purple crypts and green exits on both maps.")
    toggle("mapDungeonPins","Dungeon and raid entrances","Click to navigate or Shift-click to see the interior map.")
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
