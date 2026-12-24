# ToonKit 1.94 local review

This builds on [1.93](FOREVER-1.93.md) with the same [bundled providers](audit/providers-194.csv).

| Owner | Report and change | Evidence and remaining checks |
| --- | --- | --- |
| Connected, QuestWorkspace and ObjectiveExtras | Replace the tracker scrollbar with direct row dragging. Keep wheel preferences and journal sliders. | Objectives test covers two lists, 20 quests and timer changes. Check click versus drag in game. |
| Journey and JourneyView | Display missing indoor, underwater and entrance notes. Recheck the unfinished objective before following a requested guide stop. | Journey hints covers Westfall, Darkshore, stale menus, faction and objective reordering. A stop marks a search area. |
| DungeonSimple and DungeonDirections | Retain written instructions alongside native counters and offer map links to unambiguous encounters. | The dungeon rendering test checks 704 quest entries, 107 encounter links across 28 dungeons and two outdoor markers. Verify live floor selection. Existing dungeon relief covers 57 of 71 floors. |
| QuestWorkspace | Offer optional [native sparkles](https://wow.gg/guides/wow-forever-quest-item-sparkles). Leave outline choices intact. | Test preset changes, combat, opt-out and denied writes. The client determines visible objects. |
| AuctionSnapshot and Diagnostics | No full scan was saved. Retry startup readiness up to six times and show a reason in diagnostics. | Auction tests cover busy, late, interrupted and manual requests. Current prices require an auctioneer response. |
| HealingFrames | Offer player-directed click healing for active healing builds. Configure native unit buttons outside combat. | Test all five healing trees, learned ranks, party and raid rosters, restricted health and combat deferral. Verify casting in game. |
| RotationGuide | Show spec actions and cooldowns. Only game suggestions qualify for a next cast highlight. | Test all nine classes, 27 trees, both feral roles, hidden data and missing spells. Verify native cooldown sweeps and suggestions. The fallback matches English spell names. |
| TotemGuide and ClassAdvice | Offer one learned totem per element inside party dungeons. Distinguish general setup and specific counters. | Exercise both roles in 28 dungeons, 23 encounter matches, party debuffs and leaving the instance. Verify live effects. |

## Reference facts

New written directions supplement Polestar and the Forever journal using [Scarab Shells](https://www.wowhead.com/forever/item=9238/uncracked-scarab-shell), [Troll Temper](https://www.wowhead.com/forever/item=9523/troll-temper) and the [Zul'Farrak gong](https://www.warcrafttavern.com/forever/guides/zulfarrak/). The [Witherbark objectives](https://www.wowhead.com/forever/quest=2988/witherbark-cages) and [village locations](https://utils.im/en/wowforever/quests/2988) identify three reference stops. These hints cannot complete an objective.

The [Shaman spell list](https://foreverlog.quest/classes/shaman/abilities/) and [element guide](https://mobalytics.gg/wow-forever/classes/elemental-shaman-guide) distinguish Fire and Water slots. Frost Resistance uses Fire. The [Thicket Hunter record](https://www.foreverdb.app/en/forever/npcs/260801/thicket-hunter) identifies the conditional trash reminder.

Follow the [offline procedure](FEATURE-PRESERVATION.md) and [client checklist](FEATURE-INVENTORY.md).
