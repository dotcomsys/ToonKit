-- Exercise the registered item callbacks in manifest order, including
-- state shared between ordinary hovers, modifier changes and slot swaps.
local posts,clears={},{}
Enum={TooltipDataType={Item=1},ItemBind={OnEquip=2,OnAcquire=1,Quest=4}}
TooltipDataProcessor={AddTooltipPostCall=function(kind,fn) if kind==Enum.TooltipDataType.Item then posts[#posts+1]=fn end end}
local tip={lines={}}
GameTooltip=tip
function tip:HookScript(key,cb)
    if key=="OnTooltipCleared" then clears[#clears+1]=cb end
end
function tip:GetOwner()return {GetBagID=function()return 0 end,GetID=function()return 1 end} end
function tip:AddLine(line) self.lines[#self.lines+1]=line end
local ns=dofile("tests/load.lua")
local S,A,P=ns.State,ns.Auction,ns.Market
local now,shift=1000,false
function GetServerTime()return now end
function IsShiftKeyDown()return shift end
S.faction,S.level,S.class="Alliance",45,"SHAMAN"
local key={itemID=2589}
local link="|Hitem:2589|h[Linen Cloth]|h"
local item={id=2589,bag=0,slot=1,link=link,bound=false,boundKnown=true,count=20}
S.bags,S.bagLookup={item},{["0:1"]=item}
local live={itemID=2589,hyperlink=link,stackCount=20,isBound=false}
C_Container={GetContainerItemInfo=function()return live end}
local function hover()
    for _,cb in ipairs(clears) do cb(tip) end
    tip.lines={}
    for _,cb in ipairs(posts) do cb(tip,{id=live.itemID,hyperlink=live.hyperlink}) end
    -- ToonKit bag cells also request pricing on their own OnEnter.
    P.AppendBagPrice(tip,item)
    return table.concat(tip.lines," | ")
end
local timers={}
C_Timer={After=function(delay,cb) timers[#timers+1]={delay=delay,callback=cb} end}
-- A new character with no profession scan or cached native item names
-- still sees reference uses plus a quantity-aware price on the same hover.
assert(not ns.GearRequirements.ReagentUses(2589))
assert(hover():find("No price"))
P.Record(key,{{unitPrice=100,quantity=1},{unitPrice=1000,quantity=99}},true,true)
local result=hover()
assert(result:find("0g 1s 0c each") and result:find("1g 91s 0c for 20"),result)
assert(result:find("Tailoring") and result:find("Shift for more"))
assert(not result:find("Learned") and not result:find("listed") and not next(ns.API.queued))
assert(select(2,result:gsub("AH ",""))==1,"duplicate item callback")
shift=true
result=hover()
assert(result:find("100 listed") and result:find("Crafting Materials") and not result:find("Learned"),result)
shift=false
now=now+10
P.Record(key,{},true,true)
assert(hover():find("No buyouts") and not P.PurchaseCost(key,nil,20))
now=now+3601
P.Record(key,{{unitPrice=125,quantity=20}},false,true)
result=hover()
assert(result:find("0g 1s 25c each") and result:find("partial") and not P.PurchaseCost(key,nil,20),result)
-- A slot can change before the next debounced bag scan. Every tooltip
-- post-call must honor live binding and never borrow another suffix.
local gearKey={itemID=401,itemLevel=10,itemSuffix=-1}
local gear="|Hitem:401:0:0:0:0:0:-1|h[Gear]|h"
live.itemID,live.hyperlink,live.stackCount=401,gear,1
item.id,item.link,item.count=401,gear,1
P.Record(gearKey,{{unitPrice=801,quantity=1,buyout=801}},true,false,gear,false,true)
assert(hover():find("0g 8s 1c each"))
live.isBound=true
assert(not hover():find("AH "),"cache overrode live soulbound state")
live.isBound=nil
assert(not hover():find("AH "),"unknown binding was treated as unbound")
live.isBound=false
live.hyperlink=gear:gsub("%-1","-2")
assert(not hover():find("0g 8s 1c"),"cache leaked a different suffix")
assert(not next(ns.errors))
print("Combined item callbacks, cold crafting lookups, tiered AH, empty results, stale inventory and live binding passed")

-- Hold the original owner between native objective updates.
do
    local owner={}
    local tip={fields={}}
    function tip:GetName() return "HeldTip" end
    function tip:NumLines() return #self.fields end
    function tip:IsShown() return true end
    function tip:IsOwned(test) return owner==test end
    function tip:Show() end
    function tip:AddDoubleLine(name,label)
        local i=#self.fields+1
        _G["HeldTipTextLeft"..i]={GetText=function()return name end}
        _G["HeldTipTextRight"..i]={GetText=function()return label end,SetText=function(_,s)label=s end}
        self.fields[i]=_G["HeldTipTextRight"..i]
    end
    function tip:AddLine(name) self:AddDoubleLine(name,nil) end
    function IsInGroup() return true end
    function IsInRaid() return false end
    function UnitExists(unit) return unit=="party1" end
    function UnitIsConnected() return true end
    function UnitFullName() return "Ally","Realm" end
    function UnitGUID(unit) return unit=="party1" and "g1" or "fixture" end
    function tip:HookScript(name,cb) assert(name=="OnTooltipCleared");self.clear=cb end
    local progress="1/3"
    C_TooltipInfo={GetQuestPartyProgress=function(id)
        assert(id==800)
        return {lines={{leftText="Ally-Realm",rightText=progress}}}
    end}
    assert(ns.UI.AppendQuestParty(tip,800,owner))
    assert(tip.fields[2]:GetText()=="1/3")
    progress="2/3"
    local changed
    for _,cb in ipairs(ns.events.QUEST_LOG_UPDATE) do
        if debug.getinfo(cb,"S").source:find("PartyQuests",1,true) then
            cb()
            changed=true
        end
    end
    assert(changed and ns.pending.partyQuestHover)
    timers[#timers].callback()
    assert(tip.fields[2]:GetText()=="2/3","stale native party hover: "..tip.fields[2]:GetText())
    progress="3/3"
    tip.fields[2]:SetText("Reused")
    ns.Emit("PARTY_QUEST_CHANGED")
    assert(tip.fields[2]:GetText()=="Reused")
    tip.fields={}
    assert(ns.UI.AppendQuestParty(tip,800,owner))
    assert(tip.fields[2]:GetText()=="3/3")
    progress="1/3"
    owner={}
    ns.Emit("PARTY_QUEST_CHANGED")
    assert(tip.fields[2]:GetText()=="3/3","owner changed")
    tip.fields={}
    tip:AddDoubleLine("Ally-Realm","1/3")
    ns.UI.AppendQuestParty(tip,800,owner)
    progress="2/3"
    ns.Emit("PARTY_QUEST_CHANGED")
    assert(tip:NumLines()==1 and tip.fields[1]:GetText()=="1/3","overwrote existing native tooltip text")
    tip.fields={}
    assert(ns.UI.AppendQuestParty(tip,800,owner))
    tip:clear()
    progress="3/3"
    ns.Emit("PARTY_QUEST_CHANGED")
    assert(tip.fields[2]:GetText()=="2/3","changed a cleared tooltip")
    assert(not next(ns.errors))
    print("Held quest progress, owner and tooltip reuse passed")
end

-- Real catalog, mocked map scale and synthetic terrain timings.
do
    local G,W=ns.Gathering,ns.WalkingNavigation
    S.raceToken="Human"
    ns.Travel.WalkExits=function()return {} end
    ns.Travel.Transport=function()end
    W.Scale=function()return 4000,3000 end
    W.GatherCosts=nil
    ns.Navigation.HasManualWaypoint=function()return false end
    local step
    for _,band in ipairs(ns.Data.professionGathering[393]) do
        for _,s in ipairs(band.steps) do if s.target==200 then step=s end end
    end
    local guide={name="Skinning",id=393}
    for i,area in ipairs(step.areas) do
        if not ns.World.mapNames[area.zone] then ns.World.mapNames[area.zone]=i end
    end
    local map,route
    for _,zone in ipairs({"Stranglethorn Vale","Dustwallow Marsh","Ashenvale","Hillsbrad Foothills","Duskwood"}) do
        map=assert(ns.World.mapNames[zone])
        local zones=G.Areas(step,393,"Stranglethorn Vale",map,.3,.3,184)
        assert(zones[1].name==zone,zone.." was overruled by "..zones[1].name)
        route=assert(G.Route(guide,zones[1].areas[1].data))
        assert(G.Start(route) and G.Target().map==map)
        G.Pause()
        assert(not G.Target() and G.Resume() and G.Target().map==map)
        G.Stop()
    end
    -- A replacement nearest-point solve must have its own timeout. Run the
    -- real timer queue so that debouncing cannot hide a lost second callback.
    local cancelled=0
    local jobs={}
    W.GatherCosts=function(origin,targets,fn)
        jobs[#jobs+1]=fn
        return function() cancelled=cancelled+1 end
    end
    ns.API.Position=function()return map,.3,.3 end
    assert(G.Nearest(route));G.Stop()
    assert(G.Nearest(route) and G.Finding(route.area))
    for _,t in ipairs(timers) do if t.delay>=20 then t.callback() end end
    assert(not G.Finding(route.area) and cancelled==2,"retry never timed out")
    for _,cb in ipairs(jobs) do
        local costs={}
        for i=1,#route.points do costs[i]=15 end
        cb(costs)
    end
    assert(not G.Target() and not next(ns.errors),"late solve activated cancelled route")
    print("Five Skinning approaches, pause, resume, cancellation, retry and timeout passed")
end

-- Simulate a pre-1.88 account. Imported lists remain editable through
-- repeated logins even while the old SavedVariables table is retained.
do
    local scope=P.Scope()
    local old={key={itemID=500,itemLevel=20,itemSuffix=4},quantity=4,watch=true}
    ToonKitDB={
        settings={auctionHover=false,mapWalkExits=false},
        characters={fixture={foreverIntegration=1,marketSearches={[scope]={old}},
            builds={mine={order={1,3}}},routeMode="manual",route="personal",talentProvider="builds"}},
        market=ns.Copy(ns.db.market)
    }
    AdventureCompanionDB={settings={bagColumns=16}}
    ns.LoadStore();ns.LoadCharacterStore();ns.Preferences.Normalize()
    assert(A.Saved()[1].key.itemID==500 and A.Saved()[1].watch)
    table.remove(A.Saved(),1)
    A.Save({itemID=501},nil,17)
    local area={zone="Duskwood",name="Fixture",level=25,points="34,34 45,47"}
    ns.Gathering.SetRepeat(ns.Gathering.Route({id=393,name="Skinning"},area),true)
    for i=1,2 do
        ns.LoadStore();ns.LoadCharacterStore();ns.Preferences.Normalize()
        local rows=A.Saved()
        assert(#rows==1 and rows[1].key.itemID==501 and rows[1].quantity==17)
        assert(not rows[1].watch and not rows[1].key.itemSuffix,"another saved item inherited a removed watch or suffix")
        assert(old.watch and old.key.itemID==500)
        assert(ns.char.builds.mine.order[2]==3 and ns.char.talentProvider=="builds")
        assert(ns.char.routeMode=="manual" and ns.char.route=="personal")
        assert(ns.db.settings.bagColumns==16 and not ns.db.settings.auctionHover and not ns.db.settings.mapWalkExits)
        assert(P.Quote(gearKey,gear)==801 and ns.Gathering.Route({id=393,name="Skinning"},area).loop)
    end
    table.remove(A.Saved(),1)
    ns.LoadStore();ns.LoadCharacterStore()
    assert(#A.Saved()==0,"a removed legacy watch reappeared")
    print("Legacy market history, mutable watchlists, plan, manual route, gathering and hover settings passed")
end

-- Enter both providers from the actual selector, choose every build,
-- and inspect the ranks rendered at level 34 and at its published cap.
-- The client spell API and talent graph are deliberately unavailable.
do
    local M,U,S=ns.Main,ns.UI,ns.State
    local labels,actions,pickers,tips,providers,specs
    local function noop() end
    local object={}
    object.__index=function(_,key) if key:match("^Set") then return noop end;return object[key] end
    local function frame() return setmetatable({},object) end
    object.GetWidth=function()return 335 end
    object.GetHeight=function()return 28 end
    object.GetStringHeight=function()return 16 end
    object.GetFrameLevel=function()return 1 end
    object.CreateTexture,object.CreateFontString=frame,frame
    object.ClearAllPoints,object.Show,object.Hide=noop,noop,noop
    U.New,U.Panel,U.Edit=frame,frame,frame
    U.ClientTexture,U.Dependency=noop,noop
    U.Label=function(_,text) labels[#labels+1]=text;return frame() end
    U.Tooltip=function(_,name,lines)
        if lines and lines[1] and lines[1]:find("^Tier ") then tips[#tips+1]={name=name,target=lines[1]} end
    end
    U.Button=function(_,name,_,cb)actions[name]=cb;return frame()end
    U.Options=function(_,rows,selected,_,cb)
        if rows[1].value=="all" then providers=selected end
        if rows[1].icon then specs=rows end
        for _,row in ipairs(rows) do actions[row.label]=function()cb(row.value)end end
        return frame()
    end
    U.Cycle=function(_,rows,value,_,cb)
        local f=frame()
        f.rows,f.value,f.choose=rows,value,cb
        pickers[#pickers+1]=f
        return f
    end
    M.scroll={GetHeight=function()return 665 end};M.width=1070
    M.Render=function()
        labels,actions,pickers,tips,providers,specs={},{},{},{},nil,nil
        M.y=0;M.TalentLibrary()
    end
    local function click(name) assert(actions[name],name)() end
    local function checkRanks(guide,n)
        local source=ns.Talents.GuideTrees(guide)
        local rank={}
        for i=1,2*n,2 do
            local group=tonumber(guide.order:sub(i,i))+1
            local node=source[group][tonumber(guide.order:sub(i+1,i+1),36)+1]
            rank[node]=(rank[node] or 0)+1
        end
        local index=0
        for _,tree in ipairs(source) do
            for _,node in ipairs(tree) do
                index=index+1
                local tip=assert(tips[index],guide.id)
                assert(tip.name==node[1] and tip.target:find("Target "..(rank[node] or 0).."/"..node[4],1,true),
                    guide.id.." / "..tip.name.." / "..tip.target)
            end
        end
        assert(index==#tips and not actions["Save preview"],"missing names or offered unverified save")
    end
    local counts={wowhead=0,builds=0}
    local seen={}
    S.level=34
    for class in pairs(ns.Data.referenceBuilds) do
        S.class=class;M.Render()
        assert(#specs==(class=="DRUID" and 4 or 3))
        for _,spec in ipairs(specs) do
            click(spec.label)
            for _,mode in ipairs({"PvE","Dungeons","Raiding","PvP","Leveling","Dungeon leveling","Duo leveling"}) do
                click(mode)
                for _,provider in ipairs({{"Wowhead Forever","wowhead",ns.Data.wowheadBuilds},{"WoW Forever Builds","builds",ns.Data.referenceBuilds}}) do
                    click(provider[1])
                    assert(providers==provider[2] and ns.char.talentProvider==providers)
                    if pickers[1] then
                        for _,row in ipairs(pickers[1].rows) do
                            local guide
                            for _,g in ipairs(provider[3][class]) do if g.id==row.value then guide=g;break end end
                            assert(guide and row.label:find(provider[1],1,true),row.label)
                            pickers[1].choose(row.value)
                            local n=#guide.order/2
                            assert(pickers[1].value==guide.id and pickers[2].value==-2)
                            assert(pickers[2].choiceTitle==(guide.inferred and "ToonKit inferred preview order" or "Published point order"))
                            checkRanks(guide,math.min(25,n))
                            click(n<51 and "Core" or "Full build")
                            assert(pickers[2].value==-1)
                            checkRanks(guide,n)
                            if not seen[guide.id] then counts[providers]=counts[providers]+1;seen[guide.id]=true end
                        end
                    else
                        assert(table.concat(labels," "):find("No verified") and not actions["Save preview"])
                    end
                end
            end
        end
    end
    assert(counts.wowhead==151 and counts.builds==140)
    assert(ns.char.builds.mine.order[2]==3 and ns.char.route=="personal")
    print("Selected 291 builds through two providers and verified each rendered rank at level 34 and the full allocation")
end
