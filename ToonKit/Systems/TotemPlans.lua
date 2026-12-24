local addonName, ns = ...
-- Encounter tactics are separate from the evidence checks in ClassAdvice.
local P={};ns.TotemPlans=P
local data=ns.Data
-- Rank IDs checked against the 71346 trainer snapshot.
P.spells={
    strength={"Earth","Strength of Earth Totem","Melee strength",8075,8160,8161,10442,25361},
    skin={"Earth","Stoneskin Totem","Melee protection",8071,8154,8155,10406,10407,10408},
    stream={"Water","Healing Stream Totem","Group healing",5394,6375,6377,10462,10463},
    spring={"Water","Mana Spring Totem","Mana recovery",5675,10495,10496,10497},
    wind={"Air","Windfury Totem","For melee allies",8512,10613,10614},
    grace={"Air","Grace of Air Totem","Agility",8835,10627,25359},
    searing={"Fire","Searing Totem","After the tank engages",3599,6363,6364,6365,10437,10438},
    magma={"Fire","Magma Totem","Packs without crowd control",8190,10585,10586,10587},
    tremor={"Earth","Tremor Totem","Fear, charm or sleep",8143},
    poison={"Water","Poison Cleansing Totem","Check for poison",8166},
    disease={"Water","Disease Cleansing Totem","Check for disease",8170},
    fireRes={"Water","Fire Resistance Totem","Fire damage",8184,10537,10538},
    frostRes={"Fire","Frost Resistance Totem","Frost damage",8181,10478,10479},
    natureRes={"Air","Nature Resistance Totem","Nature damage",10595,10600,10601},
    grounding={"Air","Grounding Totem","Eligible targeted spells only",8177},
    earthbind={"Earth","Earthbind Totem","Slow runners",2484},
}
-- No primary NPC in the journal. These many-to-one identities are only
-- for placement advice. Never mark kills or assign loot with these IDs.
-- See SOURCES.md for observed names, event and arena references.
local aliases={
    [2970]={[260202]=3478,[260213]=3478,[268478]=3478},
    [329]={[11121]=2795,[11120]=2796,[11058]=2797},
    [230]={[9027]=230,[9028]=230,[9029]=230,[9030]=230,[9031]=230,[9032]=230,[9476]=2791},
    [289]={[16118]=3055},
    [3001]={[261993]=3504},
}
function P.Get(d,boss)
    if not d or d.kind=="raid" or not d.foreverLive then return end
    local plans=data.totemPlans[d.instanceID]
    if not plans then return end
    if not boss or boss.trash then return plans.trash end
    local plan=plans[boss.id]
    if plan and boss.instanceID==d.instanceID and plan[1]==(boss.npc or 0) then return plan end
end
function P.Alias(d,npc)
    local ids=d and aliases[d.instanceID]
    if not ids or not ids[npc] then return end
    for _,boss in ipairs(d.encounters) do
        if boss.id==ids[npc] and not boss.npc and P.Get(d,boss) then return boss end
    end
end
-- Only exact identities from the pinned cast catalog. Advice remains
-- conditional. A past cast does not establish dispel type or targeting.
local rules={
    {"tremor","Stay in pulse range for fear, charm or sleep.",
        "Fear","Terrify","Terrifying Howl","Terrifying Roar","Frightening Howl","Intimidating Roar","Intimidating Shout","Psychic Scream","Sleep","Crystalline Slumber","Druid's Slumber","Deep Sleep","Deep Slumber","Enchanting Lullaby","Seduction","Dominate Mind","Domination","Repulsive Gaze"},
    {"poison","Check for a dispellable poison. Cleanse urgent cases directly.",
        "Poison","Poison Bolt","Poison Bolt Volley","Poison Cloud","Poison Shock","Poisoned Blades","Poisoned Blood","Poisoned Harpoon","Poisoned Shot","Poisonous Stab","Venom Spit","Venom Sting","Highland Venom","Creeper Venom","Baneful Poison","Leech Poison","Paralyzing Poison","Toxic Saliva","Toxic Spit","Toxic Volley"},
    {"disease","Check for a dispellable disease and keep allies in range.",
        "Dark Plague","Fevered Plague","Ghoul Plague","Plague Cloud","Disease Burst","Disease Cloud","Diseased Shot","Diseased Spit","Rabies","Infected Wound","Infected Bite","Volatile Infection","Biletoad Infection"},
    {"fireRes","Cover fire damage. Move clear of ground effects.",
        "Blast Wave","Fire Blast","Fire Nova","Fire Storm","Fireball","Fireball Volley","Firebolt","Flame Breath","Flame Buffet","Flame Cannon","Flame Lash","Flame Shock","Flame Spike","Flame Spray","Flamestrike","Gout of Flame","Rain of Fire","Scorch","Lava Spout Totem","Inferno Shell"},
    {"frostRes","Cover frost damage. Leave room to move out of area spells.",
        "Blizzard","Chill Nova","Cone of Cold","Frost Nova","Frost Shock","Frost Shot","Frostbolt","Frostbolt Volley","Ice Blast","Ice Nova","Ice Tomb","Icicle","Freeze Solid"},
    {"natureRes","Cover nature damage and give chain spells room to break.",
        "Lightning Bolt","Chain Lightning","Chain Bolt","Forked Lightning","Lightning Cloud","Earth Shock","Wrath"},
    {"grounding","Try on a single hostile spell if eligible. Keep an interrupt ready.",
        "Shadow Bolt","Mana Burn","Polymorph","Hex","Drain Life","Mind Blast","Arcane Missiles","Soul Fire","Curse of Weakness"},
    {"skin","Place by the tank and stand clear of the enemy's front.",
        "Cleave","Mortal Cleave","Sundering Cleave","Wide Slash","Strike","Mortal Strike","Heroic Strike","Shield Slam","Uppercut","Arcing Smash","Thrash","Sinister Strike","Rushing Charge","Berserker Charge","Charge","Knock Away"},
    {"earthbind","If enemies are mobile, cover the escape path and give ranged allies space.",
        "Sprint","Dash","Flee","Enrage","Frenzy","Bloodlust"},
}
for _,rule in ipairs(data.totemPullRules) do
    local entry={rule[1],rule[3],heal=rule[2]}
    for i=4,#rule do entry[#entry+1]=rule[i] end
    rules[#rules+1]=entry
end
local byName,bySpell={},{}
for rank,rule in ipairs(rules) do
    for i=3,#rule do byName[rule[i]]=byName[rule[i]] or rank end
end
for id,name in pairs(data.totemCastNames) do bySpell[id]=byName[name] end
-- Some observations are scripted events. Use identity-based placement
-- cues for the relevant creatures, never treat those events as attacks.
local scripted={
    [36]={{"strength","skin","Pull the craftsman clear of the next workshop group before attacking.",1731}},
    [33]={{"wind","spring","Wait for Arugal to become attackable before committing mana.",10000},
        {"strength","skin","Bring the officer back through the doorway to the tank.",3873}},
    [70]={{"strength","skin","Wait for the earthen to gather at the tank before dropping totems.",7309,7077}},
    [329]={{"wind","spring","Clear the defenders around the crystal before moving on.",10415}},
    [109]={{"earthbind","stream","Intercept the Suppressor along its approach and focus it quickly.",8497}},
    [230]={{"wind","spring","Focus the hostile totem before returning to the pack.",9637},
        {"strength","stream","Keep the Spirit in the main group and leave room to spread.",9178}},
    [429]={{"wind","stream","Swap to the Eye while covering the group's position.",14396}},
    [289]={{"strength","skin","Set up around the tank as the Charger enters the fight.",14568}},
}
local omit={[246748]=true,[7998]=true,[9500]=true,[9503]=true,[9023]=true,[14122]=true,
    [10162]=true,[10799]=true,[263714]=true,[263715]=true,[263716]=true,[263717]=true}
local groups={}
for _,entries in ipairs({scripted,data.totemGroups}) do
    for instance,list in pairs(entries) do
        groups[instance]=groups[instance] or {}
        for index,rule in ipairs(list) do
            for i=4,#rule do groups[instance][rule[i]]={rule=rule,rank=#rules+index+(entries==scripted and 1000 or 0)} end
        end
    end
end
function P.Selectable(id)
    return not (omit[id] or data.totemSkip[id])
end

-- Count each tactic once per creature. A readable current cast outranks
-- historical observations. Multiple enemies casting the same spell count.
function P.Pull(d,enemies)
    if not enemies or not enemies[1] then return end
    local catalog=d and data.totemCasts[d.instanceID]
    local options,seen={}
    local function record(mob,spell,live)
        local rank=bySpell[spell]
        if not rank or seen[rank] then return end
        seen[rank]=true
        local choice=options[rank]
        if not choice then
            local rule=rules[rank]
            choice={key=rule[1],heal=rule.heal,tip=rule[2],weight=0,rank=rank}
            options[rank]=choice
        end
        choice.weight=choice.weight+1
        if not choice.id or live then
            choice.id,choice.npc,choice.live=spell,mob.id,live==true
            choice.source=mob.name or data.totemNpcNames[mob.id] or "Enemy"
            choice.reason=(live and "Casting " or "Possible ")..data.totemCastNames[spell]
        end
    end
    local result={count=#enemies,observed=0}
    for _,mob in ipairs(enemies) do
        seen={}
        local spells=catalog and catalog[mob.id]
        if mob.cast then record(mob,mob.cast,true) end
        if spells then
            result.observed=result.observed+1
            for _,spell in ipairs(spells) do record(mob,spell,false) end
        end
        local group=d and groups[d.instanceID] and groups[d.instanceID][mob.id]
        if group then
            local r=group.rule
            local option=options[group.rank]
            if not option then
                local source=mob.name or data.totemNpcNames[mob.id]
                option={key=r[1],heal=r[2],tip=r[3],source=source,reason="Pull setup",rank=group.rank,weight=0,live=false}
                options[group.rank]=option
            end
            option.weight=option.weight+1
        end
        if mob.id==260801 and d and d.instanceID==2998 then result.hunter=true end
    end
    for _,item in pairs(options) do result[#result+1]=item end
    table.sort(result,function(a,b)
        if a.live~=b.live then return a.live end
        if a.rank<=3 or b.rank<=3 then return a.rank<b.rank end
        if (a.rank<=7)~=(b.rank<=7) then return a.rank<=7 end
        if a.weight~=b.weight then return a.weight>b.weight end
        return a.rank<b.rank
    end)
    return result
end
-- Complement shared counters with an open element appropriate to the role.
function P.Priority(plan,mode)
    local key=plan[mode=="dps" and 2 or 3]
    local slot=P.spells[key][1]
    if mode=="dps" then return key,slot=="Air" and "strength" or "wind" end
    return key,slot=="Water" and "skin" or "stream"
end
-- Keep the preview and the learned-spell display in the same order.
function P.Offer(plan,mode,pack,offer)
    for _,item in ipairs(pack or {}) do
        local key=mode~="dps" and item.heal or item.key
        offer(key,item.reason,item.source.." - "..item.tip)
    end
    if plan and (not pack or pack.observed>0) then
        local first,second=P.Priority(plan,mode)
        offer(first,nil,plan[4])
        offer(second)
    end
end
function P.Summary(plan,pack)
    local function pair(mode)
        local names,slots={},{}
        P.Offer(plan,mode,pack,function(key)
            local spell=P.spells[key]
            if not slots[spell[1]] then
                slots[spell[1]]=true
                names[#names+1]=spell[2]:gsub(" Totem$","")
            end
        end)
        return table.concat(names," + ")
    end
    return "DPS  "..pair("dps").."     /     Healing  "..pair("healer")
end
