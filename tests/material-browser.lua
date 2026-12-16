local ns=dofile("tests/load.lua")
local R,index,M,U,C=ns.GearRequirements,ns.Data.reagentRecipeIndex,ns.Main,ns.UI,ns.Connected
ns.State.bags,ns.State.faction,ns.State.level={},'Alliance',45
local rows=R.MaterialBrowser({})
local links=0
for _,row in ipairs(rows) do links=links+row.total end
assert(#rows>=545 and links>=7372 and not next(ns.API.queued))
assert(#R.MaterialBrowser({knowledge="unknown"})==0 and #R.MaterialBrowser({knowledge="known"})==0)
local total=0
for spell,notes in pairs(index.craftNotes) do
    total=total+1
    for id,n in pairs(notes.ingredients) do
        assert(n>0 and index.references[id])
        local listed=false
        for _,spells in pairs(index.references[id]) do listed=listed or spells[spell] end
        assert(listed)
    end
    if notes.gray then assert((not notes.skill or notes.skill<=notes.yellow) and notes.yellow<=notes.green and notes.green<=notes.gray) end
end
assert(total==2218 and index.catalogBuild==71346)
ns.State.bags={{id=4471,info={name="Flint and Tinder",classID=7},count=1},{id=2589,count=3},{id=2589,count=6}}
rows=R.MaterialBrowser({scope="bags"})
assert(rows[1].id==2589 and rows[1].count==9 and rows[2].total==0)
assert(R.MaterialBrowser({scope="other"})[1].id==4471)
R.ProfessionSkill=function(id) if id==197 then return "Tailoring",100 end end
rows=R.MaterialBrowser({scope="mine",minSkill=1,maxSkill=75})
assert(#rows>0)
for _,row in ipairs(rows) do
    for profession,spells in pairs(row.uses) do
        assert(profession=="Tailoring")
        for _,spell in ipairs(spells) do assert(index.craftNotes[spell].skill<=75) end
    end
end
local buttons,menu,output,choose,search={},{},{}
local function noop()end
local function frame()return {SetEnabled=noop,SetPoint=noop,GetHeight=function()return 27 end,LockHighlight=noop,SetTextColor=noop}end
U.Button=function(_,name,_,fn)buttons[name]=fn;return frame()end
U.Edit=function(_,_,_,fn)search=fn;return frame()end
U.Placeholder=noop
C.Pane=function()return {content=frame(),scroll=frame()}end
C.ScrollJournalList=function(_,items,id,cb) rows,choose=items,cb end
C.Read=function(_,draw)draw()end
M.scroll,M.body,M.y,M.professionPage=frame(),frame(),0,"reagents"
M.Choose=function(items,_,_,printName) if items[1] then M.Line(printName(items[1]));return 1 end end
M.Line=function(text)output[#output+1]=text;return frame()end
M.Heading,M.Action=M.Line,frame
M.Render=function() M.y,output=0,{};M.Professions() end
ns.QuestWorkspace.Menu=function(_,items) for _,item in ipairs(items) do menu[item[1]]=item[2] end end
M.Render()
assert(M.reagentRecord.itemID==2589 and M.reagentRecord.spell and #rows>=545)
buttons["All materials  v"]();menu["In my bags"]()
assert(#rows==2)
choose(4471)
assert(M.reagentRecord.itemID==4471 and not M.reagentRecord.spell)
assert(rows[2].kind=="Crafting tool" and table.concat(output," "):find("Basic Campfire"))
buttons["Clear filters"]()
buttons["All professions  v"]();menu["Tailoring"]()
search("2589")
assert(M.reagentRecord.profession=="Tailoring" and #rows==1)
assert(table.concat(output," "):find("Ingredients") and table.concat(output," "):find("71346"))
buttons["All recipes  v"]();menu["Unlearned recipes"]()
assert(table.concat(output," "):find("No matching materials"))
print("Material browser, filters, catalog and historical details",links,total)
