local ns={Data={talents={}},State={class="SHAMAN",level=33},Listen=function()end,
 Rules={Cap=function()return 60 end},Safe=function(v) return v end}
for _,file in ipairs({"Data/BuildGuides","Systems/Talents","Systems/NativeTalents"}) do assert(loadfile("ToonKit/"..file..".lua"))("ToonKit",ns) end
local T=ns.Talents
local guide,classes,count,activities=nil,0,0,{}
for class,list in pairs(ns.Data.referenceBuilds) do
    classes=classes+1
    for _,g in ipairs(list) do
        activities[g.kind]=true;count=count+1
        local ranks={}
        for i=1,#g.order,2 do
            local group=ns.Data.referenceTalents[class][1+tonumber(g.order:sub(i,i))]
            local row=assert(group[1+tonumber(g.order:sub(i+1,i+1),36)],g.id)
            ranks[row]=(ranks[row] or 0)+1
            assert(ranks[row]<=row[4],g.id.." "..row[1])
        end
        if g.id=="enhancement-shaman-pve-guide" then guide=g end
    end
end
assert(classes==9 and count==140 and activities["Endgame PvE"] and activities["Endgame PvP"] and activities.Leveling)
local trees={}
ns.Data.talents.SHAMAN={trees=trees}
for i,tree in ipairs(ns.Data.referenceTalents.SHAMAN) do
    trees[i]={name=tree.name,talents={}}
    for j,d in ipairs(tree) do
        local node={node=i*100+j,name=d[1],row=d[2]+1,col=d[3]+1,max=d[4],parents={},anyParent={},excludes={}}
        trees[i].talents[j]=node
        T.nodes[i..":"..node.node]={available=true,canPurchase=true}
    end
end
T.nativeDefinitions=true;T.available=true;T.mismatches=0
local ranks,order=T.DecodeRecommendation(guide)
assert(ranks and T.Definition(order[24]).name=="Spirit Weapons")
local later=T.Definition(order[25])
later.name="Fixture mismatch"
local r,valid,why=T.DecodeRecommendation(guide,24)
assert(r and #valid==24,why or "later mismatch disabled point 24")
ns.char={builds={},draft={untouched=true},activeBuild="manual"}
ns.Message=function()end;ns.Emit=function()end
local plan=assert(T.SavePreview(guide,24))
assert(ns.char.builds[plan].level==33 and #ns.char.builds[plan].order==24 and ns.char.draft.untouched and ns.char.activeBuild=="manual")
assert(not T.SavePreview(guide,25) and T.SavePreview(guide,24)~=plan)
local _,failed,reason=T.DecodeRecommendation(guide)
assert(not failed and reason:find("25") and reason:find("Mental Quickness") and reason:find("Fixture mismatch"),reason)
for i=1,23 do T.actual[order[i]]=(T.actual[order[i]] or 0)+1 end
local text,nextKey=T.GuideStatus(guide,24)
assert(nextKey==order[24] and text:find("Spirit Weapons"),text)
T.nodes[order[24]].canPurchase=false
assert(not select(2,T.GuideStatus(guide,24)))
T.actual[order[24]]=1
assert(not select(2,T.GuideStatus(guide,24)))
T.actual[order[24]]=0;T.actual[order[25]]=1
assert(T.GuideStatus(guide,24):find("differ"))
print(classes.." classes, "..count.." guide orders")

-- Exercise loading, native icon lookup and per-node purchase gates.
ns.char={playstyle="auto",builds={old=true}}
ns.Data.gearTrees={};ns.Data.priorities={}
function GetBuildInfo() return "1.60.1","71427" end
ns.Copy=function(t)return t end
ns.Safe=function(v,d)if v==nil then return d end;return v end
ns.Forever={Limit=function()end,Spell=function(id)return {name="Live "..id,iconID=id+1} end}
local buy=true
ns.API={Call=function(_,method,a,b)
    if method=="GetActiveConfigID" then return 42 end
    if method=="GetConfigInfo" then return {treeIDs={10}} end
    if method=="GetGroupDisplayInfoByTreeID" then return {{groupID=1},{groupID=2},{groupID=3}} end
    if method=="GetTreeNodes" then return {1,2,3} end
    if method=="GetNodeInfo" then return {groupIDs={b},entryIDs={b},maxRanks=1,currentRank=0,posX=1,posY=1,isAvailable=true} end
    if method=="GetEntryInfo" then return {definitionID=b} end
    if method=="GetDefinitionInfo" then return {spellID=a+100} end
    if method=="CanPurchaseRank" then return buy end
end}
T.Read()
assert(T.nodes["2:2"].icon==103 and T.nodes["2:2"].canPurchase)
assert(ns.char.legacyTalentPlans[1].builds.old)
buy=nil;T.Read()
assert(not T.nodes["2:2"].canPurchase)

-- Drive the loaded class/spec/activity selectors. Every published order
-- must occur exactly once, including separate feral roles.
local function noop() end
local function frame(w,h)
    return setmetatable({w=w or 20,h=h or 24},{__index=function(_,key)
        if key:match("^Set") or key=="ClearAllPoints" then return noop end
        if key=="CreateTexture" or key=="CreateFontString" then return function() return frame() end end
        if key=="GetWidth" then return function(self)return self.w end end
        if key=="GetHeight" then return function(self)return self.h end end
        if key=="GetFrameLevel" or key=="GetStringHeight" then return function()return 16 end end
    end})
end
local seen,selectors={},0
ns.UI={Options=function()return frame()end,Panel=function(_,w,h)return frame(w,h)end,
    Cycle=function(_,values)
        for _,row in ipairs(values) do if type(row.value)=="string" then
            assert(not seen[row.value],row.value);seen[row.value]=true
        end end
        return frame()
    end,Edit=function()return frame()end,New=function()return frame()end,
    Dependency=noop,Label=function()return frame()end,ClientTexture=noop,Tooltip=noop}
local M={scroll=frame(1180,685),width=1180}
ns.Main=M;ns.State.class="OTHER";ns.Data.talentGuideTrees={}
for _,file in ipairs({"Data/Editorial","UI/TalentLibrary"}) do assert(loadfile("ToonKit/"..file..".lua"))("ToonKit",ns) end
for class=1,9 do
    for spec=1,class==1 and 4 or 3 do
        for _,mode in ipairs({"pve","pvp","leveling","dungeon","duo"}) do
            M.talentLibraryClass,M.talentLibrarySpec,M.talentLibraryMode=class,spec,mode
            M.y=0;M.TalentLibrary();selectors=selectors+1
        end
    end
end
for _,list in pairs(ns.Data.referenceBuilds) do for _,g in ipairs(list) do assert(seen[g.id],g.id) end end
assert(selectors==140)
