local now,realm,build=10000,"realm",71427
local events={}
function GetServerTime() return now end
function GetRealmName() return realm end
local ns={db={},Data={},State={faction="Alliance"},API={Client=function() return {build=build,supported=true} end},
 Safe=function(v,d) if v~=nil then return v else return d end end,Copy=function(t) return t end,
 On=function(k,f) events[k]=f end,After=function(_,f) f() end}
for _,name in ipairs({"Core/Forever","Systems/Market","Systems/Auction"}) do
 assert(loadfile("ToonKit/"..name..".lua"))("ToonKit",ns)
end
local M=ns.Market
local k={itemID=17}
local function price(n,full) return M.Record(k,n and {{unitPrice=n}} or {},full,true) end
price(98,true)
now=10005
local sample=price(100,true)
now=10010
for i=1,25 do price(70+i,false) end
local value,why,delta,stamp=M.Quote(k)
assert(value==100 and delta==2,"a partial scan evicted the complete price")
assert(stamp==10005 and sample.time==10005)
assert(M.MaterialCost({[17]=3})==300)
assert(M.BagPrice({id=17})==sample)
assert(not M.Quote({itemID=17,itemSuffix=2}))
realm="other";assert(not M.Quote(k));realm="realm"
ns.State.faction="Horde";assert(not M.Quote(k));ns.State.faction="Alliance"
build=71428;assert(not M.Quote(k));price(30,true);build=71427
assert(M.Quote(k)==100)
now=13606;assert(not M.Quote(k))
now=15000;price(200,true);price(nil,true);price(111,false)
local v,reason=M.Quote(k);assert(not v and reason=="No buyouts")
assert(not M.MaterialCost({[17]=1}))
local a,b="|Hitem:21:1|h[A]|h","|Hitem:21:2|h[B]|h"
local key={itemID=21,itemLevel=10}
M.Record(key,{{unitPrice=80}},true,false,a,false,true)
M.Record(key,{{unitPrice=50}},false,false,a,false,true)
M.Record(key,{{unitPrice=40}},true,false,b,false,true)
assert(M.Quote(key,a)==80 and M.Quote(key,b)==40)
assert(not M.Quote({itemID=22},a))
assert(not M.Quote({itemID=21,itemLevel=11},a))
M.Record(key,{},true,false,a,false,true)
assert(not M.Quote(key,a) and M.Quote(key,b)==40)
assert(M.BagPrice({id=21,link=a}).lowest==nil)

-- Exercise the native event path, including complete/browse page separation.
local result,full,prices,batch={},false,{},nil
C_Timer={After=function()end}
function GetTime() return now end
function InCombatLockdown() return false end
ns.Gold={Format=tostring}
ns.Message=function(text)ns.last=text end
ns.State.bags={}
for i=1,103 do ns.State.bags[i]={id=100+i,link="|Hitem:"..(100+i).."|h[x]|h",bag=0,slot=i} end
Enum={AuctionHouseSortOrder={Price=0}}
ItemLocation={CreateFromBagAndSlot=function(_,_,slot)return slot end}
C_AuctionHouse={SendSearchQuery=function()end,SearchForItemKeys=function(keys)batch=keys end}
ns.API.Call=function(_,name,a,b)
    if name=="GetContainerItemInfo" then return {hyperlink=ns.State.bags[b].link} end
    if name=="GetItemKeyFromItem" then return {itemID=ns.State.bags[a].id} end
    if name=="GetNumCommoditySearchResults" then return #prices end
    if name=="GetCommoditySearchResultInfo" then return prices[b] end
    if name=="GetBrowseResults" then return result end
    if name=="HasFullBrowseResults" or name=="HasFullCommoditySearchResults" then return full end
    if name=="IsThrottledMessageSystemReady" then return true end
    if name=="GetItemKeyInfo" then return {isCommodity=true} end
end
local A=ns.Auction
events.AUCTION_HOUSE_SHOW()
A.LookupBags();assert(#batch==100)
result={{itemKey=batch[1],minPrice=42}}
events.AUCTION_HOUSE_BROWSE_RESULTS_UPDATED()
A.LookupBags();assert(A.bagBrowse and not A.nextKey)
result={};full=true;events.AUCTION_HOUSE_BROWSE_RESULTS_UPDATED()
assert(A.nextKey==101 and ns.last:find("0 priced"),ns.last)
A.LookupBags();assert(#batch==3 and batch[1].itemID==201)
events.AUCTION_HOUSE_BROWSE_RESULTS_ADDED();assert(A.nextKey==1)
local function query() A.LookupBagItem(ns.State.bags[1]) end
local function update() events.COMMODITY_SEARCH_RESULTS_UPDATED(101) end
query();prices={{unitPrice=350}};update()
local commodity={itemID=101}
assert(M.Quote(commodity)==350)
now=now+1;update();assert(select(4,M.Quote(commodity))==now-1)
query();full=false;prices={{unitPrice=10}};update()
assert(M.Quote(commodity)==350)
full=true;prices={};update()
assert(select(2,M.Quote(commodity))=="No buyouts")
query();prices={{unitPrice=12}};ns.State.faction="Horde";update()
assert(not M.Quote(commodity))
