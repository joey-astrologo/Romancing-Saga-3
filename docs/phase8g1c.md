# Phase 8G1c · Native field rendering

[Roadmap](phase8-roadmap.md) · [Reference art](phase8g1.md) · [Memory rooms](phase8g1b2.md) · [Playtest plan](phase8g1.md#fast-in-game-testing) · [8G1d walking trial](phase8g1d.md)

**Result.** The original field renderer can scroll the 128×96 Floor 11 grid without splitting it. A small second plane can supply the missing pixels behind a door or arch. A moving Julian crosses the dining chairs correctly in both directions. The field, menu, and normal battle return checks passed in Mesen. All test exits, substitute records and generated save data stay in a private experiment. No playable dungeon, event integration or production space reservation follows from this result.

## Local review

Open `build/phase8/maze-field/index.html`. Start with **Hub round trip**, **Dining room** and **Doorway**. Each image links to the raw emulator capture. **Show flat comparison** recomposes the exact sampled sprite without foreground priority. The frame on first display always comes from Mesen. The [original viewer](phase8g1.md#review-the-art) remains separate.

Use the same six private inputs, Python environment, NumPy and Pillow as [8G1](phase8g1.md#reproduce), plus a verified Enhanced build, Mesen and the archived Julian controller input from the [English test fixtures](../english/fixtures.py). No Snes9x core is required for this experiment. Run from the project root. The first command group prepares prerequisites if needed.

```sh
umask 077
export ROM="$PWD/private/roms/rs3-jp-v1.1.sfc"
export MESEN_BIN=/Applications/Mesen.app/Contents/MacOS/Mesen
make match english enhanced english-check enhanced-check
make phase8g1c
```

* `make test-phase8g1c` runs 28 offline tests plus six synthetic native checks without a ROM or emulator.
* `make phase8g1c` regenerates and verifies the offline exports before the [trial](../research/maze/trial.py). Use `make phase8g1c-replay` to verify and reuse existing exports. The Mesen cache checks hashes of the executable, ROM, observer, seed when present, log and trace. Use `MAZE_COLD=1 make phase8g1c-replay` to force new emulator runs.
* `build/phase8/maze-field/report.json` contains hashes, exact placements, timings, viewport origins, hidden pixel counts, and battle samples. The [controller schedules](../research/maze/field.py) define the capture points. Raw PNGs, Lua scripts, traces and emulator logs are in `build/enhanced/tests/g1c-*/`. Keep all outputs private, including traces containing disposable SRAM and memory dumps.
* The [runner](../tools/survey.py) supplies a fresh temporary cartridge, emulator home, settings and save namespace per process. The game creates Julian's first ordinary slot on erased lab media. The [fixture](../research/maze/board.py) edits a copy, updates checksums and removes the other 31 field objects to keep wandering enemies out of the camera tests. Continue, movement and menus use controller inputs. Each survey checks the entire 32 KiB against the starting bytes. The ordinary battle starts separately from power-on. No player files are read. There is no distributable test ROM or general-purpose save editor.

## What ran

The lab substitutes three unique existing descriptors per image. It checks record boundaries against the map directory, validates unused group IDs and verifies the data windows against the current Enhanced ledger. The [loader](../src/code/map_loader.asm), [allocator](../src/code/map_objects.asm), [graphics decoder](../src/code/field_graphic_pages.asm), [scrolling](../src/code/field_ring.asm) and [field interrupt](../src/code/field_irq.asm) run unchanged. Only data and cartridge checksums differ. The disposable map numbers below have no significance outside this lab.

| Case | Native observation |
| --- | --- |
| Floor 11 · 552 | Cold start (22,41), compare the torch and door, open the menu, return to the same frame, walk left and right. Four common pages plus the original fifth. |
| Seam and edges · 552 | Travel east and west across the 2,016-pixel source split at logical pixel 800. Walk down and back up from (104,4). Exercise sub-tile motion, dark areas and all four camera clamps. |
| Hub · 885 and Floor 11 · 530 | Walk onto the synthetic hub trigger (32,23), arrive at (7,41), walk through (7,38) and arrive back at (32,31). The second hub trigger (32,35) leads to ordinary forest 592 at (12,58). Confirm the hub's words, five pages and colors on both visits. |
| Door and arch · 530 | Walk through the fixed door silhouette at X 8 to avoid the test exit at X 7. Cross the separate southern foreground near the (7,79) arrival in both directions. This probes occlusion, including full hiding behind a dark mask. Door animation and gameplay collision are open. |
| Dining room · 341 | Start at (12,25), walk north across chair backs and table, then south. Check both partial cover and uncovered poses. Use the approved revised room projected onto its 32×64 grid at offset (12,2). The 32-column plane wraps a narrow black margin. |
| Ordinary controls | Match the stock Enhanced forest before and after menu use, including game state and field screenshots. Check the menu text region separately from idling party sprites. A 20,900-frame controller run through a real forest encounter matches all 127 state samples and four complete screenshots on the overlay image and the unchanged Enhanced image. |

Both temporary maps and the dining room use open test terrain. The two test links directly connect rooms that will eventually use scripts. A controller can cross walls to expose rendering mistakes. The final transition restores the ordinary forest with its own actors. These checks do not resolve the two first-floor arrivals, validate a story route or prove a battle can start and return inside the Maze.

## Frame and transfer checks

* The first Mesen image exposed a yellow repeating pattern. The [field fill reader](../src/code/field_stamp.asm) treats header words below tile 256 as stamps, just like command literals. The [exporter](../research/maze/native.py) now adds the 256 bias to the header too. The independent [reader](../research/maze/verify.py) removes it. All 444 previously approved PNGs matched after regeneration. Rebuild old layout exports before testing.
* Across 12 map loads, the [observer](../research/maze/field.lua) samples plane bases, bank 7F write limits, direct uploads, DMA, CGRAM, scroll registers, OAM and interrupt timing. For each full custom checkpoint the [checks](../research/maze/evidence.py) compare flags, terrain, all layer words, 20,480 VRAM bytes and the seven palette rows. No unexpected CPU read by a different room, execution in a substituted graphics window or monitored DMA source overlap was seen. The warnings about uninitialized bank 7F reads also occur by frame 440 in the unchanged image, before map load. The field logs match that baseline.
* **92 field frames** matched at every pixel in the 256×224 active area, comparing RGB555. The [checker](../research/maze/pixels.py) uses the approved art and independent priority masks. It rebuilds Julian from the live four OAM entries, OBJ tiles and colors. The host screen buffer may describe an earlier completed frame. The checker requires one complete match among the last six paired register and pose samples. No spatial fitting, sprite exclusion, tolerance or mixing poses between regions is allowed. A fresh capture may differ by a few frames of idle animation. The paired battle uses the same all-ones initial memory pattern because randomized cold boots changed encounter timing.
* The source seam is at (2016 / 18 − 12) × 8. The observed Floor 11 viewport origins ranged from X 12 to 756 and Y 13 to 541. Camera center limits read from WRAM were X 136–880 and Y 128–656. [Field scroll writes](../src/code/field_irq.asm) add 12, with one more line of vertical displacement. The last window includes rows through pixel 764 inclusive, including 45 pixels past the source picture's logical bottom at 720. The six fill rows really matter.

## Measured cost

All sizes are bytes unless noted. The WRAM end is exclusive and includes the two grids, two footprint planes and decoded backgrounds. It excludes other consumers. The pattern count measures referenced slots. Every case loads five complete pages and 224 bytes of field palette. Layout sizes exclude terrain, exit and pointer records.

| Image and logical grid | Patterns | Packed graphics | Layouts | Bank 7F end | Remaining in bank |
| --- | ---: | ---: | ---: | ---: | ---: |
| Floor 11 single · 128×96 | 271 | 20,973 | 4,333 | D800 | 10,240 |
| Floor 11 plus 32×32 backing | 279 | 20,929 | 4,705 + 49 | E000 | 8,192 |
| Hub · 64×64 | 625 | 19,763 | 4,435 | 4800 | 47,104 |
| Dining · two 32×64 planes | 635 | 19,481 | 2,573 + 2,397 | 3400 | 52,224 |

**Priority.** Fully covered cells use the high priority bit. For eight partially covered Floor 11 cells, BG1 keeps the foreground pixels and uses transparent index zero elsewhere. A low BG2 contains the original full tiles at coordinates modulo 32. Opaque BG1 conceals the repeated backing everywhere else. The builder rejects conflicting backing positions or a transparent base. The overlay experiment replaces eight unused common slots in the first page. Across the 20 shared floors every common slot is used somewhere. A shared production version needs a reversible local patch or a refitted dictionary. The test reloads every page, including after menu use. It proves no persistent page cache.

**Storage.** The single and overlay images occupy 73,982 and 74,359 bytes of trial lower windows respectively, plus 850 and 849 bytes of replaced records and directories. These are alternative experiments. The placements overwrite mirrored data and existing field records inside temporary copies. They are unsuitable as permanent allocations. Adding a full second Floor 11 plane would require 79,872 bytes in bank 7F, an overflow of 14,336 bytes.

**Timing.** The direct CPU decoder wrote 4,096 bytes per page during forced blank. It took roughly 6.81–7.00 million master clocks for all five pages, about 19–20 NTSC frames. Layer and grid decoding cost about 4.59 million clocks on Floor 11 and 4.89 million with the backing. The hub and dining cases each cost about 2.98 million. The custom loads observed 290 direct color-port writes including other palette work. One run measured 83 frames from the map loader to full brightness going hub to floor, 68 frames on return and 140 entering the normal forest. These intervals include other engine work and omit any lead-in fade.

Full-brightness field samples had 357,364 or 357,368 master clocks per frame. Channels 6 and 2 handled OAM and queued transfers. The peak custom sample used 1,222 DMA bytes including 544 for OAM. The last DMA had resumed by line 239 and the field handler reached RTI by line 241. The forest after return peaked at 1,728 bytes, with resume by line 247 and RTI by 249. The observer bounds completion at the instruction following the first opcode after MDMAEN. Mesen reports that first opcode at the store timestamp, before the stall. Each bound must cover at least eight master clocks per transferred byte. These are sampled emulator results, with no guarantee of spare bandwidth or hardware safety.

## Reproduction and release checks

An uncached repeat generated a different Julian save under randomized initial memory. Both experimental cartridge hashes and the paired battle results matched the first run. Both runs passed all 92 frame checks and 12 loads. The local gallery check resolved 137 image references, 102 local links and ten section anchors.

The Japanese match, English and Enhanced builds, independent applications of both BPS patches, feature-off comparison and Enhanced integration checks passed. All three release ROMs and both patches retained their pre-experiment SHA-256 hashes. The core, English, Phase 8, 8C1, 8C2 and maze tests passed, as did the English and Enhanced menu regressions. This was targeted emulator coverage. The full release regression suites and physical hardware remain outside this experiment.

## Recommendation for discussion

Keep the full logical maps. Start the next investigation with a permanent directory and space budget, a shared-page variant strategy, and real movement attributes for one floor. Check both in2 arrivals through the event engine. Keep the [isolated playtest shortcut](phase8g1.md#fast-in-game-testing) alongside a normal traversal test when playable integration is approved. Leave grants, persistent state, other rooms and story work for their respective phases.

**Viewport rule.** No graphics were pruned. Limit any future cut to the native export and retain the reference, signed exceptions, movement grid and coordinates. Prove nonvisibility against all legal camera positions, fractional scroll, edge clamping and wrap, preload strips, all layers, transitions, scripted pans and shake. Include blocked cells visible from adjacent paths. Compare the resulting edge and scripted views with the unpruned version and count net savings after shared graphics, masks and layout compression. Sampled walks alone cannot prove invisibility.
