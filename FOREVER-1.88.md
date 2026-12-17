# ToonKit 1.88 local review

The baseline is GitHub main and tag v1.87 at 4bacb4045baf0b05e51d2d2bc07abbc0ab65b9e9. The private walking audit, local research, settings and personal observations stay separate. No release is authorized.

| Feature and owner | Observed problem | Required behavior | Implementation and verification | Remaining dependency |
| --- | --- | --- | --- | --- |
| Forever data, Agent 1 | Divergent pins and misleading level ranges | Preserve provenance and test the runtime joins | Implemented. [Provider decisions](PROVIDERS-1.88.md) cover all 29 competing paths. The importer rechecked 34 wings, 298 encounters, 2,572 structured item associations and 38 book hand-ins. Twenty families distinguish entry restrictions and suggested levels. | Eight families have planning ranges only. A listing cannot prove a current drop or personal eligibility. |
| Talents, Agent 2 | Different legal orders triggered conflicts | Compare final ranks, preserve separate sources and only highlight a legal next point | Implemented. [Talent evidence](TALENTS-1.88.md) records the corrected Arms ranks and Retribution dungeon options. Independent selection checked 151 Wowhead allocations and 140 WoW Forever Builds orders, including missing spell data. The level 34 Enhancement case passes. | 16 of 196 activity choices have no sourced allocation. Four Wowhead allocations are partial. The ordering of all 151 Wowhead previews is inferred. Live purchase checks stay native. |
| Maps, Agent 3 and lead | Boss selection lost Blueprint, broad Hall handoff, missing floor shading | Keep modes and directional recordings, show supported surfaces and stop at missing links | Implemented. Four modes, distinct layers, camera, focus, transitions and fallback. The mock selected 93 floors from 37 instances in both 3D and overhead, with structure on 72. The Hall build check and gate workflow pass. | Live performance, floor recognition and traversal. [186 crossing spans](audit/route-gaps.csv) still need evidence. |
| Gathering, Agent 4 | Stranglethorn displaced local options | Use accessible starts, preserve crafting and distinguish suggestions | Implemented. Five Skinning starts, nearest cancellation and retry, local travel, position and repeat tests pass. Four pinned Forever guides were regenerated in memory. Preserved 545 materials and all 7,372 recipe relationships. | Actual walkability, node presence, character skill and travel access. |
| Economy, Agent 5 and lead | Shift-only prices, incorrect quantities and variant risk | Visible scoped prices and manual auction workspace | Implemented. Bag and market browsing, history, watchlists, shopping, vendor context, crafting and selling guidance, native and optional prices, timeouts, variant and bound guards. Tiered 20-unit purchase costs 19,100 copper in the regression. | A live scan at the player's auctioneer and a character's own learned recipes. External market estimates cannot certify an order. |
| Equipment, Agent 6 | Empty slots, delayed item loads, stale scores and lost suffixes | Load scopes before picking a slot, preserve builds and show acquisition cost | Implemented. Automatic profiles across 27 trees and all 28 manual choices, level 45 Paladin and Enhancement fixtures, cold caches, quest comparisons, tracked BoE lot cost and Auctions handoff pass. | Item availability, equip restrictions, server responses and current prices. Scored lists are ToonKit calculations. |
| Journey, Agent 7 | Stale destinations and unreachable automatic detours | Respect deliberate focus and explain alternatives | Implemented. Recover pending turn-ins, evaluate verified crossings before bearings, refresh markers and handle missing travel. Manual detours, nearby work, faction ports, changed zone, quest and flight context tests pass. | Taxi responses and new observed transitions. Existing directed history remains local. |
| Journal, Agent 8 | Wrapped menus, tiny icons and inconsistent controls | Keep navigation, choices and child views reachable | Implemented. Ten tabs, measured navigation, responsive help and settings, compact choosers and talent tree adjustments. Tested 450 journal renders, 45 talent name views and eight settings sections at simulated resolutions from 1280x720 to 3840x2160. | Native fonts, textures, combat transitions, scrolling and frame timing. |
| Regressions, Agent 9 | Passing fixtures missed interaction failures | Test the actual callback chains and packaging independently | Implemented. Reproduced held native progress, resurrected watchlists, a cancelled nearest timeout and stale bound-item hover. Lead fixed all four and QA reran them in the ZIP. | Live party and auction responses remain private. |
| Integration, lead | Data, workflows and installed bytes can drift | Back up, run the same checks on source and package and compare build outputs | Completed offline. All 35 checkout scripts and 35 packaged scripts passed. Rebuilt both archives independently from the source ZIP and compared all 441 runtime and 1,739 source entries. | Local installation recorded in the workspace handoff. Owner approval remains required for Git and publication. |

The [feature preservation contract](FEATURE-PRESERVATION.md) applies to all changes. Never use a count as a substitute for a player workflow. Run the same tests on the source and the extracted ZIP.

## Review build

16 December 2026. The installer backed up and rechecked all 440 files in the five existing 1.87 folders. It changed 45 files including the new Auctions page. All 441 installed files matched the tested runtime. The hashes of all 15 ToonKit and legacy SavedVariables files stayed unchanged. A second verification read the installed files into an isolated directory and reran all 35 Lua cases successfully. The backup, personal paths and local test logs stay outside the distribution. Archive timestamps can differ between builds. The rebuild check compares names and uncompressed contents in both ZIPs.

| Reviewed local archive | SHA-256 |
| --- | --- |
| ToonKit-1.88.zip | `a883b703af3034f9380cffe598afce2d4ee2aa4064fa7bab0d2f59439b15b187` |
| ToonKit-1.88-Source.zip | `88dd607e89f9cca6dd2035242e2cecb1fad45cbc4b9d31b9029528c1c4539b73` |

## Navigation evidence

The [Hall survey](audit/hall-71427.json) uses Forever 1.60.1.71427 structures, collision samples and the owner's second-door correction. The first leg crosses portals 17, 18, 23, 5 and 8 in order. It avoids the central entrance, turns west past the Ghostly Attendant and passes the first opening. The second doors lead toward Faldrim. An Ancient Grudge and the return recording retain their own direction. The measured gallery is visible up to the remaining one-yard stair seam. The other two Hall gaps are on the west descent and east approach. The Magmatus passage to Plunder contains no missing sampled segment. The north bridge uses an additional offset grid where both original columns missed the narrow deck. Access to Durgen still requires a Plunder kill this visit.

In the 1920x1080 mock, the Hall uses 711 drawing surfaces for 1,757 surveyed cells and 2,687 lines for 4,984 candidate edges, including all 2,523 prioritized visible structural edges. The floor samples do not establish a route through any door. Live height, combat behavior and server gates need client observation. Across the atlas, 286 individual breaks form 186 contiguous spans. Use the journal's Follow action and `/tk diagnostics` to inspect a handoff. A continuous player walk can supply a directional recording.

Combined flight coverage is 197 distinct Horde pairs and 525 Alliance pairs. This includes endpoint reports and unstamped routes. Only ten bundled Alliance itineraries and no bundled Horde itinerary carry an explicit build 71427 stamp. No new flight time is asserted here. Use the taxi map to refresh known connections and finish a flight uninterrupted for local timing. A faction, origin or build mismatch prevents using a stale connection as current evidence.

## Local verification

Run from the repository root in PowerShell 7 with Python 3.12, lupa 2.8 and Node. Rebuild the two ledgers only after reviewing changed inputs and consumers. The feature ledger depends on all reachable Git refs. Hall verification also needs the matching installed client.

```powershell
node tools/Inventory-Forever.cjs
node tools/Audit-Providers.cjs --check
python -B tools/Audit-Features.py --check
python -B tools/Import-LiveForever.py --check
python -B tools/Import-ProfessionGathering.py --check
node tools/Distribution.cjs
node tests/distribution.cjs
node tools/Import-TalentGuides.cjs --check
node tools/Import-WowheadTalents.cjs --check
node tools/Editorial-Forever.cjs --check
node tools/Import-FlightRevisions.cjs --check
Push-Location ToonKit
try { python -B ../tools/Survey-DungeonFloors.py --check-hall } finally { Pop-Location }
python -B tests/run.py
./tools/Package-Review.ps1 -Version 1.88 -Destination ../QA/review-1.88
./tools/Publish-CurseForge.ps1 -PackageDirectory ../QA/review-1.88 -Version 1.88 -VerifyOnly
python -B tests/package.py ../QA/review-1.88/ToonKit-1.88.zip
python -B tests/rebuild.py ../QA/review-1.88/ToonKit-1.88.zip
```

Live review should include grouped quest counts, reload after editing a saved watch, an exact BoE lookup, a partial commodity scan, the second-door west gallery, a character with an unusual talent order, and a gathering restart after cancellation. Open `/tk observations` to inspect supported personal recordings. The mock clients exercise callbacks and geometry projection. They cannot establish frame rates, texture availability or current server offers.
