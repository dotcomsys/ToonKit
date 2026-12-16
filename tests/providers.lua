-- Verify the consumer's post-policy view, independent of importer file names.
local ns=dofile("tests/load.lua")
local D,F=ns.Data,ns.Forever
ns.State.level=60
local lines={}
F.Report(lines)
assert(F.sources==D.sourceIndex and F.sources.revision==ns.Brand.version)
local report=table.concat(lines,"\n")
for _,r in ipairs(F.sources.sources) do
    assert(r.missing==0 and #r.revisions>0 and report:find(r.name,1,true),r.name)
end
for _,edition in ipairs({"classic","retail","anniversary","private"}) do
    local row={id=1,ruleset=edition,availability="confirmed",verifiedBuild=71427,source="fixture"}
    assert(not ns.Rules.ForeverContent(row) and not F.Current(row) and not F.Acquisition(row).reachable)
end
assert(not F.Current({ruleset="forever",availability="confirmed",verifiedBuild=70959,source="fixture"}))
assert(not F.BuildMatches({build=71346}) and F.BuildMatches({build=71427}))
local conflict=false
for _,b in ipairs(D.collections) do
    assert(D.liveForever.bookQuests[b.item]==b.quest and D.liveForever.donationQuests[b.quest],b.name)
    if b.item==210177 then
        assert(not b.x and not b.y and #b.locations==0)
        conflict=true
    end
end
assert(conflict and #D.collections>=38)
for _,group in ipairs(D.dungeons) do
    assert(ns.Rules.ForeverContent(group))
    for _,quest in ipairs(group) do assert(quest.foreverLive and ns.Rules.ForeverContent(quest),quest.title) end
end
for _,raid in ipairs(D.foreverRaids) do assert(ns.Journal.Get(raid.slug or raid.key),raid.name) end
local original=GetBuildInfo
function GetBuildInfo()return "1.15.0","71427","",11500 end
assert(not F.Current({ruleset="forever",availability="confirmed",verifiedBuild=71427,source="fixture"}))
assert(not F.BuildMatches({build=71427}) and not F.Effects())
GetBuildInfo=original
-- Drive the Books screen with post-policy records. A disputed location
-- remains readable and eligible for hand-in, without an invented waypoint.
local B=ns.BooksUI
local function widget()
    return {SetEnabled=function(self,on)self.enabled=on end,SetText=function(self,s)self.text=s end,
        SetShown=function()end,IsShown=function()return true end}
end
for _,key in ipairs({"frame","pickup","navigate","turnin","title","filter","mode","count","detail"}) do B[key]=widget() end
B.pane={content={}}
ns.db.settings.bookMissingOnly=false
ns.UI.Release=function()end
local selectBook,rows
ns.Connected.List=function(_,list,_,change)selectBook=change;rows=list end
ns.World.Status=function()return "missing" end
B.Refresh()
assert(#rows==#D.collections)
selectBook("library:210177")
assert(B.selected and B.turnin.enabled and not B.pickup.enabled and not B.navigate.enabled)
for _,book in ipairs(D.collections) do
    if book.map and book.x and book.y then
        selectBook(book.id)
        assert(B.pickup.enabled and B.navigate.enabled and B.detail.text:find(book.name,1,true))
        return
    end
end
error("No located book reached the browser")
