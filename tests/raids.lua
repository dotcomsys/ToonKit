-- All examples use synthetic drops, the real Forever encounter catalog
-- and the addon's normal TOC. Nothing should mutate the source tables.
local ns=dofile("tests/load.lua")
local D,M=ns.Journal,ns.Main
local raid=assert(D.Get("the-barrow-deeps"))
local byEvent,position={},{}
for i,b in ipairs(raid.encounters) do byEvent[b.eventID],position[b.eventID]=b,i end
local pair,song,sonya=byEvent[3485],byEvent[3487],byEvent[3490]
assert(pair.name=="Ravus and Darlissa" and pair.eventName=="Torment of the Sayaad")
local build,instance,kind,combat="71427",3052,"raid",false
local timers,buttonText={},{}
function GetInstanceInfo() return "Synthetic",kind,nil,nil,nil,nil,nil,instance end
function GetBuildInfo() return "1.60.1",build,nil,16001 end
function InCombatLockdown() return combat end
function ns.After(name,fn) timers[name]=fn end
function ns.Emit() end
function ns.Message(s) buttonText.message=s end
function M.OpenPage(_,fn) fn() end
function ns.Forever.Item(id) return {name="Example "..id} end

-- Click-through uses the event alias and current boss order.
M.OpenRaid(raid,{id=900100,boss="Torment of the Sayaad"})
assert(M.raidBoss==position[3485])
M.OpenRaid(raid,{id=900101,boss="Del'lynar Songwood",eventID=3485})
assert(M.raidBoss==position[3485] and M.raidItem==900100 and buttonText.message)
for _,b in ipairs({pair,song,sonya}) do
    assert(D.CurrentRaidIdentity(raid,b) and #b.loot==0)
    assert(#D.RaidEvidence(raid,b,true)==0)
end
assert(not D.CanCheckRaidLoot(raid,pair))
assert(not D.CheckRaidLoot(raid,pair))
D.RecordLoot(3487,900100,"currency:900100",1)
D.RecordLoot(3487,900100,"item:900101",1)
D.RecordLoot(3487,900100,"item:900100",1.5)
D.RecordLoot(3487,900100,"item:900100",math.huge)
D.RecordLoot(3487,900100,nil,1)
instance=2981
D.RecordLoot(3487,900100,"item:900100",1)
instance=3052
D.RecordLoot(3488,900100,"item:900100",1)
assert(ns.char.encounters[3488] and not byEvent[3488])
kind="party"
D.RecordLoot(3487,900100,"item:900100",1)
kind="raid"
assert(#D.ObservedRaidDrops(raid,song,true)==0)
D.RecordLoot(3487,900101,"|cffffffff|Hitem:900101:0|h[Example]|h|r",1)
D.RecordLoot(3487,900101,"item:900101:1",1)
assert(#D.ObservedRaidDrops(raid,song,true)==1)
assert(#D.ObservedRaidDrops(raid,pair,true)==0)
assert(#D.ObservedRaidDrops(raid,sonya,true)==0)
assert(#D.ObservedRaidDrops(D.Get("hyjal-summit"),song,true)==0)
local linked=D.ObservedRaidDrops(raid,song)[1]
assert(linked.referenceOnly and not linked.actionable and not linked.sourceKnown and linked.groupDrop)
ns.db.characters.unrelated={encounters={[3487]={loot={
    {id=900110,observedBuild=71346,foreverRaid=3052,count=1,link="item:900110"},
    {id=900111,observedBuild=71427,foreverRaid=3052,count=1,link="item:900111"},
    {id=900112,observedBuild=71427,foreverRaid=3052,count=1,link="item:900113"},
    {id=900113,observedBuild=71427,foreverRaid=2981,count=1,link="item:900113"},
}}}}
assert(#D.ObservedRaidDrops(raid,song,true)==2)
assert(D.SearchMatch(raid,"900111").boss==position[3487])
build="71346"
assert(#D.RaidEvidence(raid,song,true)==0)
build="71427"

-- Synthetic native IDs deliberately differ from the encounter event IDs.
local journal,selectedBoss,selectedInstance,difficulty=510,0,0,1
local gameID,eventID=3052,3485
function EJ_GetEncounterInfoByIndex(i,id)
    if i==1 and id==journal then
        return "Torment of the Sayaad",nil,910,nil,nil,journal,eventID,gameID
    end
end
function EJ_SelectInstance(id) selectedInstance=id end
function EJ_SelectEncounter(id) selectedBoss=id end
function EJ_GetDifficulty() return difficulty end
local loot={
    {{encounterID=3485,itemID=900201}},
    {{encounterID=901,itemID=900202},{encounterID=910,itemID=900202,link="item:900202"}},
    {{encounterID=910,itemID=900203,link="item:900210"}},
    {{itemID=900204}},
    {{encounterID=910,itemID=900202}},
    {{encounterID=910,itemID=900205,displaySeasonID=3}},
}
function EJ_GetNumLoot() return #loot end
function EJ_GetNumEncountersForLootByIndex(i) return #loot[i] end
C_EncounterJournal={
    GetInstanceForGameMap=function(id) if id==3052 then return journal end end,
    GetLootInfoByIndex=function(i,sub) return loot[i][sub or 1] end,
}
combat=true
assert(not D.CheckRaidLoot(raid,pair))
combat=false
EncounterJournal={IsShown=function() return true end}
assert(not D.CheckRaidLoot(raid,pair))
EncounterJournal=nil
assert(not D.CheckRaidLoot(raid,song))
gameID=2981;assert(not D.CheckRaidLoot(raid,pair));gameID=3052
assert(selectedBoss==0 and selectedInstance==0)
local scan=assert(D.CheckRaidLoot(raid,pair))
assert(selectedInstance==journal and selectedBoss==910)
assert(scan.count==1 and scan.items[900202])
assert(#D.ObservedRaidDrops(raid,pair,true)==0)
assert(D.RaidEvidence(raid,pair)[1].nativeJournal)
loot[7]={{encounterID=910,itemID=900206}}
timers["raidJournal:3485"]()
assert(scan.count==2)
D.RecordLoot(3485,900202,"item:900202",1)
local items=D.RaidEvidence(raid,pair)
assert(#items==2 and items[1].groupDrop and items[1].nativeJournal)
assert(#D.ObservedRaidDrops(raid,pair)==1 and not D.ObservedRaidDrops(raid,pair)[1].nativeJournal)
assert(#pair.loot==0 and #song.loot==0 and #sonya.loot==0)
local report=D.RaidReport(raid,pair)
assert(report:find("group,71427,3052,3485,900202") and report:find("journal,71427,3052,3485,900206"))
assert(not report:find("unrelated") and not report:find("900111") and not report:find("|Hitem:"))
local lines,shown={},{}
function M.Line(text) lines[text]=true end
function ns.Connected.ItemTiles(rows) for _,row in ipairs(rows) do shown[row.id]=true end end
M.RaidLootEvidence(raid,pair,function(title) lines[title]=true end,900202)
assert(lines["Group drops on this build - 1"] and lines["Client journal - 1"])
assert(shown[900202] and shown[900206] and not shown[900201])
M.RaidLootEvidence(raid,sonya,function() end)
assert(lines["Loot unconfirmed"])
