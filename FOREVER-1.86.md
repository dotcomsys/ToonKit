# ToonKit 1.86 review build for WoW Forever

Based on [1.85 at dff3f8c](https://github.com/dotcomsys/ToonKit/commit/dff3f8cd3e450ea7293cff261d6a9ca4ebad917a) for interface 16001. The checked dungeon geometry targets Forever 1.60.1 build 71427. This is an offline review build. Live gameplay and visual acceptance remain open.

## What the 1.85 push actually changed

1.85 restored material lookup and added class-specific preparation. Comparing the push to its parent shows the talent library, native talent reader, Hall directions, route model and terrain survey stayed the same. The dungeon UI changed to show preparation information. That left the wrong turn in place.

| Player action | 1.85 behavior | 1.86 behavior |
| --- | --- | --- |
| Open Talents as a Shaman | All nine class buttons appear. A stored selection can show another class. | The character supplies the class. Shaman shows Elemental, Enhancement and Restoration. All 140 orders remain available across the corresponding characters. |
| Read a guide | Missing art can leave a tree full of initials. | Affected trees list full names and ranks with available icons. Trees with complete art retain their graphical layout. Source labels reveal a copyable address. |
| Compare learned points | The reader selects the largest of several rank values. | Purchased ranks take priority, including zero. Duplicate nodes count once. A count above the level budget pauses spending advice and flags the mismatch. |
| Follow the path to Faldrim | The route leaves the gallery at the first opening on the right. | Pass **Skip 1** and use **Use 2**. Follow the written directions during the unmeasured stretch. Guidance resumes on the west aisle. The return to the attendant has its own recording. |
| Use the top navigation | Individual tabs can wrap and grow taller independently. | Tab widths follow measured text and icons. All share a height. A second row is used when needed. |

## Why the data can look wrong

The [talent importer](https://github.com/dotcomsys/ToonKit/blob/dff3f8cd3e450ea7293cff261d6a9ca4ebad917a/tools/Import-TalentGuides.cjs) reads WoW Forever Builds at revision 48fc3f91610e26c94ffa8fceface176f7d332830. Wowhead Forever supplies separate references and selected editorial notes. The point orders have not been verified against each Wowhead guide. No replacement Classic talent tables or dungeon coordinates were added.

The character screenshot shows 30 learned points at level 34. ToonKit budgets 25. A mock with 25 purchases and five effective bonus ranks reproduced this discrepancy. The actual character's raw fields were unavailable. A group label difference can also hide a whole tree. The new matcher accepts a unique normalized label or a unique majority of matching talent names, tiers and rank caps with at least three matches. Each talent still needs its own unambiguous match. A simulated Elemental Combat label now resolves Concussion at point 35. This does not establish the precise cause on Phobia Brimstone.

## Hall of Thanes evidence boundary

The player specified the second set of doors between the entrance and Faldrim. I interpreted that as the second pair on the west gallery, portals 5 and 8. The previous turn used 4 and 7. The [survey](https://github.com/dotcomsys/ToonKit/blob/dff3f8cd3e450ea7293cff261d6a9ca4ebad917a/audit/hall-71427.json) places the lower frames around north 26.42 and 81.75 at west 58.79. It records doorway locations. It does not prove the complete path between landings.

The runtime replaces the first branch before map rendering and crossing registration. The original survey remains reproducible. The manual crossing now covers a longer stretch from the gallery at (26, 73) to the reviewed aisle at (58, 15). A continuous, build-matched walk must pass both second-door landmarks in order at the right elevations. The opposite direction needs its own walk. Existing saved walks are preserved. Old first-door recordings cannot fill this gap.

This patch changes door selection, map markers and handoff behavior. It leaves the underlying terrain mesh and the remaining 286 unverified survey markers in place. The Hall still has three unmeasured crossings. The central entrance stays closed and Plunder still gates the north bridge.

## Checks and remaining acceptance

- All 19 Lua 5.1 scripts passed on the 1.85 baseline and again on the patched checkout and extracted review add-on. The checks include 3D and overhead map mocks, wrong-door rejection, separate return capture, tab layout and the nine character classes.
- Coverage checks retained all 545 material entries, 7,372 recipe links, eight profession guides and 204 class preparation tips. Those include 25 Shaman tips for 11 instances and 23 bosses.
- All 1,329 pinned inputs matched. The distribution checks validated the paired archives and their exclusion list. Hash matches establish source integrity. They cannot verify gameplay or every recommendation.
- In the Forever client, compare purchased ranks with the native pane, inspect the Elemental art and next point, and check Professions at the normal UI scale. In the Hall, confirm the second right-hand doorway on the way to Faldrim, west-aisle rejoin and optional return. These checks require the game.

## Using the files

For play, extract the five folders in ToonKit-1.86.zip into the Forever AddOns directory. Keep ToonKit-1.86-Source.zip alongside it as the matching source. Keep existing SavedVariables.

For development, the patch contains the source edits, regression checks and documentation against dff3f8c. With ToonKit-1.86.patch in the parent directory, run the following from the 1.85 repository root.

    git -c core.whitespace=cr-at-eol apply --check ../ToonKit-1.86.patch
    git -c core.whitespace=cr-at-eol apply ../ToonKit-1.86.patch

No client installation, commit, push or publication was performed.
