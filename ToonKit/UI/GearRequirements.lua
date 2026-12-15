local addonName, ns = ...
local M,R,U=ns.Main,ns.GearRequirements,ns.UI
function M.OpenReagentUses(query)
    return M.OpenPage("Professions",function()
        M.professionPage="reagents"
        M.reagentRecord={query=query or ""}
    end)
end

local professionGuides={
    {name="Alchemy",id=171},
    {name="Blacksmithing",id=164},
    {name="Cooking",id=185},
    {name="Enchanting",id=333},
    {name="Engineering",id=202},
    {name="First Aid",id=129},
    {name="Fishing",id=356},
    {name="Herbalism",id=182},
    {name="Leatherworking",id=165},
    {name="Mining",id=186},
    {name="Skinning",id=393},
    {name="Tailoring",id=197},
}
local professionArt={
    [171]={"Trade_Alchemy","scholomance",{.54,.91,.66}},
    [164]={"Trade_BlackSmithing","blackrock-depths",{1,.63,.36}},
    [185]={"INV_Misc_Food_15","the-deadmines",{1,.78,.47}},
    [333]={"Trade_Engraving","dalaran",{.80,.67,1}},
    [202]={"Trade_Engineering","gnomeregan",{.97,.80,.41}},
    [129]={"Spell_Holy_SealOfSacrifice","the-stockade",{1,.59,.53}},
    [356]={"Trade_Fishing","the-drowned-city",{.48,.85,1}},
    [182]={"Spell_Nature_NatureTouchGrow","wailing-caverns",{.68,.89,.44}},
    [165]={"Trade_LeatherWorking","zul-farrak",{.96,.72,.50}},
    [186]={"Trade_Mining","uldaman",{.68,.80,.96}},
    [393]={"INV_Misc_Pelt_Bear_03","razorfen-kraul",{.93,.72,.59}},
    [197]={"Trade_Tailoring","scarlet-monastery",{.93,.68,.88}},
}
local skillColor,sourceColor,haveColor,needColor={.57,.83,1},{.80,.72,1},{.55,.91,.69},{1,.68,.40}

local function professionBanner(frame,guide)
    local art=professionArt[guide.id]
    local accent=art[3]
    local dungeon=ns.Journal.Get(art[2])
    local crop=dungeon and dungeon.backgroundCoords
    frame.bannerBase=frame.bannerBase or frame:CreateTexture(nil,"BACKGROUND",nil,0)
    frame.bannerBase:SetAllPoints()
    frame.bannerBase:SetColorTexture(accent[1]*.13,accent[2]*.13,accent[3]*.13,1)
    frame.art=frame.art or frame:CreateTexture(nil,"BACKGROUND",nil,1)
    frame.art:SetPoint("TOPLEFT",frame,"TOPLEFT",math.floor(frame:GetWidth()-math.min(frame:GetWidth()*.63,420)),-2)
    frame.art:SetPoint("BOTTOMRIGHT",-2,2)
    frame.art:SetTexture(dungeon and dungeon.background or "Interface\\QuestFrame\\QuestBG")
    frame.art:SetTexCoord(crop and crop[1] or 0,crop and crop[2] or 1,crop and crop[3] or .15,crop and crop[4] or .85)
    frame.art:SetVertexColor(.88,.86,.82)
    frame.bannerShade=frame.bannerShade or frame:CreateTexture(nil,"BACKGROUND",nil,2)
    frame.bannerShade:SetAllPoints(frame.art)
    frame.bannerShade:SetColorTexture(1,1,1,1)
    frame.bannerShade:SetGradient("HORIZONTAL",CreateColor(accent[1]*.13,accent[2]*.13,accent[3]*.13,1),CreateColor(.03,.03,.04,.24))
    frame.bannerEdge=frame.bannerEdge or frame:CreateTexture(nil,"ARTWORK")
    frame.bannerEdge:SetPoint("TOPLEFT");frame.bannerEdge:SetPoint("BOTTOMLEFT");frame.bannerEdge:SetWidth(3)
    frame.bannerEdge:SetColorTexture(accent[1],accent[2],accent[3],1)
    frame.icon=frame.icon or frame:CreateTexture(nil,"ARTWORK")
    frame.icon:SetSize(38,38);frame.icon:SetPoint("LEFT",13,0)
    frame.icon:SetTexture("Interface\\Icons\\"..art[1])
    frame.icon:SetTexCoord(.06,.94,.06,.94)
    return accent
end

function M.OpenProfessionGuides()
    return M.OpenPage("Professions",function()
        M.professionPage="leveling"
        M.professionSelection=nil
    end)
end

local function gatheringAreaAllowed(area)
    if not area.only then return true end
    local faction=R.Faction()
    local race=ns.State.raceToken or ns.State.race
    if race=="Scourge" then race="Undead" end
    local hasFaction,hasRace,factionMatches,raceMatches
    for _,restriction in ipairs(area.only) do
        if restriction=="Alliance" or restriction=="Horde" then
            hasFaction=true
            factionMatches=factionMatches or restriction==faction
        else
            hasRace=true
            raceMatches=raceMatches or restriction==race
        end
    end
    return (not hasFaction or factionMatches) and (not hasRace or raceMatches)
end

local gatheringZones={
    [182]={{1,"Starter zones"},{70,"Darkshore, Loch Modan, Silverpine Forest"},
        {115,"Hillsbrad Foothills, Wetlands, Stonetalon Mountains"},{170,"Stranglethorn Vale, Arathi Highlands"},
        {205,"Alterac Mountains, Tanaris, Searing Gorge"}},
    [186]={{1,"Starter zones"},{65,"Ashenvale, Redridge Mountains, The Barrens, Thousand Needles"},
        {125,"Arathi Highlands, Desolace, Stranglethorn Vale, Thousand Needles"},{175,"Azshara, Tanaris, The Hinterlands"}},
    [393]={{1,"Starter zones"},{75,"The Barrens, Loch Modan, Darkshore"},{125,"Ashenvale, Duskwood, Hillsbrad Foothills, Wetlands"},
        {175,"Arathi Highlands, Stranglethorn Vale, Thousand Needles"}},
    [356]={{1,"Starter zones"},{75,"Darnassus, Ironforge, Stormwind City, Orgrimmar, Thunder Bluff, Undercity"},
        {150,"Dustwallow Marsh, Stranglethorn Vale"},{225,"Tanaris, Dustwallow Marsh"}},
}
local function gatheringMap(area,fishing,top,x,width,height)
    local map=ns.World.MapForZone(area.zone)
    local points={}
    local bounds={1,1,0,0}
    if map and area.points then
        for x,y in area.points:gmatch("(%d+%.?%d*)%s*,%s*(%d+%.?%d*)") do
            x,y=tonumber(x)/100,tonumber(y)/100
            if ns.Forever.Point(map,x,y) then
                points[#points+1]={map=map,x=x,y=y}
                bounds[1],bounds[2]=math.min(bounds[1],x),math.min(bounds[2],y)
                bounds[3],bounds[4]=math.max(bounds[3],x),math.max(bounds[4],y)
            end
        end
    end
    local frame=U.Panel(M.body,width,height,x,top,"professionRoute")
    local heading=U.Label(frame,area.name.." · "..area.zone,14,-12,width-28,"GameFontNormalLarge")
    local inset=math.max(42,heading:GetStringHeight()+22)
    if #points==0 then
        U.Label(frame,"No mapped route for this location.",14,-inset,width-28,"GameFontHighlight")
        return
    end
    local mapPanel=U.LocationMap(frame,map,width-20,height-inset-35,nil,bounds,true)
    mapPanel:ClearAllPoints();mapPanel:SetPoint("TOPLEFT",10,-inset)
    local caption=U.Label(frame,mapPanel.terrainAvailable and "Terrain preview · independent of exploration"
        or "Route sketch · terrain artwork unavailable",12,0,width-24,"GameFontHighlightSmall")
    caption:ClearAllPoints();caption:SetPoint("BOTTOMLEFT",12,8)
    local rect=mapPanel.mapArea
    if rect then
        local overlay=U.New("Frame",mapPanel,nil,"professionRouteOverlay")
        overlay:SetAllPoints()
        overlay:SetFrameLevel(mapPanel:GetFrameLevel()+3)
        local lines=overlay.lines or {};overlay.lines=lines
        local outlines=overlay.outlines or {};overlay.outlines=outlines
        for _,line in pairs(lines) do line:Hide() end
        for _,line in pairs(outlines) do line:Hide() end
        local previousX,previousY
        for index,point in ipairs(points) do
            local px,py=rect.x+rect.width*point.x,-rect.y-rect.height*point.y
            if previousX and not fishing then
                local outline=outlines[index] or overlay:CreateLine(nil,"BACKGROUND")
                outlines[index]=outline
                outline:SetStartPoint("TOPLEFT",overlay,previousX,previousY)
                outline:SetEndPoint("TOPLEFT",overlay,px,py)
                outline:SetThickness(7);outline:SetColorTexture(.08,.035,.012,1);outline:Show()
                local line=lines[index] or overlay:CreateLine(nil,"ARTWORK")
                lines[index]=line
                line:SetStartPoint("TOPLEFT",overlay,previousX,previousY)
                line:SetEndPoint("TOPLEFT",overlay,px,py)
                line:SetThickness(4);line:SetColorTexture(1,.82,.36,1);line:Show()
            end
            previousX,previousY=px,py
            if fishing or #points==1 then
                local spot=U.New("Frame",overlay,nil,"gatheringSpot")
                spot:SetSize(14,14);spot:SetPoint("CENTER",overlay,"TOPLEFT",px,py)
                if not spot.dot then
                    spot.dot=spot:CreateTexture(nil,"ARTWORK")
                    spot.dot:SetAllPoints()
                end
                spot.dot:SetTexture(fishing and "Interface\\Icons\\INV_Misc_Fish_02"
                    or "Interface\\Minimap\\Tracking\\Object")
            end
        end
    end
end

local function gatheringAreas(step,key,fishing,recommended)
    local zones,byZone={},{}
    for _,area in ipairs(step.areas) do
        if gatheringAreaAllowed(area) then
            local zone=byZone[area.zone]
            if not zone then
                zone={name=area.zone,areas={},seen={}}
                byZone[area.zone]=zone
                zones[#zones+1]=zone
            end
            if not zone.seen[area.name] then
                zone.seen[area.name]=#zone.areas+1
                zone.areas[#zone.areas+1]=area
            elseif area.level<zone.areas[zone.seen[area.name]].level then
                zone.areas[zone.seen[area.name]]=area
            end
        end
    end
    if #zones==0 then M.Line("This step has no mapped locations for your character.");return end
    local current=select(1,ns.API.Position())
    local order={}
    for name in (recommended or ""):gmatch("[^,]+") do order[name:match("^%s*(.-)%s*$")]=true end
    for _,zone in ipairs(zones) do
        local map=ns.World.MapForZone(zone.name)
        zone.priority=(order[zone.name] and 2 or 0)+(map and current==map and 1 or 0)
        table.sort(zone.areas,function(a,b)
            if a.level~=b.level then return a.level<b.level end
            return a.name<b.name
        end)
    end
    table.sort(zones,function(a,b)
        if a.priority~=b.priority then return a.priority>b.priority end
        return a.name<b.name
    end)
    local top,height=M.y,math.max(340,M.scroll:GetHeight()+M.y-26)
    local width=math.min(360,math.floor(M.width*.34))
    local left=ns.Connected.Pane(M.body,width,height,8,top,"professionLocations")
    local area
    ns.Connected.Read(left,function()
        M.Line(fishing and "Fishing waters" or "Gathering areas","GameFontNormalLarge"):SetTextColor(unpack(haveColor))
        local zone=zones[M.Choose(zones,key.."Zone","Zone",function(row) return row.name end,true)]
        area=zone.areas[M.Choose(zone.areas,key..zone.name,"Spot",function(row) return row.name end,true)]
        if recommended then M.Line("Wowhead suggests "..recommended..".","GameFontHighlightSmall") end
        M.Line(fishing and "Fishing locations from Polestar Forever." or "Mapped routes from Polestar Forever.","GameFontHighlightSmall")
        M.Line("Suggested character level "..area.level,"GameFontHighlightSmall")
        if area.beasts then
            local low,high=area.beasts:match("^(%d+)%-(%d+)$")
            M.Line("Skin beasts around level "..(low and low==high and low or area.beasts)..".")
        end
        if area.skill then M.Line("Suggested Fishing skill "..area.skill,"GameFontHighlightSmall") end
        if area.nodes then M.Line(area.nodes) end
        for _,note in ipairs(step.notes) do M.Line(note,"GameFontHighlightSmall") end
    end,key)
    gatheringMap(area,fishing,top,width+16,M.width-width-24,height)
    M.y=top-height-8
end

local function gatheringGuide(guide,bands,start,record)
    local key="gatheringBand"..guide.id
    record.gatheringStart=record.gatheringStart or {}
    local startChanged=record.gatheringStart[guide.id]~=start
    if startChanged then
        for index,band in ipairs(bands) do
            if start<band.last or index==#bands then M[key]=index;M[key.."Identity"]=nil;break end
        end
        record.gatheringStart[guide.id]=start
    end
    local band=bands[M.Choose(bands,key,"Skill range",function(row) return row.first.."-"..row.last end,true)]
    local recommended
    local skill=math.max(band.first,math.min(start,band.last-1))
    if guide.id==356 or skill<225 then
        for _,range in ipairs(gatheringZones[guide.id]) do
            if skill>=range[1] then recommended=range[2] end
        end
    end
    local activities={}
    for _,step in ipairs(band.steps) do
        if #step.areas>0 then activities[#activities+1]=step end
    end
    key=key..":"..band.first
    local stepKey=key.."Step"
    if startChanged then
        for index,step in ipairs(activities) do
            if not step.target or start<step.target or index==#activities then
                M[stepKey]=index;M[stepKey.."Identity"]=nil;break
            end
        end
    end
    if #activities>0 then
        local activity=activities[M.Choose(activities,stepKey,"Activity",function(row) return row.title end,true)]
        gatheringAreas(activity,key..":"..activity.title,guide.id==356,recommended)
    end
    M.Action(record.showGatheringSetup and "Hide training and setup" or "Show training and setup",function()
        record.showGatheringSetup=not record.showGatheringSetup;M.Render()
    end,190)
    if record.showGatheringSetup or #activities==0 then
        for _,step in ipairs(band.steps) do
            if #step.areas==0 then
                M.Line(step.title,"GameFontNormal")
                for _,note in ipairs(step.notes) do M.Line(note,"GameFontHighlightSmall") end
            end
        end
    end
end

local miningSmelts={
    {first=1,last=65,spell=2657,crafts=130,materials={[2770]=130}},
    {first=65,last=75,spell=3304,crafts=60,materials={[2771]=60}},
    {first=75,last=100,spell=2659,crafts=60,materials={[2840]=60,[3576]=60}},
    {first=100,last=125,spell=2658,crafts=70,materials={[2775]=70}},
    {first=125,last=140,spell=3307,crafts=35,materials={[2772]=35}},
    {first=140,last=155,task="mine"},
    {first=155,last=185,spell=3308,crafts=60,materials={[2776]=60}},
}
local function professionTable(columns,rows,onSelect,selected)
    local widths={}
    local width=M.width-12
    for index,column in ipairs(columns) do widths[index]=width*column[2] end
    local function render(values,header,index)
        local clickable=onSelect and values.step
        local row=U.New((clickable or values.item) and "Button" or "Frame",M.body,nil,values.item and "materialPrice" or "professionTableRow")
        row:SetPoint("TOPLEFT",4,M.y);row:SetWidth(width)
        row.tint=row.tint or row:CreateTexture(nil,"BACKGROUND")
        row.tint:SetAllPoints()
        if values==selected then row.tint:SetColorTexture(.19,.34,.45,.9)
        elseif header then row.tint:SetColorTexture(.15,.22,.30,1)
        else row.tint:SetColorTexture(.41,.53,.66,index%2==1 and .16 or .08) end
        local x,height=0,24
        for cell,column in ipairs(columns) do
            local label=U.Label(row,tostring(values[cell] or ""),x+6,-4,widths[cell]-12,
                header and "GameFontNormalSmall" or "GameFontHighlightSmall")
            if header then label:SetTextColor(.85,.91,1)
            elseif column[4] then label:SetTextColor(unpack(column[4])) end
            if column[3] then label:SetJustifyH("RIGHT") end
            height=math.max(height,label:GetStringHeight()+8)
            x=x+widths[cell]
        end
        row:SetHeight(height)
        if values.item then
            row:SetScript("OnEnter",function(self)
                local price,problem=ns.Market.Quote({itemID=values.item})
                local vendor=ns.Market.Vendor(values.item,values.shortage)
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
                GameTooltip:SetText(values[1])
                GameTooltip:AddLine(vendor or "No vendor visit recorded",.86,.81,.67,true)
                GameTooltip:AddLine("AH - "..(price and ns.Gold.Format(math.ceil(price)).." each" or problem),.72,.85,1,true)
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave",function() GameTooltip:Hide() end)
            row:SetScript("OnClick",function() M.OpenReagentUses(values[1]) end)
        elseif clickable then
            if not row.hover then
                row.hover=row:CreateTexture(nil,"HIGHLIGHT")
                row.hover:SetAllPoints()
                row.hover:SetColorTexture(.85,.68,.41,.16)
            end
            row:SetScript("OnClick",function() onSelect(values) end)
        end
        M.y=M.y-height-1
    end
    local headings={}
    for index,column in ipairs(columns) do headings[index]=column[1] end
    render(headings,true,0)
    for index,row in ipairs(rows) do render(row,false,index) end
end

local function publishedPlan(rows,start,record,profession,current)
    local shopping,steps,teachingItems={},{},{}
    local reached=rows[#rows].last
    for _,step in ipairs(rows) do
        if start<step.last then
            local first=math.max(start,step.first)
            local range=first.."-"..step.last
            if step.task=="disenchant" then
                steps[#steps+1]={range,"Disenchant uncommon or better gear","-","Keep recovered materials"}
            elseif step.task=="mine" then
                steps[#steps+1]={range,"Mine deposits","-","See Gather ore for locations"}
            else
                local fraction=(step.last-first)/(step.last-step.first)
                local crafts=math.ceil(step.crafts*fraction)
                if first==step.first and step.prepare then crafts=math.max(crafts,step.prepare) end
                local materials,basis,learned,incomplete=R.PlanMaterials(step,crafts,profession)
                local eligible,why=R.SkillWindow(step,profession,first,current,learned)
                if incomplete then eligible=false;why="Check reagents" end
                if current and first<current then eligible=false;why="Earlier skill range" end
                local source=learned and "Learned" or step.learned=="Known" and "Check spellbook" or step.learned
                if materials and eligible and not learned and step.teaching then
                    teachingItems[step.teaching]=true
                    local info=ns.API.Item(step.teaching)
                    source=(source or "Recipe").." · "..(info and info.name or "Item #"..step.teaching)
                end
                if step.prepare then source=(source and source.."\n" or "").."Save extras" end
                if not eligible then source=why.." - excluded" end
                if materials then
                    steps[#steps+1]={range,R.RecipeName(step.spell),crafts,source or "Source unverified",step=step,materials=materials,basis=basis,eligible=eligible,why=why}
                else
                    steps[#steps+1]={range,R.RecipeName(step.spell),"-",basis,step=step,materials={},basis=basis,why=why}
                end
                for id,quantity in pairs(eligible and materials or {}) do
                    shopping[id]=(shopping[id] or 0)+quantity
                end
            end
        end
    end
    record.plan={shopping=shopping,teachingItems=teachingItems}
    return steps,shopping,reached
end

local function factionLocation(location)
    if type(location)=="table" then
        return location[R.Faction()]
    end
    return location
end
local function locateTrainer(parent,point,width)
    local label=point and point.entrance and "Locate entrance" or "Locate on map"
    local button=U.Button(parent,label,width,function()
        if ns.Navigation.SetCustomWaypoint(point,true) then
            if U.main and WorldMapFrame and WorldMapFrame:IsShown() then U.main:Hide() end
            ns.Message("Waypoint set for "..point.npcName..".")
        end
    end)
    button:SetEnabled(point~=nil)
    if not point then U.Tooltip(button,"Locate on map",{"Coordinates unavailable for this trainer."}) end
    return button
end

local function professionTraining(guide)
    local training=ns.Data.professionTraining[guide.id]
    if not training then return end
    local special=guide.id==129 or guide.id==185 or guide.id==356
    local ranks={"Apprentice","Journeyman","Expert","Artisan"}
    local requirements={"Cap 75","Requires 50  /  Cap 150","Requires 125  /  Cap 225",
        special and "Requires 225  /  Cap 300" or "Requires 200  /  Cap 300"}
    local colors={{.68,.85,1},{.59,.90,.69},{.82,.72,1},{1,.74,.40}}
    local costs=ns.Data.professionRankCosts[guide.id]
    local format=ns.Gold.Format
    local cards={}
    M.Line("Rank training","GameFontNormal"):SetTextColor(1,.83,.50)
    local width=(M.width-16-24)/4
    local height=0
    for index,location in ipairs(training) do
        local card=U.New("Frame",M.body,nil,"professionTrainingRank")
        card:SetPoint("TOPLEFT",8+(index-1)*(width+8),M.y)
        card:SetWidth(width)
        local color=colors[index]
        card.tint=card.tint or card:CreateTexture(nil,"BACKGROUND")
        card.tint:SetAllPoints()
        card.tint:SetColorTexture(color[1]*.13,color[2]*.13,color[3]*.13,1)
        card.rule=card.rule or card:CreateTexture(nil,"ARTWORK")
        card.rule:SetPoint("TOPLEFT");card.rule:SetPoint("TOPRIGHT");card.rule:SetHeight(2)
        card.rule:SetColorTexture(color[1],color[2],color[3],1)
        local price=costs[index]
        local fee
        if price=="quest" then fee="Quest unlock"
        elseif type(price)=="number" then fee="Training  "..format(price)
        elseif price.book then fee="Vendor book  "..format(price.book)
        else fee="Training  "..format(price[1]).." - "..format(price[2]) end
        local title=U.Label(card,ranks[index],11,-8,width-22,"GameFontNormal")
        title:SetTextColor(unpack(color))
        local y=11+title:GetStringHeight()
        local requirement=U.Label(card,requirements[index],11,-y,width-22,"GameFontHighlightSmall")
        requirement:SetTextColor(.77,.86,.95)
        y=y+requirement:GetStringHeight()+3
        local amount=U.Label(card,fee,11,-y,width-22,"GameFontHighlightSmall")
        amount:SetTextColor(1,.83,.47)
        y=y+amount:GetStringHeight()+5
        local text=factionLocation(location)
        local trainer=U.Label(card,text or "Trainer location unavailable for your faction",11,-y,width-22,"GameFontHighlight")
        local name,place
        if text then name,place=text:match("^(.-) · (.+)$") end
        if place then trainer:SetText(name.."\n|cffb7c9df"..place.."|r") end
        local point=R.TrainerPoint(name)
        if not point and place then point=R.TrainerPoint(place:match("^[^,]+")) end
        local locate=locateTrainer(card,point,math.min(130,width-22))
        locate:SetPoint("TOPLEFT",11,-(y+trainer:GetStringHeight()+8))
        height=math.max(height,y+trainer:GetStringHeight()+locate:GetHeight()+16)
        cards[index]=card
    end
    for _,card in ipairs(cards) do card:SetHeight(height) end
    M.y=M.y-height-9
    M.Line("Reference prices. Trainer discounts can change the amount you pay.","GameFontHighlightSmall"):SetTextColor(.73,.81,.90)
end

local function professionGuideView(guide)
    M.professionPlan=M.professionPlan or {}
    local record=M.professionPlan
    record.plan=nil
    local recipes=guide.id==186 and miningSmelts or ns.Data.publishedProfessionPlans[guide.id]
    local gathering=ns.Data.professionGathering[guide.id]
    local _,current=R.ProfessionSkill(guide.id)
    local start=record.start and record.start[guide.id] or current or 1
    start=math.min(300,math.max(1,math.floor(start)))
    local banner=U.New("Frame",M.body,nil,"professionGuideBanner")
    banner:SetPoint("TOPLEFT",8,M.y)
    local bannerHeight=math.max(58,50*(ns.db.settings.textScale or 1))
    banner:SetSize(M.width-16,bannerHeight)
    local accent=professionBanner(banner,guide)
    local title=U.Label(banner,guide.name,65,-9,M.width-90,"GameFontNormalLarge")
    title:SetTextColor(unpack(accent))
    U.Label(banner,current and ("Skill "..current.." / 300") or "Leveling guide 1-300",
        65,-14-title:GetStringHeight(),M.width-90,"GameFontHighlightSmall"):SetTextColor(.86,.92,.98)
    M.y=M.y-bannerHeight-9
    local tab=record.trainingGuide==guide.id and "training" or "plan"
    local pages=U.Options(M.body,{
        {value="plan",label=gathering and "Leveling & Routes" or "Leveling plan",icon="Interface\\Icons\\INV_Misc_Map_01"},
        {value="training",label="Trainers",icon="Interface\\Icons\\INV_Misc_Book_09"},
    },tab,346,function(value)
        record.trainingGuide=value=="training" and guide.id or nil
        M.scroll:SetVerticalScroll(0)
        M.Render()
    end,2)
    pages:SetPoint("RIGHT",banner,"RIGHT",-16,0)
    if tab=="training" then return professionTraining(guide) end
    local skill=U.Label(banner,"Starting skill",math.floor(M.width*.38),0,94,"GameFontNormal")
    skill:ClearAllPoints();skill:SetPoint("RIGHT",pages,"LEFT",-116,0)
    local field=U.Edit(M.body,70,tostring(start),function(value)
        local rank=tonumber(value)
        if rank and rank>=1 and rank<=300 and rank==math.floor(rank) then
            record.start=record.start or {}
            record.start[guide.id]=rank
            record.selectedStep=nil
        end
        M.Render()
    end)
    field:SetPoint("LEFT",skill,"RIGHT",5,0)
    U.Tooltip(field,"Starting skill",{"Enter a rank from 1 to 300 and press Enter to update the guide."})
    -- Skill control shares the profession header.
    if gathering then
        if not recipes then return gatheringGuide(guide,gathering,start,record) end
        local method=M.Choose({{name="Gather ore"},{name="Smelt ore"}},"miningLevelingMethod","Mining route",function(row) return row.name end)
        if method==1 then return gatheringGuide(guide,gathering,start,record) end
    end
    if start==300 then M.Line("Skill 300 reached in this plan.");return end
    local steps,shopping,reached=publishedPlan(recipes,start,record,guide.name,current)
    local key=guide.id..":"..start..":"..tostring(recipes)
    local selected
    if record.stepKey==key then
        for _,row in ipairs(steps) do
            if row.step and row.step==record.selectedStep then selected=row;break end
        end
    end
    local items={}
    for id,quantity in pairs(selected and selected.materials or shopping) do
        local info=ns.API.Item(id)
        items[#items+1]={id=id,name=info and (info.name or info.link) or "Item #"..id,quantity=quantity}
    end
    local carried,unknown={},{}
    for _,item in ipairs(ns.State.bags) do
        if item.id then
            if not item.countKnown then unknown[item.id]=true end
            carried[item.id]=(carried[item.id] or 0)+(item.count or 0)
        end
    end
    table.sort(items,function(a,b) return a.name==b.name and a.id<b.id or a.name<b.name end)
    local materials={}
    for _,item in ipairs(items) do
        local have=carried[item.id] or 0
        local shortage=not unknown[item.id] and math.max(0,item.quantity-have)
        materials[#materials+1]={item.name,item.quantity,unknown[item.id] and "?" or have,shortage or "?",item=item.id,shortage=shortage}
    end
    local C=ns.Connected
    local top=M.y
    local height=math.max(230,M.scroll:GetHeight()+top-20)
    local leftWidth=math.floor((M.width-26)*.60)
    local stepsPane=C.Pane(M.body,leftWidth,height,8,top,"professionLevelingSteps")
    local materialsPane=C.Pane(M.body,M.width-leftWidth-26,height,leftWidth+18,top,"professionShopping")
    C.Read(stepsPane,function()
        M.Heading("Leveling steps"):SetTextColor(unpack(skillColor))
        if #steps>0 then
            M.Line("Estimated crafts. Select a recipe to check skill gains and materials.","GameFontHighlightSmall")
            professionTable({{"Skill",.16,false,skillColor},{"Recipe or action",.39},{"Crafts ~",.13,true,needColor},{"Learn from",.32,false,sourceColor}},steps,
                function(row)
                    record.stepKey=key
                    record.selectedStep=row.step
                    M.Render()
                end,selected)
        end
        if guide.id==186 then M.Line("From 185 onward, switch to Gather ore to finish Mining 300.") end
        if guide.id==185 then
            M.Line("Clamlette Surprise · 12 Giant Eggs, 10 Zesty Clam Meat, 20 Alterac Swiss.","GameFontHighlightSmall")
        end
    end,key)
    C.Read(materialsPane,function()
        if selected then
            M.Action("Back to shopping list",function() record.selectedStep=nil;M.Render() end,180)
            M.Heading(selected[2])
            M.Line(selected.eligible and selected.why or "Excluded from shopping - "..(selected.why or selected.basis),"GameFontNormalSmall")
            M.Line("Plan range "..selected[1].." - about "..selected[3].." crafts - "..selected.basis,"GameFontHighlightSmall")
            M.Line("Recipe source","GameFontNormal")
            local step=selected.step
            M.Line(R.Difficulty(step.spell,guide.name) or "Difficulty thresholds unavailable","GameFontHighlightSmall")
            for _,line in ipairs(R.AutomaticRanks(step.spell,guide.name)) do M.Line(line,"GameFontHighlightSmall") end
            local location=factionLocation(ns.Data.professionRecipeLocations[step.spell])
            local reference,line=R.RecipeReference(step.spell,guide.name)
            M.Line(selected[4] or line or "Source unverified","GameFontHighlightSmall")
            if step.teaching then
                local teachingItems=ns.Data.recipeTeachingItems
                for _,entry in ipairs(teachingItems and teachingItems.spells[step.spell] or {}) do
                    if entry[1]==step.teaching and entry[3] and entry[3]>0 then
                        M.Line("Requires "..guide.name.." "..entry[3],"GameFontHighlightSmall")
                        break
                    end
                end
            end
            if location then
                M.Line(location,"GameFontHighlightSmall")
            elseif step.teaching then
                M.Line(reference and reference.note or "Exact acquisition location unverified.","GameFontHighlightSmall")
            elseif step.learned~="Known" then
                local trainers=R.TrainerLocations(R.TrainerRanks(step.spell,guide.name))
                for index=1,math.min(3,#trainers) do
                    local trainer=trainers[index]
                    M.Line(trainer.name.." · Skill "..trainer.rank..(ns.Forever.BuildMatches(trainer) and "" or " (earlier build)"),"GameFontHighlightSmall")
                end
                if #trainers==0 then M.Line("Check your profession trainer for this recipe.","GameFontHighlightSmall") end
            end
            M.Heading("Materials for this step"):SetTextColor(unpack(haveColor))
        else
            M.Heading(start<reached and ("Shopping list · "..start.."-"..reached) or "Shopping list"):SetTextColor(unpack(haveColor))
            M.Line("Estimated totals. Missing steps and unresolved choices are excluded.","GameFontHighlightSmall")
        end
        if #materials==0 then M.Line("No materials listed for this skill range.");return end
        local needs={}
        for _,item in ipairs(items) do
            if not unknown[item.id] and item.quantity>(carried[item.id] or 0) then needs[item.id]=item.quantity-(carried[item.id] or 0) end
        end
        if next(needs) and (not selected or selected.eligible) then
            local cost,missing=ns.Market.MaterialCost(needs)
            M.Action("Save missing mats to AH list",function()
                for id,n in pairs(needs) do ns.Auction.Save({itemID=id,itemLevel=0,itemSuffix=0,battlePetSpeciesID=0},nil,n) end
                ns.Message("Saved known shortages. Open Bags > AH shopping and selling.")
            end,225)
            M.Line(cost and "Known shortages at recent lows - "..ns.Gold.Format(math.ceil(cost))
                or "Need fresh full searches for "..missing.." materials.","GameFontHighlightSmall")
        end
        if selected and selected.eligible then
            local profit=R.CraftMargin(selected)
            if profit then M.Line("Batch before fees - "..(profit<0 and "loss " or "margin ")..ns.Gold.Format(math.ceil(math.abs(profit))),"GameFontHighlightSmall") end
        end
        professionTable({{"Material",.54},{"Total",.14,true,skillColor},{"In bags",.17,true,haveColor},{"Need",.15,true,needColor}},materials)
        if not selected then M.Line("Estimates exclude trivial recipes, unresolved choices and unverified quantities.","GameFontHighlightSmall") end
    end,key..":"..tostring(selected and selected.step))
    M.y=top-height-8
end

local function trainerDetails(spell,profession,reagentRecord)
    local rows=R.TrainerRanks(spell,profession)
    M.Line(R.TrainerLine(spell,profession,rows),"GameFontNormal")
    if rows.altConflict then
        M.Line("Earlier visits by other characters disagree. Recheck the trainer offer.","GameFontHighlightSmall")
    end
    local trainers=R.TrainerLocations(rows)
    if #trainers==0 and #rows>0 then M.Line("Trainer location unverified for your faction.","GameFontHighlightSmall") end
    local selected=M.Choose(trainers,"requirementTrainer","Recorded trainers for your faction",function(row)
        return row.name.." · Skill "..row.rank
    end)
    if selected then
        local row=trainers[selected]
        M.Line(row.name.." · Profession skill "..row.rank..(row.level>0 and " · Character level "..row.level or ""))
        M.Line("Observed on Forever build "..row.build..(row.yourVisit and " · This character's visit"
            or row.native and " · Another character's visit. Check your trainer access." or " · Efficient Games"),"GameFontHighlightSmall")
        local locate=locateTrainer(M.body,R.TrainerPoint(row.name,row.id),145)
        locate:SetPoint("TOPLEFT",8,M.y);M.y=M.y-locate:GetHeight()-7
        if row.teachingSpell then
            local name=ns.Safe(ns.API.Call("C_Spell","GetSpellName",row.teachingSpell))
            M.Line("Learned through "..(name or "teaching spell #"..row.teachingSpell),"GameFontHighlightSmall")
        end
    end
    local items=R.TeachingItems(spell,profession)
    local reference,label=R.RecipeReference(spell,profession)
    if reference then
        if #rows>0 or #items>0 then M.Line(label,"GameFontHighlightSmall") end
        M.Line(reference.note.." · "..(reference.publisher or "Wowhead Forever"),"GameFontHighlightSmall")
        if reference.item then
            local item=ns.API.Item(reference.item)
            if reagentRecord then reagentRecord.teachingItemID=reference.item end
            M.Line(item and (item.link or item.name) or "Recipe item #"..reference.item,"GameFontNormal")
        end
        if reference.quest then
            local quest=reference.quest
            local meta=ns.Data.questSupport and ns.Data.questSupport.meta[quest]
            if meta and meta.min then M.Line("Quest minimum level "..meta.min,"GameFontHighlightSmall") end
            if meta and meta.minRep then M.Line(R.Reputation(meta.minRep,true),"GameFontHighlightSmall") end
            if meta and meta.maxRep then M.Line(R.Reputation(meta.maxRep,false),"GameFontHighlightSmall") end
            if ns.Journey.OnQuest(quest) and type(QuestMapFrame_OpenToQuestDetails)=="function" then
                M.Action("Open recipe quest",function() QuestMapFrame_OpenToQuestDetails(quest) end,180)
            end
        end
    end
    if #rows>0 or #items>0 then
        for _,line in ipairs(R.AutomaticRanks(spell,profession)) do M.Line(line,"GameFontHighlightSmall") end
    end
    if #items>0 then
        M.Heading("Teaching items")
        local which=M.Choose(items,"requirementTeachingItem","Teaching items",function(row)
            return "Item #"..row.id.." · "..row.name.." "..row.rank
        end)
        local row=items[which]
        if row then
            local item=ns.API.Item(row.id)
            if reagentRecord then reagentRecord.teachingItemID=row.id end
            M.Line(item and (item.link or item.name) or "Item #"..row.id,"GameFontNormal")
            M.Line(row.name.." "..row.rank.." to use this item · Your rank "..(row.current or "unavailable"))
            M.Line("Client build "..row.build.." · Acquisition and additional restrictions may vary.","GameFontHighlightSmall")
        end
    end
    for _,line in ipairs(R.RecipeSkillLines(spell,profession)) do M.Line(line,"GameFontHighlightSmall") end
end

local function reagentLookup(record)
    M.Heading("Reagent uses"):SetTextColor(unpack(haveColor))
    local index=ns.Data.reagentRecipeIndex
    if not index then M.Line("Recipe data is unavailable.");return end
    local query=record.query
    local field=U.Edit(M.body,M.width-24,query,function(value)
        record.query=value:match("^%s*(.-)%s*$");record.itemID=nil
        M.requirementReagentIdentity=nil;M.requirementReagentProfessionIdentity=nil;M.requirementReagentRecipeIdentity=nil
        M.Render()
    end)
    field:SetPoint("TOPLEFT",8,M.y)
    U.Placeholder(field,"Search your bags, or enter an item ID or item link")
    M.y=M.y-40

    local id=tonumber(query:match("^%d+$") or query:match("|Hitem:(%d+)") or query:match("^item:(%d+)"))
    if id and (id<=0 or id>2147483647) then id=nil end
    if not id then
        local items,seen={},{}
        for _,item in ipairs(ns.State.bags) do
            local info=item.info
            if item.id and not seen[item.id] and (index.items[item.id] or info and (info.reagent or info.classID==7)) then
                local name=info and info.name or "Item #"..item.id
                if name:lower():find(query:lower(),1,true) then
                    items[#items+1]={id=item.id,name=name};seen[item.id]=true
                end
            end
        end
        table.sort(items,function(a,b) if a.name==b.name then return a.id<b.id end;return a.name<b.name end)
        M.Line("Carried reagents · "..(ns.State.name or "Active character"),"GameFontNormal")
        local selected=M.Choose(items,"requirementReagent","Reagents in your bags",function(row) return row.name end)
        if not selected then M.Line("No carried reagents match. Enter an item ID or link to look up other reagents.");return end
        id=items[selected].id
    end

    record.itemID=id
    local info=ns.API.Item(id)
    M.Line(info and (info.link or info.name) or "Item #"..id,"GameFontNormal")
    local uses,hidden=R.ReagentUses(id,record.includeReferences)
    if hidden>0 then
        M.Action(record.includeReferences and "Hide unconfirmed references" or "Show unconfirmed references ("..hidden..")",function()
            record.includeReferences=not record.includeReferences
            M.Render()
        end,265)
    end
    if not uses and hidden>0 then M.Line("No active recipe uses confirmed for this reagent.");return end
    if not uses then M.Line("No recipe uses are listed in the imported index.");return end
    local professions={}
    for name,spells in pairs(uses) do professions[#professions+1]={name=name,spells=spells} end
    table.sort(professions,function(a,b) return a.name<b.name end)
    local professionIndex=M.Choose(professions,"requirementReagentProfession","Professions",function(row)
        return row.name.." ("..#row.spells..")"
    end)
    if not professionIndex then return end
    local profession=professions[professionIndex]
    local recipes={}
    for _,spell in ipairs(profession.spells) do recipes[#recipes+1]={id=spell,name=R.RecipeName(spell)} end
    table.sort(recipes,function(a,b) if a.name==b.name then return a.id<b.id end;return a.name<b.name end)
    local recipeIndex=M.Choose(recipes,"requirementReagentRecipe","Recipes",function(row) return row.name end)
    if not recipeIndex then return end
    local recipe=recipes[recipeIndex]
    local details=R.ReagentDetails(recipe.id,id)
    record.outputID=details.output
    M.Heading(recipe.name)
    M.Line(details.learned and "Known by this character" or "Learning status unconfirmed")
    if details.outputUnverified then
        M.Line("Crafting output is unconfirmed in the pinned Forever data. Check the live recipe before gathering materials.","GameFontHighlightSmall")
    end
    if type(details.output)=="number" and details.output>0 then
        local product=ns.API.Item(details.output)
        M.Line("Creates "..(product and (product.link or product.name) or "item #"..details.output))
    end
    for _,use in ipairs(details.uses) do
        local requirement=use.required==false and "Optional" or use.required==true and "Required slot" or "Slot requirement unreadable"
        if use.alternatives then requirement=requirement.." · One of several choices" end
        M.Line(requirement.." · "..(use.quantity and use.quantity.." per craft" or "Quantity unreadable"))
    end
    if #details.uses==0 then
        local amounts=index.amounts[id] and index.amounts[id][recipe.id]
        if amounts then M.Line("Build "..index.build.." lists x"..table.concat(amounts," / x")..". Current quantity and slot type are unconfirmed.")
        else M.Line("The reagent relationship is listed. Current quantity and slot type are unconfirmed.") end
    end
    trainerDetails(recipe.id,profession.name,record)
end

local function professionCards(title,ids,color)
    M.Heading(title):SetTextColor(unpack(color))
    local top,gap=M.y,8
    local columns=#ids<=3 and 3 or 4
    local width=(M.width-16-(columns-1)*gap)/columns
    local height=math.max(84,76*(ns.db.settings.textScale or 1))
    for index,id in ipairs(ids) do
        local guide
        for _,entry in ipairs(professionGuides) do if entry.id==id then guide=entry;break end end
        if guide then
            local card=U.New("Button",M.body,nil,"professionCardBanner")
            card:SetSize(width,height)
            card:SetPoint("TOPLEFT",8+((index-1)%columns)*(width+gap),top-math.floor((index-1)/columns)*(height+gap))
            local accent=professionBanner(card,guide)
            local label=U.Label(card,guide.name,62,-13,width-74,"GameFontNormalLarge")
            label:SetTextColor(unpack(accent));label:SetShadowColor(0,0,0,1);label:SetShadowOffset(1,-1)
            local _,skill=R.ProfessionSkill(guide.id)
            local caption=U.Label(card,skill and ("Skill "..skill.." / 300") or "Leveling guide 1-300",
                62,-18-label:GetStringHeight(),width-74,"GameFontHighlightSmall")
            caption:SetTextColor(.86,.92,.98)
            caption:SetShadowColor(0,0,0,1);caption:SetShadowOffset(1,-1)
            card.progressTrack=card.progressTrack or card:CreateTexture(nil,"ARTWORK")
            card.progressTrack:SetPoint("BOTTOMLEFT",62,10)
            card.progressTrack:SetSize(math.min(width-74,120),3)
            card.progressTrack:SetColorTexture(.07,.09,.11,1)
            card.progress=card.progress or card:CreateTexture(nil,"ARTWORK",nil,1)
            card.progress:SetPoint("LEFT",card.progressTrack,"LEFT")
            card.progress:SetHeight(3)
            card.progress:SetWidth(math.max(1,card.progressTrack:GetWidth()*math.min(300,skill or 0)/300))
            card.progress:SetColorTexture(accent[1],accent[2],accent[3],1)
            card.progressTrack:SetShown(skill~=nil and skill>0)
            card.progress:SetShown(skill~=nil and skill>0)
            if not card.hover then
                card.hover=card:CreateTexture(nil,"HIGHLIGHT")
                card.hover:SetAllPoints()
                card.hover:SetColorTexture(.68,.80,1,.13)
            end
            card:SetScript("OnClick",function() M.professionSelection=id;M.Render() end)
        end
    end
    M.y=top-math.ceil(#ids/columns)*(height+gap)-4
end

function M.Professions()
    local page=M.professionPage or "leveling"
    local height=0
    for index,entry in ipairs({{"leveling","Leveling guides"},{"reagents","Reagent uses"}}) do
        local value=entry[1]
        local tab=U.Button(M.body,entry[2],156,function() M.professionPage=value;M.Render() end,"professionSubtab")
        tab:SetPoint("TOPLEFT",8+(index-1)*164,M.y)
        if page==value then tab:LockHighlight() end
        height=math.max(height,tab:GetHeight())
    end
    M.y=M.y-height-12
    if page=="reagents" then
        M.reagentRecord=M.reagentRecord or {query=""}
        return reagentLookup(M.reagentRecord)
    end
    local selected
    for _,guide in ipairs(professionGuides) do if guide.id==M.professionSelection then selected=guide;break end end
    if not selected then
        professionCards("Secondary professions",{129,185,356},skillColor)
        professionCards("Gathering",{186,182,393},haveColor)
        professionCards("Crafting",{164,165,171,202,197,333},skillColor)
        return
    end
    local all=U.Button(M.body,"All professions",146,function() M.professionSelection=nil;M.Render() end)
    all:SetPoint("TOPRIGHT",-8,M.y+height+10)
    professionGuideView(selected)
end

local function refreshReagents(ready)
    if not U.main or not U.main:IsShown() or M.tab~="Professions" then return end
    if M.professionPage=="reagents" then
        local record=M.reagentRecord
        if record and (not ready or ready[record.itemID] or ready[record.outputID] or ready[record.teachingItemID]) then
            M.QueueJournalRefresh()
        end
    elseif ready then
        local plan=M.professionPlan and M.professionPlan.plan
        for id in pairs(plan and plan.shopping or {}) do
            if ready[id] then M.QueueJournalRefresh();return end
        end
        for id in pairs(plan and plan.teachingItems or {}) do
            if ready[id] then M.QueueJournalRefresh();return end
        end
    else
        M.QueueJournalRefresh()
    end
end
ns.Listen("ITEM_DATA_READY",refreshReagents)
ns.Listen("PROFESSION_DATA_CHANGED",refreshReagents)

function M.OpenGearRequirements(record)
    return M.OpenPage("Equipment",function()
        M.gearRequirementRecord=record
        for _,key in ipairs({"requirementQuest","requirementGuideQuest","requirementRecipe","requirementMaterial"}) do
            M[key]=nil;M[key.."Identity"]=nil
        end
    end)
end
function M.GearRequirementsView()
    local record=M.gearRequirementRecord
    M.Action("Back",function()
        if #M.history>0 then M.GoBack() else M.gearRequirementRecord=nil;M.Render() end
    end,220)
    M.Heading("Acquisition prerequisites and materials")
    M.Line(record.info and (record.info.link or record.info.name) or "Item #"..record.id,"GameFontNormal")
    M.Line(record.source or "Recorded source","GameFontHighlightSmall")
    if record.requirements then M.Line(record.requirements) end
    local quests=R.Quests(record)
    if #quests>0 then
        local index=M.Choose(quests,"requirementQuest","Quest chain",function(row) return row.name.." - "..row.status.." ("..row.relation..")" end)
        if index then local row=quests[index]
            M.Line(row.name.." | "..row.status,"GameFontNormal")
            local function names(ids) local out={};for _,id in ipairs(ids or {}) do local meta=ns.Data.questSupport.meta[id];out[#out+1]=(meta and meta.name or "Quest #"..id)..(ns.Journey.QuestDone(id) and " [complete]" or ns.Journey.OnQuest(id) and " [in log]" or " [unfinished]") end;return table.concat(out,"; ") end
            if row.meta then
                M.Line("Minimum level: "..tostring(row.meta.min or "not supplied"))
                if #row.all>0 then M.Line("Complete all: "..names(row.all)) end
                if #row.any>0 then M.Line("Complete any one: "..names(row.any)) end
                if #row.all==0 and #row.any==0 and not row.parent then M.Line("Additional pickup prerequisites are unconfirmed.","GameFontHighlightSmall") end
                if row.meta.parent then local id=row.meta.parent;local meta=ns.Data.questSupport.meta[id]
                    M.Line("Must be in your quest log: "..(meta and meta.name or "Quest #"..id)..(ns.Journey.OnQuest(id) and " [in log]" or " [not confirmed in log]"))
                end
                if #(row.meta.excl or {})>0 then M.Line("Exclusive quest choices: "..names(row.meta.excl)) end
                if row.meta.skill then M.Line("Profession required: "..R.Skill(row.meta.skill)) end
                if row.meta.minRep then M.Line("Reputation: "..R.Reputation(row.meta.minRep,true)) end
                if row.meta.maxRep then M.Line("Reputation: "..R.Reputation(row.meta.maxRep,false)) end
            else M.Line("Prerequisite metadata is unavailable for this quest.") end
            if ns.Journey.OnQuest(row.id) and type(QuestMapFrame_OpenToQuestDetails)=="function" then M.Action("Open this quest",function() QuestMapFrame_OpenToQuestDetails(row.id) end,220) end
        end
        if quests.limited then M.Line("Chain traversal reached its safety limit; remaining links are not assumed complete.") end
    end
    local preparation=R.Guide(record)
    if #preparation>0 then
        local index=M.Choose(preparation,"requirementGuideQuest","Source guide preparation (ordered)",function(row,i) return i..". "..(row.goal.title or "Quest #"..row.goal.quest).." - "..row.status end)
        if index then local row=preparation[index];local goal=row.goal
            M.Line(row.route,"GameFontNormal");M.Line((goal.title or "Quest #"..goal.quest).." | "..row.status)
            if goal.npcName or goal.objName then M.Line("Pickup: "..(goal.npcName or goal.objName)) end
            if goal.note then M.Line(goal.note) end
            if goal.minLevel then M.Line("Source minimum level: "..goal.minLevel) end
            if goal.map and goal.x and goal.y then M.Action("Show this pickup location",function() ns.Journey.GoalWaypoint(goal) end,260) end
            M.Line("This is the authored guide order, separate from verified prerequisite links. Reading it does not complete or skip quests.","GameFontHighlightSmall")
        end
    end
    local recipes=R.Recipes(record)
    if #recipes>0 then
        local index=M.Choose(recipes,"requirementRecipe","Crafting recipes",function(row) return (row.profession or "Profession")..": "..row.name.." (#"..row.spell..")" end)
        if index then local recipe=recipes[index]
            M.Line(recipe.name.." - "..(recipe.profession or "Native recipe"),"GameFontNormal")
            M.Line(recipe.native and "Materials from the matching native schematic" or "A matching native schematic is unavailable.","GameFontHighlightSmall")
            M.Line(recipe.learned and "Recipe known by this character" or "Learning status unknown")
            trainerDetails(recipe.spell)
            M.Line("Materials per craft"..(recipe.output and recipe.output>0 and " | Base output: "..recipe.output or ""),"GameFontNormal")
            if recipe.materialIncomplete then M.Line("Some native reagent slots are unreadable. This material list is incomplete; refresh after the profession data loads.","GameFontNormal") end
            if #recipe.materialGroups==0 then M.Line("Materials are not readable. Open this profession and refresh; no zero-material cost is assumed.")
            elseif #recipe.materialGroups<=8 then for _,row in ipairs(recipe.materialGroups) do M.Line(R.Material(row)) end
            else local selected=M.Choose(recipe.materialGroups,"requirementMaterial","Material groups",R.Material);if selected then M.Line(R.Material(recipe.materialGroups[selected])) end end
            M.Line("Alternate reagents are choices, not a requirement to buy every option. Carried counts exclude recorded storage snapshots. Recipe discovery does not prove vendor stock or profession eligibility.","GameFontHighlightSmall")
        end
    elseif record.sourceKind=="crafted" or record.recipe then M.Line("No matching recipe/material data is available for this client build. The plan-item ID is not treated as a recipe spell.","GameFontNormal") end
    if #quests==0 and #recipes==0 then M.Line("No quest or crafting relationship is listed for this acquisition source.") end
    M.Action("Refresh prerequisite/material data",function() M.Render() end,320)
end
