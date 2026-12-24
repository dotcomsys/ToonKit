# ToonKit 1.93 local review

This build includes [1.92](FOREVER-1.92.md) and uses the same [provider inputs](audit/providers-193.csv). No character data migration is needed.

| Owner | Report and expected behavior | Evidence and remaining checks |
| --- | --- | --- |
| QuestWorkspace and Connected | The installed 1.90 tracker still drew Prev, Next and a page count. Keep the 1.91 scrollbar and optional wheel handling. | The installed runtime matched the 1.90 archive. The objectives test checks both scroll panes and the old footer with 20 quests. Confirm the loaded version and scrollbar in the client. |
| ObjectiveExtras and Settings | The empty Professions header and add button occupied quest space. Show them from the first tracked recipe to the last removal. The first recipe is available from Professions > Recipes or native tracking. | The objectives test checks collapsed states, recipe changes, list positions, the sleeping bag timer and reused rows. Confirm native profession updates in game. |
| JourneyView, Journey and Simple | During dungeon preparation the destination, pickup caption and generic bearing repeated one zone. Keep the destination and show the NPC and route limitation. Keep the full bearing on hover, the separate waypoint, nearby work and any named crossing. | The Journey hints regression renders Witherbark Cages from Tanaris with an Ironforge waypoint, notes on and off, the objective tooltip and expanded details. Check wrapping and hover placement in game. |

Run the [offline checks](FEATURE-PRESERVATION.md) against the checkout and extracted package. Rebuild from the matching source archive, compare runtime bytes and verify all five installed folders against the runtime ZIP. The [acceptance checklist](FEATURE-INVENTORY.md) tracks client checks.
