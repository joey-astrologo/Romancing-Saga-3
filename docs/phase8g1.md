# Enhanced 2.0 · Phantom Dungeon art review

[Roadmap](phase8-roadmap.md) · [Room registry and story](phase8-content.md#complete-registered-route) · [Memory and timing](phase8-resources.md#working-memory-video-and-timing)

**8G1a, 8G1b and the [8G1b2 memory revision](phase8g1b2.md) are complete offline. The artwork passed visual review.** All 27 registered rooms have a source reconstruction, a conversion within five field graphics pages, navigation data and a decoded comparison. Twenty floors also have a second conversion sharing four pages. The artwork and movement grid can keep their original coordinates, including the ten 128×96 rooms. The later [8G1c lab](phase8g1c.md) measures isolated rooms in Mesen. Enhanced 1.0, v5 saves and the two original editions are unchanged.

## Review the art

Open `build/phase8/maze-preview/index.html` locally. It reads relative files without a server. It opens on the revised **Woodland**. Check **Dining room** with **Apply depth** on and off. Turn off **Compare with first pass** for the remaster reference. The [revision guide](phase8g1b2.md) covers all five memories. For the previous controls choose **Hub**, **First floor**, **Eleventh floor** and **Fifth floor**. Select **Entire room** and click a landmark in either picture to center both views. Hover for the original cell coordinates. **Recenter** restores the starting view. For the original comparisons the left side uses a staged remaster still. The right side uses the decoded SFC export, with a palette-only control to isolate tile reduction. The two sides use the same Julian for scale in the six selected rooms.

* **Terrain** shows the static ground estimate. Green marks components reachable from recorded arrivals, slate other candidate ground, red walls and orange directional flags. Clear edges can fall outside the test region. Dark art alone says nothing about passability.
* **Events** outlines raw event cells in gold, with thicker lines for numbered events. **Exits & arrivals** shows blue squares for direct exits, blue diamonds for linked destinations, gold circles for scripted arrivals, gold squares for travel scripts and purple circles for memory actors. The checkbox sits above both pictures and opens the whole room. Select a coordinate to center both views. For a memory, **Show return** takes you to the receiving floor. Offstage arrivals appear at their true coordinates in a striped margin. Select one to reopen the entire diagram. See the [Bridge sequence](phase8g1b2.md#why-bridge-has-no-walking-exit) and [route audit](phase8g1b2.md#route-audit). **Other records** adds dashed markers for unbound destinations and the three bridge jump records. Hover for coordinates and sources. See [how to read the memory scenes](phase8g1b2.md#scene-positions). The original `exits.png` files retain the combined raw overlay for comparisons. **Actors** shows initial placements. Overlapping and offstage records are in the room data.
* **Tile substitutions** marks where the selected page budget changed the RGB555 result. Brighter orange means more local error. It excludes palette loss and differences from lighting or animation. Compare both page choices along the same door and torch edges.

The six original hand-framed pairs also work without JavaScript. Under the viewer directory open `<room>/comparison.png` for a whole-room pair at the same scale or `<room>/viewport.png` for two 256×224 crops with a four-pixel separator. The left panels are downsampled from `scene.png`. Each room has full-size `original.png` (bare art), `scene.png` (staged), `unlimited.png` (palette only), `sfc.png` (room pages) and, where applicable, `shared.png`. The exact crops are `source-view.png` and `sfc-view.png`. Those first-pass pairs draw a flat scale figure. Each memory also has a separate `revised/` comparison with static depth where supported.

## Reproduce

Run from the repository root. The optional Python environment used here was Python 3.9.6, NumPy 2.0.2 and Pillow 11.3.0. Use an isolated environment with these versions for comparisons. The existing build targets do not import these readers.

```sh
umask 077
make test-phase8g1
make match english
make phase8g1
```

The first command after setting permissions runs 28 synthetic tests without private files. The last runs those tests, `python3 -B -m research.maze` and a fresh-process `python3 -B -m research.maze.verify`. Repeat just the last Python command to audit existing exports. The optional [reader](../research/maze/__main__.py) verifies all six [pinned inputs](../research/__init__.py) by SHA-256. These are the rebuilt Japanese and English images, `private/remaster/StreamingAssets/data.idx` and `data.bin`, `private/remaster/Managed/Assembly-CSharp.dll` and `private/reference/work/rs3.sqlite`. Database access is immutable and read-only. The DLL supplies a constant table and is never executed. The [managed-code reader](../research/managed.py) explains the method IDs below. Its discovery dependencies are unnecessary for conversion.

All generated data stays in the ignored viewer directory. Keep the entire directory, inputs, corrections and captures private. No public build, patch, test fixture or release depends on these files. Use the [room list](phase8-content.md#complete-registered-route) to identify all 22 route rooms and five memory stages. The exact per-room inventory is in `inventory.json` and each `<room>/room.json`. Look there for grid and art dimensions, signed offset and both bounds, layer order, priorities, mask histograms, pages, objects, trigger ordinals, scripts, exits, arrival sources, actors, coverage and byte counts. `effects.json` lists placement and child models, material hints, texture sizes and animation chunks.

## 8G1a · Reader evidence

### Artwork and depth

The [archive reader](../research/floors.py) resolves ASCII names by CRC32 against the bounded directory. The [map readers](../research/maze/source.py) follow `BgMap.LoadSync` 5641, `Load` 5653/5660, `ReadFloorList` 5694 and `MapInfo` 6789/6793. Each map has a bounded `map/<name>.bg` and `.atr`. A four-byte tag and little-endian length precede each body. Length includes padding to the next 16-byte chunk boundary. These files end in four zero bytes. The field model files use eight.

* `MHDR` gives the canvas, 36×36 chip size, opacity atlas dimensions, texture count, layer count, chip count, color page count, nominal 2,048-pixel side and mask count. Each chip covers 2×2 movement cells. `MLAY` describes a count, origin, extent and signed 16-bit indices. −1 is a hole, 0 is opaque here and positive values select opacity chips. `MLAN` supplies names in file order.
* `load_color_texture` 5716 and the polygon readers 5733/5734 use position to select color. The 39 nominal `_0.jpg` and `_1.jpg` pages are PNGs, 37 RGBA and two indexed. Used pixels are opaque. Invert their vertical orientation and advance horizontally by 56 whole chips (2,016 pixels). For in12 the 2,592×1,872 canvas uses 2,016 + 576 columns. Taking all 2,048 would displace the seam.
* `_00.png` is a GIF89a opacity atlas with an identity grayscale palette. Read 36-pixel chips from the top, following `Image.InitFromGIF` 6647. A bounded LZW reader and Pillow agree on every byte of 26 atlases. **in17** lacks an end code after 16,330 of 16,384 decoded bytes. Only this exact digest is allowed. All six referenced chips lie in the first 72 rows. The missing 54 bytes remain unavailable. No pixels are guessed or globally tolerated as truncated.
* `init_layer` 5638, `MakePolygon` 5733, `MakeBG3Polygon` 5734 and `Draw` 5668 distinguish 91 layer records. The base `bg1` is opaque at 2600. `bg3` starts at 2602 with `MBG3` depth flags (255 at holes), and `bg2` uses 2800. A `.fld` entry uses an object layer in place of the placeholder raster and increments the running priority by two. Keep the per-room order. The rasters reuse the same color by position, so the bare still needs one color plane. Actor occlusion still needs the masks and depth tests. Preserve `bg2.png`, `bg3.png` and `bg3.flags` where present. The remaster labels do not prescribe SFC hardware layers.
* `MDOR` locates 18 independent common sprites, including two town doors on ev3. The 16 standard doors give an independent alignment check. At each terrain-6 numbered event, the top center of the projected 18-pixel cell lies exactly 27 pixels right and 72 down from the door origin.

### Animation and light

The 28 field object layers account for 163 placements. `FldObject.LoadEx` 6336 associates the 80-byte `FMAP` records and trailing tables with model names through `FMDL` offsets into `FNAM`. `init_fld` 6309 and `GsModel.ModelInit` 6556 lead to the child models, geometry and six textures under `fld/tex`. There are 152 purple torch placements, six seal lights, four orange fires and one hearth. The latter five are on ev2. The static pictures already contain pools of light and extensive darkness between landmarks.

The [staging code](../research/maze/review.py) projects the model X and Z from canvas center at (+36, −36) pixels per unit. It adds a representative purple flame and approximate glow, plus closed doors when present. These are review choices. Model transforms, additive material names and sequence/motion chunks such as `FSEQ`, `FSQD`, `FPMV` and `FEMV` are inventoried. Playback, blending, particles, orange fire, moving seal light, live door states, actor depth and any player-relative lighting still need runtime comparison. No complete rendered Unity frame was used as a reference.

### Movement and events

[Navigation](../research/maze/navigation.py) reads twelve signed words from `ATHD` via `LoadAttr` 5643. Width, height, offsets and two rectangles are independent of the art dimensions. The first A = width × height words of `ATEV` and `ATCO` are row-major events and terrain. Keep both complete little-endian grids as `events.u16` and `terrain.u16`. `grid.png` covers the entire movement space. The image overlays use the signed offset. For a logical point (x, y), the top left on the artwork is **(x + dx, y + dy) × 18** or **× 8** on the SFC preview. This follows `SetPosEx` 5662, `DrawAttr` 5664 and `Field.SetDrawPos` 6120. The [SFC field code](../src/code/map_objects.asm) also shifts a grid axis three bits for pixel position. Apply the offset to presentation only.

* `GetAttr` 5649 supports wrapping. `get_attr` 5648 indexes 256 words of 32 bits and combines dynamic object flags. `BgMap..cctor` 5717 initializes the table from token 04003771 at PE file offset 347EF0 hex. The reader checks its 1,024 bytes independently. Terrain 0 yields zero, 1 yields 80 hex, 6 yields 80000 hex at doors, 30 and 31 yield E0 and F0 hex.
* `Field.can_move` 6118 uses ground rejection tests including `(v & 0xE0) == 0xE0` and `(v & 0x840000) == 0x40000`. The low nibble can restrict directions. `x1_y1_check` 6115 has conditional edge handling, including a top adjustment of four. Our four-neighbor flood starts from recorded incoming destinations inside the strict outer bounds. It omits wrapping, exact-edge exceptions, directional transitions, actor blocking, scripted state, elevation and special movement. Green is a consistency check, **never proof of a playable path**.
* `GetEventAttr` 5644 suppresses row zero and bit 15, then returns the low byte. `GetEventID` 5645 counts preceding bit-3 cells in row order even when disabled. Of 603 nonzero cells, 287 have value 8 and one has 136. The remaining 315 have values 64, 128 or 192. `Field.CharaMoveEnd` 6100 and the jump reader associate opcode 10 hex with a local exit slot. Opcode 0C hex can invoke script logic. Preserve all unbound exit records and raw values.
* On the 22 route maps, all 285 ordinals align with actions. The 184 initial actors and 285 numbered cells are on art and within the combined 63,559 connected cells. No connected cell projects outside the picture. Of 51 exit records, 37 are directly referenced and 14 need separate treatment. Standard doors on in9 and in14 use slot 1, the other 14 use slot 0.
* There are 49 incoming registry destinations and 23 literal database `mapJump` requests for the route. **71 of 72** pass the static ground test. Hub slot 0 targets in2 (25,69), terrain 31. Script L19692 uses (26,69), terrain 0. Both records survive and both have regression checks. Test the actual script path before enabling the first destination. Searching literal commands includes potential test calls and misses indirect ones.
* The five memory maps have 25 initial actors (20 on art), 29 exits and only three numbered cells, all on ev4, against 28 action records. Of 26 incoming requests (22 script), 15 project onto the picture and two enter the static component. None of the three numbered cells are in that component. Preserve signed actor positions, inherited data, staging and unused actions. Validate each scene by script and camera sequence before assigning a spawn.

## 8G1b · Conversion and editing

Across 286,656 positions in the bare canvases, **22,070 distinct 18×18 RGB cells** survive exact comparison before staging, resampling or flips. This is enough repetition to start with automated conversion. The output catalogs contain separate motifs where neighbors affect the filtered result.

[Reference extraction](../research/maze/native.py) uses stock field 873 to sample the five-page set at F9:A800, page directory F9:AD00, palette selection FC:F400 and field colors EC:A400. Its 640 raw index tiles include 593 distinct patterns before flips. `reference-indices.png` shows indices without assuming bindings. `reference-palette.png` shows the seven rows. The weighted channel level (2R + 3G + B) / 6 at percentiles 5, 50 and 95, excluding transparent slots, is 0 / 53 / 191. Hub rows give 16 / 88 / 203 and the shared floors give 24 / 98 / 195. These measure the palette swatches. Perceived scene brightness also depends on how they are used. Julian's forward pose uses the field layout, three columns of tiles and a foot row with his native actor palette. The 24×32 marker has a roughly 16×30 visible silhouette.

The [converter](../research/maze/palette.py) downsamples 18 pixels to eight with Lanczos, applies mild sharpening and opens shadows above the flat dark fill. Each distinct motif contributes once to row training. It groups by color statistics and refines weighted RGB555 colors and assignments. Each tile uses one of seven rows with index zero reserved, up to 105 opaque entries. A shared catalog covers in2–in21. The hub, summit and five memories have separate catalogs. Reuse identical index patterns and horizontal or vertical mirrors across palettes. If the result exceeds 640 tiles, keep manual corrections and dominant flat fills, then choose representatives by squared RGB555 distance. The optional second strategy fixes 512 shared characters and permits up to 128 local ones per floor.

| Room | Raw distinct cells | Exact tiles after palette and flips | Export tiles | Reused positions | Rows used | Changed cells | Packed bytes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| in1 · hub | 978 | 948 | 625 | 5,423 | 7 | 404 | 24,422 |
| in2 · floor 1 | 782 | 645 | 637 | 7,683 | 6 | 11 | 21,311 |
| in6 · floor 5 | 1,431 | 1,187 | 639 | 11,009 | 7 | 603 | 25,086 |
| in12 · floor 11 | 1,011 | 803 | 637 | 14,339 | 6 | 243 | 23,930 |
| ev2 · dining room | 644 | 641 | 640 | 2,000 | 7 | 1 | 22,820 |
| ev5 · woodland | 2,158 | 2,159 | 640 | 1,520 | 7 | 1,519 | 28,683 |

Changed cells compare against the palette-only image, including every repeated occurrence. Room-wide RGB root mean square error is 0.26 on in12 with room pages and 1.68 with shared pages (942 changed cells). Dark margins lower these averages. Inspect crops before accepting a budget. The dining room retains the table, windows and shelving. The hub needs attention at crystal facets and the seal. Check shadow steps, torch halos and door trim on the shared floors. **First-pass recommendation** was to prioritize hand work on ev5 (15.71 RMS), then ev3, ev4 and ev1. Grass and path textures visibly repeat in square blocks. Redesign small families of edge and transition tiles around the existing silhouettes. No evidence yet supports redrawing every room or moving any landmark.

### Persistent local corrections

1. Pick a cell from the viewer. Add its room offset to obtain art column and row. Look up `motifs.json` by row then column. The ID includes the catalog, source patch and filtered neighborhood. Shared IDs affect every occurrence.
2. In the ignored `private/maze/edits.json` start with `{"tiles": {}, "palettes": {}}`. Copy only the selected ID and its complete object from `<catalog>-tiles.json` into `tiles`. Edit `bank` (1–7) and `rows` (eight strings of eight uppercase hexadecimal digits 1–F). Index zero is reserved for transparency.
3. To change colors, copy the desired numbered row from `<catalog>-palettes.json` into `palettes` under that catalog, for example `palettes.depths.3`. Supply 16 RGB triplets with integer components 0–31 and keep entry zero black. This recolors every user of that row. Row edits apply after training so index assignments stay stable.
4. Rerun `make phase8g1`. It reads corrections without modifying the file and regenerates the build directory. A stale ID or invalid edit fails. Too many required local patterns can disable the shared alternative. Check `room.json` for the reason. Baseline counts above use zero overrides.

## Resource measurements

The [exporter](../research/maze/native.py) writes planar `tiles.chr`, RGB555 `colors.pal` and little-endian `plane.map`. The map stores local tile numbers, row and flips. `pages.rle` contains native four-lane streams padded to full 128-tile pages. `plane.layout` uses a 32-cell-aligned fill and literal changes in the [field program format](../tools/resources/layouts.py). Both header fill and command literals carry the 0x100 bias after the [native reader correction](phase8g1c.md#frame-and-transfer-checks). Tiles 512 and above need one-cell compact rectangles to avoid opcode ambiguity. No stamp dictionary or copy optimization was used.

| Static storage case | Graphics | Layouts | Colors | Combined |
| --- | ---: | ---: | ---: | ---: |
| 27 rooms independently | 530,491 | 126,337 | 6,048 | 662,876 B |
| 20 floors sharing four pages | 16,864 common + 83,271 local | 81,272 | 224 | 181,631 B |
| Other seven rooms | 139,413 | 39,395 | 1,568 | 180,376 B |
| Shared floors plus seven independent rooms | 239,548 | 120,667 | 1,792 | **362,007 B** |

For the shared trial, concatenate `common.rle` once with each room's `fifth.rle` for decoding and use its `shared.layout`. Keeping four pages resident across compatible transitions is a separate runtime question. The primary exports reuse 269,494 positions inside rooms and yield 11,544 distinct encoded characters across rooms. A page budget counts distinct slots, including any unused shared patterns.

**353.5 KiB is an art estimate only.** It includes the stills and full-canvas programs. It excludes pointers, directories, alignment between resources, runtime masks and animation, margin records for alternate layouts, navigation, encounters, actors, events, text, state and code. Do not add the old geometry estimate wholesale to this total. The [earlier screen](phase8-resources.md) of 409.6 KiB in spans of at least 1 KiB predates the Enhanced allocations. No cartridge fit is proven. First test common wall and torch stamps, rectangular copies and shared memory-scene sets. Reconcile bytes with the current owner ledger before any placement.

* **VRAM and upload.** Five pages occupy 20,480 bytes, a single local page 4,096. Seven CGRAM rows cost 224 bytes. A 32×32 tilemap screen needs 2,048 bytes. These use existing field capacities in the model. A full upload needs a load transition. Even 4,096 plus the earlier sampled 3,072-byte peak exceeds the rough 6,123-byte gross NTSC blank allowance. Measure forced blank or queue across multiple frames. No extra visible-frame transfer, OAM space, DMA channel or stable page residency is assumed.
* **WRAM.** The [allocator](../src/code/map_objects.asm) suggests 2.5A for grids plus 2A per full plane. A 128×96 grid needs 55,296 bytes with one plane or 79,872 with two. The latter exceeds bank 7F by 14,336 bytes. Even in12's single 144×104 artwork plane rounded to 160×128 plus the original grids would cost 71,680.
* **Keep the grid.** In12 has offset (12,14). Rebasing the static plane to 128×96 leaves zero non-fill words beyond these bounds. Use `grid.layout` with signed `margins.json` exceptions for other rooms (32 words on in2, five on in6). Reconstruct and compare the entire art plane before accepting the transformation. Keep all movement cells, actors, camera bounds, exits and script coordinates. Store off-grid words with signed offsets for camera-edge draws. Never clamp or silently drop an offstage record.
* **Small overlays.** In12 has 107 cells with foreground mask coverage in an 11×10 box. A 32×32 local plane would bring the estimate to 57,344 bytes, leaving 8,192 before other users. Transparent tile variants would cost extra. In16 and in21 span 11×83 despite only 120 active cells. Try separated patches there. In1 spans 84×72 and ev2 covers most of its art. Derive actual occluding regions before deciding which need a priority bit, transparent detail or a second plane. No geometric split is justified yet.

## Fast in-game testing

**Available for three private starts in [8G1d](phase8g1d.md#play-locally).** Use `make maze-playtest SCENARIO=hub` with `hub`, `floor1` or `floor11`. Each run creates a separate session with a ready Continue slot. The design below also covers future story scenarios. No release cartridge accepts these trial room IDs.

1. **Isolate the session.** Create a unique ignored `build/phase8/playtest/<run>/` with a unique ROM basename, corresponding battery-save basename and isolated emulator home, saves and states. Verify the configured save location before launching. Never search an emulator's ordinary save directories, read player media, overwrite an existing file or accept an arbitrary output path. Use a frozen generated seed and give the emulator a separate writable copy. Record the scenario, build digest, seed digest, expected room, cell, facing, party, flags, inventory, slot and page generation alongside it.
2. **Generate valid media.** Start from erased 32 KiB using [media.start or fixture](../enhanced/tests/media.py). Follow [safety.late](../enhanced/tests/safety.py) and [retro.play](../enhanced/tests/retro.py) to apply scenario-specific edits to disposable WRAM at a verified safe point. Prefer controller input and the game's actual save writer. If a packed fixture is needed, use `packet`, `seal` and `replace` with regenerated core checksums and validated flags. Resolve symbolic room keys to the approved SFC directory. Remaster IDs are research identifiers.
3. **Verify before handing over.** Use [journal.select and check_page](../enhanced/tests/journal.py), `inspect` and `only`. Verify the uniform first 8 KiB, three independent slot pairs of 4,096-byte pages, slot and side, RS3N v5, generation and inverse, core checksums, roster, inventory, profiles, reserved zeros at F74–FF9, CRC32 over 4,090 bytes and the 5A A5 commit. Reject unsupported schemas, ambiguous generations or invalid destinations. Keep v5 intact. Any new persistent flag ownership needs its own compatibility review.
4. **Cold boot every case.** Generalize `cold`'s opening-only assertions to check the expected loaded room, place, coordinates, controls and SRAM stability. Test a step, menu, return, save to a second slot and fresh reload. Check only the intended generation changes. Keep a normal save/load control and a known v5 NG+ donor. Fail closed if a destination is offstage, unregistered, blocked or mid-script.
5. **Fallback for unsavable states.** For an early renderer or a scene needing transient state, use a one-shot emulator script on the isolated test copy to request a normal transition from a safe field. Stop it before returning control. Use a developer-only selector only if necessary, outside the release manifest. Require the normal link and BPS to match the same revision built without the harness. No release button chord, secret menu, journal marker or required source slot.

| Scenario family | Starting point and acceptance |
| --- | --- |
| Normal reveal | Prepare before and after Muse's dream in Lance. Walk to Anna, test the missing topic before eligibility and the actual conversation, world-map reveal, entry, exit and re-entry after it. Keep an unassisted progression control independent of injected flags. |
| Hub and checkpoints | Start just before the Sphinx choice and on return. Check refusal, win, loss and repeat visits. Candidate scripted arrivals are in2 (26,69), in7 (9,69), in12 (7,79), in17 (108,22) and in22 (32,60). Validate actual checkpoint selection separately from direct jumps. |
| Boundaries and scenes | Start before in11's L19921 gate check with zero through four gates. Test the Boy detour, blocked resume, party and protagonist differences, seen versus complete, leaving and returning. Enter memories through their parent event. |
| Encounters and rewards | Stand one action before each fight or grant. Exercise defeat, retry, normal bag, full bag, storage overflow, alternate branches, repeat interaction, reload, revisit and another NG+ cycle. Compare inventory and flags before and after. |

Preserve the remaster's story sequence, dialogue alternatives and party-specific scenes for the playable phases. Keep repeat-reward cases explicit, including eligible rewards on a later clear and the difference between a repeat and an accidental double grant from alternate branches. Check [the route evidence](phase8-content.md#state-and-revisit-requirements) before encoding any reward policy.

## Verification and stopping point

The [synthetic suite](../research/maze/test_maze.py) covers malformed extents, padding, IDs, doors, GIF codes, disabled entries, wrap exclusion, map bias, signed margins, all flips, bad palettes and edit persistence. [Cold verification](../research/maze/verify.py) slices raw grids independently, compares every used color page pixel and seam, checks numbered event order and the arrival exception, reconstructs the art from the rebased grid, and separately interprets the emitted layout commands and expanded bitplanes. The lane codec is shared with Phase 5. All 47 rendered images match their packed reconstructions pixel for pixel. This proves the offline round trip only.

At 8G1b two consecutive runs with no edits reproduced all 765 local output files byte for byte. Both counted 246,784 attribute cells, 209 actor records, 80 exits, 603 nonzero event cells, 288 numbered events, 91 layers, 39 color pages, 18 doors and 163 effect placements. The six crop pairs were inspected directly. A simulated DOM exercised 162 viewer combinations and their relative links. Live browser layout remains unchecked.

Recheck the existing builds from the project root with the clean Japanese input. Set the path explicitly for the standalone integration process.

```sh
export ROM="$PWD/private/roms/rs3-jp-v1.1.sfc"
make test test-phase8 docs-check
make english enhanced english-check enhanced-check
python3 -B -m enhanced.tests.integration
```

The three ROM and two BPS digests matched their pre-study values. Independent BPS application returned the expected English and Enhanced images. The feature-off link still matches English. No emulator save was opened.

### Proposed 8G1c after review

The [completed experiment](phase8g1c.md) records the outcome of the following plan.

Start with a disposable native **in12** render and a hub control. Use the actual field reader, single rebased layer and shared pages. Compare a fixed camera against decoded tiles first. Then exercise a small separate door mask and sprite priority in front of and behind the doorway. Retain original logical coordinates throughout. Include approaches from all directions, the 2,016-pixel source seam, outermost rows, dark paths and a return to the hub with no stale graphics.

**Camera coverage before trimming.** Keep the approved full art as a reference. For each room, derive the union of every possible 256×224 viewport, including camera offsets, edge clamps, sub-tile scrolling, transitions, scripted pans and any shake. Include every layer and any margin the renderer reads ahead. A blocked cell can still be visible from the path beside it. Sampled playthroughs can disprove a proposed cut, but cannot prove a region invisible. Leave uncertain areas intact.

When those bounds prove an area is never needed, omit its graphics from the native export only. Keep logical coordinates, events and collision intact. Compare the optimized viewports against the full reference at the extremes and along every scripted camera path. Measure net packed bytes and tile savings after shared patterns and layout overhead.

Trace bank 7F high-water marks, pointer bounds, aliases, OAM, DMA finish positions, scroll updates, palette writes and frame time in Mesen. Inspect a normal field before and after, menu and battle return, and a matching no-feature control. Verify the two in2 arrivals through the actual transition once scripts are available. Revisit stamp compression and edge rendering before considering any room split. Require a measured native result before integrating playable rooms, persistent state, script directories or rewards.
