local addonName, ns = ...
local U=ns.UI
local function count(tableValue) local n=0;for _ in pairs(tableValue or {}) do n=n+1 end;return n end
-- Capture the last view before opening the copy window changes visibility.
-- No names, addon messages, text contents or account records are stored.
function U.ReviewSummary()
    local result={}
    local frame=U.main
    if frame and frame.GetWidth and frame.GetHeight and frame.GetEffectiveScale then
        local clipped,visible=0,0
        for _,label in ipairs(U.labels) do
            if label.IsTruncated and label:IsVisible() then
                visible=visible+1
                if ns.Safe(label:IsTruncated())==true then clipped=clipped+1 end
            end
        end
        result[#result+1]=("Journal %s / %s - %d x %d, scale %.2f, visible labels %d, truncated %d"):format(
            tostring(ns.Main.tab),tostring(ns.Main.sub),frame:GetWidth(),frame:GetHeight(),frame:GetEffectiveScale(),visible,clipped)
    end
    local party=ns.PartyQuests and ns.PartyQuests.status
    if party then
        result[#result+1]=("Party hover %d - members %d, native lines %s, sharing %s"):format(
            party.id,party.units,tostring(party.native or "unavailable"),tostring(party.peer))
    end
    local job=ns.EquipmentView and ns.EquipmentView.job
    if job then
        result[#result+1]=("Gear %s / %s - checked %d, results %d, waiting %d, missing slots %d, unavailable %d, fallback %s"):format(
            tostring(job.scope),tostring(job.slot or "all"),job.checked or 0,#(job.rows or {}),count(job.pending),count(job.unknownSlots),
            count(job.unavailable),tostring(job.profile and job.profile.fallback==true))
    end
    local material=ns.Main.reagentRecord
    if material then
        result[#result+1]=("Materials - item %s, spell %s, filter %s, recipe status %s"):format(
            tostring(material.itemID),tostring(material.spell),material.scope or "all",material.knowledge or "all")
    end
    local market=ns.Market
    if market and ns.db and ns.State and GetRealmName then
        local current,partial,depth=0,0,0
        for _,rows in pairs(ns.db.market and ns.db.market[market.Scope()] or {}) do
            local snapshot=rows[#rows]
            if ns.Forever.BuildMatches(snapshot) then
                current=current+1
                if not snapshot.complete or snapshot.browse then partial=partial+1 end
                if snapshot.depth and #snapshot.depth>0 and not snapshot.missingDepth then depth=depth+1 end
            end
        end
        result[#result+1]=("Auctions - %d local keys, %d previews, %d with quantities, search %s"):format(
            current,partial,depth,ns.Auction.search and "active" or "idle")
        local snapshot=ns.db.marketSnapshots and ns.db.marketSnapshots[market.Scope()]
        local saved=snapshot and (snapshot.keys.." prices / "..market.Age(snapshot.time).." / build "..snapshot.build) or "none saved"
        local status=ns.Auction.snapshotJob and "refreshing" or ns.Auction.snapshotStatus
        result[#result+1]="AH tooltip scan - "..saved..(status and " / "..status or "")
    end
    return result
end
function ns.DiagnosticText()
    local version,build,_,interface=GetBuildInfo()
    local lines={ns.Brand.displayName.." "..ns.Brand.version}
    local rotation=ns.RotationGuide
    local specStatus=rotation.specReason or "waiting for a talent read"
    if rotation.spec then specStatus=rotation.spec.." ("..specStatus..")" end
    local allocation=ns.Talents.nativeDefinitions and table.concat(ns.Talents.totals,"/") or "unavailable"
    local report=ns.Talents.rankReport
    local pointStatus="unavailable"
    if report then
        pointStatus=("purchased %d, bonus %d, %s budget %d"):format(report.purchased,report.bonus,
            report.nativeBudget and "live" or "standard",report.budget)
        for _,currency in ipairs(report.currencies) do
            pointStatus=pointStatus..", spent "..tostring(currency.spent or "?")..", unspent "..tostring(currency.available or "?")
        end
    end
    for _,line in ipairs(U.ReviewSummary()) do lines[#lines+1]=line end
    for _,line in ipairs(ns.PerformanceReport()) do lines[#lines+1]=line end
    local metrics=Enum and Enum.AddOnProfilerMetric
    if metrics and ns.Safe(ns.API.Call("C_AddOnProfiler","IsEnabled"))==true then
        for _,entry in ipairs({{"RecentAverageTime","recent average"},{"PeakTime","session peak"}}) do
            local metric=metrics[entry[1]]
            local value=metric and ns.Safe(ns.API.Call("C_AddOnProfiler","GetAddOnMetric",addonName,metric))
            if type(value)=="number" then lines[#lines+1]=("Native ToonKit CPU %s: %.2f ms"):format(entry[2],value) end
        end
    end
    local details={"Client: "..tostring(ns.Safe(version)).." / "..tostring(ns.Safe(build)).." / interface "..tostring(ns.Safe(interface)),
        "Class / level: "..tostring(ns.State.class).." / "..tostring(ns.State.level),"Rules: Forever, cap "..ns.Rules.Cap(),
        "Talents: matched="..count(ns.Talents.nodes)..", unmatched="..#(ns.Talents.unmatched or {})..", mismatches="..tostring(ns.Talents.mismatches or 0),
        "Talent preview - "..tostring(ns.Talents.guideDiagnostic or "Open your class guide"),
        "Native spec: "..tostring(ns.State.spec).."; allocation="..allocation.."; read="..tostring(ns.Talents.readReason or "ready"),
        "Rotation spec: "..(ns.db.settings.rotationGuide and specStatus or "off"),
        "Talent points: "..pointStatus,
        "Bags: capacity="..tostring(ns.State.capacity)..", free="..tostring(ns.State.free)..", cells="..#ns.State.bags,
        "Bag draw: cells="..tostring(ns.Inventory.drawn or 0).."; failures="..tostring(ns.Inventory.cellErrors or 0).."; bag filter="..tostring(ns.Inventory.bagFilter),
        "Native bag template: "..tostring(ns.Inventory.supported==true).."; replacement enabled="..tostring(ns.Inventory.Enabled()==true),
        "Optional inventory providers: Masque="..tostring(ns.BagIntegrations.masque~=nil).."; Pawn API="..tostring(type(PawnShouldItemLinkHaveUpgradeArrow)=="function").."; appearance API="..tostring(type(CanIMogIt)=="table" and type(CanIMogIt.GetTooltipText)=="function"),
        "Item action: "..tostring(ns.InventoryActions.review and ns.InventoryActions.review.action).." / "..tostring(ns.InventoryActions.review and ns.InventoryActions.review.status).."; confirmed stacks="..tostring(ns.InventoryActions.review and ns.InventoryActions.review.completed or 0),
        "Quests: "..#ns.State.quests.."; refresh revision="..tostring(ns.State.revision),
        "Quest tracker enabled: "..tostring(ns.db.settings.questTrackerEnabled),
        "UI revision: "..tostring(U.revision).."; native tracker masked="..tostring(ns.QuestWorkspace.nativeTrackerMasked==true),
        "Seamless map: API="..tostring(ns.MapWorkspace.Provider() and ns.MapWorkspace.Provider().version).."; seamless="..tostring(ns.MapWorkspace.Stitched()).."; ToonKit layers="..tostring(ns.db.settings.openMapIntegration).."; reload pending="..tostring(ns.MapWorkspace.reloadPending==true),
        "Saved quest snapshot: "..tostring(ns.char.questSnapshot and ns.char.questSnapshot.recorded).."; native progress always takes precedence",
        "Wetlands phase: "..tostring(ns.char.wetlandsProgress and ns.char.wetlandsProgress.phase).."; character refreshes="..tostring(ns.State.refreshCount or 0),
        "Item requests in flight: "..tostring(ns.API.loading or 0),
        "Route: "..tostring(ns.char.route).."; mode="..tostring(ns.char.routeMode),
        "Zone visit: "..tostring(ns.char.zoneVisit and ns.char.zoneVisit.map).."; source route="..tostring(ns.char.zoneVisit and ns.char.zoneVisit.route),
        "Trip commitment: "..tostring(ns.char.itinerary and ns.char.itinerary.family).."; destination map="..tostring(ns.char.itinerary and ns.char.itinerary.map),
        "Navigation ticker: "..tostring(ns.Navigation.ticker~=nil).."; minimap book pins="..#ns.DiscoveryPins.points,
        "Profession - "..ns.Gathering.Diagnostic(),
        "Flight recorder - "..ns.Travel.FlightDiagnostic(),
        "Dungeon renderer - "..tostring(ns.DungeonView and ns.DungeonView.RendererStatus and ns.DungeonView.RendererStatus() or "Map unopened"),
        "Dungeon crossing - "..tostring(ns.DungeonModel.Capture and ns.DungeonModel.Capture() or "Idle"),
        "Dungeon catalog: "..#ns.Journal.Entries().."; native scan ready="..tostring(ns.Journal.catalogReady==true).."; browser matches="..tostring(ns.Main.catalogMatches or "not opened"),
        "Journal selection: "..tostring(ns.Main.dungeon).."; boss="..tostring(ns.Main.encounterSelection).."; all-boss loot="..tostring(ns.Main.allBossLoot==true),
        "Bag assignment mode: "..tostring(ns.Inventory.assignMode==true).."; native destination API="..tostring(C_Container and type(C_Container.SetBagSlotFlag)=="function" or false),
        "Encounter history: "..count(ns.char.encounters).."; custom bag groups="..#ns.db.settings.bagGroups.."; rules="..#ns.db.settings.bagRules}
    for _,line in ipairs(details) do lines[#lines+1]=line end
    ns.Forever.Report(lines)
    local function errors(title,records)
        lines[#lines+1]=title..": "..count(records)
        local keys={};for key in pairs(records) do keys[#keys+1]=key end;table.sort(keys)
        for index=1,math.min(40,#keys) do local key=keys[index];lines[#lines+1]=key..": "..tostring(records[key]):sub(1,240) end
    end
    errors("Module errors",ns.errors);errors("API errors",ns.API.errors)
    return table.concat(lines,"\n"):sub(1,24000)
end
local function showReport(read)
    local f=U.diagnostics
    if not f then
        f=U.Window(760,540,ns.Brand.shortName.." - Diagnostics","diagnostics");U.diagnostics=f
        U.Label(f,"Click the text, press Ctrl+A then Ctrl+C to copy. No report is sent automatically.",24,-48,705,"GameFontHighlightSmall")
        f.scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate");f.scroll:SetPoint("TOPLEFT",24,-80);f.scroll:SetSize(695,390)
        f.edit=U.Edit(f.scroll,665,"");U.Multiline(f.edit,f.scroll,390);f.edit:SetMaxLetters(24000);f.edit:SetHeight(390);f.scroll:SetScrollChild(f.edit)
        local refresh=U.Button(f,"Refresh report",180,function() f.edit:SetText(f.read());f.scroll:SetVerticalScroll(0) end);refresh:SetPoint("BOTTOMLEFT",24,24)
    end
    f.read=read
    f.edit:SetMaxLetters(0)
    f.edit:SetText(read());f.scroll:SetVerticalScroll(0);f:Show()
end
function ns.ShowRaidReport(d,boss)
    showReport(function() return ns.Journal.RaidReport(d,boss) end)
end
function ns.ShowFlightLog()
    showReport(function()
        local rows={"build,faction,orderedNodes,landingTime,seconds,positionSource"}
        for _,r in ipairs(ns.db.flightLog or {}) do
            local build,side,path,unknown=ns.Forever.RideIdentity(r.key)
            if build and type(r.seconds)=="number" and r.seconds>=5 and r.seconds<=3600
                and (r.evidence=="world" or r.evidence=="map") then
                if unknown then path=path:gsub(">",">?>") end
                rows[#rows+1]=table.concat({build,side,path,r.landed or "",("%.1f"):format(r.seconds),r.evidence},",")
            end
        end
        return table.concat(rows,"\n")
    end)
end
function ns.ShowFlightReport()
    showReport(function()
        local rows={}
        for key,entry in pairs(ns.db.timedFlights or {}) do if ns.Forever.Ride(key,entry) then
            local build,faction,path,unknown=ns.Forever.RideIdentity(key)
            if unknown then path=path:gsub(">",">?>") end
            if build and (faction=="Alliance" or faction=="Horde") and entry.low and entry.high then
                rows[#rows+1]=string.format("%s,%s,%s,%d,%.1f,%.1f,%.1f",build,faction,path,
                    entry.count,entry.seconds,entry.low,entry.high)
            end
        end end
        table.sort(rows)
        table.insert(rows,1,"build,faction,orderedNodes,trips,meanSeconds,minSeconds,maxSeconds")
        return table.concat(rows,"\n")
    end)
end
function ns.ShowObservations()
    showReport(function()
        local lines={}
        for key,row in pairs(type(ns.char.floorWalks)=="table" and ns.char.floorWalks or {}) do
            if type(key)=="string" and ns.DungeonCrossings.Points(row) then
                local points={}
                for i=1,#row.points,3 do
                    points[#points+1]=("%.5f,%.5f,%.2f"):format(row.points[i],row.points[i+1],row.points[i+2])
                end
                lines[#lines+1]=table.concat({"walk",row.build,row.instance,key,table.concat(points,"/"),
                    "floor",tonumber(row.floor) or "legacy","direction",row.direction=="return" and "return" or
                    row.direction=="forward" and "forward" or "legacy","leg",tonumber(row.leg) or "-"}," ")
            end
        end
        for key,row in pairs(ns.char.doorVisits or {}) do
            lines[#lines+1]=table.concat({"opening",row.map or "?",key,"in",row.entryBuild or (row.entered and "legacy" or "-"),
                "out",row.exitBuild or (row.exited and "legacy" or "-")}," ")
        end
        for map,list in pairs(ns.char.savedOpenings or {}) do
            for _,p in ipairs(list) do
                lines[#lines+1]=table.concat({"marked",map,("%.5f,%.5f"):format(p.x,p.y),p.z or "?",
                    "in",p.entryBuild or (p.entered and "legacy" or "-"),
                    "out",p.exitBuild or (p.exited and "legacy" or "-")}," ")
            end
        end
        for map,list in pairs(ns.char.zoneCrossings or {}) do
            for _,p in ipairs(list) do
                if p.arrival then
                    lines[#lines+1]=table.concat({"crossing",p.build or "legacy",map,("%.5f,%.5f"):format(p.x,p.y),
                        p.to,("%.5f,%.5f"):format(p.arrival.x,p.arrival.y)}," ")
                end
            end
        end
        for map,list in pairs(ns.char.interiorArrivals or {}) do
            for _,p in ipairs(list) do
                lines[#lines+1]=table.concat({"interior",p.build or "legacy",map,
                    ("%.5f,%.5f"):format(p.x,p.y),p.z or "?","adjacent",p.from}," ")
            end
        end
        for event,history in pairs(ns.char.encounters or {}) do
            for _,drop in pairs(history.loot or {}) do
                if drop.foreverRaid then
                    lines[#lines+1]=table.concat({"group",drop.observedBuild or "?",drop.foreverRaid,event,drop.id,drop.count}," ")
                end
            end
        end
        table.sort(lines)
        table.insert(lines,1,"Personal crossings and raid observations. Use /tk flightreport for measured flights.")
        return table.concat(lines,"\n")
    end)
end
function ns.ShowDiagnostics()
    showReport(ns.DiagnosticText)
end
function ns.ShowPerformance()
    local lines=ns.PerformanceReport()
    local ok,err=pcall(showReport,function() return table.concat(lines,"\n") end)
    if not ok then
        ns.errors.performanceReport=tostring(err)
        for _,line in ipairs(lines) do ns.Message(line) end
    end
end
