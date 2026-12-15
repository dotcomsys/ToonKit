-- Validate runtime graph correction against the unchanged Forever surveys.
-- Retain raw markers separately so no test uses the allow-list as its oracle.
local function noop() end
local function loadRoute(build,tamper)
    local ns={Data={},char={},DungeonView={},Navigation={UpdateTicker=noop},API={Client=function() return {supported=true,build=build} end},
        On=noop,Listen=noop,State={},Safe=function(a) return a end,Forever={Conflict=error}}
    local function addon(name)
        assert(loadfile("ToonKit/"..name..".lua"))("ToonKit",ns)
    end
    addon("Data/DungeonMinimaps")
    addon("Data/DungeonSurveys")
    addon("Data/Editorial")
    addon("Data/DungeonDirections")
    local source=ns.Data.nativeSurveys
    if tamper then source[233][1].points[10]=source[233][1].points[10]+.001 end
    addon("Systems/DungeonCrossings")
    addon("Systems/DungeonModel")
    return ns.Data.dungeonFloorRoutes,ns.DungeonModel,source,ns
end
local function count(routes)
    local total=0
    for _,paths in pairs(routes) do
        for _,path in ipairs(paths) do
            for _,missing in pairs(path.breaks or {}) do if missing then total=total+1 end end
        end
    end
    return total
end
local before,older=loadRoute(71139)
assert(count(before)==370 and older.verifiedJoins==0)
local mutated,other=loadRoute(71427,true)
assert(other.verifiedJoins==52 and count(mutated)==318)
local after,model,source,ns=loadRoute(71427)
local verified,remaining=0,count(after)
local totals={[233]=58,[247]=24,[320]=2}
local turns=0
for f,paths in pairs(before) do
    for visit,previous in ipairs(paths) do
        local path=after[f][visit]
        assert(previous.route==path.route)
        local j=1
        for i=1,#previous-1,2 do
            local first=j
            if path.turns and path.turns[j] then
                turns=turns+1
                assert(previous.breaks[i])
                j=j+2
            end
            assert(path[j]==previous[i] and path[j+1]==previous[i+1])
            if previous.breaks and previous.breaks[i] and not path.breaks[j] then
                assert(totals[f] and source[f][visit].points[2*i+2]==1)
                local section={first=first-2,last=j}
                for k=first,j,2 do
                    assert(not path.crossingKeys[k],"still marked as a missing walk")
                    for _,t in ipairs({0,.5}) do
                        local x,y,z=model.Next(f,path[k-2]*(1-t)+path[k]*t,
                            path[k-1]*(1-t)+path[k+1]*t,path.heights[k-2]*(1-t)+path.heights[k]*t,path,section)
                        assert(x==path[k] and y==path[k+1] and z==path.heights[k],f.." / "..visit.." / "..(i+1)/2)
                    end
                end
                totals[f]=totals[f]-1
                verified=verified+1
            end
            j=j+2
        end
        assert(j==#path+1)
    end
end
for _,amount in pairs(totals) do assert(amount==0) end
assert(model.verifiedJoins==verified and verified==84 and turns==11 and remaining==286)
local groups,markers=0,0
for f,rows in pairs(ns.DungeonCrossings.byFloor) do
    for _,row in pairs(rows) do
        assert(row.path.instance and row.path.floor==f)
        groups=groups+1
        markers=markers+(row.last-row.first)/2
    end
end
assert(groups==186 and markers==remaining)
-- A multi-marker crossing at Zanza's Rise. Landing on a different
-- elevation must not advance, nor may it move an unrelated selection.
local f,path=233,after[233][1]
local i=1737
assert(path.crossingKeys[i] and path.breaks[i+2] and not path.breaks[i+4])
assert(model.GapName(path,i):find("Zanza"))
local beforeGap={path=path,first=i-8,last=i-2}
local gap={path=path,first=i-2,last=i+2,missing=true}
local nextPart={path=path,first=i+2,last=i+10}
model.LinkSections({beforeGap,gap,nextPart})
local function at(index,offset)
    return model.Target(f,path[index],path[index+1],path.heights[index]+(offset or 0))
end
for _,selected in ipairs({beforeGap,gap}) do
    assert(model.Follow(path,f,selected))
    ns.DungeonView.trace=selected
    assert(not at(i-2) and not at(i+2,10))
    assert(ns.DungeonView.followPart==selected)
    assert(at(i+2) and ns.DungeonView.trace==nextPart and ns.DungeonView.followPart==nextPart)
    model.Stop()
    assert(not at(i+2))
end
assert(model.Follow(path,f,gap))
ns.DungeonView.trace=nil
assert(at(i+2) and not ns.DungeonView.trace)
print("Forever terrain joins",verified,"unverified markers",remaining)
