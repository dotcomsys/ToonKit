# ToonKit 1.84 verification notes

WoW Forever 1.60.1, interface 16001. Catalog 2026-12-15.2. No installation or in-game acceptance is implied.

## Reproduce the build

Use PowerShell 7, Node 22 and Python with Lupa 2.8 from the repository root.

```powershell
node tools/Inventory-Forever.cjs
node tools/Distribution.cjs
node tests/distribution.cjs
node tools/Editorial-Forever.cjs --check
node tools/Import-TalentGuides.cjs --check
node tools/Import-FlightRevisions.cjs --check
python tests/run.py
./tools/Package-Review.ps1 -Version 1.84 -Destination release
./tools/Publish-CurseForge.ps1 -PackageDirectory release -Version 1.84 -VerifyOnly
python tests/package.py release/ToonKit-1.84.zip
```

The packaging command checks every source hash, rebuilds the travel and profession catalogs in an isolated directory and compares loaded modules with the checkout. Both archives are read back byte by byte. The matching source ZIP also contains the pinned inputs and the packaging scripts. Use the same Package-Review command from the extracted source root. Share the pair together. Keep account data and historical research out of both.

The [35 former holds](audit/research-exclusions.csv) remain excluded. No new redistribution rights were assumed. [ResearchOnly.json](tools/ResearchOnly.json) also denies the old area-joined cave file. The release inventory has 1,327 matching inputs and zero release holds. Raw API trees were replaced by exact repository paths and revisions. The books and dungeon importer reads pinned MIT files. The cave generator uses the pre-join client survey, OpenMap and Polestar. For updated approved inputs use `tools/Refresh-Forever.ps1`. The old export importers are historical research tools.

## What the player can verify

- **Dungeon traces.** Build 71427 resolves 73 terrain seams and 11 two-leg detours. Floors 233, 247 and 320 account for 58, 24 and 2 respectively. Five laterally spaced profiles check the surface and walls. Other builds retain gaps. [286 markers in 186 crossings](audit/route-gaps.csv) remain. The current checks reject 155 broken profiles, 125 conflicting elevations and 6 walls. Three markers are Hall of Thanes stair risers. Walk between marked ends and check `/tk observations`. A mismatched height or wall must keep guidance paused. Raw survey CSVs describe the earlier input. Recheck using `python ../tools/Survey-DungeonFloors.py --verify-links` from ToonKit with the separate Forever build and local client readers. The script emits counts without distributing client geometry.
- **Taxi.** On 71427 the five new Alliance trips are 4 to 2 to 6, 6 to 2 to 4, 6 to 2, 4 to 12 and 2 to 6. Totals are ten Alliance and zero Horde current-build itineraries. The [base flight inventory](audit/flights.json) predates [the corrections](ToonKit/Data/FlightRevisions.lua). PintsFlight corrected Camp Taurajo to Thunder Bluff to 147 seconds. Grom'gol to Kargath is 327 seconds. Flight Recorder supplied 76 to 17 to 3203 at 417.7 seconds without a build. DBM, InFlight community reports, Forever DB, PintsFlight, Flight Recorder, UFT and local completed trips supplied no additional current-build Horde evidence. No reverse, length-based or composed times qualify. Verify the tooltip on the actual offered stops and check `/tk flightlog` after landing. Interrupted and simulated flights must be rejected.
- **Raid loot.** In the Barrow Deeps, Del'lynar Songwood (3487), Ravus and Darlissa (3485) and Sonya Darkhallow (3490) still lack attributable item lists. Spyglass, Pytte, AllTheThings, WoWSims Forever and 60.tools did not establish direct drops. Umbrinoth (3488) has no matched journal entry. Keep it separate. Check client loot uses the exact map and event. Group loot reports require the matching instance and build. Neither proves ownership or a drop rate.
- **Professions and gear.** Eight Polestar plans, 135 crafting steps and 10 preparation rows replace held exports. Open the trade skill to check actual reagent slots, quantities and difficulty. Test an unlearned recipe, one with alternatives and a trivial recipe. Native proficiency and eligibility govern gear. Unresolved effects remain outside automatic upgrade advice. Without matching native icons, other classes use short talent labels.
- **Caves.** 369 surveyed faces are mapped and six remain candidates. Live map identity resolves overlapping zones when available. Confirm both minimap and world map placement at the actual mouth.

All offline Lua checks run with simulated client calls. The Lua coverage test checks the final load order, flight totals and the list of outstanding crossing indices. Terrain verification uses the separate local Forever client. Live flight offers, traversal, boss drops and UI behavior still need direct gameplay evidence.
