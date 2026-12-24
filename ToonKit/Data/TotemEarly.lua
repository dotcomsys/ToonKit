local addonName, ns = ...
ns.Data.totemPlans=ns.Data.totemPlans or {}
-- Original pull advice. IDs follow LiveForever. EncounterAbilities, ClassAdvice,
-- DungeonMinimaps and Aegis's additional encounter notes supply fight context.
-- https://github.com/Torchlite-bit/Aegis_Forever_Instance_Journal/blob/ec156b0a051611dc627e568c4f0adbe42960d256/Data/Authored/Abilities.lua
-- Additional NPC spell observations are from TotemObservers.lua (Efficient
-- Games, https://efficient.games, CC BY 4.0). They establish possible casts.
-- Each row gives the NPC, damage priority, healing priority and positioning cue.
-- A zero NPC permits journal lookup only. A suggested totem is no guarantee
-- of a dispel, interrupt, immunity or even that the player has learned it.

-- Hall of Thanes
ns.Data.totemPlans[3065]={
    [3493]={261306,"strength","skin","Clear the tomb first. Set up where Faldrim turns on patrol."}, -- Faldrim Anvilmar
    [3495]={261316,"fireRes","fireRes","Cover melee for Fire Nova. Kill the Dark Iron Summoner first."}, -- Magmatus
    [3494]={261311,"strength","skin","Pull Plunder back to the tunnel wall to contain his knockback."}, -- Plunder
    [3496]={261319,"tremor","tremor","Clear the vault room. Keep the party in pulse range for late fear."}, -- Durgen Dirgehammer
    trash={0,"strength","skin","Stage each pull inside the cleared tunnel before the bridge."},
}

-- Ragefire Chasm
ns.Data.totemPlans[389]={
    [2732]={11517,"strength","skin","Plant behind Oggleflint so only the tank faces Cleave."}, -- Oggleflint
    [2733]={11520,"fireRes","fireRes","Cover melee for Fire Nova. Keep the tank inland for Uppercut."}, -- Taragaman the Hungerer
    [2734]={11518,"searing","skin","Interrupt Immolate. Wait for the tank to secure Jergosh before attacking."}, -- Jergosh the Invoker
    [2735]={11519,"poison","poison","Keep Bazzalan's target in range and cure urgent poison directly."}, -- Bazzalan
    trash={0,"strength","skin","Pull back from the lava and place totems on the safe side of the path."},
}

-- Ruins of Lordaeron
ns.Data.totemPlans[2999]={
    [3353]={250483,"poison","poison","Clear the courtyard spiders before catching Witherfang on patrol."}, -- Witherfang
    [3357]={250631,"frostRes","spring","Save mana through the statue waves. Interrupt Life Drain and expect Frost Nova."}, -- The Abandoned
    [3355]={250660,"strength","skin","Set up at a wall. Ease off damage while the Baron stuns the tank."}, -- The Baron
    [3354]={250657,"fireRes","fireRes","Rotate interrupts on Flamestrike. Leave the fire before replacing totems."}, -- Rath'mael
    [3408]={255699,"searing","stream","If the Captain appears in the west, regroup there before engaging."}, -- Lordaeron Captain
    [3411]={256035,"poison","poison","Save a cleanse for Viktor after the fireplace waves."}, -- Viktor the Vile
    [3412]={256097,"strength","skin","Clear Bjork's patrol lane for knockback. Favor melee while his shield is up."}, -- Bjork
    trash={0,"earthbind","skin","Slow the courtyard spiders away from Witherfang's patrol."},
}

-- Wailing Caverns
ns.Data.totemPlans[43]={
    [585]={3671,"tremor","tremor","Set near the healer for Sleep. Save an interrupt for Healing Touch."}, -- Lady Anacondra
    [586]={3669,"tremor","tremor","Cover the party for Slumber. Watch the tank when Cobrahn transforms."}, -- Lord Cobrahn
    [587]={3653,"searing","stream","Pull Kresh to one bank. Conserve mana during Shell Shield."}, -- Kresh
    [588]={3670,"tremor","tremor","Cover Sleep from outside Thunderclap range. Stop Healing Touch."}, -- Lord Pythas
    [589]={3674,"natureRes","natureRes","Space the group around the totem and interrupt Chained Bolt."}, -- Skum
    [590]={3673,"tremor","tremor","Keep the interrupter in range for Sleep so they can stop the heal."}, -- Lord Serpentis
    [591]={5775,"strength","stream","Set up before Grasping Vines so rooted players stay in range."}, -- Verdan the Everliving
    [592]={3654,"tremor","tremor","Refresh at the Disciple after the waves. Cover Terrify and stop Nightmare."}, -- Mutanus the Devourer
    [-5912]={5912,"searing","stream","If the dragon appears, pull it back to the cleared bend in Winding Chasm."}, -- Deviate Faerie Dragon
    trash={0,"strength","stream","Regroup after the cavern jumps before planting on the far side."},
}

-- The Deadmines
ns.Data.totemPlans[36]={
    [2741]={644,"strength","skin","Place by the tank in the Mast Room and prepare for Slam."}, -- Rhahk'Zor
    [3676]={3586,"strength","skin","Keep Johnson's target covered while Pierce Armor is active."}, -- Miner Johnson
    [-642]={642,"tremor","tremor","Cover Terrify while the Shredder is up. Stay for Sneed's exit."}, -- Sneed's Shredder
    [2742]={643,"searing","skin","Let the tank pick up Sneed after ejection. Watch for Disarm."}, -- Sneed
    [2743]={1763,"fireRes","fireRes","Interrupt Molten Metal before it burns and slows a player."}, -- Gilnid
    [2745]={646,"strength","stream","Set before Stomp. Focus Smite's Blackguards while you can act."}, -- Mr. Smite
    [2744]={647,"poison","poison","Face Greenskin away from the group and interrupt Poisoned Harpoon."}, -- Captain Greenskin
    [2746]={645,"searing","stream","Keep the group covered for Acid Splash. Interrupt Cookie's Cooking."}, -- Cookie
    [2747]={639,"strength","skin","Pull the guards together. Keep the tank covered for the second pair."}, -- Edwin VanCleef
    trash={0,"earthbind","skin","Catch runners in the mine tunnels before they reach the next crew."},
}

-- Shadowfang Keep
ns.Data.totemPlans[33]={
    [2748]={3914,"searing","stream","Cover the cell doorway and interrupt Soul Drain on a rooted ally."}, -- Rethilgore
    [2749]={3886,"strength","spring","Set close to Razorclaw's target to support a mana tank through Butcher Drain."}, -- Razorclaw the Butcher
    [-3864]={3864,"strength","skin","Keep ranged players out of Fel Stomp. Heal the tank through the stun."}, -- Fel Steed
    [2750]={3887,"strength","skin","Arrange a curse removal for Veil of Shadow before the tank needs healing."}, -- Baron Silverlaine
    [2751]={4278,"strength","spring","Hold burst during Divine Shield. Interrupt Springvale's Holy Light."}, -- Commander Springvale
    [2752]={4279,"strength","skin","Keep the tank in range as Odo stacks Howling Rage."}, -- Odo the Blindwatcher
    [-3872]={3872,"strength","skin","Plant on the Captain's flank so a slowed tank can hold Cleave away."}, -- Deathsworn Captain
    [2753]={4274,"poison","poison","Cover the tank for Toxic Saliva. Cure directly between pulses if needed."}, -- Fenrus the Devourer
    [-4627]={4627,"strength","spring","After Fenrus, focus one voidwalker at a time to beat Dark Offering."}, -- Arugal's Voidwalker
    [2754]={3927,"strength","skin","Keep support at Nandos's feet as the tank gathers each new worg."}, -- Wolf Master Nandos
    [2755]={4275,"strength","spring","Follow Arugal's teleports. Stop Void Bolt and spare cursed allies."}, -- Archmage Arugal
    trash={0,"strength","skin","Pull the stable mobs into the courtyard and keep healers clear of stomps."},
}

-- Blackfathom Deeps
ns.Data.totemPlans[48]={
    [2916]={4887,"strength","skin","Plant on the bank near the tank and leave room to avoid Trample."}, -- Ghamoo-ra
    [2915]={4831,"frostRes","frostRes","Cover melee for Frost Nova and interrupt Forked Lightning."}, -- Lady Sarevess
    [2914]={6243,"strength","stream","Place between melee and the healer before Net limits movement."}, -- Geilhast
    [2913]={12902,"natureRes","natureRes","Find Jett before planting. Interrupt Lightning Bolt and purge his shield."}, -- Lorgus Jett
    [-12876]={12876,"frostRes","frostRes","Place at the Fathom Stone before summoning. Interrupt Frostbolt."}, -- Baron Aquanis
    [2912]={4830,"strength","stream","Regroup in the Forgotten Pool before engaging. Check everyone's air."}, -- Old Serra'kis
    [2911]={4832,"tremor","tremor","Keep the healer in range for Sleep and interrupt Mind Blast."}, -- Twilight Lord Kelris
    [2910]={4829,"poison","poison","Move clear of Poison Cloud, then cover the tank through Frenzied Rage."}, -- Aku'mai
    trash={0,"strength","spring","Light one brazier at a time and recover mana between waves."},
}

-- Stormwind Stockade
ns.Data.totemPlans[34]={
    [2756]={1696,"strength","skin","Find Targorr's occupied cell first. Cover the tank through his enrage."}, -- Targorr the Dread
    [2757]={1666,"strength","skin","Set inside Kam's doorway. Watch for Shield Slam in Defensive Stance."}, -- Kam Deepfury
    [2758]={1717,"natureRes","natureRes","Interrupt Chain Lightning and purge Bloodlust from the prisoners."}, -- Hamhock
    [-1720]={1720,"earthbind","skin","Set near the cell exit and finish Bruegal before he can run for help."}, -- Bruegal Ironknuckle
    [2759]={1663,"tremor","tremor","Empty the neighboring cells before the first Intimidating Shout."}, -- Dextren Ward
    [2760]={1716,"strength","stream","Leave room for the healer to stand clear of Smoke Bomb."}, -- Bazil Thredd
    trash={0,"earthbind","skin","Slow fleeing prisoners at the doorway and pull one cell at a time."},
}

-- Excavation Site: Wetlands
ns.Data.totemPlans[2998]={
    [3480]={260322,"natureRes","stream","Pull Saltspine onto dry ground and cover the group for Dust Storm."}, -- Saltspine
    [3481]={260325,"tremor","tremor","Clear the grass first. Plant on dry ground before Terrifying Roar."}, -- Shadetooth
    [3644]={260808,"searing","stream","Regroup north of the Lost Dig Site before engaging the Horror."}, -- Highland Horror
    [3482]={260326,"wind","skin","Set to one side of the panel. Pause damage after the tank gets knocked back."}, -- Relic Guardian
    trash={0,"strength","skin","Gather the raptors on dry ground. Cure Infected Wound promptly."},
}

-- City of Dalaran
-- The roster alone supplies no confirmed mechanic for Mana Wraith.
-- https://www.foreverwiki.net/w/Mana_Wraith/
ns.Data.totemPlans[2959]={
    [3298]={245999,"searing","stream","Set on a flank at Krasus' Landing. Dodge the Focal Blast beam."}, -- Arcane Anomaly
    [3299]={246003,"poison","poison","Spread for Fel Timbers. Move out of the fumes before replanting."}, -- Fel Ancient
    [3300]={246008,"wind","spring","Clear the Violet Hold courtyard first or the remaining mobs join in."}, -- Mana Devourer
    [3301]={14689,"strength","skin","Clear both Mana Phantoms in the Path of Renewal before pulling."}, -- Mana Elemental
    [3302]={246017,"wind","stream","Kill the Angry Tomes first. Back out as Malfunction begins."}, -- Unstable Sentinel
    [3303]={246020,"wind","spring","Stay inside the chamber. Sidestep Bounding Mana on both passes."}, -- Shade of the Archmage
    [3310]={247032,"magma","stream","Group the skeletons at the grate. Avoid area damage near controlled adds."}, -- Lyn the Ignored
    [3311]={247126,"strength","skin","Plant at the sewer ritual circle. Purge Unholy Frenzy promptly."}, -- Atrexis the Grave Knight
    [3312]={246931,"strength","stream","If the Wraith appears, support the tank at the pull. Its casts are unconfirmed."}, -- Mana Wraith
    trash={0,"earthbind","skin","Keep the Angry Tomes together and away from the Sentinel."},
}

-- Gnomeregan
-- https://www.wowhead.com/forever/dungeon-journal/gnomeregan/viscous-fallout
ns.Data.totemPlans[90]={
    [2768]={7361,"magma","spring","Hold the trogg waves by Emi. Save mana for Grubbis and Chomper."}, -- Grubbis
    [2769]={7079,"searing","stream","Clear the irradiated floor in the Hall of Gears before setting up."}, -- Viscous Fallout
    [2770]={6235,"natureRes","natureRes","Stand on the flank of the platform and interrupt Megavolt."}, -- Electrocutioner 6000
    [2771]={6229,"strength","skin","Set on the Pummeler's flank so Arcing Smash hits only the tank."}, -- Crowd Pummeler 9-60
    [2772]={7800,"wind","spring","Support the center while the button runner disables bomb machines."}, -- Mekgineer Thermaplugg
    [-6228]={6228,"fireRes","fireRes","Interrupt Fireball and pick up the Ambassador's Burning Servant."}, -- Dark Iron Ambassador
    trash={0,"earthbind","stream","Slow troggs at the cave mouth before they surround Emi."},
}

-- Razorfen Kraul
ns.Data.totemPlans[47]={
    [2773]={6168,"grounding","stream","Set past the short bridge and interrupt Roogug's Lightning Bolt."}, -- Roogug
    [2774]={4424,"wind","spring","Save an interrupt for Chain Heal when the boar spirit joins."}, -- Aggem Thorncurse
    [2775]={4428,"grounding","stream","Clear Jargba's escorts. Prioritize stopping Dominate Mind over Shadow Bolt."}, -- Death Speaker Jargba
    [2776]={4420,"strength","skin","Keep the tank covered and ranged players clear of Thunderclap."}, -- Overlord Ramtusk
    [2777]={4422,"wind","skin","Plant at the opened seal and watch the tank during Rampage."}, -- Agathelos the Raging
    [2778]={4421,"natureRes","spring","Interrupt Chain Bolt. Save burst until Purity ends."}, -- Charlga Razorflank
    [-4425]={4425,"searing","stream","Check the bat cave recess. Pull the Hunter away from the other bats."}, -- Blind Hunter
    [-4842]={4842,"grounding","skin","Interrupt Halmgar's Lightning Bolt and watch for Earth Rumblers."}, -- Earthcaller Halmgar
    trash={0,"strength","skin","Gather the ward keepers at the seal before advancing into the cave."},
}

-- Scarlet Monastery
ns.Data.totemPlans[189]={
    [444]={3983,"searing","stream","Cover players taking steady damage from Shadow Word: Pain."}, -- Interrogator Vishas
    [-6490]={6490,"tremor","tremor","Stay within pulse range for Terrify and watch the victim of Soul Siphon."}, -- Azshir the Sleepless
    [-6488]={6488,"strength","skin","Keep the tank healthy against Execute. Stand clear of Cleave."}, -- Fallen Champion
    [-6489]={6489,"poison","poison","Leave Ironspine's cloud before dropping the next cleansing totem."}, -- Ironspine
    [2779]={4543,"fireRes","fireRes","Cover the front line for Fire Nova. Step away from Flame Spike."}, -- Bloodmage Thalnos
    [446]={3974,"magma","skin","Focus Loksey's hounds and purge Bloodlust. Keep controlled hounds clear."}, -- Houndmaster Loksey
    [447]={6487,"wind","stream","When Doan shields, get behind cover before Detonation."}, -- Arcanist Doan
    [448]={3975,"wind","skin","Leave melee for Whirlwind. Regroup for trainees when Herod falls."}, -- Herod
    [449]={4542,"tremor","tremor","Cover Sleep and Fear in the hidden room. Interrupt Heal."}, -- High Inquisitor Fairbanks
    [450]={3977,"wind","spring","Save mana for the resurrection. Focus Whitemane and stop Heal."}, -- High Inquisitor Whitemane
    [-3976]={3976,"strength","skin","Empty the chapel first. Hold burst while Divine Shield is active."}, -- Scarlet Commander Mograine
    trash={0,"earthbind","skin","Catch runners at the chapel entrance before pulling deeper."},
}

-- The Drowned City
-- https://www.wowhead.com/forever/guide/the-drowned-city-dungeon-overview-location-rewards
-- https://www.method.gg/wow-forever/dungeons/the-drowned-city
ns.Data.totemPlans[2970]={
    [3474]={258905,"strength","skin","Set by the tank at the top of the hill before Monstrous Slam."}, -- Zul'Alai
    [3475]={258924,"wind","spring","Stop the two priestesses healing Var'Taka. Stay off his front."}, -- Var'Taka
    [3476]={260042,"wind","stream","Free the player in the bubble and interrupt Waterbolt Volley."}, -- Captain Dreadrise
    [3478]={0,"magma","spring","Group the Guardians in the amphitheater. Keep area damage off controlled adds."}, -- Deathless Guardians
    [3479]={260274,"tremor","poison","At the serpent change, cover Fear and cleanse the party's poison."}, -- Min'loth the Serpent
    [3511]={270887,"strength","stream","Check air before killing the last Offering. Cover the group for Freeze Water."}, -- Primeval Elemental
    [-264177]={264177,"searing","stream","Isolate Gill on the pool approach and watch his dynamite target."}, -- Gill
    [-264172]={264172,"magma","skin","Let the tank gather Umbra's murlocs. Watch for Rend on the tank."}, -- Umbra
    [-260468]={260468,"strength","skin","Separate Braxton from the pirates and cover the tank through Head Smash."}, -- "Pyromancer" Braxton
    trash={0,"earthbind","skin","Pull Saltseer patrols away from Dreadrise before crossing the altar."},
}

-- Razorfen Downs
-- https://www.method.gg/wow-forever/dungeons/razorfen-downs
ns.Data.totemPlans[129]={
    [2780]={7355,"strength","skin","Refresh at the gong after the spiders. Face Web Spray away from the group."}, -- Tuten'kash
    [2781]={7356,"disease","disease","Set near the idol during the escort. Cure Putrid Stench promptly."}, -- Plaguemaw the Rotting
    [2782]={7357,"fireRes","fireRes","Cover melee for Fire Nova while clearing the skeletons on the Bone Pile."}, -- Mordresh Fire Eye
    [2783]={7354,"wind","spring","Separate the patrol first. Control any ally caught by Dominate Mind."}, -- Ragglesnout
    [2784]={8567,"wind","stream","Stay clear of Glutton's cloud and save healing for the late enrage."}, -- Glutton
    [2785]={7358,"frostRes","frostRes","Keep ranged players outside Frost Nova and focus the Frost Spectres."}, -- Amnennar the Coldbringer
    trash={0,"frostRes","frostRes","Set before the Freezing Spirit packs. Watch for roots as casters retreat."},
}
