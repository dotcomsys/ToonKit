local addonName, ns = ...
-- Pull tactics written for these encounters using the EG Link observations
-- in TotemObservers.lua and route landmarks in DungeonMinimaps.lua.
ns.Data.totemPlans=ns.Data.totemPlans or {}
ns.Data.totemPlans[3039]={ -- Krol'dok Stronghold
    trash={0,"wind","skin","Let the tank group guards at a corner before committing your totems."},
    [3449]={258964,"wind","stream","Hold the group in range of healing through Shadow Bolt Volley."}, -- Nar'gurk
    [3450]={258966,"strength","skin","Plant at the tank before Bloodlust or a knockdown disrupts the pull."}, -- Slavecrusher Grox
    [3451]={258968,"wind","skin","Place off the tank's shoulder so you can step away from Crushing Slam."}, -- Overseer Mugg
    [3452]={258972,"grace","stream","Place outside Rending Whirl and let melee return to the buffs."}, -- Twilight Commander Zarmok
    [3453]={259281,"strength","skin","Cover Ashka's target when Command: Kill! goes out."}, -- Handler Ashka
    [-264773]={264773,"wind","skin","Protect the tank before Mortal Strike and stand back from Thunderclap."}, -- Bossman Toof
    [-262716]={262716,"searing","spring","Wait for Kroog to settle before spending mana on a stationary setup."}, -- Kroog
}
ns.Data.totemPlans[70]={ -- Uldaman
    trash={0,"strength","skin","Pull the earthen back from the next chamber before adding area damage."},
    [547]={6910,"natureRes","natureRes","Cover the group for Lightning Bolt while interrupts rotate."}, -- Revelosh
    [548]={6906,"wind","skin","Stack support where the tank gathers the dwarves, away from the next pull."}, -- The Lost Dwarves
    [549]={7228,"strength","skin","Place behind Ironaya, clear of Arcing Smash. Check range after Knock Away."}, -- Ironaya
    [1887]={7023,"magma","stream","Wait for Obsidian Shards to gather and check for crowd control first."}, -- Obsidian Sentinel
    [551]={7206,"wind","stream","Use the group's return point as your anchor when moving out of Sand Storms."}, -- Ancient Stone Keeper
    [552]={7291,"fireRes","fireRes","Set resistance before Flame Shock and keep your distance from Fire Nova."}, -- Galgann Firehammer
    [553]={4854,"natureRes","natureRes","Cover Chain Bolt and Lightning Bolt without forcing the group to stack."}, -- Grimlok
    [554]={2748,"magma","skin","Anchor by the tank as the Earthen Guardians awaken. Keep controlled adds clear."}, -- Archaedas
}
ns.Data.totemPlans[209]={ -- Zul'Farrak
    trash={0,"earthbind","spring","Cover the escape path between troll groups. Replant at each landing on the stairs."},
    [593]={7795,"grounding","spring","Save interrupts for Healing Wave. Try Grounding on single bolts only."}, -- Hydromancer Velratha
    [594]={7273,"frostRes","frostRes","Set up before the gong pull and check coverage after Gahz'rilla Slam."}, -- Gahz'rilla
    [595]={8127,"natureRes","natureRes","Spread for Chain Lightning and stay in totem range as minions arrive."}, -- Antu'sul
    [596]={7272,"disease","disease","Prepare for Fevered Plague and check each affected player."}, -- Theka the Martyr
    [597]={7271,"wind","stream","Keep melee covered by the graves and heal through Shadow Bolt Volley."}, -- Witch Doctor Zum'rah
    [598]={7796,"disease","disease","Keep the stair group in cleanse range when Nekrum brings Fevered Plague."}, -- Nekrum Gutchewer
    [599]={7275,"tremor","tremor","Get Tremor down ahead of Psychic Scream. Interrupt Heal when safe."}, -- Shadowpriest Sezz'ziz
    [600]={7267,"strength","skin","Set up behind Ukorz, away from Wide Slash, with the tank in range."}, -- Chief Ukorz Sandscalp
    [-10082]={10082,"grace","skin","Bring Zerillis around a corner before planting so a Net won't strand you."}, -- Zerillis
    [-10081]={10081,"searing","spring","Isolate Dustwraith from nearby patrols before using a damage totem."}, -- Dustwraith
    [-7604]={7604,"wind","skin","Refresh buffs before confronting Bly. Heal outside Shield Bash range."}, -- Sergeant Bly
    [-10080]={10080,"strength","stream","Cover the party at Sandarr's pull point and leave room to retreat."}, -- Sandarr Dunereaver
    [-7797]={7797,"wind","skin","Keep Ruuzlu facing away and cover both melee targets if Ukorz joins."}, -- Ruuzlu
}
ns.Data.totemPlans[349]={ -- Maraudon
    trash={0,"earthbind","stream","Use the bend before a plant pack to give ranged players room to kite."},
    [422]={13282,"poison","poison","Watch for poison from Toxic Volley. Regroup for the spawns."}, -- Noxxion
    [423]={12258,"strength","skin","Keep totems at Razorlash's flank and melee out of Cleave."}, -- Razorlash
    [427]={13601,"fireRes","stream","Place to one side of the Dragon Gun and keep moving for bombs."}, -- Tinkerer Gizlock
    [424]={12236,"grace","stream","Use the group's center for Multi-Shot coverage instead of chasing Blink."}, -- Lord Vyletongue
    [425]={12225,"natureRes","natureRes","Set up for Wrath before Entangling Roots limits movement."}, -- Celebras the Cursed
    [426]={12203,"magma","skin","Gather Shardlings before area damage. Check the tank's range after Knock Away."}, -- Landslide
    [428]={13596,"wind","skin","Pull Rotgrip to a shared edge of the pool before placing melee buffs."}, -- Rotgrip
    [429]={12201,"tremor","tremor","Place before Repulsive Gaze and regroup clear of Dust Field."}, -- Princess Theradras
    [-12237]={12237,"strength","skin","Cover the tank before War Stomp and heal from outside the melee cluster."}, -- Meshlok the Harvester
}
ns.Data.totemPlans[2994]={ -- Alcaz Prison
    trash={0,"wind","skin","Bring guards through the cell doorway. Keep damage totems away from prisoners."},
    [3403]={255391,"strength","skin","Set the tank's protection before Wrex combines Battle Shout with Mortal Strike."}, -- Overseer Wrex
    [3409]={255702,"fireRes","tremor","Prepare both Fire Resistance and Tremor before the revealed form's breath and Fear."}, -- Blazeroar
    [3410]={255997,"frostRes","frostRes","Set resistance for Frostbolt Volley and move the group clear of Blizzard."}, -- Tidemistress Ca'zass
    [3415]={256236,"wind","stream","Cover Rend damage and coordinate an interrupt for Drain Life."}, -- The Questioner
    [3418]={257016,"grace","spring","Set up at the lower corridor junction and leave the chained prisoners clear."}, -- Katerina the Cleaner
}
