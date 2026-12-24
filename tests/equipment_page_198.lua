-- A retained scan alone does not protect open controls. Drive the journal's
-- pooled widgets and count page rebuilds while timers and item replies run.
local ns=dofile("tests/load.lua")
local widgets=dofile("tests/fixtures/ui.lua")
widgets.GetScale=widgets.GetEffectiveScale
local M,U,S,E=ns.Main,ns.UI,ns.State,ns.EquipmentView
S.name,S.className,S.class,S.level,S.faction="Tester","Paladin","PALADIN",45,"Alliance"
ns.char.equipmentSpec="Retribution"
ns.char.journeyPaused=true
ns.Data.gear,ns.Data.gearSources,ns.Data.dungeons,ns.Data.questSupport={},{},{},nil
ns.Journal.Entries=function() return {} end
M.UpdateGuide=function() end
ns.Navigation.Refresh=M.UpdateGuide
local now,queue=0,{}
C_Timer.After=function(delay,run) queue[#queue+1]={at=now+delay,run=run} end
local function drain()
    for _=1,2000 do
        if #queue==0 then
            for key,err in pairs(ns.errors) do error(key.." "..err) end
            return
        end
        local i=1
        for k,v in ipairs(queue) do if v.at<queue[i].at then i=k end end
        local event=table.remove(queue,i)
        now=event.at;event.run()
    end
    error("Equipment timers did not settle")
end
local function loaded(id)
    for _,fn in ipairs(ns.events.ITEM_DATA_LOAD_RESULT) do fn(id,true) end
end
-- Synthetic comparisons isolate redraws from class scoring. The second
-- item's native response arrives in a later batch.
local first,second=991901,991902
local cold={[first]=true,[second]=true}
for id=first,second do
    ns.Data.gearSources[#ns.Data.gearSources+1]={id=id,sourceKind="vendor",source="Fixture",sourceKnown=true,provenance="test"}
end
C_Item={
    GetItemInfo=function(key)
        local id=tonumber(key) or tonumber(key:match("item:(%d+)"))
        if not cold[id] then return "Helm "..id,"item:"..id,3,40,30,"Armor","Plate",1,"INVTYPE_HEAD",15,20,4 end
    end,
    RequestLoadItemDataByID=function(id)
        if id==first then
            C_Timer.After(.05,function()
                assert(E.job.pending[first] and E.job.pending[second])
                ns.Emit("ITEM_DATA_READY",{[991999]=true})
            end)
        end
        C_Timer.After(id==first and .5 or 1.2,function() cold[id]=nil;loaded(id) end)
    end,
}
ns.Gear.EquipCheck=function() return true end
ns.ItemComparison.GearDecision=function() return "Upgrade",{kind="upgrade",delta=20,slot=1} end
local renders,clears,render,clear=0,0,M.Render,M.Clear
M.Render=function() renders=renders+1;return render() end
M.Clear=function() clears=clears+1;return clear() end
local function settle()
    local r,c=renders,clears
    drain()
    assert(renders==r and clears==c,("Background callbacks caused %d renders and %d clears"):format(renders-r,clears-c))
end
local function tab(label)
    local options=M.body._frames["Frame::inlineOptions"][1]
    for _,button in ipairs(options._frames["Button:BackdropTemplate:action:option"]) do
        if button:GetText()==label then button:Fire("OnClick");return end
    end
    error("Missing Equipment tab "..label)
end
M.Create()
M.OpenEquipmentHome()
settle()
tab("Upgrades")
local edit=M.body._frames["EditBox:InputBoxTemplate:"][1]
edit:SetText("unfinished query")
settle()
local job=assert(E.job)
assert(not job.running and not next(job.pending) and job.byID[first] and job.byID[second])
assert(edit:IsShown() and edit:GetText()=="unfinished query")
local rows=M.visiblePanes.gearCandidates.content._frames["Button:BackdropTemplate:journalSelection"]
assert(rows[1]:IsShown() and rows[2]:IsShown())
rows[2]:Fire("OnClick","LeftButton")
assert(E.selected==second)
settle()
local hidden=0
rows[2]:HookScript("OnHide",function() hidden=hidden+1 end)
loaded(first);loaded(second)
ns.Talents.revision=(ns.Talents.revision or 0)+1
ns.Emit("STATE_CHANGED",{talents=true})
settle()
assert(E.job==job and E.selected==second and hidden==0,"Equivalent replies removed the selected row")
local picker
for _,button in ipairs(M.body._frames["Button:BackdropTemplate:action:"]) do
    if button.choiceTitle=="Choose an equipment slot" then picker=button end
end
assert(picker):Fire("OnClick")
for _=1,3 do
    loaded(first);loaded(second)
    ns.Talents.revision=(ns.Talents.revision or 0)+1
    ns.Emit("STATE_CHANGED",{talents=true})
    settle()
    assert(U.choiceWindow:IsShown() and E.job==job and E.selected==second)
end
U.choiceWindow:Hide()
tab("Tracked")
loaded(first);settle()
-- A queued request from a different page cannot clear a newly opened list.
M.OpenPage("Settings")
M.QueueJournalRefresh()
M.OpenEquipmentHome()
tab("Upgrades")
settle()
assert(E.job==job and E.scope=="leveling")
-- Background navigation, storage and equivalent quest notifications cannot
-- reset the search. A real change of equipment must still update scores.
ns.DungeonView.followPath={leg=1}
ns.Emit("STATE_CHANGED",{quests=true,storage=true})
settle()
ns.DungeonView.followPath=nil
local firstCold=992100
for id=firstCold-32,firstCold+179 do
    cold[id]=id>=firstCold
    ns.Data.gearSources[#ns.Data.gearSources+1]={id=id,sourceKind="vendor",source="Fixture",sourceKnown=true,provenance="test"}
end
ns.Data.gearSources[2].requirements=string.rep("Details ",650)
ns.ItemComparison.GearDecision=function(item)
    return "Upgrade",{kind="upgrade",delta=item.id>=firstCold and 40 or 20,slot=1}
end
rows[2]:Fire("OnClick","LeftButton")
assert(E.selected==second)
local before=renders
S.inventoryRevision=(S.inventoryRevision or 0)+1
ns.Emit("STATE_CHANGED",{inventory=true})
local anchor,top,offset,detailsEnd
local function rowOffset(pane,key)
    for _,entry in ipairs(pane.scroll.entries) do
        if entry.row and entry.row.value==key then return entry.y end
    end
    error("Missing gear row")
end
C_Timer.After(1.1,function()
    assert(E.job~=job and next(E.job.pending) and E.selected==second)
    local list,details=M.visiblePanes.gearCandidates,M.visiblePanes.gearDetails
    anchor=firstCold-20
    top=rowOffset(list,anchor)
    offset=top+7
    assert(list.scroll.pages.range>offset)
    list.scroll:SetVerticalScroll(offset)
    detailsEnd=details.scroll.pages.range
    assert(detailsEnd>100)
    details.scroll:SetVerticalScroll(detailsEnd)
    edit:SetText("draft during 180 cold replies")
    for _,button in ipairs(details._frames["Button:BackdropTemplate:action:"]) do
        if button:GetText()=="More" then button:Fire("OnClick");break end
    end
    assert(ns.QuestWorkspace.menu:IsShown())
end)
drain()
assert(renders==before+1 and E.selected==second and #E.job.rows==214 and not next(E.job.pending))
local menu=ns.QuestWorkspace.menu
assert(menu:IsShown() and rowOffset(M.visiblePanes.gearCandidates,anchor)==top,"Replaced the menu owner")
menu:Hide();settle()
assert(edit:GetText()=="draft during 180 cold replies")
local list,details=M.visiblePanes.gearCandidates,M.visiblePanes.gearDetails
assert(rowOffset(list,anchor)>top and list.scroll:GetVerticalScroll()==rowOffset(list,anchor)+7)
assert(details.scroll:GetVerticalScroll()==math.min(detailsEnd,details.scroll.pages.range))
print("Equipment keeps pooled controls through cold loads, duplicate events and queued navigation")
