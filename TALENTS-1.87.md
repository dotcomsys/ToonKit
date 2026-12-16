# Talent guides in ToonKit 1.87

## Using the guides

Talents opens on the character's class. Pick a specialization, then PvE, Dungeons, PvP, Leveling, Dungeon leveling or Duo leveling. The build selector identifies each source. My level follows the character's available point budget. Full build shows the final ranks. Published core means the guide left some points unspecified. The level selector also permits individual point previews.

The first number on a matched talent is your learned rank and the second is the target. When native ranks are unavailable the header changes to Target / cap. A green border identifies a point the client currently permits. A blue border marks the selected preview point. Hover for prerequisite and allocation notes. Names switches to a compact text view. Save preview creates a separate plan without changing an active plan or replacing an edited draft.

## Editorial evidence

On 2026-12-15 the review covered the [Wowhead Forever calculator](https://www.wowhead.com/forever/talent-calc) and 56 Forever guide pages. Each of the 28 specializations and role combinations has a role-specific talent page and a leveling page. The catalog preserves 151 cited allocations. A guide can use the same ranks for different activities. These counts describe source entries and include overlap.

| Class | Entries | Class | Entries | Class | Entries |
| --- | ---: | --- | ---: | --- | ---: |
| Druid | 26 | Hunter | 10 | Mage | 14 |
| Paladin | 18 | Priest | 12 | Rogue | 13 |
| Shaman | 16 | Warlock | 24 | Warrior | 18 |

The selected numbers came from the calculator allocations embedded on those pages. The [Enhancement Shaman guide](https://www.wowhead.com/forever/guide/classes/shaman/enhancement/talent-builds-pve-dps) supplies a 17/33/1 PvE allocation and a 17/31/3 dungeon allocation. The [leveling page](https://www.wowhead.com/forever/guide/classes/shaman/enhancement/dps-leveling-tips) supplies 17/26/8. Each entry links to its own source.

Of the 151 entries, 147 specify 51 points. The [Balance talent](https://www.wowhead.com/forever/guide/classes/druid/balance/talent-builds-pve-dps) and [Balance leveling](https://www.wowhead.com/forever/guide/classes/druid/balance/dps-leveling-tips) cores specify 44 points. The [Holy Paladin](https://www.wowhead.com/forever/guide/classes/paladin/holy/healer-leveling-tips) and [Affliction Warlock](https://www.wowhead.com/forever/guide/classes/warlock/affliction/dps-leveling-tips) leveling cores specify 31 each. The preview leaves the remaining points open.

The independent [WoW Forever Builds](https://wowforeverbuilds.com/) provider retains all 140 published point orders and the MIT attribution in the addon. ToonKit generates its own order for Wowhead final ranks by completing the most heavily allocated tree first, progressing through each tier in calculator position order. This is a deterministic preview. It makes no claim about the best sequence to level with. Source, guide identifier, address and order provenance stay with saved previews.

## Reproducing the import

The reviewed input is `.sources/content/toonkit-talent-notes/1.87/forever.json`. Keys under guides are paths relative to `https://www.wowhead.com/forever/`. Each tuple holds the activity, layout and numeric ranks grouped by tree. Prerequisites use one-based tree, child and parent indices. The input retains the factual relationships only. No article text, page markup, artwork, calculator code or publisher leveling sequence is distributed.

The source calculator used layouts `vgakgd`, `vkndmh` and `v2`. The review checked occupied positions against the Forever calculator's current and historical talent layouts, using its layout hints where necessary. The generator reuses the MIT reference tree indexes. Current Balance has Starlight Wrath, Moon and Stars, a two-rank Improved Starfire and Dreamstate. Earlier layouts keep their original names and caps. Each source projection must still match the live character by tree identity, talent name, tier and cap before it can be saved.

Run `node tools/Import-WowheadTalents.cjs --check` to verify the reviewed digest, all class and role mappings, rank limits, tier spending, 72 prerequisite relationships and the generated file. Omit `--check` to regenerate after reviewing a changed source and pin. Keep the independent MIT reference import in `tools/Import-TalentGuides.cjs`. Refresh the inventory and source manifest whenever either input changes.

## Live data and acceptance

The local Forever API declarations in `.reference/types/WowForeverAPI.lua` identify TraitNodeInfo, TraitGroupDisplayInfo, TreeCurrencyInfo and the C_Traits calls used here. Purchased ranks take priority, including zero. Active ranks and explicit bonus ranks appear separately. Missing purchase counts with a reported bonus leave learned progress unconfirmed. A single committed currency is cross-checked when its spent and remaining values add up to the level budget. Staged edits, conflicting counts, unavailable nodes and failed reads suspend automatic recommendations until a valid refresh. Manual gear profiles remain independent.

The diagnostic entry for the open guide includes the expected budget, observed purchases, bonus count, fallback count and reported currencies. Layout changes archive existing plans and drafts. Returning to the identical native graph restores the previous edits. Successful reads, pending configurations and resets invalidate specialization-dependent gear results.

`tests/wowhead.lua` checks all compiled allocations and selector paths with the loaded addon, then exercises a Shaman fixture with missing art, renamed groups, bonus ranks, out-of-order legal purchases, partial reads, source mismatches, resets and plan recovery. `tests/talents.lua` covers the independent original provider. `tests/equipment.lua` covers automatic and manual gear profiles. These are offline checks. Live Forever ranks, localized names, icon loading, the currency layout and actual purchase gates still need confirmation in the running client.
