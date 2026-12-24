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

    if category=="Leveling" and not J.Speedrunning() then
        local source=U.Options(M.body,{{value="polestar",label="Polestar"},{value="toonkit",label="ToonKit circuits"}},
            J.GuideSource(),math.min(325,M.width-16),function(value)
                J.SetGuideSource(value);M.guideSelection=nil;M.Render()
            end,2)
        source:SetPoint("TOPLEFT",8,M.y)
        local note=U.Label(M.body,"Choose a source for browsing and new recommendations. Follow a guide to switch routes.",
            345,M.y-3,M.width-358,"GameFontHighlightSmall")
        M.y=M.y-math.max(source:GetHeight(),note:GetStringHeight()+6)-8
    end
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
                    stops[#stops+1]=nodeName(last)
                end
                local source=T.RouteSource(mode,sequence)
                covered[first..">"..last]=true
                if not recorded[sequence] then
                    add(first,last,T.RouteClock(mode,sequence),T.RouteConfidence(mode,sequence).." - "..source,table.concat(stops," -> "))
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
                M.Line("Only matching measurements start a countdown. Fly an untimed route to record it.","GameFontHighlightSmall")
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
    local hint=p.tunnelHint or p.source or p.provenance
    if p.approach then hint=(hint or p.name).." - Waypoint to the approach." end
    M.Line(hint,"GameFontHighlightSmall")
    M.Action("Preview on map",function() ns.World.PreviewStop(p,p.label) end,180)
    M.Action("Navigate here",function()
        T.FollowPassage(p,true)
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

-- Use pooled, measured journal links for selection and preview. Progress is
-- changed only by the explicit action controls in the current objective pane.
local function journalLink(parent,label,width,fn,icon,selected,role)
    local b=U.New("Button",parent,nil,role or "journeyLink")
    b.bg=b.bg or b:CreateTexture(nil,"BACKGROUND")
    b.bg:SetAllPoints()
    if selected then b.bg:SetColorTexture(.38,.24,.08,.97)
    else b.bg:SetColorTexture(.105,.079,.052,.98) end
    b.line=b.line or b:CreateTexture(nil,"BORDER")
    b.line:SetPoint("BOTTOMLEFT");b.line:SetPoint("BOTTOMRIGHT")
    b.line:SetHeight(1);b.line:SetColorTexture(.72,.54,.25,selected and .9 or .28)
    b.hover=b.hover or b:CreateTexture(nil,"HIGHLIGHT")
    b.hover:SetAllPoints();b.hover:SetColorTexture(.97,.74,.32,.16)
    b.texture=b.texture or b:CreateTexture(nil,"ARTWORK")
    b.texture:SetSize(18,18);b.texture:SetPoint("TOPLEFT",6,-5)
    b.texture:SetTexture(icon);b.texture:SetShown(icon~=nil)
    local x=icon and 29 or 5
    local text=U.Label(b,label,x,-6,width-x-5,selected and "GameFontNormal" or "GameFontHighlightSmall")
    if not icon then text:SetJustifyH("CENTER") end
    b:SetSize(width,math.max(28,text:GetStringHeight()+13));b:SetScript("OnClick",fn)
    return b
end
local function guideRow(title,fn,icon,note,quest,current,role)
    local link=journalLink(M.body,title,M.width-16,fn,icon,current,role)
    link:SetPoint("TOPLEFT",8,M.y)
    U.Tooltip(link,title,note,nil,quest)
    M.y=M.y-link:GetHeight()-3
    return link
end
local function zoneName(id)
    local info=id and ns.API.Call("C_Map","GetMapInfo",id)
    return type(info)=="table" and ns.Safe(info.name) or nil
end
local function coordinates(point)
    return point and point.x and point.y and string.format("  %.1f, %.1f",point.x*100,point.y*100) or ""
end
local function timeline(view)
    local J=ns.Journey
    local route=view.route
    local first,last=route.planMinimum or route.min,route.planMaximum or route.max
    M.Line(route.planSlug and route.name:match("^[^:]+") or route.name or "Journey","GameFontNormalLarge")
    local goal=view.goal
    local region=goal and (zoneName(goal.map) or J.GoalPlace(goal,view.step))
    local levels=first and last and not route.live and ("Levels "..first.."-"..last) or ""
    if region or levels~="" then M.Line((region and region.."   " or "")..levels,"GameFontNormal") end
    local selection=ns.char.routeMode=="manual" and (ns.char.itinerary and ns.char.itinerary.route==route.id and "Dungeon detour" or "Selected guide") or "Automatic guide"
    M.Line(selection..(route.source and route.category=="Leveling" and " - "..route.source or ""),"GameFontHighlightSmall")
    if view.step then
        M.Line(view.progress,"GameFontHighlightSmall")
        local current,total=view.displayIndex or view.index,view.displayTotal or view.total
        if current and total and total>0 then
            local track=U.New("Frame",M.body,nil,"journeyProgress")
            track:SetPoint("TOPLEFT",8,M.y);track:SetSize(M.width-16,5)
            track.bg=track.bg or track:CreateTexture(nil,"BACKGROUND")
            track.bg:SetAllPoints();track.bg:SetColorTexture(.26,.2,.14,1)
            track.fill=track.fill or track:CreateTexture(nil,"ARTWORK")
            track.fill:SetPoint("LEFT");track.fill:SetColorTexture(.94,.66,.2,1)
            track.fill:SetSize(math.max(1,(M.width-16)*math.min(1,current/total)),5)
            M.y=M.y-13
        end
    end
    for _,entry in ipairs(view.previous or {}) do
        local state=entry.skipped and "Skipped" or "Done"
        guideRow(entry.step..". "..state.." - "..entry.title,function() M.OpenJourneyPage("Review") end,
            M.JourneyIcon(entry.goal,true,entry.skipped and "skipped"),{entry.detail or "Review this guide."},entry.goal.quest)
    end
    if goal then
        guideRow((view.index or 1)..". "..view.title,function() J.Destination(J.View()) end,
            M.JourneyIcon(goal),J.NoteLines(view.title,{view.actionNote or view.travelInstructions or view.hint}),goal.quest,true,"journeyActiveStep")
    end
    for _,entry in ipairs(view.upcoming or {}) do
        local p,g=entry.point,entry.goal
        local chain=goal and goal.quest and goal.quest==g.quest
        local line=(chain and "Continue - " or "")..entry.title
        local sub=entry.reason or entry.progress or entry.place
        local title=entry.step..". "..line..(sub and "\n"..sub or "")
        guideRow(title,function()
            if p then ns.World.PreviewStop(p,title) else M.OpenJourneyPage("Review") end
        end,M.JourneyIcon(g),{entry.detail or entry.title,(entry.place or "")..coordinates(p),
            p and "Preview the destination without changing steps." or "Review the guide."},g.quest)
    end
    if #(view.upcoming or {})==0 and view.nextTitle and view.nextTitle~="" then M.Line(view.nextTitle,"GameFontNormal") end
    if view.manualNext and not view.paused then
        guideRow("Continue to next guide",J.NextRoute,"Interface\\Icons\\INV_Misc_Map_01")
    end
    if view.resumeRoute then
        guideRow("Return to "..view.resumeRoute.name,function() J.Return(true);M.Render() end,
            "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up",{"Follow this saved guide manually. Resume automatic leveling whenever you are ready."},nil,false,"journeyReturn")
    end
    if #(view.nearby or {})>0 then
        M.Heading("Nearby in your log")
        for i,quest in ipairs(view.nearby) do
            if i>4 then break end
            local label=(quest.ready and "Turn in - " or "")..quest.title
            guideRow(label,function() ns.World.PreviewStop(quest.point,label) end,
                M.JourneyIcon({t=quest.ready and "turnin" or "complete",quest=quest.id},quest.ready),
                {"Preview this quest without changing the guide."},quest.id,false,"journeyNearby")
        end
    end
    if route.live then M.Line("Free Questing follows your accepted quests.","GameFontHighlightSmall") end
    guideRow(ns.char.routeMode=="manual" and "Resume automatic leveling" or "Find next guide",
        function() J.Automatic() end,"Interface\\Icons\\INV_Misc_Map_01")
end
local function journeyMap(view,height)
    local here,px,py=ns.API.Position()
    local goal=view.pickup or view.goal
    local point=view.pickup or view.point or view.destination
    if not point and goal and not view.blocked then point=ns.Navigation.FinalLocation(goal) end
    local target=view.destination or point
    local focus=point and point.map or here
    local location=zoneName(here)
    if location then M.Line("You are in "..location,"GameFontNormal") end
    if not point and view.nearby and view.nearby[1] then
        local quest=view.nearby[1]
        goal={quest=quest.id,t=quest.ready and "turnin" or "complete"}
        point=quest.point;focus=point.map
        M.Line("Nearby - "..quest.title,"GameFontNormal")
    end
    local label=view.transport and view.transport.title or point and point.label or goal and ns.Journey.GoalText(goal) or view.title
    if focus and U.MapArtwork(focus) then
        local width=M.width-16
        local h=math.min(math.floor(width*.68),math.max(132,math.floor(height*.4)))
        -- Ask the native map for its actual crop. A marker is always expressed
        -- in that map's coordinates. No line implies a walkable shortcut.
        local map=U.LocationMap(M.body,focus,width,h)
        map:ClearAllPoints();map:SetPoint("TOPLEFT",8,M.y)
        local area=map.mapArea
        if area then
            local function pin(x,y,icon,name,id,run,z)
                if type(x)~="number" or type(y)~="number" or x<0 or x>1 or y<0 or y>1 then return end
                local marker=U.New("Button",map,nil,"journeyPosition")
                marker:SetSize(19,19);marker:SetFrameLevel(map:GetFrameLevel()+z)
                marker:SetPoint("CENTER",map,"TOPLEFT",area.x+x*area.width,-area.y-y*area.height)
                marker.icon=marker.icon or marker:CreateTexture(nil,"ARTWORK")
                marker.icon:SetAllPoints();marker.icon:SetTexture(icon)
                U.Tooltip(marker,name,nil,nil,id);marker:SetScript("OnClick",run)
            end
            if here==focus then pin(px,py,"Interface\\Minimap\\MinimapArrow","You",nil,nil,5) end
            if point then
                pin(point.x,point.y,view.transport and "Interface\\Icons\\INV_Misc_Map_01" or M.JourneyIcon(goal),
                    label,goal and goal.quest,function() ns.World.PreviewStop(point,label) end,6)
            end
            M.y=M.y-h-7
        else map:Hide() end
    end
    if point and point.map and point.x and point.y then
        guideRow((zoneName(focus) or "Preview map")..coordinates(point),function() ns.World.PreviewStop(point,label) end,
            "Interface\\Icons\\INV_Misc_Map_01",{label,"Preview on the world map."},goal and goal.quest)
    end
    if target and target.map~=focus then M.Line("Destination - "..(zoneName(target.map) or view.title)..coordinates(target),"GameFontNormal") end
    if view.transport and ns.db.settings.guideNotes==false then M.Line(view.transport.text,"GameFontHighlightSmall")
    elseif view.connectionMissing then M.Line("No verified connection. Review nearby quests or choose a different guide.","GameFontHighlightSmall") end
end
local function contactPortrait(goal)
    if not goal or type(goal.npc)~="number" or not UnitGUID or not SetPortraitTexture then return end
    for _,unit in ipairs({"npc","target"}) do
        local guid=ns.Safe(UnitGUID(unit))
        local id=type(guid)=="string" and guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
        if id and tonumber(id)==goal.npc then return unit end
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
        local choices={
            {value="questing",label="Questing",tooltip={"Follow the questing campaign. Individually included dungeon quests can still appear."}},
            {value="dungeons",label="Questing + dungeons",tooltip={"Keep your questing progress and include eligible dungeon quests by default."}},
            {value="speedrun",label="Speedrun",tooltip={"Follow outdoor leveling without automatic dungeon detours."}},
            {value="free",label="Free Questing",tooltip={"Choose work from your quest log without following a campaign route."}},
        }
        local function choose(value)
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
        end
        local labels={}
        for _,choice in ipairs(choices) do labels[choice.value]=choice.label end
        local function selectMode(button)
            local menu={}
            for _,choice in ipairs(choices) do
                local key=choice.value
                menu[#menu+1]={choice.label,function() choose(key) end}
            end
            ns.QuestWorkspace.Menu(button,menu,218)
        end
        local width=math.floor((M.width-60)/5)
        local links={
            {labels[current],selectMode,"Interface\\Icons\\INV_Misc_Book_09"},
            {"Browse guides",function() M.OpenJourneyPage("Campaign") end,"Interface\\Icons\\INV_Misc_Book_02"},
            {"Route steps",function() M.OpenJourneyPage("Review") end,"Interface\\Icons\\INV_Scroll_03"},
            {"Flight times",function() M.travelSection="air";M.OpenJourneyPage("Travel") end,"Interface\\Icons\\Ability_Mount_Wyvern_01"},
            {"Floating guide",function() ns.SetSetting("guide",true);U.main:Hide() end,"Interface\\Icons\\INV_Misc_Map_01"},
        }
        local tallest=28
        for i,item in ipairs(links) do
            local b=journalLink(M.body,item[1],width,item[2],item[3],i==1,"journeyNav")
            b:SetPoint("TOPLEFT",8+(i-1)*(width+4),M.y)
            if i==1 then
                local lines={"Choose a guide mode."}
                for _,option in ipairs(choices) do if option.value==current then lines[#lines+1]=option.tooltip[1] end end
                U.Tooltip(b,item[1],lines)
            end
            tallest=math.max(tallest,b:GetHeight())
        end
        local settings=M.JourneyTools(M.body,28,true,"Interface\\Icons\\Trade_Engineering")
        settings:SetPoint("TOPRIGHT",-8,M.y);M.y=M.y-tallest-7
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
    local width=M.width
    -- Collapse the outline into a second tab only at unusually narrow widths.
    -- A single-step guide still shows nearby log quests and the return link.
    local wide=width>=916
    local leftWidth=wide and math.floor((width-32)*.26) or 0
    local guideWidth=math.floor((width-32)*(wide and .32 or .43))
    local taskWidth=width-24-guideWidth-(wide and leftWidth+8 or 0)
    local key=tostring(view.route.id)..":"..tostring(goalKey)
    if wide then
        local outline=C.Pane(M.body,leftWidth,height,8,top,"journeyOutline")
        C.Read(outline,function() timeline(view) end,"steps:"..key)
    end
    local task=C.Pane(M.body,taskWidth,height,wide and leftWidth+16 or 8,top,"journeyCurrent",true)
    local guide=C.Pane(M.body,guideWidth,height,width-guideWidth-8,top,"journeyGuide")
    -- Current task and expanded instructions are side by side. Keep a line
    -- in the task when it is already visible, even after opening Details.
    local fresh=J.NoteFilter(view.title)
    local bearing=view.bearingZone and not view.paused and not view.recovery
    if bearing then fresh(view.bearingZone) end
    local detail=J.ObjectiveDetail(view.goal)
    local function instruction(text,font)
        local line=fresh(text)
        if line then M.Line(line,font or "GameFontHighlightSmall") end
    end
    C.Read(task,function()
        if not wide then M.Line(view.route.name or "Journey","GameFontNormal") end
        local status=view.blocked and "Prerequisite" or view.paused and "Paused" or view.status
        if not status or status=="" then status=view.step and "Current objective" or view.progress end
        instruction(status,"GameFontNormal")
        local row=U.New("Button",M.body,nil,"journeyCurrentAction");row:SetPoint("TOPLEFT",8,M.y);row:SetWidth(M.width-16)
        row.icon=row.icon or row:CreateTexture(nil,"ARTWORK");row.icon:SetPoint("TOPLEFT",0,-2);row.icon:SetSize(20,20)
        M.JourneyRowDetail(row,view.goal,false,nil,M.width-16,0,-2);row.source:Hide()
        local inset=detail.item and 54 or 28
        local title=U.Label(row,view.title,inset,-2,M.width-inset-26,"GameFontNormalLarge")
        if not task.lightText then title:SetTextColor(.26,.12,.035);title:SetShadowColor(0,0,0,0) end
        local headerHeight=math.max(34,title:GetStringHeight()+10)
        local portrait=contactPortrait(view.goal)
        if portrait then
            local face=U.New("Frame",row,nil,"journeyPortrait")
            face:SetSize(42,42);face:SetPoint("TOPLEFT",0,-headerHeight)
            face.art=face.art or face:CreateTexture(nil,"ARTWORK");face.art:SetAllPoints()
            SetPortraitTexture(face.art,portrait)
            local name=U.Label(face,view.goal.npcName or ns.Safe(UnitName(portrait)) or "",50,-8,M.width-76,"GameFontNormal")
            if not task.lightText then name:SetTextColor(.26,.12,.035);name:SetShadowColor(0,0,0,0) end
            headerHeight=headerHeight+math.max(48,name:GetStringHeight()+12)
        end
        local membersHeight=M.RenderTaskMembers(row,view.bundle,M.width-28,headerHeight,false,nil,not task.lightText)
        row:SetHeight(headerHeight+membersHeight);M.y=M.y-row:GetHeight()-6
        row:SetScript("OnClick",function() J.Destination(J.View()) end)
        U.Tooltip(row,view.title,J.NoteLines(view.title,{detail.fullSource or detail.source or "",view.actionNote or view.travelInstructions or view.hint}),nil,view.goal and view.goal.quest)
        if not view.approach then instruction(detail.source) end
        if view.amount then M.Line(M.JourneyObjectiveAmount(view.title,view.amount),"GameFontNormal") end
        instruction(view.quest)
        local point=view.pickup or view.point
        local mapInfo=point and point.map and ns.API.Call("C_Map","GetMapInfo",point.map)
        local destination=type(mapInfo)=="table" and ns.Safe(mapInfo.name)
        if bearing then
            if not (view.route.live or ns.db.settings.guideNotes~=false or M.journeyNotes) then instruction(view.approachCaption) end
        elseif view.approachCaption then
            instruction(view.approachCaption)
        elseif type(destination)=="string" then instruction(destination) end
        if view.pickup then instruction("First: "..J.GoalText(view.pickup),"GameFontNormal")
        elseif view.contact then instruction(view.contact,"GameFontNormal") end
        local note
        if view.blocked then note=view.hint
        elseif view.route.live or ns.db.settings.guideNotes~=false then
            note=view.travelInstructions or view.actionNote or view.hint
        end
        instruction(note)
        if view.approach and ns.db.settings.guideNotes~=false then
            local arrival=fresh(view.actionNote)
            if arrival then M.Line("At the destination - "..arrival,"GameFontHighlightSmall") end
        end
        if not view.approach then
            instruction(view.supplySummary,"GameFontNormal")
            instruction(view.followup,"GameFontHighlight")
        end
        instruction(view.tripChecklist)
        M.DungeonPreparationLink(view.route,view.goal)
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
    end,"task:"..key)
    local actions={{label=view.pickup and "Prerequisite" or "Map",run=function() J.Destination(J.View()) end,
            enabled=view.point~=nil or view.pickup~=nil or view.goal and view.goal.quest~=nil},
        {label="Undo",run=J.Undo},{label=view.paused and "Resume" or "Pause",run=J.Pause},
        {label="Skip task",run=function() J.Skip(J.View()) end,enabled=view.goal~=nil and not view.paused}}
    if view.manual and not view.paused and not view.blocked then
        actions[#actions+1]={label=view.travel and "Arrived" or "Done",run=function() J.Confirm(J.View()) end}
    end
    local size=(task:GetWidth()-24-(#actions-1)*3)/#actions
    local footer=28
    for index,action in ipairs(actions) do
        local b=journalLink(task,action.label,size,action.run,nil,index==1,"journeyAction")
        b:SetPoint("BOTTOMLEFT",12+(index-1)*(size+3),12)
        b:SetEnabled(action.enabled~=false)
        if action.enabled==false then b:SetAlpha(.55) end
        if index==1 then U.Tooltip(b,view.title,{view.hint},nil,view.goal and view.goal.quest) end
        footer=math.max(footer,b:GetHeight())
    end
    task.scroll.pageInset=nil;task.scroll:ClearAllPoints()
    task.scroll:SetPoint("TOPLEFT",14,-14);task.scroll:SetPoint("BOTTOMRIGHT",-16,footer+20);C.UpdateScroll(task)
    local section=M.journeySection or "next"
    if section=="steps" and wide then section="next" end
    local sections={{"next","Map"},{"access","Way in"},{"prepare","Prepare"},{"later","In log"}}
    if not wide then table.insert(sections,1,{"steps","Steps"}) end
    local tabWidth=(guide:GetWidth()-24-3*(#sections-1))/#sections
    local tabHeight=28
    for i,item in ipairs(sections) do
        local value=item[1]
        local button=journalLink(guide,item[2],tabWidth,function() M.journeySection=value;M.Render() end,nil,value==section,"journeyTab")
        button:SetPoint("TOPLEFT",12+(i-1)*(tabWidth+3),-12)
        tabHeight=math.max(tabHeight,button:GetHeight())
        if value=="later" then U.Tooltip(button,"Scheduled later",{#(view.scheduledLater or {}).." in your quest log."}) end
    end
    guide.scroll:SetPoint("TOPLEFT",12,-20-tabHeight)
    C.Read(guide,function()
        if section=="steps" then return timeline(view) end
        if section=="access" then
            local goal=view.pickup or (not view.blocked and view.goal)
            local dest=goal and ns.Navigation.Destination(goal)
            local approach=goal and ns.Travel.QuestApproach(goal)
            if approach then
                guideRow("Guide approach - "..approach.label,function() ns.World.PreviewStop(approach,approach.label) end,
                    "Interface\\Icons\\INV_Misc_Map_01",{approach.source},goal.quest)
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
                            guideRow("On your walking route - "..bend.landmark,function() ns.World.PreviewStop(bend,bend.landmark) end,
                                "Interface\\Icons\\INV_Misc_Map_01",nil,goal.quest)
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
                        guideRow(p.label..string.format(" - %.0f yd",entry.yards)..coordinates(p),function() ns.World.PreviewStop(p,p.label) end,
                            "Interface\\Icons\\INV_Misc_Map_01",{p.source})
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
                guideRow(label,function()
                    if p then ns.World.PreviewStop(p,label) else M.OpenJourneyPage("Review") end
                end,M.JourneyIcon(g),{entry.place or label},g.quest)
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
                guideRow("Follow class quest - "..view.classReminder,function() J.Select(view.classRoute.id) end,
                    M.JourneyIcon(view.classPickup),{view.classRoute.name},view.classPickup and view.classPickup.quest)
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
        journeyMap(view,height)
        if view.crossings then
            M.Heading("Walking directions")
            for i,stage in ipairs(view.crossings) do
                local p=stage
                local info=ns.API.Call("C_Map","GetMapInfo",p.map)
                local zone=info and ns.Safe(info.name) or "Map "..p.map
                local target=p.label or p.name or "Next crossing"
                guideRow(i..". "..target.."\n"..zone..coordinates(p),function() ns.World.PreviewStop(p,target) end,
                    "Interface\\Icons\\INV_Misc_Map_01",{p.provenance or "",p.oneWay and "One-way drop. No return climb." or "Preview this crossing."})
            end
        end
        if view.approach or ns.char.preferWalking then
            guideRow(ns.char.preferWalking and "Allow travel options" or "Prefer walking",function()
                ns.char.preferWalking=not ns.char.preferWalking
                ns.Navigation.Refresh();ns.Emit("STATE_CHANGED","journey");M.Render()
            end)
        end
        if view.serviceReminder and not view.service then instruction(view.serviceReminder,"GameFontNormal") end

        if view.stopPreview and #view.stopPreview>0 then
            M.Line("At this stop","GameFontNormal")
            for _,text in ipairs(view.stopPreview) do M.Line(text,"GameFontHighlightSmall") end
        end
        if view.route.planSlug and ns.Journal and ns.Journal.Get then
            local dungeon=ns.Journal.Get(view.route.planSlug)
            local entrance=dungeon and dungeon.entrance
            if entrance and entrance.map and entrance.x and entrance.y then
                guideRow(dungeon.name.." entrance"..coordinates(entrance),function()
                    ns.World.PreviewStop(entrance,dungeon.name)
                end,"Interface\\Icons\\INV_Misc_Map_01")
            end
        end
        if view.transport and ns.db.settings.guideNotes==false then fresh(view.transport.text) end
        local hint=bearing and view.connectionHint and view.connectionAdvice or view.hint
        local instructions=fresh(view.travelInstructions,view.actionNote,view.step and view.step.detail,view.travelItinerary,hint,detail.source)
        if instructions then
            M.Action(M.journeyNotes and "Hide instructions" or view.approach and "Travel directions" or "Full instructions",function() M.journeyNotes=not M.journeyNotes;M.Render() end,200)
            if M.journeyNotes then M.y=M.y-8;M.Line(instructions) end
        end
    end,"guide:"..section..":"..key)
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
        M.Line("Choose a task below. Back returns to the page you left. Use the mouse wheel to scroll.")
        M.Row("Check your current objective and travel directions.","Open Journey",function() M.OpenJourneyPage("Now") end)
        M.Row("Review the quests you have already accepted.","My quests",function() ns.QuestWorkspace.OpenLog() end)
        M.Row("Search your inventory and check your free space.","Open bags",function() ns.Inventory.Toggle() end)
        M.Row("Compare upgrades across slots or choose one slot to inspect.","Find equipment",function() M.OpenQuickGear() end)
        M.Row("Look up materials, recipe uses and suppliers. You can browse before learning a profession.","Crafting Materials",function() M.OpenReagentUses() end)
        M.Line("Hover over a tradeable item for its auction price. Hold Shift for details. Visit an auctioneer to refresh prices.")
        M.Heading("Explore your journal")
        for _,entry in ipairs(M.journalTabs) do
            local name=entry[1]
            if name~="Journey" and name~="Equipment" then
                M.Row(entry[3],name,function()
                    if name=="Talents" then M.OpenPage(name,function() M.talentPage="Library" end)
                    else M.OpenPage(name) end
                end)
            end
        end
        M.Heading("Reading your guide")
        M.Line("Quest progress updates as you play. For travel or other manual tasks, press Done only after you have finished. Skip leaves a task unfinished; Undo reverses your last supported guide change.")
        M.Line("Show destination marks a known location on your map. The arrow points toward it. Follow the terrain and roads yourself.")
        M.Line("PvE means fighting computer-controlled enemies. PvP means fighting other players. Best in slot (BiS) describes a goal for an equipment slot. Pre-BiS covers gear to seek before raiding.")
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
    toggle("questTrackerEnabled","Quest tracker","Show quest objectives, tracked recipes and a one-minute timer while in a sleeping bag.")
    toggle("questSparkles","Quest item sparkles","Use WoW's sparkle effect on eligible objects and quest givers. You may need to turn off Outline Mode in Graphics.")
    M.CombatOptions(toggle)
    toggle("partyQuestSync","Share quest progress","Exchange objective counts on hover with other opted-in ToonKit party members.")
    toggle("xpDisplay","XP and status bar","Show the XP and utility bar.")
    toggle("inventory","ToonKit bags","Organize your carried items in one bag window.")
    toggle("auctionHover","Auction prices on hover","See available asking prices on item tooltips. Hold Shift for details or turn this off to use Shift only.")
    toggle("auctionAutoScan","Refresh prices at the auctioneer","Request market prices when you open the auction house. You can also type /tk ah scan there.")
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
