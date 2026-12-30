# 8G2h–j, 8H1a2 and 8H4a · Phantom Maze study

[Playtest](phase8g2.md) · [Earlier review](phase8g2-review.md) · [Second relay](phase8h1a.md) · [Roadmap](phase8-roadmap.md)

**The playable chapter still ends at Point 1 on Floor 5.** The strongest reason to revisit the first chapter is movement. The SFC enemies actively pursue the player. The corresponding remaster orders describe patrols. Try those routes before adjusting encounter counts or adding immunity.

## Morning playtest

Use the existing `build/phase8/playtest/episode-nmh47nty` folder. Choose **Continue → slot 1** and use a spare slot for a checkpoint. Each launcher retains its own progress.

1. **01 Map**. Leave south, then look near Fort Edessa on the Pidona map. Play through the Sphinx and the five floors. Pay attention to consecutive fights and whether a moving player can avoid them, especially on Floors 4 and 5.
2. **05 Khalid**. Decline, pause on the landing, then save and retry. After winning, check the necklace and the route north. **06** and **07** change Khalid’s role. The Courtyard itself is scripted.
3. **11 Relay** and **12 Resume**. Try staying, returning, Point 1 and cancellation. Point 1 should return to the Floor 5 side.

Open `build/phase8/maze-study/index.html` to compare the two latest walks with the patrols. Select a floor and toggle routes, solid dots or rings. The diamond on Floor 5 shows distance to the nearest prescribed path. It has no effect on play.

## Reproduce

With the [prepared inputs](phase8g2.md#reproduce), WLA-DX, Mesen and Snes9x, run the following from the repository root.

```sh
make test-phase8g2-study
make phase8g2-study
```

The first command runs 84 offline checks including 12 new controls. The second includes those checks, the 27-room audit and [the private study](../research/maze/study.py). It verifies the original chapter, paged test and capacity image by digest in memory. It requires no playtest install. Use `MAZE_JOBS=1` through `8` for independent cases, default 3. `MAZE_COLD=1` requests fresh Mesen traces. Keep `build/phase8/maze-study/` private. Logs and scripts can include complete disposable save packets.

* `report.json` contains all five experiments. `walks` holds contacts, trace digests and optional `previous` results from the two pinned earlier traces. `maze-expedition/` inside this study holds the new connected walks. Mesen caches require matching inputs and trace digests. Connected walks use normal randomized power-on memory. A new walk can take a different number of frames or battles.
* `tests/` holds the generated opening and boot control. The Julian fixture sets one walking animation bit before checking its digest. The connected walk uses the earlier standing pose. `fixed/` uses Mesen’s AllOnes startup for the six short probes. Each embeds its generated battery once at reset, samples every other frame and verifies every battery byte at the end.
* Snes9x runs fresh controller tests and WLA reset harnesses. The latter stage specific inputs on disposable copies. None of these targets installs a patch, changes a launcher or uses a player save. The measurements below describe this review.

## 8G2h · Why the Courtyard return feels busy

[Patrol checks](../research/maze/patrols.py) join the supplied map records to `r3action` labels `move_data300` through `323` in hexadecimal. Counts by floor are 6, 8, 4, 8 and 10. All 36 set speed 0, loop over absolute targets and jump back. None uses the separate `approach` command. Floor 2 script 306 has nominal speed 1 before the explicit speed order.

The managed evidence uses MethodDef rows and decimal offsets. Rows 6789 and 6085 transfer the movement ID, 9916 constructs the hexadecimal label, 9697 dispatches, 9730 tests Y before X and waits for movement, and 9761 sets speed. Rows 5807 and 5788 give table entries 1 and 2 at indices 0 and 1. These are engine counts. No conversion to SFC frames is established. Rows 5791 and 6122 link type 40 hex to contact in either direction subject to field checks. L16364 and 10213+74 support hiding the triggering actor. Fresh setup and restoration of saved NPC coordinates take different paths in 6085. Exact remaster respawn timing, blocking and contact frequency still require direct observation.

The current chapter retains starting cells, facing, graphics, group and a speed bit. Its four [SFC scripts](../src/code/actor_tasks.asm) 165, 167, 172 and 175 all use the same 16-byte program at F8:E8B0, E8CD, E922 and E982. [Task 01 wanders and 06 pursues](../src/code/actor_ticks.asm). The [proximity test](../src/code/actor_proximity.asm) switches at 10 cells on each axis and switches back outside 15, with a one-unit asymmetry. This is a rectangular test.

| Idle landing in SFC cells | Closest remaster route in cells | First idle frame | First battle | Delay in frames |
| --- | ---: | ---: | ---: | ---: |
| Floor 1 (30,77) | 4 | 1,024 | 1,850 | 826 |
| Floor 5 (41,77) | 6 | 1,006 | 1,508 | 502 |
| Courtyard refusal (41,51) | 14 | 2,626 | 2,916 | 290 |
| Courtyard win (41,51) | 14 | 9,344 | 10,328 | 984 |

No directional inputs after landing. Ten enemy slots returned in both Courtyard cases. Only refusal retained the memory actor. Slot 5 switched to pursuit at frame 2,732 after refusal, slot 9 at 9,790 after victory. Both were exactly 80 position units north. A pulses advance the victory sequence. Delay measures the sampled field state to battle entry, including any transition.

On Floor 1, six symbols dropped to five and four after victories. The second battle began just 78 frames after the first settled. Four remained through frame 11,500 in place. In the separate hub loop, six returned at 8,094 and another battle began at 8,292. The respawn assertion counts kills before leaving and tracks subsequent fights separately. All six fixed probes reproduced the same state transitions, positions and battle frames in a second cold run.

| Mesen walk | Frames | F1 | F2 | F3 | F4 | F5 | Total | After Courtyard | Gap over one cell |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Playtest | 64,786 | 1 | 3 | 1 | 3 | 2 | 10 | 0 | 4 |
| Paged | 73,690 | 3 | 2 | 2 | 2 | 4 | 13 | 0 | 4 |
| Earlier playtest | 105,211 | 1 | 2 | 1 | 5 | 8 | 17 | 3 | 6 |
| Earlier paged | 81,117 | 2 | 1 | 1 | 4 | 6 | 14 | 2 | 5 |

Bosses excluded. Gap is the minimum Manhattan distance from the player’s sampled battle cell to any prescribed path for that group. It cannot identify the attacking slot or exact collision point. These runs show substantial variation within the same build. They provide no reliable comparison of reader speed or remaster difficulty.

**Next experiment.** Encode 296 targets as 298 axis steps with a high bit for Y, a seven-bit coordinate and one length byte per patrol. The first and repeating paths round-trip over walkable cells, including mixed-axis targets 30E and 30F and different opening positions for 305 and 323. Cost is 334 bytes plus 72 for a proposed offset table, before guards, code and live state. Test collisions, waiting, off-camera updates, re-entry and the Courtyard before adopting it.

## 8G2i · Party, repeat visits and inventory

[78 controller trials](../research/maze/visits.py) use eight actual New Game openings and first saves. Copies stage position, local actors, progress and a necklace for the completed relay fixture. Inputs after loading use the controller. These are segmented checks.

Each opening checks arrival dialogue, Khalid’s role, refusal, saving to slot 2, cold Continue, the retry scene and two hub visits followed by another save, cold Continue and a third Point 1 visit. The roster stays intact. The relay retains 12 fragments, progress 3F hex and one necklace without reviving the guardian or memory. This includes Mikhail with Khalid and solo Katarina.

A separate battle per opening borrows the quick-test gear and stats for occupied seats. Seven parties won and received one necklace. Solo Katarina lost with repeated basic attacks. Reload restored the pre-fight state without credit and started a fresh 4,500 HP Nymph. This establishes a retry case. Party balance and solo victory remain open.

| Initial F6 bag / warehouse | Bag rows | After winning and cold Continue | Result |
| --- | --- | --- | --- |
| 8 / 0 | full | 9 / 0 | Existing stack |
| 9 / 0 | full | 9 / 1 | Warehouse |
| 9 / 9 | spare and full | 9 / 9 | One pending award in either case |
| 0 / 8 | full | 0 / 9 | Warehouse |
| 1 / 9 | spare | 2 / 9 | Existing stack |

A spare row does not bypass the item cap. Both pending cases keep progress 4F hex. In a copy of each saved state, freeing one warehouse unit and talking again restored 9 / 9, changed progress to 1F and removed the claim actor without another battle. Consider the same pending-claim approach for the future Mage Ring once its own limits are verified.

## 8G2j · Keep compression experimental

[Host packer](../research/maze/phrases.py) · [Native expander](../research/maze/expand.asm) · [Previous accounting](phase8g2-review.md)

The capacity projection includes the current chapter plus example readings for the Maze. Counting the extra end command per reading, 608 records take 72,346 bytes, or 58,425 for 515 distinct bodies. The paged library already shares identical records. Searching all 592 library bodies for exact contained spans saved only three payload bytes through two aliases. Repacking also changes fragmentation.

| Capacity projection | Usable bytes | Largest contiguous span |
| --- | ---: | ---: |
| Existing paged | 38,108 | 14,094 |
| Contained spans | 38,143 | 14,094 |
| Phrase estimate | 59,391 | 14,094 |

The alternative replaces frequent byte pairs in sorted, unique speech records and flattens the dictionary. Each token indexes one of 256 offset words. No recursive expansion runs on the console. Encoded bodies cost 34,743 bytes. Add 1,276 for the table, 72 for the reader, 1,030 for sizes and a provisional 256 for integration. The 37,377-byte total needs 2,076 more for guards around 519 allocations. The existing five-byte index, non-speech records, other owners and bank constraints stay fixed. The best-fit model gains **21,283 usable bytes**.

Both Python and a reset harness expanded every record to its original bytes. The WLA reader used temporary banks and wrote a continuous comparison stream at 7F:0001. It checks lengths, both output canaries survived and a deliberately undersized destination was refused. Frame 480 was the observation deadline. The table is trusted. This measures correctness and storage only.

Prefer the paged reader for review. Defer the phrase reader until needed. Prove space for the longest record (1,343 bytes) and 14 direct-page bytes, dictionary placement, event cursor lifetime across calls, interrupt safety, dialogue timing and worst-case latency before connecting it. The extra storage estimate grants no new allocation rights.

## 8H1a2 · What the Gate count means

**Test for a stored value of at least 5 at the proposed seal.** L19921 in the supplied reference checks the inclusive range 0–4. [Managed evidence](phase8h1a.md#gate-boundary) explains the branch. In the successful native flag paths tested here, 4 corresponds to only three closures.

| Successful closures | Flag 140, high nibble of 7E:F4B0 | Projected seal |
| ---: | --- | --- |
| 0 | 0 or 1 | Blocked |
| 1 | 2 | Blocked |
| 2 | 3 | Blocked |
| 3 | 4 | Blocked |
| 4 | 5 | Allowed |

[Replay](../research/maze/closures.py) re-encodes and verifies the Japanese event bytes. Event IDs are hexadecimal, offsets decimal from the raw event start. These differ from catalog offsets after processing. Entry events 6C3, 61A, 69B and 57F correspond to flags 136–139. Each checks flag 140 for 4 at +30. Each winning path sets its individual field to D.

* Ordinarily 743+19 skips the increment at +54 when the aggregate is already 1–15. Victory adds one at 749+16. On the fourth branch 74B+17 adds one instead.
* 749 calls 746. If Bune is still at zero, the individual Bune state can advance to 1 with the Mikhail flag C or 2 otherwise. A nonzero individual field alone is insufficient evidence of a closure.
* Gwayne’s route sets the Bune field in 6EB+66. The range test at +72 selects 6EE+27 for the fourth. Otherwise +93 increments, +95 tests for 1 and +98 increments again on that result.

The WLA fixture executes the [native range test, assign, increment and flag accessors](../src/code/event_logic.asm) at C0:2F5F, 3051, 3069, 370D and 3727. It stages original command operands at the pointer in direct page 78, uses inline 4D stops to distinguish the resulting cursor and follows the selected flag slices. The seal predicate itself is a synthetic test. No seal or progression write was added to the game.

All **192 chains** cross the 24 orders, two initial states, both Bune routes and two Mikhail states. Five snapshots per chain check all four individual fields, aggregate, neighboring flag 141, surrounding bytes F4AD and F4B1 and Maze progress F505. All 16 neighbor values occur across the orders.

This isolates successful flag transitions. It does not establish that every combination is playable. Full events, cancellations and losses, later changes beyond 5, Sarah, the Boy detour, a full party, NG+ and leaving to unlock the seal still need campaign tests. Keep a route back available and never advance Gate progress from the Maze.

## 8H4a · Yama at the 16-bit limit

**Recommend 65,535 HP with carry-aware healing for a future encounter.** This is 1,131 HP (1.70%) below the supplied 66,666. Truncation would leave just 1,130 HP. A bare 65,535 assignment is unsafe.

[45 native cases](../research/maze/vitality.py) run on isolated copies of the ordinary Enhanced base. C2:055F and C2:19BD locate and expand enemy 12 using neutral scaling. The original 25-byte profile at FE:3F8B + 25 × 12 has 14,662 HP. The experiment substitutes only its HP word and, where listed, the healing guard. A future integration must scope the profile to the encounter and separately review the shared guard.

| Case | Observation |
| --- | --- |
| Stock [RestoreCombatHP](../src/code/battle_damage.asm) at C2:A40E | At maximum, healing 1 rolled to 0. Draining 250 rolled to 249. The compare loses the carry from addition. |
| Guard at C2:A444 | Six bytes after ADC check carry first. Carry reloads max. Otherwise compare, store below max or reload max. Same footprint. Exact equality, smaller maxima, zero requests, the 999 cap and overflowing sums passed. |
| Drain | Native damage reduces a second actor from 900 to 650. The harness advances the result pointer and C2:A3EF heals the attacker. Both result amounts and the cap were checked. |
| [Damage and defeat](../src/code/battle_damage.asm) | C2:9A53 handles both sides of 32,768, exact and excess damage. Six 9,999 hits leave 5,541, then 5,540 leaves 1. The last point clears HP and LP and removes the enemy. C2:9D8A records victory. |
| [Critical status](../src/code/battle_specialties.asm) | FE:E532 tests strictly below the truncated quarter. 16,383 is outside and 16,382 inside. |
| [Periodic effects](../src/code/battle_periodic.asm) | C2:D72E damage took 999. C2:D778 computed 6,553 recovery. The heal request caps at 999 and the guard holds max. |
| [Encounter HP cut](../src/code/battle_roster.asm) | A forced enemy call at C2:126F leaves 64,880 at 10% and 64,881 at 50% because only the low product word is divided. Observed callers initialize party members. Keep this routine away from large enemy totals. |

Exact HP requires extra encounter state and consistent wider arithmetic for every consumer, including crossing the 65,535 boundary in either direction, critical checks at 16,666, phase changes, healing and KO. A second life risks losing overkill and firing defeat effects early. The capped option avoids that complexity. The guard changes a shared routine in the experiment only. Check other enemies, party healing, scaling modes, actual drain hit resolution, AI, transformations and victory rewards in an encounter-level trial before adoption.

**Stop here for playtesting.** No changes to ordinary builds or the installed chapter, no Floor 6 implementation, and no balance adjustment.
