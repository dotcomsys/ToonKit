# ToonKit 1.99 automatic rotation detection

WoW Forever 1.60.1, Interface 16001. This local build includes the [1.98 Equipment changes](FOREVER-1.98.md). The installed 1.97 and the 1.98 checkout had identical talent readers and rotation logic. The exact client response at the time of the reported failure is unknown.

## Implementation ledger

| Feature | Owner | Failure | Expected behavior and offline evidence | Live check |
| --- | --- | --- | --- | --- |
| Rotation and cooldowns | Systems/NativeTalents, Systems/Talents, UI/RotationGuide | The bar required a complete planner read. A missing spell definition on an unlearned talent hid five confirmed Enhancement points on every refresh. | The usual learned tree stays first. During a partial read, use confirmed purchases by named tree or a validated player specialization summary. The new rotation_spec_199 case exercises the slash command twice and checks the reference spell, missing details, recovery, reset and stale icons. | Confirm the bar and player frame on a character with points spent. |
| Automatic updates | Systems/Character | Individual node, tree and point updates could arrive before a full configuration event. | The existing character queue combines bursts. The regression fires four update events, observes one read and checks a switch to another talent group without a command. | Check the order of client events after changing talents. |
| Diagnostics | UI/Diagnostics | Building the report could fail on the retired content mode. An unavailable allocation looked like zero points. | Report the Forever ruleset and distinguish missing ranks from zero. Rotation spec gives the bar's source or current obstacle. The regression calls the real report for both fallback sources. | Compare both spec lines with the in-game talent pane. |

## Evidence and preservation

The bar matches names against the character's class, regardless of display order. Confirmed purchases can establish the split without spell names or positions. If nodes are missing, the single validated talent currency can account for all committed points. Otherwise the independent summary requires three distinct recognized trees and specialization IDs. It uses the active player's pointsSpent from C_SpecializationInfo.GetSpecializationInfo and ignores previewPointsSpent. The new paths require a unique positive lead, respect known purchases and the level budget, and reject pending edits. Missing data can still leave the bar without a reference. A game suggestion retains priority and only learned active spells qualify for the manual list.

The display cannot grant rank availability, change gear scoring, select an equipment build, enable healing actions or alter saved plans. The existing full-read rules, feral role choice, cooldown indicators, controls, opt-out, spellbook checks and native suggestions remain in place. No new stored settings, external inputs or coverage losses. All 1,345 inputs still match the [provider inventory](audit/providers-199.csv).

All 57 Lua 5.1 cases passed on the checkout and the extracted add-on, including the Equipment regression and checks for 7,372 material links. A separate mock with reordered specialization summaries selected the expected first reference spell for all 27 trees. Cooldown updates and the disabled bar caused no additional summary calls. The [offline review](FEATURE-PRESERVATION.md) also passed the provider, feature, distribution and generator checks. The independent source rebuild reproduced the contents of all 460 installable files and 1,773 source files byte for byte.

Keep both ZIPs and their checksums in QA/review-1.99 together. The [live checklist](FEATURE-INVENTORY.md) remains with the owner.
