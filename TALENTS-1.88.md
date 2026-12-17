# Forever talent guides in ToonKit 1.88

## Player workflow

Talents shows your class. Select a specialization and activity, then use All sources, Wowhead Forever or WoW Forever Builds. The source preference belongs to the character. The build picker includes the provider, defining talent or variant, and the point split for Wowhead allocations. Hover a talent for its learned, preview and final ranks, prerequisites and role in the build. A missing icon gets a name on the tree. Names still switches the entire view.

The blue border shows the preview selection. Green marks an unlearned rank permitted by the current native node and validated against the player's allocation. No button purchases a point. A missing response or an unsupported match withholds the purchase suggestion. The guide can still display a validated prefix when a later node fails to match.

My level can place compatible learned ranks first and then show the next permitted point. It labels an adjusted preview and rechecks the entire sequence. This is a proposed order, never a record of earlier purchases. Full build, individual level selections, saved plans, edited drafts and the independent provider order stay separate. Saving a personalized preview stores the adjusted order and provenance in its own plan.

## Source decisions on 2026-12-16

The live review checked the 56 Forever role and leveling pages referenced in [the original input](.sources/content/toonkit-talent-notes/1.87/forever.json). Comparing layout and numeric tree strings in page order against the pinned facts identified one changed calculator among 151 entries. [The importer](tools/Import-WowheadTalents.cjs) checks the original SHA-256 and expected old tuple before applying the reviewed correction. The underlying frozen input remains unchanged.

* [Arms Warrior](https://www.wowhead.com/forever/guide/classes/warrior/arms/talent-builds-pve-dps) changed its third calculator from layout vkndmh to vgakgd. The 35/16/0 split stayed constant, but two individual Arms ranks changed. Existing saved plans retain their own ranks. The distinct leveling guide still has its separate allocation.
* [Retribution Paladin](https://www.wowhead.com/forever/guide/classes/paladin/retribution/talent-builds-pve-dps) explicitly recommends the raid allocations for dungeons. Both Unsealed Wrath and Shockadin are selectable under Dungeons, Raiding and PvE with stable IDs. This exception does not promote generic PvE suggestions to dungeon builds.
* [Enhancement Shaman leveling](https://www.wowhead.com/forever/guide/classes/shaman/enhancement/dps-leveling-tips) supports alternative paths between trees. A level 34 player with 23 Enhancement points and one Concussion rank should see a legal 25th point when the client permits one. Compatibility uses final target ranks. A partial allocation leaves the unspecified budget open.
* All 151 Wowhead allocations retain independent ToonKit preview orders. The 147 complete builds and four partial cores contain factual ranks only. No encoded calculator ordering, article prose or art is redistributed. The [MIT guide source](https://github.com/Boco10/WoWForeverBuilds-Addon/blob/48fc3f91610e26c94ffa8fceface176f7d332830/Guides.lua) matched the current upstream Guides.lua blob `6180ce7794c302ff57791899454ca22c05a55df7`. Its 140 published orders are separately selectable. Only explicitly raid-labeled endgame orders enter Raiding.

There are 180 sourced selections among 28 roles and seven activities. The remaining 16 show explicit alternatives. They comprise Arms endgame dungeons, Cat dungeon leveling and 14 duo profiles (Cat, Restoration Druid, Marksmanship, Survival, Arcane, Fire, Holy Paladin, Holy Priest, Assassination, Subtlety, Elemental, Destruction, Fury and Protection Warrior). No unsupported activity inherits another build. No prior selector or plan was removed.

## Checks

Run `node tools/Import-WowheadTalents.cjs --check`, `node tools/Import-TalentGuides.cjs --check` and `python tests/run.py tests/talents.lua tests/wowhead.lua`. The offline fixtures check all 196 selections, stable provider IDs and filters, a mismatched later node, two alternative learned orders, native purchase gates, a missing spell payload with separate native name and texture results, partial cores, a corrected Arms calculator, level switching, adjusted plan saves and respec recovery.

Verify the client's actual texture resolution, fonts, localization, native currency values and purchase eligibility during play. Recheck individual guide URLs before refreshing externally supplied ranks. Offline checks establish internal consistency and fixture behavior only.
