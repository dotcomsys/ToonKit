local ns=dofile("tests/load.lua")
local F,D,G,A,I=ns.Forever,ns.Journal,ns.Gear,ns.SpecItemAdvice,ns.ItemComparison
local S=ns.State
S.class="SHAMAN";S.classID=7;S.faction="Alliance";S.level=60;S.raceID=1
S.equipment={};S.owned={}
local done,active={},{}
ns.Journey.QuestDone=function(id)return done[id]end
ns.Journey.OnQuest=function(id)return active[id]end
local quests={}
for _,d in ipairs(ns.Data.dungeons) do
    for _,q in ipairs(d) do
        if q.id>=8948 and q.id<=8950 then
            assert(d.slug=="dire-maul" and not quests[q.id],d.slug)
            quests[q.id]=q
        end
    end
end
local q=assert(quests[8949])
assert(q.choice[1].id==22150 and q.choice[2].id==22149 and not q.rewardLayoutUnknown)
for _,reward in ipairs(q.choice) do
    local source=F.GearSource(F.DungeonReward(q,reward,"dire-maul","choice"))
    assert(source.sourceKnown and source.rewardType=="choice")
    local before=F.Acquisition(source)
    assert(not before.reachable and before.missing and before.missing[1]==8948,before.reason)
    done[8948]=true
    assert(F.CatalogGear(source,60) and F.Acquisition(source).reachable)
    done[8949]=true;assert(not F.Acquisition(source).reachable)
    done[8948]=nil;done[8949]=nil
    active[8949]=true;assert(F.Acquisition(source).reachable);active[8949]=nil
end
local prison=assert(D.Get("alcaz-prison"))
local trash=D.Trash(prison)
local mitre=assert(D.Drops(prison,"287017",trash)[1])
assert(mitre.id==287017 and mitre.trash and mitre.bossKey==nil and mitre.sourceKnown)
assert(not mitre.actionable and not mitre.acquisitionConfirmed)
assert(not F.Acquisition(mitre,47).reachable)
assert(#D.Drops(prison,"287017",prison.encounters[1])==0)
local missing={}
for _,boss in ipairs(D.Get("the-barrow-deeps").encounters) do
    if #boss.loot==0 then missing[boss.id]=true end
end
assert(missing[3487] and missing[3485] and missing[3490])
-- A local event must match its encounter and raid. It never populates
-- another boss or upgrades the published table.
local raid=D.Get("the-barrow-deeps")
local mockRaid=raid.instanceID
function GetInstanceInfo()return "Mock","raid",nil,nil,nil,nil,nil,mockRaid end
ns.After=function()end
local boss=raid.encounters[6]
D.RecordLoot(boss.eventID,900001,"item:900001",1)
assert(D.ObservedRaidDrops(raid,boss,true)[1]==900001 and #boss.loot==0)
assert(#D.ObservedRaidDrops(raid,raid.encounters[7],true)==0)
mockRaid=1;D.RecordLoot(boss.eventID,900002,"item:900002",1)
assert(#D.ObservedRaidDrops(raid,boss,true)==1)
-- Synthetic stat weights and exact variants. Use the actual slot reducer,
-- eligibility gates, denominator, classification and UI presentation.
local profile={role="healer",valid=true,name="Fixture",withoutModels=true,schools={}}
local records,points={},{}
local function make(id,value,equip,slot)
    local info={link="item:"..id,name="Sample",equip=equip,required=32,classID=equip=="INVTYPE_2HWEAPON" and 2 or 4,quality=3}
    records[id]=info;records[info.link]=info;points[info.link]=value
    if slot then S.equipment[slot]={id=id,link=info.link,info=info} end
    return info
end
ns.API.Item=function(key)return records[key]end
ns.API.ItemEligibility=function()return true end
ns.API.Call=function(_,method,key) if method=="GetItemStats" and points[key] then return {} end end
G.ItemClassRaceAllowed=function()return true end
G.RoleKnown=function()return true end
G.LighterArmorPreference=function()end
G.Weights=function()return {}end
G.Evaluate=function(link)
    local value=link and points[link] or 0
    if link and not points[link] then return end
    return {score=value,stats={},notes={},effect=true}
end
local unknown=false
A.Effects=function()return {stat=0,healing=0,damage=0,mana=0,schools={},unknown=unknown and {"missing"} or {},scaling={}} end
A.SetDelta=function()return {points=0,schools={},unknown={}} end
local function compare(id,slot)return I.Compare(id,nil,slot,profile)end
assert(compare(500).kind=="pending")
make(500,120,"INVTYPE_FINGER")
make(501,100,"INVTYPE_FINGER",11)
make(502,150,"INVTYPE_FINGER",12)
local r=compare(500)
assert(r.slot==11 and r.percent=="+20.0%" and F.Upgrade(r),r.reason or r.text)
assert(compare(500,12).percent=="-20.0%")
points["item:502"]=nil
assert(compare(500).kind=="pending" and compare(500,11).percent=="+20.0%")
points["item:502"]=150
unknown=true;assert(not compare(500).percent and not F.Upgrade(compare(500)));unknown=false
make(503,180,"INVTYPE_2HWEAPON")
make(504,100,"INVTYPE_WEAPON",16)
make(505,50,"INVTYPE_SHIELD",17)
local pair=compare(503)
assert(pair.percent=="+20.0%" and pair.delta==30,pair.reason or pair.text)
points["item:505"]=nil
assert(compare(503).kind=="pending")
local info=make(22149,120,"INVTYPE_FINGER")
local source=F.DungeonReward(q,q.choice[2],"dire-maul","choice")
local text,advice,requirement=I.GearDecision(source,info,11,profile)
assert(requirement:find("Anthion") and not F.Upgrade(advice),text)
assert(F.Upgrade(compare(22149,11)))
