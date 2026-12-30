# 8G1e and 8G1 · Private Phantom Dungeon playtest

[Roadmap](phase8-roadmap.md) · [Art and travel study](phase8g1b2.md) · [Three-room control](phase8g1d.md) · [Project plan](../PLAN.md)

**What is playable** · One opt-in cartridge boots into all 27 maps. You can walk from the hub to the summit, visit the five memory sets and return. This is a field test for the development team. The story, encounters, checkpoint unlocks and rewards belong to later work. All three normal builds remain independent.

## Play locally

Open `build/phase8/maze-atlas/index.html` for screenshots, directions and an expandable map of every route. In Finder, open the numbered command in the folder printed at the top. Select **Continue → slot 1**. Each command keeps its own progress. For a fresh session from the project root, run one of these commands.

```sh
make maze-playtest SCENARIO=hub
make maze-playtest SCENARIO=floor15
make maze-playtest SCENARIO=woodland
```

Replace `maze-playtest` with `maze-prepare` to print a launcher without opening the emulator. The keys are `hub`, `floor1` through `floor20`, `summit`, `courtyard`, `dining`, `temple`, `bridge` and `woodland`. Bare `make maze-playtest` starts at the hub. For the old three-room behavior add `MAZE_LEGACY=1`.

**Keep each save inside its own test session.** The lab uses the Enhanced 32 KiB v5 journal. A valid checksum cannot tell the released game that a map is missing. Never put a dungeon save in the released game or load a personal file in a lab session. Slot previews still say **Sinon Woodlands** because the private maps share place 80. The field word selects the actual room. Old test sessions retain their original map logic.

### Review route

1. Start at **hub**. Go up three steps. Try Cancel and B, walk away and come back. A on **Enter Floor 1** starts the trip. Tap down to return. Cross the eastern crystal and the railings on the southern bridge. The hub's bottom prompt leaves the test for Julian's opening forest. Relaunch a dungeon start to return.
2. Try **Floor 1** around the torch east of the arch. Compare the light at the edge of the path with **Floor 11**. Try the eastern edge of **Floor 9** and both entrances of **Floor 15**. Floors 8 and 13 have their own unusual door order. Use the guide to avoid mistaking the nearest door for the forward door.
3. Follow the 37 direct jumps in their recorded directions. The north hub warp always offers Floor 1. The checkpoint actions on 5, 10, 15 and 20 offer the next section. The summit prompt returns to the hub. The test prompts stand in for the [conditional scripts](phase8g1b2.md#why-bridge-has-no-walking-exit). A accepts. B or Cancel keeps the current room.
4. Step on a memory actor's cell to visit that set. These prompts are invisible until stepped on. In each memory **one step right from the test start** offers a return. In Temple, one step down offers Bridge. Cancel to walk around. Save to a second slot, quit and relaunch the same command to check persistence.

| Set | Test prompt on floor | Original script position | Walkable test start | Return |
| --- | --- | --- | --- | --- |
| Courtyard | 5 (37,44) | (16,40) | (18,58) | 5 (37,43) |
| Dining room | 10 (44,45) | (16,32) | (13,17) | 10 (44,46) |
| Temple | 15 (58,51) | (32,48) | (17,12) | 15 (58,52) |
| Bridge | Temple (17,13) | (32,72) | (32,59) | 15 (58,52) |
| Woodland | 20 (58,41) | (12,62) | (25,34) | 20 (58,42) |

The script positions include offstage actors. The memory starts use the connected component under the stand-in. Extra registry exits such as Bridge (44,47) stay inactive. No normal walking door is inferred from a cutscene. Coordinates above match the source viewer. The [projection](../research/maze/ground.py) adds native margins before packing. Floor 9 uses a 128-column plane to keep its light and east wall. No viewport-based art removal was necessary.

## Reproduce

Use the [private inputs and Python dependencies](phase8g1.md#reproduce), the [Julian controller fixture](phase8g1c.md#local-review), WLA-DX, Mesen and a trusted Snes9x libretro core matching the Python architecture. This example uses the local macOS paths.

```sh
umask 077
export ROM="$PWD/private/roms/rs3-jp-v1.1.sfc"
export MESEN_BIN=/Applications/Mesen.app/Contents/MacOS/Mesen
export SFC_CORE="$HOME/Library/Application Support/RetroArch/cores/snes9x_libretro.dylib"
make match english enhanced english-check enhanced-check
make phase8g1
make phase8g1-full
```

* `make test-phase8g1e` runs 58 synthetic controls without private assets or emulators, including a local guide with a sample route. `make phase8g1e` verifies prepared exports and tests the fragmented three-room reader and event cases in Mesen.
* `make phase8g1-full` includes 8G1e. It assembles the private image in memory, runs the controller suite and prepares the guide and all launchers. `MAZE_JOBS=1` serializes the isolated processes. The default is three. `MAZE_COLD=1` refreshes cached Mesen surveys. Each disk boot uses a fresh profile. The small one-room commands require prepared exports, Enhanced and Mesen.
* [Launchers](../research/maze/playtest.py) share a read-only cartridge via hard links inside the new bundle. Each has a different basename, home, emulator configuration, seed and live battery file. Reruns create new directories under `build/phase8/playtest/`. Keep the project at the same absolute path when reusing a launcher.
* Evidence stays in `build/phase8/maze-split.json`, `build/phase8/maze-atlas/` and `build/enhanced/tests/atlas-*/`. The guide reads local captures directly. No new patch or ROM goes in the source tree. None of these targets uses the sibling translation checkout.

## Reader and event contract

The [linker](../research/maze/atlas.py) verifies its Enhanced base against the manifest and binds [WLA-DX code](../research/maze/atlas.asm) at guarded addresses. It verifies original opcodes, the complete stock map directory and the byte-for-byte base after reversing the recorded changes and header checksums. Logical IDs 896–922 follow the existing registry order. The selector validates the original map word before indexing. Missing entries and out-of-range IDs restore the live player and WRAM snapshot to hub (32,26). This recovery path leaves the battery alone.

Each [transfer](../research/maze/scatter.py) is a finite sequence of 65816 block moves with an exact destination and a single return. No runtime successor pointers exist. The linker rejects missing, overlapping, repeated, out-of-window and overlong pieces. A second pass decodes the linked machine operands and validates the source extents and destinations. An altered image after verification is outside this guarantee. The independent [boundary tests](../research/maze/test_atlas.py) include the last byte of a source window and the last byte of WRAM.

* Five page vectors, two layout vectors and a terrain vector serve each room. The existing decoders still consume their native streams. Pages stage at 7F:E000 during blanking. The layout stage follows the decoded planes and the terrain remains intact through both passes. Floor 15 needs 7,291 layout bytes above E000. Its terrain starts later than the usual FA00. The linker rejects any overlap or bank crossing.
* The [pattern table](../research/maze/motifs.py) keeps four literal lane streams shared across all twenty floors. For each room, unused slots can hold dim stone and foreground cutouts. A 353-pattern pool supplies only the requested substitutions. The independent reader checks the lane commands, distinct destinations, terminators, source bounds and resulting page bytes. Each local fifth page remains intact. The fit improves 9,738 dim tile occurrences across the twenty floors using the approved two-floor sample set.
* [Local choices](../research/maze/gates.py) use reserved field action 0C and the existing English renderer. The interpreter validates the current map and compares all five destination bytes with a second table before opening a choice. Mismatch returns control without travel. The final directory byte belongs to the reader. At C0:C312 [ReadExitDestination](../src/code/transitions.asm) loads Y as a word and masks out the high byte. A one-byte pad after the logical end keeps that read inside the allocation. A guard hit on Woodland's return exposed this requirement.
* No progression flags, actor slots for encounters, inventory grants or new permanent save fields are claimed. The original branch conditions, animated effects, staging and offstage motion still need their own work.

## Space and ownership

The [audit](../research/maze/footprint.py) starts with 484,992 bytes in 1,466 lower-window spans. It checks the ledger digest and Japanese source bytes and excludes banks 43, 44 and 4D plus the previously observed boundary at 42265C. Fourteen mirror ranges differ from their corresponding *modified* primary ranges by 346 bytes in total. All match the original bytes. Treat this as tested reuse in a private image. Static references and sampled accesses cannot exclude every computed address or DMA source.

| Allocation | Bytes |
| --- | ---: |
| Field graphics pages | 236,025 |
| Plane programs | 151,445 |
| Terrain and active flags | 17,971 |
| Patterns, substitutions and index | 22,842 |
| Palettes and table | 1,900 |
| Reader, directory and choices | 7,342 |
| **Occupied mirror bytes** | **437,525** |
| Two-byte guards on each side | 1,992 |
| Remaining before future guards | 45,475 |
| **Usable after future guards** | **41,498** |

The image additionally changes 45 bytes of hooks and owns 133 previously clear bytes in the English field marker table, outside that mirror budget. The final link has 139 unique streams in 407 pieces. Of these, 103 require multiple pieces and the largest chain uses ten. Of 898 usable ranges only **one** has at least 256 bytes. It holds **12,513 bytes** together for the next experiment. New copy routines, indexes and other future costs still have to fit.

The [message count](phase8-content.md) is a sizing aid. It includes markup and excludes actual encoding and control-flow costs. The first segment has 97 units with 7,544 English characters. At one or two bytes per character plus a three-byte pointer per unit, that leaves 33,663 or 26,119 bytes of the pool before placement. The full 534-unit, 45,533-character window would already exceed the pool by **5,637 or 51,170 bytes**, respectively. That excludes encounters, effects, scripts, new state and their decoding logic. The existing bank 42 text dispatch adds another placement constraint. Do not extrapolate map fit into story fit.

## Evidence and limits

* The [continuous walk](../research/maze/circuit.py) starts from a single Continue in Mesen, takes all five memory detours, reaches the summit and returns to the hub. It visits all 27 rooms using only controller input after loading. All 4,359 position and field checks passed over 4,358 steps and 65,622 frames. The battery contents stayed unchanged. This run is part of `make phase8g1-full`. To repeat just the circuit with the same inputs, run `python3 -B -m research.maze.circuit`.
* [Split test](../research/maze/split_test.py) forces all 20 real streams across separate banks, cutting at byte 11 in pages, 7 in layouts and 3 in terrain. The contiguous and split runs compare decoded planes, flags, VRAM, palette and timing. The stationary field frames matched. The selected answer pulsed on a different frame. Both acceptance and return worked. Cancel, B and a damaged destination all left the hub usable.
* [Controller suite](../research/maze/route_test.py) checks all 27 starts and all 54 directed transfers. There are 37 direct jumps, six checkpoint or hub actions and eleven other private prompts. This includes the forest exit. It verifies the saved coordinates, native memory and moving sprite composite, checks the blocked sides of the hub walkway and repeats the walk from Floor 1 under the crystals and railings. The active field measurements cover 140 dungeon loads. The slowest direct load took 162 frames on Floor 15. The peak sampled DMA was 1,728 bytes and the latest measured interrupt return was line 249. No guard, unexpected reader, active display staging or skipped video frame passed the checks.
* [Occlusion](../research/maze/occlusion.py) preserves the approved background pixels within the memory camera bounds. The summit, Dining and Bridge match the sampled priority masks within the actor neighborhood. Bridge has no supplied foreground mask. The 640-pattern limit requires approximating some partial edges in Courtyard, Temple and Woodland. Respectively 550, 25 and 611 mask pixels differ inside the conservative neighborhood of reachable cells. These differences can affect the silhouette of a passing sprite. The background stays intact. Check the tree edges in motion. The [hub](phase8g1d.md#visual-follow-up) retains the previously reviewed backing substitutions.
* [Compatibility](../research/maze/compatibility.py) exchanges hub, Floor 15 and Woodland saves between cold Mesen and Snes9x processes in both directions. Tests cover a damaged copy, foreign schema, torn commit, write refusal and rescue to another slot. Invalid room words 923, 8380 hex and FFFF hex recover at the hub. A dungeon donor starts NG+ in Julian's ordinary opening. Only the resulting ordinary slot is tested in the released build. Personal saves, physical hardware, every party or timing combination and full campaign play remain outside this proof.
* The ownership screen checks the English room, forest and court traces and Enhanced Continue and NG+ routes, including 1,953 and 21,899 distinct lower-window addresses respectively. The paired ordinary encounter retained all 18 hits and 119 party samples. The floating damage numbers differed in nine of 25 frames in one run and matched in all 25 on another. The original save pace bit can also vary. The existing [controls](phase8g1d.md) check both exceptions independently.

## Decision before 8G2

Review the walkthrough, especially the dark-to-light edges, memory entrances and returns. If approved, budget actual encoded text for the first segment and measure lossless layout compression and shared dialogue before adding Anna, Sphinx, the first checkpoint and playable encounters. Keep the remaining space provisional until those numbers are available. The private map pack is the stopping point for 8G1.
