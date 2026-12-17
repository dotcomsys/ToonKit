# Permanent feature preservation

Preserve all existing player functionality, defaults, opt-outs, saved settings, supported contexts and accessibility when replacing a source, addressing permissions, migrating data or refactoring. Crafting Materials and class-specific dungeon preparation are core ToonKit features. Never silently remove, disable, narrow or hide them or other QoL behavior.

Keep the [feature inventory and regression checklist](FEATURE-INVENTORY.md) current. Compare the history and provider ledgers with each changed workflow. Record restored actions, moved controls and any actual loss of coverage before delivery.

## Before changing a feature

1. Trace each input through import, runtime API, UI, storage and packaging. List every affected player action, tooltip, filter, navigation link, fallback and relevant character or build state.
2. Capture the existing behavior in a regression case. Record coverage by stable IDs and contexts. Totals can hide a loss in one profession, dungeon or class.
3. Implement a compatible replacement before retiring the old path. Prefer authorized Forever inputs and live, player-owned evidence. Preserve labels, ordering, settings and opt-outs. References may support discovery. Only evidence meeting the original standard may drive confirmed actions.
4. Run the checks below on source and rebuilt archives. Exercise the feature in its real UI callback with missing data, stale data, unknown character state, filters, uncached items and newly learned abilities where applicable.
5. Record the result in the version notes, with the affected features, old and new coverage, sources, replacement behavior and tests. For unavoidable losses, state exactly which contexts or records are unavailable, why, what players will see, recovery options and the evidence needed to restore them. Surface limits at the affected action. Never ship restricted inputs or fill gaps with guesses. Do not weaken a check or silently rebaseline a loss to make a build pass.

## Core behavior

- **Market and progression** must preserve watchlists, saved quantities, character builds, manual routes, skills, flight measurements and opt-outs across repeated loads. Check complete, partial, empty and expired auctions. Keep buyout lots, variant links and market scope separate. No automated trading. Never allow an old account import to recreate deletions or attach old fields to another saved row.
- **Navigation and presentation** must preserve floor and camera choices across boss and room navigation. Retain directional recordings and gate checks. Keep the guide, party quest hover and all journal destinations reachable at supported scales. Exercise the actual callbacks on both the checkout and the staged package.

- **Crafting Materials** must work on a gatherer before the first profession scan. Keep compact and expanded hovers, bag and off-bag lookup, reference visibility, known-recipe filtering, vendor and auction context, shopping safeguards, bag cleanup protection and learned recipe refresh. Reject borrowed profession windows, unverified costs and ambiguous quantities.
- **Dungeon preparation** must retain the Shaman Totems tab and all supported classes. Preserve ordered boss navigation, map and loot context, rank checks, training and unknown statuses, exact mechanic matching and a usable journal when there is no applicable advice. Never cast automatically.
- Protect other systems with the same standard, including navigation, inventory, equipment, guides, gathering, professions, maps, raids, collections and settings. Preserve unrelated work and player saves.

## Offline checks

Use Python with lupa 2.8 (Lua 5.1), Node and PowerShell 7. Run from the repository root.

```powershell
node tools/Distribution.cjs
node tools/Audit-Providers.cjs --check
python -B tools/Import-LiveForever.py --check
python -B tools/Import-ProfessionGathering.py --check
node tools/Import-WowheadTalents.cjs --check
node tools/Import-TalentGuides.cjs --check
node tests/distribution.cjs
python tests/run.py
./tools/Package-Review.ps1 -Destination release
$version = ((Get-Content ToonKit/ToonKit.toc | Select-String '^## Version: (.+)$').Matches[0].Groups[1].Value)
python tests/package.py "release/ToonKit-$version.zip"
python -B tests/rebuild.py "release/ToonKit-$version.zip"
```

The package workflow checks the source and extracted add-on before uploading its artifacts. Preserve the reviewed keys in tests/guide-links.csv and tests/preparation.csv and the per-recipe comparisons in tests/regressions.py. Add new coverage as it ships. If permissions change, preserve lawful behavioral tests and privately compare restricted records without copying them into the release. Record any evidence-backed corrections explicitly. Passing offline checks does not establish in-game behavior.
