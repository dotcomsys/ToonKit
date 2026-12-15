# ToonKit 1.72 | Forever evidence review

December 14, 2026. Local source only. This extends [the previous system review](DATA-REVIEW-1.71.md). See [sources and notices](ToonKit/SOURCES.md) and [the manifest](ToonKit/SOURCE-MANIFEST.json) for attribution. The audit covers file identity and selected gameplay relationships. It cannot certify every recommendation, map or live server rule.

## Repository inventory

[419 source and tool files](audit/modules.csv) include the main addon, companion addons and tools. The inventory records 375 manifest load entries, module hashes and literal data references. Dynamic lookups and indirect consumers need manual review. ProfessionLeveling.lua, TalentEffects.lua and TalentIdentities.lua are outside the active TOC. Their presence does not establish runtime coverage.

All [1,328 catalog records](audit/inputs.csv) matched local SHA-256 evidence across 1,213 paths. There were 115 repeat references. [29 paths](audit/shared-inputs.csv) carry different hashes across snapshots. Retain the historical bytes in .by-sha256. A project notice applies to the indicated revision and does not establish individual file rights. 23 rows lack license evidence and four lack revision metadata. All have source locations. Matching a hash establishes file identity only.

## Dungeon routes

The 1.60.1.71427 survey contains 50,775 terrain cells across 73 floor maps plus separate Hall of Thanes guidance. The new search can split a crossing at a sampled intermediate height. Both legs must satisfy the existing terrain and anchor constraints. Across [91 visits](audit/floors-71427.csv), eight joins were recovered on floors 233, 247, 162 and 232. [375 breaks](audit/joins-71427.csv) remain, including 99 missing samples and 276 crossings without a supported path. The CSV records normalized endpoint coordinates and visit order. Repeated visits can cross the same gap. A surface match cannot prove a door opens, a jump works or a passage is clear. Hall of Thanes still needs a live check of the left corridor by the quest giver, the east cave and Plunder's gate.

## Flights

[Flight evidence](audit/flights.json) separates directed pairs, ordered trips, endpoint-only reports and ambiguous names. The new Pint's Flight import added 45 distinct Horde pairs. Of 186 total, 185 have uninterrupted reports. Splintertree Post to the Crossroads has only a resumed observation. Alliance remains at 525 pairs including four refreshed local observations. Endpoint reports and itineraries overlap. The list of same-continent pairs without measurements includes potentially unreachable combinations. It is unsuitable as a count of missing taxi buttons. Do not infer reverse trips, combine leg times or substitute Classic timings.

## Openings

[Portal evidence](audit/openings.json) covers 375 selected vertical faces. 337 are mapped and 38 remain candidates. Nine additional faces agree with independent walking landmarks. Terrain area names help disambiguate projections. Observed entry and exit are separate per character and scoped to the outside map. A face between model groups cannot prove access. These counts do not measure every cave or hidden quest path in Forever.

## Raids

[Encounter evidence](audit/raids.json) separates event, journal and NPC identities. Hyjal Summit has 207 boss listings and 15 other drops, Barrow Deeps 55 and 28, and Onyxia 32 boss listings. Across all three raids 337 listings retain the previous 299 and add 38. Counts include repeated items from different sources. Reports cover 19 of 22 encounters. Del'lynar Songwood, Ravus and Darlissa, and Sonya Darkhallow still lack supported lists. Item existence, historical references and quest rewards do not establish a drop. Local group observations retain build information when available.

## Reproduction and acceptance

From the checkout run `./tools/Refresh-Forever.ps1 -IncludeTravelAndRaids` with the pinned content and then `node tools/Inventory-Forever.cjs`. Terrain regeneration separately requires the matching Forever client and the survey steps in SOURCES.md. Keep audit files outside distribution.

In-game acceptance remains open for taxi hover and landing times, overlapping map projections, indoor transitions, 3D floor order, route gates, raid loot attribution and faction-specific recommendations. The earlier Journey, talent, profession, inventory and equipment review remains subject to native eligibility and live client behavior. No automated suite, game launch, installation or distribution was performed.
