# ToonKit development

WoW Forever only. Read [ToonKit/AGENTS.md](ToonKit/AGENTS.md) and [FEATURE-PRESERVATION.md](FEATURE-PRESERVATION.md) before changing the add-on, generators, data, distribution or licensing boundary.

Feature preservation is permanent. Never silently remove, disable or reduce player functionality. Crafting Materials and class-specific dungeon preparation are core features. Identify every consumer before replacing a source, implement compatible behavior, run the offline tests against the checkout and package, and document any unavoidable change in coverage. Keep local changes, settings and SavedVariables intact.

Work locally unless specifically authorized to install, commit, push or publish. Keep private research outside runtime and source archives.

For every future build, keep an implementation ledger with feature, owner, failure, expected behavior, evidence and remaining dependencies. Reproduce player workflows, including fallback, interrupted and migration paths. Exercise them against both the checkout and the extracted installation ZIP. Preserve tooltip and shortcut access as well as data, settings and observations. Do not loosen tests or silently treat missing evidence as a negative. Verify matching source, runtime bytes and the installed file set independently when installation is requested. Owner approval is required before publishing.
