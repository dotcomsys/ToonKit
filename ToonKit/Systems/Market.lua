local addonName, ns = ...
local M={};ns.Market=M
local function integer(n,minimum)
    return type(n)=="number" and n>=minimum and n<math.huge and n==math.floor(n)
end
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
        if not integer(value,field=="itemSuffix" and -2147483648 or 0) then return end
        parts[#parts+1]=tostring(value)
    end
    return table.concat(parts,":")
end
local function linkIdentity(link)
    link=ns.Safe(link)
    local payload=type(link)=="string" and link:match("|H(item:[^|]+)|h")
    return payload and "link:"..payload or nil
end
M.LinkIdentity=linkIdentity
function M.SameLink(a,b)
    local id=linkIdentity(a)
    return id~=nil and id==linkIdentity(b)
end
function M.Record(key,rows,complete,commodity,link,browse,exact)
    local identity=M.Key(key);if not identity or not ns.db then return end
    local realm=ns.Safe(GetRealmName())
    local client=ns.API.Client()
    if type(realm)~="string" or realm=="" or not ns.State.faction or not client.supported or not client.build then return end
    if exact and tonumber((linkIdentity(link) or ""):match("^link:item:(%d+)"))~=key.itemID then return end
    ns.db.market=ns.db.market or {};local scope=M.Scope();ns.db.market[scope]=ns.db.market[scope] or {}
    local entries=ns.db.market[scope];local sample={time=ns.Safe(GetServerTime(),0),complete=complete==true,commodity=commodity==true,browse=browse==true,offers=#rows,key=ns.Copy(key)}
    -- Retain quantities for the current search only. Keep older low prices
    -- for history, never combine supply from different search snapshots.
    local depth={}
    sample.available=0
    for _,r in ipairs(rows) do
        local value=ns.Safe(r.unitPrice)
        local n=ns.Safe(r.quantity)
        if type(value)=="number" and value>0 and value<=1000000000000 then
            if not sample.lowest or value<sample.lowest then sample.lowest=value end
            local total=ns.Safe(r.buyout)
            if integer(n,1) and n<=2147483647 and #depth<200 and
                ((commodity and integer(value,1)) or (not commodity and integer(total,1))) then
                depth[#depth+1]={unit=value,count=n,total=total}
                sample.available=sample.available+n
            else sample.missingDepth=true end
        else sample.complete=false end
    end
    table.sort(depth,function(a,b) return a.unit<b.unit end)
    sample.depth=depth
    sample.exact=exact==true;sample.build=client.build
    if exact then identity=linkIdentity(link);if not identity then return end end
    local history=entries[identity] or {};entries[identity]=history
    -- Browse pages and partial refreshes share a bounded preview slot.
    -- They never age a completed search forward or overwrite its result.
    local tail=history[#history]
    if tail and (not tail.complete or tail.browse) and ns.Forever.BuildMatches(tail) then table.remove(history) end
    if sample.complete and not sample.browse then
        for i=#history,1,-1 do
            local prior=history[i]
            if ns.Forever.BuildMatches(prior) and prior.commodity==sample.commodity and prior.exact==sample.exact then
                prior.depth=nil;break
            end
        end
    end
    history[#history+1]=sample
    while #history>20 do table.remove(history,1) end
    if ns.Emit then ns.After("marketRepaint",function() ns.Emit("MARKET_UPDATED") end,.3) end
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
-- Buyers and sellers see the same build-filtered history. A partial result
-- can surface new stock after an empty/stale search, but cannot certify cost.
function M.History(key,link)
    local entries=ns.db and ns.db.market and ns.db.market[M.Scope()]
    local keyID=M.Key(key)
    local history={}
    if not entries or not keyID then return history end
    local identity=linkIdentity(link)
    if identity and tonumber(identity:match("^link:item:(%d+)"))~=key.itemID then return history end
    local exact=identity and entries[identity]
    local function add(source,specific)
        for i=source and #source or 0,1,-1 do
            local s=source[i]
            if ns.Forever.BuildMatches(s) and integer(s.time,0) and
                (specific and s.exact and M.Key(s.key)==keyID or not specific and s.commodity) then
                history[#history+1]=s
            end
        end
    end
    add(exact,true)
    if #history==0 and keyID==M.Key({itemID=key.itemID}) then add(entries[keyID],false) end
    return history
end
function M.BagPrice(item)
    if not ns.db or not ns.db.market then return end
    local key
    if item.bag and item.slot and ItemLocation and type(ItemLocation.CreateFromBagAndSlot)=="function" then
        local loc=ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)
        key=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",loc))
        if type(key)~="table" or ns.Safe(key.itemID)~=item.id or not M.Key(key) then key=nil end
    end
    local lookup=key or {itemID=item.id}
    local full,previous=comparable(lookup,item.link,not key)
    local age=full and ns.Safe(GetServerTime(),0)-full.time
    if full and full.lowest and age>=0 and age<=3600 then return full,previous end
    local entries=ns.db.market[M.Scope()]
    local identity=linkIdentity(item.link)
    local specific=entries and identity and entries[identity]
    local recent=specific and specific[#specific]
    if not recent or not recent.exact or not ns.Forever.BuildMatches(recent) or
        not recent.key or recent.key.itemID~=item.id or key and M.Key(key)~=M.Key(recent.key) then
        recent=M.Latest(lookup)
        if recent and not recent.commodity and not (key and recent.browse) then recent=nil end
    end
    if ns.Forever.BuildMatches(recent) and recent.lowest and
        (not full or recent.time>=full.time and recent~=full) then return recent,full end
    return full,previous
end
local function providerRead(fn,...)
    if type(fn)~="function" then return end
    local ok,value=pcall(fn,...)
    if ok then return ns.Safe(value) end
end
local function copper(value)
    return type(value)=="number" and value>0 and value<=1000000000000 and value or nil
end
-- Read-only fallback for item tooltips. Never mix older builds, market
-- snapshots or legacy observations into the search and cost APIs.
function M.TooltipPrice(item)
    if not ns.db or not ns.State.faction or not ns.Safe(GetRealmName()) or not ns.API.Client().supported then return end
    local identity=linkIdentity(item.link)
    if identity and tonumber(identity:match("^link:item:(%d+)"))~=item.id then return end
    local full,previous=M.BagPrice(item)
    local scope=M.Scope()
    local entries=ns.db.market and ns.db.market[scope]
    local base=entries and entries[M.Key({itemID=item.id})]
    local now=ns.Safe(GetServerTime(),0)
    local function valid(s)
        return type(s)=="table" and not s.classic and not s.referenceOnly and not s.reference
            and (s.ruleset==nil or s.ruleset=="forever") and integer(s.time,1) and s.time<=now
    end
    local function preview(s,low,kind)
        if not valid(s) or not copper(low) or full and full.time>=s.time then return end
        local old=not ns.Forever.BuildMatches(s)
        if old and full and not full.historical then return end
        full={time=s.time,lowest=low,build=s.build,historical=old,preview=kind}
        previous=nil
    end
    -- Commodity searches are stored under the base ID, even when the
    -- client gave a live bag slot a nonzero item level.
    if not full and base then
        for i=#base,1,-1 do
            local s=base[i]
            if valid(s) and s.commodity and ns.Forever.BuildMatches(s) then
                if s.complete or s.lowest then full=s;break end
            end
        end
    end
    local snapshot=ns.db.marketSnapshots and ns.db.marketSnapshots[scope]
    if snapshot and type(snapshot.lows)=="table" then
        local low=identity and snapshot.lows[identity] or snapshot.lows[item.id]
        if not full or not full.complete or full.browse or not full.lowest or now-full.time>3600 then
            preview(snapshot,low,"scan")
        end
    end
    if full and not full.historical then return full,previous end
    local function history(rows,exact)
        for i=rows and #rows or 0,1,-1 do
            local s=rows[i]
            if valid(s) and s.key and s.key.itemID==item.id and s.complete and not s.browse
                and (exact and s.exact or not exact and s.commodity) then
                if not ns.Forever.BuildMatches(s) then preview(s,s.lowest,"history") end
                break
            end
        end
    end
    if identity and entries then history(entries[identity],true) end
    history(base,false)
    return full,previous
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
    if info and (info.reagent or info.classID==7) and not (ns.Data.equipSlots or {})[info.equip] then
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
function M.Age(stamp)
    local age=integer(stamp,0) and ns.Safe(GetServerTime(),0)-stamp
    if not age or age<0 then return "time unknown",false end
    local mins=math.floor(age/60)
    local label=mins<1 and "now" or mins<60 and mins.."m" or mins<1440 and math.floor(mins/60).."h" or math.floor(mins/1440).."d"
    return (age>3600 and "stale, " or "")..label,age<=3600
end

-- These provider APIs may supply a price but do not attest to its
-- originating build and faction. Never promote one to a local buyout.
function M.Reference(item)
    if not ns.API.Client().supported or not ns.Safe(GetRealmName()) or not ns.State.faction then return end
    local value,days,name=auctionatorPrice(item)
    if value then
        local age=type(days)=="number" and days>=0 and days<math.huge and math.floor(days).."d"
        return value,name..(age and " "..age or "")
    end
    return tsmPrice(item)
end
function M.AppendBagPrice(tooltip,item)
    if not tooltip or not ns.db or not item or not integer(item.id,1) or not ns.API.Client().supported then return end
    if item.bound or item.auctionable==false then return end
    if tooltip.tkMarketBlocked==item.id then return end
    if not item.native and item.bag and item.slot and C_Container and C_Container.GetContainerItemInfo then
        local live=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",item.bag,item.slot))
        if type(live)~="table" or ns.Safe(live.isBound)~=false or ns.Safe(live.itemID)~=item.id then return end
        if item.link and not M.SameLink(ns.Safe(live.hyperlink),item.link) then return end
    end
    if ns.db.settings and ns.db.settings.auctionHover==false and not ns.TooltipDetails() then return end
    local info=item.info or (ns.API.Item and ns.API.Item(item.link or item.id,nil,true))
    local bind=Enum and Enum.ItemBind
    if info and ((bind and info.bind~=nil and (info.bind==bind.OnAcquire or info.bind==bind.Quest)) or info.classID==12) then return end
    local marker=linkIdentity(item.link) or item.id
    if tooltip.tkMarketPrice==marker then return end
    local sample,prior=M.TooltipPrice(item)
    local expanded=ns.TooltipDetails()
    local age,fresh=M.Age(sample and sample.time)
    local preview=sample and sample.preview
    local partial=sample and not preview and (not sample.complete or sample.browse)
    if sample and sample.historical then fresh=false end
    local value=sample and sample.lowest
    local money=ns.Gold.Format
    local external,provider
    if expanded or not value or not fresh or partial then external,provider=M.Reference(item) end
    tooltip.tkMarketPrice=marker
    local text
    if value and preview then
        local source=sample.historical and "AH history" or "AH scan"
        local build=sample.historical and (sample.build and ", old build "..sample.build or ", unverified build") or ""
        text=source.."  "..money(math.ceil(value)).." each  ("..age..build..")"
    elseif value then
        local kind=sample.browse and "AH browse" or sample.exact and "AH exact" or "AH"
        text=kind.."  "..money(math.ceil(value))..(sample.browse and " low" or " each")
        if not sample.browse and integer(item.count,2) then
            local total,why,units=M.PurchaseCost(sample.key,item.link,item.count)
            if total and not partial and fresh then
                text=text.." / "..(why and "~" or "")..money(total).." for "..(units or item.count)
            else
                text=text.." / ~"..money(math.ceil(value*item.count)).." at low"
            end
        end
        text=text.."  ("..age..(partial and ", partial" or "")..")"
    elseif sample then
        text=(partial and "AH  Incomplete search" or "AH  No buyouts").." ("..age..")"
    elseif not external then
        text=ns.Auction and ns.Auction.snapshotJob and "AH  Refreshing prices..."
            or ns.Auction and ns.Auction.open and "AH  No price - search this item or click Refresh prices"
            or "AH  No price - visit an auctioneer to refresh"
    end
    if text then tooltip:AddLine(text,.96,.81,.48,true) end
    if external and (expanded or not value or not fresh) then
        tooltip:AddLine(provider.."  "..money(math.ceil(external)).." (market unverified)",.80,.78,.68,true)
    end
    if info and info.sellPriceKnown and integer(info.sellPrice,1) and (expanded or not item.native) then
        tooltip:AddLine("Vendor  "..money(info.sellPrice).." each",.79,.76,.68,true)
    end
    if not expanded then return end
    if preview then
        tooltip:AddLine("Observed asking price. Search at the auctioneer for current listings and quantities.",.65,.8,1,true)
    elseif sample and value then
        local supply=sample.missingDepth or not sample.available
        tooltip:AddLine((partial and "Partial" or "Full").." local search - "..(supply and "quantity unknown" or sample.available.." listed"),.65,.8,1,true)
        if prior and prior.lowest and prior.time<=sample.time then
            local change=value-prior.lowest
            tooltip:AddLine("Previous low  "..money(math.ceil(prior.lowest)).."  ("..
                (change==0 and "unchanged" or (change<0 and "down " or "up ")..money(math.ceil(math.abs(change))))..")",.8,.8,.72,true)
        end
    end
    if M.CraftPreview then
        local cost,margin=M.CraftPreview(item.id)
        if cost then tooltip:AddLine("Est. materials  "..money(cost)..(margin and "  /  before fees "..money(margin) or ""),.72,.88,.72,true) end
    end
end
-- The native item post-call covers inventory, bank, loot and quest
-- previews. Never spawn a search, fetch an uncached item or change a slot.
function M.NativeHover(tooltip,data)
    if not ns.char or not ns.db or not tooltip or not data then return end
    if tooltip~=GameTooltip and tooltip~=ItemRefTooltip and tooltip~=ShoppingTooltip1 and tooltip~=ShoppingTooltip2 then return end
    local id=ns.Safe(data.id)
    local owner=tooltip.GetOwner and tooltip:GetOwner()
    local item={id=id,link=ns.Safe(data.hyperlink),native=true}
    if not item.link and tooltip.GetItem then
        local ok,_,link=pcall(tooltip.GetItem,tooltip)
        if ok then item.link=ns.Safe(link) end
    end
    if not integer(id,1) and type(item.link)=="string" then
        id=tonumber(item.link:match("item:(%d+)"));item.id=id
    end
    if not integer(id,1) then return end
    local function block() tooltip.tkMarketBlocked=id end
    if item.link and (type(item.link)~="string" or tonumber(item.link:match("item:(%d+)"))~=id) then return block() end
    if owner and (owner.tkLockSlot or type(owner.GetBagID)=="function" and type(owner.GetID)=="function") then
        local bag=owner.tkLockSlot and owner.bag or providerRead(owner.GetBagID,owner)
        local slot=owner.tkLockSlot and owner.slot or providerRead(owner.GetID,owner)
        if type(bag)=="number" and integer(slot,1) then
            local live=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",bag,slot))
            if type(live)=="table" then
                if ns.Safe(live.itemID)~=id or ns.Safe(live.isBound)~=false then return block() end
                if item.link and live.hyperlink and not M.SameLink(item.link,ns.Safe(live.hyperlink)) then return block() end
                item.bag,item.slot,item.count=bag,slot,ns.Safe(live.stackCount)
                item.link=ns.Safe(live.hyperlink) or item.link
                item.boundKnown=ns.Safe(live.isBound)==false
            else
                local saved=ns.State.bagLookup and ns.State.bagLookup[bag..":"..slot]
                if not saved or saved.id~=id or saved.bound~=false or not saved.boundKnown
                    or not M.SameLink(item.link,saved.link) then return block() end
                item.count=saved.count
            end
        end
    end
    local guid=ns.Safe(data.guid)
    if type(guid)=="string" then
        local loc=ns.Safe(ns.API.Call("C_Item","GetItemLocation",guid))
        if loc then
            if ns.Safe(ns.API.Call("C_Item","GetItemID",loc))~=id or ns.Safe(ns.API.Call("C_Item","IsBound",loc))~=false then return block() end
            local current=ns.Safe(ns.API.Call("C_Item","GetItemLink",loc))
            if item.link and current and not M.SameLink(item.link,current) then return block() end
            item.link=current or item.link
            item.count=ns.Safe(ns.API.Call("C_Item","GetStackCount",loc)) or item.count
        end
    end
    tooltip.tkMarketBlocked=nil
    M.AppendBagPrice(tooltip,item)
end
if TooltipDataProcessor and Enum and Enum.TooltipDataType and TooltipDataProcessor.AddTooltipPostCall then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item,M.NativeHover)
end
for _,tooltip in pairs({GameTooltip,ItemRefTooltip,ShoppingTooltip1,ShoppingTooltip2}) do
    if tooltip.HookScript then tooltip:HookScript("OnTooltipCleared",function(self) self.tkMarketPrice=nil;self.tkMarketBlocked=nil end) end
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
    if not sample.lowest or age<0 or age>3600 then
        local history=M.History(key,link)
        local recent=history[1]
        if recent and recent~=sample and recent.time>sample.time and recent.lowest and not recent.complete then
            return nil,"Partial results",nil,recent.time
        end
    end
    if age<0 or age>3600 then return nil,"Stale price",nil,sample.time end
    if not sample.lowest then return nil,"No buyouts",nil,sample.time end
    local delta
    if previous and previous.lowest and previous.time<=sample.time then delta=sample.lowest-previous.lowest end
    return sample.lowest,nil,delta,sample.time
end
-- Commodity quantities are divisible. Ordinary buyouts are whole lots.
-- Return copper, uncertainty (nil for verified depth), units purchased.
function M.PurchaseCost(key,link,need)
    if not integer(need,1) or need>2147483647 then return nil,"Invalid quantity" end
    local low,problem=M.Quote(key,link)
    if not low then return nil,problem end
    local sample=comparable(key,link)
    if not sample.depth or sample.missingDepth then
        return math.ceil(low*need),"Estimate - quantity unknown"
    end
    if (sample.available or 0)<need then return nil,"Only "..(sample.available or 0).." available" end
    if sample.commodity then
        local remaining,total=need,0
        for _,lot in ipairs(sample.depth) do
            local take=math.min(remaining,lot.count)
            total=total+lot.unit*take
            remaining=remaining-take
            if remaining==0 then return total,nil,need end
        end
        return nil,"Incomplete search"
    end
    -- Capped 0/1 knapsack. Oversupply counts at the full buyout price.
    -- Never do work proportional to an arbitrary user-entered large quantity.
    if need>512 then
        local count,cost=0,0
        for _,lot in ipairs(sample.depth) do
            count=count+lot.count;cost=cost+lot.total
            if count>=need then return cost,"Estimate - whole lots",count end
        end
    end
    local costs,units={[0]=0},{[0]=0}
    for _,lot in ipairs(sample.depth) do
        for i=need-1,0,-1 do
            if costs[i] then
                local size,newCost=math.min(need,i+lot.count),costs[i]+lot.total
                if not costs[size] or costs[size]>newCost or
                    (costs[size]==newCost and units[size]>units[i]+lot.count) then
                    costs[size],units[size]=newCost,units[i]+lot.count
                end
            end
        end
    end
    return costs[need],nil,units[need]
end
function M.MaterialCost(materials)
    if type(materials)~="table" then return nil,1 end
    local cost,missing,estimate=0,0,false
    for id,n in pairs(materials) do
        local price,why
        if integer(id,1) and integer(n,1) then price,why=M.PurchaseCost({itemID=id},nil,n) end
        if type(price)=="number" and price>0 and cost+price<math.huge then
            cost=cost+price;estimate=estimate or why~=nil
        else missing=missing+1 end
    end
    if missing==0 then return cost,nil,estimate end
    return nil,missing
end

-- Only recipes from this character's live, fixed-output schematics enter
-- the reverse index. Compare input costs per output, before fees or procs.
function M.CraftPreview(id)
    local R=ns.GearRequirements
    local rows=R and R.CraftOutputs and R.CraftOutputs(id)
    if not rows then return end
    local best,recipe
    for spell,r in pairs(rows) do
        local cost=M.MaterialCost(r.fixed)
        if cost and (not best or cost/r.yield<best) then best=cost/r.yield;recipe=spell end
    end
    if not best then return end
    local low=M.Quote({itemID=id})
    return math.ceil(best),low and math.floor(low-best),recipe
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
