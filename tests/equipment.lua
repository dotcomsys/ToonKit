-- Drive Equipment through its real tab, picker, slot-card and retry callbacks.
-- IDs, stat scores and native reads are sandbox fixtures, never live data.
local ns=dofile("tests/load.lua")
local M,U,C,E,S=ns.Main,ns.UI,ns.Connected,ns.EquipmentView,ns.State
local T,G,A=ns.Talents,ns.Gear,ns.SpecItemAdvice
local rendered,queue,now={}, {},0
local pageRenders=0
local function noop() end
C_Timer={}
function C_Timer.After(delay,callback)
    queue[#queue+1]={at=now+delay,run=callback}
end
local function drain()
    local steps=0
    while #queue>0 do
        steps=steps+1;assert(steps<5000,"Equipment refresh loop")
        local nextIndex=1
        for i,event in ipairs(queue) do if event.at<queue[nextIndex].at then nextIndex=i end end
        local event=table.remove(queue,nextIndex)
        now=event.at;event.run()
    end
    for key,message in pairs(ns.errors) do error(key.." "..tostring(message)) end
    assert(not E.job or not E.job.error,E.job and E.job.error)
end
local widget={SetPoint=noop,SetAllPoints=noop,SetSize=noop,SetStatusBarTexture=noop,SetStatusBarColor=noop,SetColorTexture=noop,
    SetMinMaxValues=noop,SetValue=noop,EnableMouse=noop,ClearAllPoints=noop,SetJustifyH=noop,SetHighlightTexture=noop,
    SetEnabled=noop,SetMaxLines=noop,SetVerticalScroll=noop,GetHeight=function() return 24 end,
    SetText=function(self,text) self.text=text end,SetTexture=function(self,key)self.texture=key end,
    SetScript=function(self,key,callback)self[key]=callback end}
function CreateFrame() return setmetatable({},{__index=widget}) end
widget.CreateTexture=CreateFrame
U.New=CreateFrame;U.main={IsShown=function()return true end}
local release=U.Release
U.Release=function(host)
    release(host)
    rendered.list,rendered.cards,rendered.lines=nil,{},{}
end
U.Panel=function()
    local b=CreateFrame();rendered.cards[#rendered.cards+1]=b;return b
end
U.Label=function(parent,text)
    local b=CreateFrame();b.text=text
    parent.labels=parent.labels or {};parent.labels[#parent.labels+1]=b
    return b
end
U.Options=function(_,options,scope,width,choose) rendered.open=choose;return CreateFrame() end
U.Cycle=function(_,choices,current,width,choose)
    local b=CreateFrame();b.pick=choose
    rendered.pickers[#rendered.pickers+1]=b
    return b
end
U.Edit=function(_,w,text,change) rendered.search=change;return CreateFrame() end
U.Button=function(_,title,w,run)
    local button=CreateFrame()
    function button:SetText(text) rendered[title]=nil;title=text;rendered[text]=run end
    button:SetText(title)
    return button
end
U.Tooltip=function(b,title,notes,link)b.notes=notes;b.link=link end
U.Placeholder=noop
C.Pane=function()return {scroll=CreateFrame()}end
C.Read=function(_,run)run()end
C.ScrollJournalList=function(_,items,id,select)rendered.list=items;rendered.choose=select end
C.ItemTiles=noop
C.Footer=function(_,actions)
    for _,action in ipairs(actions) do rendered[action.label]=action.run end
end
M.Line=function(text)
    local index=#rendered.lines+1
    rendered.lines[index]=text
    return {SetText=function(_,value) rendered.lines[index]=value end}
end
M.Heading=M.Line;M.Editing=noop;M.Action=noop
M.width=1160;M.scroll={GetHeight=function()return 684 end,GetVerticalScroll=function()return 0 end}
M.FinishPage=noop
M.tab="Character";M.sub="Equipment"
M.Render=function()
    pageRenders=pageRenders+1
    rendered={pickers={},cards={},lines={}};M.y=-8;M.body={}
    M.Equipment()
end
M.OpenPage=function(page,apply)apply();M.Render();rendered.page=page end
local function pick(title,value)
    for _,picker in ipairs(rendered.pickers) do
        if picker.choiceTitle==title then picker.pick(value);drain();return end
    end
    error("No picker: "..title)
end
local function click(scope)
    rendered.open(scope);drain()
    assert(E.job and not E.job.running and E.job.scope==scope)
end
local function card(slot)
    for i,entry in ipairs(ns.Data.slots) do if entry[1]==slot then return assert(rendered.cards[i]) end end
end
local function listHas(name)
    for _,row in ipairs(rendered.list or {}) do if row.label:find(name,1,true) then return row end end
end
local function lineHas(text)
    for _,line in ipairs(rendered.lines) do if line:find(text,1,true) then return true end end
end
local raid=assert(ns.Journal.Get("the-barrow-deeps"))
local realData={gear=ns.Data.gear,gearSources=ns.Data.gearSources,dungeons=ns.Data.dungeons,questSupport=ns.Data.questSupport,entries=ns.Journal.Entries,get=ns.Journal.Get}
ns.Journal.Get=function(key)if key==raid.key then return raid end end
ns.Data.gear={};ns.Data.dungeons={};ns.Data.questSupport=nil;ns.Journal.Entries=function()return {}end
ns.Data.gearSources={}
S.class="PALADIN";S.raceID=1;S.faction="Alliance";S.level=45;S.equipment={};S.owned={};S.bags={};S.quests={}
ns.char.playstyle=nil;ns.char.equipmentSpec=nil
T.available=true;T.mismatches=0;T.nativeDefinitions=true;T.totals={0,0,36}
T.GearTree=function(i)return ns.Data.gearTrees[S.class][i]end
T.Definitions=function()
    local trees={}
    for i,t in ipairs(ns.Data.gearTrees[S.class]) do trees[i]={name=t[1]} end
    return trees
end
local points,items,cold,attempts={},{},{},{}
local function make(id,name,equip,value,source,required)
    points["item:"..id]=value
    local info={name=name,link="item:"..id,quality=3,level=60,required=required or 30,equip=equip,icon=id,classID=4}
    items[id]=info;items[info.link]=info
    if source then
        local r={id=id,source=source.." "..name,sourceKind=source,sourceKnown=true,provenance="test",required=required or 30}
        ns.Data.gearSources[#ns.Data.gearSources+1]=r
        return r
    end
    return {id=id,link=info.link,info=info}
end
S.equipment[1]=make(950001,"Worn helm","INVTYPE_HEAD",100)
S.equipment[2]={} -- Character.Refresh retains a record for every empty slot.
S.equipment[11]=make(950011,"Worn ring one","INVTYPE_FINGER",100)
S.equipment[12]=make(950012,"Worn ring two","INVTYPE_FINGER",150)
S.bags[1]=make(950002,"Bag helm","INVTYPE_HEAD",106);S.owned[950002]=1
make(950003,"Dungeon helm","INVTYPE_HEAD",120,"dungeon")
make(950004,"Raid helm","INVTYPE_HEAD",140,"raid")
make(950005,"Vendor ring","INVTYPE_FINGER",120,"vendor")
make(950006,"Future helm","INVTYPE_HEAD",160,"crafted",55)
make(950007,"Foreign helm","INVTYPE_HEAD",600,"world").faction="Horde"
make(950008,"Unconfirmed helm","INVTYPE_HEAD",888,"rare").sourceKnown=false
make(950009,"Restricted helm","INVTYPE_HEAD",710,"world")
make(950010,"Unavailable stats","INVTYPE_HEAD",200,"world")
make(950015,"Duplicate helm","INVTYPE_HEAD",120,"vendor").id=950003
make(950016,"Other raid","INVTYPE_HEAD",180,"quest").dungeon="the-barrow-deeps"
cold[950003]="empty";cold[950005]="partial"
C_Item={
    GetItemInfoInstant=function(key)
        local info=items[key]
        if info and not cold[key] then return key,"Armor","Armor",info.equip,info.icon,info.classID end
    end,
    GetItemInfo=function(key)
        local info=items[key]
        if not info or cold[key]=="empty" or cold[key]=="never" then return end
        if cold[key]=="partial" then return info.name,info.link,3,60,30 end
        return info.name,info.link,3,60,info.required,"Armor","Armor",1,info.equip,info.icon,0,4,nil,info.bind
    end,
    GetItemStats=function(key) if points[key] then return {} end end,
    RequestLoadItemDataByID=function(id)
        attempts[id]=(attempts[id] or 0)+1
        C_Timer.After(.05,function()
            local ok=cold[id]~="never" and attempts[id]>1
            if ok then cold[id]=nil end
            ns.API.ItemLoaded(id,ok)
            if ok then ns.Emit("ITEM_DATA_READY",{[id]=true}) end
        end)
    end
}
local native={eligibility=ns.API.ItemEligibility,allowed=G.ItemClassRaceAllowed,proficiency=G.EquipmentProficiency,
    lighter=G.LighterArmorPreference,evaluate=G.Evaluate,effects=A.Effects,sets=A.SetDelta}
ns.API.ItemEligibility=function(id)return id~=950009 end
G.ItemClassRaceAllowed=function()return true end
G.EquipmentProficiency=noop
G.LighterArmorPreference=noop
G.Evaluate=function(link)
    if link=="item:950010" then return end
    return {score=points[link] or 0,stats={},notes={},effect=true}
end
A.Effects=function()return {stat=0,healing=0,damage=0,mana=0,schools={},unknown={},scaling={}} end
A.SetDelta=function()return {points=0,schools={},unknown={}} end
M.OpenEquipmentHome();drain()
assert(#rendered.cards==18 and card(1).hit.link=="item:950001")
assert(card(1).labels[1].text:find("+6.0%",1,true),card(1).labels[1].text)
assert(card(2).labels[2].text=="Empty slot")
assert(E.job.checked==1,"Home should only inspect carried items")
assert(not rendered["Open GearQuest"])
local invoked,hidden
C_AddOns={IsAddOnLoaded=function(name)return name=="GearQuestForever" end}
SLASH_GEARQUEST2="/gq"
M.Render();assert(not rendered["Open GearQuest"])
SlashCmdList.GEARQUEST=function(arg)invoked=arg end
U.CloseSubpage=noop
U.main.Hide=function()hidden=true end
M.OpenEquipmentHome();drain()
assert(not invoked and #rendered.cards==18)
rendered["Open GearQuest"]()
assert(invoked=="log" and hidden)
SlashCmdList.GEARQUEST=nil;SLASH_GEARQUEST2=nil;C_AddOns=nil
rendered.open("prebis")
local opened=pageRenders
drain()
assert(pageRenders==opened,"Item loads rebuilt the Equipment page "..(pageRenders-opened).." times")
assert(E.job and not E.job.running and E.job.scope=="prebis")
assert(not E.slot and #rendered.cards==18)
assert(attempts[950003]==2 and attempts[950005]==2)
assert(not next(E.job.unknownSlots) and not next(E.job.pending))
assert(E.targets[1]==950003 and not E.job.byID[950004] and not E.job.byID[950016])
assert(E.targets[11]==950005 and E.targets[12]==950005)
assert(card(11).labels[1].text:find("+20.0%",1,true))
assert(card(12).labels[1].text:find("-20.0%",1,true))
assert(E.job.unavailable[950010] and E.job.byID[950010].comparisonKind=="pending")
local scanned=E.job
-- Late replies from unchanged, still unscorable items must not replace the
-- results again. Successful late replies are exercised separately below.
local firstCard=card(1)
for i=1,4 do
    ns.Emit("ITEM_DATA_READY",{[950010]=true});drain()
    assert(pageRenders==opened and firstCard==card(1) and E.job.unavailable[950010])
end
-- Repeated spell events replace native tables without changing learned ranks.
T.revision=(T.revision or 0)+1;T.actual=ns.Copy(T.actual)
M.Render()
assert(E.job==scanned and card(1).hit.link=="item:950003" and not lineHas("Preparing equipment"))
drain();assert(E.job==scanned)
card(1).hit.OnClick();drain()
assert(E.job==scanned and E.slot==1 and E.selected==950003)
assert(listHas("Dungeon helm").subtitle:find("+20.0%",1,true))
assert(listHas("Future - #1  Future helm") and listHas("Source unverified - Unconfirmed helm"))
assert(listHas("Ineligible - Restricted helm") and not listHas("Foreign helm"))
pick("Choose which results to show","future")
assert(#rendered.list==1 and listHas("Future helm"))
pick("Choose an equipment slot",false)
assert(not E.slot and #rendered.cards==18)
click("bis")
assert(E.targets[1]==950004 and card(1).hit.link=="item:950004")
assert(ns.char.preBisOverview.targets[1]==950003)
rendered.search("raid helm");drain()
assert(#rendered.list==1 and listHas("Raid helm"))
click("leveling")
assert(listHas("Dungeon helm") and listHas("Raid helm") and listHas("Bag helm"))
assert(not listHas("Future helm") and not listHas("Restricted helm") and not listHas("Unconfirmed helm"))
local upgrades=E.job
rendered.open("prebis")
assert(E.job==scanned and card(1).hit.link=="item:950003" and not E.job.byID[950004])
rendered.open("leveling")
assert(E.job==upgrades and listHas("Dungeon helm") and not lineHas("Preparing equipment"))
drain();assert(E.job==upgrades)
pick("Show upgrade type","future")
assert(listHas("Future helm"))

-- Native failure leaves explicit, separately ranked estimates. A manual
-- profile bypasses the broken API and restores supported comparisons.
local gearTree,definitions=T.GearTree,T.Definitions
T.GearTree=function()error("read failed")end
T.Definitions=function()error("read failed")end
assert(#G.WeaponTalentNotes()==0 and G.HuntProfile())
T.available=false;T.revision=(T.revision or 0)+1
click("prebis")
assert(E.job.profile.fallback and E.job.byID[950003].estimated and not E.job.byID[950003].upgrade)
assert(not next(E.targets) and card(1).labels[1].text:find("Estimate +20.0%",1,true))
click("leveling")
assert(listHas("Estimate - Dungeon helm"))
local estimated=E.job
for i=1,5 do
    T.revision=T.revision+1
    T.totals=ns.Copy(T.totals)
    M.Render()
    assert(E.job==estimated and listHas("Estimate - Dungeon helm") and not lineHas("Loading available gear"))
    drain()
    assert(E.job==estimated)
end
pick("Show upgrade type","upgrade")
assert(not rendered.list)
pick("Choose an Equipment build","Retribution")
assert(E.job.profile.manual and listHas("Dungeon helm"))
local reward=ns.QuestRewards.Analyze({{id=950003,link="item:950003",type="choice",index=1,quantity=1}},true).rows[1]
assert(reward.upgrade and reward.advice.specName=="Retribution" and reward.advice.percent=="+20.0%")
T.GearTree=gearTree;T.Definitions=definitions;T.available=true
pick("Choose an Equipment build","auto")
local old=E.job
T.totals={36,0,0};T.revision=T.revision+1
M.Render();drain()
assert(old~=E.job and E.job.profile.gearSpec=="Holy")
assert(ns.ItemComparison.Profile().gearSpec=="Holy")
-- A delayed failure retries a bounded number of times. Late success is
-- consumed without another tab switch. A subsequent manual retry works too.
make(950020,"Cold helm","INVTYPE_HEAD",125,"vendor")
cold[950020]="never"
click("prebis")
assert(attempts[950020]==3 and E.job.unavailable[950020] and E.targets[1]==950003)
local delayedPre=E.job
click("slots")
cold[950020]=nil
ns.API.ItemLoaded(950020,true)
ns.Emit("ITEM_DATA_READY",{[950020]=true});drain()
assert(E.job.scope=="slots" and delayedPre.pending[950020])
click("prebis")
assert(E.job==delayedPre)
assert(E.targets[1]==950020 and not E.job.unavailable[950020])
make(950021,"Retry helm","INVTYPE_HEAD",127,"world")
cold[950021]="never"
rendered.Refresh();drain()
assert(attempts[950021]==3 and E.job.unavailable[950021])
cold[950021]=nil
rendered.Refresh();drain()
assert(E.targets[1]==950021 and not E.job.unavailable[950021])
local function choose(name)
    pick("Choose an Equipment build",name)
end
S.class="SHAMAN";T.totals={0,36,0};T.revision=T.revision+1
click("prebis")
assert(E.job.profile.enhancement and E.targets[1]==950021)
choose("Enhancement")
assert(E.job.profile.enhancement and E.job.profile.manual and E.targets[1]==950021)
-- Every tree as a detected specialization and all explicit choices,
-- including the independent Feral (Bear) profile.
S.level=60
local total,detected=0,0
for class,trees in pairs(ns.Data.gearTrees) do
    S.class=class;ns.char.equipmentSpec=nil
    for i,spec in ipairs(trees) do
        T.totals={0,0,0};T.totals[i]=51;T.revision=T.revision+1
        click("prebis")
        assert(not E.job.profile.manual and E.job.profile.gearSpec==spec[1],class.." "..spec[1])
        assert(E.targets[1]==950006 and E.targets[11]==950005 and not E.job.byID[950004])
        click("bis")
        assert(E.job.byID[950004] and E.job.byID[950004].upgrade and E.targets[1]==950006)
        detected=detected+1
    end
    for _,choice in ipairs(A.BuildChoices()) do
        choose(choice[1])
        assert(E.job.profile.manual and E.job.profile.gearSpec==choice[1])
        click("prebis");assert(E.targets[1]==950006 and E.targets[11]==950005)
        click("bis");assert(E.job.byID[950004] and E.job.byID[950004].upgrade)
        total=total+1
    end
end
assert(detected==27 and total==28)

-- Exercise native stat weights and tooltip facts, without the isolated
-- precomputed-score fixtures above. Grow the same primary stats by 20%.
local fakeStats=C_Item.GetItemStats
local lateStats=false
ns.API.ItemEligibility=native.eligibility;G.ItemClassRaceAllowed=native.allowed
G.EquipmentProficiency=native.proficiency;G.LighterArmorPreference=native.lighter
G.Evaluate=native.evaluate;A.Effects=native.effects;A.SetDelta=native.sets
C_PlayerInfo={CanUseItem=function(id) return id~=950009 end}
C_TooltipInfo={GetHyperlink=function(link)return {lines={{leftText=link}}} end}
C_Item.GetItemStats=function(key)
    local value=points[key]
    if not value or key=="item:950010" and not lateStats then return end
    if key=="item:950030" then return {ITEM_MOD_ATTACK_POWER_SHORT=10,ITEM_MOD_STAMINA_SHORT=10000} end
    return {ITEM_MOD_STRENGTH_SHORT=value,ITEM_MOD_AGILITY_SHORT=value,ITEM_MOD_INTELLECT_SHORT=value,
        ITEM_MOD_SPIRIT_SHORT=value,ITEM_MOD_STAMINA_SHORT=value}
end
for class,trees in pairs(ns.Data.gearTrees) do
    S.class=class;ns.char.equipmentSpec=nil
    for i,tree in ipairs(trees) do
        T.totals={0,0,0};T.totals[i]=51;T.revision=T.revision+1
        M.OpenEquipmentHome();drain()
        assert(card(1).labels[1].text:find("+6.0%",1,true),class.." "..tree[1])
        click("leveling")
        assert(not E.slot and listHas("Dungeon helm").subtitle:find("+20.0%",1,true))
        assert(not listHas("Foreign helm") and not listHas("Restricted helm"))
        pick("Choose an acquisition source","dungeon")
        assert(#rendered.list==1 and listHas("Dungeon helm"))
        click("prebis")
        assert(not E.slot and E.targets[1]==950006 and not E.job.byID[950004])
        click("bis")
        assert(not E.slot and E.job.byID[950004].percent=="+40.0%" and E.job.byID[950004].upgrade)
        choose(tree[1])
        assert(E.job.profile.manual and E.job.byID[950004].percent=="+40.0%")
    end
end
S.class="MAGE";T.totals={0,0,51};T.revision=T.revision+1;ns.char.equipmentSpec=nil
make(950030,"Attack helm","INVTYPE_HEAD",490,"dungeon")
click("leveling")
local attack=E.job.byID[950030]
assert(attack.physicalOnlyForCaster and not attack.upgrade and not attack.percent and not listHas("Attack helm"))
local check=C_PlayerInfo.CanUseItem
C_PlayerInfo.CanUseItem=nil
click("prebis")
assert(not next(E.targets) and E.job.byID[950003].eligibilityUnknown and not E.job.byID[950003].upgrade)
C_PlayerInfo.CanUseItem=check
rendered.Refresh();drain()
assert(E.targets[1]==950006)

-- An exact auction lot is a shopping alternative. A different suffix,
-- stale search, incomplete depth or bound item cannot supply a buyout.
Enum=Enum or {};Enum.ItemBind={OnEquip=2,OnAcquire=1}
local id=950031
local key={itemID=id,itemLevel=60,itemSuffix=-4}
local link="|cff0070dd|Hitem:950031:0:0:0:0:0:-4|h[Market helm]|h|r"
make(id,"Market helm","INVTYPE_HEAD",128,"world")
items[id].bind=2;items[id].link=link;items[link]=items[id];points[link]=128
click("leveling")
pick("Choose an acquisition source","auction")
assert(#rendered.list==1 and listHas("Market helm") and lineHas("No exact buyout recorded"))
local market,comparison=ns.Market,ns.ItemComparison
local wrongKey={itemID=id,itemLevel=60,itemSuffix=-3}
local listings={{quantity=2,buyout=1800,unitPrice=900},{quantity=1,buyout=1200,unitPrice=1200}}
market.Record(wrongKey,listings,true,false,link:gsub("%-4","-3"),false,true);drain()
assert(not comparison.AuctionCost(E.job.byID[id]))
market.Record(key,listings,false,false,link,false,true);drain()
assert(lineHas("Incomplete search") and not comparison.AuctionCost(E.job.byID[id]))
market.Record(key,listings,true,false,link,false,true);drain()
assert(lineHas("Exact AH buyout - "..ns.Gold.Format(1200)))
local cost,problem,units=comparison.AuctionCost(E.job.byID[id])
assert(cost==1200 and not problem and units==1)
local held={id=id,link=link,info=items[id],source="In your bags"}
assert(not comparison.AuctionCandidate(held))
held.boundKnown=true;held.bound=true;assert(not comparison.AuctionCandidate(held))
held.bound=false;assert(comparison.AuctionCandidate(held))
local server=GetServerTime;GetServerTime=function()return 5000 end
assert(not comparison.AuctionCost(E.job.byID[id]))
GetServerTime=server
C_AuctionHouse={GetItemKeyFromItemLink=function()return key end}
ns.QuestWorkspace.Menu=function(_,actions)
    for _,action in ipairs(actions) do rendered[action[1]]=action[2] end
end
rendered.More()
local oldPage=rendered.page
local opened=false
ns.AuctionView.Show=function(prepare) prepare();opened=true;return true end
rendered["Check auctions"]()
assert(opened and rendered.page==oldPage and ns.AuctionView.tab=="Market" and market.SameLink(ns.AuctionView.market[1].link,link))
assert(not ns.Auction.search,"Reviewing prices must not initiate a search")
-- Capture the state notification without constructing unrelated play windows.
local signals,notified=ns.signals.STATE_CHANGED,false
ns.signals.STATE_CHANGED={function() notified=true end}
rendered.Track();ns.signals.STATE_CHANGED=signals
assert(notified);drain();rendered.open("active");drain()
assert(listHas("Market helm").link==link and lineHas("Exact AH buyout"))
assert(ns.char.farming[id].link==link)
local trackedList=rendered.list
ns.Emit("ITEM_DATA_READY",{[950010]=true});drain()
assert(rendered.list==trackedList,"Unrelated items repainted tracked gear")
ns.char.farming[950010]={source="Fixture"}
M.OpenTrackedGear(950010);drain()
assert(E.selected==950010 and lineHas("Waiting for readable item"))
lateStats=true
points["item:950010"]=150
ns.API.ItemLoaded(950010,true)
ns.Emit("ITEM_DATA_READY",{[950010]=true});drain()
assert(E.selected==950010 and lineHas("+50.0%"),"A tracked item did not pick up late stats")
ns.char.farming[950010]=nil
lateStats=false
M.OpenTrackedGear(id);drain()
market.Record(key,{},true,false,link,false,true);drain()
assert(not lineHas("Exact AH buyout") and lineHas("No buyouts"))
local delayed=make(950032,"Delayed journal helm","INVTYPE_HEAD",118,"dungeon")
cold[950032]="empty"
M.OpenGearCandidate(nil,950032,delayed)
local inspectionRenders=pageRenders
drain()
assert(pageRenders==inspectionRenders,"A delayed slot lookup rebuilt the page")
assert(E.selected==950032 and listHas("Delayed journal helm") and lineHas("+18.0%"))
C_Item.GetItemStats=fakeStats
-- Run production source traversal with a small deterministic native item
-- fixture. No dungeon/drop association is supplied by the fixture.
for key,values in pairs(realData) do
    if key=="entries" then ns.Journal.Entries=values
    elseif key=="get" then ns.Journal.Get=values
    else ns.Data[key]=values end
end
S.class="PALADIN";S.level=60;S.classID=2;T.totals={0,0,51};T.revision=T.revision+1
ns.char.equipmentSpec=nil
local firstRaid
for _,boss in ipairs(raid.encounters) do if #boss.loot>0 then firstRaid=boss.loot[1].id;break end end
assert(firstRaid)
make(firstRaid,"Raid fixture","INVTYPE_HEAD",140)
make(270227,"Dungeon fixture","INVTYPE_HEAD",120)
make(275609,"Crafted fixture","INVTYPE_FEET",120)
make(287034,"World fixture","INVTYPE_HEAD",120)
local instant=C_Item.GetItemInfoInstant
C_Item.GetItemInfoInstant=function(key)
    if items[key] then return instant(key) end
    return key,nil,nil,"INVTYPE_NON_EQUIP"
end
-- Leave during production traversal, then return and resume the same scan.
rendered.open("prebis");E.Start()
local inProgress=E.job
local firstCount=inProgress.checked
assert(inProgress.running and firstCount>0)
T.revision=T.revision+1;M.Render()
assert(E.job==inProgress and E.job.checked==firstCount)
click("slots")
assert(inProgress.suspended and inProgress.running and not inProgress.interrupted)
rendered.open("prebis")
assert(E.job==inProgress and E.job.checked==firstCount)
drain()
assert(E.job==inProgress and not E.job.running and not E.job.suspended)
assert(E.job.checked>3000 and E.job.byID[270227].boss=="Faldrim Anvilmar")
assert(E.job.byID[275609].recipeSpell==1297125 and E.job.byID[287034].sourceKind=="world")
assert(not E.job.byID[firstRaid])
click("bis")
assert(E.job.byID[firstRaid] and E.job.byID[firstRaid].sourceKind=="raid")
local complete=E.job
T.actual={["3:1"]=1};T.revision=T.revision+1
M.Render();drain()
assert(E.job~=complete,"different ranks in the same tree need a rescan")
local reranked=E.job
S.inventoryRevision=(S.inventoryRevision or 0)+1;M.Render();drain()
assert(E.job~=reranked,"changed equipment needs a rescan")
local updated=E.job
rendered.Refresh();drain()
assert(E.job~=updated,"explicit refresh must always start a new search")
print("Equipment UI - 27 detected trees, 28 manual choices, native stat fixtures, tracked BoE lots, live catalog traversal, ordered retries")
