local addonName, ns = ...
-- Quest-specific reference hints. These are search areas, never sightings,
-- completion evidence or loot-table entries. See FOREVER-1.94.md for sources.
ns.Data.questFieldTips={
    [2865]="Loot Scarabs inside Zul'Farrak for Uncracked Scarab Shells. Look for neutral beetles along the way.",
    [3042]="In Zul'Farrak, loot Sandfury Blood Drinkers, Shadowcasters and Witch Doctors for Troll Temper.",
    [2770]="Use the Mallet of Zul'Farrak at the gong by the pool. Defeat Gahz'rilla and loot the scale.",
    [2988]="Search two Witherbark villages in The Hinterlands. The first two cages are in Zun'watha near 23, 59. Go east to Hiri'watha near 32, 57 for the third.",
}
ns.Data.questObjectStops={
    [2988]={
        {objective="First Cage",name="First cage in Zun'watha",map=1425,x=.233,y=.588},
        {objective="Second Cage",name="Second cage in Zun'watha",map=1425,x=.231,y=.588},
        {objective="Third Cage",name="Third cage in Hiri'watha",map=1425,x=.320,y=.573},
    },
}
-- Encounter IDs from Forever Dungeon Routes. Quest 96395 in LiveForever
-- and Wowhead Forever. The quest pin identifies a room, not an NPC spawn.
-- Midpoints of the 71427 survey portals in audit/hall-71427.json.
-- The player's entrance-to-Faldrim correction selects the second pair.
-- These are landmarks in (north, west, height), never a walkable spline.
ns.Data.faldrimDoors={
    skip={26.42074,58.78692,-10.64762}, -- portal 4
    lower={81.74996,58.78694,-10.64762}, -- portal 5
    upper={81.74945,40.21995,.06026}, -- portal 8
    back="From the west aisle, retrace the second doors down to the gallery. Head south to the attendant.",
    outward="Continue north past the first doors on your right. Take the second doors and climb toward Faldrim.",
}
local turn=ns.Data.faldrimDoors.outward
ns.Data.routeInstructions={
    [3493]={quest=96395,name="Faldrim",text="Go left before the closed door. Descend west. "..turn,
        pickup="Go left before the closed door. Ask the Ghostly Attendant in the west room for An Ancient Grudge. "..turn,
        blocked="Leave the attendant for now. Go west around the closed door. "..turn,
        active="Go left around the closed door into the west room. "..turn,
        skipped="Pickup skipped. Go left to the west room. "..turn,
        deferred="Hand-in deferred. From the tomb take the southeast stairs toward Magmatus.",
        done="An Ancient Grudge complete. "..turn,
        unknown="Go left to the west room. Check An Ancient Grudge with the Ghostly Attendant. "..turn,
        ["return"]="Return to the Ghostly Attendant to turn in An Ancient Grudge. "..ns.Data.faldrimDoors.back},
    [3495]={name="Magmatus",text="South of the tomb, descend the southeast stairs. Turn north in the lower gallery, then east through the middle door. Turn left before rubble. Defeat the summoner before Magmatus."},
    [3494]={name="Plunder",text="From Magmatus take the west opening (A), not the south passage. Climb west and bear left at the hall entrance (B). Find Plunder between the pillars."},
    [3496]={name="Durgen",requires=3494,locked="Check the pillars for Plunder. The north gate needs a confirmed kill this visit. If you joined late, check the gate in person.",
        text="After Plunder, check the north arch. Cross the bridge through the aligned doors to Durgen. After the kill, look for the vault lever for the return shortcut."},
}
