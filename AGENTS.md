# ToonKit development

WoW Forever only. Read [ToonKit/AGENTS.md](ToonKit/AGENTS.md) and [FEATURE-PRESERVATION.md](FEATURE-PRESERVATION.md) before changing the add-on, generators, data, distribution or licensing boundary.

Feature preservation is permanent. Never silently remove, disable or reduce player functionality. Crafting Materials and class-specific dungeon preparation are core features. Identify every consumer before replacing a source, implement compatible behavior, run the offline tests against the checkout and package, and document any unavoidable change in coverage. Keep local changes, settings and SavedVariables intact.

Work locally unless specifically authorized to install, commit, push or publish. Keep private research outside runtime and source archives.
