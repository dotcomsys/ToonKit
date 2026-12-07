# ToonKit sources

## Journey and travel

`Data/OriginalRoutes.lua` and `Data/OriginalCircuits.lua` contain ToonKit's own circuits and planning rules. Quest IDs, contacts, prerequisites, rewards, and instance flags come from the pinned EverythingQuests Forever and AllTheThings Forever MIT datasets. `tools/Import-DungeonPreparation.py` reproduces the contact and classification table. Outdoor only filters known instance quests. Questing + dungeons uses ToonKit's prerequisite and pickup grouping with the Forever dungeon quest catalog.

Journey uses the Polestar authors' Forever 0.4.3.1 leveling and class guides under GPL-3.0-only. Outdoor only uses an adapted edition of the same leveling routes. It converts source steps and positions to ToonKit goals and uses native quest progress. The source archive includes the pinned guide inputs, the editable adapters and upstream notices. Polestar's guide-pack exception does not cover copies of its own guides. See `Licenses/Polestar*`.

Live quest state supplies objective counters and completion. Native client map art is used when available. Travel uses native destinations, known flight nodes, and player observations.

For floors without native map art, ToonKit uses Forever Dungeon Routes' MIT-licensed tile placement metadata by Checkov23, revision `7d81bce917e79b32d6343d8a396b6b8c2756bcb9`. Tile images load from the game client. The upstream `maps/` artwork is outside this distribution. The rebuild tool and MIT notice are included.

The transport map layer uses individual dock and tower location facts from the [Forever transport survey](https://www.wowhead.com/forever/guide/flight-points-zeppelins-and-ships). The pins do not supply pathing or departure times.

The catalog has starter and midlevel entry points and routes up to level 60. Level-band XP continuity, every class chain, and live quest offers require in-game verification.

The Theramore contact corrections use the source-listed phases for [Our Man in Theramore](https://www.wowhead.com/forever/quest=95194/our-man-in-theramore), [Watch Yer Back](https://www.wowhead.com/forever/quest=95196/watch-yer-back), and the [Alcaz Prison quest list](https://www.wowhead.com/forever/guide/alcaz-prison-dungeon-overview-location-rewards). These are contact locations. Interior progress comes from the active client quest log.

## Other datasets

- **Dungeons and loot** use Forever catalog facts from Spyglass, AllTheThings, WoW Forever Builds, ForeverDungeons and Aegis. See the respective MIT notices in `Licenses/`.
- **Dungeon trash and supplemental boss loot** uses the pinned Forever Spyglass `trash` lists, explicit Forever AllTheThings zone drops, and AllTheThings item references matched to uniquely named boss encounters within the same dungeon family. Items found only in AllTheThings remain source references. `tools/Import-DungeonTrash.py` reproduces these additions from the pinned inputs in `SOURCE-MANIFEST.json`.
- **Books** use the adapted Sixty Forever CC BY 4.0 data and MIT data from Library Guide Forever, Librarian and AllTheThings. Sixty Forever also requests credit to Talents Forever. The bundled notices link to the originals and describe changes.
- **Talents and builds** use native client data and retain the Talents Forever CC BY 4.0 and WoW Forever Builds MIT notices for packaged reference inputs.
- **Equipment and reagents** use live item and recipe names. Item-effect facts use exact builds 70959 and 71139 from Wago Tools. WoWSims Forever rate observations are joined only to the pinned 70959 data. The 71139 reagent index records recipe IDs, profession headings, client skill ranks and item relationships. [Blizzard's Hunter and Druid deep dive](https://worldofwarcraft.blizzard.com/en-us/news/24301515) documents weapon DPS in forms. Rage of the Storm's Stormstrike modifier comes from the live item tooltip and is compared by its base weapon damage contribution.
- **Trainer requirements** use data from [Efficient Games](https://efficient.games), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). ToonKit adapts the pinned [EG Link Forever recordings](https://github.com/JIVESCORP/eg-link-output-wowf/tree/c1bf99bc2835bbe1b2dad82fb99f994c0cfffe33) to numeric skill requirements indexed by recipe spell ID and trainer NPC. Observed positions in faction starting zones and capitals establish which faction to recommend those locations to. Named trainer recommendations also use documented contested-zone access and trainer visits recorded for the active faction. Rebuild with `tools/Import-TrainerRanks.py` and the manifest inputs.
- **Teaching items** use skill requirements and exact item-to-spell links from the pinned Forever 71139 client tables. The importer accepts explicit Learn Spell effects and paired generic-learn plus on-learn rows as documented by the [item trigger definitions](https://github.com/TrinityCore/TrinityCore/blob/master/src/server/game/Entities/Item/ItemTemplate.h). Rebuild offline with `tools/Import-RecipeItems.py`. These data describe the skill to use a teaching item. The running client's trainer services supply character-local observations where supported.
- **Automatic and source-listed recipe requirements** use unrestricted automatic-skill rows from the 71139 client, and exact-spell facts from the Forever sources listed in `Data/RecipeReferences.lua`. The addon labels these requirements and reports the character's current skill separately.
- **Reagent lookup scope** uses the 71139 client category and acquisition flags. The active index excludes entries assigned to Season of Discovery categories and skill-line entries marked never learned. When a profession spell has only excluded rows, trainer and teaching-item lookups omit it as well. The source companion retains the originating tables.
- **Artwork** includes an original ToonKit journal icon. The source companion includes its editable branding assets. WoW artwork used by the interface is referenced from the installed client.

See [SOURCE-MANIFEST.json](SOURCE-MANIFEST.json) for exact inputs and hashes and [Licenses](Licenses/) for copyright and permission notices.

- **Equipment proficiency and item restrictions** use Forever client build 1.60.1.71309 [SkillRaceClassInfo](https://wago.tools/db2/SkillRaceClassInfo?build=1.60.1.71309), [ChrRaces](https://wago.tools/db2/ChrRaces?build=1.60.1.71309), and [ItemSparse](https://wago.tools/db2/ItemSparse?build=1.60.1.71309). The supported character roster was cross-checked against [CharBaseInfo](https://wago.tools/db2/CharBaseInfo?build=1.60.1.71309).
