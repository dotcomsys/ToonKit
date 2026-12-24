-- Simulate redundant item replies during an Equipment search. The API must
-- still publish completions, but only real inventory changes reset the scan.
local ns=dofile("tests/load.lua")
local S=ns.State
S.level,S.class,S.classID=47,"PALADIN",2
local timers={}
C_Timer={After=function(_,callback) timers[#timers+1]=callback end}
local function event(name,...)
    for _,handler in ipairs(assert(ns.events[name])) do handler(...) end
end
local function drain()
    for _=1,20 do
        if #timers==0 then
            for name,message in pairs(ns.errors) do error(name.." "..message) end
            return
        end
        local pending=timers;timers={}
        for _,callback in ipairs(pending) do callback() end
    end
    error("Inventory refresh loop")
end
local head,bag=991011,991012
local worn="item:"..head
local carried={itemID=bag,hyperlink="item:"..bag,stackCount=1,isBound=false}
local required,level,questID,setID=42,44,900,nil
local cold=false
ItemLocation={CreateFromEquipmentSlot=function(_,slot) return slot end}
C_Item={
    DoesItemExist=function(slot) return slot==1 end,
    GetItemID=function() return head end,
    GetItemLink=function() return worn end,
    GetItemIcon=function() return 15 end,
    GetItemInfo=function(link)
        if cold and link==carried.hyperlink then return end
        return "Fixture",link,3,44,required,"Armor","Plate",1,"INVTYPE_HEAD",15,20,4,4,1,0,setID,false
    end,
    GetDetailedItemLevelInfo=function() return level end,
}
NUM_BAG_SLOTS=0
C_Container={
    GetContainerNumSlots=function() return 1 end,
    GetContainerNumFreeSlots=function() return 0 end,
    GetContainerItemInfo=function() return carried end,
    GetContainerItemQuestInfo=function() return {questID=questID,isQuestItem=true} end,
}
-- Isolate the inventory producer from unrelated UI, routing and quest work.
ns.Journey.Advance=function() end
ns.signals.STATE_CHANGED={}
local changes,ready=0,{}
ns.Listen("STATE_CHANGED",function(kind) if ns.Changed(kind,"inventory") then changes=changes+1 end end)
ns.Listen("ITEM_DATA_READY",function(ids) for id in pairs(ids) do ready[id]=(ready[id] or 0)+1 end end)
local function loaded(id,changed)
    local before=S.inventoryRevision
    event("ITEM_DATA_LOAD_RESULT",id,true);drain()
    assert(S.inventoryRevision==before+(changed and 1 or 0) and changes==S.inventoryRevision)
end
S.Refresh("inventory");drain()
assert(changes==1 and S.owned[head]==1 and S.owned[bag]==1)
for _=1,3 do loaded(head,false);loaded(bag,false) end
assert(ready[head]==3 and ready[bag]==3 and S.itemRevision==6)
-- Fresh native facts with identical IDs must still reach the UI, including
-- a newly present field, its removal, and a temporarily partial response.
setID=31;loaded(head,true);assert(S.equipment[1].info.setID==31)
setID=nil;loaded(head,true);assert(not S.equipment[1].info.setID)
required=43;loaded(bag,true);assert(S.bags[1].info.required==43)
cold=true;loaded(bag,true);assert(not S.bags[1].info)
cold=false;loaded(bag,true);assert(S.bags[1].info)
level=45;loaded(bag,true);assert(S.bags[1].itemLevel==45)
questID=901;loaded(bag,true);assert(S.bags[1].quest.questID==901)
loaded(bag,false)
local before=S.inventoryRevision
worn=worn..":42";event("PLAYER_EQUIPMENT_CHANGED",1);drain()
assert(S.inventoryRevision==before+1 and S.equipment[1].link==worn)
carried.stackCount=2;event("BAG_UPDATE",0);event("BAG_UPDATE_DELAYED");drain()
assert(S.inventoryRevision==before+2 and S.owned[bag]==2)
carried.isBound=true;loaded(bag,true)
assert(S.bags[1].bound)
carried.itemID=991013;carried.hyperlink="item:"..carried.itemID
event("BAG_UPDATE",0);event("BAG_UPDATE_DELAYED");drain()
assert(S.inventoryRevision==before+4 and not S.owned[bag] and S.owned[carried.itemID]==2)
loaded(bag,false);loaded(carried.itemID,false)
-- A bag consumable changing quantity must update the inventory without
-- discarding a catalog. Removing gear and equipping a new variant still count.
local native=C_Item.GetItemInfo
C_Item.GetItemInfo=function(link)
    if link=="item:991014" then return "Food",link,1,1,1,"Consumable","Food",20,"",17,0,0 end
    return native(link)
end
local revision=S.gearInventoryRevision
carried.itemID=991014;carried.hyperlink="item:991014"
event("BAG_UPDATE",0);event("BAG_UPDATE_DELAYED");drain()
assert(S.gearInventoryRevision>revision)
revision=S.gearInventoryRevision
carried.stackCount=3
event("BAG_UPDATE",0);event("BAG_UPDATE_DELAYED");drain()
assert(S.inventoryRevision>revision and S.gearInventoryRevision==revision and S.owned[991014]==3)
worn=worn..":43";event("PLAYER_EQUIPMENT_CHANGED",1);drain()
assert(S.gearInventoryRevision==S.inventoryRevision)
print("Repeated item loads preserve Equipment scans and publish changed inventory facts")
