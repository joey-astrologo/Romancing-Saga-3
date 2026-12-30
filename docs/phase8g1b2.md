# Enhanced 2.0 · Memory art and foreground review

[Roadmap](phase8-roadmap.md) · [Source readers and controls](phase8g1.md) · [Fast playtest plan](phase8g1.md#fast-in-game-testing)

**8G1b2 passed visual review.** The approved woodland uses the revised tree cutouts and shaded paths. These are decoded, static previews. The cartridge still contains no Phantom Dungeon. The original hub, floors, summit, script coordinates, movement data and staging records are unchanged.

## Review the pictures

Open `build/phase8/maze-preview/index.html` locally. Refresh an existing tab. The viewer opens on **Woodland** at the same camera as the first pass.

1. Compare both sides of the trail fork. Select **Entire room** to check the two stairs, upper shelf, side branches and lower ravine. Click either picture to inspect a location and use **Recenter** to return.
2. Clear **Compare with first pass** to see the staged remaster on the left. Use **Foreground** to highlight the parts that would cover the figure in cyan. The first-pass image stays flat.
3. Select **Dining room**. Toggle **Apply depth** to hold the room and pose constant. The left chair back should cross the figure at the table. **Chairs ×4** magnifies just that difference. The right panel uses the decoded second plane even when the left displays the remaster.
4. Check the paving in **Courtyard**, domes and hedge in **Temple**, and rails, planks and dark water in **Bridge**. These are visual descriptions of the rooms. The scale figure is a camera reference only.
5. The original page choices remain available. Use **Tile substitutions** with those conversions. The revised comparison includes deliberate repaints, so that overlay is disabled there.

For unscaled inspection open the files directly under `<room>/revised/`. In `before-after.png` the first pass is on the left and the revision on the right. In `viewport.png` the remaster reference is on the left. Each panel is 256×224 with a four-pixel gap. `comparison.png` shows the full first pass and revision side by side. `scene.png` omits the figure. `priority.png` gives the exact binary coverage used for the figure.

## Scene positions

Turn on **Exits & arrivals** above the pictures to see the entire room. Gold circles mark scripted arrivals. Temple, Bridge and Woodland begin outside the picture. The striped margin shows the actual coordinates on both panels. Click a coordinate inside the picture to center the viewport, or an offstage coordinate to return to the whole diagram. In Woodland the entry at (12,62) is below the artwork. **Show return on Floor 20** centers the receiving floor on (58,42).

The figure is a separate scale sample. These sequences move characters and run dialogue under script control. The terrain estimate applies a strict interior test intended for the route floors. It cannot establish how the remaster places its party, camera or NPCs during a cutscene.

| Memory | Script position | Where the marker falls | Scripted return on the destination map |
| --- | --- | --- | --- |
| Courtyard | (16,40) | On art, at the excluded top edge | in6 (37,43) · L20644, L20757 |
| Dining room | (16,32) | On the black margin below the room | in11 (44,46) · L21454, L21697 |
| Temple | (32,48) | Below the art | in16 (58,52) · L22186 |
| Bridge | (32,72) | Below the art | in16 (58,52) · L22380 |
| Woodland | (12,62) | Below the art | in21 (58,42) · L22912, L23161 |

**Other records** shows dashed diamonds for registry destinations with no corresponding source jump cell. Floor slot 2 on in6, in11, in16 and in21 records (16,48), (16,21), (9,21) and (25,25) respectively. These include the apparent arrival on the dining table and the point under the woodland trees. The static green component on ev1 and ev3 derives from these records. Treat that color as an estimate only.

### Why Bridge has no walking exit

Select **Temple** and **Show Bridge** to follow the longer branch. On Floor 15 the memory actor is at (58,51). The choice at L22161–68 can lead to a direct return at L22186 or to Bridge at L22200. The latter requests (32,72). The art covers rows 32–67. Adding the signed offset (−2,−32) gives column 30 and row 40 on a 60×36 canvas. The arrival lies four cells below its lower edge.

The player and camera have separate positions. In the pinned remaster, `MapJumpPure` 10011 passes the requested coordinates through `Field.MapJump` 6085 to `SetPlayerPos` 6097. `SetBgPos` 6089 limits the camera independently. The non-looping Bridge bounds (14,34)–(48,63) constrain its center to (31,50) before additional event scrolling. Three actor records start at rows 70–71. L22221–25 starts movements 3CA–3CC with pass-through enabled, including moves toward (32,59) and (32,57). After battle 180 the scripted return at L22380 takes the party back to (58,52) on Floor 15. **Show return on Floor 15** displays that destination. No door cell on Bridge is needed for this sequence.

**Other records** shows the three numbered Bridge jump cells. Two are outside the artwork. The third at (44,47) points to m03f1b (17,40). The nine destination records match m03f1a, Temple and Woodland. The story path above gives no evidence that these are usable exits. Their behavior outside that sequence remains unverified. The [viewer](../research/maze/review.py) keeps them inspectable without moving any cells, bounds, events or actors.

### Route audit

The 22 route rooms have 37 direct local jumps. Each of the 20 floors and the summit has a local jump back one room. Sixteen ordinary floors have direct forward jumps. On the other four floors, the hub and the summit, gold squares mark travel scripts. Purple circles mark the four memory actors at their initial positions.

| Room | Trigger | Script or operation |
| --- | --- | --- |
| Hub | (32,60) arrival, (32,61) exit | `AreaMap.AreaUpdate` 2017 overrides global jump C1. Field action 16 hex opens the area map. |
| Hub | (32,23) | 3065 · `darkwarp` selects a checkpoint according to progress. |
| Floor 5 | (37,8) | 3075 · `djump01b` |
| Floor 10 | (44,8) | 3076 · `djump02b` tests the gate and can branch to a detour. |
| Floor 15 | (58,8) | 3077 · `djump03b` |
| Floor 20 | (58,8) | 3078 · `djump04b` |
| Summit | (32,27) | 3139 · `djump05` returns to the hub at (32,26). |

`Field.CharaMoveEnd` 6100 distinguishes area travel and local jumps from script calls. For script calls it combines the high event byte and low operand. `GameCore.EventSet` 5953 and `Data.GetScriptName` 6020 index the nonempty names in `mes_list.bin` loaded by method 6014. The [verification pass](../research/maze/verify.py) checks those names, literal script positions, adjacent floors, scene returns and travel markers. Check branch conditions, camera motion and player control again in game before making these rooms playable.

## What changed

**Woodland · d40ev5.** The first pass reduced 2,159 distinct tile patterns to 640. Independent substitutions produced square breaks in the grass, tree shapes and cliff bands. The first revision replaced the scenery with opening-forest stamps. After review, the [current hybrid](../research/maze/woodland.py) keeps the first pass’s tree and cliff layout and both stairways. It starts from the original palette-fit motifs so the square substitutions do not become permanent. The small field 592 shrubs are gone.

The matched Japanese opening forest supplies the grass and earth index patterns. Its five pages are 8, 10, 23, 72 and 12. The branches follow the hand-placed trail centerlines, with irregular banks and a darker grass ramp in shade. The textures use the first pass's olive and ochre colors. The 60×36 art canvas retains its 96×64 logical grid and offset (+2, −20).

The previous hybrid retained a whole 8×8 cell whenever a leaf or trunk touched it. This also kept rectangles of old ground at the crown above the fork and the bases of the two northern trees. To inspect those joins in `revised/scene.png`, start at art pixels (240,120), (281,62) and (177,77).

The revised scenery plane follows the foreground masks pixel by pixel. Separate outlines complete the exposed roots, rock ledges and stairs behind the actor. A shadow tapers across the grass and earth according to nearby cover and the positions of the trees. No shadow changes the actor mask. Of 1,197 cells containing scenery, 404 have openings onto the new terrain. The cold reader checks all 13,135 visible pixels in those cutouts against `unlimited.png`.

The 640-character budget includes 398 distinct cutouts, a transparent blank, 161 opaque scenery textures and 80 ground patterns. The fitter considers flipped copies and how often each pattern occurs. It compares local brightness and contrast to keep leafy crowns distinct from moss. The interior textures still repeat at this budget, especially on the ravine walls.

The follow-up pass restores 14 patterns for branches, exposed roots and the mossy ledge by trading in textures used only inside the four reported areas. It checks for shared patterns under horizontal and vertical flips and across palettes, then compares each replacement with its neighbors to reduce visible seams. The ground, cutouts and pinned edits stay fixed. Compared with the approved hybrid, 186 solid scenery cells changed inside those areas. Every pixel outside them matched. Whole-room seam RMS fell from 28.20 to 26.76.

**Other rooms.** The [fitter](../research/maze/memory_fit.py) preserves chosen patches of masonry, chairs, vegetation, railings and walkways. It reuses similar textures with reflections, fits patterns to aligned samples within each palette, then compares the remaining edge errors to neighbors. The artist can keep selected motifs or repaint one occurrence. The [original conversion](phase8g1.md#8g1b--conversion-and-editing) remains available as a control.

## Foreground evidence

The [layer experiment](../research/maze/depth.py) samples original opacity chips at target pixel centers. A value of 128 or more in either bg2 or bg3 covers the reference pose. This tests **one** order with Julian behind both layers. The original bg3 depth flags, actor movement, scene timing and effects still need runtime investigation. The remaster's layer labels do not prescribe SNES plane numbers.

* **Dining room · d40ev2.** Completely covered cells set the tile priority bit. For 132 mixed cells a second plane reuses the base pixels and palette inside the mask, with index zero in the gaps. Its blank and edge tiles share the room's five pages. At the original pose, cell (13,17), 42 of 361 opaque figure pixels sit behind the chair. Opaque black retains its index and the open spaces show through. All 136,658 foreground pixels match the sampled reference, including offstage coverage.
* **Courtyard and temple · d40ev1 and d40ev3.** The whole-tile bit handles 284 and 626 cells respectively. The remaining 213 and 397 mixed cells use a sparse one-bit stencil in the offline compositor. Each record has a little-endian 16-bit cell index and eight rows, high bit left. Reserving a blank and a different tile per mixed cell would leave only 426 and 242 base tiles. These stencils preserve the full 24,123 and 51,871 foreground pixels for review. They require a future rendering strategy. Test small overlays at actual actor crossings before allocating a full extra plane.
* **Bridge · d40ev4.** The source provides bg1 alone. Keep the still flat until the script establishes whether anyone crosses a rail.
* **Woodland.** Restoring the original trees also restores the source silhouette. Whole-tile priority covers 356 cells and the offline stencil covers 222 partial cells. All 30,387 foreground pixels match the sampled reference. Four pixels of the marker are hidden. Verify the tree crossings with a moving actor before treating this as a native solution.

## Cost and tradeoffs

| Room | Tiles / 640 | Planes | Packed bytes | Modeled WRAM | RGB RMS before → after | Seam RMS before → after |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Courtyard | 640 | 1 | 30,833 | 25,682 | 6.29 → 6.08 | 8.93 → 8.68 |
| Dining room | 635 | 2 | 24,675 | 21,504 | 0.04 → 2.19 | 0.00 → 3.15 |
| Temple | 638 | 1 | 32,764 | 27,522 | 13.59 → 13.18 | 19.75 → 17.40 |
| Bridge | 636 | 1 | 28,283 | 23,552 | 12.65 → 12.34 | 17.41 → 14.89 |
| Woodland | 640 | 2 | 31,091 | 33,964 | 15.71 → 27.23 | 21.16 → 26.76 |

RGB RMS compares the picture without a figure to the first palette-only reference on a 0–255 scale. Seam RMS measures how much the change in RGB across each tile boundary differs from that same reference. The woodland replaces terrain textures deliberately. The larger errors quantify that departure. Judge the fork, foliage and stairs visually. In the dining room some fine wood and shelf texture is lost to the second plane. Hedge repetition, fine dome trim and dark reflections remain candidates for hand work.

Each room uses five padded pages (20,480 bytes) and reserves seven 16-color rows (224 bytes). The woodland uses all seven rows. The WRAM estimate counts 2.5 bytes per logical grid cell, 8,192 bytes per padded 64×64 image plane and the full edge records where used. It excludes the rest of the allocator, staging buffers and engine state. Packed sizes include compressed character pages, layout programs, palette and 8,320 total stencil bytes. Replacing the five original conversions in the [shared-floor estimate](phase8g1.md#resource-measurements) increases it by 12,333 bytes to **374,340 bytes**. Cartridge placement, live memory, DMA timing and priority behavior remain open.

## Repeat or retouch

Use [the pinned setup](phase8g1.md#reproduce) and run `make phase8g1`. Run `make test-phase8g1` for the synthetic tests alone. For a quick revision with a current first-pass catalog, run the following from the repository root.

```sh
umask 077
python3 -B -m research.maze.memories
python3 -B -m research.maze.verify
```

The first-pass workflow still accepts `private/maze/edits.json`. Rebuild fully after changing those motifs or palettes. The woodland keeps pinned first-pass motifs. Use [the scenery outlines, shadow centers and path points](../research/maze/woodland.py) for repeated forms and the following private file for individual cells.

1. Open a room's `revised/editable.json`. Copy only the entries to change into `private/maze/memory-edits.json`, preserving the top-level room key. Multiple rooms may share one file. Leave generated files alone.
2. Under `tiles`, each key is `plane/x/y` in zero-based art cells. Use bank 1–7 and eight uppercase hex rows of eight pixels. Plane 0 uses opaque indices 1–F. Woodland plane 1 allows transparent 0 and requires a boolean `front`. The dining cutouts are regenerated from the base automatically.
3. Optional `palettes` entries use keys 1–7 and sixteen RGB triples in 0–31, starting with [0,0,0]. Changes to a row affect every tile using it. Painted cells are pinned during fitting. An invalid address, invalid color or overflowing page set fails the build. Keep private corrections, inputs, all pictures and generated binaries outside version control.

`memories.json` records per-room budgets, framing, occlusion and error measurements alongside the unchanged `inventory.json`. The [cold reader](../research/maze/verify.py) expands packed lanes and layouts, checks palettes and priorities, samples the source chips directly and verifies the cropped figures and control framing. The mask test distinguishes index zero from opaque black.

## Verification at review

* A full build and a memory-only rerun matched across 839 files. All 764 pre-existing files other than the viewer page matched the 8G1b baseline. The reader checked the 47 original renders and five revisions. The 27 synthetic tests include scripted travel, the three woodland joins, shadows, protected motifs, local pattern reuse, combined tile cap, holes, mixed edges, repeated edits and reflected characters. The latest touch-ups changed seven woodland outputs and the memory summary. The other 831 preview files matched the approved hybrid.
* In disposable copies, changing one ground cell and regenerating twice produced identical results each time for ev1, ev2 and ev5. The hybrid reserves room for painted cells before fitting interior textures.
* All five native pairs and whole-room art were inspected directly. A simulated DOM exercised 632 combinations of room, conversion, camera, comparison and depth settings and checked local links. The travel review exercised 112 buttons including the five scripted returns and both Temple and Bridge links. All 838 files outside the viewer page matched the approved version. A live browser layout check remains open.
* The 311 core and 10 Phase 8 tests passed. All three cartridge hashes and both BPS hashes remained unchanged. The independent patch application check reproduced the English and Enhanced builds.

**Follow-up.** [8G1c](phase8g1c.md) tested the revised chair in Mesen with a moving sprite and compared both directions to this reference. The [disposable save scenarios](phase8g1.md#fast-in-game-testing) remain planned for the first playable rooms.
