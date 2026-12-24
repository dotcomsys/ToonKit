local addonName, ns = ...
function ns.PerformanceCommand(arg)
    arg=(arg or ""):match("^%s*(.-)%s*$"):lower()
    if arg=="start" then
        if ns.StartPerformance() then
            ns.Message("Performance capture started. After a dip, use /tkperf stop.")
        else ns.Message("This client does not provide a profiling clock.") end
    elseif arg=="stop" then
        if not ns.StopPerformance() then ns.Message("No capture yet. Use /tkperf start.");return end
        ns.Message("Performance capture stopped.")
        ns.After("showPerformanceReport",ns.ShowPerformance)
    else
        ns.Message("Use /tkperf start or /tkperf stop.")
    end
end
local function commands(message)
    local cmd,arg=(message or ""):match("^%s*(%S*)%s*(.-)%s*$"); cmd=cmd:lower()
    if cmd=="bags" then ns.Inventory.Toggle()
    elseif cmd=="ah" or cmd=="auctions" then
        if arg:lower()=="scan" then ns.Auction.ScanPrices() else ns.AuctionView.Show() end
    elseif cmd=="talents" or cmd=="builds" then ns.Main.OpenPage("Talents",function() ns.Main.talentPage=cmd=="builds" and "Builds" or "Library" end)
    elseif cmd=="gear" or cmd=="equipment" then ns.Main.OpenGearCandidate()
    elseif cmd=="professions" then ns.Main.OpenPage("Professions")
    elseif cmd=="upgrades" then
        local slot=tonumber(arg)
        for _,record in ipairs(ns.Data.slots) do if record[2]:lower()==arg:lower() then slot=record[1];break end end
        if arg~="" and not slot then ns.Message("Choose a slot name or number, such as /tk upgrades head or /tk upgrades 16.");return end
        if slot then local found=false;for _,record in ipairs(ns.Data.slots) do if slot==record[1] then found=true end end;if not found then ns.Message("Choose a normal equipment slot, such as head or 16.");return end end
        ns.Main.OpenQuickGear(slot)
    elseif cmd=="farming" or cmd=="hunts" then ns.Main.OpenTrackedGear()
    elseif cmd=="bank" then ns.Bank.Show()
    elseif cmd=="bar" then ns.SetSetting("xpDisplay",not ns.db.settings.xpDisplay)
    elseif cmd=="xp" then if arg:lower()=="reset" then ns.Experience.Reset() else ns.ExperienceDisplay.Settings() end
    elseif cmd=="guide" then ns.SetSetting("guide",not ns.db.settings.guide)
    elseif cmd=="auto" then ns.Journey.Automatic(); ns.SetSetting("guide",true)
    elseif cmd=="settings" then ns.Main.OpenPage("Settings")
    elseif cmd=="route" then ns.Main.OpenJourneyPage("Routes",arg:lower())
    elseif cmd=="retrack" then ns.Journey.Retrack()
    elseif cmd=="tracker" then ns.QuestWorkspace.ShowTracker(arg=="reset")
    elseif cmd=="next" then ns.Main.routeStep=nil; ns.Journey.NextRoute()
    elseif cmd=="minimap" then ns.SetSetting("minimap",true); ns.db.settings.minimapAngle=225; ns.MinimapButton.Create(); ns.MinimapButton.Position()
    elseif cmd=="world" then if arg:lower()=="map" then ns.Main.OpenBookMap() else ns.Main.OpenPage("Books") end
    elseif cmd=="dungeons" then ns.Main.OpenPage("Dungeons")
    elseif cmd=="totems" then ns.TotemHUD.PositionDemo(arg:lower()=="reset")
    elseif cmd=="cooldowns" then
        local option=arg:lower()
        if option=="reset" then ns.db.settings.positions.rotationGuide=nil
        elseif option~="on" and option~="off" and option~="" then
            ns.Message("Use /tk cooldowns, /tk cooldowns on, /tk cooldowns off or /tk cooldowns reset.")
            return
        end
        local enabled=option=="on" or option=="reset" or (option=="" and not ns.db.settings.rotationGuide)
        ns.SetSetting("rotationGuide",enabled)
        ns.Message(enabled and "Rotation and cooldowns enabled." or "Rotation and cooldowns disabled.")
    elseif cmd=="record" then ns.World.Register(arg)
    elseif cmd=="refresh" then ns.errors={}; ns.API.errors={}; ns.API.failed={}; ns.State.Refresh("all")
    elseif cmd=="diagnostics" then ns.ShowDiagnostics()
    elseif cmd=="observations" then ns.ShowObservations()
    elseif cmd=="flightreport" then ns.ShowFlightReport()
    elseif cmd=="flightlog" then ns.ShowFlightLog()
    elseif cmd=="perf" then
        ns.PerformanceCommand(arg)
    elseif cmd=="help" then ns.Message("Commands: auto, bags, bank, bar, xp reset, guide, talents, builds, gear, professions, upgrades <slot>, hunts, minimap, route <search>, retrack, next, settings, world, dungeons, totems, cooldowns, record <title>, refresh, diagnostics.")
    else ns.Main.Toggle() end
end
ns.On("ADDON_LOADED",function(loaded)
    if loaded~=addonName then return end
    if not ns.API.Client().supported then
        ns.frame:UnregisterAllEvents()
        ns.Message("ToonKit requires the WoW Forever client.")
        return
    end
    ns.LoadStore()
    for i,alias in ipairs(ns.Brand.aliases) do _G["SLASH_ADVENTURECOMPANION"..i]=alias end
    SlashCmdList.ADVENTURECOMPANION=commands
    SLASH_TOONKITPERFORMANCE1="/tkperf"
    SlashCmdList.TOONKITPERFORMANCE=ns.PerformanceCommand
end)
ns.On("PLAYER_LOGIN",function()
    if not ns.db then return end
    ns.LoadCharacterStore()
    ns.Invoke("initialCharacterRefresh",ns.State.Refresh,"all")
    ns.Invoke("initialQuestTracker",ns.QuestWorkspace.UpdateTracker)
    ns.Main.Create(); ns.Main.CreateGuide(); ns.MinimapButton.Create(); ns.Inventory.Create(); ns.DiscoveryPins.Create();ns.Main.UpdateGuide()
    ns.DungeonJourney.Prompt()
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local panel=CreateFrame("Frame")
        ns.UI.Label(panel,ns.Brand.displayName,16,-18,600,"GameFontNormalLarge")
        ns.UI.Label(panel,ns.Brand.description,16,-50,600,"GameFontHighlight")
        local button=ns.UI.Button(panel,"Open configuration",200,function() ns.Main.OpenPage("Settings") end)
        button:SetPoint("TOPLEFT",16,-90)
        ns.settingsCategory=Settings.RegisterCanvasLayoutCategory(panel,ns.Brand.displayName)
        Settings.RegisterAddOnCategory(ns.settingsCategory)
    end
    ns.World.AttachMap()
    ns.Message(ns.Brand.version.." ready. "..ns.Brand.aliases[1].." opens your journal; "..(ns.Brand.aliases[2] or ns.Brand.aliases[1]).." bags opens inventory. ".."Forever live content.")
end)
ns.Listen("SETTINGS_CHANGED",function() ns.Talents.Detect(); ns.Main.UpdateGuide() end)
