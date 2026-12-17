# ToonKit development handoff

## Current checkout

1.88 is a local review on 4bacb40. Use [the integration checklist](FOREVER-1.88.md), [data decisions](PROVIDERS-1.88.md), [talent evidence](TALENTS-1.88.md) and the [permanent preservation contract](FEATURE-PRESERVATION.md). Keep private source files, saved routes and player data local. This review has no approval for Git or publishing actions. Rebuild both ZIPs after any changes.

## Earlier 1.87 release

The 1.87 build is based on dbffbde. See [the review notes](FOREVER-1.87.md), [feature inventory](FEATURE-INVENTORY.md), [provider coverage](PROVIDERS-1.87.md) and [talent evidence](TALENTS-1.87.md). Keep the paired archives together. The approved 1.87 upload uses the matching package run on main and the repository's CurseForge workflow. The notes below are historical.

## Earlier development notes

Work from the `dotcomsys/ToonKit` checkout on branch `main`. Local development is **1.73** for **WoW Forever**, interface **16001**. Keep the installable addon and matching corresponding-source archive together for distribution.

Read [the current evidence and continuation notes](FOREVER-1.73.md) and [the historical audit](DATA-REVIEW-1.72.md) and preserve audit/ plus .sources/content/ including historical hashes. No 1.72 or 1.73 packages were created. Distribution is blocked pending source clearance. In-game acceptance is pending.

For the earlier snapshot see [the 1.71 data review](DATA-REVIEW-1.71.md) before continuing. This local version introduces the shared Forever evidence layer, imported talent orders, recipe thresholds, stricter recommendation checks and Journey recovery. In-game acceptance is pending. No 1.71 archives were created. Earlier version notes below describe their own snapshots.

Before updating an existing checkout, run `git status --short` and preserve any local work. With a clean checkout, run `git pull --ff-only origin main`. Read [the addon development instructions](ToonKit/AGENTS.md) before editing.

## Source layout

- `ToonKit/` is the installable addon. `ToonKit/Brand.lua` defines the development version. Run `pwsh -File tools/Sync-Brand.ps1` from the checkout root after changing the version.
- `ToonKit_WalkingEngine/` and the three `ToonKit_Walking*` terrain folders belong alongside `ToonKit/` in an install.
- Preserve the pinned inputs under `.sources/content/`, source manifests, and license notices. Keep the matching installable and corresponding-source ZIPs together when distributing a build.
- Character settings and Journey progress live in the game client’s SavedVariables. Back those files up separately with the game closed when transferring them.

## What changed in 1.38

- **Talents.** The guide library follows the logged-in character's class and native trees, with specialization and role choices plus PvE, PvP, and leveling modes. Wowhead references contain the full point allocations and leveling orders. **My talents** shows native learned ranks; saved plans remain in the planner. See `ToonKit/UI/TalentLibrary.lua`.
- **Inventory preferences.** Startup preserves saved layout and marker choices. Legacy settings fill missing values without replacing the current settings table. See `ToonKit/Core/Store.lua` and `ToonKit/Core/Preferences.lua`.
- **Journey and equipment.** Refined route continuity, navigation, gear requirements, source labels, and profession training references.
- **Release package.** Version 1.38 installable and corresponding-source ZIPs both pass entry-by-entry byte verification. Runtime and in-game acceptance remain the owner's review.

## What changed in 1.39

- **Talent tree visuals.** Talent guide pages render all three licensed Forever tree references with talent icons, rank caps, prerequisite paths, and selected-spec highlighting. Rank cap badges describe maximum ranks; exact guide allocations and point order remain in the linked guide. See `ToonKit/UI/TalentLibrary.lua` and `ToonKit/Data/TalentReferences.lua`.
- The tree source snapshot is loaded from `ToonKit/Data/Talents.lua`, with its CC BY 4.0 notice in `ToonKit/Licenses/TalentsForever.txt`. The snapshot is from build 1.60.1.70425; in-game visual review remains pending.

## In-game checks still pending

- Float the Journey guide through short and long notes and bundled objectives. Check the expanded height and the full-instructions link.
- Compare a gathering route with terrain artwork against one that falls back to a sketch. Check that the route is readable and the caption matches the available art.
- Open Talents at a narrow journal size and a larger text scale. Check the class, spec, and mode tabs, copyable links, and native ranks under **My talents**.
