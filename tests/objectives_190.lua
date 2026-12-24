-- Exercise the real tracker, callbacks and pools with a small viewport.
local ns=dofile("tests/load.lua")
local methods=dofile("tests/fixtures/ui.lua")
function methods:GetScale() return self.scale or 1 end
function methods:IsVisible() return self:IsShown() and (not self.parent or self.parent:IsVisible()) end
function methods:EnableMouseWheel(on) self.wheel=on end
function methods:GetNormalTexture() return self:CreateTexture() end
function methods:SetScrollChild(body) self.child=body end
function methods:GetVerticalScrollRange() return math.max(0,self.child:GetHeight()-self:GetHeight()) end
function methods:GetLeft() return 53 end
function methods:GetTop() return 621 end
local V,T,S=ns.QuestWorkspace,ns.RecipeTracking,ns.State
local settings=ns.db.settings
settings.questTrackerEnabled=true
settings.questTrackerCollapsed=false
settings.questTrackerZone=false
settings.questTrackerScroll=true
settings.questTrackerWidth,settings.questTrackerHeight=240,280
settings.textScale=1.3
local have,shift,opened=1,false
function IsShiftKeyDown() return shift end
C_Item={GetItemCount=function() return have end}
C_TradeSkillUI={
    GetRecipeInfo=function(id) return {recipeID=id,name="Material tracking sample "..id} end,
    GetRecipeSchematic=function(id)
        return {recipeID=id,reagentSlotSchematics={{required=true,quantityRequired=2,reagents={{itemID=2589}}}}}
    end
}
local after=ns.After
ns.After=function(key,fn)
    if key=="recipeTrackerRefresh" or key=="questTrackerRefresh" then fn() end
end
S.quests={}
C_QuestLog={GetNumQuestWatches=function() return #S.quests end,GetQuestIDForQuestWatchIndex=function(index) return index end}
ns.Journey.ReadyToTurnIn=function() return false end
ns.Main.OpenTrackedRecipes=function() opened="all" end
ns.Main.OpenTrackedRecipe=function(id) opened=id end
ns.char.professionsCollapsed=true
V.UpdateTracker()
local f=V.tracker
local p=f.professions
local view=f.viewport
assert(not f.notice and not f.prev and not f.next and not f.page)
assert(not view.journalBar or not view.journalBar:IsVisible())
local function noRecipes()
    assert(not view.pages and not p.scroll.pages)
    assert(p.count==0 and not p:IsShown() and not p.list:IsShown())
    assert(not p.header:IsVisible() and not p.add:IsVisible())
    assert(not f.notice and not f.prev and not f.next and not f.page)
end
assert(not f.sleep:IsShown())
noRecipes()
assert(T.Toggle(2963) and p.count==1 and p.list:IsVisible())
assert(p.header:IsVisible() and p.add:IsVisible())
p.add:Fire("OnClick","LeftButton");assert(opened=="all")
local row=p.body._frames["Button::trackedRecipe"][1]
local material=row._frames["Button::trackedMaterial"][1]
local counter=material._fonts.GameFontHighlightSmall[1]
assert(counter:GetText()=="1 / 2")
row:Fire("OnClick","LeftButton");assert(opened==2963)
have=3;ns.Emit("STATE_CHANGED","inventory")
assert(counter:GetText()=="3 / 2" and row:IsShown())
local function positioned()
    local bottom=-f.viewport.points.TOPLEFT[5]+f.viewport:GetHeight()
    local top=-p.points.TOPLEFT[5]
    assert(top>=bottom and top-bottom<=4 and top+p:GetHeight()<=f:GetHeight())
end
positioned()
for i=1,20 do
    S.quests[i]={id=i,title="Long watched quest "..i,header=i<=15 and "Tanaris" or "Zul'Farrak",level=24,objectives={{text="A long watched objective"}}}
    if i<=12 then assert(T.Toggle(900000+i)) end
end
V.UpdateTracker();positioned()
local sharedHeight=view:GetHeight()
assert(not view.journalBar and not p.scroll.journalBar and view.limit>52 and p.scroll.limit>52)
assert(not view.pages and not p.scroll.pages)
assert(f.body:GetWidth()==view:GetWidth() and p.body:GetWidth()==p.scroll:GetWidth())
assert(not f.notice and not f.prev and not f.next and not f.page)
local quest=f.body._frames["Button::quest"][1]
local targets={view,f.body._frames["Button::zone"][1],quest,
    quest._frames["Button::collapse"][1],quest._frames["Button::focusQuest"][1]}
for _,target in ipairs(targets) do
    assert(target.wheel)
    target:Fire("OnMouseWheel",-1);assert(view:GetVerticalScroll()==52)
    target:Fire("OnMouseWheel",1);assert(view:GetVerticalScroll()==0)
end
view:Fire("OnMouseWheel",-100)
assert(view:GetVerticalScroll()==view.limit and p.scroll:GetVerticalScroll()==0)
settings.questTrackerScroll=false;V.UpdateTracker()
for _,target in ipairs(targets) do assert(not target.wheel) end
local cursor=200
function GetCursorPosition() return 0,cursor end
view:SetVerticalScroll(0)
view:SetScale(1.25)
quest:Fire("OnDragStart")
cursor=cursor+37*1.25
quest:Fire("OnUpdate")
quest:Fire("OnDragStop")
assert(not quest:GetScript("OnUpdate") and view:GetVerticalScroll()==37)
material:Fire("OnDragStart")
cursor=10000;material:Fire("OnUpdate")
assert(p.scroll:GetVerticalScroll()==p.scroll.limit and view:GetVerticalScroll()==37)
cursor=0;material:Fire("OnUpdate");material:Fire("OnDragStop")
assert(p.scroll:GetVerticalScroll()==0 and not material:GetScript("OnUpdate"))
settings.questTrackerScroll=true;V.UpdateTracker()
assert(view.wheel and quest.wheel and view:GetVerticalScroll()==37)
material:Fire("OnMouseWheel",-1)
assert(p.scroll:GetVerticalScroll()==52 and view:GetVerticalScroll()==37)
row:Fire("OnMouseWheel",1);assert(p.scroll:GetVerticalScroll()==0)
row:Fire("OnMouseWheel",-1)
have=0;ns.Emit("STATE_CHANGED",{inventory=true})
assert(counter:GetText()=="0 / 2" and p.scroll:GetVerticalScroll()==52 and view:GetVerticalScroll()==37)
local now,aura=100,nil
function GetTime() return now end
C_UnitAuras={GetPlayerAuraBySpellID=function(id) if id==1331671 then return aura end end}
local function update()
    for _,fn in ipairs(ns.events.UNIT_AURA) do fn("player") end
end
aura={spellId=1331671,auraInstanceID=17}
update();positioned()
assert(f.sleep:IsShown() and f.sleep.time:GetText()=="1:00" and -f.header.points.TOPLEFT[5]>=f.sleep:GetHeight())
now=151;V.UpdateTracker()
assert(f.sleep.time:GetText()=="0:09" and view:GetVerticalScroll()==37)
p.header:Fire("OnClick")
assert(f.viewport:IsShown() and not p.list:IsShown() and f.sleep:IsShown())
p.header:Fire("OnClick")
f.header:Fire("OnClick","LeftButton")
assert(not f.viewport:IsShown() and p.list:IsShown() and not view.journalBar and f.sleep:IsShown())
aura=nil;update()
assert(not f.sleep:IsShown() and f.header.points.TOPLEFT[5]==0 and p.list:IsShown())
f.header:Fire("OnClick","LeftButton")
positioned()
shift=true;row:Fire("OnClick","LeftButton")
assert(not T.IsTracked(2963) and p.count==12)
p.header:Fire("OnClick")
assert(p.header:IsVisible() and not p.list:IsVisible())
for i=1,12 do assert(T.Untrack(900000+i)) end
noRecipes()
assert(not row:IsShown() and f.viewport:IsShown() and not view.journalBar and view.limit>52)
assert(view:GetHeight()>sharedHeight)
local gap=f:GetHeight()+view.points.TOPLEFT[5]-view:GetHeight()
assert(gap>=20 and gap<=22,"only the resize handle needs space below long quests")
view:Fire("OnMouseWheel",-100)
assert(view:GetVerticalScroll()+view:GetHeight()==f.body:GetHeight())
f.header:Fire("OnClick","LeftButton");noRecipes()
assert(f:GetHeight()<=f.header:GetHeight()+4 and not view.journalBar)
assert(f.header.points.TOPRIGHT[4]<=-20)
assert(T.Toggle(2963) and p.list:IsVisible() and not view:IsShown())
row:Fire("OnClick","LeftButton");noRecipes()
assert(f:GetHeight()<=f.header:GetHeight()+4)
f.header:Fire("OnClick","LeftButton")
S.quests={};V.UpdateTracker();noRecipes()
assert(not view.journalBar and view:GetVerticalScroll()==0 and not view.wheel)
-- A pooled tracker row opens the item-specific guide without replacing
-- either of the pre-existing native map and quest focus commands.
S.class,S.classID,S.race,S.raceID,S.faction,S.level="PALADIN",2,"Human",1,"Alliance",47
S.quests={{id=64,title="The Forgotten Heirloom",level=12}}
C_QuestLog.GetQuestIDForQuestWatchIndex=function() return 64 end
C_QuestLog.GetQuestObjectives=function()return {{text="Furlbrow's Pocket Watch: 0/1",finished=false}} end
V.UpdateTracker()
quest:Fire("OnClick","RightButton")
local menu=V.menu._frames["Button::questMenuEntry"]
local function label(i) return menu[i]._fonts.GameFontHighlightSmall[1]:GetText() end
assert(label(1)=="Show on map" and label(2)=="Focus quest destination")
assert(label(3):find("Furlbrow's Pocket Watch",1,true))
local set=ns.Navigation.SetCustomWaypoint
local waypoint
ns.Navigation.SetCustomWaypoint=function(point,open) assert(open);waypoint=point end
menu[3]:Fire("OnClick","LeftButton")
assert(waypoint.map==1436 and waypoint.x==.4935 and not V.menu:IsShown())
ns.Navigation.SetCustomWaypoint=set
ns.db.settings.modules.journey=false
quest:Fire("OnClick","RightButton")
assert(label(3)=="Untrack quest")
ns.db.settings.modules.journey=true
S.quests={}
settings.questTrackerEnabled=false;V.UpdateTracker()
assert(not f:IsShown())
for k,v in pairs(ns.errors) do error(k.." "..v) end
print("Timer, independent scrolling, 20 watched quests, recipe visibility, bag updates and pooled rows passed")

-- Exercise the real settings listener, timer coalescing and combat queue.
local effect="outlineModeShowLootEffectWhenDisabled"
local current,combat,reads,writes,messages="0",false,0,0,{}
local timers={}
C_Timer.After=function(_,fn) timers[#timers+1]=fn end
ns.After=function(key,fn,delay) if key=="questSparkles" then after(key,fn,delay) end end
ns.Message=function(message) messages[#messages+1]=message end
InCombatLockdown=function() return combat end
local function event(name,arg)
    for _,fn in ipairs(ns.events[name]) do
        local file=debug.getinfo(fn,"S").source
        if file:find("QuestWorkspace.lua",1,true) or file:find("Core/Runtime.lua",1,true) then fn(arg) end
    end
end
local function flush()
    assert(#timers==1)
    table.remove(timers,1)()
    assert(#timers==0)
end
local function toggle(on)
    ns.Preferences.Set("questSparkles",on)
end
C_CVar={
    GetCVar=function(name)
        assert(name==effect)
        reads=reads+1
        return current
    end,
    SetCVar=function(name,value)
        assert(name==effect and not combat)
        writes=writes+1
        current=value
        event("CVAR_UPDATE",name)
    end
}
assert(settings.questSparkles==false)
event("PLAYER_LOGIN")
event("CVAR_UPDATE","graphicsQuality")
assert(reads==0 and writes==0 and #timers==0 and not ns.db.questSparklesPrior)
toggle(true)
assert(current=="1" and writes==1 and #timers==0 and ns.db.questSparklesPrior=="0")
event("PLAYER_LOGIN")
event("CVAR_UPDATE","graphicsOutlineMode")
assert(writes==1 and #timers==0 and ns.db.questSparklesPrior=="0")
current="0"
event("CVAR_UPDATE",effect)
event("CVAR_UPDATE","graphicsQuality")
event("CVAR_UPDATE","RAID_GRAPHICS_QUALITY")
flush()
assert(writes==2 and current=="1" and ns.db.questSparklesPrior=="0")
combat=true
toggle(false)
assert(writes==2 and current=="1")
combat=false
event("PLAYER_REGEN_ENABLED")
assert(writes==3 and current=="0" and not ns.db.questSparklesPrior)
current="1"
toggle(true)
toggle(false)
assert(writes==3 and current=="1" and not ns.db.questSparklesPrior)
toggle(true)
current="0"
event("CVAR_UPDATE",effect)
flush()
assert(writes==3 and current=="0" and not settings.questSparkles and not ns.db.questSparklesPrior)
event("CVAR_UPDATE","raidGraphicsQuality")
assert(#timers==0)
combat=true
toggle(true)
toggle(false)
combat=false
event("PLAYER_REGEN_ENABLED")
assert(writes==3 and not ns.db.questSparklesPrior)
current=nil
toggle(true)
assert(writes==3 and not settings.questSparkles and messages[#messages]:find("unavailable",1,true))
current="0"
local build=GetBuildInfo
GetBuildInfo=function() return "unsupported","0","",1 end
toggle(true)
assert(writes==3 and not settings.questSparkles and not ns.db.questSparklesPrior)
GetBuildInfo=build
local setter=C_CVar.SetCVar
C_CVar.SetCVar=nil
toggle(true)
assert(not settings.questSparkles and not ns.db.questSparklesPrior)
C_CVar.SetCVar=setter
toggle(true)
assert(writes==4 and current=="1")
C_CVar.SetCVar=function() return false end
toggle(false)
assert(current=="1" and ns.db.questSparklesPrior=="0" and messages[#messages]:find("restore",1,true))
C_CVar.SetCVar=setter
event("PLAYER_LOGIN")
assert(writes==5 and current=="0" and not ns.db.questSparklesPrior)
for k,v in pairs(ns.errors) do error(k.." "..v) end
print("Opt-in quest sparkles, native overrides, graphics presets, combat and restoration passed")
