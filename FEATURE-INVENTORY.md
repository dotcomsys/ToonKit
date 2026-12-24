# ToonKit feature inventory and acceptance checklist

This inventory accompanies [feature preservation](FEATURE-PRESERVATION.md). A checked offline case establishes behavior with its stated inputs. Live acceptance is separate.

## 2.00 Live talent point totals

See the [review ledger](FOREVER-2.00.md) and [provider inventory](audit/providers-200.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] | Open Rotation and cooldowns on a character with more points than the standard leveling guide. Check the reference, key spells, player frame and automatic spec changes. Compare purchased points, spent currency and unspent points in Diagnostics. | rotation_points_200, rotation_spec_199, rotation_guide_194, cooldown_hud_197 |
| [ ] | Compare My talents and My level with the native window. Confirm rank caps, the next legal point, bonus ranks and reminders. Check saved plans, auto gear profiles and click healing. Confirm that a partial read cannot authorize spending. | rotation_points_200, talents, wowhead, healing_frames_194, equipment, equipment_page_198 |

## 1.99 Automatic rotation detection

See the [review ledger](FOREVER-1.99.md) and [provider inventory](audit/providers-199.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] | Enable Rotation and cooldowns on a character with spent points. Check the reference and player frame after login, a point change, a spec switch and a reset. Confirm changes appear without a command. | rotation_spec_199, rotation_guide_194, cooldown_hud_197 |
| [ ] | Check Native spec and Rotation spec in /tk diagnostics while talent details load. Verify unapplied changes, unavailable data and conflicting totals. Confirm that previews, manual gear choices and bonus ranks cannot authorize purchases. | rotation_spec_199, talents, wowhead, equipment, equipment_page_198 |

## 1.98 Equipment searches

See the [review ledger](FOREVER-1.98.md) and [provider inventory](audit/providers-198.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] | Open Upgrades with uncached items. Type without pressing Enter, scroll both panes and open a picker or More. Verify that progress leaves the controls in place and the selected item remains visible in its details. | equipment_page_198, equipment |
| [ ] | Switch pages during loading, return, check Tracked and inspect a recipe. Use a consumable, swap a weapon and choose Refresh. Verify that only changes to relevant gear trigger new comparisons. | equipment_inventory_192, equipment, recipe_buttons_190 |

## 1.97 Clickable Shaman totems and class cooldowns

See the [review ledger](FOREVER-1.97.md) and [provider inventory](audit/providers-197.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] | Enter a party dungeon as a Shaman. Left-click the first priority and a side button. Change targets and role during combat. Check that numbers move and spells stay fixed. Test closing, disabling clicks and leaving during combat. | totem_cast_197, totem_hud_196 |
| [ ] | Place all four elements, replace one from an action bar, hover for names, verify expiry, recall and instance exit. Check green marks, sweeps and the last five seconds. | active_totems_197, totem_cast_197 |
| [ ] | Turn on /tk cooldowns, change spec or role, check suggestions, charge recovery, restricted cooldowns and the player frame. Reposition, reset and switch off. Check the Shaman HUD, party badges and manual click healing together. | cooldown_hud_197, rotation_guide_194, totem_units_195, healing_frames_194 |

## 1.96 Shaman HUD

See the [review ledger](FOREVER-1.96.md) and [provider inventory](audit/providers-196.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] | In a party dungeon with the journal closed, select trash, a boss, and then a different boss. Change role, check first priority, then open and close Details. | totem_hud_196, totem_guide_194 |
| [ ] | Check normal and sorted compact party frames, secret health and simultaneous cleanses. Test click healing under the new overlay and after a party reorder. | totem_units_195, totem_hud_196, healing_frames_194 |
| [ ] | Position the HUD with /tk totems, reload, test reset and verify preview expiry outdoors. Compare both role previews, a custom pull and all encounter notes. | totem_hud_196, qol-ui, totem_plans_195 |

## 1.95 Shaman dungeon plans and unit frames

See the [review ledger](FOREVER-1.95.md) and [provider inventory](audit/providers-195.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] | Compare DPS and healing in Totems, add two creatures, clear, follow a boss link and switch dungeons. | totem_plans_195, class-prep |
| [ ] | Compare targets, duplicate nameplates, engaged party targets and departing mobs. Confirm a Ring of Law opponent replaces the opening cue. | totem_plans_195, totem_guide_194 |
| [ ] | Check target and boss deduplication, poison and disease together, missing health, role overrides and opt-out. Drag to a new position and reload. | totem_units_195, healing_frames_194 |

## 1.94 quest directions, auction refresh and class controls

See the [review ledger](FOREVER-1.94.md) and [provider inventory](audit/providers-194.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] Objective tracker | Drag quests and materials separately with the quest wheel option off and on. Check that no bars or pager appear. Compare with dungeon journal scrolling. | objectives_190, dungeon_render_189 |
| [ ] Quest locations | Hover items with indoor and underwater sources. Right-click a guide stop, finish that item and reopen the menu. Open an encounter link in a dungeon quest. | journey_hints_189, dungeon_render_189 |
| [ ] Quest sparkles | Enable the effect near quest objects. Check a graphics preset change, opt-out and existing outline preferences. | objectives_190 |
| [ ] Auction prices | Open a cold auction panel outside combat. Check the saved count or scan reason in diagnostics and hover tradeable items after a completed request. | auction_snapshot_189, market-depth |
| [ ] Healing | Enable click healing in a healing build. Verify each binding, range and roster updates. Check spec switches and combat lockdown. | healing_frames_194 |
| [ ] Rotation | Test a learned cooldown and a spec change. Check unavailable or restricted readings and the reference order. | rotation_guide_194 |
| [ ] Totems | Enter and leave a party dungeon as a Shaman. Test both roles on a pack and a boss. Verify known ranks and one choice per element. | totem_guide_194, class-prep |

## 1.93 tracker visibility and Journey destinations

See the [review ledger](FOREVER-1.93.md) and [provider inventory](audit/providers-193.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] Quest tracker | Scroll a full quest list with no recipes. Check for an unobstructed footer. Track a recipe in Professions, collapse the section, remove the last recipe and track another. Check the timer and the two independent scroll positions. | objectives_190 |
| [ ] Journey | Select the Zul'Farrak pickup for Witherbark Cages from Tanaris with a separate Ironforge waypoint. Check that the destination appears once, the NPC is visible, and hovering shows the travel limitation. Check expanded instructions and a verified crossing. | journey_hints_189, journey-workflow |

## 1.92 Equipment and Powderfuse Port

The [review ledger](FOREVER-1.92.md) records the changes and [provider inventory](audit/providers-192.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] Equipment | Open an all-slot search on a character with an estimated build. Leave Upgrades and return during item loading. Check the list and selected item through duplicate item and spell replies. Change equipment and verify new comparisons. | equipment, equipment_inventory_192 |
| [ ] Powderfuse Port | Hover and follow the boat on both maps in Riverglades. Check the Tanaris return trip and the boat layer toggle. | powderfuse_192, minimap_rotation_189, journey-workflow |

## 1.91 quest scrolling

The [tracker review](FOREVER-1.91.md) records the requested removal of the quest footer. The [provider inventory](audit/providers-191.csv) retains the same 1,331 pinned inputs.

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] Watched quests | With 20 watches, check that no buttons or page counter appear below the last visible quest. Reach the last quest by dragging. Enable the wheel and scroll over titles, zone names and controls. Collapse Quests and scroll Professions separately. | objectives_190, saved-187, layout-187 |

## 1.90 objective tracker

The [tracker review](FOREVER-1.90.md) builds on 1.89 and keeps the same [1,331 provider inputs](audit/providers-190.csv).

| Live acceptance | Exercise | Regression |
| --- | --- | --- |
| [ ] Sleeping bag | Enter, leave early, re-enter, wait for a stack and leave with the XP buff. Check that the countdown appears above quests only during occupancy. | sleeping_bag_190, objectives_190 |
| [ ] Recipe selection | Open a trade skill, track from the native UI and ToonKit, filter by profession, reload and check a second character. Untrack a recipe. | recipe_tracking_190, recipe_buttons_190 |
| [ ] Professions | With a long quest list, collect materials, scroll each list and collapse each heading. Verify the bag count and the selected recipe. | objectives_190, layout-188 |

## 1.89 journal review

The [review ledger](FOREVER-1.89.md) covers the two requested page removals and the retained shortcuts. The [feature history](audit/feature-history.csv) covers 52 revisions and 649 runtime blobs through e0a0892. The [provider inventory](audit/providers-189.csv) retains the same 1,331 data pins.

| Workflow | Required behavior | Offline tests |
| --- | --- | --- |
| Journal | Eight destinations. Migrate removed startup tabs. Open tracked targets through Equipment and keep shopping, watchlists and saved quantities in price lookup. | layout-188, equipment, auctions, saved-187 |
| Dungeon journal | Scroll lists and details independently. Preserve a flat view choice and project surveyed floors even when texture deformation is unavailable. | blueprint, dungeon_render_189, class-prep |
| Minimap | Follow position and facing, zoom, map size, disabled rotation and temporary loss of bearing. | minimap_rotation_189, professions |
| Journey | Suppress repeated lines and show matched sources for unfinished objectives without advancing the route. | journey_hints_189, journey-workflow, party-quests |
| Talents | Keep three trees while art or ranks load. Check all classes, icon recovery, native ranks and selectable name view. | talent_trees_189, talents, wowhead, acceptance-188 |
| Market | Retain exact item matching, history and current search priority. Cancel interrupted scans without replacing valid prices. | auction_snapshot_189, market-depth, acceptance-188, auction-panel |

## Historical comparison

The 1.88 comparison covers 51 revisions and 612 main runtime blobs through 4bacb40. Read the [current provider ledger](audit/providers-188.csv) with [the review evidence](FOREVER-1.88.md). Four previously literal strings changed in the comparison with 1.87. Equipment still offers **Search this slot** when a slot is selected and **Browse all gear** otherwise. Settings replaces the inert **Selected action** preview with a working **Everyday settings** button. Empty AH results now show the search age. Four named map views replace the old floor toggle. No command, alias, page or preference key was lost in the comparison.

| Permanent 1.88 acceptance case | Exercise | Regression |
| --- | --- | --- |
| Saved and native state | Hover a party quest through progress changes. Reject stale bag slots and bound items. Delete a watch and relog with the old account table present. | acceptance-188, party-quests, saved-187 |
| Character builds | Change providers, preview legal alternative orders, reset talents and open all gear scopes without selecting a slot. Inspect a BoE and return. | talents, wowhead, acceptance-188, equipment, auctions |
| Travel | Change zones, interrupt travel, retry a timed-out nearest walk, open bosses and rooms without switching map mode. Check the second doors and Plunder gate. | journey-workflow, gathering, blueprint, hall |
| Economy and crafting | Hover before profession discovery, vary lot sizes and suffixes, check shortages, save a watch, change faction and load a partial search after an empty result. | market-depth, auctions, professions, material-browser, qol-ui |
| Source changes | Reconstruct the live journal and gathering guides, verify pins and claims, run both ZIP checks and rebuild the distributable from its corresponding source. | provider-claims, distribution.cjs, package.py, rebuild.py |
| Journal | Visit every current page at five resolutions and multiple scales. Open Help, Back, Settings, Bags, the compact picker and talent name mode. | layout-187, layout-188 |

### Previous baseline

The 1.87 review compared every revision reachable from local Git refs at dbffbde, including the saved work refs. Across 50 revisions there were 578 distinct Lua blobs in the main runtime directories. [The history ledger](audit/feature-history.csv) tracks command, alias, page, setting, action, tooltip, binding and handler literals in the earlier and current code. [The provider ledger](audit/providers-187.csv) covers loaded data and dependencies. Run `python -B tools/Audit-Features.py` in the development checkout before a change goes out. Inspect each superseded key and compare it with its replacement. Use `--check` against the same Git snapshot. The report changes when refs advance.

All 30 historical command tokens, three slash names, nine page destinations and detected preference keys have current references. Literal matches cannot prove equivalent interaction. Computed strings, settings accessed by variable keys and contextual visibility require a working example. Treat every change below as a contract to retest.

| Earlier behavior or missing entry | Current player path and review decision |
|---|---|
| Party quest progress silently absent or same name overwrote progress | Tracker, log, world pins, dungeon list, guide and quest links use one reader. Compare both columns. Realm identity and membership remain distinct from completion. |
| Standalone auction search, drag and link entry | Open the auction panel or bag shopping tools. Drop an item, paste its link or enter its ID. Stop cancels ToonKit's pending observation. Native selling and purchasing remain explicit player actions. |
| Browse all gear, search all sources, return to equipment and clear filter | Slot search, All slots, All sources, All results, Clear filters and My equipment. A direct GearQuest shortcut appears only for the installed Forever companion exposing its own command. |
| Pre-BiS ownership and Take for upgrade | Separate progression bars and slot details. Reward overlay uses the same comparison status as gear. Unscored results cannot become confirmed upgrades. |
| Earlier Enhancement-only review and Wowhead source link | Class-bound build browser with per-guide source and exact role, level, manual plans and alternative orders. |
| Guide source, campaign, route steps, quest priorities, pickup, next, pause and skip | Browse guides, Route steps, guide actions and contextual details. Choose between the original and Polestar leveling guides. Solo routes remain separate. Explicit return preserves the named route. |
| Reagent uses, vendor and price notes, alt and learned spell detail | Crafting Materials and bag shortcuts. Normal hover remains short. Shift exposes more examples. Historical cost or reagent records do not override native evidence. |
| Waypoint selection, map style, cycle marker and next wing | Route focus and custom waypoints, right-click stacked pins, texture or blueprint, linked floors and adjacent visits. Reports and direct bearings have separate wording. |
| Old bag combat methods and tracker synchronization | Native combat handoff and objective tracker masking keep protected actions with the client. Alt-click still toggles the inventory lock outside combat. |
| Standalone XP bar and quest tracker overflow setting | Restored prior width, height above bottom and visibility keys. Optional wheel paging applies to watched quests. The floating Journey guide stays fixed. |
| Old journal OnKeyDown handler | Commit 69f2e44 removed a blocked keyboard action. Keep the regular close button, Back and /tk. The old keyboard interception remains excluded. |

## Repeatable player workflows

| Check | Required actions and observable results | Offline cases |
|---|---|---|
| [ ] Quest progress | Hover an active quest in both trackers, log, map and guide. Change an objective with two same-name party members. Leave and regroup. Confirm missing responses, offline status, conflicting stale packets, turn-in and completed states. | party-quests, journey-workflow |
| [ ] Equipment | Open without a slot. Compare worn, empty and paired slots. Open Upgrades, Pre-BiS, BiS, raid loot, sets, slot sources, estimates, locked and unscored rows. Retry cold data. Switch automatic and manual profiles, then reset talents. | equipment, native-items, gear, wowhead |
| [ ] Talents | Check the current class, tree, activity, source, learned and bonus ranks, next legal point, prerequisites, current and final previews, fallback names, manual match, edit and save. Verify the guide never spends a point. | talents, wowhead |
| [ ] Materials | Open with no profession, no items and a tool before cloth. Search links, names and IDs. Change scope, profession, knowledge and skill filters. Check all source groups, learning, trainer map, vendor, shopping and Shift detail. | materials, material-browser, preservation, qol-ui |
| [ ] Profession routes | Review all eight leveling plans, starting skill, trainer, recipe skill window, material shortages and shopping source. Start a gathering circuit. Pause, advance and stop. Check fishing destinations and custom waypoint priority. | professions, production, qol |
| [ ] Journey | Switch mode and source. Verify manual destination, automatic alternative, prerequisite, return, map, boat, local objectives, missing connection and empty upcoming list. Check pause, resume, skip and undo, retracking, guide visibility and fixed floating guide. | journey-workflow, journey, routes |
| [ ] Dungeons | Check numbered chains, quest status, class prep, boss spell checks, tracking, loot, filters, maps, visits, both directions, floor links, zoom, rotate, pan and player. Walk the correct Hall stairs in each direction and check the Plunder lock. | class-prep, blueprint, hall, coverage, routes, qol-ui |
| [ ] Raids | Browse encounters, maps and grouped loot. Check listed, observed, client-filtered and unverified drops independently. Inspect the same source from Equipment. | raids, equipment, providers |
| [ ] Navigation and flights | Check green flights, docks, caves, portal and zone direction, interior trail, map and minimap sizes, filters, user waypoint and native layers. Compare current, older, partial and unavailable routes. Verify landing, interruption and the local flight log. | flights, coverage, journey-workflow |
| [ ] Inventory and economy | Exercise grouping, search, locks, hidden groups, bag space, bank, combat handoff, alt counts, native rewards, AH comparison, cancellation and incomplete price fallback. Verify before taking any item action. | auction-panel, market, gear, saved-187 |
| [ ] Collections | Browse journal books, search by zone, inspect a pin hint, mark and undo found status, view a donation. Confirm contested quest details cannot become automatic pickups. | providers, load |
| [ ] Appearance and controls | Try all journal tabs, shortcut, help, navigation history, start page, profiles, density, text size, bar toggles and independent map sizes. Confirm 1280x720, 1600x900 and 1920x1080. Inspect the reported truncated label count. | layout-187, load, xp-legacy |
| [ ] Persistence | Reload a character twice and switch characters. Check preferences, custom groups, profiles, saved builds, manual route, return target, map opt-outs, measured flights and directional walks. Never test by clearing the player's variables. | saved-187, load, journey-workflow |

Run `python -B tests/run.py` and `python -B tests/package.py <review-zip>` on the same source. Retain both review archives. A live item link, visual inspection, client event timing or user action in the table still needs in-game acceptance even when its associated offline suite passes.
