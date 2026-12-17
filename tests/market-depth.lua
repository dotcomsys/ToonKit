local ns=dofile("tests/load.lua")
local M=ns.Market
local now,realm,shift=10000,"Realm",false
function GetServerTime() return now end
function GetRealmName() return realm end
function IsShiftKeyDown() return shift end
ns.State.faction="Alliance"
ns.After=function(_,fn) fn() end
ns.Gold.Format=tostring
local key={itemID=600}
local stack={id=600,link="|Hitem:600|h[Ore]|h",count=20,info={reagent=true,sellPriceKnown=true,sellPrice=12}}
local lines={}
local tip={AddLine=function(_,line) lines[#lines+1]=line end}
local function render(item)
    lines={};tip.tkMarketPrice=nil
    M.AppendBagPrice(tip,item)
    local count=#lines
    M.AppendBagPrice(tip,item)
    assert(#lines==count,"duplicate native tooltip and bag prices")
    return table.concat(lines,"\n")
end
local function record(tiers,complete) return M.Record(key,tiers,complete,true) end
record({{unitPrice=1000,quantity=99},{unitPrice=100,quantity=1}},true)
local n,why=M.PurchaseCost(key,nil,20)
assert(n==19100 and not why and M.MaterialCost({[600]=20})==19100)
assert(not M.PurchaseCost(key,nil,101))
local text=render(stack)
assert(text:find("100 each") and text:find("19100 for 20") and text:find("Vendor") and not text:find("2000 for"),text)
shift=true
assert(render(stack):find("100 listed"))
assert(render({id=600,bound=true})=="")
local gear={itemID=400,itemLevel=36,itemSuffix=-2}
local link="|Hitem:400:0:0:0:0:0:-2|h[Waist]|h"
M.Record(gear,{{unitPrice=100,quantity=4,buyout=400},{unitPrice=110,quantity=3,buyout=330},
    {unitPrice=112,quantity=3,buyout=336}},true,false,link,false,true)
local cost,reason,count=M.PurchaseCost(gear,link,6)
assert(cost==666 and not reason and count==6)
cost,reason,count=M.PurchaseCost(gear,link,1)
assert(cost==330 and count==3 and not reason)
assert(not M.PurchaseCost(gear,link:gsub("%-2","-3"),1))
assert(not M.PurchaseCost({itemID=400,itemLevel=36,itemSuffix=2},link,1))
now=now+50;record({},true)
assert(not M.Quote(key))
now=now+3601
record({{unitPrice=23,quantity=2}},false)
assert(render(stack):find("23 each") and render(stack):find("partial"))
assert(not M.MaterialCost({[600]=1}))
now=now+1;record({{unitPrice=81}},true)
local total,missing,estimated=M.MaterialCost({[600]=15})
assert(total==1215 and not missing and estimated)
realm="Other";assert(not M.Quote(key))
Auctionator={API={v1={GetAuctionPriceByItemLink=function() return 13 end}}}
assert(render(stack):find("market unverified") and not M.Quote(key))
Auctionator=nil
realm="Realm";now=now+1
record({{unitPrice=25,quantity=7}},true)
ns.GearRequirements.CraftOutputs=function(id) if id==700 then return {[1]={fixed={[600]=3},yield=1}} end end
M.Record({itemID=700},{{unitPrice=120,quantity=2}},true,true)
local materials,margin=M.CraftPreview(700)
assert(materials==75 and margin==45)
-- Native bank tooltip, including suppressed soulbound items.
local bound=false
GameTooltip=tip
tip.GetOwner=function()return {GetBagID=function()return 13 end,GetID=function()return 2 end} end
ItemLocation={CreateFromBagAndSlot=function() return 1 end}
C_Container={GetContainerItemInfo=function()return {itemID=600,stackCount=3,isBound=bound,hyperlink=stack.link} end}
lines={};tip.tkMarketPrice=nil;shift=false
M.NativeHover(tip,{id=600})
assert(lines[1]:find("75 for 3"),lines[1])
lines={};tip.tkMarketPrice=nil;bound=true
M.NativeHover(tip,{id=600})
assert(#lines==0)
tip.GetOwner=nil
C_Item={GetItemLocation=function(guid) assert(guid=="own");return {} end,GetItemID=function()return 600 end,
    GetStackCount=function()return 4 end,IsBound=function()return bound end}
M.NativeHover(tip,{id=600,guid="own"})
assert(#lines==0)
bound=false;M.NativeHover(tip,{id=600,guid="own"})
assert(lines[1]:find("100 for 4"))
ns.db.settings.auctionHover=false;assert(render(stack)=="")
shift=true;assert(render(stack):find("25 each"))
print("Tiered commodities, whole-lot buyouts, suffixes, native bank hovers, partial recovery and crafting costs passed")
