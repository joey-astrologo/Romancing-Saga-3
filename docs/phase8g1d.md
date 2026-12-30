# Phase 8G1d · Walking the Phantom Dungeon

[Roadmap](phase8-roadmap.md) · [Art and coordinates](phase8g1.md) · [Field renderer](phase8g1c.md) · [Story evidence](phase8-content.md)

**Result.** Julian can walk from the hub to Floor 1 and back in Mesen. A separate start reaches the intact 128×96 Floor 11. Real terrain, foreground priority, the field camera, the menu, saving and Continue work on the tested routes. The door destinations are temporary. The original Japanese, English and Enhanced targets remain independent of this experiment.

## Play locally

The [27-room build](phase8g1e.md) now handles the default playtest commands. The examples below select the older control.

Use the private working copy with the [verified exports](phase8g1.md#reproduce), WLA-DX, the verified Enhanced build and Mesen. Choose one command from the project root.

```sh
MAZE_LEGACY=1 make maze-playtest SCENARIO=hub
MAZE_LEGACY=1 make maze-playtest SCENARIO=floor1
MAZE_LEGACY=1 make maze-playtest SCENARIO=floor11
```

Choose **Continue → slot 1**. The save screen still says **Sinon Woodlands** because the test reuses place 80. The field ID and coordinates select the actual room. Use the D-pad to move and Select for the menu. Use slot 2 to keep a convenient starting point in slot 1.

| Start | Logical cell | What to try |
| --- | --- | --- |
| Hub | (32,26) | Hold Up for three cells to reach Floor 1. Release during the fade. Tap Down after arrival to return to the hub. Walk south along the center to leave for the ordinary forest. |
| Floor 1 | (26,69) | Head up from the arch. The far door returns to the hub in this trial. A step down from the start takes the short way back. |
| Floor 11 | (7,79) | Head north seven cells, then east along the long passage. Both exits lead to the hub. Restart this scenario to revisit Floor 11. |

Open `build/phase8/maze-walk/index.html` after verification for captures and expandable directions to the far doors. One step is an eight-pixel cell. The original [map viewer](phase8g1.md#review-the-art) shows source destinations. The gallery shows where the temporary doors actually went. No normal world entry leads back here. The rooms lack roaming actors, encounters, animated doors and lights, Anna, Sphinx, checkpoint choices, memories and grants. The corridors can look very dark.

**Keep every save with its own test cartridge.** These private maps have no definitions in release builds. A valid v5 checksum cannot make a trial room load there. Never move these saves or states into an ordinary profile. Keep the art, media, cartridges, reports and captures local.

`MAZE_LEGACY=1 make maze-prepare SCENARIO=hub` prepares and prints a launcher without opening the GUI. Each invocation creates a fresh ignored directory under `build/phase8/playtest/`. Run its `Play.command` to resume that particular session. The script uses absolute paths and sets an isolated home plus Foundation and XDG paths. Use the launcher so Mesen sees the matching save. The ROM and frozen `seed.srm` are read-only. A separate writable copy under the session profile has the cartridge's unique basename. No arbitrary save input or destination is accepted. The launcher disables the scripted test's extra file access. Close Mesen before discarding a session directory.

## Visual follow-up

The three launchers contain the same cartridge and select different starting saves. **Create a new session to see the revision.** Old sessions keep their original cartridges and saves. For the reported route start on Floor 1, tap Down and let go during the fade. From the hub arrival walk south five cells, then east across the crystal. Return to the center and keep going south to pass under both bridge rails. For the lighting test, start on Floor 1 again and move north three cells, then east.

* **Hub.** The first walking trial used one flat plane. The [revised renderer](../research/maze/field_art.py) combines the two source masks, preserving 160 partially covered cells with 81 distinct transparent shapes. A low 32×64 backing avoids the ceiling and railing conflict at a 32-row repeat. There were 15 free slots. To recover 66 more, match exposed backing fragments to nearby colors using all flips and palette rows. All masked pixels and the silhouette remain exact. Of 262,144 hub pixels, 1,627 exposed backing pixels change. The largest channel change is eight RGB555 levels. The five-page upload stays the same.
* **Depth.** The ten walkable platform cells in columns 31–33 and rows 22–25 use native terrain 36. Its $0800 flag makes the [field sprite handler](../src/code/field_sprites.asm) raise Julian’s body above the rear rail. The three foot pieces keep their usual priority. The [pixel test](../research/maze/pixels.py) checks both against Mesen’s object data. The sprite handler and save format stay unchanged. Other locations use the combined mask. This models the tested routes, with no claim to reproduce all remaster sorting flags or future actor behavior. The test checks the platform, both directions behind the southeast crystal and both bridge rails, including a direct south exit from the Floor 1 start. The crystal covers all 330 visible Julian pixels at the center crossing. Each rail covers 238 of 361 pixels at the sampled overlap.
* **Light.** The shared tile fit discarded dim stone patterns near the darkness. The second pass uses 255 shared patterns from slots unused by this pair of floors. It compares both individual RGB555 samples and mean color in 4×4 squares against the palette-matched reference before tile reduction. It preserves exact tiles and foreground cells. A substitution must reduce both the raw pixel error and the combined score that gives extra weight to local brightness. On Floor 1, 314 tiles improve and squared error across the eligible tiles falls from 50,517 to 14,456. On Floor 11, 627 improve and error falls from 96,918 to 28,415. The pools of light remain static. This selection applies to the two playable floors only. A common dictionary across all twenty floors must budget for the fade separately.

## Reproduce

Use the [8G1c prerequisites](phase8g1c.md#local-review) including the Julian controller fixture. The first four commands prepare clean local inputs if needed. The last command checks existing exports without rebuilding the source art.

```sh
umask 077
export ROM="$PWD/private/roms/rs3-jp-v1.1.sfc"
export MESEN_BIN=/Applications/Mesen.app/Contents/MacOS/Mesen
make match english enhanced english-check enhanced-check phase8g1
make phase8g1d
```

* `make test-phase8g1d` runs 48 synthetic tests with Python, NumPy and Pillow. No private files or emulator are required.
* `make phase8g1d` adds [offline verification](../research/maze/verify.py), [assembly and placement](../research/maze/walking.py), [controller routes](../research/maze/traverse.py), real disk boots and [paired controls](../research/maze/walktest.py). The report is `build/phase8/maze-walk/report.json`. The gallery links directly into `build/enhanced/tests/g1d-*/`. Retain the captures alongside it.
* `MAZE_COLD=1 make phase8g1d` forces fresh surveys. Otherwise Mesen traces are keyed by ROM, emulator, probe, route and seed with integrity checks. Disk boots always run fresh. Power-on RAM can change a generated seed. Compare field state and validated pages across runs, and use the recorded digests to identify a specific session.
* The [playtest tool](../research/maze/playtest.py) starts from a controller-generated Julian opening save on erased 32 KiB media. It changes the packed map word and lead position and removes the other field objects. The journal writer regenerates the checksums. The [independent validator](../enhanced/tests/journal.py) checks the board, schema, generations, commit, CRC, roster, counts, profiles and reserved bytes. A blocked, disconnected or active trigger cannot be a starting cell. Session metadata records both coordinate systems, facing, party, inventory, flag block digest, slot, generation and hashes. Slot numbers in JSON start at zero.
* The disk test uses a separate temporary Mesen home with a real battery file and no scripted SRAM writes. It compares the 32 KiB before and after Continue, a step, the menu and return, and also checks the on-disk file. A second test uses a seeded cold process to save through the actual menu into slot 2. Only that journal page may change. A fresh Continue from slot 2 must restore the expected map word, place, player position and control without changing SRAM.

## Room numbers and readers

The [original directory](../tools/field_maps.py) has 896 IDs and 662 distinct records. IDs 833, 894 and 895 share the last ID's record. Keep all aliases. The private model gives the 22 route rooms and five memories provisional numbers 896–922 in [source order](../research/maze/__init__.py). Only 896, 897 and 907 have records. No permanent number, bank, free byte or save bit is claimed.

| Reader | Constraint and evidence |
| --- | --- |
| [LoadFieldMap and SaveMapContinuation](../src/code/map_loader.asm) | The loader doubles the map word and reads adjacent offsets at F8:0500. The continuation carries B9 into the exit pointer. The [WLA-DX selector](../research/maze/directory.asm) at the C0:3C71 hook supplies both offsets and B9. The second edit at C0:3C8A preserves the chosen bank. The original F8 bank stays byte-identical. |
| [Transfer queue](../src/code/transitions.asm) | Action 10 hex indexes five-byte rows. Both sound selection and destination loading mask the room word with 03FF hex. Coordinates are single bytes scaled by eight. The test checks the map, bank and both offsets for every load, including ordinary room 592 on exit. |
| [Saved returns](../src/code/field_return.asm) and [map objects](../src/code/map_objects.asm) | Return descriptors retain a word. The previous-map comparison masks the low ten bits. Bounds and camera limits are distinct. [Actor terrain](../src/code/actor_terrain.asm) rejects arrivals outside the walk interval for the ordinary player. |
| [Snapshot](../src/code/field_snapshot.asm) and [restore](../src/code/strategy_restore.asm) | The current map word at F30F and previous map survive packing independently of the one-byte place. Tested through save and cold reload on each map. [Field services](../src/code/field_services.asm) has a special case for 01B6 hex. Other special events, transitions, battle variants and later readers still need review. |

A 28-word directory holds 27 starts and an end offset. Empty entries have zero length. Host generation checks for duplicate or unsupported IDs, crossing a bank, invalid extents and overlapping writes. The lab selector deliberately stalls if it sees a missing, descending or out-of-range extension entry. This is a diagnostic for bad references. Release work needs explicit rejection before any load or save and a recoverable path. The valid routes never enter that diagnostic.

## Movement and arrivals

[Ground conversion](../research/maze/ground.py) checks SFC property words at F9:A400 for IDs 0, 6, 30, 31 and 36. It closes the outer perimeter and retains the reviewed connected component, including actor and trigger positions. It round-trips native terrain runs and compact action markers independently of the route finder. Movement, deflection and loading use the game's handlers. No script steers the player by writing coordinates during a walk.

The field reader insets movement by two cells on the west and four in the north. Floor 1's northern door sits at logical (25,2), outside that interval without adjustment. The two floors use a reversible **(+4,+8)** translation into the existing grid for the art, priorities, terrain, exit sources, destinations and player. The hub stays at (0,0) offset. The original viewer retains logical coordinates. The builder rejects clipped non-fill pixels or cells, disconnected actions and lost component edges. This retains the signed top margin on Floor 1. No art was pruned.

| Map | Grid | Connected cells | Trial ID | Bank 7F end, exclusive | Packed terrain and actions |
| --- | --- | ---: | ---: | ---: | ---: |
| Hub | 64×64 | 495 | 896 | 5800 hex | 757 B |
| Floor 1 | 64×96 | 2,247 | 897 | 7400 hex | 464 B |
| Floor 11 | 128×96 | 3,494 | 907 | E000 hex | 1,102 B |

**The two Floor 1 arrivals have different evidence.** The unused hub exit row 0 names (25,69), on terrain 31. No hub movement cell binds to that row. The hub trigger at (32,23) instead identifies event 3065, `darkwarp`. Script line 19692 names (26,69), on open terrain 0. Both raw records remain in the source review. The lab rejects the blocked destination and uses the script's coordinates, native (30,77). In Mesen, pressing left there deflected Julian to (26,68) instead of admitting him to the blocked cell. The ordinary south exit at (26,70) returns to hub (32,24).

The test substitutes a direct action for the checkpoint and uses (32,61) to leave for forest 592 at (12,58). Both far doors and the Floor 11 south door are test shortcuts to the hub. The test establishes a safe physical route. It cannot establish which checkpoint a story branch enables, how the remaster handles a forced arrival inside a wall or which scripts run before and after the jump.

## Placement

The [report](../research/maze/placement.py) separates the three linked test rooms from a cost model for the whole dungeon. It reconstructs the original image by reverting the write list and checksum fields, rescans the directory and checks the original bank. Reproduce the table with the ledger under `placement` in the JSON report. All ROM ranges there are byte offsets with an exclusive end.

**Trial image.** Enhanced SHA-256 `03ef2f885ba67bcf3e11e212bebb53dce9b79492b49296e0eb78719cfd1b4ce8` produced private SHA-256 `87ebb1ab4cae8139eae82010b28ebd05247d4e759f6d785768e76e8ec20acf93`.

* The allocator uses the smallest fitting verified shared mirror span, then the lowest offset. It stays within one bank's lower half from 40:2000 through 6F:7FFF, excluding banks 43, 44 and 4D. The current manifest digest must match each candidate. Two unchanged bytes on each side guard every placed block.
* The 22 allocations use 60,765 bytes plus 88 guard bytes. This includes the 57-byte selector at 53:6FC5 and 164-byte directory with records and exits at 53:5180. The three rooms replace 767 additional bytes of hook and graphics tables inside the first 4 MiB, excluding header checksums. The [builder](../research/maze/board.py) screens page groups, individual pages and palette rows against the original field definitions. Those references are only a subset of possible consumers.
* Mesen watches for guard reads and execution, unexpected consumers of data ranges, incomplete reads, wrong source banks and wrong endpoints. It verifies actual decoded planes, action flags, terrain, palette and all five graphics pages at the sampled views. Static digests and observed reads cannot establish that a mirror, table row or hook is safe across every late map, alternate bank alias, event and processor.
* Floor 1 and Floor 11 share one copy of the first four compressed pages. In addition to the shadow tiles, the trial replaces 16 common patterns unused by both floors with the exact mixed-priority cutouts. A 32×32 backing plane supplies the missing pixels. Each floor retains its fifth page. A complete raster and mask comparison checks for changes. Sharing saves 16,421 bytes. All five pages still upload during forced blank on a load. There is **no common slot free across all 20 floors**. The two-floor choice cannot just be copied to the whole dungeon.

**27-room storage model.** The existing approved exports including the five revised memories and experimental edges cost 374,340 bytes. Literal terrain and numbered markers on the 22 route maps add 17,601 bytes. The count uses source grids before per-room movement adjustments. Memory-room terrain, changed priority tiles, backing layers, headers and pointers, code, events, actors, encounters, dialogue, animation and effects still need separate measurements.

| Measurement | Result |
| --- | ---: |
| Verified mirror candidates in this screen | 484,994 B across 1,466 spans |
| Model input | 391,941 B in 121 blocks |
| Largest-first placement, each block contiguous | 157,597 B of pages and 15,936 B of layouts unplaced |
| Hypothetical split blocks | 206 pieces, up to three per block |
| Two-byte length, three-byte successor and four guard bytes per piece | 1,854 B |
| Remainder after splitting | 91,199 B raw, largest span 863 B |
| Remainder after also charging a header and guards on each usable gap | 80,370 B before further constraints |

The contiguous test is a reproducible packing attempt, without an optimality claim. The split calculation uses the smallest fitting span or fills the largest remaining span first. It models byte capacity only. It has no linked reader, alignment or timing proof. The totals describe alternative layouts on the same starting image. They cannot be added to the trial allocation. **Permanent fit remains open.**

## Verification and limits

The [Mesen routes](../research/maze/traverse.py) cover 11 loads and 721 position checks including the separate short return. The hub case includes a blocked westward move, the checkpoint shortcut, the deflection on Floor 1, the south return and ordinary room 592. The two direct starts follow shortest four-way paths to the far doors, checking each of 110 and 481 steps. The suite checks 50 full custom views against the revised reference and moving sprite and captures two additional forest views. This samples a subset of connected cells.

With revised art, loader entry to full brightness took 77 frames from the hub to Floor 1, 76 on the return and 140 into the ordinary forest. The return previously took 72 frames. The short return took the same 76 frames as the long route. Direct Floor 11 Continue took 154 frames. Custom field samples peaked at 1,222 DMA bytes and reached RTI by line 242. Floor 11 left 8,192 bytes above the measured planes in bank 7F. These values describe the measured field paths only. They include neither a future split reader nor the full event load.

* **Ordinary save and NG+.** In paired stock and trial runs, a valid opening donor stays intact while slot 2 receives an ordinary or NG+ save. The ordinary forest fixture removes roaming objects for the save check. The NG+ route uses the original generated donor. The field and lead position must agree. Two additional unmodified Enhanced runs with identical starter bytes exposed a varying high bit of `wSnapshotPace` at FB10, packed offset 1973. Both values occur on the unchanged build. Compare the entire page except this bit and the independently verified core and page checksums. The ordinary menu comparison reports sprite animation differences and checks outside the sprite.
* **Battle.** An independent controller run plays the ordinary Julian opening and first battle. The comparison covers 127 field/battle samples, 119 samples of F000–F0FF and F300–F5FF, and all 18 hits including frame, target, prior HP and damage. The encounter and return views match. In the first paired run, seven of 25 adjacent frames around a floating number differed within x 164–179 and y 143–158. The digits varied between unchanged runs too. All 25 popup frames matched on the fresh paired repeat. During the visual follow-up an experimental per-sprite hook changed the timing of hit six and left only 17 hits in the replay. Removing it restored 18 hits. The terrain-based revision matched all hit frames and state samples, with differences confined to the floating number on 13 of the 25 frames. The test reports every changed frame and fails for changes outside the bounded popup region or any changed hit or sampled state. Full video identity remains unproven.
* **Regression.** The previous [8G1c](phase8g1c.md) replay passed its 92 frame checks and 12 loads. Core, English, Phase 8, 8C1, 8C2 and Enhanced unit suites passed. The Japanese byte match, English and Enhanced builds and menu tests, feature-off comparison, independent BPS checks and Enhanced integration passed. SHA-256 checks of all three normal ROMs and both patches matched their pre-trial values. All three prepared launcher scripts passed syntax, private profile and file pairing checks. The gallery links the longer routes. The additional short return has its own evidence in the report. This is targeted Mesen coverage. The complete release suites, GUI interaction and physical hardware remain untested here.

## Next gate

Proposed **8G1e**, pending discussion.

1. Prove a bounded split reader with actual compressed pages, layouts and cells on disposable media. Exercise breaks inside commands, truncated lengths, loops, illegal successors and exact end reads. Compare contiguous decoding, WRAM, graphics, load time and guards. Try stamp compression or a separately confirmed relocation if fragmentation remains expensive.
2. Reconcile candidate owners and aliases. Cost a common dictionary refit or reversible local edits for every floor. Include memory scenes, pointer tables and headroom for scripts, encounters, text and effects before proposing any reservation.
3. Test one event-driven hub jump and return with the same safe arrival, including cancellation and a bad destination. Review save rejection and recovery, ordinary rooms, the alternate core and v5 interoperability before production integration. Keep the fast direct starts alongside a future natural route.

After that review, finish map and script integration before [8G2](phase8-roadmap.md). The first story segment covers Anna, Sphinx, the first five floors, Khalid's memory, Pale Nymph, the necklace and the checkpoint. This milestone creates no story progression, release patch or permanent reservation.
