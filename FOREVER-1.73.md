# ToonKit 1.73 local source

December 14, 2026. Forever interface 16001, catalog 2026-12-14.3, survey build 1.60.1.71427. This supersedes the counts in [1.72](DATA-REVIEW-1.72.md). Preserve the local checkout and hidden inputs. No archive was made and no game acceptance is claimed.

## Flight times

[Flight evidence](audit/flights.json) records ordered paths, endpoint reports, ambiguous matches, candidate directed pairs and network exclusions. Only use Forever observations. The 71427 TaxiNodes and TaxiPath tables establish faction, continent and possible paths. They cannot establish elapsed time, a player's discoveries or conditional taxi availability.

| Faction | Directed pairs with reports | Endpoint reports | Ordered itineraries | Direct pairs missing | Indirect pairs missing | Outside directed graph on same continent |
|---|---:|---:|---:|---:|---:|---:|
| Horde | 198 | 194 | 39 | 49 | 353 | 134 |
| Alliance | 525 | 272 | 492 | 8 | 66 | 163 |

Categories overlap. Horde gained 12 pairs. Only 197 Horde pairs have uninterrupted evidence. The 61 to 25 record of 162.7 seconds includes a resumption and cannot drive a countdown. Nine name-only records still have ambiguous endpoints. The 3242 to 559 report uses the same direct node IDs on both networks and retains unknown faction provenance.

[Forever DB recordings](https://github.com/foreverfraddons/forever-db/tree/e654fe4bd67add9abdb55ca10ce2f2297e083604) yielded 57 distinct dated trip records after deduplication. Keep the original relative paths in times.json. Exclude merged defaults, Classic seeds and estimated legs. Other sources reviewed include InFlight Forever and issue submissions, DBM, Travelcraft, TOG Tools, Flight Recorder, Pint's Flight and UFT. FlightTimer seeds and distance estimates from FlightCountdown, LibTaxiTime, Touchdown and OpenMapFlightMaster cannot supply the missing measurements.

Use the taxi hover to see the selected itinerary. On the world map, Shift-click a departure for comparison. A different stop list is separate evidence. The recorder captures offered routes and completed flights with matching endpoints by build and faction. Use /tk flightreport for per-route aggregates and /tk flightlog for up to 512 recent individual trips. The individual log records elapsed seconds and a landing timestamp when the server clock is available. World denotes a matching continent and a position within 65 yards of the node. Map denotes a matching projected node within 100 yards when world position is unavailable. A question mark between endpoints means unknown stops. Legacy taxiPaths remain stored separately and cannot select an itinerary for the current build. Never infer a time from the reverse trip or add leg durations.

## Dungeon geometry

[Original 375 decisions](audit/components-71427.csv) retain visit, point, world endpoints, surface components and searches. Compare [the initial survey](audit/components-primary-71427.csv) to the search including adjacent groups in the same world model. Six joins connected through supported surfaces and two were covered by preceding repairs. The remaining outcomes comprise 99 missing surface samples, 239 separate surfaces and 29 failed guide constraints. [Final 367 breaks](audit/joins-71427.csv) use the regenerated route indices. Of these, 268 lack a supported crossing even when both endpoints have samples.

The repairs affect Ruins of Ahn'Qiraj (247, four breaks), The Hive Undergrounds (319), Caverns of Maraudon (280) and both runs of Gordok Commons (235). On 235 the original snap at 493/522 fell to the lower deck. The supported approach follows the rising ramp and remains on the upper span through the guide turn near 28.5%, 65.3%. The two visits count separately.

The component search retries up to eight additional balanced and asymmetric brackets for endpoints on the same connected surface. The 73 floors contain 50,791 cells across 91 visits. Continuous support, ordered anchors, a maximum 0.85 grade and diagonal support constrain the search. A gap can indicate a real jump, door, lift, floor change or missing geometry. No such mechanism is assumed. Navigation separates sections at gaps. Orange dashes are unresolved. Green personal walks require a matching build, continuous sampling, compatible heights and an unambiguous approach. They never change the published survey or certify a reverse crossing.

**Next geometry investigation.** Begin with floor 1029991, visit 1, original point 137. Both endpoints share component 4052 but 24 searches failed the guide constraints. Inspect the ordered anchors against the original room and portal records before widening the search. At point 33 the two components differ, so changing only the guide tolerance cannot establish the crossing. For repeated visits compare world endpoints before reusing evidence.

## Openings and loot

[Portal evidence](audit/openings.json) includes centerline and alternative samples. The 38 candidate faces were probed for support and clearance across the portal normal. Where the polygon permits, the survey retries parallel passes one to three yards either side. Thirty-two gained support and a unique map assignment, giving 369 mapped faces. Geometry cannot guarantee access.

- Dun Morogh 0-326121 faces 0 and 2, Sunnyglade 0-66781436 face 0 and Windstead 0-66782136 face 0 lack a supported continuous threshold. Retain as candidates until an actual transition or better surface evidence identifies the approach.
- Shaper's Terrace 1-70492180 and 1-70493158 face 0 lie outside map 1449. The [71427 assignments](https://wago.tools/db2/UiMapAssignment/csv?build=1.60.1.71427) place the north edge at -5966.67. Neither -5457 nor -5926 falls inside. Area 16985 lacks a matching named map. Do not clamp these points to the edge.

[Raid evidence](audit/raids.json) reconciles 22 encounter identities. Of 337 listings, 294 belong to bosses and 43 are other sources. No verified table was found for Torment of the Sayaad (Ravus and Darlissa, 3485), Del'lynar Songwood (3487) or Sonya Darkhallow (3490). Checked the [client encounters](https://wago.tools/db2/DungeonEncounter/csv?build=1.60.1.71427), PytteRaidGuide, AllTheThings, Spyglass, collector records, [Mobalytics](https://mobalytics.gg/wow-forever/raids/barrow-deeps-overview-bosses-and-loot) and [Wowhead](https://www.wowhead.com/forever/guide/raids/barrow-deeps-overview). Umbrinoth 3488 in instance 3052 has no matching guide row. Neither nearby item IDs nor a zone drop proves attribution.

Use /tk observations to review local dungeon walks, door transitions, marked positions, ground crossings, interior arrivals and observed group loot. Unversioned automatic crossings remain historical. Manual markers persist. When the same surveyed opening has a recent return marker or one nearby personal marker, the display suppresses the duplicate without deleting its data. Group drops do not establish personal ownership. These observations are separate from static data and are not uploaded.

## Shared consumers and reproduction

Core/Forever.lua centralizes build and eligibility checks. Keep older facts for their original builds. The current equipment snapshot has 1,974 entries and 164 sets. Advice and simulation read the same snapshot. Missing effects and 70959-only rate observations cannot be substituted for 71427 measurements. Incomplete candidates must not establish an automatic BiS target. Talent drafts require matching tree identities. Shared quest restrictions and prerequisites cover leveling, markers and supplies. Active and pinned quest protection is independent of tooltip visibility. Library turn-ins require matching quest identity.

The 71427 crafting index covers 532 reagents and 2,213 spells, with 2,207 difficulty records. Teaching items map to 1,850 spells through 1,863 relationships. Prefer native schematics. Use only unambiguous build-matched batch ingredients. [Efficient Games trainer recordings](https://github.com/JIVESCORP/eg-link-output-wowf/tree/cc1a3c7a35079b9d1b5e4fdbbd742d7fbaad036a) include 71309 and 71346 observations for 442 spells and 132 trainers. Preserve historical labels and prefer live requirements.

Run tools/Refresh-Forever.ps1 -IncludeTravelAndRaids -Python with the Python executable path from the checkout for pinned imports, then node tools/Inventory-Forever.cjs. Survey generation separately requires the corresponding Forever client. Retain .sources/content, ToonKit/SOURCE-MANIFEST.json and audit together. See [credits and extraction details](ToonKit/SOURCES.md).

[Input inventory](audit/inputs.csv) covers 1,347 matching records at 1,232 paths. See [module inventory](audit/modules.csv) and [summary](audit/inventory.json). Matching hashes establish input identity only. All four missing revisions have snapshot identifiers. Sixty Forever and Talents Forever provide data-specific license evidence. Third-party text and artwork remain restricted. Of the original 23 gaps, 21 lack an express grant. Twelve more current inputs also lack one. The 33 NOASSERTION records and two restricted exports block packaging and publication. Review each original grant or replace the affected inputs and regenerate dependent outputs before distribution. A repository tree, public URL or game build is not a redistribution license.
