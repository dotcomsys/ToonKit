local addonName, ns = ...
-- Source-listed Forever requirements for exact recipe spells.
local firstAid="https://www.wowhead.com/forever/guide/professions/first-aid/overview"
local engineering="https://www.wowhead.com/forever/guide/professions/engineering-overview-trainer-locations-recipes"
local shadoweave="https://www.wowhead.com/forever/npc=9584/jalane-ayrole"
local enchanting="https://www.wowhead.com/forever/guide/professions/enchanting/overview"
local cooking="https://www.wowhead.com/forever/guide/professions/cooking/overview-leveling"
local alchemy="https://www.wowhead.com/forever/guide/professions/alchemy-overview-trainer-locations-recipes"
local discolored="Listed special trainers: Odd Child or Apothecary Renferrel"
local armorsmith="https://www.wowhead.com/forever/npc=7230/shayis-steelfury"
local elemental="https://www.wowhead.com/forever/npc=7869/brumn-winterhoof"
local dragonscale="https://www.wowhead.com/forever/npc=7867/thorkaf-dragoneye"
local blacksmithing="https://www.wowhead.com/forever/guide/professions/blacksmithing/overview"
ns.Data.recipeReferences={
    [9942]={skill=164,rank=220,item=7977,
        note="The Forever catalog links these plans to Mithril Plate Gloves. Live acquisition remains unconfirmed.",
        source="https://www.wowhead.com/forever/it/item=7977/plans-mithril-scale-gloves"},
    [22430]={skill=171,note="Forever lists the transmute and its Philosopher's Stone requirement. The learning source and rank are unconfirmed.",
        source="https://www.wowhead.com/forever/spell=22430/refined-scale-of-onyxia"},
    [22967]={skill=186,note="Forever lists the Elementium Bar recipe. Its skill-up thresholds do not establish a learning rank.",
        source="https://www.wowhead.com/forever/item=17771/elementium-bar"},
    [24266]={skill=171,note="Forever build 71139 contains teaching spell 24267 for this recipe. The live learning source and rank are unconfirmed.",
        source="https://www.wowhead.com/forever/skill=171/alchemy-skill"},
    [16980]={skill=164,rank=285,item=12826,note="Listed plan requirement; crafted item and live acquisition unconfirmed",
        source="https://www.wowhead.com/forever/it/item=12826/plans-rune-edge"},
    [11452]={skill=171,verifyQuest={horde=2203,alliance=2501},
        note="Badlands Reagent Run II lists Greater Mender's Potion in Forever. Restorative Potion's acquisition is unconfirmed.",
        source="https://www.wowhead.com/forever/quest=2203/badlands-reagent-run-ii"},
    [1251744]={skill=171,quests={horde=2203,alliance=2501},
        note="Badlands Reagent Run II teaches Greater Mender's Potion on both factions.",
        source="https://www.wowhead.com/forever/quest=2501/badlands-reagent-run-ii"},
    [12900]={skill=202,note="The crafted Mobile Alarm requires Engineering 205 to use. Its learning requirement remains unconfirmed.",
        source="https://www.wowhead.com/forever/item=10719/mobile-alarm"},
    [13240]={skill=202,rank=205,unlock=true,
        note="Nixx Sprocketspring lists Goblin Mortar at Goblin Engineering 205. Blizzard's November 23 hotfix confirms that learning it also unlocks the reload recipe.",
        source="https://news.blizzard.com/en-us/article/24315281/wow-forever-hotfixes-november-23-2026",publisher="Blizzard Forever hotfix"},
    [13028]={skill=185,rank=175,note="Listed by Henry Stern in Razorfen Downs; live trainer offer unconfirmed",publisher="Forever Quest Log",source="https://foreverquestlog.com/npcs/8696/"},
    [19093]={skill=165,quests={horde=7493,alliance=7497},note="The Journey Has Just Begun teaches the cloak after the faction's Head of Onyxia chain",source="https://www.wowhead.com/forever/quest=7493/the-journey-has-just-begun"},
    [28209]={skill=197,rank=300,item=22687,note="Listed pattern requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=22687/pattern-glacial-wrists"},
    [8366]={skill=164,rank=70,item=6734,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=6734/plans-ironforge-chain"},
    [8368]={skill=164,rank=140,item=6736,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=6736/plans-ironforge-gauntlets"},
    [24849]={skill=165,rank=300,item=20509,note="Pattern also lists Friendly with Cenarion Circle; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=20509/pattern-sandstalker-bracers"},
    [28224]={skill=165,rank=300,item=22698,note="Pattern also lists Revered with Hydraxian Waterlords; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=22698/pattern-icy-scale-bracers"},
    [28472]={skill=165,rank=300,item=22771,note="Pattern also lists Revered with Cenarion Circle; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=22771/pattern-bramblewood-helm"},
    [28473]={skill=165,rank=300,item=22770,note="Pattern also lists Honored with Cenarion Circle; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=22770/pattern-bramblewood-boots"},
    [28474]={skill=165,rank=300,item=22769,note="Pattern also lists Friendly with Cenarion Circle; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=22769/pattern-bramblewood-belt"},
    [7636]={skill=197,rank=90,item=6273,note="Listed pattern requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=6273/pattern-green-woolen-robe"},
    [8778]={skill=197,rank=140,item=7093,note="Listed pattern requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=7093/pattern-boots-of-darkness"},
    [16960]={skill=164,rank=260,item=12816,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/item=12816/plans-thorium-greatsword"},
    [16967]={skill=164,rank=270,item=12818,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/item=12818/plans-inlaid-thorium-hammer"},
    [27585]={skill=164,rank=300,item=22209,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/item=22209/plans-heavy-obsidian-belt"},
    [27588]={skill=164,rank=300,item=22214,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/item=22214/plans-light-obsidian-belt"},
    [28461]={skill=164,rank=300,note="Cataloged recipe skill; live acquisition unconfirmed",source=blacksmithing},
    [28462]={skill=164,rank=300,item=22767,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/item=22767/plans-ironvine-gloves"},
    [28463]={skill=164,rank=300,note="Cataloged recipe skill; live acquisition unconfirmed",source=blacksmithing},
    [30021]={skill=129,rank=300,item=23689,note="Listed manual requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/it/item=23689/manual-crystal-infused-bandage"},
    [2671]={skill=164,rank=100,item=5577,note="Listed plan requirement; live acquisition unconfirmed",source="https://www.wowhead.com/forever/item=5577/plans-rough-bronze-bracers"},
    [9972]={skill=164,quest=2773,note="Trenton Lighthammer teaches this recipe through The Mithril Kid",source="https://www.wowhead.com/forever/quest=2773/the-mithril-kid"},
    [9979]={skill=164,quest=2772,note="Trenton Lighthammer teaches this recipe through The World At Your Feet",source="https://www.wowhead.com/forever/quest=2772/the-world-at-your-feet"},
    [9980]={skill=164,quest=2771,note="Trenton Lighthammer teaches this recipe through A Good Head On Your Shoulders",source="https://www.wowhead.com/forever/quest=2771/a-good-head-on-your-shoulders"},
    [19435]={skill=197,quest=6032,note="Learned from Sacred Cloth in Blackmaw Hold",source="https://www.wowhead.com/forever/quest=6032/sacred-cloth"},
    [9954]={skill=164,rank=200,note="Listed by Armorsmith trainer Shayis Steelfury",source=armorsmith},
    [9974]={skill=164,rank=220,note="Listed by Armorsmith trainer Shayis Steelfury",source=armorsmith},
    [10003]={skill=164,rank=210,note="Listed at Kelgruk Bloodaxe in Orgrimmar; check the live offer at other Weaponsmith trainers",
        source="https://www.wowhead.com/forever/npc=7231/kelgruk-bloodaxe"},
    [16965]={skill=164,rank=270,note="Listed Weaponsmith requirement; acquisition unconfirmed",source=blacksmithing},
    [16986]={skill=164,rank=300,note="Listed Weaponsmith requirement; acquisition unconfirmed",source=blacksmithing},
    [16987]={skill=164,rank=300,note="Listed Weaponsmith requirement; acquisition unconfirmed",source=blacksmithing},
    [10630]={skill=165,rank=205,note="Listed by Elemental Leatherworking trainer Brumn Winterhoof",source=elemental},
    [10632]={skill=165,rank=225,note="Listed by Elemental Leatherworking trainer Brumn Winterhoof",source=elemental},
    [24654]={skill=165,rank=300,note="Listed by Dragonscale Leatherworking trainer Thorkaf Dragoneye",source=dragonscale},
    [24655]={skill=165,rank=280,note="Listed by Dragonscale Leatherworking trainer Thorkaf Dragoneye",source=dragonscale},
    [24703]={skill=165,rank=300,item=20382,note="Skill required to learn from the pattern; live acquisition unconfirmed",source="https://www.wowhead.com/forever/item=20382/pattern-dreamscale-breastplate"},
    [24801]={skill=185,quest=8313,note="Learned from Sharing the Knowledge in Silithus",source="https://www.wowhead.com/forever/quest=8313/sharing-the-knowledge"},
    [26011]={skill=202,quest=8798,note="Learned from A Yeti of Your Own in Winterspring",source="https://www.wowhead.com/forever/quest=8798/a-yeti-of-your-own"},
    [22813]={skill=197,unlockNPC="Knot Thimblejack",
        note="Speak to Knot Thimblejack in Dire Maul North for the Tailoring recipe. The suit hand-in awards a suit separately. Minimum Tailoring rank unverified.",
        source="https://www.wowhead.com/forever/guide/dire-maul-gordoks-commons-north-dungeon-overview-location-rewards"},
    [22815]={skill=165,unlockNPC="Knot Thimblejack",
        note="Speak to Knot Thimblejack in Dire Maul North for the Leatherworking recipe. The suit hand-in awards a suit separately. Minimum Leatherworking rank unverified.",
        source="https://www.wowhead.com/forever/guide/dire-maul-gordoks-commons-north-dungeon-overview-location-rewards"},
    [1302508]={skill=3012,quest=97286,questOnly=true,note="Mages can check for Research Access after donating a first book to their faction's library",source="https://www.wowhead.com/forever/quest=97286/research-access"},
    [10007]={skill=164,rank=220,note="Listed Weaponsmith trainer recipe",source="https://www.wowhead.com/forever/spell=10007/phantom-blade"},
    [10011]={skill=164,rank=225,note="Listed Weaponsmith trainer recipe",source="https://www.wowhead.com/forever/spell=10011/blight"},
    [11447]={skill=171,rank=180,item=288206,note="Alchemy required to use the recipe item",source="https://www.wowhead.com/forever/item=288206/recipe-draught-of-water-walking"},
    [14891]={skill=186,rank=230,note="Listed smelting skill; requires the Black Forge in Blackrock Depths",source="https://www.wowhead.com/forever/spell=14891/smelt-dark-iron"},
    [17180]={skill=333,rank=250,note="Listed Enchanting trainer recipe",source=enchanting},
    [17181]={skill=333,rank=250,note="Listed Enchanting trainer recipe",source=enchanting},
    [19106]={skill=165,rank=300,note="Listed for Dragonscale Leatherworking; crafting uses a Sewing Machine",source="https://www.wowhead.com/forever/guide/professions/leatherworking-overview-trainer-locations-recipes"},
    [26086]={skill=197,rank=285,note="Listed crafting skill; requires a Spinning Wheel",source="https://www.wowhead.com/forever/spell=26086/felcloth-bag"},
    [1247741]={skill=185,rank=210,note="Listed recipe skill; acquisition unconfirmed",source=cooking},
    [1244645]={skill=171,rank=55,note=discolored,source=alchemy},
    [1244646]={skill=171,rank=110,note=discolored,source=alchemy},
    [1244647]={skill=171,rank=155,note=discolored,source=alchemy},
    [1244648]={skill=171,rank=215,note=discolored,source=alchemy},
    [1250775]={skill=171,rank=205,note="Listed recipe skill; acquisition unconfirmed",source=alchemy},
    [1293088]={skill=202,rank=125,item=274049,note="Schematic drops from Crowd Pummeler 9-60 in Gnomeregan",source="https://www.wowhead.com/forever/item=274049/schematic-9-60-battery-pack"},
    [10015]={skill=164,rank=235,note="Listed Weaponsmith trainer recipe",source="https://www.wowhead.com/forever/spell=10015/truesilver-champion"},
    [10619]={skill=165,rank=225,note="Listed by Dragonscale Leatherworking trainers",source="https://www.wowhead.com/forever/spell=10619/dragonscale-gauntlets"},
    [10650]={skill=165,rank=255,note="Listed by Dragonscale Leatherworking trainers",source="https://www.wowhead.com/forever/spell=10650/dragonscale-breastplate"},
    [12052]={skill=197,rank=175,note="Listed by a Shadoweave trainer",source=shadoweave},
    [12055]={skill=197,rank=180,note="Listed by a Shadoweave trainer",source=shadoweave},
    [12071]={skill=197,rank=190,note="Listed by a Shadoweave trainer",source=shadoweave},
    [12076]={skill=197,rank=195,note="Listed by a Shadoweave trainer",source=shadoweave},
    [12082]={skill=197,rank=200,note="Listed by a Shadoweave trainer",source=shadoweave},
    [10841]={skill=129,rank=240,note="Artisan First Aid trainer after Triage",source=firstAid},
    [18629]={skill=129,rank=260,note="Artisan First Aid trainer after Triage",source=firstAid},
    [18630]={skill=129,rank=290,note="Artisan First Aid trainer after Triage",source=firstAid},
    [10621]={skill=165,rank=200,note="Listed trainer specialty: Tribal Leatherworking",source="https://www.wowhead.com/forever/spell=10621/wolfshead-helm"},
    [10647]={skill=165,rank=225,note="Listed trainer specialty: Tribal Leatherworking",source="https://www.wowhead.com/forever/spell=10647/feathered-breastplate"},
    [12760]={skill=202,rank=205,note="Requires Goblin Engineering",source="https://www.wowhead.com/forever/spell=12760/goblin-sapper-charge"},
}
-- Create-item spells whose output IDs are absent from both pinned Forever
-- ItemSparse extracts. A matching live schematic can supersede this marker.
ns.Data.recipeUnverifiedOutputs={
    [2365]=2460,[12720]=10580,[12722]=10585,[12904]=10723,[16980]=12779,
    [1213638]=234003,[1255241]=252683,[1270632]=263507,
}
-- Build 71139 SpellEffect Learn Spell targets. A live trainer service must
-- expose the exact teaching spell before its skill gate can be recorded.
ns.Data.recipeTrainerAliases={
    ["71139"]={
        [11522]={11452},[12768]={12716,13240},[22814]={22813},
        [22816]={22815},[24267]={24266},[451714]={12716,13240},
    },
}
-- Exact teaching-item ranks from the Forever catalog. These rows do not
-- establish that the patterns can currently be obtained.
local patterns={
    [24846]={165,20506,"pattern-spitfire-bracers"},
    [24847]={165,20507,"pattern-spitfire-gauntlets"},
    [24848]={165,20508,"pattern-spitfire-breastplate"},
    [24850]={165,20510,"pattern-sandstalker-gauntlets"},
    [24851]={165,20511,"pattern-sandstalker-breastplate"},
    [28205]={197,22684,"pattern-glacial-gloves"},
    [28207]={197,22686,"pattern-glacial-vest"},
    [28208]={197,22685,"pattern-glacial-cloak"},
    [28219]={165,22692,"pattern-polar-tunic"},
    [28220]={165,22694,"pattern-polar-gloves"},
    [28221]={165,22695,"pattern-polar-bracers"},
    [28222]={165,22696,"pattern-icy-scale-breastplate"},
    [28223]={165,22697,"pattern-icy-scale-gauntlets"},
}
for spell,entry in pairs(patterns) do
    local skill,item,slug=unpack(entry)
    ns.Data.recipeReferences[spell]={skill=skill,rank=300,item=item,note="Listed pattern requirement; live acquisition unconfirmed",
        source="https://www.wowhead.com/forever/item="..item.."/"..slug}
end
local function engineeringRanks(spells,rank,note)
    for _,spell in ipairs(spells) do
        ns.Data.recipeReferences[spell]={skill=202,rank=rank,note=note,source=engineering}
    end
end
engineeringRanks({12715,12716,12718,12754,12755,12758,12908},205,"Goblin Engineering recipe")
engineeringRanks({12759,12895,12897,12899,12902,12903,12905,12906,12907},205,"Gnomish Engineering recipe")
engineeringRanks({23486},285,"Goblin Engineering trainer")
engineeringRanks({23489},285,"Gnomish Engineering trainer")
engineeringRanks({12719},210,"Listed Engineering trainer recipe")

local enchantingSource="https://github.com/advocaite/TrinityCore/blob/25be61f58f48b6e7bc8eda1146af8e1c73c82470/sql/custom/world/2026_11_05_06_world_forever_profession_trainer_recipes.sql"
local enchantingRanks={[13631]=155,[13635]=155,[13637]=160,[13640]=160,[13644]=170,[14809]=155}
for spell,rank in pairs(enchantingRanks) do
    ns.Data.recipeReferences[spell]={skill=333,rank=rank,note="Source-listed training requirement",
        source=enchantingSource,publisher="Forever trainer extract"}
end

-- The parenthesized required skill in the Forever listings precedes the
-- separate skill-up thresholds. Keep these distinct from trainer observations.
local function listedEnchantingRanks(ranks,source)
    for spell,rank in pairs(ranks) do
        ns.Data.recipeReferences[spell]={skill=333,rank=rank,note="Listed Enchanting trainer requirement",source=source}
    end
end
listedEnchantingRanks({
    [13642]=165,[13648]=170,[13659]=180,[13661]=180,[13663]=185,
    [13693]=195,[13695]=200,[13700]=200,[13702]=200,[13746]=205,[13794]=205,
    [13815]=210,[13822]=210,[13836]=215,[13858]=220,[13887]=225,[13890]=225,[14810]=175,
},"https://www.wowhead.com/forever/spells/professions/enchanting/min-skill-level:150/max-skill-level:225")
listedEnchantingRanks({
    [13917]=230,[13935]=235,[13937]=240,[13939]=240,[13941]=245,[13943]=245,[13948]=250,
},"https://www.wowhead.com/forever/spells/professions/enchanting/min-skill-level:226/max-skill-level:300")
listedEnchantingRanks({[13657]=175,[13905]=230},"https://www.wowhead.com/forever/npc=11073/annora")
