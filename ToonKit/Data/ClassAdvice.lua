local addonName, ns = ...
-- Original preparation tips for Forever. Identity keys are the journal instance,
-- boss ID and NPC from LiveForever, independent of ordering and localization.
-- Aegis observations in EncounterAbilities, the Drowned City route in
-- DungeonMinimaps and Forever trainer records inform these rules. See SOURCES.md.
local tremor={name="Tremor Totem",element="Earth",ids={8143},level=18}
local poison={name="Poison Cleansing Totem",element="Water",ids={8166},level=22}
local fire={name="Fire Resistance Totem",element="Water",ids={8184,10537,10538},level=28}
local disease={name="Disease Cleansing Totem",element="Water",ids={8170},level=38}
local sleep={spell=tremor,ability=700,flag="Magic",reason="Sleep",tip="Set it near the healer before the pull so a pulse can wake sleeping party members."}
local cloud={spell=poison,ability=3815,flag="Poison",reason="Poison Cloud",tip="Place it near the group before the cloud. Move out of danger while the totem pulses."}
ns.Data.classAdvice={
    SHAMAN={label="Totems",title="Shaman totems",instances={
        [3065]={
            [3495]={npc=261316,
                {spell=fire,ability=11970,reason="Fire Nova and Combust",tip="Set it within range of melee before the pull for extra fire resistance."}},
            [3496]={npc=261319,
                {spell=tremor,ability=19134,reason="Fear",tip="Place it near the group before engaging Durgen. Keep the area clear in case someone runs before a pulse."}},
        },
        [43]={
            [585]={npc=3671,sleep},
            [588]={npc=3670,sleep},
            [590]={npc=3673,sleep},
        },
        [36]={
            [2744]={npc=647,
                {spell=poison,ability=5208,flag="Poison",reason="Poisoned Harpoon",tip="Interrupt the cast. Set the totem near the party to help if a harpoon lands."}},
        },
        [33]={
            [2753]={npc=4274,
                {spell=poison,ability=7125,flag="Poison",reason="Toxic Saliva",tip="Place it near the tank before Fenrus applies the poison. Watch the tank between pulses."}},
        },
        [48]={
            [2911]={npc=4832,{spell=tremor,ability=8399,flag="Magic",reason=sleep.reason,tip=sleep.tip}},
            [2910]={npc=4829,cloud},
        },
        [2998]={
            [3481]={npc=260325,
                {spell=tremor,ability=14100,reason="Terrifying Roar",tip="Set it close to melee before Shadetooth arrives. Keep the group in range between roars."},
                {spell=disease,reason="Infected Wound from Thicket Hunters",tip="Use it on the raptor pulls leading to Shadetooth if the disease appears."}},
        },
        [189]={
            [-6489]={npc=6489,cloud},
            [449]={npc=4542,
                {spell=tremor,ability=8399,flag="Magic",reason="Sleep and Fear",tip="Set it before the pull to help sleeping or feared allies. Interrupt Fear when possible."}},
        },
        [2970]={
            [3479]={npc=260274,
                {spell=tremor,reason="Fear in serpent form",tip="Place it near the group before the transformation. Keep it in range during the serpent phase."},
                {spell=poison,reason="Party poison in serpent form",tip="Use it for repeated poisons. Cleanse urgent targets directly between pulses."}},
        },
    }},
}

-- Keep each recommendation bound to the specific Forever cast, including its
-- observed flag where relevant. A similarly named ability is not sufficient.
local profiles=ns.Data.classAdvice
local function profile(token,name)
    profiles[token]={label=name.." prep",title=name.." preparation",instances={}}
end
profile("ROGUE","Rogue")
profile("MAGE","Mage")
profile("WARRIOR","Warrior")
profile("PRIEST","Priest")
profile("PALADIN","Paladin")
profile("DRUID","Druid")
profile("HUNTER","Hunter")
profile("WARLOCK","Warlock")

local function spell(name,level,...)
    return {name=name,level=level,ids={...}}
end
local kick=spell("Kick",12,1766,1767,1768,1769)
local counter=spell("Counterspell",24,2139)
local bash=spell("Shield Bash",12,72,1671,1672)
local rage=spell("Berserker Rage",30,18499)
local lesserCurse=spell("Remove Lesser Curse",18,475)
local curse=spell("Remove Curse",24,2782)
local abolish=spell("Abolish Poison",26,2893)
local rejuvenation=spell("Rejuvenation",4,774,1058,1430,2090,2091,3627,8910,9839,9840,9841)
local dispel=spell("Dispel Magic",18,527,988)
local shield=spell("Power Word: Shield",6,17,592,600,3747,6065,6066,10898,10899,10900,10901)
local purify=spell("Purify",8,1152)
local cleanse=spell("Cleanse",42,4987)
local fireAura=spell("Fire Resistance Aura",36,19891,19899,19900)
local mend=spell("Mend Pet",12,136,3111,3661,3662,13542,13543,13544)
local feign=spell("Feign Death",30,5384)
local stone=spell("Create Healthstone",10,6201,6202,5699,11729,11730)
local ward=spell("Shadow Ward",32,6229,11739,11740,28610)
local frost=spell("Frost Resistance Totem",24,8181,10478,10479)
frost.element="Water"

local function add(token,tool,instance,id,npc,ability,flag,reason,tip)
    local instances=profiles[token].instances
    instances[instance]=instances[instance] or {}
    local rules=instances[instance][id] or {npc=npc}
    instances[instance][id]=rules
    rules[#rules+1]={spell=tool,ability=ability,flag=flag,reason=reason,tip=tip}
end

local function interrupt(instance,id,npc,ability,reason,tip)
    add("ROGUE",kick,instance,id,npc,ability,"Interruptible",reason,"Keep enough Energy for Kick. "..tip)
    add("MAGE",counter,instance,id,npc,ability,"Interruptible",reason,"Watch the cast from range. "..tip)
    add("WARRIOR",bash,instance,id,npc,ability,"Interruptible",reason,"Check your shield and stance before the pull. "..tip)
end
interrupt(389,2734,11518,20800,"Immolate","Stop Immolate before the burn lands.")
interrupt(43,585,3671,5187,"Healing Touch","Cover the heal if Sleep takes out the first interrupter.")
interrupt(43,586,3669,5188,"Healing Touch","Save the interrupt for the heal if an ally covers Lightning Bolt.")
interrupt(43,588,3670,5187,"Healing Touch","Call a backup for the heal in case you fall asleep.")
interrupt(43,589,3674,6254,"Chained Bolt","Stop the bolt before it chains through the party.")
interrupt(43,590,3673,6778,"Healing Touch","Prioritize the heal over Lightning Bolt.")
interrupt(43,592,3654,7967,"Naralex's Nightmare","Stop the nightmare before an ally loses control.")
interrupt(36,2743,1763,5213,"Molten Metal","Stop Molten Metal to ease pressure on the healer.")
interrupt(36,2744,647,5208,"Poisoned Harpoon","Stop the harpoon before it poisons an ally.")
interrupt(36,2746,645,5174,"Cookie's Cooking","Cut the cooking cast short.")
interrupt(33,2748,3914,7295,"Soul Drain","Break the drain as soon as it starts.")
interrupt(33,2751,4278,1026,"Holy Light","Stop the heal. Call a backup in case you are stunned.")
interrupt(33,2755,4275,7588,"Void Bolt","Agree on an interrupt order for repeated bolts.")
interrupt(48,2915,4831,8435,"Forked Lightning","Stop the lightning cast. Ask for backup if rooted out of range.")
interrupt(48,2913,12902,12167,"Lightning Bolt","Take turns stopping bolts with another interrupter.")
interrupt(48,-12876,12876,15043,"Frostbolt","Stop Frostbolt before it slows a party member.")
interrupt(48,2911,4832,15587,"Mind Blast","Cover Mind Blast if another interrupter falls asleep.")
interrupt(34,2758,1717,421,"Chain Lightning","Stop the lightning before it jumps to nearby allies.")
interrupt(90,2770,6235,11085,"Chain Bolt","Split interrupts between Chain Bolt and Megavolt.")
interrupt(90,-6228,6228,9053,"Fireball","Take turns interrupting Fireball.")
interrupt(47,2774,4424,14900,"Chain Heal","Save the interrupt for Chain Heal.")
interrupt(47,2775,4428,14515,"Dominate Mind","Prioritize mind control over Shadow Bolt.")
interrupt(47,2778,4421,8292,"Chain Bolt","Stop the bolt before it chains through the group.")
interrupt(189,2779,4543,9613,"Shadow Bolt","Rotate interrupts on Shadow Bolt. Move clear of Fire Nova.")
interrupt(189,447,6487,8988,"Silence","Cover Silence for the healer. Leave Detonation range.")
interrupt(189,449,4542,12039,"Heal","Cover Heal and arrange a second interrupt for Fear.")
interrupt(189,450,3977,12039,"Heal","Save the interrupt for Heal over Holy Smite.")

local function removeCurse(instance,id,npc,ability,reason,tip)
    add("DRUID",curse,instance,id,npc,ability,"Curse",reason,tip)
    add("MAGE",lesserCurse,instance,id,npc,ability,"Curse",reason,tip)
end
removeCurse(389,2734,11518,18267,"Curse of Weakness","Lift the curse from melee attackers while the group covers Immolate.")
removeCurse(33,2750,3887,7068,"Veil of Shadow","Clear the curse on an injured tank before the next large heal.")
removeCurse(33,2755,4275,7621,"Arugal's Curse","Watch for the curse and clear it from the affected ally promptly.")
removeCurse(2959,3310,247032,1304473,"Curse of Thorns","Check cursed allies between Shadow Bolt Volleys.")
removeCurse(189,-6490,6490,5137,"Call of the Grave","Lift the curse when you regain control after Terrify.")
removeCurse(189,-6489,6489,21007,"Curse of Weakness","Move out of the cloud first, then lift the curse on melee attackers.")
removeCurse(189,449,4542,8282,"Curse of Blood","Clear the curse from the ally taking melee hits.")

local function removePoison(instance,id,npc,ability,reason,tip)
    add("DRUID",abolish,instance,id,npc,ability,"Poison",reason,tip)
    add("PALADIN",purify,instance,id,npc,ability,"Poison",reason,tip)
end
removePoison(389,2735,11519,744,"Poison","Watch the tank for poison and remove it when it lands.")
removePoison(36,2744,647,5208,"Poisoned Harpoon","Clean the harpoon target if the interrupt misses.")
removePoison(33,2753,4274,7125,"Toxic Saliva","Check the tank for poison after Fenrus applies saliva.")
removePoison(48,2910,4829,3815,"Poison Cloud","Leave the cloud and cleanse anyone still poisoned.")
removePoison(2959,3299,246003,1240692,"Fel Timbers","Remove the poison from an affected ally and watch for another application.")
removePoison(189,-6489,6489,3815,"Poison Cloud","Move clear, then remove lingering poison.")

local function removeMagic(instance,id,npc,ability,reason,tip)
    add("PRIEST",dispel,instance,id,npc,ability,"Magic",reason,tip)
    add("PALADIN",cleanse,instance,id,npc,ability,"Magic",reason,tip)
end
removeMagic(389,2734,11518,20800,"Immolate","Dispel the burn if Immolate gets past the interrupt.")
for id,npc in pairs({[585]=3671,[588]=3670,[590]=3673}) do
    removeMagic(43,id,npc,700,"Sleep","Wake the healer or the player assigned to stop Healing Touch.")
end
removeMagic(43,592,3654,7967,"Naralex's Nightmare","Free an affected ally if the nightmare cast finishes.")
removeMagic(36,-642,642,7399,"Terrify","Free a feared ally before they can run into another pack.")
removeMagic(33,2751,4278,5588,"Hammer of Justice","Free the stunned interrupter before Holy Light.")
removeMagic(48,2915,4831,865,"Frost Nova","Free a rooted ally who needs to move first.")
removeMagic(48,-12876,12876,15531,"Frost Nova","Clear the root on melee allies stranded out of reach.")
removeMagic(48,2911,4832,8399,"Sleep","Wake the healer first if Sleep lands during Mind Blast pressure.")
removeMagic(2959,3299,246003,1240688,"Entangle","Free a trapped ally who needs to move away from the boss.")
removeMagic(2959,3300,246008,1240738,"Drain Vitality","Check the tank for the magic effect and dispel it if present.")
removeMagic(189,444,3983,2767,"Shadow Word: Pain","Dispel the damage over time on an injured party member.")
removeMagic(189,-6490,6490,7399,"Terrify","Free a feared ally before they reach another group.")
removeMagic(189,2779,4543,8053,"Flame Shock","Remove the lingering burn after you move clear of Fire Nova.")
removeMagic(189,447,6487,13323,"Polymorph","Free a transformed healer if the cast gets through.")
removeMagic(189,449,4542,8399,"Sleep","Wake a sleeping interrupter before the next Heal.")
removeMagic(189,-3976,3976,5589,"Hammer of Justice","Free the stunned ally so they can act again.")

local function fear(instance,id,npc,ability,reason)
    add("WARRIOR",rage,instance,id,npc,ability,nil,reason,"Check your stance. Save Berserker Rage for fear and keep nearby packs clear.")
    if not (profiles.SHAMAN.instances[instance] or {})[id] then
        add("SHAMAN",tremor,instance,id,npc,ability,nil,reason,"Set it close to the group before the pull. Leave space for feared players to run between pulses.")
    end
end
fear(3065,3496,261319,19134,"Intimidating Shout")
fear(2998,3481,260325,14100,"Terrifying Roar")
fear(34,2759,1663,19134,"Intimidating Shout")
fear(36,-642,642,7399,"Terrify")
fear(43,592,3654,7399,"Terrify")
fear(189,-6490,6490,7399,"Terrify")
fear(189,449,4542,12096,"Fear")
add("SHAMAN",poison,389,2735,11519,744,"Poison","Poison","Keep the tank in range for repeated poison applications.")
add("SHAMAN",poison,2959,3299,246003,1240692,"Poison","Fel Timbers","Keep the group in range and directly cleanse urgent poisons between pulses.")
add("SHAMAN",frost,48,2915,4831,865,"Magic","Frost Nova","Place it near melee before the pull. Arrange a dispel for roots.")
add("SHAMAN",frost,48,-12876,12876,15043,"Magic","Frostbolt","Keep the tank in range while the party interrupts Frostbolt.")

local function burst(instance,id,npc,ability,reason)
    add("PALADIN",fireAura,instance,id,npc,ability,nil,reason,"Keep melee in aura range and move clear of the blast.")
    add("WARLOCK",stone,instance,id,npc,ability,nil,reason,"Offer Healthstones before the pull. Move out of the blast and save your stone for recovery.")
    add("PRIEST",shield,instance,id,npc,ability,nil,reason,"Shield an injured ally in danger of the next blast and move clear.")
    add("HUNTER",mend,instance,id,npc,ability,nil,reason,"Call your pet back before the blast. Mend it from safety before sending it in again.")
    if not (profiles.SHAMAN.instances[instance] or {})[id] then
        add("SHAMAN",fire,instance,id,npc,ability,nil,reason,"Set it near melee before the pull and step clear of the blast.")
    end
end
burst(3065,3495,261316,11970,"Fire Nova")
burst(389,2733,11520,11970,"Fire Nova")
burst(189,2779,4543,12470,"Fire Nova")
add("DRUID",rejuvenation,3065,3496,261319,11977,nil,"Rend","Keep a heal ticking on a bleeding ally before Intimidating Shout.")
add("DRUID",rejuvenation,2998,3481,260325,13445,"Bleed","Rend","Refresh the tank's heal before Terrifying Roar.")
add("PRIEST",shield,3065,3494,261311,21055,nil,"Crush Armor","Watch the tank after the armor hit. Shield them if the follow-up damage spikes.")
add("PRIEST",shield,36,2747,639,5200,"Important","VanCleef's Allies","Shield a vulnerable party member if the reinforcements turn on them.")
add("PRIEST",shield,189,447,6487,9435,"Deadly","Detonation","Leave the blast area first. Shield an injured ally still getting clear.")
for _,r in ipairs({{3065,3494,261311,11130},{2998,3482,260326,10101},{90,2772,7800,10101}}) do
    add("HUNTER",feign,r[1],r[2],r[3],r[4],nil,"Knock Away","Pause attacks if the tank is knocked back. Feign Death if the boss turns on you.")
end
add("HUNTER",mend,48,2910,4829,3815,"Poison","Poison Cloud","Recall your pet out of the cloud before mending it.")
add("HUNTER",mend,189,-6489,6489,3815,"Poison","Poison Cloud","Pull your pet out of the cloud. Mend it once clear.")
add("HUNTER",mend,189,448,3975,8989,"Deadly","Whirlwind","Recall your pet for Whirlwind. Mend it at your side until the spin ends.")
add("HUNTER",mend,189,447,6487,9435,"Deadly","Detonation","Call your pet back as you leave the blast. Mend it once you are clear.")
add("WARLOCK",stone,189,447,6487,9435,"Deadly","Detonation","Hand out Healthstones before the pull. Run out for Detonation even with a stone ready.")
add("WARLOCK",stone,36,2747,639,5200,"Important","VanCleef's Allies","Offer a Healthstone to the healer before reinforcements join the fight.")
add("WARLOCK",ward,47,2775,4428,9613,"Interruptible","Shadow Bolt","Use your ward if targeted by a bolt while the group saves interrupts for Dominate Mind.")
add("WARLOCK",ward,2959,3310,247032,17228,"Damage","Shadow Bolt Volley","Protect yourself before a volley to ease group healing.")
add("WARLOCK",ward,189,444,3983,2767,"Magic","Shadow Word: Pain","Protect yourself from the ticking shadow damage while waiting on a dispel.")
