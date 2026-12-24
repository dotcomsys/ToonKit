local addonName, ns = ...
-- No observed casts for these NPCs. Use only for a confirmed hostile pull.
-- Exclude incidental critters, prisoners, escorts and scenery from planning.
ns.Data.totemSkip={
    [721]=true, -- Rabbit
    [883]=true, -- Deer
    [1412]=true, -- Squirrel
    [2110]=true, -- Black Rat
    [2914]=true, -- Snake
    [3981]=true, -- Vorrel Sengutz
    [4075]=true, -- Rat
    [4076]=true, -- Roach
    [4508]=true, -- Willix the Importer
    [6547]=true, -- Suffering Victim
    [6653]=true, -- Huge Toad
    [8516]=true, -- Belnistrasz
    [9020]=true, -- Commander Gor'shak
    [13321]=true, -- Frog
    [14881]=true, -- Spider
    [257900]=true, -- Redridge Prisoner
    [263980]=true, -- Seaforium Blasting Powder
}
ns.Data.totemGroups={
    [33]={ -- Shadowfang Keep
        {"wind","skin","Pull the worgs back to the doorway before melee engage.",3862,5058}, -- Slavering Worg, Wolfguard Worg
        {"strength","stream","Fight the charger on the cleared side of the passage.",3865}, -- Shadow Charger
        {"magma","stream","Draw delusions to the tank. Keep Magma away from controlled targets.",5097}, -- Lupine Delusion
    },
    [36]={ -- The Deadmines
        {"strength","skin","Bring the golem to a stop before planting at its flank.",2520}, -- Remote-Controlled Golem
        {"earthbind","stream","Guard the route to the healer if a companion breaks away.",3450}, -- Defias Companion
        {"wind","spring","Pull shipbuilders off the walkway in small groups.",3947}, -- Goblin Shipbuilder
    },
    [43]={ -- Wailing Caverns
        {"wind","skin","Isolate a ravager or guardian before stepping around the next bend.",3636,3637}, -- Deviate Ravager, Deviate Guardian
        {"magma","stream","Collect ectoplasms on the tank before using area damage.",3640,5763}, -- Evolving Ectoplasm, Nightmare Ectoplasm
        {"strength","stream","Hold beside the player gathering Serpentbloom if a snake attacks.",3680}, -- Serpentbloom Snake
        {"earthbind","skin","Draw snakes out of the water before committing to the pull.",5762,8886}, -- Deviate Moccasin, Deviate Python
    },
    [47]={ -- Razorfen Kraul
        {"wind","spring","Focus the enemy ward or protection totem before returning to melee.",2992,6016}, -- Healing Ward V, Elemental Protection Totem
        {"strength","skin","Hold warriors on the near side of the thorn passage.",4435}, -- Razorfen Warrior
        {"wind","stream","Bring the howler back within melee reach before planting.",4526}, -- Wind Howler
        {"strength","skin","Set behind the tank when the rumbler reaches the group.",4528}, -- Stone Rumbler
        {"earthbind","stream","Guard the back line if a hyena or bat slips past the tank.",4534,4538}, -- Tamed Hyena, Kraul Bat
        {"wind","spring","Mark the Ward Keeper and switch to any hostile wards nearby.",4625}, -- Death's Head Ward Keeper
        {"strength","spring","Call out the hostile totem and break it from the safe side.",6017,6066}, -- Lava Spout Totem, Earthgrab Totem
        {"earthbind","stream","Lead a loose boar spirit back through the tank's position.",6021}, -- Boar Spirit
    },
    [48]={ -- Blackfathom Deeps
        {"strength","skin","Land the whole group on the same bank before fighting crustaceans.",4821,4822,4823,4977}, -- Skittering Crustacean, Snapping Crustacean, Barbed Crustacean, Murkshallow Softshell
        {"wind","stream","Bring the minion to its owner so melee can switch without swimming.",8996}, -- Voidwalker Minion
    },
    [70]={ -- Uldaman
        {"wind","spring","Mark hostile wards or totems for a quick swap in the tunnels.",3560,6017}, -- Healing Ward, Lava Spout Totem
        {"strength","skin","Pull scorpids back from the next tunnel fork one group at a time.",7022,7078,7405}, -- Venomlash Scorpid, Cleft Scorpid, Deadly Cleft Scorpid
        {"magma","stream","Wait for shards to gather before using area damage away from crowd control.",7209}, -- Obsidian Shard
    },
    [90]={ -- Gnomeregan
        {"wind","skin","Meet the chomper at a cleared corner before moving on.",6215}, -- Chomper
        {"strength","stream","Pull the lurker back from the next group of machines.",6219}, -- Corrosive Lurker
        {"wind","skin","Isolate the sentry and leave room to retreat along the walkway.",6233}, -- Mechanized Sentry
        {"earthbind","stream","Keep assistants away from the healer during a mixed pull.",7603}, -- Leprous Assistant
        {"wind","spring","Mark the mobile alert system for immediate focus.",7849}, -- Mobile Alert System
        {"grace","stream","Give walking bombs space. Focus from range if possible.",7915}, -- Walking Bomb
        {"strength","spring","If Tink joins the fight, pull back to the last clear platform.",9676}, -- Tink Sprocketwhistle
    },
    [109]={ -- Sunken Temple
        {"strength","skin","Engage the worm away from the edge of the pit.",5226}, -- Murk Worm
        {"wind","skin","Hold the Atal'ai pull on the cleared stretch of gallery.",5270,8318}, -- Atal'ai Corpse Eater, Atal'ai Slave
        {"wind","spring","Break the hostile totem or healing ward before the next troll.",6066,8179}, -- Earthgrab Totem, Greater Healing Ward
        {"magma","stream","Gather oozelings and maggots before using area damage.",8257,8311}, -- Oozeling, Slime Maggot
        {"strength","stream","Regroup on the tank if a spirit remains after a Deathwalker.",8317}, -- Atal'ai Deathwalker's Spirit
        {"magma","skin","Bring skeletons or whelps to one spot away from crowd control.",8319,8324}, -- Nightmare Whelp, Atal'ai Skeleton
        {"wind","spring","Protect the blood carriers by drawing minions away from the flames.",8437}, -- Hakkari Minion
        {"strength","stream","Bring Hukku's voidwalker back to the party's focus target.",8656}, -- Hukku's Voidwalker
    },
    [129]={ -- Razorfen Downs
        {"wind","skin","Bring the battle boars to a stop before the group closes in.",7333,7334}, -- Withered Battle Boar, Battle Boar Horror
        {"magma","stream","Gather loose skeletons before placing Magma away from controlled foes.",7343,8477}, -- Splinterbone Skeleton, Skeletal Servant
        {"strength","skin","Hold the tomb fiend in a cleared gap between packs.",7349}, -- Tomb Fiend
        {"wind","spring","Recenter on the spectre if the group changes floors.",8585}, -- Frost Spectre
    },
    [189]={ -- Scarlet Monastery
        {"strength","stream","Bring the elemental back to the party before switching targets.",575}, -- Fire Elemental
        {"wind","skin","Pull the sentry or centurion through a cleared doorway.",4283,4301}, -- Scarlet Sentry, Scarlet Centurion
        {"earthbind","stream","Cover the healer's side if tracking hounds break from the pull.",4304}, -- Scarlet Tracking Hound
        {"strength","skin","Pull the torturer clear of prisoners before committing melee.",4306}, -- Scarlet Torturer
        {"magma","stream","Gather loose spirits or phantasms away from controlled targets.",4308,6493}, -- Unfettered Spirit, Illusionary Phantasm
        {"wind","spring","Mark a trainee and finish one group before advancing.",6575}, -- Scarlet Trainee
    },
    [209]={ -- Zul'Farrak
        {"wind","spring","Switch to hostile wards or totems before continuing up the stairs.",6017,6066,8179}, -- Lava Spout Totem, Earthgrab Totem, Greater Healing Ward
        {"magma","stream","Stack zombies or skeletons on the tank away from untouched graves.",7286,7786}, -- Zul'Farrak Zombie, Skeleton of Zum'rah
        {"strength","spring","Mark Zum'rah's ward for a quick switch if it is attackable.",7785}, -- Ward of Zum'rah
        {"wind","skin","Pull Sandfury workers back from the next stair or doorway.",7787,7788}, -- Sandfury Slave, Sandfury Drudge
    },
    [229]={ -- Blackrock Spire
        {"wind","spring","Break the protection totem or healing ward before pushing deeper.",6016,10218}, -- Elemental Protection Totem, Superior Healing Ward
        {"strength","skin","Pull worgs and pups back from the next group of handlers.",9416,9696,10221}, -- Scarshield Worg, Bloodaxe Worg, Bloodaxe Worg Pup
        {"wind","stream","Isolate the scorpid before moving down another ramp.",9701}, -- Spire Scorpid
        {"earthbind","stream","Guard the route back to the healer if imps scatter.",9708}, -- Burning Imp
        {"magma","skin","Bring whelps to cleared ground before using Magma near the eggs.",10161}, -- Rookery Whelp
        {"magma","stream","Collect scarabs or spiderlings at the tank before hitting the group.",10177,10375}, -- Spire Scarab, Spire Spiderling
        {"wind","skin","Bring the Blackhand thug back to the cleared side of the doorway.",10762}, -- Blackhand Thug
    },
    [230]={ -- Blackrock Depths
        {"strength","skin","Plant when the war golem reaches the tank on solid ground.",8908}, -- Molten War Golem
        {"wind","stream","Keep the voidwalker near its owner for a fast melee swap.",8996}, -- Voidwalker Minion
        {"earthbind","stream","Bring Bael'Gar's spawn back to the tank along cleared ground.",9436}, -- Spawn of Bael'Gar
    },
    [289]={ -- Scholomance
        {"strength","spring","If students turn hostile, pull back through a clear doorway.",10475}, -- Scholomance Student
        {"magma","stream","Gather skeletons on the near side of the room before area damage.",10478,11258}, -- Splintered Skeleton, Frail Skeleton
        {"wind","skin","Pull corpses and lackeys out of the path to the next room.",10481,10482}, -- Reanimated Corpse, Risen Lackey
        {"strength","spring","Mark the projection before chasing it past other packs.",11263}, -- Spectral Projection
        {"wind","stream","Keep melee near the marked Jandice while the illusions are up.",11439}, -- Illusion of Jandice Barov
    },
    [329]={ -- Stratholme
        {"magma","stream","Draw loose undead to the tank before dropping Magma in the street.",8477,11030,11197}, -- Skeletal Servant, Mindless Undead, Mindless Skeleton
        {"strength","skin","Fight cadavers on cleared paving away from the next junction.",10382,10383}, -- Mangled Cadaver, Broken Cadaver
        {"wind","spring","Keep the phantom in reach without crossing into another street.",10387}, -- Vengeful Phantom
        {"wind","spring","Regroup at the ziggurat entrance before engaging acolytes.",10399}, -- Thuzadin Acolyte
        {"strength","stream","Keep an open retreat lane when slimes or spewers join the pull.",10416,10697}, -- Bile Spewer, Bile Slime
        {"magma","skin","Stack scarabs by the tank before committing area damage.",10577,10876}, -- Crypt Scarab, Undead Scarab
        {"wind","stream","Draw the water elemental away from untouched street packs.",10955}, -- Summoned Water Elemental
    },
    [349]={ -- Maraudon
        {"wind","skin","Bring the borer back through a clear stretch of tunnel.",11789}, -- Deep Borer
        {"earthbind","stream","Leave a retreat lane if sludge moves toward ranged players.",12222}, -- Creeping Sludge
        {"magma","stream","Collect Noxxion's spawn together before using area damage.",13456}, -- Noxxion's Spawn
        {"strength","skin","Wait for the snapjaw to reach the bank before setting melee buffs.",13599}, -- Stolid Snapjaw
        {"wind","spring","Pull the Corrupt Force away from uncleared branches of the path.",13743}, -- Corrupt Force of Nature
    },
    [389]={ -- Ragefire Chasm
        {"wind","stream","Draw the minion out of the next group's reach before switching.",8996}, -- Voidwalker Minion
        {"strength","skin","Meet the elemental on solid rock with room to back away.",11321}, -- Molten Elemental
    },
    [429]={ -- Dire Maul
        {"strength","skin","Isolate the treant before advancing toward the next patrol.",11458}, -- Petrified Treant
        {"magma","stream","Bring Alzzin's minions to the tank before using Magma.",11460}, -- Alzzin's Minion
        {"wind","spring","Mark a Highborne and keep this pull inside the cleared room.",11477}, -- Rotting Highborne
        {"strength","stream","Let melee settle beside the lasher before placing support.",13285}, -- Death Lash
        {"magma","stream","Gather Hydrospawn's hydrolings clear of the geyser.",14350}, -- Hydroling
        {"earthbind","stream","Guard the healer's retreat route if worms fan out.",14370}, -- Cadaverous Worm
        {"wind","spring","Focus the wandering eye before it moves past the pull.",14386}, -- Wandering Eye of Kilrogg
    },
    [2959]={ -- City of Dalaran
        {"magma","stream","Collect loose manalings in the cleared lane before area damage.",246890,269467}, -- Arcane Manaling, Arcane Manaling
        {"strength","spring","Keep the echo near the marked target so the party can switch.",246992}, -- Arcane Echo
        {"wind","skin","Meet the treant away from the next street crossing.",247016}, -- Suffused Treant
        {"wind","spring","If a tome stays at range, lure it around a corner.",254856}, -- Angry Tome
        {"strength","stream","Give the tank room to turn the Risen Terror away from ranged.",255065}, -- Risen Terror
        {"magma","skin","Gather skeletons off the next street before dropping Magma.",269133}, -- Skeleton
    },
    [2970]={ -- The Drowned City
        {"strength","skin","If shore creatures engage, draw them back to firm ground.",263055,263061,263064}, -- Crab, Toad, Snake
        {"wind","stream","Bring the spirit back to the last dry regroup point.",263229}, -- Drowned Spirit
        {"strength","spring","Mark the offering and focus it if the party calls for a swap.",263899}, -- Undying Offering
        {"wind","stream","If the crystal is attackable, place by the group attacking it.",268374}, -- Unstable Crystal
    },
    [2974]={ -- Blackmaw Hold
        {"earthbind","stream","Guard the back line if a spirit or wolf breaks away.",248216,249061}, -- Feral Spirit, Ethereal Wolf
        {"wind","spring","Mark the Profane Totem and destroy it if attackable.",248781}, -- Profane Totem
        {"strength","skin","Keep the ethereal beast on the cleared side of the passage.",249064,249065}, -- Ethereal Spider, Ethereal Bear
        {"wind","spring","Focus one ritualist at a time before moving on to Bonesnout.",258668}, -- Legashi Ritualist
        {"strength","stream","Isolate Sabella and let the tank choose the stopping point.",269151}, -- Sabella No-Eyes
        {"wind","skin","Clear the Devotees before moving in on Bloodmane.",277474}, -- Blackmaw Devotee
    },
    [2998]={ -- Excavation Site: Wetlands
        {"wind","skin","Pull crocolisks onto one bank before the group crosses.",260796,260798}, -- Marsh Crocolisk, Young Crocolisk
        {"strength","stream","Set behind the tank when the tortoise or snapper reaches dry ground.",260809,260810}, -- Highland Tortoise, Highland Snapper
        {"wind","spring","If an excavator attacks, pull back from the active dig.",261603}, -- Dwarf Excavator
        {"strength","skin","Isolate the stalker before following the path into thicker cover.",271732}, -- Thicket Stalker
    },
    [2999]={ -- Ruins of Lordaeron
        {"magma","stream","Collect spiders and broodlings before using area damage.",250484,250625,250735,256040}, -- Spider, Broodling, Venom Lurker, Deep Widow
        {"wind","skin","Meet skeletal soldiers away from the next group in the ruins.",250618,250626}, -- Skeleton, Skeletal Soldier
        {"strength","stream","Draw loose ghouls and cadavers back through the same gap.",250622,250623,250627,250649}, -- Ragged Ghoul, Mangled Cadaver, Ghoul, Mindless Undead
        {"wind","spring","Regroup at the last corner before engaging citizens or phantoms.",250651,250652}, -- Vengeful Citizen, Spiteful Phantom
    },
    [3001]={ -- Shaper's Terrace
        {"wind","skin","Pull ravasaurs clear of the next patrol before committing.",261786,261934}, -- Ironhide Ravasaur, Ravasaur Stalker
        {"earthbind","stream","Leave a path for ranged to retreat if slimes spread out.",262682,262684}, -- Creeping Sludge, Seeping Slime
        {"strength","skin","Let the guardian reach the tank before placing the melee buff.",272317}, -- Stone Guardian
        {"wind","spring","Clear each Living Blaze before using the red crystal console.",272318}, -- Living Blaze
    },
    [3039]={ -- Krol'dok Stronghold
        {"wind","skin","Isolate Tunk on cleared ground before bringing melee in.",259256}, -- Tunk
        {"strength","stream","Isolate the peons before heading toward the next courtyard.",262067}, -- Twilight Peon
    },
    [3065]={ -- Hall of Thanes
        {"wind","spring","Pull the assistant into a clear part of the hall before advancing.",263467}, -- Fiery Assistant
    },
}
