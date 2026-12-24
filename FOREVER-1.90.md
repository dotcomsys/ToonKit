# ToonKit 1.90 tracker review

This local review adds two features to the [1.89 journal changes](FOREVER-1.89.md) on e0a0892. It preserves the existing quest tracker switch and native tracker handoff. The [provider inventory](audit/providers-190.csv) uses the existing 1,331 pinned inputs. No game installation or saved variables are part of the review.

| Owner | Reported problem | Behavior and offline coverage |
| --- | --- | --- |
| SleepingBag and ObjectiveExtras | No clock while resting in a sleeping bag | The player's Resting aura starts a 60-second countdown above Quests. The clock uses an absolute deadline. Exit, death and world changes clear it. Tests cover early exit, delayed callbacks, stack gains, the cap, hidden values and missing APIs. |
| RecipeTracking and GearRequirements | Watched recipes disappeared when ToonKit replaced the native tracker | Merge native watches and per-character ToonKit selections by recipe and craft type. Show available recipes in a searchable picker and expose tracking from recipe details. Tests cover catalog professions, learned and reference entries, untracking, borrowed profession windows, build changes and recrafts. |
| QuestWorkspace, ObjectiveExtras and Connected | No Professions section below quests | Keep quest pages and the scrolling material list independent. The frame test exercises narrow layout, large text, simultaneous lists, bag changes, row reuse, opening and removing a recipe, collapsing sections and disabling the tracker. |

## Client dependencies

The clock reads [Resting 1331671](https://www.wowhead.com/forever/spell=1331671/resting) for occupancy and Well-Rested 429959 for confirmed [stack gains](https://www.method.gg/wow-forever/how-to-unlock-the-cozy-sleeping-bag-in-wow-forever). Placing the bag alone cannot start it. A confirmed gain below three starts another minute. Zero is a timer reading, never a claim that the server awarded a buff. After reloading inside the bag, an indefinite aura without a readable start can only be timed from rediscovery.

The [Forever profession API](https://raw.githubusercontent.com/Gethe/wow-ui-source/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/TradeSkillUIDocumentation.lua) supplies native watches and schematics. A ToonKit selection belongs to the current character. Only an explicit untrack action can remove a matching native watch. Exact counts use fixed required items for one craft. Saved observations from the same build are labeled. Reference links alone leave quantities unknown. Bank and alt inventory do not count toward the number in bags.

## Verification

The extracted add-on passed all 44 Lua 5.1 scripts. Five manifests loaded 381 chunks. The packager checked each of the 445 installable files and 1,743 source files against its input. The package test also checked the research exclusion list. The provider and distribution checks retained all 1,331 inputs.

Use the checks in [feature preservation](FEATURE-PRESERVATION.md), including the full Git history audit. Package with `./tools/Package-Review.ps1 -Version 1.90 -Destination ../QA/review-1.90`. Run `tests/package.py` and `tests/rebuild.py` against the installable ZIP with its source and both checksums alongside. The [acceptance checklist](FEATURE-INVENTORY.md) covers the remaining live tests. Frame metrics and client events in the offline tests are simulated.
