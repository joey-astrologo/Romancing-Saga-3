# Phantom Maze integration · 8H3d

**Private playtest, review complete.** The summit concludes the Maze. All eight leads see the memory of Sarah in Sinon. The conversation after returning to the summit depends on the protagonist and the companions present. Keep the quiet pauses during the baby scene and Katarina’s short response. The [remaining work](phase8-roadmap.md#next-goal) includes the two performance observations below.

## Quick playtest

Open `build/phase8/maze-integration/index.html`. Copy the folder path into Finder’s Go to Folder (⇧⌘G), then double-click a launcher. Choose **Continue → slot 1**. Save your own progress in slot 2. Quit Mesen before changing launchers. The guide includes a checklist and screenshots.

1. **53-yama-sarah.command** starts directly in front of Yama. Press A, then use Scattered Petals under Gekkabijin with each fighter. Repeat until he falls. Listen during the baby scene for three quiet pauses and the separate eclipse effect. Check Sarah’s response and one Master Ring.
2. **65-yama-katarina.command** shows the short version of the return conversation. Check that the last speaker finishes cleanly before the award.
3. **57-summit-cleared.command** skips the fight. Walk north through Yama’s spot, return to the hub, save, reload and select Point 4. Check that neither boss returns and that you still have one Ring.

For the whole route use **66-lance.command**. Ask Anna about the dream serum and accept. Walk left and down to leave the house. Use X outside, then X again to zoom out. Choose the Pidona region and Phantom Maze. This party has already completed the dream prerequisite and closed all four Abyss Gates.

Use **54** to check defeat and Continue, **55** for a full bag, **56** for full storage too, **58** for the outstanding claim, or **59** for a missing memory. See the [summit guide](phase8h3.md) for the original starts. The fast parties have boosted equipment, 930 HP and level 50 weapon skills. They are for reaching scenes quickly. They do not measure normal difficulty.

### Eight finale starts

| Launcher | Lead | Return dialogue windows for this party |
| --- | --- | ---: |
| 52-yama | Julian | 13 |
| 53-yama-sarah | Sarah | 14 |
| 60-yama-ellen | Ellen | 12 |
| 61-yama-thomas | Thomas | 11 |
| 62-yama-khalid | Khalid | 12 |
| 63-yama-mikhail | Mikhail | 2 |
| 64-yama-monika | Monika | 2 |
| 65-yama-katarina | Katarina | 2 |

The counts come from the resolved response scripts. The [source comparison](../research/maze/summit_trace.py) checks 105 lines across 96 valid lead and companion combinations. The eight emulator victories use one party per lead. The [fixture generator](../research/maze/integration.py) reorders the party and uses Monika’s boosted equipment and stats for Mikhail and Katarina. It sets their own IDs, names and portraits and removes the duplicate reserve. The [previous adaptation limits](phase8h3.md) still apply, including default English names and field lighting for the eclipse.

## Sound and cartridge changes

The local reference requests effect `E_221` at lines 25350, 25391 and 25417 with separate stop commands. It uses `E_084` for doors. The earlier adaptation used native 84 for all three baby cues. The 3,072 original SFC events contained 56 distinct direct effect values, none above 202. That search did not establish a matching cry. I chose quiet pauses until a suitable effect can be verified. The eclipse at 25438 still uses native 169. The [event code](../research/maze/eclipse.py) keeps the same byte lengths and nominal waits of 45, 45 and 30 ticks. Exact scene timing can vary with input and command scheduling.

The [Mesen probe](../research/maze/integration_audit.py) recorded these native requests in the sampled sections. It checks the commands sent to the sound engine. Listening on the target setup remains useful.

| Section | Effect numbers in order |
| --- | --- |
| Khalid, opening portion | 169 |
| Dining room | 90, 90, 8, 169 |
| Boy, opening | 169, 84, 84, 84, 84, 169 |
| Boy, later sequence | 84, 84, 169, 139, 169, 71 |
| Woodland | 169, 169, 71 |
| Sarah, previous summit | 169, 169, 84, 84, 84, 169 |
| Sarah, integration | 169, 169, 169 |

The opt-in build compares the entire 8 MiB image to the rebuilt [8H3a–c](phase8h3.md) control. Only nine event bytes and eight checksum bytes changed. The runner also checks room layers, palettes, dialogue, 80 encounter groups and 178 patrols. Room verification covered 27 rooms and 47 renders. The Temple and Woodland depth checks covered 1,596 and 490 frames respectively.

## Progression and saves

- **Connected run.** [Snes9x](../research/maze/journey.py) started from the same generated Lance battery as 66. The controller read frame snapshots and sent button presses. There were no save states or live memory edits. In 191,900 frames it accepted Anna’s offer, selected the regional marker, entered the hub, crossed all 20 floors, collected four sets of 12 fragments, visited the memories and interlude, and reached the summit. The 25 battles included all six bosses at starting HP of 7,200, 4,500, 8,600, 11,600, 12,600 and 65,535. It defeated Yama, saw the eclipse and received one Master Ring. The first battery write was the menu save to slot 2.
- **Departure and return.** A cold load of that save went via the hub to the world map, reselected the Maze and returned through Point 4. Both bosses stayed gone and the Ring count stayed at one. Separate tests registered each relay, saved in the hub, cold-loaded and selected the latest destination. The four destinations were rooms 902, 906, 912 and 917. Point 2 also covers a deferred interlude.
- **Gate conditions.** The [native flag replay](../research/maze/closures.py) checked 192 paths across all 24 closure orders, both initial counter values and the Gwayne and Mikhail alternatives. Six Floor 10 tests used resulting packed values and checked them again after saving and reloading. The relay held at zero through three closures. Four closures allowed the interlude. A separate sweep tested all 16 counter values. The Lance start has the completed flags already. The replay exercises the original victory flag instructions separately from the journey. The dream quest and four Fiend battles were not played from the beginning.
- **Finales and recovery.** Each lead won against full-health Yama in Snes9x, visited rooms 917 → 41 → 917, entered the expected live response code, retained the party, received one Ring and cold-loaded the menu save. Mesen also completed Sarah’s sequence. All six boss loss tests reached Continue and restarted with full boss HP and no victory credit. Full-bag delivery, a deferred claim when storage was full, repeated crossings and four missing-memory cases were checked separately.
- **Repeated New Game+.** The unedited slot 2 finish supplied three consecutive imports through the normal preview and save menus, in order 2 → 3 → 1 → 2. Each selected the intended donor, wrote only the destination generation and cold-loaded the fresh opening. Maze discovery, progress, reward state and Gate progress reset. The item totals for F2, F6, F7, F8 and F9 were 1, 1, 1, 7 and 1 each time. Six of the Expert Rings came from the equipped test gear. The Master Ring never multiplied.

## Original adventure and performance

The [comparison tests](../research/maze/integration_checks.py) selected an ordinary Anna response before and after eligibility without discovering the Maze. All eight opening parties and positions matched ordinary Enhanced. Its saves loaded on both builds. Seven opening batteries matched byte for byte. Mikhail’s differed in two checksum bytes and moving court actor data, and matched the previous Maze build exactly.

**Forest timing remains open.** The first battle agreed through frame 16,400 on the sampled state, party and 16 damage records. A few captured frames differ around the floating numbers. With the same input, the second roaming contact was first observed at frame 16,500 on both Maze builds and 19,000 on ordinary Enhanced. The two Maze builds agreed on 127 state samples, 119 party samples and the hit schedule. All three were back on the field by frame 20,900. This timing difference predates the cue change. Its cause is unresolved. These checks cover openings, selected battles and optional dialogue, not a complete original campaign.

**Sprite limits.** Across the six integration samples, 21,657 field interrupts finished by scanline 253. The maximum observed duration was 39,116 master clocks. No field sprite overflow was recorded. The stable Yama frame used 15 of 20 blocks and matched all 60 cells. During Sarah’s fight Mesen flagged 144 frames over the sprite range limit and 185 over the tile fetch limit. The earlier control also reached both limits (101 and 133). All flagged integration frames were in battle. Runs can differ in battle duration and effects. The counters alone cannot establish visible clipping or compare rates. A clip with the attack name would help if flicker is visible. Physical hardware and controller feel remain untested.

## Capacity

The protected mirror pool totals 484,992 bytes. Payloads occupy 462,642 bytes. Guards and allocation constraints leave **15,703 usable bytes in 670 ranges**, with 1,472 bytes in the largest. Static checks and sampled room, forest, court, Continue and NG+ traces found no conflicting accesses.

| Separate experiment | Estimated usable bytes | Largest range | Tradeoff |
| --- | ---: | ---: | --- |
| Current build | 15,703 | 1,472 | No new decoder |
| Share seven contained event records | 16,639 | 1,472 | Saves 936 usable bytes while keeping the largest range |
| Phrase coding for 148 compatible bodies | 19,806 | 515 | Gains 4,103 bytes after reader, table, scratch allowance and guards. A separate emulator test checked the reader |

A host-only compression round trip over 139 individual streams reduced 333,402 bytes to an estimated 272,496 before a cartridge decoder, buffers or timing costs. These alternatives are independent. None ships in the playtest. Keep the existing layout for now. If space becomes tight, sharing identical data first preserves room for larger routines. No scenery was cropped.

## Reproduce and inspect

The integration run passed. Separate runs of `make test-enhanced` and `make test-english` passed 16 and 47 tests respectively. The existing Japanese Rev 1 image, [English image and patch](english.md) and [Enhanced image and patch](phase8f4.md) match their recorded digests. No release files were generated.

Run `make test-phase8h3d` for the 130 offline checks. For a new private session use the [local prerequisites](phase8g2.md#reproduce) and the Enhanced build, WLA-DX, Mesen and Snes9x. Set `ROM`, `MESEN_BIN` and `SFC_CORE`, then run `umask 077` and `MAZE_JOBS=6 make phase8h3d`. The [runner](../research/maze/summit_run.py) can reuse verified emulator observations for matching inputs. It generates a new session without replacing prior profiles or batteries.

The private output directory `build/phase8/maze-integration/` contains the checklist, captures, `checks.json` and `report.json`. The report includes controller input digests, comparisons, timings, the launcher folder and seed hashes. All 67 starts cold-loaded. The launcher audit checked separate live and frozen batteries and copied SNES Port1 and Port2 settings. For this review an additional Mesen run booted copies of the eight exported finale batteries and verified the correct leader and Yama interaction. Its local observations are in `disk.json`. Keep these generated files and saves local.

| Image | SHA-256 |
| --- | --- |
| Ordinary Enhanced | `03ef2f885ba67bcf3e11e212bebb53dce9b79492b49296e0eb78719cfd1b4ce8` |
| Summit control | `fe85ec280c562d5a83e99125da490bc955df18ed2bd96fddba553c054f0593d3` |
| Integration | `8be51dbf5bef13355bbdc373b186f0099ae83d6e1ab18ac922bf441075c01f29` |
