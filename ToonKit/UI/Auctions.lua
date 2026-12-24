local addonName, ns = ...
local M,U,A,P=ns.Main,ns.UI,ns.Auction,ns.Market
local V={history={}};ns.AuctionView=V
local function refresh()
    if not V.frame or not V.frame:IsShown() then return end
    ns.After("priceToolRefresh",function()
        if V.frame:IsShown() then
            local focus=type(GetCurrentKeyBoardFocus)=="function" and GetCurrentKeyBoardFocus()
            for _=1,8 do
                if not focus then break end
                if focus==V.body then V.pending=true;return end
                focus=focus.GetParent and focus:GetParent()
            end
            V.Render()
        end
    end,.2)
end
ns.Listen("MARKET_UPDATED",refresh)
ns.Listen("STATE_CHANGED",function(kind) if ns.Changed(kind,"inventory","identity") then refresh() end end)
ns.Listen("PROFESSION_DATA_CHANGED",refresh)
ns.Listen("ITEM_DATA_READY",function(ids)
    if V.frame and V.frame:IsShown() and type(ids)=="table" and V.visible then
        for id in pairs(V.visible) do if ids[id] then refresh();return end end
    end
end)
ns.On("AUCTION_HOUSE_SHOW",refresh)
ns.On("AUCTION_HOUSE_CLOSED",function() V.busy=nil;V.status=nil;refresh() end)

local function identity(row)
    return P.Key(row.key).."|"..(row.link and row.link:match("|H(item:[^|]+)|h") or "")
end
local function money(value) return ns.Gold.Format(math.ceil(value)) end
local function quantity(row) return row.quantity or 1 end
local function label(row,load)
    local info=ns.API.Item(row.link or row.key.itemID,nil,not load)
    return row.name or info and info.name or row.link and row.link:match("|h%[(.-)%]|h")
        or "Item #"..row.key.itemID,info
end
local function reset(tab)
    V.tab=tab;V.first=1;V.filter="";V.choice=nil;V.details="Prices";V.offset=0
end
local function selected(row)
    V.choice=identity(row);V.qty=tostring(quantity(row));V.offset=0
end
local function setStatus(message)
    V.status=message;refresh()
end
local function search(row)
    local who=identity(row)
    V.snapshot=nil
    A.Find(row,function(status,offers,pending,key,commodity,complete)
        V.busy=pending
        if key then
            V.snapshot={who=who,offers=offers,stamp=GetServerTime(),status=status,complete=complete}
        end
        setStatus(status)
    end)
end
local function browse(text,more)
    A.Browse(text,function(status,rows,busy)
        V.busy=busy
        if rows then
            if not more then reset("Market") end
            V.market,V.text=rows,text
        end
        setStatus(status)
    end,more)
end
local function submit(text)
    text=text:match("^%s*(.-)%s*$")
    if text=="" then return setStatus("Enter an item name, link or ID. Use Scan market to browse.") end
    local row=A.SearchItem(text)
    if not row then
        if text:find("|",1,true) or tonumber(text) then return setStatus("Enter one valid item link or ID.") end
        return browse(text)
    end
    reset("Market");V.market={row};selected(row)
    if A.open then search(row) else setStatus("Showing saved prices. Visit an auctioneer to refresh.") end
end

-- Lists use the existing per-character shopping rows. Watching an item
-- never changes a saved shortage or merges a different suffix.
local function roster()
    local list,saved,seen={},{},{}
    local function add(row)
        local id=identity(row)
        if not seen[id] then seen[id]=true;list[#list+1]=row end
    end
    for _,r in ipairs(A.Saved()) do
        if P.Key(r.key) then
            saved[identity(r)]=r
            if V.tab=="Shopping" or V.tab=="Watchlist" and r.watch then add(r) end
        end
    end
    if V.tab=="Bags" then
        for _,item in ipairs(ns.State.bags or {}) do
            if item.id and item.link and item.bound==false and item.boundKnown then
                local row=A.SearchItem(item.link,item)
                if row and not row.baseOnly then
                    row.name=item.name
                    local preview=P.Latest(row.key)
                    if ns.Forever.BuildMatches(preview) and preview.browse then
                        row.low,row.stamp=preview.lowest,preview.time
                    end
                    add(row)
                end
            end
        end
    elseif V.tab=="Market" then
        for _,r in ipairs(V.market or {}) do add(r) end
    elseif V.tab=="Crafting" then
        for id,recipes in pairs(ns.GearRequirements.CraftOutputs()) do
            local _,recipe=next(recipes)
            add({key={itemID=id},name=recipe and recipe.name})
        end
        table.sort(list,function(a,b) return a.key.itemID<b.key.itemID end)
    end
    local matches={}
    for _,row in ipairs(list) do
        local id=identity(row)
        if saved[id] and saved[id]~=row then row.quantity=saved[id].quantity end
        if V.filter=="" or label(row,false):lower():find(V.filter:lower(),1,true)
            or tostring(row.key.itemID):find(V.filter,1,true) then
            matches[#matches+1]=row
        end
    end
    return matches,saved
end
local function place(widget,x,y)
    widget:SetPoint("TOPLEFT",x,-y)
    return widget
end
local function panel(x,y,w,h,role)
    local frame=place(U.New("Frame",V.body,nil,"ah:"..role),x,y)
    frame:SetSize(w,h)
    frame.bg=frame.bg or frame:CreateTexture(nil,"BACKGROUND")
    frame.bg:SetAllPoints();frame.bg:SetColorTexture(.067,.047,.028,.84)
    return frame
end
local function button(frame,x,y,w,name,fn,enabled,tip)
    local b=place(U.Button(frame,name,w,fn),x,y)
    b:SetEnabled(enabled~=false)
    if tip then U.Tooltip(b,name,{tip}) end
    return b
end
-- Keep drag handlers on their own pooled field, so switching pages
-- never leaves an auction drag handler on an unrelated edit box.
local function input(frame,x,y,w,field,hint,fn)
    local e=place(U.Edit(frame,w,V[field],fn),x,y)
    U.Placeholder(e,hint)
    e:SetScript("OnEditFocusLost",function()
        if V.pending then V.pending=nil;refresh() end
    end)
    e:SetScript("OnTextChanged",function(self,user)
        if user then V[field]=self:GetText() end
        self.placeholder:SetShown(self:GetText()=="")
    end)
    return e
end
local function entry(frame,x,y,w,text,font)
    return U.Label(frame,text,x,-y,w,font or "GameFontHighlightSmall")
end
local function controls(w)
    local bar=panel(8,8,w,68,"query")
    local query=input(bar,12,6,w-505,"query","Item name, link or ID",submit)
    query:SetScript("OnReceiveDrag",function(self)
        local kind,id,link=GetCursorInfo()
        if ns.Safe(kind)=="item" and type(ns.Safe(id))=="number" then
            V.query=type(ns.Safe(link))=="string" and link or tostring(id)
            self:SetText(V.query);ClearCursor()
        end
    end)
    local busy=V.busy or A.bagBrowse~=nil
    button(bar,w-480,4,101,"Search",function() query:ClearFocus();submit(query:GetText()) end,not busy)
    button(bar,w-371,4,119,"Scan bags",function()
        A.LookupBags(setStatus)
        if A.bagBrowse then reset("Bags");V.status=nil;V.Render() end
    end,not busy and A.open,"Check up to 100 bag keys per click. Browse lows are estimates.")
    button(bar,w-244,4,130,"Scan market",function() browse("") end,not busy and A.open,
        "Read a market preview. Search a name to narrow the results, then check an item for buyouts.")
    if A.browse and A.browse.more then
        button(bar,w-106,4,97,"More",function() browse(A.browse.text,true) end,true)
    else
        button(bar,w-106,4,97,"Stop",function()
            if A.browse then A.CancelBrowse()
            elseif A.search and A.search.journal then A.CancelPriceLookup("Search stopped.") end
        end,V.busy==true,"Stop waiting for the current market lookup.")
    end
    local status=A.bagBrowse and "Checking bag prices..." or V.status or
        (A.open and "Check a listing before buying. Prices are asks, not completed sales." or "Visit an auctioneer to scan or refresh listings.")
    local msg=entry(bar,12,40,w-24,P.Scope().."  /  "..status)
    local height=math.max(65,msg:GetStringHeight()+49)
    bar:SetHeight(height)
    return height+16
end
local blank={
    Shopping="Search for an item or open Bags. Save a quantity here or add shortages from Professions.",
    Watchlist="Choose Watch on an item to keep its saved quantity and review price changes here.",
    Crafting="Open your own profession to read learned recipes with fixed reagents and output.",
    Bags="Select an item with a verified unbound bag slot and auction key, or search by ID.",
    Market="Enter an item name at the auction house or look up an item ID or link anywhere."
}
local function listPane(frame,w,h,list,saved)
    input(frame,12,10,w-132,"filter","Filter names or IDs",function(value)
        V.filter=value;V.first=1;V.choice=nil;V.Render()
    end)
    button(frame,w-106,8,96,"Filter",function() V.first=1;V.choice=nil;V.Render() end)
    local size=math.max(1,math.floor((h-92)/51))
    if V.first>#list then V.first=1 end
    local last=math.min(#list,V.first+size-1)
    local current
    for i=V.first,last do
        local row=list[i]
        local who=identity(row)
        if who==V.choice then current=row end
    end
    if not current and list[V.first] then current=list[V.first];selected(current) end
    for i=V.first,last do
        local row=list[i]
        local who=identity(row)
        local name=label(row,true)
        local id=row.key.itemID
        V.visible[id]=true
        local b=place(U.New("Button",frame,nil,"auctionRow"),6,44+(i-V.first)*51)
        b:SetSize(w-12,49)
        b.shade=b.shade or b:CreateTexture(nil,"BACKGROUND")
        b.shade:SetAllPoints()
        if row==current then b.shade:SetColorTexture(.36,.23,.08,.8)
        else b.shade:SetColorTexture(.13,.1,.07,i%2==1 and .65 or .23) end
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD")
        b:SetScript("OnClick",function() selected(row);V.Render() end)
        U.Item(b,id,7,-8,32,row.link)
        local caption=entry(b,48,6,w-70,(saved[who] and saved[who].watch and "* " or "")..name,"GameFontNormal")
        caption:SetWordWrap(false)
        U.Tooltip(b,name,{"Select to compare prices."},row.link or ("item:"..id))
        local low,why=P.Quote(row.key,row.link)
        local detail=low and money(low).." each" or row.low and "Browse low  "..money(row.low).."  /  "..P.Age(row.stamp) or why
        if V.tab=="Shopping" or V.tab=="Watchlist" then
            local cost,reason=P.PurchaseCost(row.key,row.link,quantity(row))
            detail=quantity(row).." wanted  /  "..(cost and ((reason and "Est. " or "")..money(cost)) or reason)
        end
        entry(b,48,27,w-70,detail):SetWordWrap(false)
    end
    if #list==0 then entry(frame,14,51,w-28,V.filter~="" and "No matches. Clear the filter and press Enter." or blank[V.tab],"GameFontNormal") end
    if #list>size then
        button(frame,8,h-38,95,"Previous",function() V.first=math.max(1,V.first-size);V.Render() end,V.first>1)
        entry(frame,114,h-30,w-220,V.first.." - "..last.." of "..#list)
        button(frame,w-100,h-38,92,"Next",function() V.first=last+1;V.Render() end,last<#list)
    end
    return current
end
local function detailPane(frame,w,h,row,saved)
    if not row then
        entry(frame,18,20,w-36,"Auction House","GameFontNormalLarge")
        entry(frame,18,64,w-36,"Drag an item into the search box to compare it. At an auctioneer, search a name for live listings or scan your bags.","GameFontNormal")
        button(frame,18,143,180,"Crafting Materials",function() M.OpenReagentUses("") end)
        button(frame,210,143,155,"Open bags",function() ns.Inventory.Toggle() end)
        return h
    end
    local id,who=row.key.itemID,identity(row)
    local name,info=label(row,true)
    local old=saved[who]
    local low,why,delta,stamp=P.Quote(row.key,row.link)
    local history=P.History(row.key,row.link)
    U.Item(frame,id,14,-14,39,row.link)
    local title=entry(frame,66,12,w-238,row.link or name,"GameFontNormalLarge")
    local head=math.max(36,16+title:GetStringHeight())
    local marker=row.link and "Exact link" or row.key.itemSuffix and row.key.itemSuffix~=0 and "Suffix "..row.key.itemSuffix or "Item key"
    local preview=not low and P.TooltipPrice({id=id,link=row.link})
    if preview and preview.preview and preview.lowest then
        why=(preview.historical and "Historical low " or "Scan low ")..money(preview.lowest).." each"
        stamp=preview.time
    end
    local scope=entry(frame,66,head,w-88,marker.."  /  "..(low and money(low).." each" or why)..(stamp and "  /  "..P.Age(stamp) or ""))
    button(frame,w-155,13,140,"Check price",function() search(row) end,A.open and not V.busy and not A.bagBrowse,
        "Request the current buyouts for this item at an auctioneer.")
    local y=head+scope:GetStringHeight()+12
    local function save(watch)
        local n=tonumber(V.qty)
        if not n or n<1 or n>2147483647 or n~=math.floor(n) then return setStatus("Enter a positive whole quantity.") end
        local r=A.Save(row.key,row.link,n)
        if not r then return setStatus("Unable to save this search.") end
        if watch then r.watch=not r.watch end
        V.status=watch and (r.watch and "Watching item." or "Watch removed. Search saved.") or "Shopping list updated."
        V.Render()
    end
    entry(frame,14,y+6,52,"Want")
    local qty=input(frame,69,y+1,59,"qty","Qty",function() save(false) end)
    qty:SetNumeric(true)
    local bw=math.floor((w-165)/3)
    local height=button(frame,144,y,bw,old and "Update" or "Save",function() save(false) end):GetHeight()
    button(frame,150+bw,y,bw,old and old.watch and "Unwatch" or "Watch",function() save(true) end)
    button(frame,156+2*bw,y,bw,"Remove",function()
        if not old then return end
        for i,r in ipairs(A.Saved()) do if r==old then table.remove(A.Saved(),i);break end end
        V.status="Search removed.";V.Render()
    end,old~=nil,"Remove this saved search and its watch.")
    y=y+height+10
    local options={{label="Prices",value="Prices"},{label="History",value="History"},
        {label="Selling",value="Selling"},{label="Crafting",value="Crafting"}}
    local tabs=place(U.Options(frame,options,V.details,w-24,function(tab) V.details=tab;V.offset=0;V.Render() end,4),12,y)
    y=y+tabs:GetHeight()+10
    local function line(text,bold)
        local font=bold and "GameFontNormal" or "GameFontHighlightSmall"
        local t=entry(frame,16,y,w-32,text,font)
        y=y+math.max(17,t:GetStringHeight())+5
    end
    local function page(rows,format)
        local cap=math.max(1,math.floor((h-y-49)/24))
        if V.offset>=#rows then V.offset=0 end
        local last=math.min(#rows,V.offset+cap)
        for i=V.offset+1,last do line(format(rows[i])) end
        if #rows>cap then
            button(frame,15,y,95,"Previous",function() V.offset=math.max(0,V.offset-cap);V.Render() end,V.offset>0)
            button(frame,117,y,85,"Next",function() V.offset=last;V.Render() end,last<#rows)
            entry(frame,219,y+7,w-242,V.offset+1 .." - "..last.." of "..#rows)
            y=y+34
        end
    end
    if V.details=="History" then
        if #history==0 then line("No comparable history. Check a commodity or exact bag link at the auction house.") end
        if delta then line(delta==0 and "Low unchanged" or "Unit low "..(delta<0 and "down " or "up ")..money(math.abs(delta)),true) end
        page(history,function(r)
            return P.Age(r.time).."  /  "..(r.browse and "Browse" or r.complete and "Full" or "Partial")..
                "  /  "..(r.lowest and money(r.lowest) or "No buyouts")..(r.available and not r.missingDepth and "  /  "..r.available.." listed" or "")
        end)
    elseif V.details=="Selling" then
        if low then
            line("Lowest asking price  "..money(low).." per unit",true)
            line("Check competing stacks, deposits and fees in Sell. A listing is not a completed sale.")
        else line("Check a commodity or your exact item link before comparing sale prices.") end
        if info and info.sellPriceKnown then line("Vendor  "..money(info.sellPrice).." per unit") end
        local value,source=P.Reference({id=id,link=row.link or info and info.link,info=info})
        if value then line(source.."  "..money(value).." (market unverified)") end
        local vendor=P.Vendor(id)
        if vendor then line(vendor) end
    elseif V.details=="Crafting" then
        local cost,margin,spell=P.CraftPreview(id)
        local recipes=ns.GearRequirements.CraftOutputs(id)
        if not recipes then line("Open your profession to check learned, fixed-output recipes.")
        else
            if cost then line("Est. cost per item  "..money(cost)..(margin and "  /  Before fees  "..money(margin) or "  /  Check output price"),true)
            else line("Check input prices and available quantities to estimate the cost.") end
            local recipe=recipes[spell or next(recipes)]
            line((recipe.name or "Recipe").."  /  Makes "..recipe.yield)
            button(frame,15,y,180,"Save ingredients",function()
                if ns.GearRequirements.CraftOutputs(id)~=recipes then return setStatus("Recipes changed. Review again.") end
                for item,count in pairs(recipe.fixed) do
                    local r=saved[P.Key({itemID=item}).."|"]
                    if not r then A.Save({itemID=item},nil,count) end
                end
                setStatus("New ingredients saved for one craft. Existing quantities kept.")
            end)
            y=y+36
            local inputs={}
            for item in pairs(recipe.fixed) do inputs[#inputs+1]=item end
            table.sort(inputs)
            page(inputs,function(input)
                local n=recipe.fixed[input]
                local total,note=P.PurchaseCost({itemID=input},nil,n)
                return ns.GearRequirements.MaterialName(input,ns.API.Item(input)).." x "..n.."  /  "..(total and (note and "Est. " or "")..money(total) or note)
            end)
        end
    else
        local n=tonumber(V.qty)
        local bill,note,bought=P.PurchaseCost(row.key,row.link,n)
        if bill then
            line((note and "Est. " or "")..money(bill).." for "..(bought or n)..(n~=bought and bought and " in whole lots" or ""),true)
        else line(note,true) end
        local snap=V.snapshot and V.snapshot.who==who and V.snapshot
        local latest=history[1]
        if snap and (not latest or snap.stamp>=latest.time) then
            line(snap.status.."  /  "..P.Age(snap.stamp))
            if #snap.offers==0 then line("No buyouts in this sample.") end
            page(snap.offers,function(o)
                return money(o.unitPrice).." each"..(o.quantity and "  x "..o.quantity or "")..(o.buyout and "  /  "..money(o.buyout).." per lot" or "")
            end)
        elseif latest and latest.lowest then
            line((latest.browse and "Browse low" or latest.complete and "Full search low" or "Partial low").."  "..money(latest.lowest).."  /  "..P.Age(latest.time))
            page(latest.depth or {},function(lot)
                return money(lot.unit).." each  x "..lot.count..(lot.total and "  /  "..money(lot.total).." per lot" or "")
            end)
        elseif row.low and (not stamp or row.stamp>stamp) then
            line("Browse low  "..money(row.low).."  /  "..P.Age(row.stamp))
            line("Use Check price to see individual listings and quantities.")
        else line("Visit an auctioneer and select Check price. Use a bag item link for an exact equipment comparison.") end
    end
    return math.max(y+10,h)
end
local function currentScope()
    return P.Scope()..":"..tostring(ns.API.Client().build)
end
local function syncScope()
    local scope=currentScope()
    if V.scope~=scope then
        V.history={}
        V.scope=scope;V.status=nil;V.snapshot=nil;V.market=nil;V.query="";V.busy=nil
        reset(#A.Saved()>0 and "Shopping" or "Bags")
    end
end
-- Equipment and reward previews can open a saved price without issuing a
-- server request. Exact gear matching still requires a native auction key.
function M.OpenAuctionItem(link)
    local row=A.SearchItem(link)
    if not row then return false end
    return V.Show(function()
        syncScope()
        reset("Market")
        V.query=link;V.market={row};V.snapshot=nil
        selected(row)
        V.status=row.baseOnly and link:find("|Hitem:",1,true) and "Base item only. An exact equipment price needs a matching auction key."
            or "Showing saved prices. Check price at an auctioneer to refresh."
    end)
end
function M.OpenAuctionShopping()
    return V.Show(function()
        syncScope()
        reset("Shopping")
        if not V.busy then V.status=nil end
    end)
end
-- A requested price lookup leaves the current journal destination and
-- reading position alone. Reuse a single tool window from bags or the AH.
local reviewFields={"scope","tab","first","filter","query","choice","qty","details","offset","market","text"}
function V.Back()
    local previous=table.remove(V.history)
    if not previous or previous.scope~=currentScope() then V.frame:Hide();return end
    for _,key in ipairs(reviewFields) do V[key]=previous[key] end
    V.snapshot=nil
    if not V.busy then V.status=nil end
    V.Render()
end
function V.Show(prepare)
    if not V.frame then
        local f=U.Window(1000,614,"Price lookup and shopping","priceLookup")
        V.frame=f
        f:SetFrameStrata("DIALOG")
        V.back=U.Button(f,"Back",84,V.Back)
        V.back:SetPoint("TOPRIGHT",-50,-12)
        V.scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate")
        V.scroll:SetPoint("TOPLEFT",10,-50);V.scroll:SetPoint("BOTTOMRIGHT",-32,12)
        V.body=CreateFrame("Frame",nil,V.scroll)
        V.body._managed=true
        V.body:SetSize(958,552)
        V.scroll:SetScrollChild(V.body)
        f:SetScript("OnHide",function() V.history={};V.pending=nil end)
    elseif V.frame:IsShown() and prepare and V.scope==currentScope() then
        local previous={}
        for _,key in ipairs(reviewFields) do previous[key]=V[key] end
        table.insert(V.history,previous)
        if #V.history>12 then table.remove(V.history,1) end
    end
    if prepare then prepare() end
    V.frame:Show();V.scroll:SetVerticalScroll(0);V.Render()
    return true
end
function V.Render()
    V.pending=nil
    U.Release(V.body)
    syncScope()
    V.back:SetShown(#V.history>0)
    V.visible={}
    local width=V.body:GetWidth()-16
    local y=controls(width)
    local tabs={}
    for _,name in ipairs({"Bags","Shopping","Watchlist","Market","Crafting"}) do
        tabs[#tabs+1]={label=name=="Crafting" and "Recipes" or name,value=name}
    end
    local opt=place(U.Options(V.body,tabs,V.tab,width,function(tab)
        reset(tab);if tab=="Crafting" then V.details="Crafting" end
        V.Render()
    end,5),8,y)
    y=y+opt:GetHeight()+8
    local list,saved=roster()
    local height=math.max(267,math.floor(V.scroll:GetHeight()-y-9))
    local lw=math.floor(width*.385)
    local left=panel(8,y,lw,height,"list")
    local right=panel(lw+18,y,width-lw-10,height,"details")
    local row=listPane(left,lw,height,list,saved)
    local result=detailPane(right,width-lw-10,height,row,saved)
    left:SetHeight(result);right:SetHeight(result)
    V.body:SetHeight(y+result+8);V.scroll:UpdateScrollChildRect()
end
