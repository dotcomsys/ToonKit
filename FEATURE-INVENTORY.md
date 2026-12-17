# ToonKit feature inventory and acceptance checklist

This inventory accompanies [feature preservation](FEATURE-PRESERVATION.md). A checked offline case establishes behavior with its stated inputs. Live acceptance is separate.

## Historical comparison

The 1.88 comparison covers 51 revisions and 612 main runtime blobs through 4bacb40. Read the [current provider ledger](audit/providers-188.csv) with [the review evidence](FOREVER-1.88.md). Four previously literal strings changed in the comparison with 1.87. Equipment still offers **Search this slot** when a slot is selected and **Browse all gear** otherwise. Settings replaces the inert **Selected action** preview with a working **Everyday settings** button. Empty AH results now show the search age. Four named map views replace the old floor toggle. No command, alias, page or preference key was lost in the comparison.

| Permanent 1.88 acceptance case | Exercise | Regression |
| --- | --- | --- |
| Saved and native state | Hover a party quest through progress changes. Reject stale bag slots and bound items. Delete a watch and relog with the old account table present. | acceptance-188, party-quests, saved-187 |
| Character builds | Change providers, preview legal alternative orders, reset talents and open all gear scopes without selecting a slot. Inspect a BoE and return. | talents, wowhead, acceptance-188, equipment, auctions |
| Travel | Change zones, interrupt travel, retry a timed-out nearest walk, open bosses and rooms without switching map mode. Check the second doors and Plunder gate. | journey-workflow, gathering, blueprint, hall |
| Economy and crafting | Hover before profession discovery, vary lot sizes and suffixes, check shortages, save a watch, change faction and load a partial search after an empty result. | market-depth, auctions, professions, material-browser, qol-ui |
| Source changes | Reconstruct the live journal and gathering guides, verify pins and claims, run both ZIP checks and rebuild the distributable from its corresponding source. | provider-claims, distribution.cjs, package.py, rebuild.py |
| Journal | Visit ten pages at five resolutions and multiple scales. Open Help, Back, Settings, Bags, the compact picker and talent name mode. | layout-187, layout-188 |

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
