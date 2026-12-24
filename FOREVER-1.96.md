# ToonKit 1.96 local review

This update builds on [1.95](FOREVER-1.95.md) and uses its 28 party dungeons, 298 encounter plans and 773 selectable creature records. See the [field checklist](FEATURE-INVENTORY.md) and [provider inventory](audit/providers-196.csv).

| Owner | Previous problem and change | Evidence and remaining dependency |
| --- | --- | --- |
| TotemGuide, TotemHUD, Bootstrap | Recommendations were buried in a large window. Show a movable four-icon strip automatically in party dungeons. Highlight the first learned priority. Keep role switching, dismissal and the expanded explanation under Details. | totem_hud_196 and totem_guide_194 exercise placement, demo expiry, roles, visibility and spells. Check the location relative to the player's action bars at their UI scale. |
| TotemUnits, TotemBadges | The unit rows lived in a second panel. Project icons beside visible native target, boss, player and party frames. Resolve the displayed unit again after layout and group changes. Fall back to named cues at the HUD when the layout is unreadable. | totem_units_195 and totem_hud_196 cover restricted values, reordered units, simultaneous needs and a targeted boss. Check alignment in play, Edit Mode transitions, native click targeting, secure healing and combat restrictions. |
| DungeonSimple | The first view was a long list. Show an encounter chooser and side-by-side icon previews with learned status and HUD positioning. Keep the pull planner and full notes with their ordered loot links. | qol-ui and totem_plans_195 exercise three widths, every encounter, all notes, selection, rank visibility and loot links. Check fonts and texture availability in game. |
| Settings and player controls | Keep both existing switches, module opt-outs, full panel positions and secure click healing. Store the independent HUD position only on drag. | Verify locked windows, reloading, solo play, disabling each switch and /tk totems reset. |

## Frame references

The public Forever UI source documents [target and boss frames](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UnitFrame/Mainline/TargetFrame.xml#L548-L652), [party frame pooling](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UnitFrame/Shared/PartyFrame.lua#L48-L84), [party unit tokens](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UnitFrame/Mainline/PartyMemberFrame.lua#L304-L315) and [compact parties](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_UnitFrame/Shared/CompactPartyFrame.lua#L150-L170). ToonKit reads accessible unit identities and geometry. Its mouse-transparent badges belong to UIParent. No changes to native scripts, attributes, anchors, parents, textures or clicks are required.

The journal and temporary positioning sample can show reference spells. Live recommended icons require a player spellbook match. Restricted health never drives a healing recommendation. The HUD does not select targets or cast spells. Mock results do not establish in-client appearance or taint safety.
