-- Exercise the price tool callbacks with manual browse and depth events.
local ns=dofile("tests/load.lua")
local M,V,U,A,P=ns.Main,ns.AuctionView,ns.UI,ns.Auction,ns.Market
local buttons,tabs,edits,lines
local function noop() end
local function widget()
    local f={scripts={},enabled=true}
    function f:SetScript(tag,cb) self.scripts[tag]=cb end
    function f:SetEnabled(v) self.enabled=v end
    function f:SetText(text) self.text=text end
    function f:GetText() return self.text end
    function f:GetHeight() return 28 end
    function f:GetStringHeight() return 16 end
    function f:CreateTexture() return widget() end
    function f:IsShown() return true end
    return setmetatable(f,{__index=function(_,k) if k:find("^%u") then return noop end end})
end
U.main,M.scroll,M.body=widget(),widget(),widget()
M.tab="Character";M.sub="Equipment"
V.frame,V.scroll,V.body,V.back=widget(),widget(),widget(),widget()
V.scroll.GetHeight=function() return 461 end
V.body.GetWidth=function() return 1004 end
U.Release=noop
U.Item,U.Tooltip=noop,noop
U.New=widget
U.Edit=function(_,_,value,fn)
    local e=widget();e.text=value;e.submit=fn
    edits[#edits+1]=e;return e
end
U.Placeholder=function(e,h) e.placeholder=widget();edits[h]=e end
U.Button=function(_,name,_,fn)
    local b=widget();b.click=fn;buttons[name]=b;return b
end
U.Label=function(_,text) lines[#lines+1]=text;return widget() end
U.Options=function(_,values,_,_,fn)
    for _,v in ipairs(values) do tabs[v.label]=function() fn(v.value) end end
    return widget()
end
local function render()
    buttons,tabs,edits,lines={},{},{},{}
    V.Render()
end
M.Render=render
M.QueueJournalRefresh=noop
local function click(name)
    assert(buttons[name] and buttons[name].enabled,name)
    buttons[name].click()
    render()
end
local function typein(h,text)
    local f=assert(edits[h],h)
    f:SetText(text);f.scripts.OnTextChanged(f,true)
end
local function contains(text)
    assert(table.concat(lines,";"):find(text,1,true),table.concat(lines,";"))
end
local function event(name,...)
    for _,fn in ipairs(ns.events[name] or {}) do fn(...) end
    render()
end
local now,ready,combat,full,lookups=100,true,false,false,0
local results,query,timers={},nil,{}
function GetServerTime() return now end
function GetTime() return now end
function InCombatLockdown() return combat end
ns.State.faction="Alliance";ns.State.bags={}
ns.After=function(_,fn) fn() end
ns.Gold.Format=tostring
ns.API.Item=function(id) return {name="Ore",sellPriceKnown=true,sellPrice=5} end
Enum={AuctionHouseSortOrder={Price=0}}
C_Timer={After=function(_,cb) timers[#timers+1]=cb end}
local key={itemID=100}
C_AuctionHouse={
    IsThrottledMessageSystemReady=function() return ready end,
    SendBrowseQuery=function(q) query=q;lookups=lookups+1 end,
    GetBrowseResults=function() return results end,
    GetItemKeyInfo=function() return {itemName="Ore",isCommodity=true} end,
    HasFullBrowseResults=function() return full end,
    RequestMoreBrowseResults=function() lookups=lookups+1 end,
    SendSearchQuery=function(k) assert(k.itemID==100);lookups=lookups+1 end,
    GetNumCommoditySearchResults=function()return 2 end,
    GetCommoditySearchResultInfo=function(_,i)
        if i==1 then return {unitPrice=1000,quantity=99} end
        return {unitPrice=100,quantity=1}
    end,
    HasFullCommoditySearchResults=function()return full end
}
local input="Item name, link or ID"
render()
assert(not buttons["Scan market"].enabled)
typein(input,"100");click("Search")
assert(V.tab=="Market" and lookups==0)
typein("Qty","20");click("Save")
assert(#A.Saved()==1 and A.Saved()[1].quantity==20)
click("Watch");tabs.Watchlist()
assert(V.tab=="Watchlist" and A.Saved()[1].watch)
event("AUCTION_HOUSE_SHOW")
ready=false;click("Scan market")
assert(not query and not A.browse)
ready=true
typein(input,"Ore");click("Search")
assert(query.searchString=="Ore" and #query.sorts==1 and lookups==1 and V.busy)
results={{itemKey=key,minPrice=1,totalQuantity=100}}
event("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
assert(V.tab=="Market" and not P.Quote(key))
contains("Browse low")
click("More");assert(lookups==2)
full=true;event("AUCTION_HOUSE_BROWSE_RESULTS_ADDED")
assert(not A.browse)
click("Check price")
A.CancelPriceLookup()
assert(A.search and A.search.journal,"Closing the small AH panel must keep the journal request alive")
event("COMMODITY_SEARCH_RESULTS_UPDATED",100)
contains("19100 for 20")
tabs.History();contains("100 listed")
tabs.Selling();contains("Vendor  5")
assert(P.PurchaseCost(key,nil,20)==19100)
tabs.Shopping();contains("20 wanted  /  19100")
now=3800;render();contains("Stale price")
click("Scan market");assert(query.searchString=="")
results={};for i=1,240 do results[i]={itemKey={itemID=i},minPrice=100} end
event("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
assert(#V.market==200 and V.status:find("partial") and not A.browse)
click("Next");assert(V.first>1)
click("Scan market");timers[#timers]();render()
assert(not A.browse and V.status:find("timed out"))
click("Scan market");click("Stop");assert(not A.browse)
combat=true;click("Scan market");assert(not A.browse)
combat=false
ns.State.faction="Horde";render()
assert(not V.market and #A.Saved()==0)
ns.State.faction="Alliance";render()
assert(A.Saved()[1].watch and A.Saved()[1].quantity==20)
local recipes={[600]={[7]={fixed={[100]=1,[101]=7},yield=2,name="Bar"}}}
ns.GearRequirements.CraftOutputs=function(id) if id then return recipes[id] end;return recipes end
tabs.Recipes();click("Save ingredients")
assert(#A.Saved()==2 and A.Saved()[1].quantity==20 and A.Saved()[2].quantity==7)
tabs.Shopping();click("Remove");assert(#A.Saved()==1)
local gear="|cff0070dd|Hitem:400:0:0:0:0:0:-1|h[Bracers]|h|r"
local gearKey={itemID=400,itemLevel=22,itemSuffix=-1}
ns.State.bags={{id=400,bag=0,slot=7,link=gear,bound=false,boundKnown=true}}
ItemLocation={CreateFromBagAndSlot=function(_,_,slot)return slot end}
C_Container={GetContainerItemInfo=function() return {hyperlink=gear,isBound=false} end}
C_AuctionHouse.SearchForItemKeys=function(keys) assert(#keys==1 and keys[1].itemSuffix==-1) end
C_AuctionHouse.GetItemKeyFromItem=function(slot) assert(slot==7);return gearKey end
C_AuctionHouse.GetItemKeyInfo=function()return {isCommodity=false} end
results={{itemKey=gearKey,minPrice=356}}
click("Scan bags")
assert(A.bagBrowse)
event("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
assert(not A.bagBrowse and not P.Quote(gearKey,gear))
contains("Browse low  356")
click("Watch")
assert(A.Saved()[2].key.itemSuffix==-1 and A.Saved()[2].watch)
click("Scan bags")
timers[#timers]();render()
assert(not A.bagBrowse and V.status:find("timed out"))
event("AUCTION_HOUSE_CLOSED")
assert(not V.busy and not buttons["Scan market"].enabled)
local calls=lookups
U.CloseSubpage=noop;U.RaisePlayWindow=noop
M.tab="Character";M.sub="Equipment";V.scope=nil
M.scroll.GetVerticalScroll=function() return 0 end
M.body.GetHeight=function() return 450 end
assert(M.OpenAuctionItem(gear) and M.tab=="Character" and M.sub=="Equipment" and V.tab=="Market")
assert(V.query==gear and #V.market==1 and V.market[1].key.itemSuffix==-1)
assert(lookups==calls and not A.search and not A.browse)
assert(not M.OpenAuctionItem("broken link"))
tabs.History()
assert(M.OpenAuctionShopping() and V.tab=="Shopping")
V.Back()
assert(V.tab=="Market" and V.details=="History" and V.market[1].key.itemSuffix==-1)
assert(M.OpenAuctionItem("100") and V.market[1].key.itemID==100 and lookups==calls)
print("Price tool browse, watch, cost, history, missing/expired, scope, timeout and shopping passed")
