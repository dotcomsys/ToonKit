# ToonKit 1.83 verification and handoff

WoW Forever 1.60.1.71427, Interface 16001. Baseline [1.82](https://github.com/dotcomsys/ToonKit/commit/8daf41b9cf98ed99c4065c328bb75241e29eecbb). Source only. The game installation, account files and archives were left alone. The main TOC still declares the same SavedVariables. All four walking modules retain their existing identities.

## Reproduce the checks

From the repository root in PowerShell, with Node, Python and Lupa 2.8 available. The tests use Lupa's Lua 5.1 runtime. They create synthetic data in memory. No test is loaded from a game TOC.

```powershell
$python = "$HOME\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe"
& $python tests/run.py
node tools/Import-TalentGuides.cjs --check
node tools/Editorial-Forever.cjs --check
node tools/Inventory-Forever.cjs
node tools/Distribution.cjs
git -c core.whitespace=cr-at-eol diff --cached --check
```

The nine scripts passed offline. The load test compiles 381 Lua entries across five TOCs, executes the main manifest in order, loads a legacy and current store twice and fits the main window at 1920x1080 and 1280x720 at three simulated UI scales. The API and frame mocks exercise Lua behavior. They cannot verify client rendering, font metrics, combat restrictions or character data. No claim of in-game acceptance is made.

Both generator checks matched. Regenerate by omitting `--check` with the pinned development inputs available. No change to source bytes or catalog revision was needed. Inventory matched 1,348 records over 1,233 paths. The distribution check exits 1 with [35 holds](audit/release-holds.csv). These cover 26 DB2 inputs, five repository metadata trees, an announcement, one profession snapshot and two exports with excluded material. A project license alone cannot clear a separate export. Keep package and publish gates enabled. Local research, raw geometry, traces, personal logs and the unrelated walking audit are outside this change.

## Player checks and evidence

- **Hall of Thanes.** The previous follower missed the return from Faldrim's patrol point roughly 19 yards from the trace end. Tests cover both positions, the closed entry, the lower aisle, all eight quest states, the return to the west room, the east cave, side A to B, and the Plunder gate. Follow next stop uses 3493, 3495, 3494, 3496 on route 15. The journal, overlay, tracker and arrow share the active path. A saved reverse walk never proves forward travel. On a ready 96395 return, step down west of the tomb and walk the lower aisle to the stair. Expect guidance to resume only on supported ground. Collect the Dungeon crossing line from `/tk diagnostics` and the matching walk from `/tk observations`.
- **Blueprint.** Tests exercised 93 pages across 37 instances in flat, overhead and vertex modes. 72 pages had wall surveys. The eastern cave at 5x retained 141/141 visible edge strokes in the 3D fixture and 46/46 in the overhead fixture. Blackrock Spire uses real floor ids 250 and 251. Open Hall stop 3 and zoom in. Expect A, B and the cave outlines. Copy the Dungeon renderer line from `/tk diagnostics`. Missing vertex support leaves an overhead drawing when lines work. Unavailable geometry stays identified.
- **Talents.** All 140 publisher orders over nine classes passed node-index and cap checks. Level 33 Enhancement PvE ends at Spirit Weapons on point 24 in the publisher order. A simulated conflict at 25 preserves that preview. Live legality depends on learned ranks and native purchase approval. Check the green point against the native tree, then copy Talent preview and Native spec from `/tk diagnostics`. [Source notes](ToonKit/SOURCES.md) distinguish published orders from the independent Wowhead checks.
- **Professions.** Mocks exercised 1,597 gathering areas, 11,800 mapped points, seven invalid leading coordinates, 153 recipe steps and smithing at 75, 80 and 100. Open Alliance Skinning at 184. Expect beasts 29-32 and ten Nesingwary markers from 36.9,18.9 to 27.8,16.9 with nine legs. Pause and return to Journey. Collect Profession from `/tk diagnostics`. The recipe fixture models known ranks and learned status. Actual recipe and training availability still comes from the client.
- **Journey.** A fresh Westfall to Duskwood request used to suggest swimming through Stranglethorn. Tests exercise both road signs, return directions, recorded crossings, blocked pickups, a disconnected option, the cost of returning and manual focus. Follow the east road in Westfall. Expect an explicit signed approach until a direct crossing is known. Check the crossing row in `/tk observations`. Terrain search runs through the optional walking engine. If terrain is unavailable, the detour ranking falls back to map distance.
- **Gear and raids.** The imported Blackrock Depths group included three Athenaeum visits. The live view places 8948-8950 with their documented Dire Maul turn-in. [Falrin's Vendetta](https://www.wowhead.com/forever/quest=8949/falrins-vendetta) keeps both choices, 22150 and 22149. Tests cover 8948, turn-in, an uncached off-hand, two displaced slots, both rings and unresolved effects. Item 287017 stays an Alcaz Prison trash listing. The three unresolved Barrow Deeps bosses are 3485, 3487 and 3490. The [Spyglass](https://github.com/Karl-HeinzSchneider/WoW-Spyglass/blob/HEAD/.contribute/data/raids/the_barrow_deeps.json), [Pytte](https://github.com/axlroden/PytteRaidGuide/blob/HEAD/Data.lua), [ATT Forever](https://github.com/ATTWoWAddon/AllTheThings/blob/HEAD/.contrib/.db/forever/dungeons%20%26%20raids/1.0%20-%20barrow%20deeps.lua) and [Forever DB](https://wowfdb.com/zones/barrow-deeps/loot/) checks on December 15 did not supply attributable tables. After an encounter, inspect the group row in `/tk observations`. A matching event stays separate from personal ownership and the published list.
- **Bags and auctions.** The former latest-row lookup lost the last complete quote on partial results. The event fixture covers 103 keys in repeated batches, stale and empty results, scope changes, variants and a vanished listing. Run a full search, then a partial one. Expect the same prior scan age in the shopping action. Check the exact link and scope if inconsistent. No purchase or auction post is automated.
- **Taxi.** The previous timer used an unstamped estimate for Alliance 14 to 66. Expect 1:21 labeled estimate with elapsed time until personally measured. Both factions, unknown stops, changed stops, early landing, interrupted timing and rejected destination evidence are tested. Current data has five Alliance itineraries stamped 71427, eleven from earlier builds and 476 unstamped. All 39 Horde itineraries are unstamped. Endpoint-only reports stay separate. No new measurements were inferred. Complete a normal flight and check Flight recorder in `/tk diagnostics` and the build, faction, stops and seconds in `/tk flightlog`.

## Collision review

With the matching installed client and pinned local CASC readers available, the read-only command was run from the installable source directory.

```powershell
Push-Location ToonKit
try { & $python ../tools/Survey-DungeonFloors.py --review-joins }
finally { Pop-Location }
```

Hall floor 1030651 has three supported parallel lanes along the lower west aisle. Both west stair approaches still lack two samples per plausible lane. The eastern descent lacks one or two samples at 1/16 yard spacing. The other 367 joins had 47 lane height breaks, 125 elevation changes, 193 missing surfaces and two disconnected shoulders. The review prints each floor, path, join and lane result. Existing gaps remain visible. No threshold was raised, portal opened or personal trace promoted. The master data is unchanged. Retain `tools/hall-3065.json`, the pinned source manifest, local inputs and build-specific geometry for another survey.
