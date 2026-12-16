local ns=dofile("tests/load.lua")
local A,B,U=ns.Auction,ns.Inventory,ns.UI
ns.State.faction="Alliance"
local link="|cff0070dd|Hitem:123:4:5|h[Test]|h|r"
local key={itemID=123,itemLevel=21,itemSuffix=4,battlePetSpeciesID=0}
ns.State.bags={{id=123,bag=0,slot=1,link=link}}
local calls,last,combat,ready,full,cleared=0,nil,false,true,false,false
local timers={}
Enum={AuctionHouseSortOrder={Price=0}}
C_Timer={After=function(_,cb) timers[#timers+1]=cb end}
ns.After=function(_,cb) cb() end
ns.Gold.Format=tostring
function InCombatLockdown() return combat end
function GetCursorInfo() return "item",123,link end
function ClearCursor() cleared=true end
ItemLocation={CreateFromBagAndSlot=function(_,bag,slot) return slot end}
C_Container={GetContainerItemInfo=function() return {hyperlink=link} end}
C_AuctionHouse={
    GetItemKeyFromItem=function() return key end,
    IsThrottledMessageSystemReady=function() return ready end,
    SendSearchQuery=function(k) calls=calls+1;last=k end,
    GetNumCommoditySearchResults=function() return 2 end,
    GetCommoditySearchResultInfo=function(id,i) return {unitPrice=i==1 and 100 or 5,quantity=i} end,
    HasFullCommoditySearchResults=function() return full end,
    GetNumItemSearchResults=function() return 2 end,
    GetItemSearchResultInfo=function(_,i)
        if i==1 then return {buyoutAmount=800,quantity=2,itemLink=link} end
        return {buyoutAmount=2,quantity=2,itemLink="|Hitem:123:6:7|h[Other]|h"}
    end,
    HasFullItemSearchResults=function() return full end
}
local noop=function() end
local function widget()
    local f={scripts={}}
    function f:SetScript(name,cb) self.scripts[name]=cb end
    function f:SetText(value)
        self.text=value
        if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self) end
    end
    function f:GetText() return self.text or "" end
    function f:GetStringHeight() return 16 end
    function f:SetEnabled(v) self.enabled=v end
    function f:Hide() self.visible=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
    function f:Show() self.visible=true end
    function f:IsShown() return self.visible end
    return setmetatable(f,{__index=function(_,k) if k:find("^%u") then return noop end end})
end
U.Panel,U.Label,U.Edit,U.Tooltip=widget,widget,widget,noop
U.Button=function(_,label,_,fn) local b=widget();b.click=fn;return b end
AuctionHouseFrame=widget()
local function event(name,...)
    for _,fn in ipairs(ns.events[name] or {}) do fn(...) end
end
event("AUCTION_HOUSE_SHOW")
assert(B.priceButton)
B.priceButton.click()
local panel=B.priceWindow
assert(panel.visible and calls==0)
panel.item.scripts.OnReceiveDrag(panel.item)
assert(panel.item:GetText()==link and cleared and calls==0)
panel.search.click()
assert(calls==1 and last.itemSuffix==4 and panel.cancel.enabled)
event("ITEM_SEARCH_RESULTS_UPDATED",{itemID=12})
assert(panel.offers.text=="" and panel.cancel.enabled)
event("ITEM_SEARCH_RESULTS_UPDATED",key)
assert(panel.status.text:find("partial") and panel.offers.text:find("400 each") and not panel.offers.text:find("1 each"))
assert(not ns.Market.Quote(key,link))
panel.cancel.click()
full=true
event("ITEM_SEARCH_RESULTS_UPDATED",key)
assert(not panel.cancel.enabled and panel.search.enabled and not A.search and not ns.Market.Quote(key,link))
panel.search.click()
event("ITEM_SEARCH_RESULTS_UPDATED",key)
assert(ns.Market.Quote(key,link)==400 and panel.status.text=="Exact link")
panel.item:SetText("456")
panel.search.click()
assert(calls==3 and last.itemID==456 and not last.itemLink)
event("COMMODITY_SEARCH_RESULTS_UPDATED",456)
assert(panel.status.text=="Commodity" and panel.offers.text:find("^5 each") and ns.Market.Quote({itemID=456})==5)
panel.item:SetText("no |Hitem:222|h[fake]|h")
panel.search.click()
assert(calls==3 and not panel.cancel.enabled)
panel.item:SetText("456")
combat=true;panel.search.click()
combat=false;ready=false;panel.search.click()
assert(calls==3 and panel.search.enabled)
ready=true;panel.search.click()
timers[#timers]()
assert(panel.status.text:find("timed out") and not A.search)
panel.search.click()
B.priceButton.click()
assert(not panel.visible and not A.search)
B.priceButton.click()
A.Find({key=key,link=link})
panel.cancel.click()
assert(A.search and A.search.requestedLink==link,"panel cancellation must leave other queries alone")
event("AUCTION_HOUSE_CLOSED")
assert(not A.open and not panel.visible and not A.search)
print("Auction panel drag, explicit lookup, exact link, partial and complete prices, abort and timeout passed")
