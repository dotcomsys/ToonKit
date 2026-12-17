-- Replay the post-policy consumer against independent, keyed source facts.
local ns=dofile("tests/load.lua")
local F,D=ns.Forever,ns.Journal
ns.State.level=60
local wings,bosses,books={},{},{}
local wingCount,bossCount,itemCount,bookCount=0,0,0,0
for line in io.lines("tests/provider-claims.txt") do
    local f={}
    for field in (line:gsub("\r$","").."|"):gmatch("([^|]*)|") do f[#f+1]=field end
    if f[1]=="wing" then
        assert(not wings[f[2]])
        wings[f[2]]=f;wingCount=wingCount+1
    elseif f[1]=="boss" then
        local key=f[2].."|"..f[3]
        assert(not bosses[key])
        bosses[key]=f;bossCount=bossCount+1
    elseif f[1]=="book" then
        books[tonumber(f[2])]=tonumber(f[3]);bookCount=bookCount+1
    else assert(line:sub(1,1)=="#") end
end
assert(wingCount==34 and bossCount==298 and bookCount>=38)
local unknown,families=0,0
-- Raids append to the same runtime table but have their own provider tests.
for _,group in ipairs(ns.Data.liveForever.journals) do if group.kind~="raid" then
    local d=assert(D.Get(group.slug),group.slug)
    families=families+1
    local ui={}
    for _,boss in ipairs(d.encounters) do
        local key=boss.wing.."|"..boss.id
        ui[key]=boss
    end
    local min,max=100,0
    for i,m in ipairs(group.maps) do
        local w=assert(wings[m.name],m.name)
        assert(m.instanceID==tonumber(w[3]))
        min=math.min(min,tonumber(w[5]));max=math.max(max,tonumber(w[6]))
        if tonumber(w[4])==0 then
            assert(d.entryLevelUnknown and d.required==d.min)
            unknown=unknown+1
        else
            assert(not d.entryLevelUnknown and d.required==tonumber(w[4]),m.name)
        end
        if i==1 then
            local p=group.entrance
            assert(p.map==tonumber(w[7]) and p.x==tonumber(w[8])/100 and p.y==tonumber(w[9])/100,m.name)
        end
        wings[m.name]=nil
    end
    assert(min==d.min and max==d.max)
    ns.State.level=d.required-1
    local ok,why=D.SourceAllowed(d)
    assert(not ok and (not d.entryLevelUnknown or why:find("unknown",1,true)),d.name)
    ns.State.level=d.required
    assert(D.SourceAllowed(d))
    for _,boss in ipairs(group.encounters) do
        local key=boss.wing.."|"..boss.id
        local f=assert(bosses[key],key)
        local actual=assert(ui[key],key)
        assert((actual.npc or 0)==tonumber(f[4]),key)
        local merged={}
        for _,item in ipairs(actual.loot) do merged[item.id]=true end
        local ids={}
        for _,item in ipairs(boss.loot) do
            assert(merged[item.id] and item.provenance:find(group.revision,1,true),key)
            ids[#ids+1]=item.id
            itemCount=itemCount+1
        end
        assert(table.concat(ids,",")==f[5],key)
        bosses[key]=nil
    end
end end
assert(not next(wings) and not next(bosses) and unknown==8 and families==28 and itemCount==2572)
for _,book in ipairs(ns.Data.collections) do
    assert(books[book.item]==book.quest and F.BookQuest(book)==book.quest)
    books[book.item]=nil
end
assert(not next(books))
local bd=assert(D.Get("blackfathom-deeps"))
ns.State.level=15
assert(bd.required==15 and bd.min==24 and bd.max==32)
local drop=D.DropSource(bd,bd.encounters[1],bd.encounters[1].loot[1])
assert(F.Acquisition(drop,nil,bd).reachable)
assert(not F.Acquisition(drop,60,D.Get("hall-of-thanes")).reachable)
local foreign=ns.Copy(bd);foreign.ruleset="retail"
assert(not F.Acquisition(drop,60,foreign).reachable and not D.SourceAllowed(foreign))
local claim={ruleset="forever",source="fixture",availability="confirmed",verifiedBuild=71427,observedBuild=70959}
assert(not F.Current(claim))
claim.observedBuild=71427
assert(F.Current(claim))
claim.reference=true
assert(not F.Current(claim))
assert(not F.BuildMatches({ruleset="classic",build=71427}))
print("Matched 34 wings, 298 boss identities, 2572 source drops and all donation pairs in the loaded journal")
