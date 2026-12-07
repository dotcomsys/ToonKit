local addonName, ns = ...
local terrain=ns.WalkingTerrain
if terrain.data[0] then terrain.data[0].part=addonName end
if EventRegistry and EventRegistry.TriggerEvent and EventRegistry.RegisterCallback then
    local function publish(_,name)
        if name==addonName then EventRegistry:TriggerEvent("ToonKit.WalkingTerrain.Ready",addonName,terrain.data[0]) end
    end
    EventRegistry:RegisterCallback("ToonKit.WalkingTerrain.Request",publish,terrain)
    publish(nil,addonName)
end
