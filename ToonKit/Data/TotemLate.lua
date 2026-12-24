local addonName, ns = ...
ns.Data.totemPlans=ns.Data.totemPlans or {}

-- Priorities for damage and healing, followed by a positioning or timing cue.
-- Encounter and creature IDs follow LiveForever. Cues use observed NPC spells
-- and route notes from DungeonMinimaps. A zero NPC is an encounter-only plan.

-- Stratholme
-- https://azeroth.wiki/forever/dungeons/stratholme/balnazzar
ns.Data.totemPlans[329]={
    [473]={10558,"tremor","tremor","Place by ranged before Lullaby. Keep the healer near its pulses."}, -- Hearthsinger Forresten
    [474]={10808,"wind","skin","Hold melee on Timmy during Enrage. Watch the tank for Ravenous Claw."}, -- Timmy the Cruel
    [476]={11032,"strength","spring","Stand clear of Ground Smash and save an interrupt for Holy Light."}, -- Malor the Zealous
    [475]={10997,"earthbind","stream","Cover the riflemen's approach. Recheck tank range after Knock Away."}, -- Cannon Master Willey
    [477]={10811,"fireRes","fireRes","Drop before Pyroblast. Pull back from Galford for Fire Nova."}, -- Archivist Galford
    [478]={10813,"tremor","tremor","Refresh as Dathrohan transforms for Sleep and Psychic Scream."}, -- Balnazzar
    [472]={10516,"frostRes","frostRes","Place before the pull so Frost Nova cannot strand you out of range."}, -- The Unforgiven
    [479]={10436,"strength","stream","Track the possessed ally and stop hitting them when control breaks."}, -- Baroness Anastari
    [480]={10437,"wind","skin","Stay in tank range through Encasing Webs. Pick up the scarabs."}, -- Nerub'enkan
    [481]={10438,"frostRes","frostRes","Spread near the totem for Ice Tomb. Interrupt Drain Mana."}, -- Maleki the Pallid
    [482]={10435,"wind","stream","Anchor at the Slaughter Square gate and regroup after Mighty Blow."}, -- Magistrate Barthilas
    [483]={10439,"skin","stream","Drop outside Trample range. Keep the spot clear for the undead wave."}, -- Ramstein the Gorger
    [484]={10440,"strength","stream","Stay off Rivendare's front. Switch to skeletons before he heals."}, -- Baron Rivendare
    [2795]={0,"skin","stream","Set near the tank before lifting the plans for Corruption."}, -- Black Guard Swordsmith
    [2796]={0,"wind","spring","Clear the approach to the Sweet Serenity plans before touching them."}, -- Crimson Hammersmith
    [2797]={0,"strength","skin","Group around the tobacco box before anyone triggers the fight."}, -- Ezra Grimm
    [2798]={11143,"tremor","tremor","Plant near the third mailbox before opening it. Expect Fear."}, -- Postmaster Malown
    [2799]={10393,"wind","stream","If Skul is up, bring him back to a cleared stretch of street."}, -- Skul
    [2800]={10809,"strength","stream","Keep Stonespine's Rend target in healing range as the group moves."}, -- Stonespine
    [-16101]={16101,"skin","spring","Cover both melee targets and agree which sibling to focus first."}, -- Jarien and Sothos
    trash={0,"earthbind","spring","Pull street packs back from the next crossroads before dropping totems."},
}

-- Sunken Temple
ns.Data.totemPlans[109]={
    [3582]={8580,"skin","stream","Regroup below the statue gallery before the first Ground Tremor."}, -- Atal'alarion
    [3583]={8443,"strength","spring","Recenter between flame runs so blood carriers stay in range."}, -- Avatar of Hakkar
    [3584]={5709,"tremor","tremor","Clear the dragonkin first. Place near the tank for Deep Slumber."}, -- Shade of Eranikus
    [3585]={5722,"natureRes","stream","Stand on Hazzas's flank with space behind you for Wing Flap."}, -- Hazzas
    [3586]={5719,"wind","natureRes","Follow melee to Morphaz's side and keep Acid Breath facing away."}, -- Morphaz
    [3587]={5720,"natureRes","stream","Keep Weaver between the party and the pit for Wing Flap."}, -- Weaver
    [3588]={5721,"wind","natureRes","Fight at the outer wall so Wing Flap sends you away from the hole."}, -- Dreamscythe
    [3589]={5710,"fireRes","fireRes","Move out of Flamestrike and interrupt Healing Wave before a Hex."}, -- Jammal'an the Prophet
    [-5711]={5711,"grounding","spring","Cover Ogom's Shadow Bolt while another player watches the Prophet."}, -- Ogom the Wretched
    [-5713]={5713,"strength","skin","Pull Gasher away from the gallery stairs before melee close in."}, -- Gasher
    [-5715]={5715,"grounding","stream","Watch for Shadow Bolt. Gather Hukku's Guardians at the tank."}, -- Hukku
    [-5714]={5714,"wind","skin","Stand to Loro's side to avoid his shield while buffing melee."}, -- Loro
    [-5717]={5717,"strength","spring","Destroy Mijan's Healing Ward and interrupt Healing Wave."}, -- Mijan
    [-5712]={5712,"natureRes","natureRes","Spread for Chain Lightning. Destroy the Skeleton Totem first."}, -- Zolo
    [-5716]={5716,"wind","skin","Keep Zul'Lor facing away. Watch the tank while Frailty is up."}, -- Zul'Lor
    trash={0,"earthbind","stream","Stop gallery pulls short of the next stair and keep the pit clear."},
}

-- Blackrock Depths
-- https://azeroth.wiki/forever/dungeons/blackrock-depths/ring-of-law
-- https://questcorehq.com/wowdb/forever/quest/9015/the-challenge
ns.Data.totemPlans[230]={
    [227]={9018,"tremor","tremor","Set in the cleared cell block before Psychic Scream. Stop Mana Burn."}, -- High Interrogator Gerstahn
    [228]={9025,"wind","stream","Drop near Roccor's flank and back out for Ground Tremor."}, -- Lord Roccor
    [229]={9319,"strength","skin","Keep the healer clear of Pummel when Grebmar gains Bloodlust."}, -- Houndmaster Grebmar
    [230]={0,"magma","spring","Group waves on the grate. Use area damage only on uncontrolled mobs."}, -- Ring of Law
    [231]={9024,"fireRes","fireRes","Destroy Loregrain's Scorching Totem before the next Molten Blast."}, -- Pyromancer Loregrain
    [232]={9017,"fireRes","fireRes","Keep your back to solid ground for Mighty Blow. Leave Fire Storm."}, -- Lord Incendius
    [233]={9041,"frostRes","frostRes","Set between the tank and healer before Stilgiss casts Frost Nova."}, -- Warder Stilgiss
    [234]={9056,"wind","spring","Heal from outside Kick range. Interrupt Fineous's Holy Light."}, -- Fineous Darkvire
    [235]={9016,"strength","stream","Mark a spot at Bael'Gar's side for the tank to collect his spawn."}, -- Bael'Gar
    [236]={9033,"wind","skin","Stay near the tank while Angerforge stacks Sunder Armor."}, -- General Angerforge
    [237]={8983,"natureRes","natureRes","Clear the Manufactory first. Space out for Chain Lightning."}, -- Golem Lord Argelmach
    [238]={9537,"fireRes","fireRes","Set at the last keg. Face Hurley's Flame Breath away from the bar."}, -- Hurley Blackbreath
    [239]={9502,"fireRes","stream","Stay off the door line for Mighty Blow and cover Fireball Volley."}, -- Phalanx
    [240]={9543,"strength","skin","Draw Ribbly clear of patrons before Hamstring limits movement."}, -- Ribbly Screwspigot
    [241]={9499,"grounding","spring","Buy the ales first. Clear a retreat lane before engaging Plugger."}, -- Plugger Spazzring
    [2791]={0,"wind","skin","Regroup by the tank before opening the twelfth coffer for Doomgrip."}, -- The Vault
    [242]={9156,"strength","spring","Place near Flamelash and intercept the spirits before they reach him."}, -- Ambassador Flamelash
    [243]={9039,"wind","spring","Refresh between opponents. Pick up voidwalkers before the next wave."}, -- The Seven
    [244]={9938,"fireRes","fireRes","Set between the statue jets and stay back for War Stomp."}, -- Magmus
    [2789]={8929,"wind","spring","Keep damage on the Emperor and interrupt Moira's Heal to spare her."}, -- Princess Moira Bronzebeard
    [2790]={9019,"fireRes","fireRes","Cover melee during Avatar of Flame. Leave Moira out of area damage."}, -- Emperor Dagran Thaurissan
    [-9027]={9027,"strength","stream","Step away during Whirlwind. Heal the tank before Mortal Strike."}, -- Gorosh the Dervish
    [-9028]={9028,"wind","skin","Place at Grizzle's side. Keep the healer clear of Ground Tremor."}, -- Grizzle
    [-9029]={9029,"strength","stream","Keep melee covered while Eviscerator's Anti-Magic Shield is up."}, -- Eviscerator
    [-9030]={9030,"grounding","spring","Spread for Arcane Explosion. Call out any Polymorph on the healer."}, -- Ok'thor the Breaker
    [-9031]={9031,"wind","spring","Refill mana after the waves and call for curse removal on Anub'shiah."}, -- Anub'shiah
    [-9032]={9032,"poison","poison","Set near melee before Web Explosion. Cure Paralyzing Poison promptly."}, -- Hedrum the Creeper
    [-8923]={8923,"strength","skin","If Panzor appears, pull him away from uncleared workshop packs."}, -- Panzor the Invincible
    [-16059]={16059,"earthbind","stream","Guard the escape lane if Theldren's gladiators turn on ranged."}, -- Theldren
    trash={0,"skin","spring","Pull a workshop group around a corner before advancing toward Argelmach."},
}

-- Dire Maul
ns.Data.totemPlans[429]={
    [343]={11490,"wind","stream","Place close enough to the altar to heal the Sacrifice target."}, -- Zevrim Thornhoof
    [344]={13280,"strength","stream","Move out of Massive Geyser and bring hydrolings back to the tank."}, -- Hydrospawn
    [345]={14327,"grounding","stream","Spread near the healer and interrupt Void Bolt when possible."}, -- Lethtendris
    [2792]={14354,"fireRes","fireRes","Let Pusillin stop before placing. Stay out of Blast Wave range."}, -- Pusillin
    [346]={11492,"wind","spring","Keep melee covered across form changes and stop Wild Regeneration."}, -- Alzzin the Wildshaper
    [362]={14326,"strength","skin","On a kill run, regroup after Shield Charge. Skip him for tribute."}, -- Guard Mol'dar
    [363]={14322,"wind","stream","If fighting Kreeg, pull him away from the other north wing ogres."}, -- Stomper Kreeg
    [364]={14321,"skin","stream","Keep the tank against a wall for Knock Away if engaging Fengus."}, -- Guard Fengus
    [365]={14323,"strength","skin","Leave the trap lane clear. Only place near Slip'kik if fighting him."}, -- Guard Slip'kik
    [366]={14325,"tremor","tremor","On a kill pull, clear a retreat path for Intimidating Shout."}, -- Captain Kromcrush
    [367]={14324,"grounding","spring","For tribute, hold damage on Cho'Rush while the party kills Gordok."}, -- Cho'Rush the Observer
    [368]={11501,"wind","stream","Regroup after Berserker Charge. Keep the tank up through Mortal Strike."}, -- King Gordok
    [350]={11489,"strength","skin","Clear patrolling Ancients first. Stay out of Tendris's path."}, -- Tendris Warpwood
    [347]={11488,"fireRes","stream","Reposition when Ravenoak drops an Immolation Trap. Avoid Volley."}, -- Illyanna Ravenoak
    [348]={11487,"tremor","tremor","Stay near a pulse for Dominate Mind. Interrupt Mind Flay."}, -- Magister Kalendris
    [349]={11496,"wind","stream","Set at the prison after the last pylon. Switch to the eyes quickly."}, -- Immol'thar
    [361]={11486,"strength","spring","Place outside Whirlwind reach and stagger heals around Counterspell."}, -- Prince Tortheldrin
    [2793]={14506,"wind","spring","Save mana through the Dreadsteed ritual and refresh as the lord arrives."}, -- Lord Hel'nurath
    [2794]={11467,"strength","skin","Pull Tsu'zee onto cleared ground before advancing through the west wing."}, -- Tsu'zee
    trash={0,"wind","spring","Keep damaging totems away from guards on the north wing tribute route."},
}

-- Blackmaw Hold
ns.Data.totemPlans[2974]={
    [3315]={247195,"tremor","tremor","Clear the pond edge and drop before Withermaw's Intimidating Roar."}, -- Withermaw
    [3316]={247206,"magma","stream","Bring imps to the tank. Hold Magma while any are controlled."}, -- Impaan the Imprisoner
    [3322]={247198,"wind","skin","Wait for the last Ritualist to fall. Stay off the log during Stomp."}, -- Bonesnout the Unbroken
    [3323]={247207,"strength","stream","Set on the red hall's edge and back away as Whirlwind starts."}, -- Blackmaw Behemoth
    [3327]={247209,"natureRes","natureRes","Clear Devotees in the green room. Spread and interrupt Chain Lightning."}, -- Elder Shaman Bloodmane
    [3334]={247234,"tremor","tremor","Set by the purple circle for Fear and leave room for Nightmare Detonation."}, -- Varrox Bleakhoof
    [3336]={247231,"fireRes","fireRes","Place outside the hut before speaking to Bramblesnap. Avoid Fire Nova."}, -- Unbound Spirit
    [-269104]={269104,"wind","stream","Hold the Wanderer south of Bonesnout. Watch Moonfire during Enrage."}, -- Moontouched Wanderer
    [-269111]={269111,"strength","spring","If Gortek is near the skull, separate him from Varrox's circle."}, -- Gortek the Apprentice
    [-250034]={250034,"wind","stream","Drop before Web. Regroup at the tank if she uses Sneak."}, -- Tunnelweb Matriarch
    trash={0,"skin","spring","Pull one group off the log walkway before pushing into the thicket."},
}

-- Blackrock Spire
-- https://www.warcrafttavern.com/forever/guides/lower-blackrock-spire
-- https://azeroth.wiki/forever/dungeons/blackrock-spire
ns.Data.totemPlans[229]={
    [267]={9196,"strength","skin","Tank Omokk against a wall so Knock Away keeps him near melee."}, -- Highlord Omokk
    [268]={9236,"grounding","spring","Cover the healer for Hex. Save a curse removal for Curse of Blood."}, -- Shadow Hunter Vosh'gajin
    [269]={9237,"wind","skin","Drop on Voone's flank and cast heals beyond Snap Kick range."}, -- War Master Voone
    [270]={10596,"strength","stream","Stay near the ally caught in Crystallize as spiderlings gather."}, -- Mother Smolderweb
    [271]={10584,"tremor","tremor","Refresh by the skull pile after the ogre waves for Intimidating Roar."}, -- Urok Doomhowl
    [272]={9736,"wind","stream","Avoid stacking for Stun Bomb. Stay near players caught in Hooked Net."}, -- Quartermaster Zigris
    [274]={10220,"strength","spring","Cover the Rend target and save mana for Gizrul after Halycon falls."}, -- Halycon
    [273]={10268,"wind","skin","Refresh immediately after Halycon. Watch the tank for Fatal Bite."}, -- Gizrul the Slavener
    [275]={9568,"strength","stream","Keep one side of the ramp free for the two guards at half health."}, -- Overlord Wyrmthalak
    [-9219]={9219,"wind","skin","Bring the Butcher back to the cleared ogre doorway before dropping."}, -- Spirestone Butcher
    [-9218]={9218,"strength","stream","Isolate the Battle Lord from the other Spirestone ogres at the pull."}, -- Spirestone Battle Lord
    [-9217]={9217,"wind","spring","If the Magus stays at range, pull around a corner before placing."}, -- Spirestone Lord Magus
    [-10376]={10376,"strength","stream","Keep the party together while separating Crystal Fang from the spiders."}, -- Crystal Fang
    [-9596]={9596,"wind","skin","Pull Bannok back from the route to the skull pile before committing."}, -- Bannok Grimaxe
    [-9718]={9718,"strength","stream","If Ghok is up, isolate him before heading toward Halycon."}, -- Ghok Bashguud
    [-16080]={16080,"wind","spring","Refresh in Voone's cleared room before using the brazier for Mor."}, -- Mor Grayhoof
    [-10263]={10263,"strength","skin","Wait for the tank to secure the Felguard before closing for melee."}, -- Burning Felguard
    [3062]={9816,"fireRes","fireRes","Refresh as the last Incarcerator dies and back out for Fire Nova."}, -- Pyroguard Emberseer
    [3063]={10429,"wind","stream","Recenter when Rend dismounts. Leave melee during Whirlwind."}, -- Warchief Rend Blackhand
    [3068]={10430,"tremor","tremor","Cover the healer before Terrifying Roar and regroup after the charge."}, -- The Beast
    [3069]={10363,"fireRes","fireRes","Keep the guards apart from Drakkisath. Move away from Conflagration."}, -- General Drakkisath
    [3070]={16042,"strength","stream","Place where ranged can bring spectral assassins to the tank."}, -- Lord Valthalak
    [-10264]={10264,"wind","spring","Conserve mana through the egg waves. Kill Hatchers before Solakar."}, -- Solakar Flamewreath
    [-10509]={10509,"strength","skin","Recenter after Shield Charge. Keep healers outside Shield Bash range."}, -- Jed Runewatcher
    [-10899]={10899,"wind","stream","Stay beside Goraluk so a Backhand leaves you near the tank."}, -- Goraluk Anvilcrack
    [-10339]={10339,"fireRes","stream","Stand beside Gyth for both breaths. Refresh when Rend appears."}, -- Gyth
    trash={0,"natureRes","spring","Spread for Spirestone Battle Mages and interrupt Chain Lightning."},
}

-- Scholomance
ns.Data.totemPlans[289]={
    [2805]={10506,"tremor","tremor","Keep your back toward the room for Wing Flap. Cover Dominate Mind."}, -- Kirtonos
    [2804]={10503,"wind","spring","Mark Jandice before the illusions. Refresh near the marked target."}, -- Jandice Barov
    [2811]={11622,"strength","skin","Brace against the Ossuary wall before Rattlegore uses Knock Away."}, -- Rattlegore
    [2809]={10433,"wind","stream","Cover melee from the side and keep ranged outside Defiling Aura."}, -- Marduk Blackpool
    [2813]={10432,"fireRes","fireRes","Clear the Flamestrike patch before placing for the next Blast Wave."}, -- Vectus
    [3055]={0,"strength","spring","Gather by the Brazier of Beckoning before summoning Kormok."}, -- Kormok
    [2810]={10508,"tremor","frostRes","Cover Fear and Frostbolt Volley together. Keep room for Chill Nova."}, -- Ras Frostwhisperer
    [2803]={10505,"wind","spring","Stay in range to interrupt Heal. Assign a backup for Flash Heal."}, -- Instructor Malicia
    [2802]={11261,"strength","stream","Keep the Rend target near the healer when Krastinov enrages."}, -- Doctor Theolen Krastinov
    [2808]={10901,"natureRes","stream","Leave space around anyone with Volatile Infection. Watch for acid."}, -- Lorekeeper Polkelt
    [2812]={10507,"wind","skin","Set behind the Ravenian and keep the tank braced for Knock Away."}, -- The Ravenian
    [2807]={10504,"strength","stream","Keep ranged back from Unholy Aura. Watch heals during Veil of Shadow."}, -- Lord Alexei Barov
    [2806]={10502,"tremor","tremor","Plant before Silence to cover Fear and Dominate Mind."}, -- Lady Illucia Barov
    [2801]={1853,"wind","spring","Recenter in the study when players return from Shadow Portal rooms."}, -- Darkmaster Gandling
    [-14516]={14516,"tremor","tremor","Cover Dominate Mind. Give the tank space to pick up the charger."}, -- Death Knight Darkreaver
    trash={0,"earthbind","spring","Keep the study doorways clear by pulling one side room at a time."},
}

-- Shaper's Terrace
ns.Data.totemPlans[3001]={
    [3498]={253201,"tremor","tremor","Clear the stone path first. Plant before Terrifying Roar scatters you."}, -- Titanosaur
    [3499]={253218,"frostRes","stream","Place between the hunters on the Walk before Frost Shock slows you."}, -- Ravasaur Hunters
    [3500]={261812,"natureRes","natureRes","Spread beside the lake and leave Lightning Cloud before recasting."}, -- Thunderhoof
    [3501]={261813,"poison","poison","Drop before Poison Bolt Volley at the gate. Cure urgent cases directly."}, -- Venomridge
    [3502]={261809,"frostRes","fireRes","Move clear of Blizzard and refresh both resistances after Blast Wave."}, -- Nanaya
    [3503]={261974,"fireRes","fireRes","Clear Ruby Spring before the red panel. Spread for Conflagration."}, -- Cinder
    [3504]={0,"strength","skin","If the white gorilla is present, draw him away from nearby packs."}, -- King Op
    [3505]={262081,"natureRes","natureRes","Spread at the yellow console for Chain Lightning. Stay off the tank."}, -- Bolt
    [3507]={262127,"wind","stream","Place along the Matriarch's flank, clear of Tail Lash and the cliff."}, -- Direhorn Matriarch
    [3597]={262297,"frostRes","frostRes","Set outside the dome before Frost Nova. Leave space for Howling Blast."}, -- Snowtalon
    [3600]={272561,"poison","poison","Refresh at the green console and check allies for Leech Poison."}, -- Vitrix
    trash={0,"strength","stream","Clear the elementals around Ruby Spring before activating the red panel."},
}
