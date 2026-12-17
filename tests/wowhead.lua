-- Run against the loaded manifest, with deterministic client API fixtures.
local ns=dofile("tests/load.lua")
local T,M,U,S=ns.Talents,ns.Main,ns.UI,ns.State
local count,pages,profiles,modes,ids,partial=0,{},{},{},{},0
local function size(values)
    local n=0
    for _ in pairs(values) do n=n+1 end
    return n
end
for class,catalog in pairs(ns.Data.wowheadBuilds) do
    for _,guide in ipairs(catalog) do
        assert(guide.source=="Wowhead Forever" and guide.inferred and guide.token==class)
        assert(guide.url:find("https://www.wowhead.com/forever/guide/classes/"..class:lower().."/"..guide.spec.."/",1,true)==1)
        assert(not ids[guide.id] and guide.to<=60 and guide.to==9+#guide.order/2)
        count=count+1;ids[guide.id]=guide
        if guide.to<60 then partial=partial+1;assert(guide.to==53 or guide.to==40) end
        pages[guide.url]=true
        profiles[guide.token..guide.spec..guide.role]=true
        modes[guide.mode]=true
        local trees=T.GuideTrees(guide,class)
        local ranks={}
        for p=1,#guide.order,2 do
            local ti=1+tonumber(guide.order:sub(p,p))
            local i=1+tonumber(guide.order:sub(p+1,p+1),36)
            local tree=trees[ti]
            local node=assert(tree[i])
            local earned=0
            for _,def in ipairs(tree) do if def[2]<node[2] then earned=earned+(ranks[def] or 0) end end
            assert(earned>=5*node[2],guide.id.." tier")
            local parent=ns.Data.wowheadPrerequisites[class][ti][i]
            if parent then assert(ranks[tree[parent]]==tree[parent][4],guide.id.." parent") end
            ranks[node]=(ranks[node] or 0)+1
            assert(ranks[node]<=node[4],guide.id.." cap")
        end
    end
end
assert(count==151 and partial==4 and size(pages)==56 and size(profiles)==28 and size(modes)==5)
local druid=ids["wh-druid-balance-dps-guide-1"]
assert(T.GuideTrees(druid,"DRUID")[1][1][1]=="Starlight Wrath")
assert(T.GuideTrees(druid,"DRUID")[1][11][4]==2)
assert(T.GuideTrees(ids["wh-druid-restoration-healer-guide-2"],"DRUID")[1][1][1]=="Improved Wrath")
assert(T.GuideTrees(druid,"SHAMAN")==nil)
local shaman=ids["wh-shaman-enhancement-dps-guide-1"]
assert(shaman.title:find("17/33/1",1,true) and ids["wh-shaman-enhancement-dps-guide-2"].title:find("17/31/3",1,true))

-- Record the guide UI at the widget boundary, including selectable callbacks.
local actions,cycles,tips,art,edges,labels,frames
local function noop() end
local function widget(w,h)
    local methods={
        GetWidth=function() return w or 26 end,GetHeight=function() return h or 28 end,
        GetFrameLevel=function() return 2 end,GetStringHeight=function() return 15 end,
        CreateTexture=function()return widget()end,CreateFontString=function()return widget()end,
        SetTexture=function(_,id) if id then art[id]=true end end,
        ClearAllPoints=noop,Show=noop,Hide=noop,
    }
    return setmetatable({}, {__index=function(_,key) if key:match("^Set") then return methods[key] or noop end;return methods[key] end})
end
U.New=function(_,_,_,role) frames[role]=(frames[role] or 0)+1;return widget() end
U.Panel=function(_,w,h) return widget(w,h) end
U.Label=function(_,label) labels[#labels+1]=label;return widget() end
U.Edit=function()return widget()end
U.Button=function(_,label,_,action)actions[label]=action;return widget()end
U.Tooltip=function(_,name,lines) tips[name]=table.concat(lines or {}," ") end
U.Dependency=function()edges=edges+1 end
U.ClientTexture=noop
U.Options=function(_,options,cur,_,fn)
    if options[1].icon then assert(#options==(S.class=="DRUID" and 4 or 3)) end
    for _,row in ipairs(options) do actions[row.label]=function() fn(row.value) end end
    return widget()
end
U.Cycle=function(_,values,cur,_,fn)
    local choice={values=values,current=cur,choose=fn}
    cycles[#cycles+1]=choice
    return widget()
end
M.scroll=widget(1180,685);M.width=1180;M.Line=noop
M.Render=function()
    M.y=0
    actions,cycles,tips,art,edges,labels,frames={},{},{},{},0,{},{}
    M.TalentLibrary()
end
ns.Message=noop;ns.Emit=noop
local visible={}
local empty={}
for class in pairs(ns.Data.wowheadBuilds) do
    S.class=class;S.level=45
    M.talentLibraryOwner=class
    for i=1,class=="DRUID" and 4 or 3 do
        M.talentLibrarySpec=i
        for _,mode in ipairs({"pve","leveling","instance","pvp","duo","dungeon","raid"}) do
            M.talentLibraryMode=mode
            M.Render()
            if not cycles[1] then
                empty[#empty+1]=class..i..":"..mode
                assert(table.concat(labels):find("No verified"))
                assert(actions["View PvE"] or actions["View leveling"])
            end
            for _,row in ipairs(cycles[1] and cycles[1].values or {}) do
                local guide=ids[row.value]
                if guide then
                    assert(guide.token==class and row.label:find(guide.source,1,true))
                    if mode=="raid" then assert(guide.raid)
                    else assert(guide.mode==mode or guide.mode=="both" and (mode=="pve" or mode=="instance")) end
                else
                    assert(row.label:find("WoW Forever Builds",1,true))
                    if mode=="raid" then assert(row.label:lower():find("raid")) end
                end
                visible[row.value]=true
            end
        end
    end
end
assert(size(visible)==151+140)
table.sort(empty)
assert(table.concat(empty,",")=="DRUID2:dungeon,DRUID2:duo,DRUID4:duo,HUNTER2:duo,HUNTER3:duo,MAGE1:duo,MAGE2:duo,PALADIN1:duo,PRIEST2:duo,ROGUE1:duo,ROGUE3:duo,SHAMAN1:duo,WARLOCK3:duo,WARRIOR1:instance,WARRIOR2:duo,WARRIOR3:duo")
local arms=ids["wh-warrior-arms-dps-guide-3"]
assert(arms.layout=="vgakgd" and arms.title:find("35/16/0",1,true))
local position=1
for tree,values in ipairs({"04323213132215201","05500105"}) do
    for i=1,#values do
        local key=(tree-1)..("0123456789abcdefg"):sub(i,i)
        local rank=tonumber(values:sub(i,i))
        assert(arms.order:sub(position,position+2*rank-1)==key:rep(rank))
        position=position+2*rank
    end
end
assert(position==#arms.order+1)
print("196 activity selections, 180 sourced and 16 explicit alternatives")
for key in pairs(ids) do assert(visible[key],key) end

S.class="PALADIN";M.talentLibraryOwner=S.class;M.talentLibrarySpec=3
M.talentLibraryMode="instance";M.Render()
assert(cycles[1] and #cycles[1].values==2,"Retribution raid builds must also be offered in Dungeons")
local ret=cycles[1].current
actions.Raiding()
assert(cycles[1].current==ret and #cycles[1].values==3 and ret=="wh-paladin-retribution-dps-guide-1")
assert(cycles[1].values[1].label:find("Unsealed Wrath") and cycles[1].values[2].label:find("Shockadin"))
actions.PvE()
actions["WoW Forever Builds"]()
assert(cycles[1].current=="retribution-paladin-pve-guide")
actions["Wowhead Forever"]()
assert(cycles[1].current==ret)
actions["All sources"]()
actions["Duo leveling"]()
assert(cycles[1].current=="warrior-paladin-retribution-paladin-group-leveling")
actions["Wowhead Forever"]()
assert(not cycles[1] and actions["Show all sources"])
actions["Show all sources"]()
assert(cycles[1].current=="warrior-paladin-retribution-paladin-group-leveling")

-- Inject a real-layout Shaman with one missing texture, bonus ranks, a
-- renamed group, and pending / missing responses. Confirm no plan mutation.
S.class="SHAMAN";S.level=45
local groups,nodes,data={},{},{}
for ti,tree in ipairs(T.GuideTrees(shaman)) do
    groups[ti]={groupID=ti,displayName=ti==1 and "Elemental Combat" or tree.name,orderIndex=ti,icon=900+ti}
    for i,d in ipairs(tree) do
        local id=ti*100+i
        nodes[#nodes+1]=id
        data[id]={name=d[1],maxRanks=d[4],entryIDs={id},groupIDs={ti},posX=d[3],posY=d[2],isAvailable=true,
            ranksPurchased=0,currentRank=0,activeRank=0,ranksIncreased=0,canPurchaseRank=true}
    end
end
local spent,stage,missing,bad,broken=0,false,false,false,false
ns.API.Call=function(_,method,a,b)
    if method=="GetActiveConfigID" then return 1 end
    if method=="GetConfigInfo" then return {treeIDs={11}} end
    if method=="GetTreeNodes" then return nodes end
    if method=="GetGroupDisplayInfoByTreeID" then return groups end
    if method=="ConfigHasStagedChanges" then return stage end
    if method=="GetTreeCurrencyInfo" then return {{traitCurrencyID=11,spent=spent,quantity=36-spent}} end
    if method=="GetNodeInfo" then
        if missing and b==202 then return nil end
        if broken then error("fixture API failed") end
        return data[b]
    end
    if method=="GetEntryInfo" then return {definitionID=b} end
    if method=="GetDefinitionInfo" then return {spellID=a} end
    if method=="GetSpellInfo" then
        local spell={name=data[a].name}
        if a~=101 then spell.iconID=a+500 end
        if bad and a==202 then spell.name="Changed node" end
        return spell
    end
end
ns.char.playstyle="auto";ns.char.builds={}
T.Read()
assert(T.available and T.GearTree(1)[1]=="Elemental")
groups[1].displayName="Renamed"
T.Read()
assert(T.GearTree(1)[1]=="Elemental")
local rank,paid,active,bonus=T.NativeRank({ranksPurchased=0,currentRank=1,activeRank=1,ranksIncreased=1})
assert(rank==0 and paid and active==1 and bonus==1)
assert(not T.NativeRank({currentRank=1,ranksIncreased=1}))
local suggestions=T.Recommendations()
assert(suggestions[1].title:find("Wowhead Forever",1,true) and suggestions[#suggestions].title:find("WoW Forever Builds",1,true))
local full,order,why=T.DecodeRecommendation(shaman)
assert(full and #order==51,why)
data[202].activeRank=3;data[202].currentRank=3;data[202].ranksPurchased=2;data[202].ranksIncreased=1;spent=2
T.Read()
assert(T.rankReport.purchased==2 and T.rankReport.bonus==1 and T.actual["2:202"]==2)
assert(T.specKey=="2" and T.role=="melee")
M.talentLibrarySpec=nil;M.talentLibraryMode="pve"
M.Render()
assert(cycles[1].current==shaman.id and cycles[2].current==-2)
assert(tips[data[202].name]:find("Next legal point") and tips[data[202].name]:find("Bonus +1",1,true),tips[data[202].name])
assert(tips[data[101].name] and art[702] and art[902] and not art[601] and edges>0)
assert(frames.talentGuideNode==#nodes and not frames.talentGuideName)
assert(table.concat(labels):find("ToonKit inferred order"))
actions.Names();assert(frames.talentGuideName==#nodes);actions.Icons()
cycles[2].choose(-1)
assert(cycles[2].current==-1)
ns.char.draft={untouched=true};ns.char.activeBuild="personal"
actions["Save preview"]()
local name,plan=next(ns.char.builds)
assert(name and plan.guideID==shaman.id and plan.guideURL==shaman.url and plan.orderOrigin:find("inferred") and #plan.order==51)
assert(ns.char.draft.untouched and ns.char.activeBuild=="personal")
cycles[2].choose(-2);actions["Save preview"]()
assert(size(ns.char.builds)==2)
for _,saved in pairs(ns.char.builds) do assert(saved==plan or #saved.order==36) end
actions.Dungeons()
assert(cycles[1].current=="wh-shaman-enhancement-dps-guide-2")
actions.PvE();cycles[1].choose("enhancement-shaman-pve-guide")
assert(cycles[1].current=="enhancement-shaman-pve-guide" and table.concat(labels):find("WoW Forever Builds"))
actions["My talents"]();assert(frames.learnedTalent and table.concat(labels):find("Bonus %+1"))
actions["Build guides"]()
-- A player may already hold a valid off-order rank. Find a point
-- the live client permits without assuming that the preview is history.
local prior=T.actual
T.actual={["1:102"]=1}
local cue,key,step=T.GuideStatus(shaman,51)
assert(key==order[1] and step==1,cue)
T.nodes[key].canPurchase=false
local _,other=T.GuideStatus(shaman,51)
assert(other~=key)
T.nodes[key].canPurchase=true
T.actual=prior
-- Level 34, one point unspent. Concussion is part of the full build,
-- even though a generated preview would fill Enhancement first.
local level=S.level
S.level=34
for _,g in ipairs({shaman,ids["wh-shaman-enhancement-dps-level-1"]}) do
    local learned,sequence=T.DecodeRecommendation(g,23)
    assert(learned and not learned["1:102"])
    learned["1:102"]=1
    T.actual=learned
    local message,legal,index=T.GuideStatus(g,25)
    assert(legal and index==24 and message:find("Next point"),message)
    local _,fullOrder=T.DecodeRecommendation(g)
    local personal=assert(T.PersonalPreview(g,25,index,fullOrder))
    local preview,adjusted=T.DecodeRecommendation(personal,25)
    assert(preview["1:102"]==1 and adjusted[25]==legal and T.Total(preview)==25)
    M.talentLibrarySpec=2;M.talentLibraryMode=g.mode;M.guideID=g.id;M.guidePoint=-2
    M.Render()
    assert(table.concat(labels):find("Personalized preview"))
    assert(tips.Concussion:find("Target 1/5") and tips.Concussion:find("Learned 1") and tips.Concussion:find("Final target 5/5"))
    actions["Full build"]()
    assert(tips.Concussion:find("Target 5/5"))
    actions["My level"]()
    assert(tips.Concussion:find("Target 1/5"))
    actions["Save preview"]()
    local found=false
    for _,saved in pairs(ns.char.builds) do
        if saved.guideID==g.id and saved.level==34 then
            assert(saved.ranks["1:102"]==1 and saved.orderOrigin:find("personalized"))
            found=true
        end
    end
    assert(found)
    assert(select(2,T.GuideStatus(g,10))==legal and select(2,T.GuideStatus(g,51))==legal)
    T.nodes[legal].canPurchase=false
    local _,other=T.GuideStatus(g,25)
    assert(other and other~=legal)
    T.nodes[legal].canPurchase=true
    T.actual["1:102"]=0;T.actual["1:108"]=1
    local why,badKey=T.GuideStatus(g,25)
    assert(not badKey and why:find("Elemental Warding"),why)
end
T.actual=prior;S.level=level
local previousCall=ns.API.Call
ns.API.Call=function(api,method,a,b)
    if method=="GetSpellInfo" and a==202 then return nil end
    if method=="GetSpellName" and a==202 then return data[202].name end
    if method=="GetSpellTexture" and a==202 then return 702 end
    return previousCall(api,method,a,b)
end
T.Read()
assert(T.available and T.nodes["2:202"].icon==702 and T.nodes["2:202"].name==data[202].name)
ns.API.Call=previousCall
local rev=T.revision
data[202].ranksPurchased=0;data[202].currentRank=1;data[202].activeRank=1;spent=0
T.Read()
assert(T.available and T.Total(T.actual)==0 and T.specKey=="unresolved" and T.revision>rev)
stage=true;T.Read();assert(not T.available and T.readReason:find("pending"))
stage=false;missing=true;T.Read();assert(not T.available)
missing=false;broken=true;T.Read();assert(not T.available and T.specKey=="unresolved")
broken=false;spent=3;T.Read();assert(not T.available and T.readReason:find("Committed"))
spent=0;bad=true;T.Read();assert(T.available and not T.DecodeRecommendation(shaman))
actions.Enhancement();M.guideID=shaman.id;M.Render()
assert(not actions["Save preview"] and T.guideDiagnostic:find("Changed node"))
bad=false;T.Read();assert(T.available and ns.char.builds[name]==plan and ns.char.draft.untouched)
-- A different live graph archives old drafts. The original layout
-- restores those edits and its active selection on return.
local cap=data[101].maxRanks
ns.char.draftOrderOrigin="fixture"
data[101].maxRanks=cap+1
T.Read();assert(not next(ns.char.builds) and not ns.char.activeBuild)
data[101].maxRanks=cap
T.Read()
assert(ns.char.builds[name].guideID==shaman.id and ns.char.activeBuild=="personal")
assert(ns.char.draft.untouched and ns.char.draftOrderOrigin=="fixture")
print("Verified 151 Forever allocations, 140 alternate orders, selectors and live-rank recovery")
