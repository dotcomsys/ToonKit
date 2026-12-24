# ToonKit 1.92 local review

This update builds on [1.91](FOREVER-1.91.md) and retains the existing [provider inputs](audit/providers-192.csv).

| Owner | Report and expected behavior | Evidence and remaining checks |
| --- | --- | --- |
| EquipmentSimple | Equipment returned to an empty search during item loading. The recording shows populated Upgrades around 18 seconds and an empty list around 20 seconds. Keep valid results during equivalent talent reads and when switching tabs. | The equipment test exercises an estimated build, changed ranks within a tree, returning during source traversal, independent raid filters, late replies on another tab and manual refresh. Confirm the native event sequence on a character with a cold item cache. |
| Character | Duplicate item data created new tables with identical facts, triggering inventory refreshes. Compare their fields while preserving item completion events. | The inventory regression covers equipped and carried items, missing and changed fields, item level, quest association, binding, quantities, links and replacement items. Check live inventory changes and newly resolved items. |
| TransportPOIs, World, DiscoveryPins and TransportOptions | The Riverglades departure was missing. Add the boat at 80.60, 54.61 for both factions. Keep the Tanaris departure and existing boat visibility preference. | The [pinned Polestar boat record](https://github.com/Polestar-Guides/polestar/blob/116a0c44d88cf9e3c9c701c5fe97f3617d4000bd/addon/Polestar/Nav/TravelData.lua#L461) supplies both endpoints. The map regression covers zone, continent and minimap clicks, labels, icons, opt-out and both route directions. Verify placement at the pier in game. |

Equipment keeps at most one unfiltered all-slot search per main gear tab in memory. Filtered searches and item inspections remain separate. A different character, build or inventory cannot reuse incompatible scores. Talent warnings and the distinction between estimates and confirmed upgrades remain intact. No settings or search results are migrated.

Follow the [offline checks](FEATURE-PRESERVATION.md) with the 1.92 ZIP pair. See the [live acceptance list](FEATURE-INVENTORY.md) for the client checks.
