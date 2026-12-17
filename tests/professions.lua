-- Lua 5.1. Feed the real Forever plans into the profession page and arrow.
local function noop() end
local callbacks,events={},{}
local M,U={},{}
local ns={Data={},State={faction="Alliance",level=33,raceToken="Human"},char={step=12},
    db={characters={},settings={textScale=1,guide=true,guideArrow=true,modules={journey=true}}},
    Main=M,UI=U,World={RefreshPins=noop},WalkingNavigation={},Travel={AlgazRoute=noop},
    Journal={Get=noop},Connected={},Guide={IsShown=function() return true end}}
local function module(name)
    assert(loadfile("ToonKit/"..name..".lua"))("ToonKit",ns)
end
function GetBuildInfo() return "1.60.1","71427",nil,16001 end
function GetTime() return 10 end
function ns.Safe(v,fallback) if v==nil then return fallback end;return v end
function ns.Copy(t) local o={};for k,v in pairs(t) do o[k]=v end;return o end
function ns.On(name,fn) events[name]=fn end
ns.Listen,ns.Message=noop,noop
function ns.After(name,fn) callbacks[name]=fn end
local map,at,taxi=1434
local responses={
    GetBestMapForUnit=function() return map end,
    GetSkillLineInfoByID=function() return {rank=184,maxRank=300} end,
}
ns.API={Client=function() return {supported=true,build="71427"} end,
    Call=function(_,method,arg) if responses[method] then return responses[method](arg) end end,
    Position=function() return map end}
module("Systems/World")
module("UI/DiscoveryPins")
module("Systems/Market")
function ns.World.MapForZone(name) return name=="Stranglethorn Vale" and 1434 or 1 end
function UnitOnTaxi() return taxi==true end
local walking=ns.WalkingNavigation
function walking.Position() return at end
function walking.Scale() return 6000,4000 end
function walking.Next(p) return p end
function walking.GatherLine() return true end
walking.BeginSample=noop
for _,file in ipairs({"Editorial","Distribution","TrainerRanks","ProfessionTraining","ProfessionGathering"}) do
    module("Data/"..file)
end
module("Core/Forever")
module("Systems/GearRequirements")
module("Systems/Gathering")
module("Systems/Navigation")
module("UI/Workspaces")
module("UI/GearRequirements")
local R,G,N=ns.GearRequirements,ns.Gathering,ns.Navigation
N.Display=noop
-- Minimal frame model tracks marker locations, labels, controls and route segments.
local Frame={}
Frame.__index=Frame
local function frame() return setmetatable({w=80,h=24},Frame) end
local spots,buttons,lines,labels,arrows,terrain,craftRows,materialRows
for name in ("SetAllPoints SetColorTexture SetPoint SetTexture SetTexCoord SetVertexColor SetGradient SetRotation "..
    "SetFrameLevel SetHighlightTexture SetTextColor ClearAllPoints SetJustifyH LockHighlight SetEnabled "..
    "SetStartPoint SetEndPoint Hide Show SetTexelSnappingBias SetSnapToPixelGrid"):gmatch("%S+") do Frame[name]=noop end
function Frame:SetText(value) self.text=value end
function Frame:SetTexture(value) self.texture=value end
function Frame:SetPoint(anchor,parent,relative,x,y) self.x,self.y=x,y end
function Frame:GetWidth() return self.w end
function Frame:GetHeight() return self.h end
function Frame:GetFrameLevel() return 1 end
function Frame:SetWidth(w) self.w=w end
function Frame:SetHeight(h) self.h=h end
function Frame:SetSize(w,h) self.w,self.h=w,h end
function Frame:SetScript(key,fn) self[key]=fn end
function Frame:GetStringHeight() return 15 end
function Frame:SetThickness(value) if value==3 then lines=lines+1 end end
Frame.CreateTexture,Frame.CreateLine,Frame.CreateFontString=frame,frame,frame
Frame.SetShadowOffset=noop
CreateColor=noop
function U.New(kind,_,_,key)
    local f=frame()
    if key=="professionTableRow" and kind=="Button" then craftRows[#craftRows+1]=f end
    if key=="materialPrice" then materialRows[#materialRows+1]=f end
    if key=="gatheringSpot" then spots[#spots+1]=f end
    if key=="professionDirection" then arrows=arrows+1 end
    return f
end
function U.Label(_,s) labels[s]=true;return frame() end
function U.Button(_,name,_,onClick) buttons[name]=onClick;return frame() end
function U.Panel(_,w,h,_,_,role)
    local f=frame();f:SetSize(w,h)
    if role=="nativeLocationMap" then terrain=f;assert(w>0 and h>0) end
    return f
end
function U.Cycle(_,options,value) labels[options[value].label]=true;return frame() end
U.Options,U.Edit,U.Tooltip=frame,frame,noop
ns.Connected.Pane=U.Panel
function ns.Connected.Read(_,render) render() end
function M.Line(text) return U.Label(nil,text) end
function M.Choose() return 1 end
M.Heading,M.Render=M.Line,noop
M.body,M.scroll=frame(),frame()
local function render(id,screenW,screenH)
    M.professionSelection=id
    M.width=math.max(1040,math.min(1240,(screenW or 1024)-24))-36
    M.scroll.h=math.max(610,math.min(800,(screenH or 600)-24))-111
    M.y=-8
    spots,buttons,lines,labels,arrows,terrain={},{},0,{},0,nil
    craftRows,materialRows={},{}
    M.Professions()
    assert(-M.y<=M.scroll.h,"profession page extends beyond its viewport")
end
for _,screen in ipairs({{1920,1080},{1280,720},{1024,600}}) do
    render(393,unpack(screen))
    assert(labels["Skill 184 / 300"] and labels["Skin beasts of level 18-35 until 200"])
    assert(labels["Local beasts - level 29-32"] and labels["Near Nesingwary's Expedition - Stranglethorn Vale"])
    assert(#spots==10 and lines==9 and arrows>=3 and buttons["Training and setup"])
    for i,p in ipairs(spots) do
        assert(tonumber(p.ordinal.text)==i and p.icon.texture:find("PinRim"))
        assert(p.x>=12 and p.x<=terrain.w-12 and -p.y>=12 and -p.y<=terrain.h-12,"pin clipped")
        for j=1,i-1 do
            local q=spots[j]
            assert(math.abs(p.x-q.x)>=24 or math.abs(p.y-q.y)>=24,"stacked waypoint numbers")
        end
    end
end
walking.GatherLine=function() return false end
render(393)
assert(lines==0 and arrows==0 and #spots==10,"preview drew a walk through blocked terrain")
walking.GatherLine=function() return nil end
render(393)
assert(lines==0 and arrows==0 and #spots==10,"missing terrain must retain points without inventing walks")
walking.GatherLine=function() return true end
buttons["Training and setup"]();render(393)
assert(labels["Skinning training and setup"] and buttons["Show route"])
buttons["Show route"]();render(393)
assert(G.Diagnostic():find("preview 1/10"))
buttons.Start()
assert(G.Diagnostic():find("active 1/10"))
local points,index=G.Points()
assert(index==1 and #points==10)
local function near(v,n) return math.abs(v-n)<.00001 end
assert(near(points[1].x,.369) and near(points[1].y,.189))
assert(near(points[10].x,.278) and near(points[10].y,.169))
local journey={map=1434,x=.12,y=.56}
N.point=journey
N.Pulse(true)
assert(N.mapStop==points[1])
render(393)
assert(labels["Skinning 1/10"] and buttons.Stop and buttons.Next)
buttons.Pause();N.Pulse(true)
assert(not G.Target() and N.mapStop==journey and ns.char.step==12)
render(393);buttons.Resume();assert(G.Target())
at=points[1]
taxi=true;N.Pulse(true);assert(G.Target()==points[1]);taxi=false
G.Advance(1,walking);assert(G.Target()==points[1])
N.Pulse(true);assert(G.Target()==points[2] and N.mapStop==points[2])
assert(G.Focus(5));at=points[5];N.Pulse(true);N.Pulse(true)
assert(G.Target()==points[6],"one arrival must not consume the next bend")
assert(G.Focus(10));at=points[10];N.Pulse(true);N.Pulse(true)
assert(G.current==nil and N.mapStop==journey and ns.char.step==12)
spots[3]:OnClick();assert(G.Target()==points[3] or G.Target().gatherIndex==3)
responses.GetUserWaypoint=function() return {uiMapID=1} end
events.USER_WAYPOINT_UPDATED()
assert(G.current.paused and not G.Resume())
responses.GetUserWaypoint=nil
ns.char.customWaypoint=journey
assert(not G.Resume() and ns.char.customWaypoint==journey)
ns.char.customWaypoint=nil
assert(G.Resume());buttons.Stop();assert(not G.current)
for _,id in ipairs({182,186,356}) do
    render(id)
    assert(#spots>0 and lines==(id==356 and 0 or #spots-1))
    spots[#spots]:OnClick();assert(G.Target().gatherIndex==#spots)
    if id==356 then
        spots[1]:OnClick();at=G.Target()
        G.Advance(at.map,walking);assert(not G.current)
    end
    G.Stop()
end
assert(not G.Allowed({only={"Orc","Horde"}}))
ns.State.faction,ns.State.raceToken="Horde","Scourge"
assert(G.Allowed({only={"Undead","Horde"}}) and not G.Allowed({only={"Human","Alliance"}}))
ns.State.faction,ns.State.raceToken="Alliance","Human"

-- The Polestar route differs from the editorial alternative at 75,
-- 80 and 100. Only a matching live schematic can enter shopping.
local function atRank(rank)
    for _,step in ipairs(ns.Data.publishedProfessionPlans[164]) do
        if step.first<=rank and rank<step.last then return step end
    end
    error("Missing Blacksmithing step at "..rank)
end
local function craft(rank,live,cap)
    return R.CraftStep(atRank(rank),"Blacksmithing",rank,live,cap or 150)
end
local function known(spell)
    return {recipeID=spell,learned=true,canSkillUp=true,numSkillUps=1,maxTrivialLevel=0}
end
local function schematic(spell,materials)
    local slots={}
    for item,quantity in pairs(materials) do
        slots[#slots+1]={quantityRequired=quantity,required=true,reagents={{itemID=item}}}
    end
    return {recipeID=spell,outputItemID=1,quantityMin=1,quantityMax=1,reagentSlotSchematics=slots}
end
assert(ns.Data.distributionProfile and ns.Data.reagentRecipeIndex.native)
local spell=atRank(75).spell
assert(spell==3326 and atRank(80)==atRank(75) and atRank(100).spell==3337)
assert(atRank(75).last==84 and atRank(75).materials[2836]==120 and atRank(100).materials[2838]==90)
responses.GetRecipeInfo=known
local rows={}
for _,rank in ipairs({75,80,100}) do
    local step=atRank(rank)
    local item=rank==100 and 2838 or 2836
    local amount=rank==100 and 3 or 2
    responses.GetRecipeSchematic=nil
    assert(not craft(rank,rank).eligible and not next(R.Shopping({craft(rank,rank)})))
    responses.GetRecipeSchematic=function(id) return schematic(id,{[item]=amount}) end
    local row=craft(rank,rank)
    assert(row.eligible and row.crafts==1 and row.materials[item]==amount,row.why or row.basis)
    rows[#rows+1]=row
    assert(not craft(rank,nil).eligible)
    assert(not craft(rank,rank,rank).eligible)
    assert(not craft(rank,rank+1).eligible)
    -- A synthetic upper bound permits only the useful remainder.
    responses.GetRecipeInfo=function(id)
        local info=known(id)
        info.maxTrivialLevel=step.last
        return info
    end
    local projected=craft(rank,rank)
    local expected=math.ceil(step.crafts*(step.last-rank)/(step.last-step.first))
    assert(projected.eligible and projected.crafts==expected and projected.materials[item]==expected*amount)
    local capped=craft(rank,rank,rank+1)
    assert(capped.eligible and capped.last==rank+1 and capped.crafts<projected.crafts)
    responses.GetRecipeInfo=known
end
local totals=R.Shopping(rows)
assert(totals[2836]==4 and totals[2838]==3 and not totals[2842] and not totals[3470])
responses.GetRecipeSchematic=function(id) return schematic(id,{[2841]=6}) end
local part=craft(85,85)
assert(part.eligible and part.crafts==1 and part.materials[2841]==6)
assert(not craft(85,80).eligible)
responses.GetRecipeInfo=function(id) return {recipeID=id,learned=false} end
assert(not craft(75,75).eligible and not craft(100,75).eligible)
ns.char.observedRecipeTraining={[spell]={id=100000,name="Trainer",profession="Blacksmithing",rank=75,build="71427"}}
assert(craft(75,75).why=="Learn at skill 75")
ns.char.observedRecipeTraining[spell].build="1"
assert(craft(75,75).why~="Learn at skill 75")
ns.char.observedRecipeTraining[spell].rank=80
ns.char.observedRecipeTraining[spell].build="71427"
responses.GetRecipeInfo=known
assert(not craft(75,75).eligible)
ns.char.observedRecipeTraining=nil
responses.GetRecipeInfo=function(id) local info=known(id);info.canSkillUp=false;info.numSkillUps=0;return info end
assert(not craft(75,75).eligible)
responses.GetRecipeInfo=function() return {learned=true,recipeID=spell} end
assert(not craft(75,75).eligible)
responses.GetRecipeInfo=function() return known(1) end
assert(not craft(75,75).eligible)
responses.GetRecipeInfo=known
local schema=schematic(spell,{[2842]=3})
local slot=schema.reagentSlotSchematics[1]
responses.GetRecipeSchematic=function() return schema end
local native=craft(75,75)
assert(native.eligible and native.crafts==1 and native.materials[2842]==3 and not native.materials[2836])
slot.required=nil
assert(not craft(75,75).eligible)
slot.required=true
slot.reagents[2]={itemID=3470}
assert(not craft(75,75).eligible)
slot.reagents[2]=nil
slot.quantityRequired=-1
assert(not craft(75,75).eligible)
slot.quantityRequired=1
schema.recipeID=1
assert(not next(R.Shopping({craft(75,75)})))
assert(R.ReagentDetails(spell,2842).outputUnverified)
schema.recipeID=spell
schema.reagentSlotSchematics={}
assert(not craft(75,75).eligible,"an empty native recipe cannot establish material quantities")
responses.GetRecipeSchematic=nil

-- All 1,597 source areas, including the Hillsbrad herb starts off the map.
local count,partial,seen,validPoints=0,0,{},0
for id,bands in pairs(ns.Data.professionGathering) do
    for _,band in ipairs(bands) do for _,step in ipairs(band.steps) do
        for _,profile in ipairs({{"Alliance","Human"},{"Alliance","Dwarf"},{"Alliance","NightElf"},
            {"Alliance","Gnome"},{"Horde","Scourge"},{"Horde","Orc"},{"Horde","Tauren"},
            {"Horde","Troll"},{"Alliance","Skyborne"},{"Horde","Skyborne"}}) do
            ns.State.faction,ns.State.raceToken=unpack(profile)
            for _,zone in ipairs(G.Areas(step,id)) do for _,row in ipairs(zone.areas) do
                if not seen[row.data] then
                    seen[row.data]=true
                    count=count+1
                    local r=assert(G.Route({id=id,name="Profession"},row.data))
                    assert(#r.points>0)
                    validPoints=validPoints+#r.points
                    for i,p in ipairs(r.points) do
                        assert(ns.Forever.Point(p.map,p.x,p.y) and i==p.gatherIndex and #r.points==p.gatherTotal)
                    end
                    if r.partial then
                        assert(id==182 and zone.name=="Hillsbrad Foothills")
                        partial=partial+1
                    end
                end
            end end
        end
    end end
end
assert(count==1597 and partial==7 and validPoints==11800,count.." areas, "..partial.." partial")
assert(not G.Route({id=182,name="Herbalism"},{zone="Example",name="Invalid",points="20,40 35,102 40,70"}))
ns.State.faction,ns.State.raceToken="Alliance","Human"
-- Every default route must reach 300 without a hole. Preparatory
-- sub-crafts never buy a second batch or advance the skill window.
local guides,matched,prepared=0,0,0
for id,steps in pairs(ns.Data.publishedProfessionPlans) do
    local profession=ns.Data.reagentRecipeIndex.skills[id].profession
    local cursor=1
    for _,step in ipairs(steps) do
        assert(step.first==cursor and step.crafts>0 and step.spell)
        if step.task=="prepare" then
            assert(step.last==cursor and not R.CraftStep(step,profession,cursor,cursor,300).eligible)
            prepared=prepared+1
        else
            assert(step.polestar and step.last>cursor and next(step.materials))
            assert(not ns.Forever.Batch(step.spell,profession))
            responses.GetRecipeSchematic=nil
            local estimate=R.CraftStep(step,profession,cursor,cursor,300)
            assert(not estimate.eligible and not next(R.Shopping({estimate})))
            local amounts={}
            for item,n in pairs(step.materials) do
                assert(n>0 and ns.Data.reagentRecipeIndex.references[item][profession][step.spell])
                amounts[item]=2 -- A simulated live quantity, independent of route totals.
            end
            responses.GetRecipeSchematic=function(recipe) return schematic(recipe,amounts) end
            local row=R.CraftStep(step,profession,cursor,cursor,300)
            assert(row.eligible and row.crafts==1,profession.." "..step.spell.." "..tostring(row.why))
            for item,n in pairs(amounts) do assert(row.materials[item]==n) end
            assert(not R.CraftStep(step,profession,cursor,nil,300).eligible)
            local previous=cursor-1
            assert(not R.CraftStep(step,profession,cursor,previous,300).eligible)
            responses.GetRecipeInfo=function(recipe)
                local info=known(recipe)
                info.maxTrivialLevel=step.last
                return info
            end
            local batch=R.CraftStep(step,profession,cursor,cursor,300)
            assert(batch.eligible and batch.crafts==step.crafts and batch.last==step.last)
            for item,n in pairs(amounts) do assert(batch.materials[item]==n*batch.crafts) end
            responses.GetRecipeInfo=known
            cursor=step.last
            matched=matched+1
        end
    end
    assert(cursor==300,profession.." ended at "..cursor)
    guides=guides+1
end
assert(guides==8 and matched==135 and prepared==10)
print("Polestar routes",guides,"craft steps",matched,"preparations",prepared,"gathering areas",count)
-- This mock recipe deliberately differs from Polestar. Its two slot
-- counts and the AH prices below are fixtures, not suggested materials.
local fixture={[2842]=5,[3470]=5}
responses.GetRecipeSchematic=function(id) if id==spell then return schematic(id,fixture) end end
-- Complete comparable searches alone can price a batch or a shortage.
local now=100000
function GetRealmName() return "Test" end
function GetServerTime() return now end
local market=ns.Market
local function quote(id,price,complete,variant)
    market.Record({itemID=id,itemSuffix=variant},price and {{unitPrice=price}} or {},complete,true)
end
local batch=R.Shopping({craft(75,75)})
assert(batch[2842]==5 and batch[3470]==5)
quote(2842,20,true)
local cost,missing=market.MaterialCost(batch)
assert(not cost and missing==1)
quote(3470,7,true)
assert(market.MaterialCost(batch)==135)
now=now+10
quote(2842,1,false)
quote(3470,2,true,3)
assert(market.MaterialCost(batch)==135)
assert(select(4,market.Quote({itemID=2842}))==100000)
now=now+3600
assert(not market.MaterialCost(batch))
quote(2842,12,true)
quote(3470,9,true)
assert(market.MaterialCost(batch)==105)
quote(3470,nil,true)
assert(not market.MaterialCost(batch))
-- Price and save the actual shortfall, omitting an unknown bag count.
local saved={}
ns.State.bags={{id=2842,countKnown=true,count=2},{id=3470,countKnown=false}}
ns.API.Item=function(id) return {name="Item "..id} end
responses.GetSkillLineInfoByID=function() return {rank=75,maxRank=150} end
responses.GetRecipeInfo=function(id) local info=known(id);info.learned=id==spell;return info end
ns.Gold={Format=tostring}
ns.Auction={Save=function(row,_,n) saved[row.itemID]=n end}
function M.Action(label,fn) buttons[label]=fn;return frame() end
function M.OpenPage(_,open) open() end
render(164)
assert(#materialRows==2 and labels["?"] and labels["Known shortages at recent full-search lows - about 36"])
buttons["Save missing mats to AH list"]()
assert(saved[2842]==3 and saved[3470]==nil and not saved[2841])
craftRows[1]:OnClick()
render(164)
assert(labels["Materials for this step"] and labels["Craft once, then check skill"])
assert(not labels["Yellow at 75, trivial at 95"])
assert(G.Diagnostic():find("recipe "..spell))
materialRows[1]:OnClick()
assert(M.professionPage=="reagents" and M.reagentRecord.query=="2842")
M.professionPage="leveling"
M.professionPlan.selectedStep=nil
-- Render the first and last skill windows on every default route. An
-- unopened profession must have an empty confirmed shopping pane.
responses.GetRecipeInfo=known
for id,steps in pairs(ns.Data.publishedProfessionPlans) do
    for _,rank in ipairs({1,299}) do
        local active=rank==1 and steps[1] or steps[#steps]
        local label="Skill "..rank.." / 300"
        responses.GetSkillLineInfoByID=function() return {rank=rank,maxRank=300} end
        responses.GetRecipeSchematic=nil
        render(id,1280,720)
        assert(labels[label] and #craftRows>0 and #materialRows==0)
        responses.GetRecipeSchematic=function(recipe)
            if recipe==active.spell then return schematic(recipe,fixture) end
        end
        render(id,1280,720)
        assert(labels[label] and #materialRows==2,id.." / "..rank)
    end
end
responses.GetRecipeSchematic=nil
responses.GetSkillLineInfoByID=function() return {rank=184,maxRank=300} end

-- Exercise actual map pin creation, stacking, active order and click actions.
local settings=ns.db.settings
settings.mapPins=true
settings.mapPassagePins,settings.mapAccessPins,settings.mapWalkExits=false,false,false
settings.mapBoatPins,settings.mapTransportPins=false,false
settings.worldPinSize,settings.miniPinSize=22,18
ns.Data.doorFrames,ns.Data.interiorFrames={},{}
ns.Travel.ClearFlightPins,ns.Travel.ContactHint=noop,noop
ns.Invoke=function(_,fn,...) return fn(...) end
ns.API.Position=function() return map,at.x,at.y end
responses.GetMapInfo=function() return {mapType=3} end
responses.GetViewRadius=function() return 150 end
responses.GetMapWorldSize=walking.Scale
Frame.RegisterForClicks,Frame.HookScript,Frame.EnableMouse=noop,noop,noop
function Frame:GetParent() return self.parent end
function Frame:SetParent(parent) self.parent=parent end
function Frame:IsShown() return not self.hidden end
function Frame:Show() self.hidden=false end
function Frame:Hide() self.hidden=true end
function Frame:GetEffectiveScale() return 1 end
function Frame:GetCanvas() return self end
function Frame:GetMapID() return map end
C_Timer={}
CreateFrame,UIParent,WorldMapFrame,Minimap=frame,frame(),frame(),frame()
WorldMapFrame:SetSize(800,530)
Minimap:SetSize(150,150)
at={x=.369,y=.189}
local measured={}
function walking.GatherCosts(_,targets,callback)
    measured[#measured+1]={targets=targets,callback=callback}
    return noop
end
render(393)
assert(buttons.Nearest and buttons["Show me"] and buttons["Repeat off"])
buttons["Show me"]()
render(393)
assert(buttons["Fit route"])
buttons["Fit route"]()
buttons["Repeat off"]()
render(393)
assert(buttons["Repeat on"])
buttons.Nearest()
render(393)
assert(buttons.Cancel)
local request=measured[#measured]
local results={}
for i=1,#request.targets do results[i]=i==3 and 40 or false end
request.callback(results)
assert(G.current.loop and G.Target().gatherIndex==3)
render(393)
buttons["Repeat on"]()
assert(not G.current.loop)
buttons.Stop()
walking.GatherCosts=nil
render(393)
buttons.Start()
at={x=.40,y=.19}
callbacks.gatherRoute();assert(N.mapStop==G.Target())
assert(G.Focus(5))
at={x=points[5].x+.003,y=points[5].y+.004}
N.Pulse(true)
local world,mini=ns.World,ns.DiscoveryPins
world.DrawPins()
assert(world.pinSummary.pins>0 and world.pinSummary.pins<10)
local all={}
for _,pin in ipairs(world.pins) do
    assert(pin.icon.texture:find("PinRim") and pin:GetWidth()==22)
    for _,entry in ipairs(pin.entries) do
        assert(not all[entry.icon])
        all[entry.icon]=entry
    end
end
for i=1,10 do assert(all[i],"lost stacked marker "..i) end
assert(all[5].style=="gatherNext")
mini.Rebuild()
assert(#mini.points==10 and mini.buttons[1]:GetWidth()==18)
assert(mini.buttons[1].ordinal.text=="5" and mini.buttons[1]:IsShown())
all[6].action()
assert(G.Target().gatherIndex==6)
N.Pulse(true);mini.Rebuild()
assert(mini.buttons[1].ordinal.text=="6")
mini.buttons[2]:OnClick("LeftButton")
assert(G.Target().gatherIndex==mini.buttons[2].entry.gather)
G.Stop()
N.mapStop=nil
world.DrawPins();mini.Rebuild()
assert(world.pinSummary.pins==0)
for _,button in ipairs(mini.buttons) do assert(not button:IsShown()) end
