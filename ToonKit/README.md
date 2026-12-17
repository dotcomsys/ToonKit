# ToonKit — WoW Forever

WoW Forever, Interface 16001. Review version 1.88. See QUICKSTART.md for flight recording, dungeon crossings and raid loot.

**Auctions.** Type /tk ah or choose Auctions. Check saved items anywhere. Scan bags or look up current listings at an auctioneer. Hover items for prices and hold Shift for details. Open Shopping to review shortages, including how many units the listed lots supply.

**Party quests.** Hover the quest in your tracker, Journey, the journal or on a pin. Optional count sharing lives under Settings > Journey > Tracker. Each party member opts in separately.

**Equipment.** Open Upgrades, Pre-BiS or BiS for all slots. Inspect a slot for sources and score details. Estimates and level-gated targets stay separate from ranked targets.

**Dungeon maps.** Use Follow next stop for guidance. View all changes the view. Stop following ends guidance. Walk between the marked landings to record an unsupported crossing locally. Open /tk diagnostics to see the renderer and capture state.

**Gathering.** Choose an area and Start. Follow the numbered markers. Pause or Stop to return to Journey. A manual waypoint takes priority. Fishing spots are separate destinations.

**Timing.** Matching measurements support countdowns. Estimates, older builds and endpoint reports stay labeled. The shopping list uses the last complete comparable auction search for up to an hour. Partial results cannot replace it.

**Talent guides.** Save preview keeps just the selected points as a separate plan. Your class is automatic. Pick your specialization and activity. Wowhead Forever shows published final ranks with a ToonKit point sequence. WoW Forever Builds shows separate published orders. Choosing a level displays the ranks up to that level. Choose Full build to see the final allocation. My talents shows learned ranks. Check any mismatch before spending points.

**Profession plans.** Select a step to see its recipe, skill window and estimated crafts. Excluded rows stay visible for reference. Hover a shopping material for your last vendor visit and comparable auction price. Click it for uses. Save known shortages to the auction shopping list.

**Crafting Materials.** Hover a material for professions and an example recipe, even on a gatherer. Hold Shift for up to five recipes, recorded alt stock and available auction data. **Learned** means the character knows the recipe. **Client recipe** shows a readable material slot without confirmed learning. **Guide** identifies a Polestar example. **Catalog** shows an earlier Forever recipe. **Quest craft** requires quest progress. An **Unconfirmed** entry has no verified learning source. Earlier trainer ranks are historical. Open **Professions > Crafting Materials** for the indexed list and a switch to hide references. Search by name, item ID or link even when your bags are empty. After hovering a material, open **Bags > Options** for a direct shortcut. Shift-hover map pins for extra details.

**Map layers.** Turn on **Zone arrows** in ToonKit layers to show exits on the zone map and minimap. Hover for the destination and click to mark the approach. Gold arrows point along the local road. Red arrows warn of a one-way drop. When markers overlap on the world map, right-click to cycle through them. Hold Shift for coordinates and details.

**Westfall.** Take the northeast road to Elwynn Forest or the east road to Duskwood. Find the swim toward Stranglethorn Vale under **Journey > Walking entrances**.

**Dun Morogh to Wetlands.** Take North Gate Pass or South Gate Pass east into Loch Modan, then follow Dun Algaz north. Select the Dun Algaz crossing to follow the four tunnels in order. Each mouth names the destination for someone entering from that side. The shortcut above Gnomeregan involves a fatal fall and is excluded from walking directions.

**Crossings and caves.** A road sign can guide you to a pass even when the full crossing is unknown. The guide resumes when you reach the named zone. Timbermaw Hold lists both branches at the shared entrance. The walking guide skips one-way drops, the locked Searing Gorge gate and crossings with no known departure. **Walking entrances** also lists alternate crossings and your recorded paths on this client build. A cave's "west side" label describes where the opening is. Only documented paths name a destination.

**Local observations.** Use /tk flightreport for route averages, /tk flightlog for the last 512 individual measurements and /tk observations for dungeon walks, entrances and encounter loot. Reports stay local. An untimed destination has no applicable recording yet. A resumed trip cannot drive a countdown. With unknown stops, the timer shows elapsed time alongside any reported endpoint range. On dungeon maps, orange crosses mark survey gaps. Orange dashes show guide-only paths. Green traces show a walk recorded by this character. Gates and boss requirements can still change between runs.

**License and credits.** ToonKit code is GPL-3.0-only. Journey includes independently authored ToonKit routes and an optional GPL-licensed Polestar guide source. Choose it in Journey > Leveling campaign. Quest facts and other datasets retain their original notices. See [LICENSE.txt](LICENSE.txt), [SOURCES.md](SOURCES.md) and [Licenses](Licenses/).

Use /tk for the journal, /tk dungeons for dungeon search, /tk gear for the equipment finder, /tk bags for categorized player bags, /tk world for the Books journal, and /tk settings for configuration. Bank interaction uses Blizzard's banker frame. See [Quick start](QUICKSTART.md) for the current navigation paths.

ToonKit saves account-wide preferences, including Inventory layout and category rules, in the WoW client's SavedVariables. Per-character item assignments and progress stay with each character. If you rename or replace the add-on folder, WoW uses a different SavedVariables filename: with the game closed, preserve a backup and copy the previous add-on's `.lua` and `.lua.bak` SavedVariables files to the new add-on folder name under `WTF/Account/<account>/SavedVariables/`. The SavedVariables names inside the file remain compatible across ToonKit updates.

The watched-quest tracker uses native quest watches, difficulty colors, zone groups, collapse controls and right-click Untrack. Click a title for native quest details. Shift-click untracks, or links to an active chat edit box. Ctrl-drag the corner to resize. Right-click the header for layout controls. Use Prev and Next when the list exceeds the available height.

**Dungeon preparation.** Select a dungeon and open your class prep tab. Shamans use **Totems**. The tab appears when the dungeon has specific guidance for your class. Select **Bosses & Loot** under a tip to open that encounter. The same advice appears above boss loot and on linked map pins. Check the status on each spell. A training level alone cannot confirm a learned spell. The tips describe specific mechanics and leave all casting to you.

In Dungeons, use the mouse wheel over the quest, boss, loot or search pane. Quest step numbers count linked quests in this journal. Parallel requirements can share a step. Check the detail pane for prerequisite choices and quests outside the dungeon. Choose 3D on a surveyed floor. Blueprint is the default. The Textures and Blueprint buttons remember your last choice. Right-drag to rotate and tilt, drag to pan, and use the wheel to zoom. Select a floor or height slice to inspect overlapping passages. The lowest slice comes first. Dim paths can leave the slice. Find me uses your height where available. Floor spacing is schematic. Blue surfaces show sampled areas, teal marks slopes and amber marks door frames. Check locks in game.

Choose a surveyed section or Hall leg to follow the next turn. The guide arrow needs a matching client, readable position and height and no active custom waypoint. It stops at uncertain crossings. Settings > Dungeon overlay enables a small click-through local view inside instances. In Hall of Thanes use the west corridor before the closed door. When An Ancient Grudge is ready, select the first leg to return to the west room or defer the hand-in. On leg 3 follow A west to B toward Plunder. Check the north gate after the kill.

Journey shows the current task with Skip task, Pause and Map. The Guide tools menu includes Undo, preparation, timing and history. Gear targets are shared with dungeon loot and Equipment. Start hunt preserves the prior route. Native quest reward annotations display compact upgrade status. The player chooses, equips and sells items.

The navigation arrow rotates with your character and follows mapped walking paths, source-marked entrances and map connections. Install ToonKit and its four bundled `ToonKit_Walking*` folders together in your AddOns folder. ToonKit loads the walking engine and the needed continent's terrain on the first eligible route, outside combat. The engine unpacks the regions it searches. The arrow labels a direct bearing when a walking route is unavailable. Use `/tkway 45.2 61.8` for a custom waypoint, append a known world elevation such as `@110` for above or below guidance, and use `/tkway reset` to return to Journey navigation.

Equipment and /tk gear open the worn-slot view. Choose a slot to rank upgrades, Pre-BiS or BiS. The bar tracks ownership of fully scored Pre-BiS targets for reviewed slots at your current build and level. Slot search filters by source and ownership. Raids opens encounter loot and schematic maps. Saved sets tracks Blizzard equipment sets and optional custom targets.

With the auction house open, choose **Bags > Options > More tools > Check bag AH prices** to look up your live bag items together. Repeat after each complete batch of up to 100 keys. Bags > Options > More tools > AH shopping and selling holds saved items and material shortages. Search each item for fresh prices, changes and a selling comparison. Confirm any transaction in the native auction house. Shift-hover bag items for separate browse, exact-link or partial prices. ToonKit also displays prices from Auctionator or TradeSkillMaster when those add-ons have data.

The XP bar shows current XP, total XP for the level, and percent progress whenever the bar is visible. Customize or hide the label under **Settings > Status bar > XP bar**.

Book collection and donation are separate states. The source-backed catalog has disputed/unavailable entries excluded, and pickup locations remain community reports where noted. Native collection evidence takes precedence.

Current item facts, equipment eligibility and talent observations come from the native Forever client. Unsupported old-build effect models do not enter ordinary recommendations. Gear scores are advisory stat estimates, not universal BiS or measured DPS. Missing source facts remain unknown.

Data from ForeverDB.net (https://foreverdb.net)

Source provenance and notices are retained in SOURCES.md, SOURCE-MANIFEST.json and Licenses/. Any future GPL-3.0-only distribution requires cleared corresponding source and notices. Reproduce current authored dungeon/library data using tools/Import-LiveForever.py in the development workspace. Never distribute an unmatched addon/source pair.

The source companion includes the editable add-on, build tools and corresponding inputs. Historical research exports remain in the development workspace. In-game acceptance is pending.
