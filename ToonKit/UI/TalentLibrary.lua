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
    ["DRUID:restoration:pve"]={"Deep Restoration and Regrowth","Compare a deeper Restoration allocation with Nature’s Grace and Regrowth for a different healing assignment."},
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
    ["PALADIN:holy:pve"]={"Light’s Vigil raid healing","The raid build takes Light’s Vigil alongside healing talents and support from Protection and Retribution."},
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
        M.Line("Waiting for your character’s current talent tree.")
        return
    end
    local columnWidth=math.floor((width-16)/3)
    for treeIndex,tree in ipairs(trees) do
        local panel=U.Panel(M.body,columnWidth,height,8+(treeIndex-1)*(columnWidth+8),M.y,"learnedTalentTree")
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
end

function M.TalentLibrary()
    local view=M.talentLibraryView or "guides"
    options({{value="guides",label="Wowhead guides"},{value="learned",label="My talents"},{value="plan",label="Saved plans"}},view,function(value)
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
    local specIndex=M.talentLibrarySpec or 1
    local spec=class[3][specIndex]
    options(specRows,specIndex,function(value) M.talentLibrarySpec=value;M.Render() end,#specRows)
    local mode=M.talentLibraryMode or "pve"
    options(modes,mode,function(value) M.talentLibraryMode=value;M.Render() end,3)

    local height=math.max(185,M.scroll:GetHeight()+M.y-18)
    local panel=U.Panel(M.body,width,height,8,M.y,"talentGuideReference")
    local title=U.Label(panel,spec[1].." "..class[2].." · "..modeTitles[mode],16,-12,width-32,"GameFontNormalLarge")
    local y=math.ceil(title:GetStringHeight())+20
    local role=U.Label(panel,roleLabels[spec[3]].." · Highlighted tree shows the selected spec",16,-y,width-32,"GameFontHighlightSmall")
    y=y+math.ceil(role:GetStringHeight())+15
    local treeWidth=math.floor((width-48)/3)
    local treeIndex=0
    for _,other in ipairs(class[3]) do
        if other[3]~="tank" or other[2]~="feral" then
            local x=16+treeIndex*(treeWidth+8)
            local tree=U.Panel(panel,treeWidth,45,x,-y,"guideTalentTree")
            local icon=U.New("Frame",tree,nil,"treeIcon");icon:SetSize(24,24);icon:SetPoint("LEFT",9,0)
            icon.art=icon.art or icon:CreateTexture(nil,"ARTWORK");icon.art:SetAllPoints()
            icon.art:SetTexture("Interface\\Icons\\"..other[4])
            local label=U.Label(tree,other[5] or other[1],42,-10,treeWidth-52,"GameFontNormal")
            if spec[2]==other[2] then tree:SetBackdropBorderColor(.87,.64,.27,1);label:SetTextColor(1,.83,.49) end
            treeIndex=treeIndex+1
        end
    end
    local profileKey=class[1]..":"..spec[2]..":"..mode
    if class[1]=="DRUID" and spec[2]=="feral" then profileKey=class[1]..":"..spec[2]..":"..spec[3]..":"..mode end
    local detail=guidePaths[profileKey]
    if detail and height-y>=136 then
        local label=U.Label(panel,detail[1],16,-y-54,width-32,"GameFontNormal")
        U.Label(panel,detail[2],16,-y-59-label:GetStringHeight(),width-32,"GameFontHighlightSmall")
    end
    local base="https://www.wowhead.com/forever/guide/classes/"..class[2]:lower().."/"..spec[2].."/"
    local url=base..(mode=="leveling" and spec[3].."-leveling-tips" or "talent-builds-pve-"..spec[3])
    local source=U.Label(panel,mode=="pvp" and "Wowhead source · PvP section" or "Wowhead source · builds and talent order",
        16,0,width-32,"GameFontHighlightSmall")
    source:ClearAllPoints();source:SetPoint("BOTTOMLEFT",16,40)
    local link=showLink(panel,url,"Copy Wowhead guide address",16,0,width-32)
    link:ClearAllPoints();link:SetPoint("BOTTOMLEFT",16,11)
end
