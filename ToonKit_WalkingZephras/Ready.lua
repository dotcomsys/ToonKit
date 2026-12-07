local addonName, ns = ...
local terrain=ns.WalkingTerrain
if terrain.data[2991] then terrain.data[2991].part=addonName end
if EventRegistry and EventRegistry.TriggerEvent and EventRegistry.RegisterCallback then
    local function publish(_,name)
        if name==addonName then EventRegistry:TriggerEvent("ToonKit.WalkingTerrain.Ready",addonName,terrain.data[2991]) end
    end
    EventRegistry:RegisterCallback("ToonKit.WalkingTerrain.Request",publish,terrain)
    publish(nil,addonName)
end
