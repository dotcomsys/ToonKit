local addonName, ns = ...
local R={};ns.RotationGuide=R
local slots=5

-- Manual reference order, never an inferred next cast. Names come from the
-- Forever talent library (BuildGuides) and Efficient Games Forever trainers
-- (CC BY 4.0, https://efficient.games, see SOURCES.md). Resolve names to the
-- player's actual ranks and icons. Never substitute a retail spell ID.
local references={
    WARRIOR={
        Arms={"Mortal Strike","Overpower","Execute","Whirlwind","Heroic Strike","Pummel"},
        Fury={"Bloodthirst","Whirlwind","Execute","Death Wish","Pummel","Heroic Strike"},
        Protection={"Shield Slam","Revenge","Shield Block","Sunder Armor","Shield Bash","Thunder Clap"},
    },
    PALADIN={
        Holy={"Holy Shock","Flash of Light","Holy Light","Cleanse","Lay on Hands"},
        Protection={"Holy Shield","Consecration","Judgement","Holy Strike","Hammer of Justice"},
        Retribution={"Judgement","Holy Strike","Hammer of Wrath","Consecration","Exorcism"},
    },
    HUNTER={
        ["Beast Mastery"]={"Bestial Wrath","Intimidation","Arcane Shot","Serpent Sting","Multi-Shot","Rapid Fire"},
        Marksmanship={"Sniper Shot","Aimed Shot","Multi-Shot","Arcane Shot","Rapid Fire","Serpent Sting"},
        Survival={"Raptor Strike","Mongoose Bite","Counterattack","Wing Clip","Explosive Trap","Arcane Shot"},
    },
    ROGUE={
        Assassination={"Mutilate","Rupture","Eviscerate","Cold Blood","Kick","Sinister Strike"},
        Combat={"Sinister Strike","Slice and Dice","Eviscerate","Blade Flurry","Adrenaline Rush","Kick"},
        Subtlety={"Hemorrhage","Ambush","Backstab","Eviscerate","Vanish","Kick"},
    },
    PRIEST={
        Discipline={"Power Word: Shield","Penance","Flash Heal","Power Infusion","Dispel Magic","Heal"},
        Holy={"Prayer of Mending","Renew","Flash Heal","Greater Heal","Heal","Dispel Magic"},
        Shadow={"Shadow Word: Pain","Mind Blast","Mind Flay","Shadow Word: Death","Silence","Smite"},
    },
    SHAMAN={
        Elemental={"Flame Shock","Lightning Bolt","Chain Lightning","Earth Shock","Frost Shock"},
        Enhancement={"Stormstrike","Flame Shock","Earth Shock","Frost Shock","Lightning Bolt"},
        Restoration={"Riptide","Healing Wave","Lesser Healing Wave","Chain Heal","Mana Tide Totem"},
    },
    MAGE={
        Arcane={"Arcane Blast","Arcane Missiles","Arcane Explosion","Arcane Power","Counterspell"},
        Fire={"Fireball","Fire Blast","Scorch","Pyroblast","Combustion","Counterspell"},
        Frost={"Frostbolt","Ice Lance","Cone of Cold","Frost Nova","Ice Barrier","Counterspell"},
    },
    WARLOCK={
        Affliction={"Corruption","Bane of Agony","Siphon Life","Shadow Bolt","Drain Life"},
        Demonology={"Shadow Bolt","Immolate","Corruption","Soul Link","Life Tap"},
        Destruction={"Immolate","Conflagrate","Incinerate","Shadowburn","Shadow Bolt"},
    },
    DRUID={
        Balance={"Moonfire","Insect Swarm","Starfire","Wrath","Barkskin"},
        ["Feral Cat"]={"Shred","Claw","Rip","Primal Bite","Ferocious Bite","Barkskin"},
        ["Feral Bear"]={"Maul","Lacerate","Swipe","Bash","Barkskin"},
        Restoration={"Rejuvenation","Regrowth","Healing Touch","Swiftmend","Wild Growth","Tranquility"},
    },
}

-- Each slot takes the first learned active spell. The labels describe its
-- purpose, not a claim about the target, damage school or current form.
-- Names also checked against Data/ClassAdvice.lua and the Efficient Games
-- trainer observations for Forever 1.60.1.71037 and adjacent builds.
local keys={
    WARRIOR={
        stop={default={"Stop","Pummel","Shield Bash"},Protection={"Stop","Shield Bash","Pummel"}},
        guard={"Guard","Shield Wall","Berserker Rage","Shield Block"},
        Arms={"Burst","Sweeping Strikes","Recklessness"},Fury={"Burst","Death Wish","Recklessness"},
        Protection={"Survive","Last Stand","Berserker Rage"},
    },
    PALADIN={
        stop={"Stun","Hammer of Justice"},guard={"Guard","Divine Shield","Divine Protection","Blessing of Protection"},
        Holy={"Heal","Divine Favor","Lay on Hands"},Protection={"Save","Lay on Hands","Blessing of Protection"},
        Retribution={"Finish","Hammer of Wrath","Exorcism"},
    },
    HUNTER={
        stop={default={"Trap","Freezing Trap"},["Beast Mastery"]={"Control","Intimidation","Freezing Trap"},
            Marksmanship={"Control","Scatter Shot","Freezing Trap"}},guard={"Escape","Feign Death","Disengage"},
        ["Beast Mastery"]={"Burst","Rapid Fire"},Marksmanship={"Burst","Rapid Fire"},
        Survival={"Guard","Deterrence","Disengage"},
    },
    ROGUE={
        stop={"Kick","Kick"},guard={"Guard","Evasion","Vanish"},
        Assassination={"Burst","Cold Blood"},Combat={"Burst","Adrenaline Rush","Blade Flurry"},
        Subtlety={"Reset","Preparation","Vanish"},
    },
    PRIEST={
        stop={default={"Fear","Psychic Scream"},Shadow={"Stop","Silence","Psychic Scream"}},guard={"Threat","Fade"},
        Discipline={"Boost","Power Infusion","Inner Focus"},Holy={"Shield","Power Word: Shield"},
        Shadow={"Burst","Shadow Word: Death","Inner Focus"},
    },
    SHAMAN={
        stop={"Shock","Earth Shock"},guard={"Totem","Grounding Totem","Stoneclaw Totem"},
        Elemental={"Area","Fire Nova","Chain Lightning"},Enhancement={"Power","Rage of the Farseer","Fire Nova"},
        Restoration={"Aid","Mana Tide Totem","Nature's Swiftness"},
    },
    MAGE={
        stop={"Stop","Counterspell"},guard={"Guard","Ice Block","Ice Barrier","Mana Shield"},
        Arcane={"Burst","Arcane Power","Presence of Mind"},
        Fire={"Burst","Combustion","Blast Wave"},Frost={"Reset","Cold Snap","Evocation"},
    },
    WARLOCK={
        stop={"Fear","Howl of Terror","Fear"},guard={"Guard","Shadow Ward"},
        Affliction={"Curse","Amplify Curse","Bane of Doom"},Demonology={"Pet","Fel Domination","Demonic Sacrifice"},
        Destruction={"Burst","Shadowburn","Death Coil"},
    },
    DRUID={
        stop={"Stun","Bash"},guard={"Guard","Barkskin"},
        Balance={"Aid","Innervate","Rebirth"},["Feral Bear"]={"Bear","Frenzied Regeneration","Enrage"},
        ["Feral Cat"]={"Move","Feral Charge","Dash"},Restoration={"Heal","Nature's Swiftness","Tranquility"},
    },
}

local function read(api,method,...)
    -- Some calls return additional fields. None is a fallback for a secret.
    return ns.Safe((ns.API.Call(api,method,...)))
end
local function playerSpell(key)
    local bank=Enum and Enum.SpellBookSpellBank and ns.Safe(Enum.SpellBookSpellBank.Player)
    if type(bank)~="number" then return end
    local info=read("C_Spell","GetSpellInfo",key)
    if type(info)~="table" then return end
    local id,name,icon=ns.Safe(info.spellID),ns.Safe(info.name),ns.Safe(info.iconID)
    if type(id)~="number" or id<=0 or type(name)~="string" or name==""
        or type(key)=="number" and key~=id or type(key)=="string" and key~=name then return end
    if read("C_SpellBook","IsSpellKnown",id,bank)~=true or read("C_Spell","IsSpellPassive",id)~=false then return end
    if type(icon)~="number" then icon=read("C_Spell","GetSpellTexture",id) end
    if type(icon)=="number" and icon>0 then return {id=id,name=name,icon=icon} end
end
local function loadReference(assisted)
    local spec,reason=ns.Talents.RotationSpec()
    R.specReason=reason
    if ns.State.class=="DRUID" and spec=="Feral Combat" then
        spec=ns.Talents.role=="tank" and "Feral Bear" or "Feral Cat"
    end
    local classList=references[ns.State.class]
    local list=classList and classList[spec]
    R.spec=list and spec or nil
    R.spells={};R.keys={};R.assisted=assisted;R.gameList=false
    local priority=keys[ns.State.class]
    local reserved,cache={},{}
    local function lookup(key)
        if cache[key]==nil then cache[key]=playerSpell(key) or false end
        return cache[key]
    end
    if list and priority then
        for column,group in ipairs({priority.stop,priority.guard,priority[spec]}) do
            local choice=group[spec] or group.default or group
            for i=2,#choice do
                local spell=lookup(choice[i])
                if spell and not reserved[spell.id] then
                    spell.tag=choice[1];spell.column=column
                    R.keys[#R.keys+1]=spell
                    reserved[spell.id]=true
                    break
                end
            end
        end
    end
    -- Prefer localized spell IDs supplied by this client when supported.
    -- List order alone never indicates a live next cast.
    local ids=assisted and read("C_AssistedCombat","GetRotationSpells")
    if type(ids)=="table" then
        local seen={}
        for i=1,12 do
            local id=ns.Safe(ids[i])
            if type(id)=="number" and id>0 and not seen[id] then
                local spell=lookup(id)
                if spell then R.spells[#R.spells+1]=spell;seen[id]=true end
                if #R.spells==slots then break end
            end
        end
        if #R.spells>0 then R.gameList=true;return end
    end
    for _,key in ipairs(list or {}) do
        local spell=lookup(key)
        if spell and not reserved[spell.id] then
            R.spells[#R.spells+1]=spell
            reserved[spell.id]=true
        end
        if #R.spells==slots then break end
    end
end

-- Duration APIs are optional on Forever. Use Blizzard's SpellChargeInfo
-- fields only when returned and readable (SpellSharedDocumentation.lua).
-- https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpellSharedDocumentation.lua
-- A duration object can drive a native sweep without exposing its end time.
local function endOf(timer)
    return timer:GetEndTime()
end
local function timing(s,id,info,charge)
    local start,duration,rate,timer,private
    if charge then
        start,duration,rate=ns.Safe(info.cooldownStartTime),ns.Safe(info.cooldownDuration),info.chargeModRate
        timer=read("C_Spell","GetSpellChargeDuration",id)
    else
        start,duration,rate=ns.Safe(info.startTime),ns.Safe(info.duration),info.modRate
        timer=read("C_Spell","GetSpellCooldownDuration",id,false)
    end
    if issecretvalue and issecretvalue(rate) then rate=nil
    elseif rate==nil then rate=1 end
    if timer then
        s.timer=timer
        local ok,expiration=pcall(endOf,timer)
        if ok then
            private=issecretvalue and issecretvalue(expiration)
            if not private and type(expiration)=="number" and expiration<math.huge then s.finish=expiration end
        end
    end
    if type(start)=="number" and start>0 and type(duration)=="number" and duration>0
        and type(rate)=="number" and rate>0 then
        s.start,s.duration,s.rate=start,duration,rate
        -- With a modified rate rely on the client for real-time expiration.
        if not private and not s.finish and rate==1 and start+duration<math.huge then s.finish=start+duration end
    end
end
local function readyState(s,id,cooldownEvent)
    local charges=ns.API.Call("C_Spell","GetSpellCharges",id)
    if issecretvalue and issecretvalue(charges) then return "?" end
    local empty,recharging
    if type(charges)=="table" then
        local count,max=ns.Safe(charges.currentCharges),ns.Safe(charges.maxCharges)
        if type(max)=="number" and max>1 then
            s.capacity=max
            if type(count)=="number" and count>=0 and count<=max then
                s.count=count;empty=count==0
                local active=ns.Safe(charges.isActive)
                recharging=active==true or active==nil and count<max
                    and not (issecretvalue and issecretvalue(charges.isActive))
            end
        end
    end
    local info=read("C_Spell","GetSpellCooldown",id)
    if type(info)~="table" then return "?" end
    local enabled,active=ns.Safe(info.isEnabled),ns.Safe(info.isActive)
    if enabled==false then return "Hold" end
    if enabled~=true then return "?" end
    local start,duration=ns.Safe(info.startTime),ns.Safe(info.duration)
    if active==nil and not (issecretvalue and issecretvalue(info.isActive))
        and type(start)=="number" and type(duration)=="number" then
        if start==0 and duration==0 then active=false
        elseif start>0 and duration>0 then active=true end
    end
    if recharging and (empty or active==false) then
        s.recharging=true
        timing(s,id,charges,true)
        if empty then return "Wait" end
    elseif active==true then
        timing(s,id,info,false)
        return cooldownEvent and ns.Safe(info.isOnGCD)==true and "GCD" or "Wait"
    end
    if active~=false or empty or s.capacity and not s.count then return "?" end
    local usable,power=ns.API.Call("C_Spell","IsSpellUsable",id)
    usable,power=ns.Safe(usable),ns.Safe(power)
    if usable==true then return "Ready" end
    if usable==false then return power==true and "Power" or "Hold" end
    return "?"
end

local function tooltip(cell)
    if not cell.spell then return end
    GameTooltip:SetOwner(cell,"ANCHOR_RIGHT")
    if GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(cell.spell.id)
    else GameTooltip:SetText(cell.spell.name) end
    local hint=cell.suggested and "Suggested by the game."
        or cell.spell.tag and cell.spell.tag.." cooldown for "..R.spec.."."
        or "Reference order. Check your target and effects."
    GameTooltip:AddLine(hint,1,.82,.40,true)
    if cell.capacity then
        GameTooltip:AddLine("Charges  "..(cell.count or "?").." / "..cell.capacity
            ..(cell.recharging and "   Next charge on the timer." or ""),.70,.85,1,true)
    end
    local state=cell.state
    GameTooltip:AddLine(state=="?" and "Cooldown or usability unknown."
        or state=="Power" and "Not enough resources."
        or state=="Hold" and "Currently unavailable."
        or state=="GCD" and "On the global cooldown."
        or state=="Wait" and "Waiting for the cooldown."
        or "Ready checks cooldown and usability only.",.8,.8,.8,true)
    GameTooltip:Show()
end
local width,height=420,80
local function position(f)
    local p=ns.db.settings.positions.rotationGuide
    local scale=ns.db.settings.scale or 1
    f:ClearAllPoints()
    if p then
        f:SetPoint(p.point,UIParent,p.relative,p.x,p.y)
    else
        local x,y=0,190
        if ns.State.class=="SHAMAN" and ns.db.settings.totemGuide~=false then
            -- Keep clear of the totem HUD, its side controls and active row.
            local bottom=math.max(280,math.floor(UIParent:GetHeight()*.315))-44
            if (y+height)*scale>bottom then
                local side=UIParent:GetWidth()*.5-295
                if side>=width*scale then x=-290/scale-width*.5
                else y=math.floor(bottom/scale-height) end
            end
        end
        f:SetPoint("BOTTOM",UIParent,"BOTTOM",x,y)
    end
    f:SetScale(scale)
end
local function text(parent,font)
    local label=parent:CreateFontString(nil,"OVERLAY",font)
    label:SetShadowColor(0,0,0,1);label:SetShadowOffset(1,-1)
    label:SetWordWrap(false);label:SetMaxLines(1)
    return label
end
local function paint(parent,r,g,b,a)
    local t=parent:CreateTexture(nil,"BACKGROUND")
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
local function drag(frame)
    local f=R.frame
    frame:EnableMouse(true);frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart",function()
        if not InCombatLockdown() and (not ns.db.settings.locked or IsControlKeyDown()) then
            f:StartMoving();f.dragging=true
        end
    end)
    frame:SetScript("OnDragStop",function()
        if not f.dragging then return end
        f.dragging=nil;f:StopMovingOrSizing()
        local a,_,b,x,y=f:GetPoint()
        if a and b and x and y then ns.db.settings.positions.rotationGuide={point=a,relative=b,x=x,y=y} end
    end)
end
local function makeCell(parent,key,small)
    local c=CreateFrame("Frame",nil,parent)
    c.small=small
    if small then c:SetSize(28,26);c:EnableMouse(false)
    else
        c:SetSize(key and 52 or 48,76);drag(c)
        c:SetScript("OnEnter",tooltip);c:SetScript("OnLeave",function() GameTooltip:Hide() end)
        c.text=text(c,"GameFontHighlightSmall");c.text:SetPoint("BOTTOM",0,1)
        if key then
            c.heading=text(c,"GameFontNormalSmall")
            c.heading:SetPoint("TOP",0,-3);c.heading:SetWidth(52)
        end
    end
    c.border=paint(c,.38,.30,.18);c.border:SetPoint("CENTER",0,small and 0 or -1)
    c.icon=c:CreateTexture(nil,"ARTWORK");c.icon:SetPoint("TOPLEFT",c.border,"TOPLEFT",2,-2)
    c.icon:SetPoint("BOTTOMRIGHT",c.border,"BOTTOMRIGHT",-2,2);c.icon:SetTexCoord(.07,.93,.07,.93)
    c.cooldown=CreateFrame("Cooldown",nil,c,"CooldownFrameTemplate")
    c.cooldown:SetAllPoints(c.icon);c.cooldown:EnableMouse(false)
    c.cooldown:SetDrawEdge(false);c.cooldown:SetSwipeColor(.015,.012,.01,.72)
    -- A separate overlay keeps counts legible above native swipes.
    local overlay=CreateFrame("Frame",nil,c)
    overlay:SetAllPoints(c.icon);overlay:EnableMouse(false)
    overlay:SetFrameLevel(c.cooldown:GetFrameLevel()+1)
    c.number=text(overlay,small and "GameFontHighlightSmall" or "GameFontNormal")
    c.number:SetPoint("CENTER",0,small and 0 or 2)
    c.charges=text(overlay,"GameFontHighlightSmall")
    c.charges:SetPoint("BOTTOMRIGHT",1,-1)
    return c
end
local function create()
    local f=CreateFrame("Frame",nil,UIParent)
    R.frame=f;f.cells={};f.keyCells={}
    f:SetSize(width,height);f:SetMovable(true);f:SetClampedToScreen(true);f:SetFrameStrata("MEDIUM")
    drag(f);position(f)
    paint(f,.035,.026,.018,.85):SetAllPoints()
    local trim=paint(f,.82,.61,.3,.8);trim:SetPoint("TOPLEFT");trim:SetPoint("TOPRIGHT");trim:SetHeight(1)
    f.separator=paint(f,.68,.52,.35,.54)
    f.separator:SetPoint("LEFT",252,0);f.separator:SetSize(1,66)
    f.title=text(f,"GameFontNormalSmall")
    f.title:SetPoint("TOPLEFT",6,-5);f.title:SetWidth(240)
    for i=1,slots do f.cells[i]=makeCell(f) end
    for i=1,3 do f.keyCells[i]=makeCell(f,true) end
    return f
end
local function createMirror()
    local f=CreateFrame("Frame",nil,UIParent)
    R.playerFrame=f;f:Hide();f:EnableMouse(false);f:SetFrameStrata("MEDIUM")
    f:SetFrameLevel(18);f.cells={}
    paint(f,.035,.026,.018,.85):SetAllPoints()
    for i=1,3 do
        local c=makeCell(f,true,true);f.cells[i]=c
        c:SetPoint("LEFT",3+(i-1)*32,0)
    end
    return f
end
local function enabled()
    return ns.db and ns.db.settings.rotationGuide==true and references[ns.State.class] and ns.API.Client().supported
end
local function placeMirror()
    local f=R.playerFrame
    if not f then return end
    local badges=ns.TotemBadges
    if not enabled() or ns.db.settings.rotationUnits==false or not R.keys or #R.keys==0
        or not badges or not badges.PlacePlayer then f:Hide();return end
    f:SetSize(#R.keys*32+2,28)
    -- Include this rectangle in the same pass that places totem badges.
    f:Show()
    f:SetShown(badges.PlacePlayer(f,f:GetWidth(),f:GetHeight())==true)
end
R.PlacePlayer=placeMirror

local roleColors={{.42,.82,1},{.39,.91,.75},{1,.64,.38}}
local function clockText(c,now)
    local left=now and c.finish and math.ceil(c.finish-now)
    local label=""
    if left and left>0 then
        if not c.small and left>=60 and left<600 then label=string.format("%d:%02d",math.floor(left/60),left%60)
        elseif left>=3600 then label=math.ceil(left/3600).."h"
        elseif left>=60 then label=math.ceil(left/60).."m"
        else label=tostring(left) end
    end
    if c.number:GetText()~=label then c.number:SetText(label) end
    return left and left>0
end
local function display(c,spell,s,suggested,now)
    c.spell=spell;c.suggested=suggested==true
    c:SetShown(spell~=nil)
    if not spell then c.finish=nil;return end
    c.state,c.count,c.capacity,c.recharging=s.state,s.count,s.capacity,s.recharging
    c.finish=s.finish
    local size=c.small and 26 or suggested and 42 or 36
    c.border:SetSize(size,size);c.icon:SetTexture(spell.icon)
    local role=roleColors[spell.column]
    if c.heading then
        c.heading:SetText(spell.tag);c.heading:SetTextColor(unpack(role))
    end
    if suggested then c.border:SetColorTexture(1,.8,.16,1)
    elseif c.small and s.state=="Ready" then c.border:SetColorTexture(.45,.93,.51,1)
    elseif role then c.border:SetColorTexture(role[1],role[2],role[3],.85)
    else c.border:SetColorTexture(.55,.45,.28,1) end
    c.icon:SetDesaturated(s.state=="Hold" or s.state=="Power" or s.state=="?")
    if c.text then
        c.text:SetText(s.state)
        if s.state=="Ready" then c.text:SetTextColor(.55,1,.55)
        elseif s.state=="Power" then c.text:SetTextColor(.5,.78,1)
        else c.text:SetTextColor(.94,.81,.59) end
    end
    local numeric=clockText(c,now)
    if numeric then R.countdowns[#R.countdowns+1]=c end
    c.charges:SetText(s.capacity and (s.count or "?") or "")
    c.charges:SetShown(not (c.small and numeric))
    local cd=c.cooldown
    cd:Clear()
    cd:SetHideCountdownNumbers(numeric==true or c.small==true)
    if s.timer and cd.SetCooldownFromDurationObject then cd:SetCooldownFromDurationObject(s.timer,true)
    elseif s.start then cd:SetCooldown(s.start,s.duration,s.rate) end
end
local function stopTimer()
    if R.ticker then R.ticker:Cancel();R.ticker=nil end
end
local function tick()
    if not enabled() then stopTimer();return end
    local now=ns.Safe(GetTime())
    if type(now)~="number" then stopTimer();R.Update();return end
    -- Only repaint digits. Spellbook, cooldown and native placement reads
    -- stay event-driven, with a single refresh when a public timer expires.
    for _,cell in ipairs(R.countdowns) do
        if not clockText(cell,now) then R.Update();return end
    end
end
function R.Update()
    if not enabled() then
        stopTimer()
        if R.frame then R.frame:Hide() end
        if R.playerFrame then R.playerFrame:Hide() end
        R.spells,R.keys,R.countdowns,R.cooldownEvent=nil,nil,nil,nil
        return
    end
    local assisted=read("C_AssistedCombat","IsAvailable")==true
    if not R.spells or R.assisted~=assisted then loadReference(assisted) end
    local native
    if assisted then
        local id=read("C_AssistedCombat","GetNextCastSpell",false)
        if type(id)=="number" and id>0 then native=playerSpell(id) end
    end
    local f=R.frame or create()
    local visible,onLeft,side={},{},{}
    if native then visible[1]=native;onLeft[native.id]=true end
    for _,spell in ipairs(R.spells) do
        if #visible==slots then break end
        if not onLeft[spell.id] then visible[#visible+1]=spell;onLeft[spell.id]=true end
    end
    for _,spell in ipairs(R.keys) do
        if not onLeft[spell.id] then side[#side+1]=spell end
    end
    if not f.dragging and (f.lastClass~=ns.State.class or f.lastTotems~=ns.db.settings.totemGuide) then
        position(f);f.lastClass=ns.State.class;f.lastTotems=ns.db.settings.totemGuide
    end
    f:SetSize(#side>0 and width or 252,(#visible>0 or #R.keys>0) and height or 24)
    f.separator:SetShown(#side>0)
    f.title:SetText(native and "Next   "..native.name or R.gameList and "Game rotation   /   Reference"
        or #visible>0 and R.spec.."   /   Reference"
        or R.spec and "No known reference spells" or R.specReason)
    f.title:SetTextColor(1,native and .85 or .79,native and .22 or .53)
    local now=ns.Safe(GetTime())
    if type(now)~="number" then now=nil end
    R.countdowns={}
    local states={}
    local function state(spell)
        if not spell then return end
        local s=states[spell.id]
        if not s then
            s={};s.state=readyState(s,spell.id,R.cooldownEvent);states[spell.id]=s
        end
        return s
    end
    for i,c in ipairs(f.cells) do
        local spell=visible[i]
        if spell and c.total~=#visible then
            c.total=#visible;c:ClearAllPoints()
            c:SetPoint("LEFT",102+(i-(#visible+1)/2)*48,0)
        end
        display(c,spell,state(spell),spell and spell==native,now)
    end
    for i,c in ipairs(f.keyCells) do
        local spell=side[i]
        if spell and c.total~=#side then
            c.total=#side;c:ClearAllPoints()
            c:SetPoint("LEFT",310+(i-(#side+1)/2)*54,0)
        end
        display(c,spell,state(spell),false,now)
    end
    if ns.db.settings.rotationUnits~=false and #R.keys>0 and ns.TotemBadges and ns.TotemBadges.PlacePlayer then
        local mirror=R.playerFrame or createMirror()
        for i,c in ipairs(mirror.cells) do
            local spell=R.keys[i]
            display(c,spell,state(spell),false,now)
        end
    end
    if R.layoutDirty or R.keyCount~=#R.keys then
        placeMirror();R.layoutDirty=nil;R.keyCount=#R.keys
    end
    if #R.countdowns==0 then stopTimer()
    elseif not R.ticker and C_Timer and C_Timer.NewTicker then R.ticker=C_Timer.NewTicker(.25,tick) end
    R.cooldownEvent=nil
    f:Show()
end
local function queue()
    if enabled() and C_Timer and C_Timer.After then ns.After("rotationGuide",R.Update,.08) end
end
local function rebuild()
    R.spells=nil;R.layoutDirty=true
    if enabled() or R.frame and R.frame:IsShown() then R.Update() end
end
ns.Listen("SETTINGS_CHANGED",function(key)
    if key=="rotationGuide" or key=="rotationUnits" or key=="totemGuide" or key=="scale" or key==nil then
        if R.frame then position(R.frame) end
        rebuild()
    end
end)
ns.Listen("STATE_CHANGED",function(kind) if ns.Changed(kind,"identity","talents") then rebuild() end end)
ns.On("PLAYER_ENTERING_WORLD",rebuild)
ns.On("SPELLS_CHANGED",function() R.spells=nil;queue() end)
ns.On("SPELL_UPDATE_COOLDOWN",function()
    if enabled() then R.cooldownEvent=true;queue() end
end)
for _,event in ipairs({"UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","EDIT_MODE_LAYOUTS_UPDATED",
    "GROUP_ROSTER_UPDATE","PLAYER_TARGET_CHANGED","INSTANCE_ENCOUNTER_ENGAGE_UNIT","PLAYER_REGEN_ENABLED","UNIT_PET"}) do
    ns.On(event,function()
        if not enabled() then return end
        R.layoutDirty=true
        if R.frame and not R.frame.dragging and (event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED") then
            position(R.frame)
        end
        queue()
    end)
end
for _,event in ipairs({"SPELL_UPDATE_CHARGES","SPELL_UPDATE_USABLE",
    "ASSISTED_COMBAT_ACTION_SPELL_CAST","PLAYER_REGEN_DISABLED"}) do
    ns.On(event,queue)
end
