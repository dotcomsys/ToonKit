local addonName, ns = ...
local M,R,U=ns.Main,ns.GearRequirements,ns.UI
function M.OpenReagentUses(query)
    return M.OpenPage("Professions",function()
        M.professionPage="reagents"
        M.reagentRecord={query=query or ""}
    end)
end

local function recipeKey(id,recraft)
    return recraft and "recraft:"..id or id
end
function M.OpenTrackedRecipe(id,recraft)
    return M.OpenPage("Professions",function()
        M.professionPage="recipes"
        M.recipeBrowser={spell=recipeKey(id,recraft),reveal=true}
    end)
end
function M.OpenTrackedRecipes()
    return M.OpenTrackedRecipe(nil)
end
local function recipeAction(spell,profession,name,recraft)
    local tracking=ns.RecipeTracking
    if not tracking or not spell then return end
    local _,_,blocked=ns.Forever.Recipe(spell)
    local tracked=tracking.IsTracked(spell,recraft)
    if not tracked and (blocked or recraft) then return end
    local button=M.Action(tracked and "Untrack recipe" or "Track recipe",function()
        local ok,why
        if recraft then ok,why=tracking.Untrack(spell,true)
        else ok,why=tracking.Toggle(spell,{name=name,profession=profession}) end
        if not ok and why then ns.Message(why) end
    end,166)
    if button and button.SetScript then
        U.Tooltip(button,name,{tracked and "Remove this recipe from Professions below your quests."
            or "Show this recipe and its materials under Professions below your quests."})
    end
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

local G=ns.Gathering
-- Numbered callouts retain their exact route anchors even when adjacent
-- turns share just a few pixels. The connector points at the true site.
local function placeMarker(used,x,y,width,height)
    local bestX,bestY,best
    for ring=0,6 do
        local count=math.max(1,ring*8)
        for i=1,count do
            local angle=2*math.pi*i/count
            local px=math.max(14,math.min(width-14,x+math.cos(angle)*ring*14))
            local py=math.max(14,math.min(height-14,y+math.sin(angle)*ring*14))
            local clear=true
            for _,v in ipairs(used) do
                if math.abs(v.x-px)<25 and math.abs(v.y-py)<25 then clear=false;break end
            end
            local distance=(px-x)^2+(py-y)^2
            if clear and (not best or distance<best) then bestX,bestY,best=px,py,distance end
        end
        if best then break end
    end
    bestX,bestY=bestX or x,bestY or y
    used[#used+1]={x=bestX,y=bestY}
    return bestX,bestY
end
local function drawGathering(mapPanel,route,active)
    local rect=mapPanel.mapArea
    if not rect then return end
    local overlay=U.New("Frame",mapPanel,nil,"professionRouteOverlay")
    overlay:SetAllPoints()
    overlay:SetFrameLevel(mapPanel:GetFrameLevel()+3)
    overlay.lines=overlay.lines or {}
    for _,line in ipairs(overlay.lines) do line:Hide() end
    local count=0
    local function stroke(x1,y1,x2,y2,size,r,g,b)
        if not overlay.CreateLine or x1==x2 and y1==y2 then return end
        count=count+1
        local line=overlay.lines[count] or overlay:CreateLine(nil,"ARTWORK")
        overlay.lines[count]=line
        line:SetStartPoint("TOPLEFT",overlay,x1,-y1)
        line:SetEndPoint("TOPLEFT",overlay,x2,-y2)
        line:SetThickness(size);line:SetColorTexture(r,g,b,1);line:Show()
    end
    local previousX,previousY
    local used={}
    local map=route.points[1].map
    local player=U.New("Frame",overlay,nil,"professionPlayer")
    player:SetSize(22,22)
    player:SetFrameLevel(overlay:GetFrameLevel()+4)
    player.icon=player.icon or player:CreateTexture(nil,"ARTWORK")
    player.icon:SetAllPoints()
    player.icon:SetTexture("Interface\\Minimap\\Rotating-MinimapArrow")
    local function position(initial)
        local here,x,y=ns.API.Position()
        if here~=map or not x or not y then player.icon:Hide();return end
        x,y=rect.x+rect.width*x,rect.y+rect.height*y
        if x<10 or y<10 or x>mapPanel:GetWidth()-10 or y>mapPanel:GetHeight()-10 then player.icon:Hide();return end
        player:ClearAllPoints()
        player:SetPoint("CENTER",overlay,"TOPLEFT",x,-y)
        local facing=type(GetPlayerFacing)=="function" and ns.Safe(GetPlayerFacing())
        player.icon:SetRotation(type(facing)=="number" and facing or 0)
        player.icon:Show()
        if initial then used[1]={x=x,y=y} end
    end
    position(true)
    local elapsed=0
    player:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>.25 then elapsed=0;position(false) end
    end)
    for index,point in ipairs(route.points) do
        local x,y=rect.x+rect.width*point.x,rect.y+rect.height*point.y
        if previousX and not route.fishing and ns.WalkingNavigation.GatherLine
            and ns.WalkingNavigation.GatherLine(route.points[index-1],point)==true then
            stroke(previousX,previousY,x,y,6,.1,.055,.01)
            stroke(previousX,previousY,x,y,3,1,.78,.22)
            local dx,dy=x-previousX,y-previousY
            if dx*dx+dy*dy>46^2 then
                local arrow=U.New("Frame",overlay,nil,"professionDirection")
                arrow:SetSize(17,17)
                arrow:SetPoint("CENTER",overlay,"TOPLEFT",(x+previousX)/2,-(y+previousY)/2)
                arrow.icon=arrow.icon or arrow:CreateTexture(nil,"ARTWORK")
                arrow.icon:SetAllPoints()
                ns.Navigation.SetCrossingArrow(arrow.icon,math.atan2(-dy,dx),false)
            end
        end
        previousX,previousY=x,y
        local px,py=placeMarker(used,x,y,mapPanel:GetWidth(),mapPanel:GetHeight())
        if (x-px)^2+(y-py)^2>4 then stroke(x,y,px,py,2,.96,.9,.73) end
        local spot=U.New("Button",overlay,nil,"gatheringSpot")
        spot:SetFrameLevel(overlay:GetFrameLevel()+2)
        spot:SetSize(24,24);spot:SetPoint("CENTER",overlay,"TOPLEFT",px,-py)
        if not spot.icon then
            spot.icon=spot:CreateTexture(nil,"ARTWORK")
            spot:SetHighlightTexture("Interface\\AddOns\\"..addonName.."\\Media\\PinRim")
        end
        ns.World.SetPinIcon(spot,index,active==index and "gatherNext" or "gather")
        if active~=index then
            if route.fishing then spot.ordinal:SetTextColor(unpack(skillColor))
            elseif index==1 then spot.ordinal:SetTextColor(unpack(haveColor))
            elseif index==#route.points then spot.ordinal:SetTextColor(unpack(needColor)) end
        end
        local i=index
        local action=route.fishing and "Fishing spot" or i==1 and "Start" or i==#route.points and "End" or "Waypoint"
        U.Tooltip(spot,action.." "..i,{string.format("%.1f, %.1f",point.x*100,point.y*100),
            route.fishing and "Click to mark just this spot." or "Click to follow from here."})
        spot:SetScript("OnClick",function() G.Start(route,i) end)
    end
end

local function gatheringMap(guide,area,top,x,width,height)
    local frame=U.Panel(M.body,width,height,x,top,"professionRoute")
    local route=G.Route(guide,area)
    if not G.Finding(area) then G.CancelNearest() end
    G.preview=route or {profession=guide.id,area=area}
    local same=G.current and G.current.area==area
    local here,px,py=ns.API.Position()
    local showPlayer=route and px and py and here==route.points[1].map
    local heading=U.Label(frame,area.name.." - "..area.zone,14,-11,width-(showPlayer and 134 or 28),"GameFontNormalLarge")
    local inset=math.max(40,heading:GetStringHeight()+20)
    if not route then
        U.Label(frame,"No mapped route for this location.",14,-inset,width-28,"GameFontHighlight")
        return
    end
    local points=route.points
    local current=same and G.current.index
    local button=U.Button(frame,same and (G.current.paused and "Resume" or "Pause")
        or route.fishing and "First spot" or G.current and "Switch route" or "Start",124,function()
        if not same then G.Start(route)
        elseif G.current.paused then G.Resume() else G.Pause() end
    end)
    button:SetPoint("BOTTOMRIGHT",-10,10)
    local last=points[#points]
    local detail=route.fishing and "Select a numbered fishing spot." or string.format(
        "Start 1 (%.1f, %.1f)   to   End %d (%.1f, %.1f)",points[1].x*100,points[1].y*100,#points,last.x*100,last.y*100)
    if route.partial then detail="First off-map point omitted. "..detail end
    local right=140
    if showPlayer then
        local focus=U.Button(frame,M.gatherFitPlayer and "Fit route" or "Show me",100,function()
            M.gatherFitPlayer=not M.gatherFitPlayer;M.Render()
        end)
        focus:SetPoint("TOPRIGHT",-10,-7)
        if M.gatherFitPlayer then
            local b=route.bounds
            b[1],b[2]=math.min(b[1],px),math.min(b[2],py)
            b[3],b[4]=math.max(b[3],px),math.max(b[4],py)
        end
        local nearest=U.Button(frame,G.Finding(area) and "Cancel" or "Nearest",90,function()
            if G.Finding(area) then G.CancelNearest() else G.Nearest(route) end
            M.Render()
        end)
        nearest:SetPoint("BOTTOMRIGHT",-right,10)
        U.Tooltip(nearest,"Nearest reachable point",{"Check walking paths from your position, then start at the closest reachable number."})
        right=right+96
    end
    if not route.fishing and #points>1 then
        local loop=U.Button(frame,route.loop and "Repeat on" or "Repeat off",100,function()
            G.SetRepeat(route,not route.loop);M.Render()
        end)
        loop:SetPoint("BOTTOMRIGHT",-right,10)
        U.Tooltip(loop,"Repeat circuit",{"After the last number, navigate back to the first."})
        right=right+106
    end
    local caption=U.Label(frame,detail,12,0,width-right-16,"GameFontHighlight")
    local footer=math.max(caption:GetStringHeight(),button:GetHeight())+18
    caption:ClearAllPoints();caption:SetPoint("LEFT",frame,"BOTTOMLEFT",12,footer/2)
    local panel=U.LocationMap(frame,points[1].map,width-20,height-inset-footer,nil,route.bounds,true)
    panel:ClearAllPoints();panel:SetPoint("TOPLEFT",10,-inset)
    drawGathering(panel,route,current)
    return panel
end
local function gatheringAreas(step,key,guide)
    local fishing=guide.id==356
    local here,x,y=ns.API.Position()
    local _,rank,cap=R.ProfessionSkill(guide.id)
    local zones=G.Areas(step,guide.id,nil,here,x,y,rank)
    if #zones==0 then M.Line("This step has no mapped locations for your character.");return end
    local top,height=M.y,math.max(180,M.scroll:GetHeight()+M.y-16)
    local width=math.min(370,math.floor(M.width*.35))
    local left=ns.Connected.Pane(M.body,width,height,8,top,"professionLocations")
    local area
    ns.Connected.Read(left,function()
        M.Line(fishing and "Fishing waters" or "Gathering areas","GameFontNormalLarge"):SetTextColor(unpack(haveColor))
        -- Persist deliberate selections only. The automatic suggestion can
        -- change when skills, location, travel options or terrain change.
        local function choose(rows,field,caption)
            local choices,selected={},1
            for i,r in ipairs(rows) do
                choices[i]={value=i,label=r.label or r.name}
                if (r.id or r.name)==M[field] then selected=i end
            end
            if #rows==1 then M.Line(choices[1].label,"GameFontNormal")
            else
                local pick=U.Cycle(M.body,choices,selected,math.min(310,M.width-24),function(i)
                    M[field]=rows[i].id or rows[i].name;M.Render()
                end,caption.." - ")
                pick.choiceTitle=caption
                pick:SetPoint("TOPLEFT",10,M.y);M.y=M.y-pick:GetHeight()-8
            end
            return rows[selected]
        end
        local zone=choose(zones,key.."Zone","Zone")
        local row=choose(zone.areas,key..zone.name,"Spot")
        area=row.data
        if M[key.."Zone"] or M[key..zone.name] then
            local reset=U.Button(M.body,"Use recommendation",180,function()
                M[key.."Zone"]=nil
                for _,z in ipairs(zones) do M[key..z.name]=nil end
                M.Render()
            end)
            reset:SetPoint("TOPLEFT",10,M.y);M.y=M.y-reset:GetHeight()-8
        end
        if row.walk and row.walk.blocked then M.Line("No walk found. Try another spot.","GameFontNormal")
        elseif row.walk and row.walk.index then M.Line("Nearest walk - point "..row.walk.index,"GameFontNormal")
        elseif row.distance then M.Line(string.format("Nearest point - %.0f yd straight line",row.distance),"GameFontHighlightSmall")
        elseif zone.travel then M.Line(zone.travel.title,"GameFontNormal")
        elseif zone.exit then M.Line(zone.exit.label or "Nearby crossing to "..zone.name,"GameFontNormal")
        elseif here and here~=zone.map then M.Line("Check travel before leaving. No direct connection found.","GameFontHighlightSmall") end
        if area.beasts then
            local low,high=area.beasts:match("^(%d+)%-(%d+)$")
            M.Line("Local beasts - level "..(low and low==high and low or area.beasts),"GameFontNormal"):SetTextColor(unpack(needColor))
        end
        if area.skill then M.Line("Suggested Fishing skill "..area.skill,"GameFontNormal") end
        if area.nodes then M.Line(row.resources) end
        if row.skillLow then M.Line("Listed nodes exceed your base skill.","GameFontNormal") end
        if rank and cap and rank>=cap and cap<300 then M.Line("Train the next rank to advance.","GameFontNormal") end
        M.Line("Suggested character level "..area.level,"GameFontHighlightSmall")
        for _,note in ipairs(step.notes) do M.Line(note,"GameFontHighlightSmall") end
        if not fishing then M.Line("Follow numbers in order. Gold lines mark clear walks. Right-click the arrow to pause.","GameFontHighlightSmall") end
        M.Line("Polestar Forever - "..(fishing and "fishing spots" or "suggested route"),"GameFontHighlightSmall")
    end,key)
    local panel=gatheringMap(guide,area,top,width+16,M.width-width-24,height)
    if panel and not panel.terrainAvailable then
        U.Label(panel,"Route sketch",12,-7,135,"GameFontHighlightSmall")
    end
    M.y=top-height-8
end

local function gatheringGuide(guide,bands,start,record)
    local key="gatheringBand"..guide.id
    record.gatheringStart=record.gatheringStart or {}
    local startChanged=record.gatheringStart[guide.id]~=start
    if startChanged then
        for index,band in ipairs(bands) do
            if start<band.last or index==#bands then M[key]=index;break end
        end
        record.gatheringStart[guide.id]=start
    end
    local choices={}
    for i,band in ipairs(bands) do choices[i]={value=i,label=band.first.."-"..band.last} end
    local band=bands[M[key] or 1]
    local range=U.Cycle(M.body,choices,M[key] or 1,194,function(value)
        M[key]=value
        record.showGatheringSetup=nil
        M.Render()
    end,"Skill ")
    range:SetPoint("TOPLEFT",8,M.y)
    local activities,options,setup={},{},{}
    for _,step in ipairs(band.steps) do
        if #step.areas>0 then
            activities[#activities+1]=step
            options[#options+1]={value=#activities,label=step.title}
        else setup[#setup+1]=step end
    end
    key=key..":"..band.first
    local stepKey=key.."Step"
    if startChanged or not M[stepKey] then
        for index,step in ipairs(activities) do
            if not step.target or start<step.target or index==#activities then M[stepKey]=index;break end
        end
    end
    local showSetup=#activities==0 or #setup>0 and record.showGatheringSetup==guide.id
    local h=range:GetHeight()
    if #activities>0 then
        local activity=U.Cycle(M.body,options,M[stepKey],M.width-436,function(index)
            M[stepKey]=index;record.showGatheringSetup=nil;M.Render()
        end)
        activity:SetPoint("TOPLEFT",212,M.y)
        h=math.max(h,activity:GetHeight())
    end
    local toggle=U.Button(M.body,showSetup and "Show route" or "Training and setup",206,function()
        record.showGatheringSetup=not showSetup and guide.id or nil;M.Render()
    end)
    toggle:SetPoint("TOPRIGHT",-8,M.y)
    toggle:SetEnabled(#setup>0 and #activities>0)
    M.y=M.y-math.max(h,toggle:GetHeight())-8
    if showSetup then
        local height=math.max(180,M.scroll:GetHeight()+M.y-16)
        local pane=ns.Connected.Pane(M.body,M.width-16,height,8,M.y,"gatheringSetup")
        ns.Connected.Read(pane,function()
            M.Heading(guide.name.." training and setup")
            for i,step in ipairs(setup) do
                M.Line(i..". "..step.title,"GameFontNormal")
                for _,note in ipairs(step.notes) do M.Line(note,"GameFontHighlightSmall") end
            end
        end,key)
        M.y=M.y-height-8
    else
        local activity=activities[M[stepKey]]
        gatheringAreas(activity,key..":"..activity.title,guide)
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
        local clickable=onSelect and (values.step or values.prepareSpell)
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
                local price,problem,_,time=ns.Market.Quote({itemID=values.item})
                local vendor=ns.Market.Vendor(values.item,values.shortage)
                GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
                GameTooltip:SetText(values[1])
                GameTooltip:AddLine(vendor or "No vendor visit recorded",.86,.81,.67,true)
                local age=time and math.max(0,math.floor((ns.Safe(GetServerTime(),time)-time)/60))
                local when=age and (age<1 and " - just now" or " - "..age.."m ago") or ""
                GameTooltip:AddLine("AH - "..(price and ns.Gold.Format(math.ceil(price)).." each" or problem)..when,.72,.85,1,true)
                if values.shortage and values.shortage>1 and ns.Market.PurchaseCost then
                    local total,why=ns.Market.PurchaseCost({itemID=values.item},nil,values.shortage)
                    GameTooltip:AddLine(total and ((why and "Est. " or "")..ns.Gold.Format(total).." for "..values.shortage)
                        or why,.98,.83,.55,true)
                end
                GameTooltip:Show()
            end)
            row:SetScript("OnLeave",function() GameTooltip:Hide() end)
            row:SetScript("OnClick",function() M.OpenReagentUses(tostring(values.item)) end)
        elseif clickable then
            if not row.hover then
                row.hover=row:CreateTexture(nil,"HIGHLIGHT")
                row.hover:SetAllPoints()
                row.hover:SetColorTexture(.85,.68,.41,.16)
            end
            row:SetScript("OnClick",function()
                if values.prepareSpell then M.OpenTrackedRecipe(values.prepareSpell) else onSelect(values) end
            end)
        end
        M.y=M.y-height-1
    end
    local headings={}
    for index,column in ipairs(columns) do headings[index]=column[1] end
    render(headings,true,0)
    for index,row in ipairs(rows) do render(row,false,index) end
end

local function publishedPlan(rows,start,record,profession,current,cap)
    local steps,teachingItems={},{}
    local reached=rows[#rows].last
    for _,step in ipairs(rows) do
        if start<step.last or step.task=="prepare" and start==step.first then
            local first=math.max(start,step.first)
            local range=first.."-"..step.last
            if step.task=="prepare" then
                steps[#steps+1]={tostring(step.first),R.RecipeName(step.spell),step.crafts,"Prepare if needed",prepareSpell=step.spell}
            elseif step.task=="disenchant" then
                steps[#steps+1]={range,"Disenchant uncommon or better gear","-","Keep recovered materials"}
            elseif step.task=="mine" then
                steps[#steps+1]={range,"Mine deposits","-","See Gather ore for locations"}
            else
                local row=R.CraftStep(step,profession,start,current,cap)
                row[1],row[2],row[3]=row.eligible and (row.first.."-"..row.last) or range,R.RecipeName(step.spell),row.crafts or "-"
                row[4]=row.eligible and (row.single and "Craft once" or (step.prepare or step.keep) and "Learned - save extras" or "Learned") or row.why or row.basis
                if not row.learned and step.teaching then teachingItems[step.teaching]=true end
                steps[#steps+1]=row
            end
        end
    end
    local shopping=R.Shopping(steps)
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
    local _,current,cap=R.ProfessionSkill(guide.id)
    local start=record.start and record.start[guide.id] or current or 1
    start=math.min(300,math.max(1,math.floor(start)))
    local banner=U.New("Frame",M.body,nil,"professionGuideBanner")
    banner:SetPoint("TOPLEFT",8,M.y)
    local bannerHeight=math.max(58,50*(ns.db.settings.textScale or 1))
    banner:SetSize(M.width-16,bannerHeight)
    local accent=professionBanner(banner,guide)
    local title=U.Label(banner,guide.name,65,-9,M.width-90,"GameFontNormalLarge")
    title:SetTextColor(unpack(accent))
    U.Label(banner,current and ("Skill "..current..(cap and " / "..cap or "")) or "Leveling guide 1-300",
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
    local skill=U.Label(banner,record.start and record.start[guide.id] and "Preview" or "Start skill",math.floor(M.width*.38),0,104,"GameFontNormal")
    skill:ClearAllPoints();skill:SetPoint("RIGHT",pages,"LEFT",-116,0)
    local field=U.Edit(M.body,70,tostring(start),function(value)
        local rank=tonumber(value)
        if value=="" or rank==current then
            if record.start then record.start[guide.id]=nil end
            record.selectedStep=nil
        elseif rank and rank>=1 and rank<=300 and rank==math.floor(rank) then
            record.start=record.start or {}
            record.start[guide.id]=rank
            record.selectedStep=nil
        end
        M.Render()
    end)
    field:SetPoint("LEFT",skill,"RIGHT",5,0)
    U.Tooltip(field,"Starting skill",{"Enter a rank from 1 to 300 to preview another range. Clear the field and press Enter to follow live skill."})
    -- Skill control shares the profession header.
    if gathering then
        if not recipes then return gatheringGuide(guide,gathering,start,record) end
        local method=M.Choose({{name="Gather ore"},{name="Smelt ore"}},"miningLevelingMethod","Mining route",function(row) return row.name end)
        if method==1 then return gatheringGuide(guide,gathering,start,record) end
    end
    if start==300 then M.Line("Skill 300 reached in this plan.");return end
    local steps,shopping,reached=publishedPlan(recipes,start,record,guide.name,current,cap)
    local key=guide.id..":"..start..":"..tostring(recipes)
    local selected
    if record.stepKey==key then
        for _,row in ipairs(steps) do
            if row.step and row.step==record.selectedStep then selected=row;break end
        end
    end
    local items={}
    record.plan.review=selected or steps[1]
    record.plan.visible=selected and selected.materials or shopping
    for id,quantity in pairs(record.plan.visible) do
        local info=ns.API.Item(id)
        items[#items+1]={id=id,name=R.MaterialName(id,info),quantity=quantity}
    end
    local carried,unknown={},{}
    for _,item in ipairs(ns.State.bags) do
        if item.id then
            if not item.countKnown or type(item.count)~="number" then unknown[item.id]=true end
            carried[item.id]=(carried[item.id] or 0)+(type(item.count)=="number" and item.count or 0)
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
        M.Heading(ns.Data.distributionProfile and guide.id~=186 and "Polestar leveling steps" or "Leveling steps"):SetTextColor(unpack(skillColor))
        if #steps>0 then
            M.Line(ns.Data.distributionProfile and "Shopping uses verified recipes. Check skill after each craft when the range is unknown." or "Estimated crafts. Select a recipe to check skill gains and materials.","GameFontHighlightSmall")
            professionTable({{"Skill",.16,false,skillColor},{"Recipe or action",.39},{"Crafts ~",.13,true,needColor},{"Access",.32,false,sourceColor}},steps,
                function(row)
                    record.stepKey=key
                    record.selectedStep=row.step
                    M.Render()
                end,selected)
        end
        if guide.id==186 then M.Line("From 185 onward, switch to Gather ore to finish Mining 300.") end
        if guide.id==185 then
            M.Line("Clamlette Surprise - 12 Giant Eggs, 10 Zesty Clam Meat, 20 Alterac Swiss.","GameFontHighlightSmall")
        end
    end,key)
    C.Read(materialsPane,function()
        if selected then
            M.Action("Back to shopping list",function() record.selectedStep=nil;M.Render() end,180)
            M.Heading(selected[2])
            recipeAction(selected.step.spell,guide.name,selected[2])
            M.Line(selected.eligible and selected.why or "Excluded from shopping - "..(selected.why or selected.basis),"GameFontNormalSmall")
            M.Line("Plan "..selected[1]..(selected.crafts and " - about "..selected.crafts.." crafts" or "").." - "..selected.basis,"GameFontHighlightSmall")
            M.Line("Recipe source","GameFontNormal")
            local step=selected.step
            local required,_,problem=R.RequiredRank(step.spell,guide.name)
            M.Line(problem or required and ("Requires "..guide.name.." "..required) or R.TrainerLine(step.spell,guide.name),"GameFontHighlightSmall")
            M.Line(R.Difficulty(step.spell,guide.name) or "Difficulty thresholds unavailable","GameFontHighlightSmall")
            for _,line in ipairs(R.AutomaticRanks(step.spell,guide.name)) do M.Line(line,"GameFontHighlightSmall") end
            local location=factionLocation(ns.Data.professionRecipeLocations[step.spell])
            local reference,line=R.RecipeReference(step.spell,guide.name)
            M.Line(selected.learned and "Learned" or line or step.learned or "Source unverified","GameFontHighlightSmall")
            if step.teaching then
                local teachingItems=ns.Data.recipeTeachingItems
                for _,entry in ipairs(teachingItems and teachingItems.spells[step.spell] or {}) do
                    if entry[1]==step.teaching and entry[3] and entry[3]>0 then
                        M.Line((ns.Forever.BuildMatches(teachingItems) and "Requires " or "Earlier requirement - ")..guide.name.." "..entry[3],"GameFontHighlightSmall")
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
                    M.Line(trainer.name.." - Skill "..trainer.rank..(ns.Forever.BuildMatches(trainer) and "" or " (earlier build)"),"GameFontHighlightSmall")
                end
                if #trainers==0 then M.Line("Check your profession trainer for this recipe.","GameFontHighlightSmall") end
            end
            M.Heading("Materials for this step"):SetTextColor(unpack(haveColor))
        else
            M.Heading(start<reached and ("Shopping list - "..start.."-"..reached) or "Shopping list"):SetTextColor(unpack(haveColor))
            M.Line("Estimated batches for learned, skill-gaining recipes. Unverified steps are excluded.","GameFontHighlightSmall")
        end
        if #materials==0 then M.Line(selected and "No verified ingredients." or "Select a step to check access and see its materials.");return end
        local needs={}
        for _,item in ipairs(items) do
            if not unknown[item.id] and item.quantity>(carried[item.id] or 0) then needs[item.id]=item.quantity-(carried[item.id] or 0) end
        end
        if next(needs) and (not selected or selected.eligible) then
            local cost,missing,estimate=ns.Market.MaterialCost(needs)
            M.Action("Save missing mats to AH list",function()
                if not R.ShoppingCurrent(guide,selected and {selected} or steps,start,needs) then
                    ns.Message("Check your current recipes and bag counts. No changes saved.")
                    if ns.State.QueueRefresh then ns.State.QueueRefresh("inventory") end
                    M.Render();return
                end
                for id,n in pairs(needs) do ns.Auction.Save({itemID=id,itemLevel=0,itemSuffix=0,battlePetSpeciesID=0},nil,n) end
                ns.Message("Saved known shortages to your shopping list.")
            end,225)
            if M.OpenAuctionShopping then M.Action("View shopping list",M.OpenAuctionShopping,184) end
            M.Line(cost and (estimate and "Known shortages at recent full-search lows - about " or "Shortages at listed quantities - ")..ns.Gold.Format(math.ceil(cost))
                or (missing==1 and "One material needs a fresh full search." or missing.." materials need fresh full searches."),"GameFontHighlightSmall")
        end
        if selected and selected.eligible then
            local profit=R.CraftMargin(selected)
            if profit then M.Line("Estimated batch before fees - "..(profit<0 and "loss " or "margin ")..ns.Gold.Format(math.ceil(math.abs(profit))),"GameFontHighlightSmall") end
        end
        professionTable({{"Material",.54},{"Total",.14,true,skillColor},{"In bags",.17,true,haveColor},{"Need",.15,true,needColor}},materials)
        if not selected then M.Line("Estimates exclude trivial recipes, unresolved choices and unverified quantities.","GameFontHighlightSmall") end
    end,key..":"..tostring(selected and selected.step))
    M.y=top-height-8
end

local function trainerDetails(spell,profession,reagentRecord,awaiting)
    local rows=R.TrainerRanks(spell,profession)
    M.Line(R.TrainerLine(spell,profession,rows),"GameFontNormal")
    if rows.altConflict then
        M.Line("Earlier visits by other characters disagree. Recheck the trainer offer.","GameFontHighlightSmall")
    end
    local trainers=R.TrainerLocations(rows)
    if #trainers==0 and #rows>0 then M.Line("Trainer location unverified for your faction.","GameFontHighlightSmall") end
    local selected=M.Choose(trainers,"requirementTrainer","Trainer",function(row)
        return row.name.." - Skill "..row.rank
    end,#trainers>2)
    if selected then
        local row=trainers[selected]
        M.Line(row.name.." - Profession skill "..row.rank..(type(row.level)=="number" and row.level>0 and " - Character level "..row.level or ""))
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
            if awaiting and not (item and item.link) then awaiting[reference.item]=true end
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
            if awaiting and not (item and item.link) then awaiting[row.id]=true end
            if reagentRecord then reagentRecord.teachingItemID=row.id end
            M.Line(item and (item.link or item.name) or "Item #"..row.id,"GameFontNormal")
            M.Line(row.name.." "..row.rank.." to use this item · Your rank "..(row.current or "unavailable"))
            M.Line("Client build "..row.build.." · Acquisition and additional restrictions may vary.","GameFontHighlightSmall")
        end
    end
    for _,line in ipairs(R.RecipeSkillLines(spell,profession)) do M.Line(line,"GameFontHighlightSmall") end
end

local function resetSelection(key)
    M[key],M[key.."Identity"]=nil,nil
end
local function professionFilters(record,index,recipes)
    local function reset()
        record.itemID,record.spell,record.reveal=nil,nil,true
        resetSelection("requirementReagent")
        resetSelection("requirementReagentProfession")
        resetSelection("requirementReagentRecipe")
        M.Render()
    end
    local field=U.Edit(M.body,M.width-150,record.query or "",function(text)
        record.query=text:match("^%s*(.-)%s*$")
        reset()
    end)
    field:SetPoint("TOPLEFT",8,M.y)
    U.Placeholder(field,recipes and "Find a recipe by name or spell ID" or "Find a material by name, item ID or link")
    local clear=U.Button(M.body,"Clear filters",112,function()
        record.query,record.scope,record.knowledge,record.filterProfession="",nil,nil,nil
        record.minSkill,record.maxSkill,record.range=nil,nil,nil
        reset()
    end)
    clear:SetPoint("TOPRIGHT",-8,M.y)
    M.y=M.y-math.max(32,clear:GetHeight()+6)
    local width=recipes and math.floor((M.width-24)/2) or math.floor((M.width-40)/4)
    local height=0
    local function filter(column,key,options)
        local button,menu,caption=nil,{},options[1][2]
        for _,entry in ipairs(options) do
            local choice,label,low,high=unpack(entry)
            if record[key]==choice then caption=label end
            menu[#menu+1]={label,function()
                record[key]=choice
                if key=="range" then record.minSkill,record.maxSkill=low,high end
                reset()
            end}
        end
        button=U.Button(M.body,caption.."  v",width,function() ns.QuestWorkspace.Menu(button,menu) end,"materialFilter")
        button:SetPoint("TOPLEFT",8+(width+8)*(column-1),M.y)
        height=math.max(height,button:GetHeight())
        if key=="range" and button.SetScript then
            U.Tooltip(button,"Profession skill",{"Uses documented minimums from Forever build "..(index.catalogBuild or "unknown")..". All skills includes recipes with no recorded minimum."})
        end
    end
    if recipes then
        filter(1,"scope",{{"all","All recipes"},{"known","Learned recipes"},{"tracked","Tracked recipes"}})
    else
        filter(1,"scope",{{"all","All materials"},{"bags","In my bags"},{"mine","My professions"},{"other","Other items in bags"}})
    end
    local options,added={},{}
    for _,line in pairs(index.skills) do
        local name=line.profession
        if name and not added[name] then added[name]=true;options[#options+1]={name,name} end
    end
    table.sort(options,function(a,b) return a[1]<b[1] end)
    table.insert(options,1,{"any","All professions"})
    filter(2,"filterProfession",options)
    if not recipes then
        filter(3,"knowledge",{{"all","All recipes"},{"known","Known recipes"},{"unknown","Unlearned recipes"}})
        filter(4,"range",{{"all","All skills"},{"a","Skill 1-75",1,75},{"b","Skill 76-150",76,150},
            {"c","Skill 151-225",151,225},{"d","Skill 226-300",226,300}})
    end
    M.y=M.y-height-8
end
local function chooseUse(record,row)
    local show=record.includeReferences~=false
    local uses,hidden,origin={},0,row.origins
    local confirmed=R.ReagentUses(row.id,false)
    for name,spells in pairs(row.uses) do
        for _,spell in ipairs(spells) do
            local reference=true
            for _,known in ipairs(confirmed and confirmed[name] or {}) do if known==spell then reference=false;break end end
            if reference then hidden=hidden+1 end
            if show or not reference then
                uses[name]=uses[name] or {}
                table.insert(uses[name],spell)
            end
        end
    end
    if not next(uses) then uses=nil end
    if hidden>0 then
        M.Action(show and "Hide references" or "Show references ("..hidden..")",function()
            record.includeReferences=not show
            resetSelection("requirementReagentProfession");resetSelection("requirementReagentRecipe")
            M.Render()
        end,204)
    end
    if not uses then
        M.Line(hidden>0 and "Only references are available for this reagent."
            or "No uses found yet. Open your profession to read its recipes.")
        return
    end
    local professions={}
    for name,spells in pairs(uses) do
        local priority=math.huge
        for _,spell in ipairs(spells) do priority=math.min(priority,R.MaterialPriority(origin[name][spell])) end
        professions[#professions+1]={name=name,spells=spells,priority=priority}
    end
    local function bySource(a,b)
        if a.priority~=b.priority then return a.priority<b.priority end
        if a.name~=b.name then return a.name<b.name end
        return a.id and a.id<b.id or false
    end
    table.sort(professions,bySource)
    local p=M.Choose(professions,"requirementReagentProfession","Profession",function(row)
        return row.name.." ("..#row.spells..")"
    end,#professions>3)
    if not p then return end
    local profession=professions[p]
    if record.profession~=profession.name then resetSelection("requirementReagentRecipe") end
    record.profession=profession.name
    local recipes={}
    for _,spell in ipairs(profession.spells) do
        local source=origin[profession.name][spell]
        recipes[#recipes+1]={id=spell,name=R.RecipeName(spell),status=source,priority=R.MaterialPriority(source)}
    end
    table.sort(recipes,bySource)
    local choice=M.Choose(recipes,"requirementReagentRecipe","Recipes",function(row)
        return row.name.." - "..R.MaterialSource(row.status,false)
    end,#recipes==1)
    return choice and recipes[choice],profession.name
end
local function reagentLookup(record)
    local index=ns.Data.reagentRecipeIndex
    if not index then M.Line("Recipe data is unavailable.");return end
    professionFilters(record,index)
    local C=ns.Connected
    local rows=R.MaterialBrowser(record)
    local selected=rows[1]
    for _,row in ipairs(rows) do if row.id==record.itemID then selected=row;break end end
    local id=selected and selected.id
    if id~=record.itemID then
        record.itemID,record.spell,record.reveal=id,nil,true
        resetSelection("requirementReagentProfession")
        resetSelection("requirementReagentRecipe")
    end
    record.outputID,record.teachingItemID=nil,nil
    if not id then
        M.Heading("No matching materials")
        M.Line((record.knowledge=="known" or record.knowledge=="unknown")
            and "Open your own profession to check learned recipes, or choose All recipes to browse the catalog."
            or "Clear filters to see all materials, including items outside your bags.")
        return
    end
    local top=M.y
    local height=math.max(180,M.scroll:GetHeight()+top-15)
    local width=math.floor((M.width-26)*.4)
    local left=C.Pane(M.body,width,height,8,top,"professionReagentList")
    local right=C.Pane(M.body,M.width-width-26,height,width+18,top,"professionReagentDetails")
    local function selectMaterial(value)
        record.itemID,record.spell=value,nil
        resetSelection("requirementReagentProfession")
        resetSelection("requirementReagentRecipe")
        M.Render()
    end
    record.visible={}
    if left.content and left.scroll then
        left.materialLoads=record.visible
        C.ScrollJournalList(left,rows,id,selectMaterial,record.reveal)
        record.reveal=false
    else
        M.Choose(rows,"requirementReagent","Materials",function(row) return row.label end,true)
    end
    C.Read(right,function()
        local info=ns.API.Item(id)
        M.Heading(info and info.link or R.MaterialName(id,info)):SetTextColor(unpack(haveColor))
        M.Line(selected.kind.."  -  "..selected.count.." in bags"..(selected.total>0 and "  -  "..selected.total.." reagent uses" or ""),"GameFontHighlightSmall")
        local vendor=ns.Market.Vendor(id)
        if vendor then M.Line(vendor,"GameFontHighlightSmall") end
        local price,issue,_,stamp=ns.Market.Quote({itemID=id},info and info.link)
        if price then
            M.Line("Auction unit price  "..ns.Gold.Format(math.ceil(price))..(stamp and " / "..ns.Market.Age(stamp) or ""),"GameFontHighlightSmall")
        elseif issue then M.Line("Auction  /  "..issue,"GameFontHighlightSmall") end
        local function auctions()
            if M.OpenAuctionItem then M.Action("Check auctions",function() M.OpenAuctionItem(tostring(id)) end,172) end
        end
        if selected.toolRecipes then
            M.Line("Tool listed on Forever build "..index.catalogBuild.." - separate from consumed ingredients.","GameFontHighlightSmall")
            local toolChoices={}
            for _,spell in ipairs(selected.toolRecipes) do toolChoices[#toolChoices+1]={id=spell} end
            local choice=M.Choose(toolChoices,"requirementToolRecipe","Tool recipes",function(row)
                return R.RecipeName(row.id)
            end,true)
            if selected.total>0 and choice then
                M.Action("View tool recipe",function() M.OpenTrackedRecipe(selected.toolRecipes[choice]) end,166)
            elseif selected.total==0 then
                auctions()
                record.spell=nil
                local tool=choice and index.craftNotes[selected.toolRecipes[choice]]
                if tool then
                    local spell=selected.toolRecipes[choice]
                    local line=index.skills[index.catalogSkills[spell]]
                    recipeAction(spell,line and line.profession,R.RecipeName(spell))
                    M.Line("Tools  "..tool.tools)
                    local list={}
                    for item,n in pairs(tool.ingredients) do
                        record.visible[item]=true
                        list[#list+1]=R.MaterialName(item,ns.API.Item(item)).." x"..n
                    end
                    table.sort(list);M.Line("Ingredients  "..table.concat(list,", "))
                end
                return
            end
        end
        local recipe,profession=chooseUse(record,selected)
        auctions()
        if not recipe then
            record.spell=nil
            M.Line("Open your profession to check learned recipes. References are available without opening it.","GameFontHighlightSmall")
            return
        end
        if record.spell~=recipe.id then
            record.spell=recipe.id
            resetSelection("requirementTrainer");resetSelection("requirementTeachingItem")
        end
        local details=R.ReagentDetails(recipe.id,id,profession)
        M.Heading(recipe.name)
        recipeAction(recipe.id,profession,recipe.name)
        if details.absent then
            M.Line("Unverified - your current recipe does not list this material.","GameFontNormal")
        elseif recipe.status=="Reference" then
            M.Line("Unverified - the reference and live recipe disagree.","GameFontNormal")
        elseif recipe.status=="Quest craft" then
            M.Line("Taldramir quest craft - requires "..profession.." 300 and quest progress.","GameFontHighlightSmall")
        elseif recipe.status=="Unconfirmed" then
            M.Line("Recipe listed in Forever. How to learn it is unknown.","GameFontHighlightSmall")
        elseif recipe.status=="Guide" or recipe.status=="Catalog" then
            local catalog=index.catalogBuild and ("Earlier Forever catalog - build "..index.catalogBuild) or "Forever catalog reference"
            M.Line(recipe.status=="Guide" and "Polestar Forever guide" or catalog,"GameFontHighlightSmall")
        elseif recipe.status=="Client recipe" then
            M.Line("Listed in a client recipe slot.","GameFontHighlightSmall")
        end
        M.Line(details.learned and "Known by this character" or details.learned==false and "Not learned" or "Learning status unconfirmed")
        if details.outputUnverified then
            M.Line("Recipe identity or output unconfirmed. Check the live recipe.","GameFontHighlightSmall")
        elseif details.output then
            record.outputID=details.output
            local product=ns.API.Item(details.output)
            M.Line("Creates "..(product and (product.link or product.name) or "item #"..details.output))
        end
        for _,use in ipairs(details.uses) do
            local slot=use.required==false and "Optional" or use.required==true and "Required slot" or "Recipe slot"
            if use.alternatives then slot=slot.." - Choose one" end
            M.Line(slot.." - "..(use.quantity and use.quantity.." per craft" or use.variable and "Variable quantity" or "Quantity unconfirmed"))
        end
        if #details.uses==0 and not details.absent and not details.outputUnverified then
            local amounts=index.amounts and index.amounts[id] and index.amounts[id][recipe.id]
            if amounts and index.build then M.Line("Build "..index.build.." lists x"..table.concat(amounts," / x")..". Check current quantities.")
            else M.Line("Open your profession to check the quantity and slot.","GameFontHighlightSmall") end
        end
        local notes=index.craftNotes and index.craftNotes[recipe.id]
        local function itemName(itemID)
            record.visible[itemID]=true
            local item=ns.API.Item(itemID)
            return item and item.link or R.MaterialName(itemID,item)
        end
        local ingredients={}
        if details.ingredients and not details.absent and not details.outputUnverified then
            for ingredient,slots in pairs(details.ingredients) do
                if ingredient~=id then
                    for _,slot in ipairs(slots) do
                        local tag=slot.required==false and " (optional)" or ""
                        if slot.alternatives then tag=tag.." (choice)" end
                        ingredients[#ingredients+1]=itemName(ingredient).." x"..(slot.quantity or "?")..tag
                    end
                end
            end
        elseif notes and not details.absent and not details.outputUnverified and recipe.status~="Reference"
            and not details.output and notes.ingredients[id] then
            M.Line("Earlier Forever recipe - build "..index.catalogBuild..". Check quantities in game.","GameFontHighlightSmall")
            if notes.product then
                record.outputID=notes.product
                M.Line("Creates "..itemName(notes.product))
            end
            if notes.tools then M.Line("Tools  "..notes.tools) end
            if notes.trainer then M.Line("Seen at a Forever trainer on build "..index.catalogBuild,"GameFontHighlightSmall") end
            if notes.skill then
                M.Line(profession.." "..notes.skill..(notes.gray and ("  -  Yellow "..notes.yellow..", green "..notes.green..", gray "..notes.gray) or ""))
            end
            if not notes.skill and notes.gray then
                M.Line(profession.."  -  Yellow "..notes.yellow..", green "..notes.green..", gray "..notes.gray)
            end
            if notes.teaching then M.Line("Recipe item  "..itemName(notes.teaching)) end
            for ingredient,amount in pairs(notes.ingredients) do
                ingredients[#ingredients+1]=itemName(ingredient).." x"..amount
            end
        end
        if #ingredients>0 then
            table.sort(ingredients)
            M.Line((details.ingredients and "Other ingredients  " or "Ingredients  ")..table.concat(ingredients,", "),"GameFontHighlightSmall")
        end
        trainerDetails(recipe.id,profession,record)
    end,tostring(id)..":"..tostring(M.requirementReagentProfession)..":"..tostring(M.requirementReagentRecipe))
    M.y=top-height-8
end

-- The scanner already reads the character's professions in batches. Merge its
-- snapshot with the published index, including pins from unopened professions.
-- Only the selected recipe needs a fresh schematic.
local recipeCache
local function recipeRows(index)
    local scanned=R.ScannedRecipes()
    if recipeCache and recipeCache.scanned==scanned then return recipeCache.rows end
    local rows,added={},{}
    local function add(id,pin)
        local recraft=pin and pin.recraft
        local key=recipeKey(id,recraft)
        if added[key] or not pin and index.excluded[id] then return end
        added[key]=true
        local live=scanned[id]
        local skill=live and live.skill or index.guideSkills[id] or index.catalogSkills[id]
        local profession=index.skills[skill] and index.skills[skill].profession or pin and pin.profession
        local name=live and live.name or pin and pin.name or index.names[id] or R.RecipeName(id)
        local learned=live and live.learned
        if learned==nil and pin then learned=pin.learned end
        local status=learned and "Learned" or learned==false and "Unlearned"
            or (live or pin and pin.native) and "Client recipe" or "Reference"
        local art=professionArt[skill]
        rows[#rows+1]={id=id,value=key,label=recraft and name.." (recraft)" or name,name=name,
            icon=pin and pin.icon or "Interface\\Icons\\"..(art and art[1] or "INV_Misc_Book_09"),
            profession=profession,learned=learned==true,tracked=pin~=nil,recraft=recraft,
            subtitle=(profession or "Profession unknown").."  /  "..status..(pin and "  /  Tracked" or "")}
    end
    for _,pin in ipairs(ns.RecipeTracking.Rows()) do add(pin.id,pin) end
    for id in pairs(scanned) do add(id) end
    for id in pairs(index.names) do add(id) end
    table.sort(rows,function(a,b)
        if a.learned~=b.learned then return a.learned end
        if a.label~=b.label then return a.label<b.label end
        return a.id<b.id
    end)
    recipeCache={scanned=scanned,rows=rows}
    return rows
end
local function recipeLookup(record)
    local index,C=ns.Data.reagentRecipeIndex,ns.Connected
    professionFilters(record,index,true)
    local rows,selected={}
    local query=(record.query or ""):lower()
    local spell=tonumber(query)
    for _,row in ipairs(recipeRows(index)) do
        if (not record.filterProfession or record.filterProfession=="any" or row.profession==record.filterProfession)
            and (record.scope~="known" or row.learned) and (record.scope~="tracked" or row.tracked)
            and (query=="" or row.id==spell or row.label:lower():find(query,1,true)) then
            rows[#rows+1]=row
            if row.value==record.spell then selected=row end
        end
    end
    record.visible,record.teachingItemID={},nil
    if #rows==0 then
        M.Heading("No matching recipes")
        M.Line(record.scope=="tracked" and "Clear filters, select a recipe and choose Track recipe."
            or "Clear filters or open your own profession to load its learned recipes.")
        return
    end
    selected=selected or rows[1]
    if record.spell~=selected.value then record.spell,record.reveal=selected.value,true end
    local top=M.y
    local height=math.max(180,M.scroll:GetHeight()+top-15)
    local width=math.floor((M.width-26)*.4)
    local left=C.Pane(M.body,width,height,8,top,"professionReagentList")
    local right=C.Pane(M.body,M.width-width-26,height,width+18,top,"professionReagentDetails")
    C.ScrollJournalList(left,rows,selected.value,function(value)
        record.spell=value
        resetSelection("requirementTrainer");resetSelection("requirementTeachingItem")
        M.Render()
    end,record.reveal)
    record.reveal=false
    C.Read(right,function()
        local id=selected.id
        M.Heading(selected.label)
        M.Line(selected.subtitle.."  /  #"..id,"GameFontHighlightSmall")
        recipeAction(id,selected.profession,selected.name,selected.recraft)
        local preview=ns.RecipeTracking.Preview(id,{name=selected.name,profession=selected.profession,recraft=selected.recraft})
        if preview then
            if preview.note then M.Line(preview.note,"GameFontNormal") end
            if #preview.materials>0 then M.Heading("Materials per craft") end
            for _,item in ipairs(preview.materials) do
                local itemID=item.id
                record.visible[itemID]=true
                M.ItemCard(item,(item.have or "?").." in bags  /  "..(item.need or "?").." needed",
                    "View material",function() M.OpenReagentUses(tostring(itemID)) end)
            end
        end
        if selected.profession and not selected.recraft then trainerDetails(id,selected.profession,record) end
    end,"recipe:"..selected.value)
    M.y=top-height-8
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
    G.preview=nil
    local page=M.professionPage or "leveling"
    local height,x=0,8
    for _,entry in ipairs({{"leveling","Leveling guides",156},{"reagents","Crafting Materials",185},{"recipes","Recipes",104}}) do
        local value=entry[1]
        local tab=U.Button(M.body,entry[2],entry[3],function()
            if M.professionPage~=value then
                if value=="recipes" and M.recipeBrowser then M.recipeBrowser.reveal=true end
                if value=="reagents" and M.reagentRecord then M.reagentRecord.reveal=true end
            end
            M.professionPage=value;M.Render()
        end,"professionSubtab")
        tab:SetPoint("TOPLEFT",x,M.y)
        x=x+entry[3]+8
        if page==value then tab:LockHighlight() end
        height=math.max(height,tab:GetHeight())
    end
    -- The active detour remains controllable even when browsing another
    -- profession or looking up reagents. It never hides below the map.
    local route=G.current
    if route then
        local progress=route.name.." "..route.index.."/"..#route.points..(route.paused and " - Paused" or "")
        if M.width-x-450<150 then M.y=M.y-height-6;x=8 end
        local label=U.Label(M.body,progress,x,M.y-6,M.width-x-450,"GameFontNormal")
        local toggle=U.Button(M.body,route.paused and "Resume" or "Pause",100,route.paused and G.Resume or G.Pause)
        toggle:SetPoint("TOPRIGHT",-255,M.y)
        local stop=U.Button(M.body,"Stop",78,G.Stop)
        stop:SetPoint("TOPRIGHT",-166,M.y)
        height=math.max(height,toggle:GetHeight(),stop:GetHeight(),label:GetStringHeight()+9)
        if not route.fishing and (route.index<#route.points or route.loop) then
            local nextTurn=U.Button(M.body,"Next",76,function() G.Focus(route.index%#route.points+1) end)
            nextTurn:SetPoint("TOPRIGHT",-364,M.y)
            nextTurn:SetEnabled(not route.paused)
            U.Tooltip(nextTurn,"Next waypoint",{"Advance manually if the current turn is inaccessible."})
            height=math.max(height,nextTurn:GetHeight())
        end
    end
    M.y=M.y-height-12
    if page=="recipes" then
        M.recipeBrowser=M.recipeBrowser or {reveal=true}
        return recipeLookup(M.recipeBrowser)
    elseif page=="reagents" then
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
    if M.professionPage=="reagents" or M.professionPage=="recipes" then
        local record=M.professionPage=="recipes" and M.recipeBrowser or M.reagentRecord
        if record and ready then
            for id in pairs(record.visible or {}) do if ready[id] then M.QueueJournalRefresh();return end end
        end
        if record and (not ready or ready[record.itemID] or ready[record.outputID] or ready[record.teachingItemID]) then
            M.QueueJournalRefresh()
        end
    elseif ready then
        local plan=M.professionPlan and M.professionPlan.plan
        for id in pairs(plan and plan.visible or {}) do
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
ns.Listen("PROFESSION_DATA_CHANGED",function()
    if recipeCache and recipeCache.scanned~=R.ScannedRecipes() then recipeCache=nil end
    refreshReagents()
end)
ns.Listen("TRACKED_RECIPES_CHANGED",function()
    recipeCache=nil
    if U.main and U.main:IsShown() and (M.tab=="Professions" or M.gearRequirementRecord) then
        M.QueueJournalRefresh()
    end
end)

function M.OpenGearRequirements(record)
    return M.OpenPage("Equipment",function()
        M.gearRequirementRecord=record
        for _,key in ipairs({"requirementQuest","requirementGuideQuest","requirementRecipe","requirementMaterial"}) do
            M[key]=nil;M[key.."Identity"]=nil
        end
    end)
end
function M.GearRequirementsView(awaiting)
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
            recipeAction(recipe.spell,recipe.profession,recipe.name)
            M.Line(recipe.native and "Materials from the matching native schematic" or "A matching native schematic is unavailable.","GameFontHighlightSmall")
            M.Line(recipe.learned and "Recipe known by this character" or "Learning status unknown")
            trainerDetails(recipe.spell,nil,nil,awaiting)
            M.Line("Materials per craft"..(recipe.output and recipe.output>0 and " | Base output: "..recipe.output or ""),"GameFontNormal")
            if recipe.materialIncomplete then M.Line("Some native reagent slots are unreadable. This material list is incomplete; refresh after the profession data loads.","GameFontNormal") end
            if #recipe.materialGroups==0 then M.Line("Materials are not readable. Open this profession and refresh; no zero-material cost is assumed.")
            elseif #recipe.materialGroups<=8 then for _,row in ipairs(recipe.materialGroups) do M.Line(R.Material(row,awaiting)) end
            else
                local function material(row) return R.Material(row,awaiting) end
                local selected=M.Choose(recipe.materialGroups,"requirementMaterial","Material groups",material)
                if selected then M.Line(material(recipe.materialGroups[selected])) end
            end
            M.Line("Alternate reagents are choices, not a requirement to buy every option. Carried counts exclude recorded storage snapshots. Recipe discovery does not prove vendor stock or profession eligibility.","GameFontHighlightSmall")
        end
    elseif record.sourceKind=="crafted" or record.recipe then M.Line("No matching recipe/material data is available for this client build. The plan-item ID is not treated as a recipe spell.","GameFontNormal") end
    if #quests==0 and #recipes==0 then M.Line("No quest or crafting relationship is listed for this acquisition source.") end
    M.Action("Refresh prerequisite/material data",function() M.Render() end,320)
end
