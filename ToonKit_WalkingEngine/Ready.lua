local addonName, ns = ...
local terrain=ns.WalkingTerrain
if EventRegistry and EventRegistry.TriggerEvent and EventRegistry.RegisterCallback then
    local function publish(_,name)
        if name==addonName then EventRegistry:TriggerEvent("ToonKit.WalkingTerrain.Ready",addonName,terrain) end
    end
    EventRegistry:RegisterCallback("ToonKit.WalkingTerrain.Request",publish,terrain)
    publish(nil,addonName)
end
