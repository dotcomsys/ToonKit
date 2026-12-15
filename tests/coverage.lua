-- Compute player-facing coverage from the final TOC including corrections.
local ns=dofile("tests/load.lua")
local d=ns.Data
local expected={Horde={197,193,39,0,0},Alliance={525,272,492,10,10}}
for faction,counts in pairs(expected) do
    local pairsSeen,totals={},{0,0,0,0,0}
    for origin,rows in pairs(d.foreverTimes[faction]) do
        for dest in pairs(rows) do
            pairsSeen[origin..">"..dest]=true
            totals[2]=totals[2]+1
        end
    end
    for route,seconds in pairs(d.flightRoutes[faction]) do
        assert(type(seconds)=="number" and seconds>=5 and seconds<=3600)
        pairsSeen[route:match("^%d+")..">"..route:match("%d+$")]=true
        totals[3]=totals[3]+1
        local build=tonumber(d.routeBuilds[faction..":"..route])
        if build==71427 then totals[4]=totals[4]+1
        elseif build then totals[5]=totals[5]+1 end
    end
    for _ in pairs(pairsSeen) do totals[1]=totals[1]+1 end
    print(faction.." pairs, endpoints, itineraries, 71427, older",unpack(totals))
    for i,v in ipairs(totals) do assert(counts[i]==v,faction.." metric "..i.." = "..v) end
end
local ranges={}
for floor,gaps in pairs(ns.DungeonCrossings.byFloor) do
    for _,gap in pairs(gaps) do
        local p=gap.path
        ranges[#ranges+1]=table.concat({p.instance,floor,p.route or "",p.visit or "",p.leg or "",
            (gap.first+1)/2,(gap.last+1)/2,(gap.last-gap.first)/2},",")
    end
end
table.sort(ranges)
assert(#ranges==186)
return table.concat(ranges,"\n").."\n"
