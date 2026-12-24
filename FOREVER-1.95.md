# ToonKit 1.95 local review

This update builds on [1.94](FOREVER-1.94.md). See [sources and licenses](ToonKit/SOURCES.md), [provider inventory](audit/providers-195.csv) and [live acceptance](FEATURE-INVENTORY.md).

| Owner | Player issue and intended result | Offline evidence and remaining dependency |
| --- | --- | --- |
| TotemPlans, TotemEarly, TotemMid and TotemLate | Shaman help previously relied on 23 encounters with ClassAdvice. Add separate role priorities and tactical cues for every encounter in the 28 party dungeons. | totem_plans_195 exercises both roles on 298 journal entries. Eight lack a primary NPC. Instance-scoped identity hints, named events and the journal provide access. The opening Ring of Law plan yields to the actual opponent. Confirm event names and IDs on the client. |
| TotemObservers, TotemPullRules and TotemGroups | Replace uniform trash advice with pull-specific priorities. Combine party threat, enemy targets, accessible nameplates, observed spells and current casts. | The generator checks 14 inputs. Of 1,081 instance and creature records, 267 link to encounters and 41 incidental or scripted records are omitted from the picker. All 773 remaining records have role advice, including 590 with mapped casts and 183 with tactical placement cues. Verify actual packs, spell eligibility and crowd control in play. |
| DungeonSimple | Compare both roles before entering, preview a group and navigate to boss loot. Preserve prior spell checks, class tips, map pins and wheel scrolling. | totem_plans_195, class-prep and dungeon_render_189 cover the views, filters, callbacks and resets. Check text scale and selector layout in game. |
| TotemGuide and TotemUnits | Display learned totems on enemy and boss bars. Show party health, healing and cleanse alternatives. Keep class, zone, role, dismissal and spellbook checks. | totem_guide_194, totem_units_195 and totem_plans_195 cover secret values, ranks, alternatives, duplicate units, partial pulls and exits. Confirm native health, cast restrictions and combat visibility in the client. |
| Preferences, Settings and HealingFrames | Enable optional unit rows by default. Keep previous saved positions, separate secure click healing and a clear default placement beside the totem window. | healing_frames_194 and load exercise protected changes, role gates and migration. Check click handling and movement at the player's UI scale. |

## Limits

These are tactical suggestions. The 23 existing ClassAdvice encounters retain their original spell, NPC and mechanic requirements. A planned tactic does not verify an interaction or assert an active debuff. A readable current party condition takes priority in the Water slot. The enemy rows describe that enemy independently. The guide never casts a spell or selects a target.

The observed data does not identify fixed spawn packs. The picker allows manual combinations, including repeat creatures. Automatic advice depends on the units the game exposes. Unknown enemies keep role support and dungeon positioning. Verify real encounters, visibility, taint and frame fit in WoW Forever before treating offline coverage as field verification.
