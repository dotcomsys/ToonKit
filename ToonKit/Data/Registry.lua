local addonName, ns = ...
local R={}; ns.Registry=R
-- Content extensions load after this file and before Bootstrap. Never infer
-- availability from item level, cache presence, dates, or a Classic record.
function R.Add(kind,record)
    if kind~="routes" and kind~="collections" and kind~="gear" then return false,"Unknown content kind" end
    if type(record)~="table" or not record.id or not record.source then return false,"An ID and provenance source are required" end
    if record.ruleset~="forever" or record.classic or type(record.source)~="string" or not record.source:match("%S") then return false,"Explicit Forever provenance required" end
    if record.availability=="confirmed" and not tonumber(record.verifiedBuild) then return false,"Confirmed content must identify its verified client build" end
    for _,existing in ipairs(ns.Data[kind]) do
        if existing.id==record.id and (kind~="gear" or existing.source==record.source) then
            R.conflicts=R.conflicts or {}
            R.conflicts[#R.conflicts+1]={kind=kind,existing=existing,incoming=ns.Copy(record)}
            return false,"Duplicate identity retained for review"
        end
    end
    if record.map and not ns.Forever.Point(record.map,record.x,record.y) then return false,"Coordinates must be normalized" end
    if kind=="routes" and type(record.steps)~="table" then return false,"Routes require steps" end
    if kind=="collections" and not record.name then return false,"Collections require a title" end
    table.insert(ns.Data[kind],ns.Copy(record)); return true
end
