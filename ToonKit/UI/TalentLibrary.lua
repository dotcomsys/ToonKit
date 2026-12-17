local addonName, ns = ...
local U,M,T=ns.UI,ns.Main,ns.Talents

-- Role labels stay independent of calculator positions and native group order.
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
if ns.Data.wowheadBuilds then
    table.insert(modes,2,{value="raid",label="Raiding"})
    table.insert(modes,3,{value="instance",label="Dungeons"})
end
local modeTitles={instance="dungeon",raid="raid",pve="PvE",pvp="PvP",leveling="leveling",dungeon="dungeon leveling",duo="duo leveling"}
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

local function showLink(panel,url,caption,x,width)
    local link=U.Edit(panel,width,caption,nil)
    link:SetPoint("BOTTOMLEFT",x,12)
    link:SetScript("OnEditFocusGained",function(self) self:SetText(url);self:HighlightText() end)
    link:SetScript("OnEditFocusLost",function(self) self:SetText(caption) end)
    link:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    link:SetScript("OnTextChanged",function(self,userInput) if userInput then self:SetText(url) end end)
    U.Tooltip(link,caption,{"Click to select the address, then press Ctrl+C."})
    return link
end

local function liveRanks(node)
    local parts={}
    if node.confirmed==false then parts[#parts+1]="Purchase count unavailable" end
    if node.effective and node.effective~=(node.rank or node.learned) then parts[#parts+1]="Active "..node.effective end
    if (node.increased or 0)>0 then parts[#parts+1]="Bonus +"..node.increased end
    return #parts>0 and table.concat(parts," - ") or nil
end

local treeBackground
local function learnedTrees(width,height)
    local trees=T.Definitions()
    if not T.nativeDefinitions or #trees~=3 then
        M.Line(T.readReason or "Waiting for your character's current talent tree.")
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
        local report=T.rankReport
        local count=(T.totals[treeIndex] or 0).." learned points"
        if report and report.total then
            count=count.."   /   All trees "..report.total.." of "..report.budget
            if report.bonus>0 then count=count.."   /   Bonus +"..report.bonus end
            if report.fallback>0 then count=count.."   /   Some purchase counts unavailable" end
        end
        local summary=U.Label(panel,count,14,-header+8,columnWidth-28,"GameFontHighlightSmall")
        header=header+math.max(0,math.ceil(summary:GetStringHeight())-14)
        local rows,columns=1,1
        for _,node in ipairs(tree.talents) do rows=math.max(rows,node.row);columns=math.max(columns,node.col) end
        height=math.max(height,header+29+41*rows)
        panel:SetHeight(height)
        treeBackground(panel,ns.State.class,tree)
        local pitch=math.min(52,math.floor((height-header-29)/rows),math.floor((columnWidth-24)/columns))
        local size=pitch-5
        local origin=(columnWidth-columns*pitch)/2
        for _,node in ipairs(tree.talents) do
            for _,edge in ipairs(node.dependencies or {}) do
                for _,parent in ipairs(tree.talents) do
                    if edge.name==parent.name then
                        U.Dependency(panel,origin+(parent.col-1)*pitch+size/2,-header-13-(parent.row-1)*pitch-size/2,
                            origin+(node.col-1)*pitch+size/2,-header-13-(node.row-1)*pitch-size/2,parent.rank>=parent.max)
                    end
                end
            end
        end
        for i,node in ipairs(tree.talents) do
            local key=T.Key(treeIndex,i)
            local display=T.Display(key)
            local rank=T.actual[key] or 0
            local cell=U.New("Button",panel,"BackdropTemplate","learnedTalent")
            cell:SetFrameLevel(panel:GetFrameLevel()+2)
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
            local lines={rank.." / "..node.max.." learned"}
            lines[#lines+1]=liveRanks(node)
            for _,edge in ipairs(node.dependencies or {}) do lines[#lines+1]=(edge.required and "Requires " or "Requires one of ")..edge.name end
            lines[#lines+1]=display.description
            U.Tooltip(cell,display.name,lines)
        end
    end
    M.y=M.y-height
end

treeBackground=function(panel,classToken,tree)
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
        local function tile(path)
            return U.ClientTexture(art,path..piece[1]..".blp") or U.ClientTexture(art,path..piece[1])
        end
        local loaded=tile(base)
        if not loaded and alternate and alternate~=base then loaded=tile(alternate) end
        art:SetShown(loaded==true);art:SetVertexColor(.67,.62,.53,1)
    end
end

-- Explanations refer to the selected allocation itself. Never infer a
-- spell effect, a DPS increase or an author's intention from a row number.
local function reasonFor(tree,node,ranks)
    if not ranks[node] then return end
    local tier,capstone=0,nil
    for _,child in ipairs(tree.talents) do
        if ranks[child] then
            for _,edge in ipairs(child.dependencies or {}) do
                if edge.name==node.name and edge.required then return "Unlocks "..child.name.." in this build." end
            end
            if child.row>tier then tier=child.row;capstone=child.name end
        end
    end
    if node.row<tier then return "Helps reach "..capstone.." in tier "..tier.."." end
    if node.row==7 then return "The final "..tree.name.." talent. Requires 30 points in earlier tiers." end
    if ranks[node]<node.max then return "Stops at rank "..ranks[node].." to keep points for other picks." end
    return "The build takes all "..node.max.." "..(node.max==1 and "rank" or "ranks").." here before leaving "..tree.name.."."
end

-- Match the correct layout first. Only the live character supplies learned ranks.
local function guideTrees(token,guide)
    local trees,ranks,steps={},{},{}
    local source=T.GuideTrees(guide,token) or {}
    local parents=guide and guide.inferred and (ns.Data.wowheadPrerequisites or {})[token]
    local art=(ns.Data.talentGuideTrees or {})[token]
    local live=token==ns.State.class and T.nativeDefinitions and ns.Forever.Trees(token)
    for i,tree in ipairs(source) do
        local visual=art and art.trees[i]
        local row={name=tree.name,talents={},total=0,published=guide~=nil,icons=0,preview=guide and guide.inferred}
        trees[i]=row
        local group=live and T.GuideGroup(tree)
        row.clientName=group and live[group].name
        if group and (live[group].groupIcon or 0)>0 then row.groupIcon=live[group].groupIcon end
        row.learned=group and T.available and T.totals[group] or nil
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
            local node={name=entry[1],row=entry[2]+1,col=entry[3]+1,max=entry[4],hasGuide=guide~=nil}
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
                if type(node.nativeIcon)~="number" or node.nativeIcon<=0 then node.nativeIcon=nil end
                if T.available then
                    node.learned=T.actual[key] or d.rank
                    node.confirmed,node.increased,node.effective=d.confirmed,d.increased,d.effective
                end
                node.req=d.req;node.reference=nil
                node.dependencies=d.dependencies
            end
            local dependency=parents and parents[i][j]
            if dependency and not (node.dependencies and node.dependencies[1]) then
                node.dependencies={{name=tree[dependency][1],required=true}}
            end
            if node.nativeIcon or node.icon then row.icons=row.icons+1 end
        end
        row.useNames=row.icons==0 or M.talentShowNames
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
        node.final=ranks[node]
        local level=#steps+10
        steps[#steps+1]={value=level,label="Level "..level.." - "..tree.name.." - "..node.name.." "..ranks[node].."/"..node.max,node=node,tree=tree}
    end
    for _,tree in ipairs(trees) do
        for _,node in ipairs(tree.talents) do node.why=reasonFor(tree,node,ranks) end
    end
    return trees,ranks,steps
end

local function rankCaption(node,target)
    if node.learned~=nil then return node.learned.."/"..(node.hasGuide and target or node.max) end
    return target.."/"..node.max
end
local function rankLines(tree,node,target)
    local lines={"Tier "..node.row.." - "..(tree.published and "Target "..target.."/"..node.max or "Maximum rank "..node.max),
        node.learned~=nil and ("Learned "..node.learned) or "Live rank unavailable"}
    lines[#lines+1]=liveRanks(node)
    if node.final and node.final~=target then lines[#lines+1]="Final target "..node.final.."/"..node.max end
    if node.nextLegal then lines[#lines+1]="Next legal point" end
    if node.final then lines[#lines+1]=node.why end
    if node.reference and node.req then lines[#lines+1]="Reference prerequisite - "..node.req end
    local choices={}
    for _,edge in ipairs(node.dependencies or {}) do
        if edge.required then lines[#lines+1]="Requires "..edge.name else choices[#choices+1]=edge.name end
    end
    if #choices>0 then lines[#lines+1]="Requires one of "..table.concat(choices,", ") end
    return lines
end
local function treeCard(parent,classToken,tree,width,height,x,y,ranks)
    local panel=U.Panel(parent,width,height,x,y,"talentGuideTree")
    local icon=U.New("Frame",panel,nil,"talentGuideTreeIcon")
    icon:SetSize(24,24);icon:SetPoint("TOPLEFT",10,-10)
    icon.art=icon.art or icon:CreateTexture(nil,"ARTWORK");icon.art:SetAllPoints()
    icon.art:SetTexture(tree.groupIcon or "Interface\\Icons\\"..(tree.icon or "INV_Misc_Book_09"))
    local title=U.Label(panel,tree.name,42,-10,width-54,"GameFontNormal")
    title:SetWordWrap(false)
    panel:SetBackdropBorderColor(.94,.68,.25,1);title:SetTextColor(1,.82,.44)
    local rows,columns=1,1
    for _,talent in ipairs(tree.talents or {}) do
        rows=math.max(rows,tonumber(talent.row) or 1);columns=math.max(columns,tonumber(talent.col) or 1)
    end
    local subtitle=tree.learned and ("Learned / target   "..tree.learned.."/"..tree.total) or ("Target / cap   -   "..tree.total.." points")
    U.Label(panel,tree.published and subtitle or "Reference tree",42,-29,width-54,"GameFontHighlightSmall")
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
            local cap=U.Label(cell,rankCaption(node,target),width-69,-2,46,"GameFontNormalSmall")
            cap:SetJustifyH("RIGHT")
            U.Tooltip(cell,node.name,rankLines(tree,node,target))
        end
        return panel
    end
    local pitch=math.min(64,math.floor((height-top-14)/rows),math.floor((width-24)/columns))
    local size=math.min(52,pitch-5)
    local stride=math.max(pitch,math.floor((width-24)/columns))
    local origin=math.floor((width-(columns-1)*stride-size)/2)
    local byName={}
    for _,talent in ipairs(tree.talents or {}) do byName[talent.name]=talent end
    for _,talent in ipairs(tree.talents or {}) do
        for _,edge in ipairs(talent.dependencies or (talent.req and {{name=talent.req}} or {})) do
            local required=byName[edge.name]
            if required then
                U.Dependency(panel,origin+((required.col or 1)-1)*stride+size/2,-top-((required.row or 1)-1)*pitch-size/2,
                    origin+((talent.col or 1)-1)*stride+size/2,-top-((talent.row or 1)-1)*pitch-size/2,(required.learned or 0)>=required.max)
            end
        end
    end
    for _,talent in ipairs(tree.talents or {}) do
        local cell=U.New("Button",panel,"BackdropTemplate","talentGuideNode")
        local texture=talent.nativeIcon or talent.icon and "Interface\\Icons\\"..talent.icon
        local cellWidth=texture and size or stride-4
        cell:SetSize(cellWidth,size);cell:SetPoint("TOPLEFT",origin+((talent.col or 1)-1)*stride+(size-cellWidth)/2,-top-((talent.row or 1)-1)*pitch)
        cell:SetFrameLevel(panel:GetFrameLevel()+2)
        cell:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=8})
        cell:SetBackdropBorderColor(1,.75,.22,1)
        cell.icon=cell.icon or cell:CreateTexture(nil,"ARTWORK")
        cell.icon:ClearAllPoints()
        cell.icon:SetPoint("TOPLEFT",2,-2);cell.icon:SetPoint("BOTTOMRIGHT",-2,2)
        cell.icon:SetTexture(texture)
        if not texture then
            local title=U.Label(cell,talent.name,2,-2,cellWidth-4,"GameFontHighlightSmall")
            title:SetJustifyH("CENTER");title:SetHeight(size-14)
        end
        cell.cap=cell.cap or cell:CreateFontString(nil,"OVERLAY","NumberFontNormalSmall")
        cell.cap:ClearAllPoints();cell.cap:SetPoint("BOTTOMRIGHT",-2,2);local target=ranks[talent] or 0
        local scored=target>0 or (talent.learned or 0)>0
        cell.badge=cell.badge or cell:CreateTexture(nil,"ARTWORK",nil,2)
        cell.badge:SetColorTexture(.02,.02,.02,.84)
        cell.badge:ClearAllPoints()
        cell.badge:SetSize(math.min(size-2,30),math.min(size-2,14))
        cell.badge:SetPoint("BOTTOMRIGHT",-1,1)
        cell.badge:SetShown(scored)
        cell.cap:SetText(scored and rankCaption(talent,target) or "")
        cell.icon:SetDesaturated(target==0)
        cell.icon:SetAlpha(scored and 1 or .38)
        if target==0 then cell:SetBackdropBorderColor(.3,.3,.3,1) end
        if talent.focus then cell:SetBackdropBorderColor(.25,.8,1,1) end
        if talent.nextLegal then cell:SetBackdropBorderColor(.25,1,.5,1);cell.icon:SetDesaturated(false);cell.icon:SetAlpha(1) end
        U.Tooltip(cell,talent.name,rankLines(tree,talent,target))
    end
    return panel
end

local providers={{value="all",label="All sources"},{value="wowhead",label="Wowhead Forever"},{value="builds",label="WoW Forever Builds"}}
local function guideOptions(view,provider)
    local width=M.width-16
    local showSource=view=="guides" and ns.Data.wowheadBuilds
    local left=showSource and math.floor(width*.43) or width
    local row=U.Options(M.body,{{value="guides",label="Build guides"},{value="learned",label="My talents"},{value="plan",label="Saved plans"}},view,left,function(value)
        if value=="plan" then M.talentPage="Builds" else M.talentLibraryView=value end
        M.Render()
    end,3)
    row:SetPoint("TOPLEFT",8,M.y)
    local h=row:GetHeight()
    if showSource then
        local source=U.Options(M.body,providers,provider,width-left-20,function(value)
            ns.char.talentProvider=value;M.guideID,M.guidePoint=nil,nil;M.Render()
        end,3)
        source:SetPoint("TOPLEFT",left+28,M.y)
        h=math.max(h,source:GetHeight())
    end
    M.y=M.y-h-6
end
function M.TalentLibrary()
    local view=M.talentLibraryView or "guides"
    local provider=ns.char and ns.char.talentProvider
    if not ns.Data.wowheadBuilds or provider~="builds" and provider~="wowhead" then provider="all" end
    guideOptions(view,provider)
    local width=M.width-16
    if view=="learned" then
        learnedTrees(width,math.max(240,M.scroll:GetHeight()+M.y-20))
        return
    end
    local class
    for _,entry in ipairs(classes) do
        if entry[1]==ns.State.class then class=entry;break end
    end
    if not class then M.Line("Waiting for your character's class.");return end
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
    local alternatives={}
    local function offer(entry,source,activity)
        local selected=provider=="all" or provider==source
        local applies=activity==mode or activity=="both" and (mode=="pve" or mode=="instance")
        if not applies and mode=="raid" then
            applies=entry.raid or source=="builds" and activity=="pve" and entry.title:lower():find("raid",1,true)
        end
        if applies and selected then
            rows[#rows+1]={value=entry.id,label=(entry.source or "WoW Forever Builds").." - "..entry.title}
            if not guide or entry.id==M.guideID then guide=entry end
        elseif applies then alternatives.all=true
        elseif selected then alternatives[activity=="both" and "pve" or activity]=true end
    end
    for _,entry in ipairs((ns.Data.wowheadBuilds or {})[class[1]] or {}) do
        if entry.spec==spec[2] and entry.role==spec[3] then offer(entry,"wowhead",entry.mode) end
    end
    for _,entry in ipairs((ns.Data.referenceBuilds or {})[class[1]] or {}) do
        local matching=entry.spec:lower():gsub("[^%w]","")==target
        if spec[2]=="feral" then
            local bear=entry.title:lower():find("bear",1,true)~=nil
            matching=matching and bear==(spec[3]=="tank")
        end
        local kind=entry.kind=="Endgame PvP" and "pvp" or entry.kind=="Endgame PvE" and "pve"
            or entry.kind=="Dungeon leveling" and "dungeon" or entry.kind=="Duo leveling" and "duo" or "leveling"
        if matching then offer(entry,"builds",kind) end
    end
    local trees,ranks,steps=guideTrees(class[1],guide)
    local height=math.max(380,M.scroll:GetHeight()+M.y-18)
    local hasArt=false
    for _,tree in ipairs(trees) do if tree.icons>0 then hasArt=true end end
    local panel=U.Panel(M.body,width,height,8,M.y,"talentGuideReference")
    local half=math.floor((width-36)/2)
    local status="No verified "..(modeTitles[mode] or "matching").." build for "..spec[1].." in this selection. Reference trees only."
    local saveWidth=0
    local source=guide and (guide.source or "WoW Forever Builds")
    local independent=(mode=="pve" or mode=="leveling") and not (guide and guide.inferred)
    local selectorHeight=28
    if hasArt and U.Button then
        local button=U.Button(panel,M.talentShowNames and "Icons" or "Names",92,function()
            M.talentShowNames=not M.talentShowNames;M.Render()
        end)
        button:SetPoint("BOTTOMLEFT",12,11)
        U.Tooltip(button,"Talent display",{"Switch between graphical trees and complete talent names."})
        saveWidth=100
    end
    T.guideDiagnostic=nil
    if not guide and U.Button then
        -- Keep an unsupported activity empty. Offer an explicit way out
        -- instead of relabeling a different spec, activity or provider.
        local other=alternatives.all and "all" or (mode=="duo" or mode=="dungeon") and alternatives.leveling and "leveling"
            or alternatives.pve and "pve" or alternatives.leveling and "leveling"
        if other then
            local button=U.Button(panel,other=="all" and "Show all sources" or other=="pve" and "View PvE" or "View leveling",164,function()
                if other=="all" then ns.char.talentProvider="all" else M.talentLibraryMode=other end
                M.guideID,M.guidePoint=nil,nil;M.Render()
            end)
            button:SetPoint("BOTTOMLEFT",12+saveWidth,11)
            saveWidth=saveWidth+172
        end
    end
    if guide then
        local selector=U.Cycle(panel,rows,guide.id,half,function(id) M.guideID=id;M.guidePoint=nil;M.Render() end)
        selector:SetPoint("TOPLEFT",12,-9);selector.choiceTitle="Build and source"
        selectorHeight=math.max(selectorHeight,selector:GetHeight())
        local point=M.guideID==guide.id and M.guidePoint or nil
        status="Published guide preview"
        if #steps>0 then
            local last=#steps+9
            local available=math.min(T.Budget(ns.State.level),#steps)
            point=math.min(point or (available>0 and -2 or -1),last)
            if point==-2 and available==0 then point=-1 end
            local selected=point==-1 and #steps or point==-2 and available or point-9
            do
                local full,order,later,bad=T.DecodeRecommendation(guide)
                local check,nextKey,nextIndex=T.GuideStatus(guide,selected)
                status=check
                if bad and bad>selected then
                    status=status.." - Live match stops before point "..bad
                end
                T.guideDiagnostic=guide.id.." / "..selected.." points / "..status..(later and " / "..later or "")
                local report=T.rankReport
                if report then
                    T.guideDiagnostic=T.guideDiagnostic.." / purchased "..report.purchased.." / bonus "..report.bonus..
                        " / budget "..report.budget.." / fallback nodes "..report.fallback
                    for _,c in ipairs(report.currencies) do
                        T.guideDiagnostic=T.guideDiagnostic.." / currency "..c.id.." spent "..tostring(c.spent).." available "..tostring(c.available)
                    end
                end
                local preview=guide
                if point==-2 and full then
                    local personal=T.PersonalPreview(guide,selected,nextIndex,order)
                    if personal then
                        preview=personal
                        -- Preserve the publisher's original levels in the picker.
                        local display,totals,tailored=guideTrees(class[1],personal)
                        trees,ranks=display,totals
                        for i,step in ipairs(steps) do step.node,step.tree=tailored[i].node,tailored[i].tree end
                        if nextKey then nextIndex=T.Total(T.actual)+1 end
                        status="Personalized preview / "..status
                    end
                end
                if T.available and (full or bad and bad>selected) then
                    local button=U.Button(panel,"Save preview",142,function() T.SavePreview(preview,selected) end)
                    button:SetPoint("BOTTOMLEFT",12+saveWidth,11)
                    saveWidth=saveWidth+150
                    U.Tooltip(button,"Save through level "..(selected+9),{"Adds a separate plan. Your draft and active build stay unchanged.",
                        preview.adapted and "Includes your learned ranks in ToonKit's adjusted order." or nil})
                end
                if not full then ns.Forever.Limit(guide.id.." - "..tostring(later)) end
                if nextKey and steps[nextIndex] then steps[nextIndex].node.nextLegal=true end
            end
            if point~=-1 then
                ranks={}
                for _,tree in ipairs(trees) do tree.total=0 end
                for i=1,selected do
                    local step=steps[i]
                    ranks[step.node]=(ranks[step.node] or 0)+1
                    step.tree.total=step.tree.total+1
                end
                steps[selected].node.focus=true
            end
            local total=#steps
            local partial=total<T.Budget(ns.Rules.Cap())
            table.insert(steps,1,{value=-1,label=(partial and "Published core - " or "Full build - ")..total.." points"})
            if available>0 then
                table.insert(steps,1,{value=-2,label="My level ("..ns.State.level..") - "..available.." of "..total.." points"})
            end
            if guide.inferred then
                status=(point==-1 and "Wowhead ranks" or "ToonKit inferred order")..(partial and " - "..total.." point core" or "").."   /   "..status
            end
            local function choose(value) M.guideID=guide.id;M.guidePoint=value;M.Render() end
            local quick=available>0 and U.Button
            local choice=U.Cycle(panel,steps,point,half-(quick and 120 or 0),choose)
            choice:SetPoint("TOPRIGHT",-12,-9);choice.choiceTitle=guide.inferred and "ToonKit inferred preview order" or "Published point order"
            if quick then
                local button=U.Button(panel,point==-2 and (partial and "Core" or "Full build") or "My level",114,function() choose(point==-2 and -1 or -2) end)
                button:SetPoint("TOPLEFT",width-half-12,-9)
                selectorHeight=math.max(selectorHeight,button:GetHeight())
            end
            selectorHeight=math.max(selectorHeight,choice:GetHeight())
        else status="Invalid source order - reference only" end
        if guide.inferred then
            local link=showLink(panel,guide.url,"Wowhead Forever guide",12+saveWidth,half-saveWidth)
            local key=class[1]..":"..spec[2]..":"..(spec[2]=="feral" and spec[3]..":" or "")..mode
            local detail=guidePaths[key] or (mode=="raid" or guide.mode=="both") and guidePaths[key:gsub(":[^:]+$",":pve")]
            local info={"Published allocation. ToonKit infers the level order.","Click to copy the guide address."}
            if detail then table.insert(info,1,detail[2]) end
            U.Tooltip(link,guide.title,info)
            showLink(panel,"https://www.wowhead.com/forever/talent-calc/"..class[2]:lower(),"Forever "..class[2].." calculator",width-half-12,half)
        else
            showLink(panel,"https://wowforeverbuilds.com/guide/"..guide.id,"WoW Forever Builds - point order",12+saveWidth,
                (independent and half or width-24)-saveWidth)
        end
    end
    local labelOffset=guide and selectorHeight+13 or 14
    local label=U.Label(panel,(source and source.."   /   " or "")..status,12,-labelOffset,width-24,"GameFontHighlightSmall")
    if independent then
        local key=class[1]..":"..spec[2]..":"..(spec[2]=="feral" and spec[3]..":" or "")..mode
        local detail=guidePaths[key]
        local fact=ns.Data.editorial.builds[key]
        local base="https://www.wowhead.com/forever/guide/classes/"..class[2]:lower().."/"..spec[2].."/"
        local url=base..(mode=="leveling" and spec[3].."-leveling-tips" or "talent-builds-pve-"..spec[3])
        local caption="Wowhead Forever - Separate guide"
        if fact then
            local page=ns.Data.editorial.pages[fact.page]
            url=page.url
            local note=fact.talent and (fact.talent.." - "..fact.points.." points") or fact.variants and (fact.variants.." raid variants") or spec[1].." raid and dungeon notes"
            caption="Wowhead Forever - "..note
            detail={note,fact.context.." ("..page.revision..")"}
        end
        local link=showLink(panel,url,caption,guide and width-half-12 or 12+saveWidth,guide and half or width-24-saveWidth)
        if detail then U.Tooltip(link,detail[1],{detail[2],"Independent Wowhead reference. Select and copy the URL."}) end
    end
    local y=labelOffset+6+math.ceil(label:GetStringHeight())
    -- Give the longest tree its natural height. The existing journal pager
    -- keeps every row reachable at 720p, including the large-text name view.
    local footer=(guide or independent or hasArt or saveWidth>0) and 48 or 10
    local card=math.max(180,height-y-footer)
    local line=math.ceil(15*(ns.db and ns.db.settings.textScale or 1))+6
    for _,tree in ipairs(trees) do
        if tree.useNames then card=math.max(card,64+#tree.talents*line)
        else
            for _,node in ipairs(tree.talents) do card=math.max(card,73+41*(node.row or 1)) end
        end
    end
    height=y+card+footer
    panel:SetHeight(height)
    local w=math.floor((width-32)/3)
    for i,tree in ipairs(trees) do
        treeCard(panel,class[1],tree,w,card,10+(w+6)*(i-1),-y,ranks)
    end
    M.y=M.y-height
end
