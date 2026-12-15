local addonName, ns = ...
-- Encounter IDs from Forever Dungeon Routes. Quest 96395 in LiveForever
-- and Wowhead Forever. The quest pin identifies a room, not an NPC spawn.
ns.Data.routeInstructions={
    [3493]={quest=96395,name="Faldrim",text="Go left before the closed door. Descend west, go north and climb the right stairs to Faldrim's tomb.",
        pickup="Turn left before the closed door. In the west room, ask the Ghostly Attendant for An Ancient Grudge. Go north and climb the right stairs to Faldrim.",
        blocked="Leave the attendant for now. Take the left corridor, then climb the north stairs to Faldrim.",
        active="Go left around the closed door. Climb the north stairs from the west room and defeat Faldrim by his tomb.",
        skipped="Pickup skipped. Take the west corridor around the closed door to Faldrim.",
        deferred="Hand-in deferred. From the tomb take the southeast stairs toward Magmatus.",
        done="An Ancient Grudge complete. From the west room, climb back to Faldrim's tomb.",
        unknown="Take the west corridor. Check An Ancient Grudge with the Ghostly Attendant if needed. Take the north end stairs to Faldrim.",
        ["return"]="Return to the Ghostly Attendant in the west room. Leave the tomb by the west stairs. Turn in An Ancient Grudge before heading east."},
    [3495]={name="Magmatus",text="South of the tomb, descend the southeast stairs. Turn north in the lower gallery, then east through the middle door. Turn left before rubble. Defeat the summoner before Magmatus."},
    [3494]={name="Plunder",text="From Magmatus take the west opening (A), not the south passage. Climb west and bear left at the hall entrance (B). Find Plunder between the pillars."},
    [3496]={name="Durgen",requires=3494,locked="Check the pillars for Plunder. The north gate needs a confirmed kill this visit. If you joined late, check the gate in person.",
        text="After Plunder, check the north arch. Cross the bridge through the aligned doors to Durgen. After the kill, look for the vault lever for the return shortcut."},
}
