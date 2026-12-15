local addonName, ns = ...
local M,U,D,C=ns.Main,ns.UI,ns.Journal,ns.Connected

local function forItem(d,item)
    if item.trash then return 0 end
    local found
    for i,b in ipairs(d.encounters) do
        local match
        if item.bossKey or item.eventID or item.boss then
            match=(not item.bossKey or item.bossKey==b.id)
                and (not item.eventID or item.eventID==b.eventID)
                and (not item.boss or item.boss==b.name or item.boss==b.eventName)
        else
            for _,drop in ipairs(b.loot) do if drop.id==item.id then match=true;break end end
            if not match then
                for _,id in ipairs(D.RaidEvidence(d,b,true)) do if id==item.id then match=true;break end end
            end
        end
        if match then
            if found then return end
            found=i
        end
    end
    return found
end

function M.OpenRaid(d,item,index)
    if item and item.id and not index then
        index=forItem(d,item)
        if not index then ns.Message("Choose a raid encounter to check this item.");return end
    end
    M.OpenPage("Raids",function()
        M.raidSlug=d.slug;M.raidTab="loot";M.raidItem=item and item.id
        M.raidBoss=index or 1
        M.revealRaid=true
    end)
end

function M.RaidLootEvidence(d,boss,section,requested)
    local group,native={},{}
    for _,row in ipairs(D.RaidEvidence(d,boss)) do
        local target=row.groupDrop and group or native
        target[#target+1]=row
        if row.id==requested then M.Line("Selected - "..row.name,"GameFontNormal") end
    end
    local scan=D.RaidJournalResult(d,boss)
    if #boss.loot==0 then
        if #group==0 and #native==0 then
            M.Line("Loot unconfirmed","GameFontNormal")
            M.Line("Group drops reported for this encounter appear here automatically.")
        else
            M.Line("No published loot table yet. These items are references only.","GameFontHighlightSmall")
        end
    end
    if scan then
        local message=scan.count>0 and ("Client journal - "..scan.count.." matching items")
            or "No matches in the client journal with the current filters."
        M.Line(message,"GameFontHighlightSmall")
    end
    if #group>0 then
        section("Group drops on this build - "..#group)
        M.Line("Seen in this raid by a character on this account. Another player may have received the item.","GameFontHighlightSmall")
        C.ItemTiles(group,function(item) ns.ItemCompare.Show(item) end)
    end
    if #native>0 then
        section("Client journal - "..#native)
        M.Line("Additional listings for the selected encounter. These drops have not been observed.","GameFontHighlightSmall")
        C.ItemTiles(native,function(item) ns.ItemCompare.Show(item) end)
    end
end

local function selectBoss(index)
    M.raidBoss=index;M.raidItem=nil;M.raidTab="loot";M.revealRaid=true;M.Render()
end

local function layout(d,left,width,height,top)
    local panel=U.Panel(M.body,width,height,M.width-width-8,top,"raidLayout")
    U.Label(panel,"Encounter positions · schematic",16,-13,width-32,"GameFontNormal")
    local w,h=width-60,height-120
    panel.grid=panel.grid or {}
    for i=1,16 do
        local line=panel.grid[i] or panel:CreateTexture(nil,"BACKGROUND",nil,3)
        panel.grid[i]=line;line:ClearAllPoints();line:SetColorTexture(.81,.66,.37,.13)
        if i<10 then line:SetPoint("TOPLEFT",30+w*i/10,-44);line:SetSize(1,h)
        else line:SetPoint("TOPLEFT",30,-44-h*(i-9)/8);line:SetSize(w,1) end
    end
    local function pin(at,label,name,callback,selected)
        local b=U.New("Button",panel,"BackdropTemplate","raidPin")
        b:SetSize(33,29);b:SetPoint("CENTER",panel,"TOPLEFT",30+at.x*w,-44-at.y*h)
        b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=9})
        if not callback then b:SetBackdropColor(.06,.34,.36,1)
        elseif selected then b:SetBackdropColor(.56,.29,.05,1)
        else b:SetBackdropColor(.21,.11,.07,1) end
        b:SetBackdropBorderColor(.97,.76,.37,1)
        local t=U.Label(b,label,0,0,32,"GameFontNormal")
        t:ClearAllPoints();t:SetPoint("CENTER");t:SetJustifyH("CENTER")
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        b:SetScript("OnClick",callback)
        U.Tooltip(b,name,{callback and "Open encounter loot" or "Interior doorway"})
    end
    C.Read(left,function()
        M.Heading("Encounters")
        local wing
        for i,boss in ipairs(d.encounters) do
            if boss.wing and boss.wing~=wing then wing=boss.wing;M.Line(wing,"GameFontNormal") end
            local id=i
            if boss.position then pin(boss.position,tostring(i),boss.name,function() selectBoss(id) end,M.raidBoss==i) end
            local b=U.Button(M.body,i..". "..boss.name,M.width-16,function() selectBoss(id) end)
            b:SetPoint("TOPLEFT",8,M.y);M.y=M.y-b:GetHeight()-5
            if M.raidBoss==i then b:LockHighlight() end
        end
        for i,p in ipairs(d.doors) do
            local letter=string.char(64+i)
            pin(p,letter,p.name)
            M.Line(letter.." · "..p.name,"GameFontNormal")
        end
    end,d.slug..":raidMap")
    local selected=d.encounters[M.raidBoss]
    if selected and selected.position then
        U.Label(panel,M.raidBoss..". "..selected.name.." · "..(selected.wing or d.name),16,-height+50,width-32,"GameFontNormal")
    end
    U.Label(panel,"Select a number for loot. Positions are approximate.",16,-height+28,width-32,"GameFontHighlightSmall")
    if d.slug=="onyxias-lair" then
        U.Label(panel,"Onyxia's Lair",width*.50,-height*.33,width*.43,"GameFontNormalLarge")
        U.Label(panel,"Each player needs the Drakefire Amulet. Complete your faction's attunement chain before entering.",width*.50,-height*.33-32,width*.43,"GameFontHighlight")
    end
end

function M.Raids()
    local choices={}
    for _,r in ipairs(ns.Data.foreverRaids) do
        choices[#choices+1]={value=r.slug,label=r.name.." · "..r.size.." players"}
    end
    local d=D.Get(M.raidSlug or choices[1].value)
    if not d or d.kind~="raid" then return end
    M.raidSlug=d.slug;M.raidTab=M.raidTab or "loot";M.raidBoss=M.raidBoss or 1
    local tabs=U.Options(M.body,choices,d.slug,M.width-16,function(slug)
        M.raidSlug=slug;M.raidBoss=1;M.raidItem=nil;M.revealRaid=true;M.Render()
    end,3)
    tabs:SetPoint("TOPLEFT",8,M.y);M.y=M.y-tabs:GetHeight()-9
    local tools=U.Options(M.body,{{value="loot",label="Loot"},{value="map",label="Raid map"},{value="layout",label="Overview"}},M.raidTab,302,function(v)
        M.raidTab=v;M.revealRaid=true;M.Render()
    end,3)
    tools:SetPoint("TOPLEFT",8,M.y)
    local x,height=320,math.max(30,tools:GetHeight())
    for _,point in ipairs(d.entrances) do
        local p=point
        local info=ns.API.Call("C_Map","GetMapInfo",p.map)
        local name=info and ns.Safe(info.name) or "Entrance"
        local b=U.Button(M.body,name..string.format(" · %.1f, %.1f",p.x*100,p.y*100),212,function()
            ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,passage=d.name.." entrance"},true)
        end)
        b:SetPoint("TOPLEFT",x,M.y);x=x+220; height=math.max(height,b:GetHeight())
        U.Tooltip(b,"Navigate to "..d.name,{name,"Right-click the arrow to resume Journey."})
    end
    local boss=M.raidTab=="loot" and D.LootGroup(d,M.raidBoss)
    if boss and boss.eventID then
        local available=M.width-x-12
        if D.CanCheckRaidLoot(d,boss) then
            local width=math.min(155,math.floor(available*.57))
            local check=U.Button(M.body,"Check client loot",width,function()
                local scan,why=D.CheckRaidLoot(d,boss)
                if scan then M.Render() else ns.Message(why) end
            end)
            check:SetPoint("TOPLEFT",x,M.y);height=math.max(height,check:GetHeight())
            U.Tooltip(check,"Check the client journal",{"Selects this encounter in the client journal using your existing filters.",
                "Matching items are shown separately for this session."})
            x=x+width+6
        end
        local report=U.Button(M.body,"Loot report",math.min(130,M.width-x-12),function() ns.ShowRaidReport(d,boss) end)
        report:SetPoint("TOPLEFT",x,M.y);height=math.max(height,report:GetHeight())
        U.Tooltip(report,"Loot evidence",{"Current build and encounter only. No character names."})
    else
        U.Label(M.body,"Level 60 - "..#d.encounters.." encounters",x,M.y-6,M.width-x-12,"GameFontNormal")
    end
    local top=M.y-height-9
    height=math.max(236,M.scroll:GetHeight()+top-12)
    if M.raidTab=="map" then M.InstanceMap(d,top,height);return end
    local lw=math.floor(M.width*.28)
    local left=C.Pane(M.body,lw,height,8,top,"raidEncounters")
    local rw=M.width-lw-24
    if M.raidTab=="layout" then layout(d,left,rw,height,top)
    else
        local right=C.Pane(M.body,rw,height,lw+16,top,"raidItems",true)
        left.scroll:SetPoint("TOPLEFT",12,-42)
        M.RaidLoot(d,left,right,{boss=M.raidBoss,requestedItem=M.raidItem,reveal=M.revealRaid})
        M.revealRaid=nil
    end
    M.y=top-height
end

ns.Listen("ITEM_DATA_READY",function(ids)
    if not U.main or not U.main:IsShown() or M.tab~="Raids" or M.raidTab~="loot" or not ids then return end
    local d=D.Get(M.raidSlug);local boss=d and D.LootGroup(d,M.raidBoss)
    if d and boss and boss.eventID then
        for _,id in ipairs(D.RaidEvidence(d,boss,true)) do
            if ids[id] then M.QueueJournalRefresh();return end
        end
    end
    for _,item in ipairs(boss and boss.loot or {}) do if ids[item.id] then M.QueueJournalRefresh();return end end
end)
