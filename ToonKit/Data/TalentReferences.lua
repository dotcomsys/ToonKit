local addonName, ns = ...

-- Retain the licensed tree snapshot when live talent reads replace the current class.
ns.Data.talentGuideTrees = {}
for class, record in pairs(ns.Data.talents or {}) do
    if type(record) == "table" and type(record.trees) == "table" then
        ns.Data.talentGuideTrees[class] = record
    end
end
