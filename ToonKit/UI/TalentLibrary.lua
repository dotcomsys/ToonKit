local addonName, ns = ...
local U,M,T=ns.UI,ns.Main,ns.Talents

-- Wowhead Forever class guides checked 2026-12-08. These are original
-- navigation labels and role metadata, with links to the authors' current builds.
local classes={
    {"DRUID","Druid",{{"Balance","balance","dps","Spell_Nature_StarFall"},
        {"Feral Cat","feral","dps","Ability_Druid_CatForm","Feral"},
        {"Feral Bear","feral","tank","Ability_Racial_BearForm","Feral"},
        {"Restoration","restoration","healer","Spell_Nature_HealingTouch"}}},
    {"HUNTER","Hunter",{{"Beast Mastery","beast-mastery","dps","Ability_Hunter_BeastTaming"},
        {"Marksmanship","marksmanship","dps","Ability_Marksmanship"},{"Survival","survival","dps","Ability_Hunter_SwiftStrike"}}},
    {"MAGE","Mage",{{"Arcane","arcane","dps","Spell_Holy_MagicalSentry"},{"Fire","fire","dps","Spell_Fire_FireBolt02"},
        {"Frost","frost","dps","Spell_Frost_FrostBolt02"}}},
    {"PALADIN","Paladin",{{"Holy","holy","healer","Spell_Holy_HolyBolt"},{"Protection","protection","tank","Spell_Holy_DevotionAura"},
        {"Retribution","retribution","dps","Spell_Holy_AuraOfLight"}}},
    {"PRIEST","Priest",{{"Discipline","discipline","healer","Spell_Holy_WordFortitude"},{"Holy","holy","healer","Spell_Holy_GuardianSpirit"},
        {"Shadow","shadow","dps","Spell_Shadow_ShadowWordPain"}}},
    {"ROGUE","Rogue",{{"Assassination","assassination","dps","Ability_Rogue_Eviscerate"},{"Combat","combat","dps","Ability_BackStab"},
        {"Subtlety","subtlety","dps","Ability_Stealth"}}},
    {"SHAMAN","Shaman",{{"Elemental","elemental","dps","Spell_Nature_Lightning"},{"Enhancement","enhancement","dps","Spell_Nature_LightningShield"},
        {"Restoration","restoration","healer","Spell_Nature_MagicImmunity"}}},
    {"WARLOCK","Warlock",{{"Affliction","affliction","dps","Spell_Shadow_DeathCoil"},{"Demonology","demonology","dps","Spell_Shadow_Metamorphosis"},
        {"Destruction","destruction","dps","Spell_Shadow_RainOfFire"}}},
    {"WARRIOR","Warrior",{{"Arms","arms","dps","Ability_Rogue_Eviscerate"},{"Fury","fury","dps","Ability_Warrior_InnerRage"},
        {"Protection","protection","tank","Ability_Warrior_DefensiveStance"}}},
}
local modes={{value="pve",label="PvE"},{value="pvp",label="PvP"},{value="leveling",label="Leveling"}}
local roleLabels={dps="Damage",tank="Tank",healer="Healer"}
local modeTitles={pve="Raid and dungeon builds",pvp="PvP builds",leveling="Leveling builds"}
local guidePaths={
    ["DRUID:balance:pve"]={"Balance core and flex points","Wowhead starts with a 44-point core, then discusses flex choices for crowd control and threat."},
    ["DRUID:restoration:pve"]={"Deep Restoration and Regrowth","Compare a deeper Restoration allocation with Nature's Grace and Regrowth for a different healing assignment."},
    ["HUNTER:beast-mastery:pve"]={"Pet damage and mana","The guide combines Beast Mastery with Marksmanship talents that improve stats shared with your pet."},
    ["HUNTER:marksmanship:pve"]={"Ranged damage and mana","Wowhead focuses on the Marksmanship tree, with a few supporting picks from the other trees."},
    ["MAGE:arcane:pve"]={"Arcane with Fire support","The raid and dungeon setup spends secondary points in Fire to support its rotation and spell range."},
    ["MAGE:fire:pve"]={"Deep Fire","Build around Fireball with Arcane support, or pair Frostfire Bolt with Frost talents."},
    ["MAGE:frost:pve"]={"Raid and dungeon variants","Compare raid damage with the dungeon variants before choosing an allocation."},
    ["HUNTER:survival:pve"]={"Melee and weaving","Wowhead covers a melee-focused build and a build that alternates ranged shots with melee attacks."},
    ["DRUID:feral:tank:pve"]={"Bear tanking","The Bear guide covers dungeon and raid tanking, with its own open-world and leveling section."},
    ["DRUID:feral:dps:pve"]={"Cat damage and hybrid tanking","The Cat guide includes an instance damage build, a hybrid tank option, and a separate open-world setup."},
    ["PALADIN:protection:pve"]={"Defense, threat, and off-tanking","Compare standard Protection, Holy/Protection, Retribution/Protection, and offensive off-tank options."},
    ["PALADIN:retribution:pve"]={"Retribution and Shockadin","The raid guide covers Unsealed Wrath and an offensive Holy variant."},
    ["PALADIN:retribution:pvp"]={"Retribution and Holy","The PvP section covers both a Retribution build and a Shockadin option."},
    ["PALADIN:holy:pve"]={"Light's Vigil raid healing","The raid build takes Light's Vigil alongside healing talents and support from Protection and Retribution."},
    ["PRIEST:discipline:pve"]={"Power Infusion and Holy support","The raid build takes Power Infusion with supporting Holy talents. Wowhead also discusses the cost of reaching Dark Inspiration."},
    ["PRIEST:holy:pve"]={"Prayer of Mending and Discipline support","The raid build takes Prayer of Mending with Meditation and Inner Focus. The dungeon build spends more in Discipline."},
    ["PRIEST:shadow:pve"]={"Damage, mana, and raid utility","The raid guide discusses balancing personal damage and mana with the utility your group needs."},
    ["ROGUE:assassination:pve"]={"One instance build","Wowhead recommends the same core allocation for dungeons and raids."},
    ["ROGUE:combat:pve"]={"Weapon-dependent builds","Compare the slow main-hand Sinister Strike setup with dagger-based alternatives, including Backstab."},
    ["ROGUE:subtlety:pve"]={"Two weapon-flexible builds","The guide discusses two options for instance damage, including a Death Mark allocation."},
    ["SHAMAN:elemental:pve"]={"Two secondary-tree choices","Compare the two raid routes by where you spend the points outside Elemental."},
    ["SHAMAN:enhancement:pve"]={"Deep Enhancement raid build","Most points go to the Enhancement core. The guide discusses a few flex choices for threat and utility."},
    ["SHAMAN:restoration:pve"]={"Two raid-healing options","Both options include Mana Tide Totem and the core Restoration healing talents."},
    ["WARLOCK:affliction:pve"]={"Shared damage-over-time core","The variants share Shadow Mastery and Pandemic, then differ in filler spells and demon choice."},
    ["WARLOCK:demonology:pve"]={"Fire and Shadow demon builds","Both raid variants use 2 / 31 / 18. The demon you sacrifice changes which damage school the build emphasizes."},
    ["WARLOCK:destruction:pve"]={"Incinerate and demon choice","The variants keep the same Destruction core and change which demon fights alongside you."},
    ["WARRIOR:arms:pve"]={"Deep Arms","The standard PvE allocation stays deep in Arms and uses its remaining points for support."},
    ["WARRIOR:fury:pve"]={"Fury core with Arms support","The raid build takes Death Wish, Bloodthirst, and Flurry, then picks up utility and damage options in Arms."},
    ["WARRIOR:protection:pve"]={"Standard and offensive tank builds","The guide covers standard Protection, Impale, Fury/Protection, and dual-wield variants."},
}

local function options(values,selected,change,columns)
    local row=U.Options(M.body,values,selected,M.width-16,change,columns)
    row:SetPoint("TOPLEFT",8,M.y);M.y=M.y-row:GetHeight()-6
end

local function showLink(panel,url,caption,x,y,width)
    local link=U.Edit(panel,width,url,nil)
    link:SetPoint("TOPLEFT",x,y)
    link:SetScript("OnEditFocusGained",function(self) self:HighlightText() end)
    link:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    link:SetScript("OnTextChanged",function(self,userInput) if userInput then self:SetText(url) end end)
    U.Tooltip(link,caption,{"Select the address and press Ctrl+C."})
    return link
end

local function learnedTrees(width,height)
    local trees=T.Definitions()
    if not T.nativeDefinitions or #trees~=3 then
        M.Line("Waiting for your character's current talent tree.")
        return
    end
    local choices={}
    local best=1
    for i,tree in ipairs(trees) do
        choices[i]={value=i,label=tree.name.." ("..(T.totals[i] or 0)..")"}
        if (T.totals[i] or 0)>(T.totals[best] or 0) then best=i end
    end
    local treeIndex=M.learnedTree or best
    options(choices,treeIndex,function(i) M.learnedTree=i;M.Render() end,#trees)
    local tree=trees[treeIndex]
    height=math.max(320,height-40)
    local columnWidth=width
    do
        local panel=U.Panel(M.body,columnWidth,height,8,M.y,"learnedTalentTree")
        local heading=U.Label(panel,tree.name,14,-10,columnWidth-28,"GameFontNormalLarge")
        local header=math.ceil(heading:GetStringHeight())+30
        U.Label(panel,(T.totals[treeIndex] or 0).." learned points",14,-header+8,columnWidth-28,"GameFontHighlightSmall")
        local rows,columns=1,1
        for _,node in ipairs(tree.talents) do rows=math.max(rows,node.row);columns=math.max(columns,node.col) end
        local pitch=math.min(52,math.floor((height-header-29)/rows),math.floor((columnWidth-24)/columns))
        local size=math.max(14,pitch-5)
        local origin=(columnWidth-columns*pitch)/2
        for i,node in ipairs(tree.talents) do
            local key=T.Key(treeIndex,i)
            local display=T.Display(key)
            local rank=T.actual[key] or 0
            local cell=U.New("Button",panel,"BackdropTemplate","learnedTalent")
            cell:SetSize(size,size);cell:SetPoint("TOPLEFT",origin+(node.col-1)*pitch,-header-13-(node.row-1)*pitch)
            cell:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8})
            cell:SetBackdropBorderColor(rank>0 and 1 or .40,rank>0 and .78 or .40,rank>0 and .32 or .40,1)
            if not cell.icon then
                cell.icon=cell:CreateTexture(nil,"ARTWORK")
                cell.icon:SetPoint("TOPLEFT",2,-2);cell.icon:SetPoint("BOTTOMRIGHT",-2,2)
                cell.rank=cell:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
                cell.rank:SetPoint("BOTTOMRIGHT",-2,2)
            end
            cell.icon:SetTexture(display.icon);cell.icon:SetDesaturated(rank==0)
            cell.rank:SetText(rank.."/"..node.max)
            U.Tooltip(cell,display.name,{rank.." / "..node.max.." learned",display.description or ""})
        end
    end
    M.y=M.y-height
end

local function treeBackground(panel,classToken,tree)
    panel.treeArt=panel.treeArt or {}
    local className=classToken:sub(1,1)..classToken:sub(2):lower()
    local base="Interface\\TalentFrame\\"..className..tree.name:gsub("[^%w]","").."-"
    local width,height=panel:GetWidth()-6,panel:GetHeight()-58
    local left,top=width*256/300,height*256/331
    for i,piece in ipairs({{"TopLeft",0,0,left,top},{"TopRight",left,0,width-left,top},
        {"BottomLeft",0,top,left,height-top},{"BottomRight",left,top,width-left,height-top}}) do
        local art=panel.treeArt[i] or panel:CreateTexture(nil,"BACKGROUND",nil,1)
        panel.treeArt[i]=art
        art:ClearAllPoints();art:SetPoint("TOPLEFT",3+piece[2],-55-piece[3]);art:SetSize(piece[4],piece[5])
        art:SetShown(U.ClientTexture(art,base..piece[1]));art:SetVertexColor(.67,.62,.53,1)
    end
end

local support={
    WARRIOR={2,1,2},PALADIN={2,3,1},HUNTER={2,1,2},ROGUE={2,1,1},
    PRIEST={2,1,1},SHAMAN={3,1,1},MAGE={2,1,1},WARLOCK={3,1,1},DRUID={3,3,1}
}
local function buildPath(tree,class,spec,mode,budget)
    local key=tree.name=="Feral Combat" and (spec[3]=="tank" and "Bear" or "Cat") or tree.name
    local profiles=ns.Data.treePriorities
    local profile=profiles[key..class[2]] or profiles[key]
    local ranks,order,byName,priority={},{},{},{}
    if not profile then return ranks,order end
    for _,node in ipairs(tree.talents) do byName[node.name]=node end
    local focus=mode=="pvp" and profile[2] or mode=="leveling" and profile[3] or ""
    local function prefer(node)
        if not node or priority[node] then return end
        priority[node]=true
        if node.req then prefer(byName[node.req]) end
        priority[#priority+1]=node
    end
    for index in (focus.." "..profile[1]):gmatch("%d+") do prefer(tree.talents[tonumber(index)]) end
    for _,node in ipairs(tree.talents) do prefer(node) end
    for point=1,budget do
        local pick
        for _,node in ipairs(priority) do
            local req=byName[node.req]
            local spent=0
            for other,n in pairs(ranks) do if other.row<node.row then spent=spent+n end end
            if (ranks[node] or 0)<node.max and spent>=5*(node.row-1)
                and (not node.req or req and ranks[req]==req.max) then pick=node;break end
        end
        if not pick then break end
        ranks[pick]=(ranks[pick] or 0)+1
        order[point]=pick
    end
    return ranks,order
end

-- Compare by tree and name only when caps agree. A localized or revised
-- definition must not appear to be a verified purchase suggestion.
local function liveProgress(tree,other,primary,order)
    if not T.nativeDefinitions or not T.available then return "Live ranks unavailable" end
    local live={}
    for i,group in ipairs(T.Definitions()) do
        local nodes={}
        live[group.name]=nodes
        for j,node in ipairs(group.talents) do
            nodes[node.name]={max=node.max,rank=T.actual[T.Key(i,j)] or 0}
        end
    end
    local wanted,first,matching={},nil,0
    for index,node in ipairs(order) do
        local group=live[(index<=primary and tree or other).name]
        local found=group and group[node.name]
        if not found or found.max~=node.max then return "Tree differs from client · reference only" end
        wanted[node]=(wanted[node] or 0)+1
        if wanted[node]<=found.rank then matching=matching+1 end
        if not first and wanted[node]>found.rank then
            first="Next in build · "..node.name.." "..wanted[node].."/"..node.max
        end
    end
    if matching<T.Total(T.actual) then return "Learned ranks differ · compare before spending" end
    return first or "Build complete"
end

local function treeCard(parent,classToken,tree,width,height,x,y,ranks)
    local panel=U.Panel(parent,width,height,x,y,"talentGuideTree")
    local icon=U.New("Frame",panel,nil,"talentGuideTreeIcon")
    icon:SetSize(24,24);icon:SetPoint("TOPLEFT",10,-10)
    icon.art=icon.art or icon:CreateTexture(nil,"ARTWORK");icon.art:SetAllPoints()
    icon.art:SetTexture("Interface\\Icons\\"..(tree.icon or "INV_Misc_Book_09"))
    local title=U.Label(panel,tree.name,42,-10,width-54,"GameFontNormal")
    panel:SetBackdropBorderColor(.94,.68,.25,1);title:SetTextColor(1,.82,.44)
    local rows,columns=1,1
    for _,talent in ipairs(tree.talents or {}) do
        rows=math.max(rows,tonumber(talent.row) or 1);columns=math.max(columns,tonumber(talent.col) or 1)
    end
    U.Label(panel,"Gold nodes show suggested ranks",42,-29,width-54,"GameFontHighlightSmall")
    treeBackground(panel,classToken,tree)
    local top=59
    local pitch=math.min(58,math.floor((height-top-14)/rows),math.floor((width-22)/columns))
    pitch=math.max(25,pitch)
    local size=math.max(20,math.min(46,pitch-5))
    local origin=math.floor((width-columns*pitch)/2)
    local byName={}
    for _,talent in ipairs(tree.talents or {}) do byName[talent.name]=talent end
    for _,talent in ipairs(tree.talents or {}) do
        if talent.req then
            local required=byName[talent.req]
            if required then
                U.Dependency(panel,origin+((required.col or 1)-1)*pitch+size/2,-top-((required.row or 1)-1)*pitch-size/2,
                    origin+((talent.col or 1)-1)*pitch+size/2,-top-((talent.row or 1)-1)*pitch-size/2,false)
            end
        end
    end
    for _,talent in ipairs(tree.talents or {}) do
        local cell=U.New("Button",panel,"BackdropTemplate","talentGuideNode")
        cell:SetSize(size,size);cell:SetPoint("TOPLEFT",origin+((talent.col or 1)-1)*pitch,-top-((talent.row or 1)-1)*pitch)
        cell:SetFrameLevel(panel:GetFrameLevel()+2)
        cell:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8})
        cell:SetBackdropBorderColor(1,.75,.22,1)
        cell.icon=cell.icon or cell:CreateTexture(nil,"ARTWORK")
        cell.icon:ClearAllPoints()
        cell.icon:SetPoint("TOPLEFT",2,-2);cell.icon:SetPoint("BOTTOMRIGHT",-2,2)
        cell.icon:SetTexture("Interface\\Icons\\"..(talent.icon or "INV_Misc_QuestionMark"))
        cell.cap=cell.cap or cell:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
        cell.cap:ClearAllPoints();cell.cap:SetPoint("BOTTOMRIGHT",-2,2);local target=ranks[talent] or 0
        cell.cap:SetText(target>0 and target or "")
        cell.icon:SetDesaturated(target==0)
        cell.icon:SetAlpha(target>0 and 1 or .38)
        if target==0 then cell:SetBackdropBorderColor(.3,.3,.3,1) end
        U.Tooltip(cell,talent.name,{"Suggested "..target.." / "..talent.max,
            (talent.desc or {})[math.max(1,target)] or "",talent.req and ("Requires "..talent.req) or ""})
    end
    return panel
end

function M.TalentLibrary()
    local view=M.talentLibraryView or "guides"
    options({{value="guides",label="Build guides"},{value="learned",label="My talents"},{value="plan",label="Saved plans"}},view,function(value)
        if value=="plan" then M.talentPage="Builds" else M.talentLibraryView=value end
        M.Render()
    end,3)
    local width=M.width-16
    if view=="learned" then
        learnedTrees(width,math.max(240,M.scroll:GetHeight()+M.y-20))
        return
    end
    local classRows={}
    local defaultClass=1
    for i,class in ipairs(classes) do
        classRows[i]={value=i,label=class[2]}
        if class[1]==ns.State.class then defaultClass=i end
    end
    local classIndex=M.talentLibraryClass or defaultClass
    local class=classes[classIndex]
    options(classRows,classIndex,function(value)
        M.talentLibraryClass=value;M.talentLibrarySpec=nil;M.Render()
    end,9)
    local specRows={}
    for i,spec in ipairs(class[3]) do specRows[i]={value=i,label=spec[1],icon="Interface\\Icons\\"..spec[4]} end
    local specIndex=M.talentLibrarySpec
    if not specIndex and class[1]==ns.State.class and T.nativeDefinitions then
        local highest=0
        for i,tree in ipairs(T.Definitions()) do
            local points=T.totals[i] or 0
            if points>highest then
                for j,entry in ipairs(class[3]) do
                    local name=entry[2]=="feral" and "feralcombat" or entry[2]:gsub("[^%w]","")
                    if tree.name:lower():gsub("[^%w]","")==name then
                        specIndex=j;highest=points
                        if entry[2]~="feral" or entry[3]~="tank" and ns.char.playstyle~="tank" then break end
                    end
                end
            end
        end
    end
    specIndex=specIndex or 1
    local spec=class[3][specIndex]
    options(specRows,specIndex,function(value) M.talentLibrarySpec=value;M.Render() end,#specRows)
    local mode=M.talentLibraryMode or "pve"
    options(modes,mode,function(value) M.talentLibraryMode=value;M.Render() end,3)

    local height=math.max(185,M.scroll:GetHeight()+M.y-18)
    local panel=U.Panel(M.body,width,height,8,M.y,"talentGuideReference")
    local title=U.Label(panel,spec[1].." "..class[2].." · "..modeTitles[mode],16,-12,width-32,"GameFontNormalLarge")
    local y=math.ceil(title:GetStringHeight())+20
    local role=U.Label(panel,roleLabels[spec[3]].." · ToonKit suggested build · Check ranks against your live tree. Wowhead links below are independent references.",16,-y,width-32,"GameFontHighlightSmall")
    y=y+math.ceil(role:GetStringHeight())+15
    local profileKey=class[1]..":"..spec[2]..":"..mode
    if class[1]=="DRUID" and spec[2]=="feral" then profileKey=class[1]..":"..spec[2]..":"..spec[3]..":"..mode end
    local detail=guidePaths[profileKey]
    local reference=(ns.Data.talentGuideTrees or ns.Data.talents or {})[class[1]]
    local trees=reference and reference.trees or {}
    if #trees~=3 then
        U.Label(panel,"Sourced talent-tree visuals are unavailable for this class.",16,-y,width-32,"GameFontHighlight")
        y=y+38
    else
        local selectedName=spec[2]=="feral" and "feralcombat" or spec[2]:gsub("[^%w]","")
        for treeIndex,tree in ipairs(trees) do
            if tree.name:lower():gsub("[^%w]","")==selectedName then
                local ranks,order=buildPath(tree,class,spec,mode,31)
                local other=trees[support[class[1]][treeIndex]]
                local primary=#order
                if primary==31 and other then
                    local _,later=buildPath(other,class,spec,mode,20)
                    for _,node in ipairs(later) do order[#order+1]=node end
                end
                local treeWidth=math.floor(width*.36)
                local x=treeWidth+32
                local col=math.floor((width-x-26)/2)
                local start=y
                local head=U.Label(panel,class[1]==ns.State.class and liveProgress(tree,other,primary,order)
                    or (#order.." suggested points"),x,-y,width-x-16,"GameFontHighlight")
                local top=y+math.ceil(head:GetStringHeight())+10
                local function pathColumn(left,first,stop,name)
                    local label=U.Label(panel,name.." · "..(stop-first+1).." points",left,-top,col,"GameFontNormal")
                    local at=top+math.ceil(label:GetStringHeight())+9
                    local i=first
                    while i<=stop do
                        local node=order[i]
                        local last=i
                        while last<stop and order[last+1]==node do last=last+1 end
                        local levels=tostring(i+9)..(last>i and "-"..(last+9) or "")
                        local here=class[1]==ns.State.class and (ns.State.level or 0)-9 or 0
                        local font=here>=i and here<=last and "GameFontNormal" or "GameFontHighlight"
                        U.Label(panel,levels,left,-at,48,font)
                        local line=U.Label(panel,node.name,left+51,-at,col-89,font)
                        U.Label(panel,"+"..(last-i+1),left+col-33,-at,31,font)
                        at=at+math.ceil(line:GetStringHeight())+6
                        i=last+1
                    end
                    return at
                end
                y=pathColumn(x,1,primary,tree.name)
                if primary<#order then y=math.max(y,pathColumn(x+col+10,primary+1,#order,other.name)) end
                local treeHeight=math.max(320,height-start-18)
                treeCard(panel,class[1],tree,treeWidth,treeHeight,16,-start,ranks)
                if detail then
                    local label=U.Label(panel,detail[1],x,-y-5,width-x-16,"GameFontNormal")
                    y=y+math.ceil(label:GetStringHeight())+10
                    local summary=U.Label(panel,detail[2],x,-y,width-x-16,"GameFontHighlightSmall")
                    y=y+math.ceil(summary:GetStringHeight())+8
                end
                panel:SetHeight(math.max(height,y+78))
                M.y=M.y-panel:GetHeight()
                local base="https://www.wowhead.com/forever/guide/classes/"..class[2]:lower().."/"..spec[2].."/"
                local url=base..(mode=="leveling" and spec[3].."-leveling-tips" or "talent-builds-pve-"..spec[3])
                local source=U.Label(panel,reference.source or "Forever talents",x,0,width-x-16,"GameFontHighlightSmall")
                source:ClearAllPoints();source:SetPoint("BOTTOMLEFT",x,43)
                local link=showLink(panel,url,"Copy Wowhead guide address",x,0,width-x-16)
                link:ClearAllPoints();link:SetPoint("BOTTOMLEFT",x,12)
                return
            end
        end
    end
    M.y=M.y-height
end
