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
local modes={{value="pve",label="PvE"},{value="pvp",label="PvP"},{value="leveling",label="Leveling"},{value="dungeon",label="Dungeon leveling"},{value="duo",label="Duo leveling"}}
local roleLabels={dps="Damage",tank="Tank",healer="Healer"}
local modeTitles={pve="PvE",pvp="PvP",leveling="leveling",dungeon="dungeon leveling",duo="duo leveling"}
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
    local link=U.Edit(panel,width,caption,nil)
    link:SetPoint("TOPLEFT",x,y)
    link:SetScript("OnEditFocusGained",function(self) self:SetText(url);self:HighlightText() end)
    link:SetScript("OnEditFocusLost",function(self) self:SetText(caption) end)
    link:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    link:SetScript("OnTextChanged",function(self,userInput) if userInput then self:SetText(url) end end)
    U.Tooltip(link,caption,{"Click to select the address, then press Ctrl+C."})
    return link
end

local function learnedTrees(width,height)
    local trees=T.Definitions()
    if not T.nativeDefinitions or #trees~=3 then
        M.Line("Waiting for your character's current talent tree.")
        return
    end
    if not T.available and T.readReason then M.Line(T.readReason);return end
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
    local alternate=tree.clientName and "Interface\\TalentFrame\\"..className..tree.clientName:gsub("[^%w]","").."-"
    local width,height=panel:GetWidth()-6,panel:GetHeight()-58
    local left,top=width*256/300,height*256/331
    for i,piece in ipairs({{"TopLeft",0,0,left,top},{"TopRight",left,0,width-left,top},
        {"BottomLeft",0,top,left,height-top},{"BottomRight",left,top,width-left,height-top}}) do
        local art=panel.treeArt[i] or panel:CreateTexture(nil,"BACKGROUND",nil,1)
        panel.treeArt[i]=art
        art:ClearAllPoints();art:SetPoint("TOPLEFT",3+piece[2],-55-piece[3]);art:SetSize(piece[4],piece[5])
        local loaded=U.ClientTexture(art,base..piece[1])
        if not loaded and alternate and alternate~=base then loaded=U.ClientTexture(art,alternate..piece[1]) end
        art:SetShown(loaded==true);art:SetVertexColor(.67,.62,.53,1)
    end
end

-- Keep the published order independent of native spell and rank evidence.
local function guideTrees(token,guide)
    local trees,ranks,steps={},{},{}
    local source=ns.Data.referenceTalents[token] or {}
    local art=ns.Data.talentGuideTrees[token]
    local live=token==ns.State.class and T.nativeDefinitions and ns.Forever.Trees(token)
    for i,tree in ipairs(source) do
        local visual=art and art.trees[i]
        local row={name=tree.name,talents={},total=0,published=guide~=nil}
        trees[i]=row
        local group=live and T.GuideGroup(tree)
        row.clientName=group and live[group].name
        for _,class in ipairs(classes) do
            if class[1]==token then
                for _,spec in ipairs(class[3]) do
                    if spec[1]==tree.name or spec[2]=="feral" and tree.name=="Feral Combat" then row.icon=spec[4];break end
                end
                break
            end
        end
        if visual and visual.name==tree.name then row.icon=visual.icon or row.icon end
        for j,entry in ipairs(tree) do
            local node={name=entry[1],row=entry[2]+1,col=entry[3]+1,max=entry[4]}
            row.talents[j]=node
            if visual and visual.name==tree.name then
                for _,old in ipairs(visual.talents) do
                    if old.name==node.name and old.max==node.max then node.icon=old.icon;node.req=old.req;node.reference=true end
                end
            end
            local key=group and T.NativeGuideNode(tree,entry,group)
            local d=key and T.Definition(key)
            if d then
                local spell=d.spellID and ns.Forever.Spell(d.spellID)
                node.nativeIcon=d.nativeIcon or spell and ns.Safe(spell.iconID)
                if T.available then node.learned=d.rank or T.actual[key] end
                node.req=d.req;node.reference=nil
                node.dependencies=d.dependencies
            end
            if not node.nativeIcon and not node.icon then row.useNames=true end
        end
    end
    if not guide then return trees,ranks,steps end
    for n=1,#guide.order,2 do
        local idx=tonumber(guide.order:sub(n,n))
        local pos=tonumber(guide.order:sub(n+1,n+1),36)
        local tree=idx and trees[idx+1]
        local node=tree and pos and tree.talents[pos+1]
        if not node or (ranks[node] or 0)>=node.max then
            ns.Forever.Conflict("Guide order",guide.id,n,guide.order)
            for _,group in ipairs(trees) do group.total=0;group.published=false end
            return trees,{},{}
        end
        ranks[node]=(ranks[node] or 0)+1;tree.total=tree.total+1
        local level=#steps+10
        steps[#steps+1]={value=level,label="Level "..level.." - "..tree.name.." - "..node.name.." "..ranks[node].."/"..node.max,node=node,tree=tree}
    end
    return trees,ranks,steps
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
    U.Label(panel,tree.published and tree.total.." published points" or "Reference tree",42,-29,width-54,"GameFontHighlightSmall")
    treeBackground(panel,classToken,tree)
    local top=59
    if tree.useNames then
        -- Without matching art the player still gets the actual talent names.
        -- Never substitute a plausible-looking icon or initials for a missing ID.
        local line=math.min(32,math.floor((height-top-5)/math.max(1,#tree.talents)))
        for i,node in ipairs(tree.talents) do
            local target=ranks[node] or 0
            local cell=U.New("Button",panel,nil,"talentGuideName")
            cell:SetSize(width-20,line)
            cell:SetPoint("TOPLEFT",10,-top-(i-1)*line)
            local texture=node.nativeIcon or node.icon and "Interface\\Icons\\"..node.icon
            local inset=3
            if texture then
                cell.art=cell.art or cell:CreateTexture(nil,"ARTWORK")
                cell.art:SetSize(line-2,line-2);cell.art:SetPoint("TOPLEFT",2,-1)
                cell.art:SetTexture(texture);cell.art:SetDesaturated(target==0);cell.art:Show()
                inset=line+4
            elseif cell.art then cell.art:Hide() end
            local name=U.Label(cell,node.name,inset,-2,width-78-inset,"GameFontHighlightSmall")
            name:SetWordWrap(false)
            if node.nextLegal then name:SetTextColor(.36,1,.46)
            elseif node.focus then name:SetTextColor(.4,.85,1)
            elseif target>0 then name:SetTextColor(1,.82,.44)
            else name:SetTextColor(.72,.72,.72) end
            local cap=U.Label(cell,target.."/"..node.max,width-69,-2,46,"GameFontNormalSmall")
            cap:SetJustifyH("RIGHT")
            local lines={"Tier "..node.row.." · "..(tree.published and "Published "..target.."/"..node.max or "Maximum rank "..node.max),
                node.learned~=nil and ("Learned "..node.learned) or "Check this talent in the live tree."}
            if node.reference and node.req then lines[#lines+1]="Reference prerequisite - "..node.req end
            if node.nextLegal then lines[#lines+1]="Next legal point" end
            for _,edge in ipairs(node.dependencies or {}) do
                lines[#lines+1]=(edge.required and "Requires " or "Requires one of ")..edge.name
            end
            U.Tooltip(cell,node.name,lines)
        end
        return panel
    end
    local pitch=math.min(64,math.floor((height-top-14)/rows),math.floor((width-22)/columns))
    pitch=math.max(25,pitch)
    local size=math.max(20,math.min(52,pitch-5))
    local origin=math.floor((width-columns*pitch)/2)
    local byName={}
    for _,talent in ipairs(tree.talents or {}) do byName[talent.name]=talent end
    for _,talent in ipairs(tree.talents or {}) do
        for _,edge in ipairs(talent.dependencies or (talent.req and {{name=talent.req}} or {})) do
            local required=byName[edge.name]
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
        local texture=talent.nativeIcon or talent.icon and "Interface\\Icons\\"..talent.icon
        cell.icon:SetTexture(texture)
        cell.cap=cell.cap or cell:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
        cell.cap:ClearAllPoints();cell.cap:SetPoint("BOTTOMRIGHT",-2,2);local target=ranks[talent] or 0
        cell.cap:SetText(target>0 and (target.."/"..talent.max) or "")
        cell.icon:SetDesaturated(target==0)
        cell.icon:SetAlpha(target>0 and 1 or .38)
        if target==0 then cell:SetBackdropBorderColor(.3,.3,.3,1) end
        if talent.focus then cell:SetBackdropBorderColor(.25,.8,1,1) end
        if talent.nextLegal then cell:SetBackdropBorderColor(.25,1,.5,1) end
        local lines={tree.published and "Published "..target.." / "..talent.max or "Maximum rank "..talent.max,
            talent.learned~=nil and ("Learned "..talent.learned) or "Native rank unavailable"}
        if talent.nextLegal then lines[#lines+1]="Next legal point" end
        if talent.reference and talent.req then lines[#lines+1]="Reference prerequisite - "..talent.req end
        local choices={}
        for _,edge in ipairs(talent.dependencies or {}) do
            if edge.required then lines[#lines+1]="Requires "..edge.name else choices[#choices+1]=edge.name end
        end
        if #choices>0 then lines[#lines+1]="Requires one of "..table.concat(choices,", ") end
        U.Tooltip(cell,talent.name,lines)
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
    local class
    for _,entry in ipairs(classes) do
        if entry[1]==ns.State.class then class=entry;break end
    end
    if not class then M.Line("Waiting for your character’s class.");return end
    if M.talentLibraryOwner and M.talentLibraryOwner~=class[1] then
        M.talentLibrarySpec,M.guideID,M.guidePoint,M.learnedTree=nil,nil,nil,nil
    end
    M.talentLibraryOwner=class[1]
    local specRows={}
    for i,spec in ipairs(class[3]) do specRows[i]={value=i,label=spec[1],icon="Interface\\Icons\\"..spec[4]} end
    local specIndex=specRows[M.talentLibrarySpec] and M.talentLibrarySpec
    if not specIndex and class[1]==ns.State.class and T.nativeDefinitions then
        local highest=0
        for i,tree in ipairs(T.Definitions()) do
            local points=T.totals[i] or 0
            if points>highest then
                local clientName=tree.name
                for _,ref in ipairs(ns.Data.referenceTalents[class[1]] or {}) do
                    if T.GuideGroup(ref)==i then clientName=ref.name;break end
                end
                for j,entry in ipairs(class[3]) do
                    local name=entry[2]=="feral" and "feralcombat" or entry[2]:gsub("[^%w]","")
                    if clientName:lower():gsub("[^%w]","")==name then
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
    options(modes,mode,function(value) M.talentLibraryMode=value;M.Render() end,#modes)
    local target=spec[2]=="feral" and "feralcombat" or spec[2]:gsub("[^%w]","")
    local rows,guide={},nil
    for _,entry in ipairs(ns.Data.referenceBuilds[class[1]] or {}) do
        local matching=entry.spec:lower():gsub("[^%w]","")==target
        if spec[2]=="feral" then
            local bear=entry.title:lower():find("bear",1,true)~=nil
            matching=matching and bear==(spec[3]=="tank")
        end
        local kind=entry.kind=="Endgame PvP" and "pvp" or entry.kind=="Endgame PvE" and "pve"
            or entry.kind=="Dungeon leveling" and "dungeon" or entry.kind=="Duo leveling" and "duo" or "leveling"
        if matching and kind==mode then
            rows[#rows+1]={value=entry.id,label=entry.title}
            if not guide or entry.id==M.guideID then guide=entry end
        end
    end
    local trees,ranks,steps=guideTrees(class[1],guide)
    local height=math.max(380,M.scroll:GetHeight()+M.y-18)
    for _,tree in ipairs(trees) do
        if tree.useNames then height=math.max(height,196+#tree.talents*math.ceil(18*(ns.db and ns.db.settings.textScale or 1))) end
    end
    local panel=U.Panel(M.body,width,height,8,M.y,"talentGuideReference")
    local half=math.floor((width-36)/2)
    local status="No published "..modeTitles[mode].." allocation for this selection. Showing reference trees."
    local saveWidth=0
    T.guideDiagnostic=nil
    if guide then
        local selector=U.Cycle(panel,rows,guide.id,half,function(id) M.guideID=id;M.guidePoint=nil;M.Render() end)
        selector:SetPoint("TOPLEFT",12,-9);selector.choiceTitle="WoW Forever Builds"
        local point=M.guideID==guide.id and M.guidePoint or nil
        status="Published guide preview"
        if #steps>0 then
            local last=#steps+9
            point=math.min(point or math.max(10,ns.State.level),last)
            local selected=point==-1 and #steps or point-9
            do
                local full,_,later,bad=T.DecodeRecommendation(guide)
                local check,nextKey=T.GuideStatus(guide,selected)
                status=check
                if bad and bad>selected then
                    status=status.."  ·  Live match stops before point "..bad
                end
                T.guideDiagnostic=guide.id.." / "..selected.." points / "..status..(later and " / "..later or "")
                if T.available and (full or bad and bad>selected) then
                    saveWidth=150
                    local button=U.Button(panel,"Save preview",saveWidth-8,function() T.SavePreview(guide,selected) end)
                    button:SetPoint("TOPLEFT",12,-height+39)
                    U.Tooltip(button,"Save through level "..(selected+9),{"Adds a separate plan. Your draft and active build stay unchanged."})
                end
                if not full then ns.Forever.Limit(guide.id.." - "..tostring(later)) end
                if nextKey and steps[T.Total(T.actual)+1] then steps[T.Total(T.actual)+1].node.nextLegal=true end
            end
            if point~=-1 then
                ranks={}
                for _,tree in ipairs(trees) do tree.total=0 end
                for i=1,point-9 do
                    local step=steps[i]
                    ranks[step.node]=(ranks[step.node] or 0)+1
                    step.tree.total=step.tree.total+1
                end
                steps[point-9].node.focus=true
            end
            steps[#steps+1]={value=-1,label="Full build - "..#steps.." points"}
            local choice=U.Cycle(panel,steps,point,half,function(value) M.guideID=guide.id;M.guidePoint=value;M.Render() end)
            choice:SetPoint("TOPRIGHT",-12,-9);choice.choiceTitle="Published point order"
        else status="Invalid source order - reference only" end
        showLink(panel,"https://wowforeverbuilds.com/guide/"..guide.id,"Point order · WoW Forever Builds",12+saveWidth,-height+36,
            ((mode=="pve" or mode=="leveling") and half or width-24)-saveWidth)
    end
    local label=U.Label(panel,(guide and "WoW Forever Builds · " or "")..status,12,guide and -40 or -14,width-24,"GameFontHighlightSmall")
    local independent=mode=="pve" or mode=="leveling"
    if independent then
        local key=class[1]..":"..spec[2]..":"..(spec[2]=="feral" and spec[3]..":" or "")..mode
        local detail=guidePaths[key]
        local fact=ns.Data.editorial.builds[key]
        local base="https://www.wowhead.com/forever/guide/classes/"..class[2]:lower().."/"..spec[2].."/"
        local url=base..(mode=="leveling" and spec[3].."-leveling-tips" or "talent-builds-pve-"..spec[3])
        local caption="Wowhead Forever · Separate guide"
        if fact then
            local page=ns.Data.editorial.pages[fact.page]
            url=page.url
            local note=fact.talent and (fact.talent.." - "..fact.points.." points") or fact.variants and (fact.variants.." raid variants") or spec[1].." raid and dungeon notes"
            caption="Wowhead Forever · "..note
            detail={note,fact.context.." ("..page.revision..")"}
        end
        local link=showLink(panel,url,caption,guide and width-half-12 or 12,-height+36,guide and half or width-24)
        if detail then U.Tooltip(link,detail[1],{detail[2],"Independent Wowhead reference. Select and copy the URL."}) end
    end
    local y=(guide and 45 or 22)+math.ceil(label:GetStringHeight())
    local w=math.floor((width-32)/3)
    for i,tree in ipairs(trees) do
        treeCard(panel,class[1],tree,w,math.max(180,height-y-((guide or independent) and 44 or 10)),10+(w+6)*(i-1),-y,ranks)
    end
    M.y=M.y-height
end
