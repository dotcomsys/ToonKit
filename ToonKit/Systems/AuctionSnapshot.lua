local addonName, ns = ...
local A,M=ns.Auction,ns.Market
-- Keep a single lightweight set of observed lows separate from exact
-- searches and their depth. A snapshot can never certify a purchase.
local cooldown=15*60
local visit=0
local opening="Waiting for the auction house."
local disabled="Automatic auction scans disabled."
local unavailable="Full scan unavailable. Auction replication is not ready. Search items at the auction house to save their prices."
local function current(job)
    return A.snapshotJob==job and A.open and job.visit==visit
        and M.Scope()==job.scope and ns.Forever.BuildMatches(job)
end
local function stop(job,reason,quiet)
    if A.snapshotJob~=job then return end
    A.snapshotJob=nil
    A.snapshotStatus=reason
    if reason and not quiet then ns.Message(reason) end
end
local function remember(job,index)
    local _,_,count,_,_,_,_,_,_,buyout,_,_,_,_,_,status,id=C_AuctionHouse.GetReplicateItemInfo(index)
    id,count,buyout,status=ns.Safe(id),ns.Safe(count),ns.Safe(buyout),ns.Safe(status)
    if type(id)~="number" or id<=0 or id>=math.huge or id~=math.floor(id)
        or type(count)~="number" or count<1 or count>2147483647 or count~=math.floor(count)
        or type(buyout)~="number" or buyout<=0 or buyout>1000000000000 or buyout~=math.floor(buyout)
        or status~=0 then return end
    local kind=job.kinds[id]
    if kind==nil then
        local key={itemID=id,itemLevel=0,itemSuffix=0,battlePetSpeciesID=0}
        local info=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyInfo",key,false))
        kind=type(info)=="table" and ns.Safe(info.isCommodity)==true
        job.kinds[id]=kind
    end
    local key=id
    if not kind then
        -- A missing link must not collapse equipment suffixes, bonuses or pets.
        local link=ns.Safe(ns.API.Call("C_AuctionHouse","GetReplicateItemLink",index))
        key=M.LinkIdentity(link)
        if not key or tonumber(key:match("^link:item:(%d+)"))~=id then return end
    end
    local unit=buyout/count
    local old=job.lows[key]
    if not old then job.keys=job.keys+1 end
    if not old or old>unit then job.lows[key]=unit end
end
local function readBatch(job)
    if not current(job) then return stop(job,"Auction scan interrupted by a market change.",true) end
    if InCombatLockdown() then return stop(job,"Auction scan interrupted by combat.",true) end
    if not C_AuctionHouse or type(C_AuctionHouse.GetReplicateItemInfo)~="function" then return stop(job,unavailable,true) end
    local count=ns.Safe(ns.API.Call("C_AuctionHouse","GetNumReplicateItems"))
    if count~=job.count then
        if type(count)~="number" or count<job.count or count>2000000 or count~=math.floor(count) then
            return stop(job,"Auction list changed. Previous prices kept.")
        end
        job.count=count
    end
    local limit=math.min(job.count,job.index+900)
    local start=debugprofilestop and debugprofilestop()
    while job.index<limit do
        remember(job,job.index)
        job.index=job.index+1
        if start and job.index%64==0 and debugprofilestop()-start>=2 then break end
    end
    if job.index<job.count then
        C_Timer.After(0,function() ns.Invoke("auctionSnapshot",readBatch,job) end)
        return
    end
    if job.keys==0 then return stop(job,"No readable auction buyouts returned. Previous prices kept.") end
    ns.db.marketSnapshots=ns.db.marketSnapshots or {}
    ns.db.marketSnapshots[job.scope]={time=job.time,build=job.build,lows=job.lows,keys=job.keys}
    stop(job)
    ns.Emit("MARKET_UPDATED")
    ns.Message(("Saved %d auction prices for item tooltips."):format(job.keys))
end
local registered=ns.On("REPLICATE_ITEM_LIST_UPDATE",function()
    local job=A.snapshotJob
    if not job or job.reading then return end
    if not current(job) then return stop(job,"Auction scan interrupted by a market change.",true) end
    local count=ns.Safe(ns.API.Call("C_AuctionHouse","GetNumReplicateItems"))
    if type(count)~="number" or count<=0 or count>2000000 or count~=math.floor(count) then return end
    job.reading=true;job.count=count
    C_Timer.After(.5,function() ns.Invoke("auctionSnapshot",readBatch,job) end)
end)
local function capable()
    return registered and C_AuctionHouse and type(C_AuctionHouse.ReplicateItems)=="function"
        and type(C_AuctionHouse.GetReplicateItemInfo)=="function"
        and type(C_AuctionHouse.GetNumReplicateItems)=="function" and C_Timer and type(C_Timer.After)=="function"
end
function A.ScanPrices(automatic)
    local function explain(message,retry)
        if not A.snapshotJob then A.snapshotStatus=message end
        if not automatic then ns.Message(message) end
        return retry
    end
    if automatic and ns.db.settings.auctionAutoScan==false then return explain(disabled) end
    if not A.open or InCombatLockdown() then return explain("Open the auction house outside combat.") end
    if not capable() then return explain(unavailable,"waiting") end
    if A.snapshotJob then return explain("Auction price refresh already in progress.") end
    local client,now,realm=ns.API.Client(),ns.Safe(GetServerTime()),ns.Safe(GetRealmName())
    if not client.supported or not client.build or not ns.State.faction or type(realm)~="string" or realm==""
        or type(now)~="number" or now<=0 then return explain("Waiting for your auction market.","waiting") end
    local scope=M.Scope()
    local last=ns.db.lastMarketRequest and ns.db.lastMarketRequest[scope]
    if type(last)=="number" and now>=last and now-last<cooldown then
        return explain(("Next auction scan in %d min. You can search a specific item now."):format(math.ceil((cooldown-now+last)/60)))
    end
    if ns.Safe(ns.API.Call("C_AuctionHouse","IsThrottledMessageSystemReady"))~=true
        or A.bagBrowse or A.browse or A.search and GetTime()-A.search.time<30 then
        return explain("Auction house busy. Try again in a moment.","busy")
    end
    -- A manual submission supersedes a pending automatic check, even if
    -- the client rejects it before a cooldown can be recorded.
    if not automatic then visit=visit+1 end
    local job={scope=scope,visit=visit,build=client.build,time=now,index=0,keys=0,lows={},kinds={}}
    A.snapshotJob=job
    A.snapshotStatus=nil
    local ok,result=pcall(C_AuctionHouse.ReplicateItems)
    if not ok or ns.Safe(result)==false then return stop(job,"Market refresh unavailable. Check individual items at the auctioneer.",automatic) end
    ns.db.lastMarketRequest=ns.db.lastMarketRequest or {}
    ns.db.lastMarketRequest[scope]=now
    ns.Message("Refreshing auction prices. Keep the auction house open until the scan finishes.")
    C_Timer.After(90,function()
        if A.snapshotJob==job then stop(job,"Auction refresh timed out. Previous prices kept.") end
    end)
end
ns.On("AUCTION_HOUSE_SHOW",function()
    if A.snapshotJob then
        if current(A.snapshotJob) then return end
        stop(A.snapshotJob,"Auction scan interrupted by a market change.",true)
    end
    visit=visit+1
    local session=visit
    if not registered or not C_Timer or type(C_Timer.After)~="function" then A.snapshotStatus=unavailable;return end
    A.snapshotStatus=opening
    local attempts=0
    -- Auction functions and realm data can arrive after the window opens.
    -- Retry readiness only. Never repeat a submitted or rejected request.
    local function refresh()
        if session~=visit or not A.open or not ns.db or A.snapshotJob then return end
        attempts=attempts+1
        local retry=A.ScanPrices(true)
        if (retry=="busy" or retry=="waiting") and attempts<6 and C_Timer and type(C_Timer.After)=="function" then
            C_Timer.After(3,refresh)
        end
    end
    C_Timer.After(2,refresh)
end)
local function cancel()
    visit=visit+1
    if A.snapshotJob or A.snapshotStatus==opening then A.snapshotStatus="Auction scan interrupted when leaving the auction house." end
    A.snapshotJob=nil
end
ns.On("AUCTION_HOUSE_CLOSED",cancel)
ns.On("PLAYER_LEAVING_WORLD",cancel)
