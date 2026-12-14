local addonName, ns = ...
local U=ns.UI
local function count(tableValue) local n=0;for _ in pairs(tableValue or {}) do n=n+1 end;return n end
function ns.DiagnosticText()
    local version,build,_,interface=GetBuildInfo()
    local lines={ns.Brand.displayName.." "..ns.Brand.version}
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
        "Class / level: "..tostring(ns.State.class).." / "..tostring(ns.State.level),"Rules: "..ns.db.settings.mode.."; cap "..ns.Rules.Cap(),
        "Talents: matched="..count(ns.Talents.nodes)..", unmatched="..#(ns.Talents.unmatched or {})..", mismatches="..tostring(ns.Talents.mismatches or 0),
        "Native spec: "..tostring(ns.State.spec).."; allocation="..table.concat(ns.Talents.totals or {0,0,0},"/").."; read="..tostring(ns.Talents.readReason or "ready"),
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
        "Dungeon catalog: "..#ns.Journal.Entries().."; native scan ready="..tostring(ns.Journal.catalogReady==true).."; browser matches="..tostring(ns.Main.catalogMatches or "not opened"),
        "Journal selection: "..tostring(ns.Main.dungeon).."; boss="..tostring(ns.Main.encounterSelection).."; all-boss loot="..tostring(ns.Main.allBossLoot==true),
        "Bag assignment mode: "..tostring(ns.Inventory.assignMode==true).."; native destination API="..tostring(C_Container and type(C_Container.SetBagSlotFlag)=="function" or false),
        "Encounter history: "..count(ns.char.encounters).."; custom bag groups="..#ns.db.settings.bagGroups.."; rules="..#ns.db.settings.bagRules}
    for _,line in ipairs(details) do lines[#lines+1]=line end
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
function ns.ShowFlightReport()
    showReport(function()
        local rows={}
        for key,entry in pairs(ns.db.timedFlights or {}) do
            local build,faction,path=key:match("^(%d+):(%a+):([%d>]+)$")
            if not build then
                build,faction,path=key:match("^unknown:(%d+):(%a+):(%d+>%d+)$")
                if path then path=path:gsub(">",">?>") end
            end
            if build and (faction=="Alliance" or faction=="Horde") and entry.low and entry.high then
                rows[#rows+1]=string.format("%s,%s,%s,%d,%.1f,%.1f,%.1f",build,faction,path,
                    entry.count,entry.seconds,entry.low,entry.high)
            end
        end
        table.sort(rows)
        table.insert(rows,1,"build,faction,orderedNodes,trips,meanSeconds,minSeconds,maxSeconds")
        return table.concat(rows,"\n")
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
