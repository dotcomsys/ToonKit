local addonName, ns = ...
local M={};ns.Market=M
function M.Scope()
    return ns.Safe(GetRealmName(),"unknown")..":"..(ns.State.faction or "unknown")
end
function M.Key(key)
    if type(key)~="table" then return end
    local parts={}
    for _,field in ipairs({"itemID","itemLevel","itemSuffix","battlePetSpeciesID"}) do
        if type(issecretvalue)=="function" and issecretvalue(key[field]) then return end
        local value=ns.Safe(key[field])
        if field=="itemID" and (type(value)~="number" or value<=0) then return end
        if value==nil then value=0 end
        if type(value)~="number" or value<0 or value>=math.huge or value~=math.floor(value) then return end
        parts[#parts+1]=tostring(value)
    end
    return table.concat(parts,":")
end
local function linkIdentity(link)
    local payload=type(link)=="string" and link:match("|H(item:[^|]+)|h")
    return payload and "link:"..payload or nil
end
function M.SameLink(a,b)
    local id=linkIdentity(a)
    return id~=nil and id==linkIdentity(b)
end
function M.Record(key,rows,complete,commodity,link,browse,exact)
    local identity=M.Key(key);if not identity or not ns.db then return end
    local realm=ns.Safe(GetRealmName())
    if type(realm)~="string" or realm=="" or not ns.State.faction or not ns.API.Client().build then return end
    if exact and tonumber((linkIdentity(link) or ""):match("^link:item:(%d+)"))~=key.itemID then return end
    ns.db.market=ns.db.market or {};local scope=M.Scope();ns.db.market[scope]=ns.db.market[scope] or {}
    local entries=ns.db.market[scope];local sample={time=ns.Safe(GetServerTime(),0),complete=complete==true,commodity=commodity==true,browse=browse==true,offers=#rows,key=ns.Copy(key)}
    for _,r in ipairs(rows) do
        local value=ns.Safe(r.unitPrice)
        if type(value)=="number" and value>0 and value<math.huge and (not sample.lowest or value<sample.lowest) then sample.lowest=value end
    end
    sample.exact=exact==true;sample.build=ns.API.Client().build
    if exact then identity=linkIdentity(link);if not identity then return end end
    local history=entries[identity] or {};entries[identity]=history
    -- Browse pages and partial refreshes share a bounded preview slot.
    -- They never age a completed search forward or overwrite its result.
    local tail=history[#history]
    if tail and (not tail.complete or tail.browse) then table.remove(history) end
    history[#history+1]=sample
    while #history>20 do table.remove(history,1) end
    ns.After("marketHistoryPrune",function()
        local keys={};for k,v in pairs(entries) do keys[#keys+1]={key=k,time=v[#v] and v[#v].time or 0} end
        if #keys>500 then
            table.sort(keys,function(a,b) return a.time<b.time end)
            for i=1,#keys-500 do entries[keys[i].key]=nil end
        end
    end)
    return sample
end
-- Search backwards within the exact scope. A completed empty search
-- is authoritative. Never skip past it to resurrect an older buyout.
local function comparable(key,link,bag)
    local entries=ns.db and ns.db.market and ns.db.market[M.Scope()]
    local keyID=M.Key(key)
    if not entries or not keyID or not ns.State.faction or not ns.Safe(GetRealmName()) then return end
    local base=M.Key({itemID=key.itemID})
    local function find(history,exact)
        local newest
        for i=history and #history or 0,1,-1 do
            local row=history[i]
            if ns.Forever.BuildMatches(row) and row.complete and not row.browse and type(row.time)=="number"
                and ((exact and row.exact and row.key and row.key.itemID==key.itemID
                    and (bag or M.Key(row.key)==keyID)) or (not exact and row.commodity)) then
                if newest then return newest,row end
                newest=row
            end
        end
        return newest
    end
    if link then
        local identity=linkIdentity(link)
        if not identity or tonumber(identity:match("^link:item:(%d+)"))~=key.itemID then return end
        local current,previous=find(entries[identity],true)
        if current then return current,previous end
    end
    if base==keyID then return find(entries[base],false) end
end
function M.BagPrice(item)
    if not ns.db.market then return end
    local key
    if item.bag and item.slot and ItemLocation and type(ItemLocation.CreateFromBagAndSlot)=="function" then
        key=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)))
        if type(key)~="table" or ns.Safe(key.itemID)~=item.id then key=nil end
    end
    local full=comparable(key or {itemID=item.id},item.link,not key)
    if full then return full end
    local recent=M.Latest(key or {itemID=item.id})
    if ns.Forever.BuildMatches(recent) and (recent.commodity or recent.browse) then return recent end
end
local function providerRead(fn,...)
    if type(fn)~="function" then return end
    local ok,value=pcall(fn,...)
    if ok then return ns.Safe(value) end
end
local function copper(value)
    return type(value)=="number" and value>0 and value<=1000000000000 and value or nil
end
local function auctionatorPrice(item)
    local api=Auctionator and Auctionator.API and Auctionator.API.v1
    if not api then return end
    local caller=ns.Brand.displayName
    if type(item.link)=="string" then
        local price=copper(providerRead(api.GetAuctionPriceByItemLink,caller,item.link))
        if price then return price,providerRead(api.GetAuctionAgeByItemLink,caller,item.link),"Auctionator" end
    end
    -- Item IDs can collapse distinct gear variants. Use ID fallback for materials.
    local info=item.info
    if info and (info.reagent or info.classID==7) and not ns.Data.equipSlots[info.equip] then
        local price=copper(providerRead(api.GetAuctionPriceByItemID,caller,item.id))
        if price then return price,providerRead(api.GetAuctionAgeByItemID,caller,item.id),"Auctionator" end
    end
end
local function tsmPrice(item)
    if not TSM_API or type(item.link)~="string" then return end
    local identity=providerRead(TSM_API.ToItemString,item.link)
    if type(identity)~="string" then return end
    local price=copper(providerRead(TSM_API.GetCustomPriceValue,"DBMarket",identity))
    if price then return price,"TradeSkillMaster market value" end
    price=copper(providerRead(TSM_API.GetCustomPriceValue,"DBMinBuyout",identity))
    if price then return price,"TradeSkillMaster minimum buyout" end
end
function M.AppendBagPrice(tooltip,item)
    if not ns.TooltipDetails() then return end
    local marker=item.link or item.id
    if tooltip.tkMarketPrice==marker then return end
    tooltip.tkMarketPrice=marker
    if item.boundKnown and item.bound then return end
    local sample=M.BagPrice(item)
    local provider,comparison
    local age=sample and ns.Safe(GetServerTime(),0)-sample.time
    local fresh=age and age>=0 and age<=3600 and ns.Forever.BuildMatches(sample)
    local full=fresh and sample.complete and not sample.browse and (sample.exact or sample.commodity)
    if full and not sample.lowest then
        tooltip:AddLine("AH - no buyouts in last search",.82,.82,.75);return
    end
    if not full or not sample.lowest then
        local price,days,source=auctionatorPrice(item)
        if price then
            source=source.." last scan"
            if type(days)=="number" and days>=0 and days<math.huge then
                source=source..(days<1 and " - today" or " - "..math.floor(days).."d ago")
            end
        else price,source=tsmPrice(item) end
        if price then
            if sample and sample.lowest then comparison=source.." - "..ns.Gold.Format(math.ceil(price))
            else sample={lowest=price};provider=source end
        end
    end
    if not sample or not sample.lowest then return end
    local context=provider
    if not context then
        local minutes=math.floor(math.max(0,age)/60)
        local label=minutes<1 and "just now" or minutes<60 and minutes.."m ago"
            or minutes<1440 and math.floor(minutes/60).."h ago" or math.floor(minutes/1440).."d ago"
        context=(fresh and "" or "stale - ")..label..(sample.complete and "" or " - partial results")
    end
    local text=provider and "AH price · " or sample.browse and "AH browse minimum · " or sample.exact and "AH exact link - " or sample.commodity and "AH - " or "AH key - "
    if sample.lowest then
        text=text..ns.Gold.Format(math.ceil(sample.lowest))
        if not sample.browse then
            text=text.." each"
            if (item.count or 1)>1 then text=text.." · "..ns.Gold.Format(math.ceil(sample.lowest*item.count)).." per stack" end
        end
    else text="AH · no buyouts observed" end
    tooltip:AddLine(text.." · "..context,.9,.8,.55,true)
    if comparison then tooltip:AddLine(comparison,.86,.8,.66,true) end
end
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipCleared",function(self) self.tkMarketPrice=nil end)
end
function M.Latest(key)
    local identity=M.Key(key);local history=identity and ns.db and ns.db.market and ns.db.market[M.Scope()] and ns.db.market[M.Scope()][identity]
    return history and history[#history]
end

-- Only full, recent local searches can drive a cost or posting comparison.
function M.Quote(key,link)
    local sample,previous=comparable(key,link)
    if not sample then
        local latest=M.Latest(key)
        if not latest then return nil,"No search yet" end
        if not ns.Forever.BuildMatches(latest) then return nil,"Stale price" end
        return nil,(latest.browse or not latest.complete) and "Partial results" or "Variant unconfirmed"
    end
    local age=ns.Safe(GetServerTime(),0)-sample.time
    if age<0 or age>3600 then return nil,"Stale price",nil,sample.time end
    if not sample.lowest then return nil,"No buyouts",nil,sample.time end
    local delta
    if previous and previous.lowest and previous.time<=sample.time then delta=sample.lowest-previous.lowest end
    return sample.lowest,nil,delta,sample.time
end
local function integer(n,minimum)
    return type(n)=="number" and n>=minimum and n<math.huge and n==math.floor(n)
end
function M.MaterialCost(materials)
    if type(materials)~="table" then return nil,1 end
    local cost,missing=0,0
    for id,n in pairs(materials) do
        local price=integer(id,1) and integer(n,1) and M.Quote({itemID=id})
        if type(price)=="number" and price>0 and cost+price*n<math.huge then
            cost=cost+price*n
        else missing=missing+1 end
    end
    if missing==0 then return cost end
    return nil,missing
end

-- Store one recent, personal vendor quote per supported reagent. Stock
-- belongs to the visit, so it never becomes an automatic purchase or a
-- guaranteed input price for the auction calculator.
local visiting
local function observeVendor()
    local index=ns.Data.reagentRecipeIndex
    if not visiting or not ns.char or not index or not (ns.Forever.BuildMatches(index) or index.native and ns.API.Client().supported)
        or type(GetMerchantNumItems)~="function" or type(GetMerchantItemLink)~="function" then return end
    local count=ns.Safe(GetMerchantNumItems())
    local merchant=ns.Safe(UnitName("npc"))
    local now=ns.Safe(GetServerTime())
    if not integer(count,1) or type(merchant)~="string" or merchant=="" or not integer(now,1) then return end
    local build=ns.API.Client().build
    for i=1,count do
        local link=ns.Safe(GetMerchantItemLink(i))
        local id=type(link)=="string" and tonumber(link:match("item:(%d+)"))
        if id and ns.GearRequirements.HasMaterial(id) then
            local offer=ns.Safe(ns.API.Call("C_MerchantFrame","GetItemInfo",i))
            if type(offer)=="table" and not ns.Safe(offer.currencyID) and not ns.Safe(offer.spellID) then
                local n,price=ns.Safe(offer.stackCount),ns.Safe(offer.price)
                local stock,extra=ns.Safe(offer.numAvailable),ns.Safe(offer.hasExtendedCost)
                local allowed=ns.Safe(offer.isPurchasable)
                if integer(n,1) and integer(stock,-1) and type(extra)=="boolean"
                    and type(allowed)=="boolean" and integer(price,0) then
                    ns.char.materialVendors=ns.char.materialVendors or {}
                    ns.char.materialVendors[id]={build=build,time=now,name=merchant,bundle=n,stock=stock,
                        price=price,extra=extra,available=allowed}
                end
            end
        end
    end
end
local function queueMerchant()
    if visiting then ns.After("materialVendor",observeVendor,.18) end
end
ns.On("MERCHANT_SHOW",function() visiting=true;queueMerchant() end)
ns.On("MERCHANT_UPDATE",queueMerchant)
if ns.Listen then ns.Listen("PROFESSION_DATA_CHANGED",queueMerchant) end
ns.On("MERCHANT_CLOSED",function() visiting=nil end)
ns.On("PLAYER_LEAVING_WORLD",function() visiting=nil end)
function M.Vendor(id,need)
    local r=ns.char and ns.char.materialVendors and ns.char.materialVendors[id]
    if not ns.Forever.BuildMatches(r) or type(r.name)~="string" or not integer(r.time,1)
        or not integer(r.bundle,1) or not integer(r.stock,-1) or not integer(r.price,0)
        or type(r.available)~="boolean" or type(r.extra)~="boolean" then return end
    local age=ns.Safe(GetServerTime(),0)-r.time
    if age<0 then return end
    local when=age<3600 and "Last hour" or age<86400 and math.floor(age/3600).."h ago" or math.floor(age/86400).."d ago"
    local detail
    if r.extra then detail="Extra cost - check vendor"
    elseif not r.available or r.stock==0 then detail="Unavailable at visit"
    elseif r.price>0 then
        detail=ns.Gold.Format(r.price).." for "..r.bundle
        if r.stock>0 then detail=detail.." (limited)"
        elseif integer(need,1) then detail=detail.." - "..ns.Gold.Format(math.ceil(need/r.bundle)*r.price).." for shortage" end
    else detail="Check vendor price" end
    return r.name.." - "..detail.." ("..when..")"
end
