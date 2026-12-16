local addonName, ns = ...
local E={entries={}};ns.ExperienceDisplay=E
local ids={"xp","rate","eta","rested","quests","mobs","session","money","goldrate","goldsession","goldlife","goldtotal","bags","durability","location","performance","clock"}
local names={xp="XP to level",rate="XP/hour",eta="Level in",rested="Rested XP",quests="Quests left",mobs="Mobs left",session="Session XP",money="Money",bags="Free bag slots",durability="Durability",location="Location",performance="FPS / latency",clock="Clock"}
local icons={xp="INV_Misc_Book_09",rate="INV_Misc_Book_09",eta="INV_Misc_PocketWatch_01",money="INV_Misc_Coin_01",bags="INV_Misc_Bag_08",durability="INV_Chest_Plate16",location="INV_Misc_Map_01",clock="INV_Misc_PocketWatch_01",performance="INV_Misc_Gear_01"}
E.ids=ids;E.names=names
names.xp="XP to level / Reputation at cap"
names.goldrate="Loot and quest gold/hour";names.goldsession="Session wallet change";names.goldlife="Recorded wallet inflows";names.goldtotal="Recorded character gold"
for _,id in ipairs({"goldrate","goldsession","goldlife","goldtotal"}) do icons[id]=icons.money;ns.Defaults["bar_"..id]=id=="goldrate" end
local function read(name,...)
    local f=_G[name];if type(f)~="function" then return end
    local ok,a,b,c,d=pcall(f,...);if ok then return ns.Safe(a),ns.Safe(b),ns.Safe(c),ns.Safe(d) end
end
local function atCap()
    return (ns.State.level or 0)>=ns.Rules.Cap()
end
local function watchedReputation()
    local faction=ns.Safe(ns.API.Call("C_Reputation","GetWatchedFactionData"))
    if type(faction)~="table" then return end
    local id,name=ns.Safe(faction.factionID),ns.Safe(faction.name)
    if type(id)~="number" or id<=0 or type(name)~="string" or name=="" then return end
    local reputation={name=name}
    local reaction=ns.Safe(faction.reaction)
    if type(reaction)=="number" then reputation.standing=ns.Safe(_G["FACTION_STANDING_LABEL"..reaction]) end
    local low,high,value=ns.Safe(faction.currentReactionThreshold),ns.Safe(faction.nextReactionThreshold),ns.Safe(faction.currentStanding)
    if type(low)=="number" and type(high)=="number" and type(value)=="number" and high>low then
        reputation.maximum=high-low
        reputation.current=math.min(reputation.maximum,math.max(0,value-low))
    elseif type(reaction)=="number" and reaction==(MAX_REPUTATION_REACTION or 8) then
        reputation.capped=true
    end
    return reputation
end
local function progressLabel(current,maximum,showValues,showPercent,capped)
    local numbers=type(current)=="number" and type(maximum)=="number" and maximum>0
    local label=showValues and numbers and ("%s / %s"):format(
        read("BreakUpLargeNumbers",current) or current,read("BreakUpLargeNumbers",maximum) or maximum) or ""
    if showPercent and (numbers or capped) then
        local percent=("%d%%"):format(capped and 100 or math.ceil(math.max(0,math.min(1,current/maximum))*100))
        label=label=="" and percent or label.."  ("..percent..")"
    end
    return label
end
function E.Settings()
    ns.Main.OpenSettings("Status bar")
end
function E.Center()
    ns.db.settings.positions.statusBar={point="CENTER",relative="CENTER",x=0,y=0}
    ns.SetSetting("barPosition","floating")
    E.Update()
end
function E.Order(text)
    local left,right,seen={},{},{};local side=left
    for token in tostring(text):gmatch("[^,%s]+") do
        if token=="|" then side=right elseif names[token] and not seen[token] then side[#side+1]=token;seen[token]=true end
    end
    for _,id in ipairs(ids) do if not seen[id] then left[#left+1]=id end end
    return left,right
end
function E.Create()
    if E.frame then return end
    local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate");E.frame=f
    E.measure=f:CreateFontString(nil,"ARTWORK","GameFontHighlight")
    E.measure:Hide()
    f:SetFrameStrata("LOW");f:SetMovable(true);f:SetClampedToScreen(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton")
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
    local function startDrag()
        if ns.db.settings.barPosition=="floating" and not ns.db.settings.locked then f:StartMoving();E.dragging=true end
    end
    local function stopDrag()
        if not E.dragging then return end
        E.dragging=nil;f:StopMovingOrSizing()
        local p,_,r,x,y=f:GetPoint()
        ns.db.settings.positions.statusBar={point=p,relative=r,x=x,y=y}
    end
    f:SetScript("OnDragStart",startDrag)
    f:SetScript("OnDragStop",stopDrag)
    f:SetScript("OnMouseUp",function(_,button) if button=="RightButton" then E.Settings() end end)
    for _,id in ipairs(ids) do
        local button=CreateFrame("Button",nil,f);button:RegisterForClicks("LeftButtonUp","RightButtonUp")
        button:RegisterForDrag("LeftButton");button:SetScript("OnDragStart",startDrag);button:SetScript("OnDragStop",stopDrag)
        button.icon=button:CreateTexture(nil,"ARTWORK");button.icon:SetSize(15,15);button.icon:SetPoint("LEFT",0,0)
        button.text=ns.UI.Label(button,"",0,0,1,"GameFontHighlight");button.text:ClearAllPoints();button.text:SetPoint("LEFT",0,0)
        button.text:SetWordWrap(false)
        if button.text.SetNonSpaceWrap then button.text:SetNonSpaceWrap(false) end
        if button.text.SetMaxLines then button.text:SetMaxLines(1) end
        button:SetScript("OnClick",function(_,key)
            if key=="LeftButton" and id=="bags" then ns.Inventory.Toggle() else E.Settings() end
        end)
        button:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_BOTTOMRIGHT");GameTooltip:SetText(id=="xp" and (atCap() and "Reputation" or "XP to level") or names[id])
            if id=="xp" and atCap() then
                GameTooltip:AddLine(self.value or "",1,.85,.5,true)
                local rep=E.reputation
                if rep and rep.standing then
                    GameTooltip:AddLine(rep.standing,.7,.7,.7,true)
                elseif not rep then
                    GameTooltip:AddLine("Choose a faction and enable Show as Experience Bar in Reputation.",.7,.7,.7,true)
                end
            elseif id=="xp" or id=="rate" or id=="eta" or id=="session" or id=="mobs" or id=="quests" or id=="rested" then
                for _,line in ipairs(ns.Experience.View().lines) do GameTooltip:AddLine(line,1,.85,.5,true) end
            elseif id=="money" or id:match("^gold") then for _,line in ipairs(ns.Gold.Tooltip(id)) do GameTooltip:AddLine(line,1,.85,.5,true) end
            else GameTooltip:AddLine(self.value or self.text:GetText(),1,.85,.5,true) end
            GameTooltip:AddLine(id=="bags" and "Left click: inventory. Right click: status bar settings." or "Click: status bar settings.",.7,.7,.7,true);GameTooltip:Show()
        end)
        button:SetScript("OnLeave",function() GameTooltip:Hide() end);E.entries[id]=button
    end
end
local xpMetrics={"xp","rate","eta","rested","quests","mobs","session"}
local levelingMetric={rate=true,eta=true,rested=true,quests=true,mobs=true,session=true}
local goldMetrics={"goldsession","goldlife","goldtotal"}
local function enabled(s,id) return s["bar_"..id]~=false end
local function anyEnabled(s,metrics)
    for _,id in ipairs(metrics) do if enabled(s,id) then return true end end
end
local function values(s,reason,capped)
    E.values=E.values or {}
    local v=E.values;local all=reason=="all";local tick=reason=="tick"
    if capped and (all or reason=="xp" or reason=="reputation") then
        local rep=watchedReputation()
        E.reputation=rep
        local progress=rep and progressLabel(rep.current,rep.maximum,true,true,rep.capped)
        v.xp=rep and (rep.name..(progress~="" and (" · "..progress) or "")) or "Reputation: choose a faction to watch"
    elseif not capped and (all or reason=="xp" or tick and (enabled(s,"rate") or enabled(s,"eta") or enabled(s,"session"))) and anyEnabled(s,xpMetrics) then
        local xp=ns.Experience.View(true)
        v.xp="XP to level: "..xp.remaining;v.rate="XP/h: "..xp.rate;v.eta="Level in: "..xp.eta
        v.rested="Rested: "..xp.rested;v.quests="Quests left: "..xp.quests;v.mobs="Mobs left: "..xp.mobs
        v.session="Session XP: "..xp.session.." / "..xp.elapsed
    end
    if all or reason=="gold" then
        if anyEnabled(s,goldMetrics) then
            local gold=ns.Gold.View(true)
            v.goldsession="Wallet change: "..gold.session
            v.goldlife="Wallet inflows: "..gold.lifetime;v.goldtotal="Character gold: "..gold.total
        end
        if enabled(s,"money") then v.money=ns.Gold.Holdings() end
    end
    if (all or reason=="gold" or tick) and enabled(s,"goldrate") then v.goldrate="Loot + quest/h: "..ns.Gold.EarningsRate() end
    if (all or reason=="inventory") and enabled(s,"bags") then v.bags="Bags: "..(ns.State.free or 0).." / "..(ns.State.capacity or 0).." free" end
    if (all or reason=="services") and enabled(s,"durability") then
        local durability=ns.Services.durability
        v.durability="Durability: "..(type(durability)=="number" and math.floor(durability*100).."%" or "Unknown")
    end
    if (all or reason=="zone" or tick and s.barCoordinates) and enabled(s,"location") then
        v.location=read("GetRealZoneText") or read("GetZoneText") or "Unknown zone"
        if s.barCoordinates then
            local _,x,y=ns.API.Position()
            if type(x)=="number" and type(y)=="number" then v.location=string.format("%s %.1f, %.1f",v.location,x*100,y*100) end
        end
    end
    if all or tick then
        if enabled(s,"performance") then
            local fps=read("GetFramerate");local _,_,_,latency=read("GetNetStats")
            v.performance=(type(fps)=="number" and math.floor(fps).." FPS" or "FPS unknown")
                .." / "..(type(latency)=="number" and latency.." ms" or "latency unknown")
        end
        if enabled(s,"clock") then
            local clock
            if s.barServerClock then
                local h,m=read("GetGameTime")
                if type(h)=="number" and type(m)=="number" then clock=string.format("%02d:%02d",h,m) end
            else clock=read("date",s.barClock24 and "%H:%M" or "%I:%M %p") end
            v.clock=clock or "Clock unavailable"
        end
    end
    return v
end
local function anchor(frame,s,width,scale,saved)
    frame:SetScale(scale);frame:SetWidth(width);frame:ClearAllPoints()
    if s.barPosition=="bottom" then frame:SetPoint("BOTTOM",UIParent,"BOTTOM",0,0)
    elseif s.barPosition=="floating" and saved then frame:SetPoint(saved.point,UIParent,saved.relative,saved.x,saved.y)
    elseif s.barPosition=="floating" then frame:SetPoint("TOP",UIParent,"TOP",0,-40)
    else frame:SetPoint("TOP",UIParent,"TOP",0,0) end
    frame:SetBackdropColor(.035,.045,.06,s.barOpacity or .9)
    frame:SetBackdropBorderColor(.28,.32,.38,s.barOpacity or .9)
end
local function layout(width,height,alignment)
    if alignment=="center" then
        local rows={{width=0}}
        for _,group in ipairs({E.left,E.right}) do
            for _,id in ipairs(group) do
                local button=E.entries[id]
                if button:IsShown() then
                    local row=rows[#rows]
                    if row.width+button.metricWidth>width-24 then row={width=0};rows[#rows+1]=row end
                    row[#row+1]=button;row.width=row.width+button.metricWidth
                end
            end
        end
        for index,row in ipairs(rows) do
            local x=(width-row.width)/2
            for _,button in ipairs(row) do
                button:ClearAllPoints();button:SetPoint("TOPLEFT",x,-(index-1)*height);button:SetHeight(height)
                x=x+button.metricWidth
            end
        end
        E.frame:SetHeight(#rows*height)
        return
    end
    local rightEdge=width-12;local row=0;local limits={}
    local x=rightEdge
    for index=#E.right,1,-1 do
        local b=E.entries[E.right[index]]
        if b:IsShown() then
            if x-b.metricWidth<12 then row=row+1;x=rightEdge end
            x=x-b.metricWidth;limits[row]=x
            b:ClearAllPoints();b:SetPoint("TOPLEFT",x,-row*height);b:SetHeight(height)
        end
    end
    local lastRight=row
    row=0;x=12
    for _,id in ipairs(E.left) do
        local b=E.entries[id]
        if b:IsShown() then
            while x+b.metricWidth>(limits[row] or rightEdge)+.001 do row=row+1;x=12 end
            b:ClearAllPoints();b:SetPoint("TOPLEFT",x,-row*height);b:SetHeight(height)
            x=x+b.metricWidth
        end
    end
    E.frame:SetHeight((math.max(lastRight,row)+1)*height)
end
function E.Update(reason)
    if not ns.char or not ns.Experience then return end
    E.Create();local s=ns.db.settings;local f=E.frame
    local capped=atCap()
    if E.atCap~=capped then E.atCap=capped;reason="all" end
    local visible=s.xpDisplay and not (s.barHideCombat and InCombatLockdown()) and not (s.barHideAtCap and capped)
    if visible and not f:IsShown() then reason="all" end
    f:SetShown(visible)
    if not visible then if E.ticker then E.ticker:Cancel();E.ticker=nil end;return end
    local animated=not capped and anyEnabled(s,{"rate","eta","session"})
        or anyEnabled(s,{"goldrate","performance","clock"}) or s.barCoordinates and enabled(s,"location")
    if animated and not E.ticker and C_Timer.NewTicker then E.ticker=C_Timer.NewTicker(1,function() E.Update("tick") end)
    elseif not animated and E.ticker then E.ticker:Cancel();E.ticker=nil end
    local scale=s.barScale or 1
    local width=math.max(48,s.barPosition=="floating" and math.min(s.barWidth or 1100,UIParent:GetWidth()/scale-24) or UIParent:GetWidth()/scale)
    local saved=s.positions.statusBar
    local geometry=table.concat({width,scale,s.barPosition or "",s.barOpacity or .9,
        saved and saved.point or "",saved and saved.relative or "",saved and saved.x or 0,saved and saved.y or 0},":")
    if E.geometry~=geometry then E.geometry=geometry;anchor(f,s,width,scale,saved) end
    local fontSize=s.barFontSize or 13
    local style=table.concat({width,fontSize,tostring(s.barIcons),tostring(s.barOrder),s.barAlignment or "split",tostring(capped)},":")
    local restyle=E.style~=style or not E.left
    if restyle then
        E.style=style;E.left,E.right=E.Order(s.barOrder)
    end
    local current=values(s,reason or "all",capped)
    local relayout=restyle
    local height=fontSize+10
    if restyle then
        local font,_,flags=GameFontHighlight:GetFont()
        E.measure:SetFont(font,fontSize,flags)
    end
    for _,id in ipairs(ids) do
        local b=E.entries[id];local show=enabled(s,id) and not (capped and levelingMetric[id])
        if b:IsShown()~=show then b:SetShown(show);relayout=true end
        if show then
            local text=ns.UI.DisplayText(current[id] or "Unavailable")
            if restyle or b.value~=text or not b.metricWidth then
                local icon=s.barIcons and (capped and id=="xp" and "Achievement_Reputation_01" or icons[id])
                local inset=icon and 19 or 0
                b.icon:SetShown(icon and true or false)
                if icon then b.icon:SetTexture("Interface\\Icons\\"..icon) end
                b.text:ClearAllPoints();b.text:SetPoint("LEFT",inset,0)
                b.text:SetFont(E.measure:GetFont())
                E.measure:SetText(text)
                local natural=E.measure.GetUnboundedStringWidth and E.measure:GetUnboundedStringWidth() or E.measure:GetStringWidth()
                local metricWidth=math.min(width-24,math.ceil(natural)+inset+16)
                local wrap=natural+inset+16>width-24
                b:SetWidth(metricWidth)
                b.text:SetWidth(wrap and math.max(1,metricWidth-inset-8) or 0)
                b.text:SetWordWrap(wrap)
                if b.text.SetMaxLines then b.text:SetMaxLines(wrap and 0 or 1) end
                b.text:SetText(text)
                if metricWidth~=b.metricWidth then relayout=true end
                b.value=text;b.metricWidth=metricWidth;b.metricHeight=math.ceil(b.text:GetStringHeight())+8
            end
            height=math.max(height,b.metricHeight)
        end
    end
    if relayout or E.height~=height then E.height=height;layout(width,height,s.barAlignment) end
end
local trackingContainers={"MainStatusTrackingBarContainer","SecondaryStatusTrackingBarContainer","StatusTrackingBarManager"}
local watchedBars={}
local function visibleNativeText(region)
    return region and type(region.IsVisible)=="function" and region:IsVisible()
        and type(region.GetText)=="function" and (ns.Safe(region:GetText()) or "")~=""
end
local function nativeProgressBar(reputation)
    local enum=StatusTrackingBarInfo and StatusTrackingBarInfo.BarsEnum
    local kind=enum and (reputation and enum.Reputation or not reputation and enum.Experience)
    local mixin=ReputationStatusBarMixin
    for _,name in ipairs(trackingContainers) do
        local container=_G[name]
        local bars=container and container.bars
        if type(bars)=="table" then
            local owner=kind and bars[kind]
            if owner and owner:IsVisible() then return owner.StatusBar or owner,owner end
            for _,bar in pairs(bars) do
                local matches=type(bar)=="table" and (reputation and (bar.isRepBar
                    or mixin and mixin.GetMaxLevel and bar.GetMaxLevel==mixin.GetMaxLevel) or not reputation and bar.isExpBar)
                if matches and bar:IsVisible() then return bar.StatusBar or bar,bar end
            end
        end
    end
    local legacy=reputation and ReputationWatchBar or not reputation and MainMenuExpBar
    if legacy and legacy:IsVisible() then return legacy.StatusBar or legacy,legacy end
end
local function findNativeText(bar,owner)
    local candidates={bar.TextString,bar.Text,owner.TextString,owner.Text,
        owner.OverlayFrame and owner.OverlayFrame.Text,bar==MainMenuExpBar and MainMenuExpBarText}
    for _,region in pairs(candidates) do
        if visibleNativeText(region) then return region end
    end
end
-- Keep this legacy display independent of the label on Blizzard's tracking
-- bars. It uses the player's XP snapshot only and never moves a native frame.
local function standaloneXP(s,x)
    local bar=E.standalone
    if not s or not s.xpProgress or not x or type(x.xp)~="number" or type(x.maximum)~="number"
        or x.maximum<=0 or x.xp<0 or x.xp>x.maximum or atCap() or (x.level or 0)>=ns.Rules.Cap()
        or s.barHideCombat and InCombatLockdown() then
        if bar then bar:Hide() end
        return
    end
    if not bar then
        bar=CreateFrame("StatusBar",nil,UIParent);E.standalone=bar
        bar:EnableMouse(false);bar:SetClampedToScreen(true)
        bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        bar:SetStatusBarColor(.48,.28,.79)
        local bg=bar:CreateTexture(nil,"BACKGROUND")
        bg:SetPoint("TOPLEFT",-1,1);bg:SetPoint("BOTTOMRIGHT",1,-1);bg:SetColorTexture(.1,.07,.05,.95)
        bar.label=bar:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        bar.label:SetPoint("CENTER");bar.label:SetShadowOffset(1,-1);bar.label:SetWordWrap(true)
    end
    local width=math.min(s.xpProgressWidth,math.max(1,UIParent:GetWidth()-8))
    if width~=bar.width or s.xpProgressOffset~=bar.offset then
        bar.width,bar.offset=width,s.xpProgressOffset
        bar:SetWidth(width);bar.label:SetWidth(math.max(1,width-8))
        bar:ClearAllPoints();bar:SetPoint("BOTTOM",UIParent,"BOTTOM",0,bar.offset)
    end
    if s.xpProgressTextSize~=bar.fontSize then
        local path,_,flags=GameFontHighlightSmall:GetFont()
        bar.label:SetFont(path,s.xpProgressTextSize,flags);bar.fontSize=s.xpProgressTextSize
    end
    bar:SetMinMaxValues(0,x.maximum);bar:SetValue(x.xp)
    local label="XP"
    if s.xpProgressValues then label=label..("  %d / %d"):format(x.xp,x.maximum) end
    if s.xpProgressPercent then label=label..("  %.1f%%"):format(x.xp/x.maximum*100) end
    bar.label:SetText(label);bar:SetHeight(math.max(16,math.ceil(bar.label:GetStringHeight())+4));bar:Show()
end
function E.UpdateProgress()
    local s=ns.db and ns.db.settings
    local x=ns.Experience
    standaloneXP(s,x)
    local text=E.progress
    local bar,owner
    local reputation=atCap()
    local current,maximum,capped
    if s and s.xpBarText and (s.xpProgressValues or s.xpProgressPercent) then
        bar,owner=nativeProgressBar(reputation)
        if reputation then
            local rep=watchedReputation()
            if rep then current,maximum,capped=rep.current,rep.maximum,rep.capped end
        elseif x then
            current,maximum=x.xp,x.maximum
        end
    end
    local label=progressLabel(current,maximum,s and s.xpProgressValues,s and s.xpProgressPercent,capped)
    if not bar or label=="" then
        if text then text:Hide() end
        return
    end
    if not text or text.bar~=bar then
        if InCombatLockdown() then if text then text:Hide() end;return end
        if not text then
            text=CreateFrame("Frame",nil,UIParent)
            text:SetFrameStrata("HIGH");text:SetSize(1,1);text:EnableMouse(false)
            text.label=text:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            text.label:SetPoint("CENTER");text.label:SetShadowOffset(1,-1)
            E.progress=text
        end
        text:ClearAllPoints();text:SetPoint("CENTER",bar,"CENTER")
        text.bar=bar
        if not watchedBars[bar] then
            watchedBars[bar]=true
            bar:HookScript("OnShow",function() ns.After("xpBarVisibility",E.UpdateProgress) end)
            bar:HookScript("OnHide",function(self)
                if text.bar==self then text:Hide() end
                ns.After("xpBarVisibility",E.UpdateProgress)
            end)
            for _,script in ipairs({"OnEnter","OnLeave"}) do
                if owner:HasScript(script) then
                    owner:HookScript(script,function() ns.After("xpBarVisibility",E.UpdateProgress) end)
                end
            end
        end
    end
    local nativeText=findNativeText(bar,owner)
    if nativeText and not reputation then
        text:Hide()
        return
    end
    if text.fontSize~=s.xpProgressTextSize then
        local font,_,flags=GameFontHighlightSmall:GetFont()
        text.label:SetFont(font,s.xpProgressTextSize,flags)
        text.fontSize=s.xpProgressTextSize
    end
    local offset=0
    if nativeText then
        label=progressLabel(current,maximum,false,s.xpProgressPercent,capped)
        if label=="" then text:Hide();return end
        offset=math.ceil((ns.Safe(nativeText:GetStringWidth(),0))/2)+8
        label="("..label..")"
    end
    if text.labelOffset~=offset then
        text.label:ClearAllPoints()
        text.label:SetPoint(offset>0 and "LEFT" or "CENTER",text,"CENTER",offset,0)
        text.labelOffset=offset
    end
    text.label:SetText(label);text:Show()
end
ns.Listen("EXPERIENCE_CHANGED",function() E.Update("xp");E.UpdateProgress() end)
ns.Listen("GOLD_CHANGED",function() if E.frame and E.frame:IsShown() then ns.After("statusGold",function() E.Update("gold") end) end end)
ns.Listen("SERVICES_CHANGED",function() if E.frame and E.frame:IsShown() then E.Update("services") end end)
ns.Listen("SETTINGS_CHANGED",function() E.Update();E.UpdateProgress() end)
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"identity") then ns.After("statusLevel",function() E.Update();E.UpdateProgress() end) end
    if ns.Changed(kind,"identity","inventory") then ns.After("statusInventory",function() E.Update("inventory") end) end
end)
for _,event in ipairs({"ZONE_CHANGED","ZONE_CHANGED_NEW_AREA","ZONE_CHANGED_INDOORS"}) do
    ns.On(event,function() if E.frame and E.frame:IsShown() then ns.After("statusZone",function() E.Update("zone") end) end end)
end
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED"}) do
    ns.On(event,function() ns.After("statusBar",function() E.Update();E.UpdateProgress() end) end)
end
for _,event in ipairs({"UPDATE_FACTION","FACTION_STANDING_CHANGED"}) do
    ns.On(event,function()
        if not ns.char or not atCap() then return end
        ns.After("statusReputation",function() E.Update("reputation");E.UpdateProgress() end)
    end)
end
for _,event in ipairs({"ENABLE_XP_GAIN","DISABLE_XP_GAIN","CVAR_UPDATE"}) do
    ns.On(event,function()
        if ns.db and (ns.db.settings.xpBarText or ns.db.settings.xpProgress) then ns.After("xpBarVisibility",E.UpdateProgress) end
    end)
end
