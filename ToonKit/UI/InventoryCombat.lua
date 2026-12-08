local addonName, ns = ...
local B=ns.Inventory
local restoreToonKitBags

ns.On("PLAYER_REGEN_DISABLED",function()
    local frame=B.frame
    if not frame or not frame:IsShown() or B.offlineKey or not B.Enabled() then return end
    if frame:IsProtected() then return end

    B.assignMode=false
    B.inlineAssignment=nil
    frame:Hide()
    -- Leave the native backpack under Blizzard's control during lockdown.
    if OpenBackpack then OpenBackpack() end
    restoreToonKitBags=not B.AnyNativePlayerBagShown()
end)

ns.On("PLAYER_REGEN_ENABLED",function()
    local restore=restoreToonKitBags
    restoreToonKitBags=nil
    if not B.Enabled() or not (restore or B.AnyNativePlayerBagShown()) then return end
    ns.After("combatInventoryReturn",function()
        if not InCombatLockdown() and B.Enabled() and (restore or B.AnyNativePlayerBagShown()) then B.Show() end
    end)
end)
