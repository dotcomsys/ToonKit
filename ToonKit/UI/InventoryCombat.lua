local addonName, ns = ...
local B,U=ns.Inventory,ns.UI
local panel
local slots={}

local function refresh()
    if not panel or not panel:IsVisible() then return end
    for _,button in ipairs(slots) do
        if button:IsShown() then
            local item=ns.Safe(ns.API.Call("C_Container","GetContainerItemInfo",button.bag,button.slot))
            local icon,count,locked
            if type(item)=="table" then
                icon=ns.Safe(item.iconFileID)
                count=ns.Safe(item.stackCount)
                locked=ns.Safe(item.isLocked,false)
            end
            button.icon:SetTexture(icon)
            button.icon:SetDesaturated(locked==true)
            button.count:SetText(type(count)=="number" and count>1 and tostring(count) or "")
            local start,duration=ns.API.Call("C_Container","GetContainerItemCooldown",button.bag,button.slot)
            start,duration=ns.Safe(start),ns.Safe(duration)
            if type(start)=="number" and type(duration)=="number" and duration>0 then
                button.cooldown:SetCooldown(start,duration)
            else
                button.cooldown:Clear()
            end
        end
    end
    panel.space:SetText((ns.State.free or 0).." / "..(ns.State.capacity or 0).." free")
end

function B.PrepareCombat()
    if InCombatLockdown() then return end
    local native=ContainerFrameCombinedBags
    if not native or type(RegisterStateDriver)~="function" or type(UnregisterStateDriver)~="function" then return end
    if panel and panel.armed then
        UnregisterStateDriver(panel,"visibility")
        panel.armed=nil
        panel:Hide()
    end
    if not B.Enabled() or (ns.State.capacity or 0)==0 then return end
    if not panel then
        -- The original backpack binding and close button control the parent.
        -- The secure driver reveals only ToonKit's item panel during combat.
        panel=CreateFrame("Frame",nil,native,"SecureFrameTemplate")
        panel:Hide()
        panel:EnableMouse(true)
        panel:SetFrameStrata("HIGH");panel:SetFrameLevel(native:GetFrameLevel()+20)
        panel:SetPoint("TOPLEFT",native,"TOPLEFT",5,-27)
        panel:SetPoint("BOTTOMRIGHT",native,"BOTTOMRIGHT",-5,5)
        local background=panel:CreateTexture(nil,"BACKGROUND")
        background:SetAllPoints();background:SetColorTexture(.08,.065,.045,1)
        local header=panel:CreateTexture(nil,"ARTWORK")
        header:SetPoint("TOPLEFT",native,"TOPLEFT",36,-7)
        header:SetPoint("BOTTOMRIGHT",native,"TOPRIGHT",-34,-25)
        header:SetColorTexture(.18,.11,.055,1)
        local title=U.Label(panel,"ToonKit · Combat bags",0,0,210,"GameFontNormal")
        title:ClearAllPoints();title:SetPoint("CENTER",header,"CENTER")
        title:SetJustifyH("CENTER");title:SetTextColor(.96,.81,.51,1)

        panel.grid=CreateFrame("Frame",nil,panel)
        panel.grid:SetPoint("TOP",panel,"TOP",0,-12)
        panel.grid:EnableMouse(true)
        local gridBackground=panel.grid:CreateTexture(nil,"BACKGROUND")
        gridBackground:SetPoint("TOPLEFT",-5,5)
        gridBackground:SetPoint("BOTTOMRIGHT",5,-5)
        gridBackground:SetColorTexture(.08,.065,.045,1)
        panel.space=U.Label(panel.grid,"",0,0,150,"GameFontHighlightSmall")
        panel.space:ClearAllPoints();panel.space:SetPoint("TOPLEFT",panel.grid,"BOTTOMLEFT",0,17)
        panel:SetScript("OnShow",refresh)
    end
    local size=32
    local availableWidth=math.max(320,native:GetWidth()-6)
    local columns=math.max(1,math.floor((availableWidth-20)/(size+2)))
    local index=0
    for _,bag in ipairs(ns.API.Bags()) do
        for slot=1,(ns.State.bagSlots or {})[bag] or 0 do
            index=index+1
            local button=slots[index]
            if not button then
                button=CreateFrame("Button",nil,panel.grid,"SecureActionButtonTemplate")
                button:SetFrameLevel(panel:GetFrameLevel()+2)
                button:RegisterForClicks("AnyUp","AnyDown")
                button:SetAttribute("type2","item")
                button:SetNormalTexture("Interface\\Buttons\\UI-Quickslot2")
                button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square","ADD")
                button.icon=button:CreateTexture(nil,"ARTWORK")
                button.icon:SetPoint("TOPLEFT",2,-2);button.icon:SetPoint("BOTTOMRIGHT",-2,2)
                button.cooldown=CreateFrame("Cooldown",nil,button,"CooldownFrameTemplate")
                button.cooldown:SetAllPoints(button.icon)
                button.count=button:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
                button.count:SetPoint("BOTTOMRIGHT",-2,2)
                button:SetScript("OnEnter",function(self)
                    GameTooltip:SetOwner(self,"ANCHOR_LEFT")
                    GameTooltip:SetBagItem(self.bag,self.slot)
                    GameTooltip:Show()
                end)
                button:SetScript("OnLeave",function() GameTooltip:Hide() end)
                slots[index]=button
            end
            button.bag,button.slot=bag,slot
            button:SetAttribute("item",bag.." "..slot)
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT",((index-1)%columns)*(size+2),-math.floor((index-1)/columns)*(size+2))
            button:SetSize(size,size);button:Show()
        end
    end
    for unused=index+1,#slots do slots[unused]:Hide() end
    if index==0 then return end
    panel.grid:SetSize(math.min(index,columns)*(size+2)-2,24+math.ceil(index/columns)*(size+2))
    RegisterStateDriver(panel,"visibility","[combat] show; hide")
    panel.armed=true
end

ns.On("PLAYER_LOGIN",function() ns.After("prepareCombatBags",B.PrepareCombat) end)
ns.Listen("SETTINGS_CHANGED",function() ns.OutOfCombat("prepareCombatBags",B.PrepareCombat) end)
ns.Listen("STATE_CHANGED",function(kind)
    if ns.Changed(kind,"bagLayout","identity") then ns.After("prepareCombatBags",B.PrepareCombat) end
end)
for _,event in ipairs({"BAG_UPDATE_DELAYED","BAG_UPDATE_COOLDOWN","ITEM_LOCK_CHANGED"}) do
    ns.On(event,function() if panel and panel:IsVisible() then ns.After("refreshCombatBags",refresh) end end)
end

ns.On("PLAYER_REGEN_DISABLED",function()
    local frame=B.frame
    if not frame or not frame:IsShown() or B.offlineKey or not B.Enabled() then return end
    -- The categorized window is rebuilt after combat. Its live slot order is
    -- independent of the secure physical-slot buttons in the combat panel.
    if type(frame.IsProtected)=="function" and ns.Safe(frame:IsProtected())==false then
        B.assignMode=false
        B.inlineAssignment=nil
        frame:Hide()
    end
end)

ns.On("PLAYER_REGEN_ENABLED",function()
    if not B.Enabled() or not B.AnyNativePlayerBagShown() then return end
    ns.After("combatInventoryReturn",function()
        if not InCombatLockdown() and B.Enabled() and B.AnyNativePlayerBagShown() then B.Show() end
    end)
end)
