# ToonKit — WoW Forever

WoW Forever, Interface 16001.

**Tooltips.** Hover a material for its professions. Hold Shift while hovering for learned recipe examples, recorded alt stock and available auction data. Find full recipe lists in Professions > Reagent uses. Shift-hover map pins for extra details.

**Map layers.** Open ToonKit layers on the world map to toggle zone arrows, boats and ferries, or cave and tomb markers. Hover a gold arrow for the destination and click to mark the crossing. Red arrowheads warn of one-way drops. Road approaches without a confirmed crossing are labeled separately. Zoom into a zone to see local crossings and caves.

**Dun Morogh to Wetlands.** Take North Gate Pass or South Gate Pass east into Loch Modan, then follow Dun Algaz north. Select the Dun Algaz crossing to follow the four tunnels in order. Each mouth names the destination for someone entering from that side. The shortcut above Gnomeregan involves a fatal fall and is excluded from walking directions.

**Crossings and caves.** Hover a crossing for its destination and a short direction. At a shared entrance such as Timbermaw Hold, right-click on either map to switch destinations, then left-click to navigate. A cave's "west side" label describes the opening's position. Only documented paths name a destination. The walking guide skips one-way drops, the locked Searing Gorge gate and crossings with no known departure. You can select a marked gate or drop manually. ToonKit saves nearby ground crossings for your character and client build.

**Local observations.** Use /tk flightreport for route averages, /tk flightlog for the last 512 individual measurements and /tk observations for dungeon walks, entrances and encounter loot. Reports stay local. An untimed destination has no applicable recording yet. A resumed trip cannot drive a countdown. On dungeon maps, orange dashes indicate a break in survey coverage. Green traces show a walk recorded by this character. Gates and boss requirements can still change between runs.

**License and credits.** ToonKit is distributed under GPL-3.0-only. Journey includes independently authored ToonKit routes and an optional GPL-licensed Polestar guide source. Choose it in Journey > Leveling campaign. Quest facts and other datasets retain their original notices. See [LICENSE.txt](LICENSE.txt), [SOURCES.md](SOURCES.md) and [Licenses](Licenses/).

Use /tk for the journal, /tk dungeons for dungeon search, /tk gear for the equipment finder, /tk bags for categorized player bags, /tk world for the Books journal, and /tk settings for configuration. Bank interaction uses Blizzard's banker frame. See [Quick start](QUICKSTART.md) for the current navigation paths.

ToonKit saves account-wide preferences, including Inventory layout and category rules, in the WoW client's SavedVariables. Per-character item assignments and progress stay with each character. If you rename or replace the add-on folder, WoW uses a different SavedVariables filename: with the game closed, preserve a backup and copy the previous add-on's `.lua` and `.lua.bak` SavedVariables files to the new add-on folder name under `WTF/Account/<account>/SavedVariables/`. The SavedVariables names inside the file remain compatible across ToonKit updates.

The watched-quest tracker uses native quest watches, difficulty colors, zone groups, collapse controls and right-click Untrack. Click a title for native quest details. Shift-click untracks, or links to an active chat edit box. Ctrl-drag the corner to resize. Right-click the header for layout controls. Use Prev and Next when the list exceeds the available height.

In Dungeons, use the mouse wheel over the quest, boss, loot or search pane. Quest step numbers count linked quests in this journal. Parallel requirements can share a step. Check the detail pane for prerequisite choices and quests outside the dungeon. The 3D view projects client map tiles onto schematic layers. Tilt or rotate the layers, zoom with + and -, and drag to pan. In Hall of Thanes the westward arrows give a direction only. The paths are approximate.

Journey shows the current task with Skip task, Pause and Map. The Guide tools menu includes Undo, preparation, timing and history. Gear targets are shared with dungeon loot and Equipment. Start hunt preserves the prior route. Native quest reward annotations display compact upgrade status. The player chooses, equips and sells items.

The navigation arrow rotates with your character and follows mapped walking paths, source-marked entrances and map connections. Install ToonKit and its four bundled `ToonKit_Walking*` folders together in your AddOns folder. ToonKit loads the walking engine and the needed continent's terrain on the first eligible route, outside combat. The engine unpacks the regions it searches. The arrow labels a direct bearing when a walking route is unavailable. Use `/tkway 45.2 61.8` for a custom waypoint, append a known world elevation such as `@110` for above or below guidance, and use `/tkway reset` to return to Journey navigation.

Equipment and /tk gear open the worn-slot view. Choose a slot to rank upgrades, Pre-BiS or BiS. The bar tracks ownership of fully scored Pre-BiS targets for reviewed slots at your current build and level. Slot search filters by source and ownership. Raids opens encounter loot and schematic maps. Saved sets tracks Blizzard equipment sets and optional custom targets.

With the auction house open, choose **Bags > Options > More tools > Check bag AH prices** to look up your live bag items together. Bag tooltips label AH browse prices and individual buyout observations separately. ToonKit also displays prices from Auctionator or TradeSkillMaster when those add-ons have data.

The XP bar shows current XP, total XP for the level, and percent progress whenever the bar is visible. Customize or hide the label under **Settings > Status bar > XP bar**.

Book collection and donation are separate states. The source-backed catalog has disputed/unavailable entries excluded, and pickup locations remain community reports where noted. Native collection evidence takes precedence.

Current item facts, equipment eligibility and talent observations come from the native Forever client. Unsupported old-build effect models do not enter ordinary recommendations. Gear scores are advisory stat estimates, not universal BiS or measured DPS. Missing source facts remain unknown.

Source provenance and notices are retained in SOURCES.md, SOURCE-MANIFEST.json and Licenses/. The combined addon is distributed under GPL-3.0-only with the required corresponding licensed inputs. Reproduce current authored dungeon/library data using tools/Import-LiveForever.py in the development workspace. Never distribute an unmatched addon/source pair.

The source companion includes the editable add-on, build tools and corresponding inputs. Historical research exports remain in the development workspace. In-game acceptance is pending.
