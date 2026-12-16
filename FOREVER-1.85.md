# ToonKit 1.85 for WoW Forever

Built from 1.84 at 3d001c2 with the supplied 1.85 patch and compatible extensions. Interface 16001, catalog 2026-12-15.3. [Player instructions](ToonKit/QUICKSTART.md) and [permanent feature preservation requirements](FEATURE-PRESERVATION.md).

## What changed for players

| Action | Preserved behavior and replacement |
| --- | --- |
| Hover crafting materials in bags or item tooltips | The profession list and a recipe example work before opening a trade skill. Shift shows up to five prioritized examples and keeps vendor and pricing context. Duplicate tooltip calls are harmless. |
| Browse materials or follow a bag or shopping shortcut | Reagent uses keeps its search and reference toggle. Search also works outside bags by name, ID or link. The hovered item has a separate shortcut. Blank search still lists bag materials. |
| Review learned recipes and refresh skills | The session index reads visible and discoverable recipes in batches. Learned, client slot, guide, older catalog, quest, unconfirmed and conflicting evidence remain distinct. Foreign windows cannot populate personal learning status. |
| Plan leveling, protect bag space, compare vendor and auction prices | All eight Polestar plans and their prerequisites remain available. Reference-only materials receive cleanup protection and vendor observations. Shopping and cost checks use confirmed amounts, validate bag counts and avoid inferring a purchase from a guide. |
| Prepare for a dungeon | Shamans retain Totems, with 25 tips across 11 instances. Eight other classes have their own preparation tabs where supported. Advice checks class, instance, boss ID, NPC and the relevant cast or authored route note. The journal checks known ranks, distinguishes missing spellbook data and never casts. |
| Navigate to loot, mechanics and map pins | The ordered plan links to each exact boss, preserves the usual tabs and falls back to boss loot when a plan is unavailable. Linked pins show short context. The combined Scarlet Monastery journal resolves wing records by NPC. |
| Upgrade or package | No player data migration. Existing preferences and SavedVariables are unchanged. The package workflow checks the real player-facing Lua callbacks on the checkout and extracted runtime before artifact upload. |

## Coverage and limits

| Source state | Unique material IDs | Unique material-to-recipe links |
| --- | ---: | ---: |
| 1.84 before patch | 118 | 256 |
| Attached 1.85 patch | 151 | 399 |
| Expanded 1.85 | 545 | 7,372 |

All 399 guide links survive. There are 2,225 recipe identities, including 187 Polestar spells shared with the earlier catalog, 2,031 additional catalog spells, six Taldramir quest crafts and one unconfirmed Cooking entry. These are discovery references. They do not imply that a character knows 2,225 recipes. Five IDs lack verified static names (234010, 234011, 238786, 238787 and 238788). Search by ID or item link until a live label is available.

A private, read-only comparison with the retired 1.83 index found 531 of its 532 material IDs and 7,228 of its 7,333 exact links in the new index. The difference is 105 links across 37 spells. Thirty-one spells were flagged unimplemented, one had no eligible replacement record, and five had different ingredient sets. Item 23567, formerly linked to Crystal Infused Bandage, has no active static use. The previous restricted exports remain excluded. The live scan can discover an omitted recipe when the character's own profession exposes its schematic. Cleansing Stew has documented ingredients and conflicting availability evidence, so its learning source stays unconfirmed. No existing 1.84 or supplied 1.85 material coverage was lost.

There are 204 tips for 50 encounters in 13 dungeons. The original 15 Shaman tips remain represented. The individual keys are in [tests/preparation.csv](tests/preparation.csv).

| Class | Tips |
| --- | ---: |
| Druid | 15 |
| Hunter | 10 |
| Mage | 34 |
| Paladin | 27 |
| Priest | 24 |
| Rogue | 27 |
| Shaman | 25 |
| Warlock | 8 |
| Warrior | 34 |

Coverage spans Blackfathom Deeps, City of Dalaran, Excavation Site: Wetlands, Gnomeregan, Hall of Thanes, Ragefire Chasm, Razorfen Kraul, Scarlet Monastery, Shadowfang Keep, Stormwind Stockade, The Deadmines, The Drowned City and Wailing Caverns. Coverage varies by class. An absent tip indicates a lack of supported guidance. Existing route gaps, flight coverage and missing raid loot remain as documented in [1.84](FOREVER-1.84.md).

## Reproduction and evidence

Data from ForeverDB.net (https://foreverdb.net)

The [source notes](ToonKit/SOURCES.md) list credits, evidence and limitations. The [manifest](ToonKit/SOURCE-MANIFEST.json) pins the reviewed projection and original ToonKit quest notes. The [ForeverDB addon](https://foreverdb.net/downloads/ForeverDB.zip?v=82658c995c) supplied the [recipe file](https://foreverdb.net/downloads/addon-data/Recipes.lua?v=84d6eb0263) and notices. The optional extractor verifies its inputs before projecting only approved fields. The [LibProfessionDB archive](https://www.curseforge.com/wow/addons/libprofessiondb/files/10285405) is used exclusively for its Forever exclusion list. Of 2,494 source rows, 276 rows covering 275 distinct blocked spell IDs were excluded, including a duplicate. Quest and unconfirmed spell notes have their own evidence. No upstream research archive, private cache, held data or mixed-build comparison table is required to rebuild the shipped index.

- Run `node tools/ProductionRecipes.cjs`, `node tools/Refresh-SourceIndex.cjs` and `node tools/Inventory-Forever.cjs` from the checkout. Follow [the preservation checks](FEATURE-PRESERVATION.md) before handing off either ZIP.
- To verify the projection from the original local research downloads, run `python tools/Extract-ForeverRecipes.py Recipes.lua LibProfessionDB-1.10.2.zip`. It checks the reviewed projection by default. The explicit `--write` option regenerates it.
- For an optional private cross-check run `python tools/Check-ForeverReagents.py Recipes.lua DBCache.bin` with the unmodified addon file and the reviewed 71427 cache. All 227 readable spell hotfixes agreed with the 71346 input on 1,056 ingredient links across 115 materials. The other 2,266 distinct source spells were outside this check. A changed cache requires review. The checker exports no client rows.
- The 1,329 input records all matched. There were zero redistribution holds. The original 16 checks passed after patch application. All 19 expanded Lua scripts passed on the checkout and packaged runtime, including all 7,372 material relationships and all 204 preparation keys. The archive pair passed local verification. Rebuilding solely from the matching source ZIP reproduced all 438 runtime files byte for byte. A simulated one-link substitution with unchanged totals failed the coverage check as intended. These were offline tests with simulated client APIs. In-game acceptance remains open.
