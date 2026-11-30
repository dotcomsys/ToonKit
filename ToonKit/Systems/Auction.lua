local addonName, ns = ...
local A={open=false};ns.Auction=A
local function positive(value)
    value=ns.Safe(value)
    return type(value)=="number" and value>0 and value<math.huge and value or nil
end
local function track(key,sell)
    key=ns.Safe(key)
    if not A.open or type(key)~="table" then return end
    local id=positive(key.itemID)
    local identity=ns.Market.Key(key)
    A.search=id and identity and {id=id,key=ns.Copy(key),identity=identity,time=GetTime(),sell=sell} or nil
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
    if not A.hooks.SendBrowseQuery and type(C_AuctionHouse.SendBrowseQuery)=="function" then
        A.hooks.SendBrowseQuery=pcall(hooksecurefunc,C_AuctionHouse,"SendBrowseQuery",function() A.search=nil end)
    end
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
    local ok=pcall(C_AuctionHouse.SendSearchQuery,key,{{sortOrder=sort,reverseSort=false}},false)
    if not ok then ns.Message("The auction house rejected the price lookup.");return end
    if not A.hooks or not A.hooks.SendSearchQuery then track(key,false) end
    if A.search then A.search.requestedLink=item.link end
end
local function record(search)
    if not search or not A.open or A.search~=search or GetTime()-search.time>30 then return end
    local commodity=search.commodity
    if search.sell and not commodity then return end
    local query=commodity and search.id or search.key
    local count=ns.Safe(ns.API.Call("C_AuctionHouse",commodity and "GetNumCommoditySearchResults" or "GetNumItemSearchResults",query))
    if type(count)~="number" or count<0 then return end
    local rows={}
    local limit=100
    for index=1,math.min(count,limit) do
        local row=ns.Safe(ns.API.Call("C_AuctionHouse",commodity and "GetCommoditySearchResultInfo" or "GetItemSearchResultInfo",query,index))
        if type(row)=="table" then
            local quantity=positive(row.quantity)
            local buyout=positive(row.buyoutAmount)
            local unit=commodity and positive(row.unitPrice) or not commodity and buyout and quantity and buyout/quantity
            if unit then rows[#rows+1]={unitPrice=unit} end
        end
    end
    local full=ns.Safe(ns.API.Call("C_AuctionHouse",commodity and "HasFullCommoditySearchResults" or "HasFullItemSearchResults",query))==true
    if #rows==0 and (count>0 or not full) then return end
    local key=commodity and {itemID=search.id} or search.key
    ns.Market.Record(key,rows,full and count<=limit,commodity)
    if search.requestedLink then
        local sample=ns.Market.Latest(key)
        local result=sample and sample.lowest and ns.Gold.Format(math.ceil(sample.lowest)).." each" or "no buyout listings found"
        ns.Message(search.requestedLink.." - AH: "..result)
        search.requestedLink=nil
    end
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
local function readBrowsePrices()
    if not A.open or not ItemLocation or type(ItemLocation.CreateFromBagAndSlot)~="function" then return end
    local commodity=Enum and Enum.ItemCommodityStatus and Enum.ItemCommodityStatus.Commodity
    if commodity==nil then return end
    local results=ns.Safe(ns.API.Call("C_AuctionHouse","GetBrowseResults"))
    if type(results)~="table" then return end
    local bags={}
    for _,item in ipairs(ns.State.bags) do if item.id then bags[item.id]=item end end
    for i=1,math.min(#results,200) do
        local result=ns.Safe(results[i])
        local key=type(result)=="table" and ns.Safe(result.itemKey)
        local id=type(key)=="table" and positive(key.itemID)
        local item=id and bags[id]
        local price=item and positive(result.minPrice)
        if price then
            bags[id]=nil
            local location=ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)
            local live=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",location))
            local status=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemCommodityStatus",location))
            if type(live)=="table" and ns.Safe(live.itemID)==id and status==commodity then
                local previous=ns.Market.Latest({itemID=id})
                if not previous or not previous.commodity or previous.lowest~=price
                    or ns.Safe(GetServerTime(),previous.time)-previous.time>=60 then
                    ns.Market.Record({itemID=id},{{unitPrice=price}},false,true)
                end
            end
        end
    end
end
ns.On("AUCTION_HOUSE_SHOW",function() A.open=true;A.search=nil;install() end)
ns.On("AUCTION_HOUSE_CLOSED",function() A.open=false;A.search=nil end)
ns.On("COMMODITY_SEARCH_RESULTS_UPDATED",function(id) updated(true,id) end)
ns.On("COMMODITY_SEARCH_RESULTS_ADDED",function(id) updated(true,id) end)
ns.On("ITEM_SEARCH_RESULTS_UPDATED",function(key,newAuctionID)
    if ns.Safe(newAuctionID)==nil then updated(false,key) end
end)
ns.On("ITEM_SEARCH_RESULTS_ADDED",function(key) updated(false,key) end)
ns.On("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED",function() ns.After("auctionBrowsePrices",readBrowsePrices,.35) end)
ns.On("AUCTION_HOUSE_BROWSE_RESULTS_ADDED",function() ns.After("auctionBrowsePrices",readBrowsePrices,.35) end)
