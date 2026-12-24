# ToonKit 1.89 local review

The base is e0a0892. This review keeps the Forever 1.88 source pins and uses no new art or data provider. The local game installation and personal settings remain separate from the review build.

| Feature and owner | Reported failure | Change and offline evidence | Live dependency |
| --- | --- | --- | --- |
| Journal navigation, Main and Integration | Two unwanted pages | Removed Farming and Auctions from navigation, startup choices and help. Equipment retains tracked, completed and removed targets plus dungeon filters. Bag tools and `/tk ah` retain price lookup, shopping and watchlists. The layout regression exercises eight tabs across 45 viewport and scale combinations. | Confirm the preferred UI scale and fonts. |
| Journal scrolling, Connected | Wheel over rows and item controls did nothing | Forwarded wheel input to each pane and added draggable scrollbars. The tests use actual selection and scroll callbacks, including item redraws. | Native hit testing and scrollbar movement. |
| Dungeon views, DungeonSimple and DungeonModel | Flat map preference and missing vertex support hid the models | Map & 3D offers a surveyed blueprint with a projected line renderer on clients without texture deformation. A one-time preview preserves an existing flat preference. Right-drag changes the view. Both renderers were exercised on the 73 surveyed floors. | Confirm texture and line rendering, camera controls and frame time. Build 71427 geometry is a reference on 71542. |
| Rotating minimap, DiscoveryPins | Pins lagged turns by up to a full 350 ms update | Reproject nearby pins, directional arrows and walking trail together on rotation. The original slower update owns observations. Tested movement, cardinal headings, hidden frames, native overrides and delayed map dimensions. | Confirm alignment during turns and zoom in the client. |
| Journey, JourneyView and QuestWorkspace | Duplicate notes and missing acquisition sources | Deduplicate rendered notes per surface. Match native unfinished objectives to guide items, including multi-NPC sources. Checked Westfall Stew, fishing, changed order and ambiguous matches. No completion or waypoint inference. | Guide coverage, localized names and readable objective data. |
| Talents, TalentLibrary and NativeTalents | Missing artwork turned a tree into a list | Display three positional trees with dependency lines, ranks and native icons. Keep individual labels while artwork loads and an optional Names view. All nine classes were exercised with incomplete client responses. | Native spell textures and complete trait data. |
| Auction hover, Market and AuctionSnapshot | Saved prices disappeared after build changes and most items had no search | A visit to the AH requests a read-only snapshot by default. Prices are scoped by realm and faction. Equipment requires matching link data. Matching earlier observations are marked as history. Only full, fresh, comparable searches can establish shopping costs. Tests cover batching, opt-out, interruption, old builds, suffixes, empty results and timeouts. | The auctioneer must answer. Open it outside combat and wait for the saved count. Use `/tk diagnostics` to check the count and age. |

## Coverage

The combined dungeon and raid atlas has 93 mapped floors. Of those, 73 have measured relief and 72 have structural edges. The dungeon journal has at least one surveyed floor for 23 of 28 dungeons. Blackfathom Deeps has two of three floors and City of Dalaran has one of two. The Drowned City, Krol'dok Stronghold, Alcaz Prison, Blackmaw Hold and Shaper's Terrace lack usable geometry. Unsurveyed floors retain their available maps and landmarks. Additional surveys require accessible, verified floor and structure data.

Journey defaults to bundled Polestar Forever 0.4.4.2. Solo speedrun uses its separate solo routes. Choosing a provider in Browse guides leaves the current route alone until the player follows a guide. ToonKit circuits, the live quest log and dungeon detours remain available.

## Verification

Run the checks in [feature preservation](FEATURE-PRESERVATION.md) with Python 3.12, lupa 2.8, Node and PowerShell 7. Run `python -B tools/Audit-Features.py --check` with the full local Git history. For the review pair use `./tools/Package-Review.ps1 -Destination ../QA/review-1.89`. Run `tests/package.py` and `tests/rebuild.py` against the runtime ZIP with the source ZIP and checksums alongside. Use a short checkout path on Windows so all pinned source paths can be extracted.

The staged checkout and extracted runtime each passed 40 Lua 5.1 scripts. The [provider ledger](audit/providers-189.csv) covers all 1,331 pinned inputs. These checks use simulated client responses. Live data, textures, protected UI behavior and frame rate require in-game acceptance.
