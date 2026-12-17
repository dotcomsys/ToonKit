# Forever data evidence in ToonKit 1.88

The [registry](audit/provider-registry.csv) identifies each manifest row, original address, revision, terms, recorded build and date, SHA-256, competing pins and related loaded consumers. Dates absent from the evidence stay unrecorded. Runtime families are review aids, not assertions that every file contributes to every listed reader. [Loaded tables, APIs and optional providers](audit/providers-188.csv) include native and character-specific inputs. The [tool inventory](audit/provider-tools.csv) records literal data names, scripts, hashes and terms needing review. A term can appear in an exclusion guard. Dynamic names, comments, indirect lookups and unexecuted historical tools limit static analysis.

## Independent checks

Run these from the source checkout. Use `node tools/Audit-Providers.cjs` only after reviewing changes to inputs, generators or consumers. Inspect the resulting differences before accepting the new fixtures.

```powershell
node tools/Audit-Providers.cjs --check
python -B tools/Import-LiveForever.py --check
python -B tests/run.py tests/provider-claims.lua tests/providers.lua tests/gear.lua tests/market.lua
```

The runtime case is discovered by both checkout and package runners. It loads all manifests, joins 34 wings to 28 families, compares the 298 encounter identities and 2,572 structured boss/item rows against the merged journal, and checks all 38 supported book donation mappings. This is a subset of available loot evidence. Separate trash, additional boss loot, raid and editorial joins have their own providers. The import check reconstructs quests and their relationships, entrances, journal and book tables, and license notices from exact pins without modifying files.

## Decisions

- All [29 divergent paths](audit/provider-conflicts.json) retain both revisions. Numbers in the comparison fields identify registry rows. The historical importer now resolves existing records by repository, revision, path and digest. It refuses to relabel a different cached file. The active profile already prevents running the historical bulk import.
- For 27 Spyglass paths, compare encounter ID, NPC and item tuples, quest IDs, entrance locations and changed fields. The selected e0752c0 snapshot agrees on these entire files with the separate 3199e01 export from the same provider. Neither is independent proof of current drops. Quest details come from dedicated files. Blackmaw Hold lies outside those 27 conflicts. Its structured quest export includes 99187, which is absent from the 3199e01 summary. Keep the structured record. The Scarlet Monastery Library entrance differs from the historical export. Its coordinates must not replace the family's first entrance or imply traversability.
- Across all 34 wings the two exports agree on entrance and suggested level fields. Previously the importer substituted the suggested range for the entry restriction. Twenty families now use explicit entry levels, including Blackfathom Deeps at 15 with a suggested range of 24–32. Eight lack entry evidence and retain the original planning floor with an unknown-level explanation. Native eligibility and actual encounter observations remain distinct from source listings.
- ATT adds 22 donation IDs and Library Guide adds ten hand-in mappings. The importer now requires the exact ATT item and quest association. Book 215824 lacks that corroboration and 220347 lacks a supported hand-in. Neither was in the prior 38-pair roster. The disputed 210177 remains visible without a pickup waypoint.
- A matching build cannot convert explicit foreign-edition or reference snapshots into current facts. Inconsistent observed and verified builds fail. A listed drop cannot borrow access from a different instance. Missing eligibility, personal travel, route or auction evidence still requires native Forever responses. See [1.87 provider boundaries](PROVIDERS-1.87.md) for earlier snapshot limits.

All of these checks concern bundled evidence and simulated API responses. They cannot authenticate a private observation, establish current server behavior or settle every player-specific restriction.
