# ToonKit 1.87 provider evidence

Run `node tools/Audit-Providers.cjs` in the source checkout after a provider, consumer or manifest edit. Use `node tools/Audit-Providers.cjs --check` to validate without rewriting. Run `python -B tests/run.py tests/providers.lua` and the workflow tests listed in [the provider matrix](audit/providers-187.csv). These tools stay outside the installed UI.

## Reading the matrix

- **Manifest** rows group pins by component, input root, revision, terms and explicit build. The first manifest row is a one-based example in [SOURCE-MANIFEST.json](ToonKit/SOURCE-MANIFEST.json). Filter the manifest on those fields to see every URL and digest. A revision date or file timestamp is never substituted for a retrieval date. The scope identifies the Forever projection, including mixed-origin inputs. It does not attest to every upstream release.
- **Loaded data** rows enumerate all 39 data modules in the main TOC. The fields are assignments and known mutation targets. Static readers are code references in Core, Systems or UI, including common aliases. A family links inputs to related feature modules for review. This intentionally avoids claiming individual rows originated from every pin in the family. Alias collisions, transitive reads, generated tables, and runtime conditions require workflow checks.
- **Client API** rows list the 36 statically referenced C_ namespaces. These are capability candidates, including guarded fallbacks. Their presence and behavior on a particular client require native responses. **Optional or local** rows separate external prices, the GearQuest shortcut, party messages, saved observations and preferences from bundled tables. Neither this tool nor the tests read a player's SavedVariables.
- **Regressions** name related cases under tests/. The provider case checks the source diagnostic output, rejects incompatible editions and builds, verifies the journal and donation joins, and selects both located and disputed books through the real Books UI. The disputed item 210177 remains selectable for turn-in without offering pickup navigation. Other workflows exercise synthetic client responses against the installed Lua, including conditionally unavailable fields.

## Evidence and conflicts

All 1,331 input records from 28 components resolved to exact bytes across 1,216 normalized paths. The tool checks source identity, revision, recorded rights metadata, profile, interface, runtime index and digest. A matching digest does not establish gameplay accuracy or grant additional rights. Preserve [source credits](ToonKit/SOURCES.md), notices and corresponding sources, including ForeverDB.net attribution. Numeric observations describe scope and do not grant reuse of source artwork or articles.

The 115 repeated paths include 29 with divergent digests. Spyglass accounts for 27, AllTheThings and library-guide-forever for one each. Keep each pinned revision, including the .by-sha256 copies. Choosing the newest file with the same name can change the import. Historical baselines and comparison inputs alone cannot certify current gameplay.

| Decision | Evidence boundary |
| --- | --- |
| Quest, instance and collection references | LiveForever records originate from build 70959. ForeverPolicy joins reward facts on matching identities, records choice conflicts and suppresses disputed pickup coordinates. The source catalog cannot establish a newly observed drop. |
| Recipes | The earlier ForeverDB.net projection at 71346 supplies recipe associations. Native recipe state and supported observations establish actionable requirements. A missing response leaves the catalog useful. |
| Equipment and talents | Authored associations can be browsed without promoting a source reference or fallback profile to a verified upgrade. Native slots, stats, ranks and prerequisites constrain actionable advice. Published allocations and inferred point orders have separate identities. |
| Navigation | Dungeon survey geometry targets 71427. Guide breaks remain separate from supported joins. Regional walking terrain loads on demand. Flight observations require the correct direction, stops, faction and client evidence for a live countdown. |
| Unknowns | Build 71427 is the regression fixture. Only the running client can establish its current build, loaded API capabilities, local observations and actual player eligibility. Review gameplay-specific gaps separately from metadata completeness. |
