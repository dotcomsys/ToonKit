# ToonKit 1.98 Equipment review

WoW Forever 1.60.1, Interface 16001. This local review follows [1.97](FOREVER-1.97.md). The installed UI matched the 1.97 archive when inspected. The [1.92 fix](FOREVER-1.92.md) kept a search alive through equivalent talent reads. The journal could still hide and recreate every control while that same search was running.

## Implementation ledger

| Feature | Owner | Failure in 1.97 | Expected behavior | Offline evidence | Remaining check |
| --- | --- | --- | --- | --- | --- |
| Equipment controls and progress | UI/EquipmentSimple, GearHunts, Main | Two timers rebuilt the whole journal on item loads. In a two-item cold search the mocked page cleared five times and erased a draft query. | Keep the header, filters, search and progress controls mounted. Update progress in place, show early results, and publish rankings in the results area when scanning and outstanding reads finish. | equipment_page_198 counts both renders and clears and exercises the pooled controls. The same two-item case finishes without a background page render. | Check native focus and hover with uncached items. |
| Selection, scrolling and actions | UI/EquipmentSimple, Widgets | Higher ranks inserted above the visible row could move the list. Laying out the footer could pull the details pane off its last page. A redraw could close More. | Anchor the first visible item by its key and offset. Restore the same detail context after fitting the footer. Hold changes while More is open. Resolve a delayed inspection slot without rebuilding the controls. | equipment_page_198 uses 34 readable and 180 delayed items, a scrolled list and long details. equipment covers delayed inspections, search filters, comparison, tracking, sources, 27 detected trees and 28 manual choices. | Check the menu, paired items, tooltips, modified clicks and both panes at the owner's UI scale. |
| Character and navigation events | Systems/Character, DungeonModel, DungeonCrossings, UI/Main, NativeJournal | Equivalent spell and quest replies, storage updates, ordinary bag stack changes, dungeon follow notifications and timers left over from earlier pages could redraw Equipment. | Keep all inventory updates available to other consumers. Invalidate gear on worn or potential carried gear changes. Keep changes to level, skills, quests and actual talent allocation effective. A manual page render consumes prior queued work. | equipment_inventory_192, equipment_page_198, equipment, blueprint, hall and layout-188 | Exercise equipment swaps, a consumable, a new skill, returning from Dungeons and changing tabs during combat. |
| Prices, tracked gear, sets and acquisition | UI/EquipmentSimple, UI/GearRequirements, Systems/GearRequirements | Unrelated item replies repainted Tracked, Saved sets and prerequisites. Duplicate unscorable replies could repeatedly replace the same result. | Watch the relevant missing items, including late stats, teaching items and ingredients. Keep current variant prices, late recovery and explicit Refresh. | equipment, recipe_buttons_190, materials, market and auctions | Check late client replies, profession access and a matching auction lot. |

## Preservation and review

The installable keeps the same 460 paths across all five add-on folders. All 1,345 source records match 1.97. The [provider ledger](audit/providers-198.csv) has the same coverage. No saved setting, item source, scoring rule, class preparation entry or material relationship was removed. No SavedVariables migration is required. Equipment still recalculates after a relevant character change and Refresh still starts a new search. Partial results can change when the outstanding comparisons finish.

The [offline checks](FEATURE-PRESERVATION.md) passed on the checkout and the ZIP pair in `QA/review-1.98` at the workspace root. Both runs used all 56 Lua cases, including 7,372 material links. Rebuilding from the source archive reproduced all 460 installable files and 1,773 source files byte for byte. The feature, provider, generator and distribution checks passed.

| Same mocked actions on each extracted release | Extra clears on My gear | Extra clears during two-item Upgrades search | Unsubmitted text retained |
| --- | --- | --- | --- |
| 1.97 | 1 | 5 | No |
| 1.98 | 0 | 0 | Yes |

Keep the source companion and checksums with the installable. The [live acceptance checks](FEATURE-INVENTORY.md) remain with the owner. Mocked item delivery and frame events cannot establish live rendering or event timing.
