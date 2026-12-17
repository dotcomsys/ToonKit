local addonName, ns = ...
local A={open=false};ns.Auction=A
local function positive(value)
    value=ns.Safe(value)
    return type(value)=="number" and value>0 and value<math.huge and value or nil
end
local function context()
    return ns.Market.Scope()..":"..tostring(ns.API.Client().build)
end
function A.CancelBrowse(reason)
    local job=A.browse
    if not job then return end
    A.browse=nil
    job.feedback(reason or "Browse stopped.",nil,false)
end
-- The optional price panel owns its request only. Closing it cannot cancel
-- native searches, saved-list lookups, or a bag batch. No trade is submitted.
function A.CancelPriceLookup(reason)
    local search=A.search
    if not search or not search.feedback then return end
    -- Price panel edits and dismissal call the no-argument form. Only
    -- a new native query, explicit stop or teardown can replace the journal.
    if not reason and search.journal then return end
    A.search=nil
    if A.dirtySearch==search then A.dirtySearch=nil end
    search.feedback(reason or "Search cancelled.",{},false)
end
local function track(key,sell)
    key=ns.Safe(key)
    if not A.open or type(key)~="table" then return end
    A.CancelPriceLookup("Another auction search started.")
    A.CancelBrowse("Another auction search started.")
    A.bagBrowse=nil
    local id=positive(key.itemID)
    local identity=ns.Market.Key(key)
    A.search=id and identity and {id=id,key=ns.Copy(key),identity=identity,context=context(),time=GetTime(),sell=sell} or nil
end
local function watch(search)
    if not search or not C_Timer then return end
    C_Timer.After(30,function()
        if A.search==search and search.feedback then
            A.CancelPriceLookup("Search timed out. Try again.")
        elseif A.search==search and search.requestedLink then
            ns.Message("No usable AH results returned for "..search.requestedLink..". Try again.")
            A.search=nil
        end
    end)
end
local function install()
    if not C_AuctionHouse or type(hooksecurefunc)~="function" then return end
    A.hooks=A.hooks or {}
    for _,method in ipairs({"SendSearchQuery","SendSellSearchQuery"}) do
        if not A.hooks[method] and type(C_AuctionHouse[method])=="function" then
            local sell=method=="SendSellSearchQuery"
            A.hooks[method]=pcall(hooksecurefunc,C_AuctionHouse,method,function(key) track(key,sell) end)
        end
    end
    for _,method in ipairs({"SendBrowseQuery","SearchForItemKeys"}) do
        if not A.hooks[method] and type(C_AuctionHouse[method])=="function" then
            A.hooks[method]=pcall(hooksecurefunc,C_AuctionHouse,method,function()
                A.CancelPriceLookup("Another auction search started.")
                A.CancelBrowse("Another auction search started.")
                A.search=nil;A.bagBrowse=nil
            end)
        end
    end
end
-- One native request per user click. Advance only on full results,
-- so a throttle, cancellation or timeout never skips a batch.
local function prices(request)
    local count=0
    for _ in pairs(request.priced) do count=count+1 end
    return count
end
local function summary(request,full)
    local count=prices(request)
    local left=request.total-request.last
    return string.format("AH %d-%d of %d: %d priced, %d %s.",request.first,request.last,request.total,count,
        request.last-request.first+1-count,full and "without buyouts" or "unresolved (partial)")..
        (full and left>0 and " Check bag AH prices again for the next batch." or "")
end
function A.LookupBags(feedback)
    if not A.open then ns.Message("Open the auction house to check bag prices.");return end
    if InCombatLockdown() then ns.Message("Check auction prices after combat.");return end
    local sort=Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price
    if sort==nil or not C_AuctionHouse or type(C_AuctionHouse.SearchForItemKeys)~="function"
        or not ItemLocation or type(ItemLocation.CreateFromBagAndSlot)~="function" then
        ns.Message("Bag price search is unavailable on this client.");return
    end
    if ns.Safe(ns.API.Call("C_AuctionHouse","IsThrottledMessageSystemReady"))~=true then
        ns.Message("The auction house is busy. Try again in a moment.");return
    end
    if A.bagBrowse and GetTime()-A.bagBrowse.time<20 then
        ns.Message(summary(A.bagBrowse,false));return
    end
    local keys,items,identities={},{},{}
    for _,item in ipairs(ns.State.bags) do
        if item.id and item.link and not item.bound then
            local live=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",item.bag,item.slot))
            if type(live)=="table" and ns.Safe(live.hyperlink)==item.link and ns.Safe(live.isBound)~=true then
                local location=ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)
                local key=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",location))
                local identity=type(key)=="table" and ns.Safe(key.itemID)==item.id and ns.Market.Key(key)
                if identity and not items[identity] then
                    keys[#keys+1]=key;items[identity]=item.link
                    identities[#identities+1]=identity
                end
            end
        end
    end
    if #keys==0 then ns.Message("No auctionable bag items with a search key were found.");return end
    local signature=context()..";"..table.concat(identities,";")
    local first=signature==A.signature and A.nextKey or 1
    local last=math.min(#keys,first+99)
    local batch,selected,byKey={},{},{}
    for i=first,last do
        batch[#batch+1]=keys[i];selected[identities[i]]=items[identities[i]];byKey[identities[i]]=keys[i]
    end
    local ok,accepted=pcall(C_AuctionHouse.SearchForItemKeys,batch,{{sortOrder=sort,reverseSort=false}})
    if not ok or accepted==false then ns.Message("The auction house rejected the bag price search.");return end
    A.CancelPriceLookup("Checking bag prices.")
    A.CancelBrowse("Checking bag prices.")
    A.search=nil
    local request={context=context(),keys=byKey,items=selected,time=GetTime(),priced={},first=first,last=last,total=#keys,signature=signature,
        feedback=type(feedback)=="function" and feedback}
    A.bagBrowse=request
    C_Timer.After(20,function()
        if A.bagBrowse~=request then return end
        A.bagBrowse=nil
        ns.Message(summary(request,false).." Retry to refresh this batch.")
        if request.feedback then request.feedback("Bag scan timed out. Retry this batch.") end
    end)
    ns.Message("Checking AH prices "..first.."-"..last.." of "..#keys..".")
end
function A.LookupBagItem(item)
    if not A.open then ns.Message("Open the auction house to check a bag item's price.");return end
    if InCombatLockdown() then ns.Message("Check auction prices after combat.");return end
    if not item or not item.link then ns.Message("Hover a live bag item first.");return end
    local live=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",item.bag,item.slot))
    if type(live)~="table" or ns.Safe(live.hyperlink)~=item.link then
        ns.Message("That bag slot has changed. Hover the item again.");return
    end
    if ns.Safe(live.isBound)==true then ns.Message("That item is bound and cannot be auctioned.");return end
    local sort=Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price
    if sort==nil or not ItemLocation or not ItemLocation.CreateFromBagAndSlot or not C_AuctionHouse or type(C_AuctionHouse.SendSearchQuery)~="function" then
        ns.Message("Auction item search is unavailable.");return
    end
    if ns.Safe(ns.API.Call("C_AuctionHouse","IsThrottledMessageSystemReady"))~=true then
        ns.Message("The auction house is busy. Try again in a moment.");return
    end
    local location=ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)
    local key=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",location))
    if type(key)~="table" or ns.Safe(key.itemID)~=item.id then ns.Message("No auction search key is available for that item.");return end
    local ok,accepted=pcall(C_AuctionHouse.SendSearchQuery,key,{{sortOrder=sort,reverseSort=false}},false)
    if not ok or accepted==false then ns.Message("The auction house rejected the price lookup.");return end
    if not A.hooks or not A.hooks.SendSearchQuery then track(key,false) end
    if A.search then A.search.requestedLink=item.link;A.search.bagLink=item.link;watch(A.search) end
end
local function record(search)
    if not search or not A.open or A.search~=search or GetTime()-search.time>30 then return end
    if search.context~=context() then A.CancelPriceLookup("Market changed. Search again.");A.search=nil;return end
    local commodity=search.commodity
    if search.sell and not commodity then return end
    local query=commodity and search.id or search.key
    local count=ns.Safe(ns.API.Call("C_AuctionHouse",commodity and "GetNumCommoditySearchResults" or "GetNumItemSearchResults",query))
    if type(count)~="number" or count<0 or count>=math.huge or count~=math.floor(count) then return end
    local rows={}
    local limit=200
    local exactRows,unresolved={},false
    for index=1,math.min(count,limit) do
        local row=ns.Safe(ns.API.Call("C_AuctionHouse",commodity and "GetCommoditySearchResultInfo" or "GetItemSearchResultInfo",query,index))
        if type(row)=="table" then
            local quantity=positive(row.quantity)
            if quantity and quantity~=math.floor(quantity) then quantity=nil;unresolved=true end
            local buyout=positive(row.buyoutAmount)
            local unit=commodity and positive(row.unitPrice) or not commodity and buyout and quantity and buyout/quantity
            if commodity and not unit or not commodity and buyout and not quantity then unresolved=true end
            if unit then
                local offer={unitPrice=unit,quantity=quantity,buyout=not commodity and buyout or nil}
                rows[#rows+1]=offer
                if not commodity and search.bagLink then
                    local link=ns.Safe(row.itemLink)
                    if type(link)~="string" then unresolved=true
                    elseif ns.Market.SameLink(link,search.bagLink) then exactRows[#exactRows+1]=offer end
                end
            end
        else unresolved=true end
    end
    local full=ns.Safe(ns.API.Call("C_AuctionHouse",commodity and "HasFullCommoditySearchResults" or "HasFullItemSearchResults",query))==true
    if #rows==0 and not full then return end
    local key=commodity and {itemID=search.id} or search.key
    local complete=full and count<=limit and not unresolved
    local general=ns.Market.Record(key,rows,complete,commodity,nil)
    local exact
    if search.bagLink and not commodity and (#exactRows>0 or complete) then
        exact=ns.Market.Record(key,exactRows,complete,false,search.bagLink,false,true)
    end
    if search.feedback then
        local exactLink=not commodity and search.bagLink
        local offers=exactLink and exactRows or rows
        table.sort(offers,function(a,b) return a.unitPrice<b.unitPrice end)
        local scope=commodity and "Commodity" or exactLink and "Exact link" or "Auction key"
        if not commodity and search.baseOnly then scope="Base item - variants may differ" end
        local status=scope..(not complete and " (partial)" or "")
        if full then A.search=nil end
        search.feedback(status,offers,not full,key,commodity,complete)
    elseif search.requestedLink then
        local sample=exact or general
        local result=sample and sample.lowest and ns.Gold.Format(math.ceil(sample.lowest)).." each" or "no buyout listings found"
        ns.Message(search.requestedLink.." - "..(commodity and "AH" or exact and "Exact link" or "AH key").." - "..result..
            (complete and "" or " (partial)"))
        if complete then search.requestedLink=nil end
    end
    if complete then A.search=nil end
end
local function updated(commodity,key)
    local search=A.search
    if not A.open or not search then return end
    key=ns.Safe(key)
    if commodity and key~=search.id or not commodity and ns.Market.Key(key)~=search.identity then return end
    search.commodity=commodity
    A.dirtySearch=search
    ns.After("auctionPrice",function()
        local latest=A.dirtySearch;A.dirtySearch=nil
        record(latest)
    end,.25)
end
-- A manual browse is a discovery pass. Keep every item key separate,
-- and never make a browse minimum a full-depth or exact variant quote.
local browseLimit=200
local function watchBrowse(job)
    C_Timer.After(25,function()
        if A.browse==job and job.waiting then A.CancelBrowse("Browse timed out. Search again.") end
    end)
end
function A.Browse(text,feedback,more)
    local function fail(reason) feedback(reason,nil,false) end
    if type(text)~="string" or #text>128 or text:find("|",1,true) then return fail("Search by item name, link or ID.") end
    if not ns.API.Client().supported or not A.open or InCombatLockdown() then return fail("Open the auction house outside combat.") end
    if A.bagBrowse then return fail("Wait for the bag scan to finish.") end
    if ns.Safe(ns.API.Call("C_AuctionHouse","IsThrottledMessageSystemReady"))~=true then
        return fail("Auction house busy. Try again in a moment.")
    end
    local sort=Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price
    local api=C_AuctionHouse
    local job=A.browse
    local ok,sent
    if more then
        if not job or job.context~=context() or job.text~=text or not job.more or job.waiting or
            not api or type(api.RequestMoreBrowseResults)~="function" then return fail("Start a new search.") end
        ok,sent=pcall(api.RequestMoreBrowseResults)
    else
        if not api or type(api.SendBrowseQuery)~="function" or not sort then return fail("Market browsing unavailable on this client.") end
        ok,sent=pcall(api.SendBrowseQuery,{searchString=text,sorts={{sortOrder=sort,reverseSort=false}}})
    end
    if not ok or sent==false then return fail("The auction house declined the search.") end
    A.CancelPriceLookup("Market browse started.")
    A.search=nil
    A.browse={feedback=feedback,context=context(),text=text,waiting=true}
    watchBrowse(A.browse)
    feedback("Checking market listings...",nil,true)
end
local function marketRows(job,results)
    if job.context~=context() then return A.CancelBrowse("Market changed. Search again.") end
    local rows={}
    for i=1,math.min(#results,browseLimit) do
        local result=ns.Safe(results[i])
        local key=type(result)=="table" and ns.Safe(result.itemKey)
        local identity=ns.Market.Key(key)
        if identity then
            local info=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyInfo",key,false))
            local name=type(info)=="table" and ns.Safe(info.itemName)
            local price=positive(result.minPrice)
            local row={key=ns.Copy(key),name=type(name)=="string" and name or nil,low=price,
                listed=positive(result.totalQuantity),stamp=ns.Safe(GetServerTime())}
            rows[#rows+1]=row
        end
    end
    local full=ns.Safe(ns.API.Call("C_AuctionHouse","HasFullBrowseResults"))==true
    job.waiting=false
    job.more=not full and #results<browseLimit and type(C_AuctionHouse.RequestMoreBrowseResults)=="function"
    if not job.more then A.browse=nil end
    local detail=full and #results<=browseLimit and " browse results" or " partial results - narrow the search"
    job.feedback(#rows..detail,rows,false)
end
local function readBrowsePrices()
    if not A.open then return end
    local results=ns.Safe(ns.API.Call("C_AuctionHouse","GetBrowseResults"))
    if type(results)~="table" then return end
    local request=A.bagBrowse
    if A.browse then marketRows(A.browse,results) end
    if request and (GetTime()-request.time>20 or request.context~=context()) then
        A.bagBrowse=nil
        if request.feedback then request.feedback("Bag scan expired. Retry this batch.") end
        return
    end
    -- Browse events expose snapshots. A listing may vanish before the final page.
    local prior=request and request.priced
    if request then request.priced={} end
    local bags={}
    for _,item in ipairs(ns.State.bags) do if item.id and not item.bound then bags[item.id]=item end end
    for i=1,math.min(#results,200) do
        local result=ns.Safe(results[i])
        local key=type(result)=="table" and ns.Safe(result.itemKey)
        local id=type(key)=="table" and positive(key.itemID)
        local item=id and bags[id]
        local identity=request and ns.Market.Key(key)
        local link=identity and request.items[identity]
        local price=(item or link) and positive(result.minPrice)
        if price then
            local info=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyInfo",key,false))
            local commodity
            if type(info)=="table" then commodity=ns.Safe(info.isCommodity) end
            if commodity==nil and item and ItemLocation and type(ItemLocation.CreateFromBagAndSlot)=="function" then
                local enum=Enum and Enum.ItemCommodityStatus and Enum.ItemCommodityStatus.Commodity
                if enum~=nil then
                    local location=ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)
                    local live=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",location))
                    commodity=type(live)=="table" and ns.Safe(live.itemID)==id
                        and ns.Safe(ns.API.Call("C_AuctionHouse","GetItemCommodityStatus",location))==enum
                end
            end
            if commodity==true then
                bags[id]=nil
                local previous=ns.Market.Latest({itemID=id})
                if not previous or not previous.commodity or previous.lowest~=price
                    or ns.Safe(GetServerTime(),previous.time)-previous.time>=60 then
                    ns.Market.Record({itemID=id},{{unitPrice=price}},false,true,nil,true)
                end
            elseif link and prior[identity]~=price then
                ns.Market.Record(key,{{unitPrice=price}},false,false,nil,true)
            end
            if link then request.priced[identity]=price end
        end
    end
    if request then
        local full=#results<=200 and ns.Safe(ns.API.Call("C_AuctionHouse","HasFullBrowseResults"))==true
        if full then
            for identity,link in pairs(request.items) do
                if not request.priced[identity] then
                    local key=request.keys[identity]
                    if key then ns.Market.Record(key,{},false,false,nil,true) end
                end
            end
            A.signature=request.signature
            A.nextKey=request.last<request.total and request.last+1 or 1
            A.bagBrowse=nil
            ns.Message(summary(request,true))
            if request.feedback then request.feedback(summary(request,true)) end
        end
    end
end
ns.On("AUCTION_HOUSE_SHOW",function()
    A.CancelPriceLookup("Auction house changed.")
    A.CancelBrowse("Auction house changed.")
    A.open=true;A.search=nil;install()
end)
ns.On("AUCTION_HOUSE_CLOSED",function()
    A.open=false
    A.CancelPriceLookup("Auction house closed.")
    A.CancelBrowse("Auction house closed.")
    A.search=nil;A.bagBrowse=nil;A.signature=nil;A.nextKey=nil
end)
ns.On("COMMODITY_SEARCH_RESULTS_UPDATED",function(id) updated(true,id) end)
ns.On("COMMODITY_SEARCH_RESULTS_ADDED",function(id) updated(true,id) end)
ns.On("ITEM_SEARCH_RESULTS_UPDATED",function(key,newAuctionID)
    if ns.Safe(newAuctionID)==nil then updated(false,key) end
end)
ns.On("ITEM_SEARCH_RESULTS_ADDED",function(key) updated(false,key) end)
ns.On("AUCTION_HOUSE_NEW_RESULTS_RECEIVED",function(key)
    if not A.open then return end
    key=ns.Safe(key)
    if key==nil then ns.After("auctionBrowsePrices",readBrowsePrices,.35);return end
    local search=A.search
    if not search or ns.Market.Key(key)~=search.identity then return end
    local info=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyInfo",key,false))
    if type(info)~="table" then return end
    local commodity=ns.Safe(info.isCommodity)
    if type(commodity)=="boolean" then updated(commodity,commodity and search.id or key) end
end)
ns.On("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED",function() ns.After("auctionBrowsePrices",readBrowsePrices,.35) end)
ns.On("AUCTION_HOUSE_BROWSE_RESULTS_ADDED",function() ns.After("auctionBrowsePrices",readBrowsePrices,.35) end)

-- Saved searches persist the complete auction key and optional link. A
-- saved query never submits an order, posts an item or reserves funds.
function A.Saved()
    ns.char.marketSearches=ns.char.marketSearches or {}
    local scope=ns.Market.Scope()
    local rows=ns.char.marketSearches[scope] or {}
    ns.char.marketSearches[scope]=rows
    return rows
end
function A.SaveItem(item)
    if not item or not item.link or not ItemLocation or not ItemLocation.CreateFromBagAndSlot then
        ns.Message("Hover a live bag item first.");return
    end
    local live=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",item.bag,item.slot))
    if type(live)~="table" or ns.Safe(live.hyperlink)~=item.link or ns.Safe(live.isBound)~=false then
        ns.Message("Select an unbound item in your live bags.");return
    end
    local key=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)))
    if not ns.Market.Key(key) or ns.Safe(key.itemID)~=item.id then ns.Message("No auction key available.");return end
    A.Save(key,item.link,1)
end
function A.Save(key,link,quantity)
    local rows=A.Saved()
    local identity=ns.Market.Key(key)
    if not identity or not positive(quantity) or quantity~=math.floor(quantity) or quantity>2147483647 then return end
    if link and (type(link)~="string" or tonumber(link:match("|Hitem:(%d+)"))~=key.itemID) then return end
    for _,r in ipairs(rows) do
        if ns.Market.Key(r.key)==identity and (r.link==link or ns.Market.SameLink(r.link,link)) then r.quantity=quantity;return r end
    end
    rows[#rows+1]={key=ns.Copy(key),link=link,quantity=quantity}
    return rows[#rows]
end
local function request(row,feedback,journal)
    local function failed(message)
        if feedback then feedback(message,{},false) else ns.Message(message) end
    end
    if not A.open or InCombatLockdown() or not ns.Market.Key(row.key)
        or ns.Safe(ns.API.Call("C_AuctionHouse","IsThrottledMessageSystemReady"))~=true then
        return failed("Open the auction house and wait until it is ready.")
    end
    local sort=Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price
    if not sort or not C_AuctionHouse or not C_AuctionHouse.SendSearchQuery then return failed("Search unavailable for this item.") end
    local sent,accepted=pcall(C_AuctionHouse.SendSearchQuery,row.key,{{sortOrder=sort,reverseSort=false}},false)
    if not sent or accepted==false then return failed("Search unavailable for this item.") end
    track(row.key,false)
    if A.search then
        if feedback then
            A.search.feedback=feedback;A.search.baseOnly=row.baseOnly;A.search.journal=journal
            feedback("Waiting for live prices...",{},true)
        else A.search.requestedLink=row.link or "Item #"..row.key.itemID end
        A.search.bagLink=row.link;watch(A.search)
    else failed("No usable auction key.") end
end
function A.Find(row,feedback)
    if A.bagBrowse then
        if feedback then feedback("Wait for the bag scan to finish.",{},false) else ns.Message("Wait for the bag scan to finish.") end
        return
    end
    return request(row,feedback,true)
end

-- Only an exact link backed by a client key can be labelled as an exact
-- non-commodity comparison. Never synthesize item level or suffix from a link.
local function linkKey(link,id,bagItem)
    local native=C_AuctionHouse and C_AuctionHouse.GetItemKeyFromItemLink
    if type(native)=="function" then
        local ok,key=pcall(native,link)
        if ok and ns.Market.Key(ns.Safe(key)) and ns.Safe(key.itemID)==id then return key end
    end
    if not ItemLocation or not ItemLocation.CreateFromBagAndSlot then return end
    for _,item in ipairs(bagItem and {bagItem} or ns.State.bags or {}) do
        if item.id==id and ns.Market.SameLink(item.link,link) then
            local slot=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",item.bag,item.slot))
            if type(slot)=="table" and ns.Market.SameLink(ns.Safe(slot.hyperlink),link) then
                local location=ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)
                local key=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",location))
                if ns.Market.Key(key) and key.itemID==id then return key end
            end
        end
    end
end
function A.SearchItem(value,bagItem)
    local text=type(value)=="string" and value:match("^%s*(.-)%s*$") or ""
    local link=text:match("^|c%x%x%x%x%x%x%x%x(|Hitem:[^|]+|h[^|]*|h)|r$") or
        text:match("^(|Hitem:[^|]+|h[^|]*|h)$")
    local id=tonumber(link and link:match("^|Hitem:(%d+)[:|]") or text:match("^(%d+)$"))
    if not id or id<1 or id>2147483647 then return end
    local key=link and linkKey(link,id,bagItem)
    return {key=key or {itemID=id,itemLevel=0,itemSuffix=0,battlePetSpeciesID=0},
        link=key and link or nil,baseOnly=not key}
end
function A.LookupPrice(value,feedback)
    if type(feedback)~="function" then return end
    A.CancelPriceLookup()
    local row=A.SearchItem(value)
    if not row then return feedback("Drop an item or enter one item link or ID.",{},false) end
    if not A.open or InCombatLockdown() then return feedback("Open the auction house outside combat.",{},false) end
    if A.bagBrowse then return feedback("Wait for the current bag search to finish.",{},false) end
    return request(row,feedback)
end
