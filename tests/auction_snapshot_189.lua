local ns=dofile("tests/load.lua")
local M,A=ns.Market,ns.Auction
ns.State.faction="Alliance"
local build,now,ready,combat="71542",10000,false,false
function GetBuildInfo() return "1.60.1",build,"",16001 end
function GetServerTime() return now end
function GetTime() return now end
function InCombatLockdown() return combat end
local messages=0
ns.Message=function() messages=messages+1 end
ns.Gold.Format=tostring
local timers={}
C_Timer={After=function(delay,fn) timers[#timers+1]={delay,fn} end}
local function fire(delay)
    for i,t in ipairs(timers) do
        if t[1]==delay then table.remove(timers,i);t[2]();return end
    end
    error("Missing timer "..delay)
end
local function event(name)
    for _,fn in ipairs(ns.events[name] or {}) do fn() end
end
local function diagnostics(fragment)
    for _,line in ipairs(ns.UI.ReviewSummary()) do
        if line:find("AH tooltip scan",1,true) then
            assert(line:find(fragment,1,true),line)
            return line
        end
    end
    error("Missing auction diagnostics")
end
local function noRetry()
    for _,t in ipairs(timers) do assert(t[1]~=3,"Unexpected automatic retry") end
end
local last
GameTooltip={AddLine=function(_,line) last=last..line.."\n" end}
local ore="|Hitem:600|h[Ore]|h"
local gear="|Hitem:400:0:0:0:0:0:-2|h[Boots]|h"
local function hover(link)
    last="";GameTooltip.tkMarketPrice=nil
    M.NativeHover(GameTooltip,{hyperlink=link})
    M.NativeHover(GameTooltip,{hyperlink=link})
    assert(select(2,last:gsub("AH ",""))<=1,last)
    return last
end
local scope=M.Scope()
local key={itemID=600}
local legacy={key=key,time=100,complete=true,commodity=true,lowest=567,build="71427"}
ns.db.market={[scope]={[M.Key(key)]={legacy}}}
assert(hover(ore):find("AH history  567 each") and last:find("old build") and not M.Quote(key))
legacy.build=nil
assert(hover(ore):find("unverified build") and not M.PurchaseCost(key,nil,1))
legacy.commodity=false
assert(not hover(ore):find("567"))
legacy.commodity=true
local calls,count=0,902
C_AuctionHouse={
    IsThrottledMessageSystemReady=function() return ready end,
    ReplicateItems=function() calls=calls+1 end,
    GetNumReplicateItems=function() return count end,
    GetItemKeyInfo=function(k) return {isCommodity=k.itemID==600} end,
    GetReplicateItemLink=function(i) if i==1 then return gear end end,
    GetReplicateItemInfo=function(i)
        assert(i>=0 and i<count)
        local id=(i==1 or i==2) and 400 or 600
        local qty=i==0 and 10 or 1
        local price=({[0]=3900,[1]=700,[2]=1,[3]=4,[901]=212})[i] or 0
        return nil,nil,qty,nil,nil,nil,nil,nil,nil,price,nil,nil,nil,nil,nil,i==3 and 1 or 0,id
    end,
}
event("AUCTION_HOUSE_SHOW");fire(2)
assert(calls==0)
assert(diagnostics("busy"):find("none saved",1,true) and messages==0)
ready=true;fire(3)
assert(calls==1 and A.snapshotJob)
diagnostics("refreshing")
event("REPLICATE_ITEM_LIST_UPDATE");event("REPLICATE_ITEM_LIST_UPDATE")
fire(.5)
assert(not ns.db.marketSnapshots and A.snapshotJob.index==900)
fire(0)
assert(not A.snapshotJob and ns.db.marketSnapshots[scope].keys==2)
assert(not diagnostics("2 prices"):find("busy"))
assert(hover(ore):find("AH scan  212 each"),last)
assert(hover(gear):find("AH scan  700 each") and not hover((gear:gsub("%-2","-3"))):find("700"))
assert(not M.Quote(key) and not M.PurchaseCost(key,nil,5))
assert(ns.db.market[scope][M.Key(key)][1]==legacy and legacy.lowest==567)
ns.db.settings.auctionHover=false
assert(hover(ore)=="")
ns.db.settings.auctionHover=true
ns.State.faction="Horde"
assert(not hover(ore):find("212"))
ns.State.faction="Alliance"
build="71543"
assert(hover(ore):find("old build 71542") and not M.Quote(key))
build="71542"
event("AUCTION_HOUSE_CLOSED");event("AUCTION_HOUSE_SHOW");fire(2)
assert(calls==1 and not A.snapshotJob)
diagnostics("Next auction scan");noRetry()
now=now+900;combat=true;A.ScanPrices();assert(calls==1)
combat=false
A.ScanPrices();event("REPLICATE_ITEM_LIST_UPDATE");fire(.5)
event("AUCTION_HOUSE_CLOSED");fire(0)
assert(calls==2 and not A.snapshotJob and ns.db.marketSnapshots[scope].time==10000)
assert(diagnostics("interrupted"):find("2 prices",1,true))
now=now+900;ns.db.settings.auctionAutoScan=false
event("AUCTION_HOUSE_SHOW");fire(2);assert(calls==2)
diagnostics("disabled");noRetry()
A.ScanPrices();assert(calls==3)
fire(90);fire(90);fire(90)
assert(not A.snapshotJob and ns.db.marketSnapshots[scope].time==10000)
diagnostics("timed out")
M.Record(key,{{unitPrice=400,quantity=5}},true,true)
assert(hover(ore):find("400 each") and M.PurchaseCost(key,nil,2)==800)
M.Record(key,{},true,true)
assert(hover(ore):find("No buyouts") and not last:find("212") and not last:find("567"))

-- An auction frame can open before the replication functions, market and
-- throttling information are available. Poll readiness without querying items.
ns.db.settings.auctionAutoScan=true
now=now+900
local replicate=C_AuctionHouse.ReplicateItems
C_AuctionHouse.ReplicateItems=nil
local before=messages
event("AUCTION_HOUSE_CLOSED");event("AUCTION_HOUSE_SHOW");fire(2)
diagnostics("Full scan unavailable")
C_AuctionHouse.ReplicateItems=replicate
ns.State.faction=nil;fire(3);diagnostics("Waiting for your auction market")
ns.State.faction="Alliance";ready=false;fire(3);diagnostics("busy")
ready=true;A.search={time=now};fire(3)
assert(calls==3 and messages==before and ns.db.lastMarketRequest[scope]==now-900)
A.search=nil;fire(3)
assert(calls==4 and messages==before+1 and A.snapshotJob);noRetry()
event("REPLICATE_ITEM_LIST_UPDATE")
combat=true;fire(.5);combat=false
assert(not A.snapshotJob and ns.db.marketSnapshots[scope].time==10000)
diagnostics("combat")
fire(90);diagnostics("combat")

-- Six checks at most, with no request or chat spam. Stale callbacks can't
-- start a scan after closing, changing visits, or opting out.
now=now+900;ready=false;before=messages
event("AUCTION_HOUSE_CLOSED");event("AUCTION_HOUSE_SHOW");fire(2)
for i=1,5 do fire(3) end
diagnostics("busy");noRetry()
event("AUCTION_HOUSE_CLOSED");event("AUCTION_HOUSE_SHOW");fire(2)
event("AUCTION_HOUSE_CLOSED");ready=true;fire(3);noRetry()
event("AUCTION_HOUSE_SHOW");event("AUCTION_HOUSE_CLOSED");fire(2)
diagnostics("interrupted");noRetry()
ready=false;event("AUCTION_HOUSE_SHOW");fire(2)
ns.db.settings.auctionAutoScan=false;ready=true;fire(3)
diagnostics("disabled");noRetry()
assert(calls==4 and messages==before)

-- A rejected replication call is terminal for this visit. No retry or
-- cooldown entry, and the previous saved snapshot remains intact.
ns.db.settings.auctionAutoScan=true
C_AuctionHouse.ReplicateItems=function() calls=calls+1;return false end
event("AUCTION_HOUSE_CLOSED");event("AUCTION_HOUSE_SHOW");fire(2)
diagnostics("Market refresh unavailable");noRetry()
assert(calls==5 and not A.snapshotJob and ns.db.lastMarketRequest[scope]==now-900)
-- Manual refresh during an automatic readiness wait owns the request,
-- even when replication is rejected before any data comes back.
ready=false;event("AUCTION_HOUSE_CLOSED");event("AUCTION_HOUSE_SHOW");fire(2)
ready=true;A.ScanPrices();fire(3)
assert(calls==6 and not A.snapshotJob)
diagnostics("Market refresh unavailable");noRetry()
assert(ns.db.marketSnapshots[scope].time==10000 and not ns.db.snapshotStatus)
assert(not next(ns.errors))
print("AH bounded startup retries, diagnostics, interrupted scans, stale build, link variants, tooltip scopes and exact search precedence passed")
