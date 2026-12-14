local addonName, ns = ...
local M,U,D,C=ns.Main,ns.UI,ns.Journal,ns.Connected

function M.OpenRaid(d,item,index)
    M.OpenPage("Raids",function()
        M.raidSlug=d.slug;M.raidTab="loot";M.raidItem=item and item.id
        M.raidBoss=index or 1
        if item and not index then
            if item.trash then M.raidBoss=0
            else
                for i,boss in ipairs(d.encounters) do
                    if boss.name==item.boss or boss.id==item.bossKey then M.raidBoss=i;break end
                end
            end
        end
        M.revealRaid=true
    end)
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
    local x=320
    for _,point in ipairs(d.entrances) do
        local p=point
        local info=ns.API.Call("C_Map","GetMapInfo",p.map)
        local name=info and ns.Safe(info.name) or "Entrance"
        local b=U.Button(M.body,name..string.format(" · %.1f, %.1f",p.x*100,p.y*100),212,function()
            ns.Navigation.SetCustomWaypoint({map=p.map,x=p.x,y=p.y,passage=d.name.." entrance"},true)
        end)
        b:SetPoint("TOPLEFT",x,M.y);x=x+220
        U.Tooltip(b,"Navigate to "..d.name,{name,"Right-click the arrow to resume Journey."})
    end
    U.Label(M.body,"Level 60 · "..#d.encounters.." encounters",x,M.y-6,M.width-x-12,"GameFontNormal")
    local top=M.y-math.max(30,tools:GetHeight())-9
    local height=math.max(236,M.scroll:GetHeight()+top-12)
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
        local history=(ns.char.encounters or {})[boss.eventID]
        for _,item in pairs(history and history.loot or {}) do
            if item.foreverRaid==d.instanceID and ids[item.id] then M.QueueJournalRefresh();return end
        end
    end
    for _,item in ipairs(boss and boss.loot or {}) do if ids[item.id] then M.QueueJournalRefresh();return end end
end)
