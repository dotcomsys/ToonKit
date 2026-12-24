-- Exercise the complete Forever journal and class rules with a mock player spellbook.
local ns=dofile("tests/load.lua")
local D=ns.Journal
assert(ns.Data.classAdvice.SHAMAN.instances[48][2915][1].spell.element=="Fire")
local dungeons={}
for _,d in ipairs(D.Entries()) do
    if d.foreverLive and d.kind~="raid" and d.instanceID then dungeons[d.instanceID]=d end
end
local function boss(instance,id)
    for _,b in ipairs(dungeons[instance].encounters) do if b.id==id then return b end end
    error("No boss "..id)
end
local function advice(instance,id)
    return D.ClassAdvice(dungeons[instance],boss(instance,id))
end
local cases={
    SHAMAN={2959,3299,8166,1240692},
    DRUID={33,2750,2782,7068},
    MAGE={43,585,2139,5187},
    PRIEST={48,2911,527,8399},
    PALADIN={36,2744,1152,5208},
    ROGUE={47,2775,1766,14515},
    WARRIOR={3065,3496,18499,19134},
    WARLOCK={2959,3310,6229,17228},
    HUNTER={189,448,136,8989},
}
local total,classes,seen,unique=0,0,{},{}
ns.State.level=60
Enum={SpellBookSpellBank={Player=0}}
C_SpellBook={IsSpellKnown=function(_,bank) assert(bank==0);return true end}
for token,profile in pairs(ns.Data.classAdvice) do
    classes=classes+1
    ns.State.class=token
    local probe=assert(cases[token])
    local one=assert(advice(probe[1],probe[2]))[1]
    assert(one.spell==probe[3] and one.ability==probe[4],token)
    local tips=0
    for instance,rules in pairs(profile.instances) do
        local d=assert(dungeons[instance])
        seen[instance]=true
        local plan=assert(D.ClassPreparation(d),token.." "..d.slug)
        assert(plan.tools>0 and plan.learned==plan.tools and plan.unknown==0)
        local order,visited=0,{}
        for _,entry in ipairs(plan) do
            assert(entry.index>order and d.encounters[entry.index].name==entry.name)
            order=entry.index
            visited[d.encounters[order].id]=true
        end
        for id,match in pairs(rules) do
            local b=boss(instance,id)
            local key=token.." "..d.slug.." "..id
            unique[instance.."/"..id]=true
            assert(visited[id] and b.npc==match.npc,key)
            local rows=assert(D.ClassAdvice(d,b),key)
            assert(#rows==#match,key)
            for index,row in ipairs(rows) do
                local rule=match[index]
                local spell=rule.spell
                assert(row.status=="Learned" and row.learnedID==spell.ids[1],key)
                assert(row.text:find(rule.tip,1,true) and row.title:find(spell.name,1,true),key)
                assert(not (row.title..row.text):find("[^ -~]"),key)
                -- Only the original route and trash notes are independent of boss casts.
                if not rule.ability then
                    assert(token=="SHAMAN" and (instance==2970 or instance==2998 and row.spell==8170),key)
                else
                    local mechanic=assert(D.Mechanics(d,b),key)
                    assert(mechanic.instanceID==instance and mechanic.npc==b.npc,key)
                    local found=false
                    for _,cast in ipairs(mechanic.abilities) do
                        if cast.spellID==row.ability then
                            if not rule.flag then found=true end
                            for _,flag in ipairs(cast.flags or {}) do if flag==rule.flag then found=true end end
                        end
                    end
                    assert(found,key)
                end
                tips=tips+1
            end
        end
    end
    assert(tips>=8,token)
    total=total+tips
end
local function size(values) local n=0;for _ in pairs(values) do n=n+1 end;return n end
assert(classes==9 and total>=204 and size(seen)>=12)
print("Class prep - classes, instances, bosses, tips",classes,size(seen),size(unique),total)

-- Compound Scarlet journal. Whitemane's resurrection is never advertised as interruptible.
local sm=dungeons[189]
for _,b in ipairs(sm.encounters) do assert(D.Mechanics(sm,b).npc==b.npc,b.name) end
ns.State.class="ROGUE"
assert(advice(189,450)[1].ability==12039 and #advice(189,450)==1)
local wc=dungeons[43]
local lady=boss(43,585)
assert(not D.ClassAdvice(nil,lady) and not D.ClassPreparation(nil))
assert(not D.ClassAdvice(wc,{instanceID=43,npc=1,id=585}))
assert(not D.ClassAdvice(wc,{instanceID=189,npc=lady.npc,id=585}))
assert(not D.ClassAdvice(wc,{instanceID=43,npc=lady.npc,id=585,trash=true}))
local raid=ns.Copy(wc);raid.kind="raid";assert(not D.ClassPreparation(raid))
raid.kind=nil;raid.foreverLive=nil;assert(not D.ClassPreparation(raid))
local record=D.Mechanics(wc,lady)
local heal
for _,cast in ipairs(record.abilities) do if cast.spellID==5187 then heal=cast end end
local flags=heal.flags
heal.flags={"Magic"}
assert(not advice(43,585))
heal.flags=flags;heal.spellID=1;assert(not advice(43,585));heal.spellID=5187
record.npc=nil;assert(not advice(43,585));record.npc=lady.npc
local client=ns.API.Client
ns.API.Client=function() return {supported=false} end
assert(not D.ClassPreparation(wc))
ns.API.Client=client

-- Read every rank once per plan. A subsequent draw must see a newly learned rank.
local count=0
C_SpellBook.IsSpellKnown=function() count=count+1;return false end
local plan=assert(D.ClassPreparation(wc))
assert(count==4 and plan.tools==1 and plan.learned==0 and plan.unknown==0)
local row=advice(43,585)[1]
assert(row.status=="Not learned" and row.text==row.reason)
C_SpellBook.IsSpellKnown=function(id) return id==1769 end
assert(advice(43,585)[1].learnedID==1769 and D.ClassPreparation(wc).learned==1)
ns.State.level=5
assert(advice(43,585)[1].status=="Learned")
C_SpellBook.IsSpellKnown=function() return false end
assert(advice(43,585)[1].status=="Training level 12")
ns.State.level=60
local secret={}
function issecretvalue(value) return value==secret end
C_SpellBook.IsSpellKnown=function(id) if id==1767 then return secret end;return false end
assert(advice(43,585)[1].status=="Check spellbook" and D.ClassPreparation(wc).unknown==1)
C_SpellBook.IsSpellKnown=function() error("unreadable") end
assert(advice(43,585)[1].status=="Check spellbook")
C_SpellBook.IsSpellKnown=function() return true end
Enum.SpellBookSpellBank.Player=secret
assert(advice(43,585)[1].status=="Check spellbook")
Enum.SpellBookSpellBank.Player=0
C_SpellBook=nil
ns.State.level=secret
assert(advice(43,585)[1].status=="Check spellbook")
ns.State.class=secret
assert(not advice(43,585) and not D.ClassPreparation(wc))
ns.State.class="ROGUE"
ns.State.level=60
assert(not D.ClassAdvice(wc,{instanceID=43,npc=secret,id=585}))
assert(not D.ClassAdvice(wc,{instanceID=secret,npc=lady.npc,id=585}))
assert(not D.ClassAdvice(wc,{instanceID=43,npc=lady.npc,id=secret}))
print("Class rank, secret values, missing data and mechanic guards passed")

-- Use the real non-Shaman journal tab and button callbacks with inert frames.
local M,U,C,V=ns.Main,ns.UI,ns.Connected,ns.DungeonView
local function noop() end
local function frame()
    return {SetPoint=noop,SetEnabled=noop,GetHeight=function() return 22 end,
        GetWidth=function() return 930 end,GetStringHeight=function() return 16 end,
        SetVerticalScroll=noop,ClearAllPoints=noop,LockHighlight=noop,SetTextColor=noop}
end
local tab,lines,links=nil,{},{}
U.Button,U.Cycle,U.Label,U.Edit,U.Tooltip,U.Placeholder=frame,frame,frame,frame,noop,noop
U.Options=function(_,items,_,_,callback)
    for _,item in ipairs(items) do if item.value=="preparation" then
        assert(item.label=="Rogue prep")
        tab=function() callback("preparation") end
    end end
    return frame()
end
M.body,M.scroll,M.width,M.y=frame(),frame(),1160,0
M.scroll.GetHeight=function() return 760 end
M.OpenPage=function(_,fn) fn() end
M.Line=function(text) lines[#lines+1]=text;return frame() end
M.Heading=M.Line
M.Action=function(name,fn) if name=="Bosses & Loot" then links[#links+1]=fn end;return frame() end
C.Read=function(_,render) render() end
C.Pane=function() local pane=frame();pane.scroll=frame();return pane end
C.UpdateScroll,C.ItemTiles,C.JournalList=noop,noop,noop
ns.Travel.RecordedDoors=function() return {} end
ns.SpecItemAdvice.ProfileForSpec=noop
D.Drops=function() return {} end
ns.State.faction="Alliance"
V.dungeon,V.tab=wc.slug,"loot"
M.Dungeons()
assert(tab)
tab()
M.Dungeons()
assert(V.tab=="preparation" and #links==#D.ClassPreparation(wc))
assert(table.concat(lines," "):find("Spellbook unavailable"))
assert(not table.concat(lines," "):find("Keep enough Energy"))
C_SpellBook={IsSpellKnown=function(id) return id==1769 end}
links[2]()
lines={}
M.Dungeons()
assert(V.tab=="loot" and V.boss==D.ClassPreparation(wc)[2].index)
assert(table.concat(lines," "):find("Keep enough Energy"))
ns.State.class="MAGE"
V.dungeon,V.tab="hall-of-thanes","preparation"
tab=nil
M.Dungeons()
assert(not tab and V.tab=="loot")
print("Non-Shaman preparation, rank refresh, boss navigation and empty-plan fallback passed")
