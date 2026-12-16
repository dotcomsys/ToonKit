-- Drive Equipment through its real tab, picker, slot-card and retry callbacks.
-- IDs, stat scores and native reads are sandbox fixtures, never live data.
local ns=dofile("tests/load.lua")
local M,U,C,E,S=ns.Main,ns.UI,ns.Connected,ns.EquipmentView,ns.State
local T,G,A=ns.Talents,ns.Gear,ns.SpecItemAdvice
local rendered,queue,now={}, {},0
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
U.Button=function(_,title,w,run)rendered[title]=run;return CreateFrame()end
U.Tooltip=function(b,title,notes,link)b.notes=notes;b.link=link end
U.Placeholder=noop
C.Pane=function()return {scroll=CreateFrame()}end
C.Read=function(_,run)run()end
C.ScrollJournalList=function(_,items,id,select)rendered.list=items;rendered.choose=select end
C.ItemTiles=noop
C.Footer=noop
M.Line=function(text)rendered.lines[#rendered.lines+1]=text end
M.Heading=M.Line;M.Editing=noop;M.Action=noop
M.width=1160;M.scroll={GetHeight=function()return 684 end}
M.tab="Character";M.sub="Equipment"
M.Render=function()
    rendered={pickers={},cards={},lines={}};M.y=-8;M.body={}
    M.Equipment()
end
M.OpenPage=function(_,apply)apply();M.Render()end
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
        return info.name,info.link,3,60,info.required,"Armor","Armor",1,info.equip,info.icon,0,4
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
click("prebis")
assert(not E.slot and #rendered.cards==18)
assert(attempts[950003]==2 and attempts[950005]==2)
assert(not next(E.job.unknownSlots) and not next(E.job.pending))
assert(E.targets[1]==950003 and not E.job.byID[950004] and not E.job.byID[950016])
assert(E.targets[11]==950005 and E.targets[12]==950005)
assert(card(11).labels[1].text:find("+20.0%",1,true))
assert(card(12).labels[1].text:find("-20.0%",1,true))
assert(E.job.unavailable[950010] and E.job.byID[950010].comparisonKind=="pending")
local scanned=E.job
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
pick("Show upgrade type","upgrade")
assert(not rendered.list)
pick("Choose an Equipment build","Retribution")
assert(E.job.profile.manual and listHas("Dungeon helm"))
T.GearTree=gearTree;T.Definitions=definitions;T.available=true
pick("Choose an Equipment build","auto")
local old=E.job
T.totals={36,0,0};T.revision=T.revision+1
M.Render();drain()
assert(old~=E.job and E.job.profile.gearSpec=="Holy")
-- A delayed failure retries a bounded number of times. Late success is
-- consumed without another tab switch. A subsequent manual retry works too.
make(950020,"Cold helm","INVTYPE_HEAD",125,"vendor")
cold[950020]="never"
click("prebis")
assert(attempts[950020]==3 and E.job.unavailable[950020] and E.targets[1]==950003)
cold[950020]=nil
ns.API.ItemLoaded(950020,true)
ns.Emit("ITEM_DATA_READY",{[950020]=true});drain()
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
click("prebis")
assert(E.job.checked>3000 and E.job.byID[270227].boss=="Faldrim Anvilmar")
assert(E.job.byID[275609].recipeSpell==1297125 and E.job.byID[287034].sourceKind=="world")
assert(not E.job.byID[firstRaid])
click("bis")
assert(E.job.byID[firstRaid] and E.job.byID[firstRaid].sourceKind=="raid")
print("Equipment UI - 27 detected trees, 28 manual choices, live catalog traversal, ordered retries")
