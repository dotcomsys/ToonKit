local addonName, ns = ...

-- Representative locations from the Forever profession overviews and trainer directory.
local function pair(alliance,horde)
    return {Alliance=alliance,Horde=horde}
end
local function allRanks(alliance,horde)
    local city=pair(alliance,horde)
    return {city,city,city,city}
end
local function trade(city,expert,artisan)
    return {city,city,expert,artisan}
end
ns.Data.professionTraining={
    [171]=trade(pair("Lilyssia Nightbreeze · Stormwind","Yelmak · Orgrimmar"),
        pair("Ainethil · Darnassus","Doctor Herbert Halsey · Undercity"),
        pair("Kylanna Windwhisper · Feathermoon Stronghold, Feralas","Rogvar · Stonard, Swamp of Sorrows")),
    [164]=trade(pair("Therum Deepforge · Stormwind","Snarl · Orgrimmar"),
        pair("Bengus Deepforge · Ironforge","Saru Steelfury · Orgrimmar"),"Brikk Keencraft · Booty Bay"),
    [333]=trade(pair("Lucan Cordell · Stormwind","Godan · Orgrimmar"),
        pair("Kitta Firewind · Tower of Azora, Elwynn Forest","Hgarth · Sun Rock Retreat, Stonetalon"),"Annora · Inside Uldaman"),
    [202]=trade(pair("Lilliam Sparkspindle · Stormwind","Nogg · Orgrimmar"),
        pair("Springspindle Fizzlegear · Ironforge","Roxxik · Orgrimmar"),"Buzzek Bracketswing · Gadgetzan"),
    [165]=trade(pair("Simon Tanner · Stormwind","Karolek · Orgrimmar"),
        pair("Telonis · Darnassus","Una · Thunder Bluff"),
        pair("Drakk Stonehand · Aerie Peak, The Hinterlands","Hahrana Ironhide · Camp Mojache, Feralas")),
    [197]={
        pair("Lawrence Schneider · Stormwind","Snang · Orgrimmar"),
        pair("Sellandus · Stormwind","Magar · Orgrimmar"),
        pair("Georgio Bolero · Stormwind","Josef Gregorian · Undercity"),
        pair("Timothy Worthington · Theramore, Dustwallow Marsh","Daryl Stack · Tarren Mill, Hillsbrad"),
    },
    [182]=allRanks("Tannysa · Mage Quarter, Stormwind","Jandi · The Drag, Orgrimmar"),
    [186]=allRanks("Gelman Stonehand · Dwarven District, Stormwind","Makaru · Valley of Honor, Orgrimmar"),
    [393]=allRanks("Maris Granger · Old Town, Stormwind","Thuwd · The Drag, Orgrimmar"),
    [185]={
        pair("Stephen Ryback · Stormwind","Zamja · Orgrimmar"),
        pair("Stephen Ryback · Stormwind","Zamja · Orgrimmar"),
        pair("Expert Cookbook · Shandrina, Silverwind Refuge, Ashenvale","Expert Cookbook · Wulan, Shadowprey Village, Desolace"),
        "Clamlette Surprise · Dirge Quikcleave, Gadgetzan (character level 35)",
    },
    [129]={
        pair("Shaina Fuller · Stormwind","Arnok · Orgrimmar"),
        pair("Shaina Fuller · Stormwind","Arnok · Orgrimmar"),
        pair("Under Wraps · Deneb Walker, Stromgarde, Arathi","Under Wraps · Balai Lok'Wein, Brackenwall, Dustwallow"),
        pair("Triage · Doctor Gustaf VanHowzen, Theramore (character level 35)","Triage · Doctor Gregory Victor, Hammerfall (character level 35)"),
    },
    [356]={
        pair("Arnold Leland · Stormwind","Lumak · Orgrimmar"),
        pair("Arnold Leland · Stormwind","Lumak · Orgrimmar"),
        "Expert Fishing book · Old Man Heming, Booty Bay",
        "Nat Pagle, Angler Extreme · Nat Pagle, Dustwallow Marsh (character level 35)",
    },
}

-- Forever NPC and quest locations, keyed by the displayed trainer or vendor name.
-- https://azeroth.wiki/forever/professions/trainers and linked NPC/quest maps.
-- Deneb Walker: https://www.warcrafttavern.com/forever/guides/profession-trainers/
ns.Data.professionTrainerPoints={
    ["Ainethil"]={1457,.549,.240}, ["Arnold Leland"]={1453,.551,.694},
    ["Balai Lok'Wein"]={1445,.365,.304}, ["Bengus Deepforge"]={1455,.522,.416},
    ["Buzzek Bracketswing"]={1446,.523,.277}, ["Deneb Walker"]={1417,.270,.588},
    ["Dirge Quikcleave"]={1446,.526,.281}, ["Doctor Gregory Victor"]={1417,.734,.368},
    ["Doctor Gustaf VanHowzen"]={1445,.678,.490}, ["Drakk Stonehand"]={1425,.134,.435},
    ["Georgio Bolero"]={1453,.531,.813}, ["Hgarth"]={1442,.492,.572},
    ["Kitta Firewind"]={1429,.649,.707}, ["Kylanna Windwhisper"]={1444,.326,.438},
    ["Lilyssia Nightbreeze"]={1453,.557,.861,5499}, ["Lucan Cordell"]={1453,.529,.745},
    ["Lumak"]={1454,.697,.294}, ["Nat Pagle"]={1445,.585,.600},
    ["Old Man Heming"]={1434,.275,.771}, ["Roxxik"]={1454,.756,.250},
    ["Shaina Fuller"]={1453,.529,.449}, ["Shandrina"]={1440,.495,.671},
    ["Springspindle Fizzlegear"]={1455,.685,.435}, ["Tannysa"]={1453,.544,.842},
    ["Therum Deepforge"]={1453,.636,.372}, ["Timothy Worthington"]={1445,.662,.518},
    ["Wulan"]={1443,.262,.697},
}

-- Copper prices observed in Efficient Games' pinned Forever trainer samples (CC BY 4.0).
-- A pair is the observed range across trainers and discounts. "quest" denotes a quest unlock.
-- Expert books 16072, 16084 and 16083 use ItemSparse.BuyPrice from 1.60.1.71139.
-- Enchanting Expert/Artisan reference fees: https://timesaver.gg/blog/wow-forever-enchanting-guide
ns.Data.professionRankCosts={
    [171]={{9,10},{450,500},{4500,5000},45000},
    [164]={{9,10},{450,500},{4500,5000},50000},
    [185]={{90,100},{450,500},{book=10000},"quest"},
    [333]={{9,10},{450,500},5000,50000},
    [202]={10,500,5000,50000},
    [129]={{90,100},{450,500},{book=10000},"quest"},
    [356]={{90,100},{450,500},{book=10000},"quest"},
    [182]={{9,10},{450,500},{4500,5000},{45000,50000}},
    [165]={{9,10},{450,500},4500,45000},
    [186]={{9,10},{450,500},{4500,5000},{45000,50000}},
    [393]={{9,10},{450,500},{4500,5000},{45000,50000}},
    [197]={{9,10},{450,500},{4500,5000},45000},
}

-- Wowhead Forever profession overviews, leveling guides and teaching-item vendor listings.
ns.Data.professionRecipeLocations={
    [11459]="Alchemist Pestlezugg · Gadgetzan, Tanaris",
    [17553]=pair("Ulthir · Darnassus","Algernon · Undercity"),
    [1231583]=pair("Odd Child · Westfall, after a short quest chain","Apothecary Renferrel · The Sepulcher, Silverpine Forest, after a short quest chain"),
    [10013]="Vendor listed in Western Plaguelands",
    [1252365]="Vendor listed in Mount Hyjal",
    [16969]="Vendor listed in Western Plaguelands",
    [7753]=pair("Vendors in Ironforge, Elwynn Forest and Loch Modan","Vendors in Thunder Bluff, Undercity and Mulgore"),
    [7755]=pair("Vendors in Stormwind","Vendors in Thunder Bluff and Undercity"),
    [20916]=pair("Vendors in Ironforge and the Wetlands","Vendors in Orgrimmar and Undercity"),
    [18238]="Vendor listed in Tanaris",
    [18246]="Vendors listed in Feralas",
    [13419]="Vendors listed in Ashenvale and Stonetalon Mountains",
    [13536]="Vendors listed in Ashenvale and Stonetalon Mountains",
    [25127]="Vendors listed in Silithus and Blackrock Depths",
    [20017]=pair("Vendors in Darnassus","Vendors in Undercity"),
    [20051]="Vendors listed in Moonglade",
    [20015]="Vendors listed in Moonglade",
    [19791]=pair("Vendors in Ironforge","Vendors in Orgrimmar"),
    [19795]="Vendors listed in Winterspring and Riverglades",
    [7929]=pair("Deneb Walker · Stromgarde, Arathi Highlands","Balai Lok'Wein · Brackenwall Village, Dustwallow Marsh"),
    [10840]=pair("Deneb Walker · Stromgarde, Arathi Highlands","Balai Lok'Wein · Brackenwall Village, Dustwallow Marsh"),
    [3778]="Vendors listed in Desolace and Stranglethorn Vale",
    [19049]="Vendors listed in Tirisfal Glades and Western Plaguelands",
    [19048]="Vendors listed in Silithus",
    [19088]="Vendors listed in Silithus",
    [18409]="Darnall · Nighthaven, Moonglade · Tailoring 220",
    [18423]="Darnall · Nighthaven, Moonglade · Tailoring 235",
    [1257487]="Pexmit · Mount Hyjal · Tailoring 250",
    [23662]="Meilosh · Timbermaw Hold, Felwood · Tailoring 255",
    [1297120]="Mishta · Cenarion Hold, Silithus · Tailoring 285",
    [1297121]="Mishta · Cenarion Hold, Silithus · Tailoring 290",
    [1297122]="Mishta · Cenarion Hold, Silithus · Tailoring 295 · Cenarion Circle Honored",
}

-- Trainers in contested zones with access stated by the profession references above.
ns.Data.professionTrainerFactions={
    [1386]="Horde",   -- Rogvar, Stonard
    [2399]="Horde",   -- Daryl Stack, Tarren Mill
    [2836]="Neutral", -- Brikk Keencraft, Booty Bay
    [11098]="Horde",  -- Hahrana Ironhide, Camp Mojache
}
