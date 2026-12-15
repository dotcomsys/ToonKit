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
function M.Record(key,rows,complete,commodity,link,browse)
    local identity=M.Key(key);if not identity or not ns.db then return end
    ns.db.market=ns.db.market or {};local scope=M.Scope();ns.db.market[scope]=ns.db.market[scope] or {}
    local entries=ns.db.market[scope];local sample={time=ns.Safe(GetServerTime(),0),complete=complete==true,commodity=commodity==true,browse=browse==true,offers=#rows,key=ns.Copy(key)}
    for _,r in ipairs(rows) do
        local value=ns.Safe(r.unitPrice)
        if type(value)=="number" and value>0 and value<math.huge and (not sample.lowest or value<sample.lowest) then sample.lowest=value end
    end
    local history=entries[identity] or {};entries[identity]=history;history[#history+1]=sample
    while #history>20 do table.remove(history,1) end
    local alias=not commodity and linkIdentity(link)
    if alias then
        local saved=entries[alias] or {}
        saved[#saved+1]=sample
        while #saved>20 do table.remove(saved,1) end
        entries[alias]=saved
    end
    ns.After("marketHistoryPrune",function()
        local keys={};for k,v in pairs(entries) do keys[#keys+1]={key=k,time=v[#v] and v[#v].time or 0} end
        if #keys>500 then
            table.sort(keys,function(a,b) return a.time<b.time end)
            for i=1,#keys-500 do entries[keys[i].key]=nil end
        end
    end)
end
function M.BagPrice(item)
    if not ns.db.market then return end
    local key
    if item.bag and item.slot and ItemLocation and type(ItemLocation.CreateFromBagAndSlot)=="function" then
        key=ns.Safe(ns.API.Call("C_AuctionHouse","GetItemKeyFromItem",ItemLocation:CreateFromBagAndSlot(item.bag,item.slot)))
    end
    local exact=type(key)=="table" and ns.Safe(key.itemID)==item.id and M.Latest(key)
    local entries=ns.db.market[M.Scope()]
    local alias=entries and entries[linkIdentity(item.link)]
    local saved=alias and alias[#alias]
    if saved and (not exact or saved.time>exact.time) then exact=saved end
    local commodity=M.Latest({itemID=item.id})
    if not (commodity and commodity.commodity) then return exact end
    if exact and exact.time>=commodity.time then return exact end
    return commodity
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
    local marker=item.link or item.id
    if tooltip.tkMarketPrice==marker then return end
    tooltip.tkMarketPrice=marker
    if item.boundKnown and item.bound then
        tooltip:AddLine("AH price unavailable for bound items.",.7,.7,.7,true)
        return
    end
    local sample=M.BagPrice(item)
    local provider
    if not sample or not sample.lowest then
        local price,days,source=auctionatorPrice(item)
        if price then
            sample={lowest=price}
            provider=source.." last scan"
            if type(days)=="number" and days>=0 and days<math.huge then
                provider=provider..(days<1 and " · today" or " · "..math.floor(days).."d ago")
            end
        else
            local estimate,label=tsmPrice(item)
            if estimate then sample={lowest=estimate};provider=label end
        end
    end
    if not sample then
        tooltip:AddLine(ns.Auction and ns.Auction.open and "AH price unknown. Use Bags > Options > More tools > Check bag AH prices." or "AH price unknown. Open the auction house to look it up.",.7,.7,.7,true)
        return
    end
    local context=provider
    if not context then
        local minutes=math.floor(math.max(0,ns.Safe(GetServerTime(),sample.time)-sample.time)/60)
        local age=minutes<1 and "just now" or minutes<60 and minutes.."m ago"
            or minutes<1440 and math.floor(minutes/60).."h ago" or math.floor(minutes/1440).."d ago"
        context=age..(sample.complete and "" or " · partial results")
    end
    local text=provider and "AH price · " or sample.browse and "AH browse minimum · " or "AH lowest observed buyout · "
    if sample.lowest then
        text=text..ns.Gold.Format(math.ceil(sample.lowest))
        if not sample.browse then
            text=text.." each"
            if (item.count or 1)>1 then text=text.." · "..ns.Gold.Format(math.ceil(sample.lowest*item.count)).." per stack" end
        end
    else text="AH · no buyouts observed" end
    tooltip:AddLine(text.." · "..context,.9,.8,.55,true)
end
if GameTooltip and GameTooltip.HookScript then
    GameTooltip:HookScript("OnTooltipCleared",function(self) self.tkMarketPrice=nil end)
end
function M.Latest(key)
    local identity=M.Key(key);local history=identity and ns.db and ns.db.market and ns.db.market[M.Scope()] and ns.db.market[M.Scope()][identity]
    return history and history[#history]
end
