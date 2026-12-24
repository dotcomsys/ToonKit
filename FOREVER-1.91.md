# ToonKit 1.91 quest tracker review

This review builds on [1.90](FOREVER-1.90.md). The screenshot showed the watched quest footer over the damage meter. The requested removal applies to the standalone quest tracker. Journal and Journey guide controls are unchanged.

| Owner | Change | Evidence |
| --- | --- | --- |
| QuestWorkspace and ObjectiveExtras | Removed Prev, Next and the page counter. The quest list reuses the 28 pixels previously reserved for those controls. Professions follows the quest viewport. | `tests/objectives_190.lua` checks short and long lists, spacing, collapse, the sleeping bag clock and independent recipe scrolling. |
| Connected and Settings | A draggable scrollbar appears along the right edge of long quest lists. The existing wheel preference controls scrolling over the list, zone headers, titles and quest controls. | The frame test checks both wheel settings, the drag callback, clamping and item updates. `tests/saved-187.lua` and `tests/layout-187.lua` cover preference preservation and defaults. |

Use the [offline checks](FEATURE-PRESERVATION.md) against the checkout and extracted package, followed by a source rebuild. The [live checklist](FEATURE-INVENTORY.md) covers native mouse input and placement next to other add-ons. Simulated frames cannot establish in-game alignment.
