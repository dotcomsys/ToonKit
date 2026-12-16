# ToonKit 1.87 local review

The development checkout is based on [dbffbde](https://github.com/dotcomsys/ToonKit/commit/dbffbde96f7c7345fbcab2abb5c2d949b2e3ab1f). Interface 16001 targets World of Warcraft Forever. The release workflow links the matching source archive from the CurseForge file. No credentials, account variables or captured player identifiers belong in either archive.

## What changed

- **Party hover.** The old helper required a populated tooltip and suppressed matching left-hand labels. The new service retains distinct progress columns and checks unit membership independently. Offline, unavailable, active, ready, objective completion and completed states have separate meanings. Optional party packets are off by default, limited to connected members of a non-raid party and discarded on roster changes. They carry IDs, statuses and up to eight objective counts. Native fields are never overwritten by peer replies. Frames owned by ToonKit redraw, while Blizzard tooltip refresh only updates ToonKit's matching added fields. Party history is never saved.
- **Equipment.** Scope selection, job startup and the item pump previously gated on a slot. Progression also discarded uncertain profiles and scores. My equipment now checks bag opportunities without requesting the entire catalog. Upgrades, Pre-BiS and BiS can search all slots. Click a slot for acquisition, source and ownership details. Unresolved item types enter the same bounded queue as cold IDs. Late item responses can recover exhausted rows. Estimated gains do not count toward confirmed targets. The old talent read could expose a fallback profile, but the blanket rejection in gear ranking was an independent defect.
- **Talents.** [Talent evidence](TALENTS-1.87.md) documents 151 cited guide entries, including four incomplete cores, and 140 independently published WoW Forever Builds orders. Native learned, effective and bonus ranks, current level and full preview have separate semantics. The importer checks 72 prerequisite relationships. Partial or mismatched data cannot authorize a purchase. No reset or allocation is automated.
- **Materials.** The old bag-first chooser could default to an item with no recipe and left the off-bag catalog hidden. Opening the page now prioritizes actual uses and presents a scrollable list with separate details. Search, bag, skill, profession and knowledge filters work before or after opening a profession. Known and unlearned require a character observation. The earlier 71346 catalog carries 2,218 recipe detail records. Tool names require an exact item-name match. Skill minima inferred upstream from Classic trainer data, invalid ranges and missing recipe items are excluded. The retained material and quest sources supply 545 indexed materials and 7,372 links. Historical amounts do not populate current shopping totals.
- **Journey.** The old view separated the active step from the relevant context. The new layout shows the ordered route, action, map or travel alternative, with compact secondary navigation. The stored Paladin route had manual mode, a Razorfen Downs pickup for quest 6626 and an automatic Stranglethorn return. A saved mode cannot establish what the player clicked. Level 45 fits the plan's 37-46 range. The transport selector had overlooked the Booty Bay to Ratchet boat. The return action could immediately choose the same detour again. It now honors the chosen return guide. Automatic suggestions reject unsupported remote detours and surface nearby log alternatives. The floating guide remains fixed.
- **Maps.** The original Faldrim survey still traced the first opening. Its runtime correction removed this path but left a large gap and omitted the second frames from the exported architecture. The rebuilt [71427 survey](audit/hall-71427.json) measures the gallery through portal 5 near north 81.75, west 58.79 and portal 8 near west 40.22. The landings are about 10.7 yards apart vertically. The lower stair lacks continuous collision support at west 56.375 and 56.4375 on the centerline. ToonKit draws measured parts up to each side and pauses automatic guidance through the recording span. The 1.86 capture endpoints, direction keys and existing walks are retained. The recorder now tests the portal plane, span, order and elevation, allowing a close pass outside door one. The approach, attendant, east cave, Plunder gate and return use the same route service. The angled cutaway adds bounded shaded wall faces on supported clients. Projected path cells influence label placement. Markers retain their true anchors.
- **Other recovered interactions.** See the [inventory](FEATURE-INVENTORY.md) for auction lookup, GearQuest, the guide source selector, standalone XP, watched-quest paging and prior shortcuts. Missing defaults no longer justify overwriting explicit map, guide, status or appearance choices during account initialization.

## Views and diagnostics

The journal uses shared theme-aware buttons, highlighted selections, native text fitting, wrapped action spacing and a responsive header. The same components cover Journey, Dungeons, Raids, Books, Equipment, Talents, Professions, Farming and Settings. Each page keeps its domain-specific controls. Boss, loot, quest and material panes have independent scrolling. Main pages retain paging. The raid journal is selectable as a starting page. The original blocked keyboard interceptor remains excluded.

Use `/tk diagnostics` while viewing a problem. The report includes viewport, font truncation count, last party API availability, item job counts and material selection along with existing route, flight, talent, renderer and capture status. No report transmits itself. Inspect any report for personal data before sharing it.

The Forever client sources inspected were the local exported API declarations and the public Forever UI branch for [tracker headers](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_ObjectiveTracker/Blizzard_QuestObjectiveTracker.lua), [quest pins](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_SharedMapDataProviders/QuestDataProvider.lua) and [quest log titles](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UIPanels_Game/Mainline/QuestMapFrame.lua). The declarations and branch may differ from a running revision. Actual calls remain capability guarded.

## Offline verification

Use PowerShell 7, Node and Python with Lupa 2.8. Run from the checkout. The output directory should be outside the installable folders.

```powershell
node tools/Inventory-Forever.cjs
node tools/Audit-Providers.cjs --check
python -B tools/Audit-Features.py --check
node tools/Distribution.cjs
node tests/distribution.cjs
node tools/Import-TalentGuides.cjs --check
node tools/Import-WowheadTalents.cjs --check
node tools/Editorial-Forever.cjs --check
node tools/Import-FlightRevisions.cjs --check
python -B tests/run.py
./tools/Package-Review.ps1 -Version 1.87 -Destination ../QA/review-1.87
python -B tests/package.py ../QA/review-1.87/ToonKit-1.87.zip
```

The history check depends on the same local refs. Regenerate and review after new commits. To regenerate the Hall, run `python -B ../tools/Survey-DungeonFloors.py --hall-only` from ToonKit with the matching local Forever client. The optional recipe extractor accepts the reviewed ForeverDB recipe file and the pinned exclusion archive. Run once normally and once with `--details` to verify both projections. The distributed source package needs only the pinned projections for its normal rebuild.

All 29 Lua scripts passed in the development checkout and again on the extracted runtime package. The 376 Lua chunks loaded or compiled across the five manifests. Tests exercised 27 detected class trees and 28 manual profiles, the level 45 Paladin and Enhancement fixtures, uncached responses, respec, party and roster events, crafting, Journey, maps, class advice, auction status, collections and repeated migration. The journal size model checked 108 combinations across 1920x1080, 1600x900 and 1280x720. The map harness exercised 37 instances and 93 floor views in each renderer mode. These were frame simulations. No screenshots from the running 1.87 client were assessed.

The [provider review](PROVIDERS-1.87.md) covers 1,331 pinned inputs across 28 components. All hashes matched. The 29 divergent paths remain visible in the ledger. The tests verify selected flows and provenance checks. No claim is made that every upstream gameplay assertion has been observed.

## Local installation and acceptance

The local review pair is under QA/review-1.87 in the parent workspace. The extracted source archive independently regenerated all 440 runtime files byte for byte. The five installed directories matched all 440 files, with 16 pre-existing extra files retained. Backups/ToonKit-before-1.87-dbffbde.zip contains all 454 pre-update files. The 15 matching SavedVariables files in the account tree had identical paths and hashes before and after installation. The local checkout and review ZIP are separate from the older Share folder.

After reloading the client, verify live party and quest hover behavior, purchase eligibility, client artwork and actual text fit, item effects and availability, and the full second-door walk in both directions. The [route ledger](audit/route-gaps.csv) retains 286 unsupported markers in 186 crossing spans. Current-build Horde timing coverage, six unconfirmed cave candidates and three boss loot lists remain evidence gaps. Use the flight log, native encounter journal, recorded walks and observations for those gaps. No route, timer or drop was synthesized to close one.
