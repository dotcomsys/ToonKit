# ToonKit quick start

ToonKit supports the WoW Forever client. The version beside the journal title identifies the copy loaded by the game. Editing the development workspace does not change that copy.

## Find the next action

**Journey** shows your steps, the active objective and its destination. Browse guides changes the path. A manual dungeon pickup stays selected until you switch or use the return link. When the guide has no verified connection, choose a local log objective or inspect the destination. A bearing alone gives no path around obstacles.

**Equipment** opens on worn gear. Open **Upgrades**, **Pre-BiS** or **BiS** to search across slots. Open a slot for its candidates and requirements. A missing percentage can mean an empty baseline or incomplete item data. Try a manual build if native talents are unavailable. Refresh retries unresolved items.

**Party quests** use native data first. If your group wants to share more, each player can enable **Settings > Journey > Tracker > Share quest progress**. This sends quest IDs, status and objective counts to the party on hover. No history is saved. An unavailable response does not imply a missing quest.

**Auctions** opens from the journal, Bags or `/tk ah`. Enter an item ID or a link anywhere to read saved prices. Visit an auctioneer to search a name or use **Scan bags** and **Scan market**. A browse low is a preview. Select **Check price** for the listings. You still buy and sell in the native auction house.

Set **Want** before saving a shopping entry. **Watch** adds it to the watchlist. Use **History** for previous asks, **Selling** for alternatives and **Recipes** for learned crafts with fixed ingredients and output. Costs use the available quantities and whole lots. A missing or partial result cannot confirm the shopping bill. Estimated margins exclude fees. Optional provider estimates remain separate.

Hover an item for its local asking price. Hold Shift for more information. To return to Shift-only prices, turn off **Auction prices on hover** in Settings. In **Crafting Materials** or on an eligible BoE equipment target, choose **Check auctions** to inspect that item. Use **Back** to return.

## Crafting Materials

Hover a material for professions and an example recipe. Hold Shift for more examples. In **Bags > Options**, select **Uses for** the last material you hovered or choose **Reagent uses** for the full list. Open **Professions > Crafting Materials** for the full list. Carried reagents come first. Choose In my bags to limit it. Filter by profession, confirmed recipe knowledge or earlier skill range. Press Enter to apply a name, item ID or link. Tool references stay separate. Earlier quantities are for inspection only.

**Learned** means your character knows the recipe. **Client recipe** means the client lists the material. **Guide** and **Catalog** are examples. **Quest craft** requires quest progress. **Unconfirmed** means ToonKit could not verify how to learn it. **Unverified** flags a disagreement with live data. Use **Hide references** for learned recipes only. Open your profession to refresh them.

## Prepare for a dungeon

In **Dungeons**, select a dungeon and open your class prep tab, called **Totems** for Shamans. Check which spells you know before the pull. Choose **Bosses & Loot** under a boss to see the tip beside the loot. Linked map pins also show preparation advice. If a dungeon has no verified tips for your class, use the usual quests, bosses and map tabs.

In the Hall of Thanes, turn left before the closed central entrance and descend toward the Ghostly Attendant. Head north along the gallery, pass the first doors on your right and take the second. Climb east, then turn south in the west aisle toward Faldrim. For a personal recording, start before passing the first opening and walk the entire way to the west aisle. Record the return separately. The orange cross at the stair lip is a gap in the measured ground.

## Check a route or drop

- Hover a destination at the flight master. The time label distinguishes a matching trip, a report with unknown stops and a route that still needs a measurement. Fly an untimed route through landing to record it. Use `/tk flightlog` to review your trips.
- In **Dungeons > Map**, a break in the path marks unverified ground. Walk from one marked landing to the other. ToonKit can resume the selected trace when your position and elevation match the next segment. Use `/tk observations` for personal crossings.
- In **Raids > Loot**, choose a boss. **Check client loot** appears when the client supports an exact journal lookup. Current filters can hide items. **Loot report** separates the native listing from group drops and shows only the selected encounter.
- In **Professions**, open your trade skill to refresh known uses. Choose a recipe to see its materials. Shopping includes only quantities the client confirms. A single verified skill gain is shown as **Craft once**.

## Follow a plan

- In **Talents > Build guides**, choose a spec for your character, then your level or Full build. Wowhead Forever supplies final allocations. ToonKit infers an order for level previews. Published core leaves points open. WoW Forever Builds supplies separate published orders. Click a source label to copy its address. A list with full talent names appears when icons are missing. Green marks the next point the client allows. Hover a node to compare learned and preview ranks. Save preview creates a separate plan without changing your active plan. A conflict later in the order does not invalidate a shorter preview.
- In **Professions**, pick a gathering area and choose **Start** or use **Nearest** in that zone to check for a reachable start. Numbers suggest a circuit. Missing terrain leaves gaps. Choose a point manually when a walk cannot be established. **Repeat** keeps the circuit active. Pause or Stop returns to Journey. Clear a manual waypoint before resuming. Fishing targets just the selected spot.
- For crafting, open the profession window to refresh learned recipes. Select a step to inspect the skill range and shortages. Grey or unchecked steps do not contribute to confirmed totals.
- In **Equipment**, a percentage compares weighted slot scores. A two-handed replacement includes the off-hand. An unmet source or level requirement can leave an item available for preview. Search the auction house again if a shopping price is over an hour old. An empty complete search clears the usable price.

## Continue leveling

1. Type `/tk` and open **Journey**. Choose **Questing**, **Questing + dungeons**, or **Solo speedrun**. The first two share progress and have different dungeon defaults. The solo campaign has separate progress.
2. Choose **Find my next route** to join at your current level, or open **Leveling campaign** and choose a segment. Keep automatic advancement on to follow the linked campaign as you complete its steps.
3. Follow the current action and use **Map** when there is a destination. If the guide shows a prerequisite, do that first. **Skip task** leaves work unfinished. **Undo** restores the last supported manual change.
4. Use **Guide tools** for preparation, quest history, route timings, and retracking. The floating guide also has a Guide tools menu. Direction notes, next actions and progress are configurable under **Settings > Advanced settings > Journey > Guide**.
5. The watched-quest tracker follows Blizzard’s quest watches. Click a title for native quest details or right-click for options. Focusing a watched quest temporarily redirects the arrow. Choose **Resume route** on the floating guide to return.

The floating guide keeps the active task visible without scrolling. Hover for the full instruction or open Journey for the complete step. Click a mapped entrance hint to follow it. Select a mapped preview to see its pin without advancing your current action. When the arrow follows a separate waypoint, use **Resume route** to return to Journey.

## Map icons and paths

In **Settings > Adjust sizes** or **Advanced settings > Maps > Markers**, enter each size and press Enter. World map icons default to 22 pixels (12–40) and minimap icons to 18 (10–32). Continent views use smaller markers. These settings affect ToonKit icons only.

The default layers show dungeon and raid entrances, local cave openings and your current destination. Overlapping entrances share a world map pin. Right-click to cycle through them. Zoom in for caves on a seamless map.

This update switches off optional layers once for existing characters. Use **ToonKit layers** on the world map to enable extra quest, travel, book or gear markers. Book pins appear while browsing the Books map. Flight-master tooltips still work with the extra flight layer off.

When enabled, look for the flight wing, cave entrance, exit arrow, door and distinct dungeon and raid symbols. An exclamation mark means a quest pickup, three dots mean a quest in progress and a question mark means a ready turn-in. Purple headstones mark crypts and signposts mark zone crossings. ToonKit uses the client's native icons where available and falls back to its bundled markers. Click a ToonKit quest giver, objective or signpost to follow it. The guide arrow and map can lead through a known entrance or border crossing. Gold chevrons follow a calculated terrain path. When terrain or a connection is unavailable, a destination alone does not establish a walkable route. Right-click the navigation arrow to resume Journey.

At a flight master, hover a destination. A current measurement with matching stops can start a countdown. An estimate, an older build or a report with unknown stops cannot. Fly an untimed route to record it. A canceled or interrupted ride is discarded. Shift-click a map flight pin to select a departure, then hover a second pin. Shift-click the same departure to clear it. Open **Journey > Flight times** to compare reports.

- If the taxi window hides intermediate stops, the tooltip lists recorded itineraries separately. **Other route** means that ride followed different stops from the one selected.

Near a single known flight master (within 30 yards), hover another world-map flight pin to compare a recorded trip automatically. A Shift-click departure takes priority. Only the taxi window confirms the available route and its current stops.

## Find a way into a zone or back out of a cave

Open **Journey > Guide tools > Zone entrances and flight times**.

- **Zone arrows** in ToonKit layers shows the same roads on the world map and minimap. Hover for the destination. Click to follow the approach. On a stitched map, right-click overlapping arrows to change direction.
- **Walking entrances** lists the routes by zone, including swims and your own recorded crossings. Use **Show crossing** in Journey to preview a stage on the map. **Prefer walking** hides optional flight and hearth suggestions. Required transport steps stay in the guide.
- **Caves and exits** numbers openings that belong to the same structure. Select one to preview the others. **Possible opening** marks an uncertain match. Entered and exited labels record nearby transitions seen on this character. A guide approach can be some distance from the door. With guidance running, **Return to the entrance** appears in Guide tools when ToonKit observes a nearby entry. This points back to where you entered and cannot trace every underground turn. For an unmapped crossing, choose **Save last entrance** or **Save last exit** in Guide tools. Exit observations expire after 90 seconds. Saved pins belong to your character. Choose **Forget my marker** in Caves and exits to remove one.
- **Flight times** lists destinations learned from flight masters on this character. Open the taxi map at each departure point to refresh its routes. **My routes** prioritizes your account’s completed trips with the same build, faction and ordered stops. It shows the average, last trip and observed range. The matching stops label requires the same ordered path as a DBM, ToonKit, Travelcraft, Flight Recorder or TOG Tools recording. Endpoint reports come from InFlight, FlyTravelTimes, DBM, Travelcraft, Flight Recorder and Ultimate Flight Timer (UFT). UFT times use base speed. A speed bonus can shorten your ride. When a personal trip has no readable stops, its export uses >?> between its endpoints and the time stays separate from direct flights. The countdown prioritizes personal trips, then trips with matching stops, then endpoint reports marked stops unknown. Without a report or after the reported time passes, the display shows elapsed time. Browse **Horde reports** or **Alliance reports** even before visiting a flight master. The reports include your account’s measured trips on the current build, including routes flown by other characters of that faction. A range shows differing endpoint reports. Reports can overlap. They do not establish which flights you can take. **Copy recorded flight times** opens a local report of your timed routes without player names. Nothing is sent automatically.

- **Hidden approaches** lists mapped gates, passes, lifts and building approaches.

For supported underground tasks, the Journey arrow targets the approach first. Within 12 horizontal yards of the approach or indoors near the approach or objective, it resumes the objective. This never marks the quest complete. Dungeon routes can open the floor map from the floating guide.

In **Journey > Way in**, preview a guide approach, the next named walking landmark when available, and up to five openings or approaches within 200 horizontal yards of the objective. Different floors may overlap. **Ahead** previews upcoming stops without advancing the guide.

On the world map, enable **ToonKit Layers > Show ToonKit map layers**. **Caves, crypts and exits** and **Passes, gates, lifts and buildings** control both maps. Gold marks openings, purple marks crypts, green marks exits or a return point, and blue marks walking landmarks. Click a marker to navigate. Right-click a shared world map pin to cycle destinations. Gold minimap dots follow a calculated walking path where terrain data is available.

## Use bags and compare equipment

- Use **Open bags** or `/tk bags` to see carried items. Use the character button to browse recorded bags. Those snapshots are read-only.
- Search `ilvl:>=40` for equipment item level or `level:<=48` for required character level. Hover materials for confirmed learned recipes and general uses. Recipe rows distinguish the sourced minimum skill, the character's current skill and whether learning is confirmed. Shift-hover for a longer recipe list.
- **Equipment** opens your worn slots. Select **Upgrades**, **Pre-BiS** or **BiS**, then a slot. The Pre-BiS bar counts owned top targets for slots you have ranked for this build and level. **Slot search** filters by source. **Raid loot** opens the raid journal.
- **Raids** includes Hyjal Summit, The Barrow Deeps and Onyxia’s Lair. Choose an entrance to place a waypoint. Choose a numbered encounter on **Raid map** to open its loot. **Overview** retains the separate boss diagram. Hyjal Summit has four levels. The three indoor levels use room diagrams.
- Use **Previous** and **Next** for overflowing journal content. The floating guide and separate tracker have their own controls.
- The bank uses Blizzard’s frame. In a bulk review, check the exact stacks and exclusions before confirming. Ordinary item click and drag controls still use the native item templates.

## Find a dungeon quest or a book

- In **Dungeons**, search by name or ID. Use the wheel over a list or its details to move them independently. Quest chains are grouped by prerequisite and numbered within the dungeon. Parallel branches can share a step. **All** includes quests for other characters. **Do now** keeps the original step numbers.
- **Include in Journey** and **Leave out of Journey** control dungeon preparation for that quest in the questing campaign. Native quest tracking is separate.
- Use the map icon on a dungeon card, or Shift-click a dungeon or raid journal entrance on the world map or minimap. A normal click follows the entrance.
- Choose **2D Map**, **Blueprint**, **3D Blueprint** or **3D Textured**. ToonKit remembers the preference when you open a boss or another floor. Hover an unavailable mode to check which floor data or client feature is missing. Use **All floors** to compare levels. Teal surfaces show changes in height. Floor spacing is schematic. The Dungeon renderer line in `/tk diagnostics` shows the active mode.
- **Follow next stop** uses this visit's progress. **View all** keeps guidance active. **Stop following** ends it. When guidance pauses at a gap, walk on foot from the named landing to the next. Check **Dungeon crossing** in `/tk diagnostics` and use `/tk observations` for your local record.
- On multi-step routes the numbered strip shows visits in travel order. **Previous** and **Next** follow that order, including returns to earlier rooms. **Back** revisits your last selection. Open the floor menu to browse another wing or **Follow my floor** when the client identifies your location.
- Use **Run** to select among alternate guides on the same floor, including Maraudon's Purple, Orange and Both sides and Dire Maul North's Full clear and Tribute run. Only the selected route is drawn.
- Right-drag in 3D to turn and tilt. Use the wheel or **+** and **-** to zoom, left-drag to pan and middle-click to fit. **Find me** centers on a valid player position or the reported room. A gold outline marks the current room. On picture maps the arrow needs an in-bounds Forever world position and a uniquely identified floor. A room name alone never places an arrow. Right-click a stop in the left column to center it. **Reset** restores the starting view.
- **Relief** shows sampled terrain in blue near surveyed routes. The overlay pauses during right-drag and returns when you release the button. A visible patch of floor may still have a closed door.
- Right-click a numbered boss pin in 2D or 3D to focus its approach when available. Use the arrows beside **Trace route** for earlier or later sections. Left-click opens loot.
- Zoom in and right-drag to rotate around the center of the view. Blue lines on neighboring floors show other sections of the selected run. Orange dashes mark gaps in the floor survey. Hover **Jump**, **Swim** or **Lift** for the guide instruction.
- **Done** tracks confirmed boss kills since entering the instance. **Next** marks the first remaining regular stop on the selected section or floor. Leaving the world or reloading clears this progress.
- In **The Hall of Thanes**, turn left before the closed door. Pass the Ghostly Attendant in the west corridor. Continue north past **Skip 1** on your right. Use the **second doors** marked **Use 2** to climb toward Faldrim. The door choice comes from a player report. The arrow pauses at the unmeasured section and resumes at the lower west aisle beside the tomb. For An Ancient Grudge, return through the same second doors to the attendant or defer the hand-in. Each direction needs its own continuous walk to enable guidance across the gap. Resume in the lower gallery toward Magmatus. Turn through the middle door and left before the rubble. From Magmatus, leave by the **west opening A** and climb toward **B**. Bear left into the hall to Plunder. Guidance across the north bridge to Durgen requires evidence of a Plunder kill this visit.
- **Up** and **Dn** indicate mapped stairs. **To** and **From** open connected guide sections. When a route revisits a staircase, use the numbered steps to choose the exact visit. A From link lets you review a previous section even if you cannot walk back. The 3D view uses the floors' relative positions and sizes where map coordinates are available. Vertical spacing is schematic.
- Choose **Trace route** on a long path to zoom in. Step through the highlighted sections with **<** and **>**. Choose **All** to see the whole path again. Hover the part number for approximate length and height change on a continuous survey, or a warning about an unconfirmed gap. The controls work in Detail and 3D.
- On maps with the **Floor trace** key, gold follows the sampled floor and orange dashes mark gaps covered only by guide directions. In 3D, thin vertical lines show the route's height relative to the flat map. Trace route centers each section as you rotate. Floors without a survey still show the guide.

On an untimed multi-stop flight, the tooltip may show a separately recorded trip from your departure point to an intermediate destination. That duration includes landing there. It does not predict the total time for your selected flight.
- Follow the gold arrows along the suggested route. Blue lines are side trips. Hover over **!** for instructions or click the note in the left column to zoom to it. Click a numbered boss with a loot entry to see drops. From loot, **Dungeon map** or **Raid map** reopens the mapped boss floor.
- Use **+** and **−** to zoom, drag to pan, and select **Fit** to reset. The player arrow is available on compatible native interior maps. **Entrance area** opens the outdoor approach.
- Open **Books** in the journal or use `/tk world`. Search the collection and select a zone and book for its progress, source, and recorded locations. **Milestone rewards** shows the donation rewards. **Browse on map** opens the optional map list, where **Back to journal** restores the collection page.

## Change settings or report a problem

- The status bar’s right-click action and `/tk xp` open **Status bar** settings directly. Use `/tk bar` to toggle the bar.
- Press **M > ToonKit layers** to choose map overlays. The optional seamless map integration depends on a compatible installed provider.
- With the auction house open, choose **Bags > Options > More tools > Check bag AH prices**. Available prices appear in bag tooltips. To look up an individual item's buyout, hover it and choose **Check AH price of hovered item**.
- Use `/tk diagnostics` to copy a local report. It includes the running UI revision. Note the character, quest or item, and the visible action that led to the issue.


### Journey and recorded locations

- **Route ahead** previews upcoming actions. **Preparation** shows listed supplies, class and service reminders, and nearby travel tools. **In log** shows previously accepted quests scheduled for later in this guide. Previewing them preserves your current task.
- In **Caves and exits**, select a zone and an interior route where available. Previous and Next select checkpoints. **Follow trail** starts at the selected checkpoint and advances when your position and height match. If height is unavailable, select the next checkpoint manually and choose **Follow trail** again. Click a **Follow trail** note in Journey to start at the entrance. Right-click the arrow to stop. Projected exterior openings on interior maps have no confirmed floor or reverse route. **Guide me out** returns to the last observed entry point while inside. A temporary indoor transition may be a building.
- **Dungeons > Navigate to entrance** lists recorded approaches on supported dungeons. **Raids > Loot** separates additional group drops observed across your account from the published loot list.
