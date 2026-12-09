# ToonKit development handoff

## Resume on another PC

Work from the `dotcomsys/ToonKit` checkout on branch `main`. The development version is **1.35** for **WoW Forever**, interface **16001**. The addon changes are in commit `a814fba`. Version 1.35 was pushed for cross-PC development and has no CurseForge release.

Before updating an existing checkout, run `git status --short` and preserve any local work. With a clean checkout, run `git pull --ff-only origin main`. Read [the addon development instructions](ToonKit/AGENTS.md) before editing.

## Source layout

- `ToonKit/` is the installable addon. `ToonKit/Brand.lua` defines the development version. Run `pwsh -File tools/Sync-Brand.ps1` from the checkout root after changing the version.
- `ToonKit_WalkingEngine/` and the three `ToonKit_Walking*` terrain folders belong alongside `ToonKit/` in an install.
- Preserve the pinned inputs under `.sources/content/`, source manifests, and license notices. Keep the matching installable and corresponding-source ZIPs together when distributing a build.
- Character settings and Journey progress live in the game client’s SavedVariables. Back those files up separately with the game closed when transferring them.

## What changed in 1.35

- **Floating Journey guide.** The expanded height is fixed. The active objective stays first and overflow goes to the full Journey step. See `ToonKit/UI/Journey.lua` and `ToonKit/UI/JourneyTasks.lua`.
- **Profession routes.** Maps render route lines with available terrain artwork and fall back to a labeled route sketch. See `ToonKit/UI/GearRequirements.lua` and `ToonKit/UI/Workspaces.lua`.
- **Talents.** The top-level page covers nine classes and 28 spec and role entries. The Wowhead guide cards support PvE, PvP, and Leveling. Full build allocations and point order are on the linked guides. **My talents** reads the current character’s native ranks. Saved plans still use the existing planner. See `ToonKit/UI/TalentLibrary.lua`.

## In-game checks still pending

- Float the Journey guide through short and long notes and bundled objectives. Check the expanded height and the full-instructions link.
- Compare a gathering route with terrain artwork against one that falls back to a sketch. Check that the route is readable and the caption matches the available art.
- Open Talents at a narrow journal size and a larger text scale. Check the class, spec, and mode tabs, copyable links, and native ranks under **My talents**.
