# Phase 8C1 · Enhanced ROM allocation and compatibility

[Plan](../PLAN.md) · [Development](../DEVELOPMENT.md) · [Bank budget](phase8c1-banks.md) · [Hardware, SRAM and CPU](phase8c1-board.md) · [Roadmap](phase8-roadmap.md)

**Historical allocation study.** [8C2](phase8c2.md) used the original grant. [8F](phase8f.md) separately checked two interior owners in 44 with real menu and combat consumers. Keep the original study accounting below for comparison.

**Original recommendation.** Keep the 8 MiB English ExHiROM architecture. Set aside one **16,384-byte research allocation at 4D:1400–53FF** for cold code and local data. Prefer independent **32 KiB** SRAM for the Enhanced edition. The starting use case is recovery from a valid unfinished save. This phase implemented no gameplay, import, migration, production save format or Enhanced build target.

The evidence supports the next bounded experiment. A universal guarantee over arbitrary indirect pointers, future English edits and physical cartridges is unavailable. The production ledger still assigns every byte. Do not treat the other 55,040 perturbation bytes as available.

## Baseline and reproducibility boundary

On `phase8-remaster`, the [8.1 projections](../research/baseline.json) reproduced, including 1,497 screened intervals and the 71,424-byte combined substitution. The ownership, native, resource and cross-core reviews, fresh English link, patch checks and 58-report English integration gate passed. The original and generated files were checked again after the experiments.

| Input or output | SHA-256 |
| --- | --- |
| Japanese v1.1, headerless and matching 4 MiB rebuild | `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897` |
| Integrated English 8 MiB ROM | `44b222d1e104e456519f14ead5803641cd0efb63c402b5ea513f420b4704fedd` |
| English BPS | `9eb993a0b05657542f63ba8c9149475e27297ed189e680fbb0118d3c3516dab3` |

These are the original research hashes. The [English menu update](english.md#english-menu-update) supersedes them. The [allocation manifest](../research/c1/allocation.json) now pins the normalized English ownership ledger, including each interval digest. It specifies half-open physical intervals in hex. The table below uses **inclusive CPU addresses**. These three low windows each have one bus representation. Their upper-bank counterparts C0, C4 and CD point to the primary ROM. The low halves of 00, 04 and 0D have system devices or other non-ROM mappings. The [decoder](../english/layout.py) was checked on all 256 possible banks at both ends of each trial.

## Selection and ownership

| Candidate | Bytes screened in substitution | Corresponding primary ownership | Disposition |
| --- | ---: | --- | --- |
| 40:2000–7FFF | 24,576 | C0 instructions 23,919, tables 628, opaque 29 | Hold all. The containing shared interval is 401B8A–40FF0C. The bank also supplies reset and vector paths, alias execution and English hook copies. |
| 44:0000–5EFF | 24,320 | C4 instructions 23,770, tables 534, opaque 16 | Hold all. Mixed code and local tables, bank start boundary, archived English intervals beginning at 445FBF. |
| 4D:0000–57FF | 22,528 | CD field graphics 21,440 and explicit duplicate 1,088 | Prove the graphics readers and English event consumers independently. Keep 5,120 bytes at the front and 1,024 immediately below the first English event. |

Only three 8.1 screened runs reach 16 KiB individually. Their full lengths are 25,718, 24,511 and 22,528. The smaller study ranges above were preserved so the earlier results remain comparable. In 40 and 44 the original CPU owners still have many bank-relative readers, including jumps through local tables. The tests give no positive reason to disturb these banks first. The 4D choice has a narrower set of known consumers, a direct decompression oracle and room for guards on both sides.

**Release standard.** Require one shared mirror in the pinned manifest, distinct canonical primary backing, no header, replica, reserved pool or unmapped byte, reviewed reader and address bounds, controlled before/after tests, an active-reader failure, tested mapping and a reversible change set. Narrow the grant to the demonstrated interior. Any newly observed read, change of owner, English dictionary movement, new selector, script overflow, changed table bound, unresolved state mismatch or new mapper result reopens the decision. Production release additionally requires replaying with the linked feature, preserving pointers and interrupt lifetimes and reviewing the remaining indirect risks. No search for a fill byte, absence of a callback or count of identical bytes suffices.

### Static investigation

[Reference audit](../research/c1/references.py) joins the linked Japanese listing, current English placements, WLA listing offsets and physical manifests. Private `references.json` retains source offsets, bank constants, indirect sites, block moves, potential transfer register sites, matching triples and tested bounds. Addresses in this paragraph are file offsets unless written as CPU addresses.

* Of 198,317 reviewed Japanese starts, 197,147 retain identical instruction bytes. Another 213 changed operands retain the opcode. These are conservative candidate starts. The remaining replaced starts are not assumed to be native code. The English pass verifies placement bytes for **2,133 assembly intervals** and recognizes 41,532 mnemonic lines (93,817 bytes out of 96,166). Embedded directives, linker gaps, partial lines, relocated fragments, separate name routines and generated data are not all source-level instructions. The surrounding raw scans and targeted resource checks remain necessary.
* Treat every long read as potentially two bytes and allow X through FFFF for long indexed addressing, including a base in the previous bank. No direct base in any trial bank appeared in the three instruction sets. The unchanged set had 137 MVN/MVP sites and 177 PLBs. English mnemonic lines had 245 moves and 215 PLBs. No decoded move named a trial bank, as source or destination. PLB predecessor screening found no immediate trial-bank load. PHK/PLB inherits the executing bank. A move sets DBR to its destination. Neither check resolves restored, stacked or computed bank values. The audit lists 4,874 unchanged and 65 English indirect sites. These are review queues, not 4,939 proven pointers.
* Little-endian triples in the full image number 25,382, 12,292 and 6,584 for the three windows respectively. They include graphics, text and unaligned operands. Of the 4D triples, nine start in an assembly placement. None there has an immediately preceding long opcode. All 144 event placements in 4D start at or above 5800. That bank has 132 separate terminator intervals and 81 shared intervals, with no named English assembly placement. The [army generator](../english/army.py) resolves transfer descriptors to art banks 51, 54, 58 or 7C. Restrict that conclusion to its generated transfers.
* **The previous-bank exception matters.** Four [marker readers](../english/asm/modules/render_74.asm) pass the conservative X test. Each compares the decremented cursor with an exclusive bound, branches out on carry, shifts right three times, transfers to X and performs an eight-bit load. The tool checks the actual instruction sequence and matches the exclusive end to the corresponding [marker allocation](../english/pools.py). None reaches 4D.

| Reader | Base | Cursor bound | Exclusive read end |
| --- | --- | --- | --- |
| 74:6F4C | 4C:4D40 | 5800 | 4C:5840 |
| 74:6F76 | 4C:B380 | 4400 | 4C:BC00 |
| 74:6FA0 | 4C:D3B0 | 3D40 | 4C:DB58 |
| 74:6FF4 | 4C:66A0 | 5900 | 4C:71C0 |

* The [selector](../english/asm/selector.asm) reads a 24-bit start and a bank-local 16-bit end. All 1,269 active entries reconcile to current event or title owners, 135 in 4D. Seven [gate records](../english/routes.py) read via [6B:094F](../english/asm/modules/hibiscus_gates.asm) plus the [two shadow paths](../english/asm/modules/dispatch_6b.asm) at 6B:0A7D set bank 4D independently. All nine start inside the correct owner and end at its boundary. The [marker branch](../english/asm/modules/dispatch_54.asm) subtracts 5800 and rejects underflow. Code and ordinary data in the trial must never be passed to that event decoder.
* In unchanged instructions, the exact 4D immediate is used for [landing sound](../src/code/transitions.asm), [enemy field index](../src/code/battle_enemy_stats.asm) and [trade caption](../src/code/trade_messages.asm). This does not settle split or calculated pointers. Keep the guards for word fetches and bank boundary cases. The [8.1 court overread](phase8-resources.md) at 42:265C is a real counterexample to assuming consumption always ends at the logical byte.
* **Positive graphics evidence.** The [native graphics test](../research/c1/planes.py) checks that the entire primary CD bank and the directory and field page sets are unchanged. The F9:AD00 directory supplies full bus pointers, including bank CD. All 47 compressed pages overlapping the trial round-trip. One extends beyond 5800 through CD:5A98. The experiment reads the full range of each source, including that tail, while the unindexed 1,088-byte duplicate is outside the release. The [C1 backdrop decoder](../src/code/battle_backdrop.asm) returned 47 matching 4 KiB buffers and the [field reader](../src/code/field_graphic_pages.asm) reproduced all 15 relevant five-page VRAM sets. Mesen observed 22,105 distinct source bytes in the CD range in each of three runs (control, 4D alone, combined). Neither native reader touched the trial. This demonstrates a continuing owner and a viable alternate copy to repurpose.

## Runtime evidence

The [variant builder](../research/c1/__init__.py) changes every requested byte with deterministic address-dependent nonzero XOR masks. Each window alone and the combined image use different masks. Both header checksums are resealed. Restore every candidate and reseal to require exact recovery. The earlier A5 trial supplies another pattern. The [research allocator](../research/c1/reserve.py) fills exactly 4D:1400–53FF independently, including both endpoints, and checks complete restoration. No test writes back to its input.

| Comparison | Coverage and hard checks |
| --- | --- |
| [Snes9x cold campaigns](../research/c1/campaign.py) | Eight protagonist paths plus three Loanne continuations across stock English and three independent window substitutions. 633,449 frames per image, 2,533,796 total. Check 4,666 complete WRAM and VRAM snapshots and 1,362 visible RGB samples per image, final SRAM, dimensions, story order, actor, army return, palace fight and route-specific arrival or save conditions. All matched. |
| [Mesen exact allocation test](../research/c1/openings.py) | Same initial reset state per pair, eight controller openings through the expected field arrivals. Check every byte of the 16 KiB backing after the state load. 79,740 frames per side. Exact WRAM, VRAM, SRAM, CGRAM, OAM and monitored traffic. No candidate trap. |
| [Mesen scenario matrix](../research/c1/matrix.py) | 76 paired scenarios, stock English against all three substitutions. Compare scenario event and execution logs, model checks, final CGRAM and OAM, monitored NMI count and transfer signatures. Use generated checkpoints, controlled encounters and forced branch inputs where the regression scripts do. |
| [Workshop reader](../research/c1/timing.py) | Four unlock masks at C5:A6C6, stopping at the renderer boundary. The same filtered offers on both images. Covers list construction only. Purchase and rejection paths use the separate menu tests. |
| [32 KiB gameplay and board tests](phase8c1-board.md) | Eight complete controller writes across four loaders, hardware-style MVN page and window sweeps, soft resets, cold processes, file-backed media, map failure controls and timed interrupt tests. |

The scenario breakdown is 6 menus and shops, 4 gear, 4 item, 2 sale overflow, 5 training counter, 8 lessons, 7 recruitment and roster management, 6 combat, 4 Commander, 5 tournament, 3 business, 2 military, 5 court, 4 orders, 8 persistence and 3 finale cases. They cover cancellation, full and poor inventories, party changes, reserve handling, failure, defeat, save/load and rejection of damaged data. The finale forces encounters on initialized maps. Victory assists the result and follows the movie, 101 requests, staff sequence and logo. The alternate encounter and defeat take separate routes. Ordinary load recovery is tested separately from defeat. This does not demonstrate an uninterrupted game-over-to-restart journey.

The [bus monitor](../research/c1/monitor.lua) traps CPU reads and execution across all three windows, verifies the loaded ROM backing, and reconstructs DMA at writes to 420B and 420C through banks 00 and 80. Forward, reverse, fixed, incrementing, decrementing, zero-length and wrapping cases are distinguished for MDMA. HDMA table banks and indirect source banks are conservatively flagged on enable. The 76 controls counted 197,696 observed interrupt-stub entries, 997,732 MDMA channel launches (205,554,028 programmed bytes) and 150,664 HDMA channel enables. The same counters and register summaries matched each substitution. The totals include repeated scenes and transfers during forced blank.

No candidate trap fired during the normal monitored scenarios. In a separate [active control](../research/c1/timing.py), actual code and data fetches plus deliberate MDMA and HDMA launches in **each** candidate triggered the monitor. The parser rejected the access. This covers the enable path, not every later HDMA table mutation, fetch, interrupt phase, register alias or arbitrary execution path. The aggregate signature is a lightweight divergence detector. It cannot replace exact bus tracing or proof of every indirect target.

## Display differences and limits

One initial Khalid replay differed in a hash over the full pitched Snes9x buffer. Such a hash includes unused row bytes. In the new capture the visible samples and the separately retained full-pitch hashes matched. The original discrepancy did not reproduce. Padding is a possible cause. The new check enforces dimensions and all active pixels and records any differences across entire rows separately.

For Mesen, 19 of the first 70 pairs differed when independently booted. These included random frame-zero WRAM, roll, field and animation timing differences. A common snapshot at the first reset opcode or the same generated room or forest state eliminated the machine-state differences. The monitor verifies the ROM backing after loading the state. The new menu comparisons use the [existing light verifier](../tools/menu_phase.py) for the animated room. It checks both poses, all 37 CGRAM samples and the complete reference frames. The English redraw hooks are mapped back to original sites for menu assertions only. The raw site trace is compared separately.

The finale runs expose a second effect. [Mesen's SNES renderer](https://github.com/SourMesen/Mesen2/blob/master/Core/SNES/SnesPpu.cpp#L445-L463) can skip drawing during fast-forward if less than 10 ms of host time has elapsed. CPU time can match while the exposed framebuffer shows an earlier picture. Three consecutive samples at 49 points gave the following historical results. Publication differences can vary by machine and load.

| Path | Different RGB samples, variant vs control | Different RGB samples, control vs control | Groups with no common picture, variant / repeat |
| --- | ---: | ---: | ---: |
| Win and credits | 16 of 51 | 14 of 51 | 4 / 2 |
| Defeat | 11 of 48 | 6 of 48 | 1 / 1 |
| Alternate | 22 of 48 | 15 of 48 | 6 / 3 |

The raw trace excluding the screen publication rows, every sampled full WRAM, VRAM, CGRAM and OAM image, event sequence, transfer signature and result matched, including a repeat of unchanged English. The final logo matched within the three publications. [A wider diagnostic](../research/c1/adjacent.py) sampled 13 consecutive frames around each of six points per route. Two groups still had disjoint frames, at win 4,800 and loss 2,100. One displayed a full active-picture brightness step.

The [synchronous check](../research/c1/synchrony.py) captures WRAM and VRAM at three consecutive frame starts around each sampling point. This adds host work before Mesen's skip decision without changing the game's cycle count, inputs or data. It requires exact equality of all 48 requested RGB frames (300 through 4,800 at 300-frame intervals on all three paths), 144 paired pre-render memory samples and the execution records. **All matched at the same frame numbers.** This resolves the tested differences. It does not compare every frame of a playthrough, audio, analog video, all party and inventory combinations, all branches of every event or every interrupt interleaving.

## Updated budget

The [bank-by-bank report](phase8c1-banks.md) preserves the [8.1 ownership audit](phase8-banks.md). Primary English owners remain 4,037,913 stock, 155,153 other and 1,238 padding bytes. All figures below partition the **second** 4 MiB once.

| Class | Bytes | Decision |
| --- | ---: | --- |
| English owners, replicas and explicit padding | 2,130,190 + 133,318 + 13,615 | Preserve. No credit for compressibility or padding. |
| Protected mirrors and unavailable windows | 1,351,464 | 14 protected bytes, 1,099,596 high alias, 186,318 mapper risk and 65,536 hidden. Some are mandatory. Others lack sufficient evidence. |
| Item dictionary growth | 24,576 | Keep 43:0000–5FFF for English edits. |
| Other screened mirrors | 469,717 | Still unresolved and fragmented. |
| 40 and 44 experimental windows | 48,896 | Hold until their own positive consumer proofs. |
| 4D guards | 6,144 | Keep both sides. |
| **4D research allocation** | **16,384** | One contiguous bank-local extent. No production owner changes. |
| **Total** | **4,194,304** | Includes all 1,917,181 shared mirror bytes. |

The prior 541,141-byte screen now contains the 16,384-byte trial, two held windows, guards and the 469,717-byte remainder. Of the remainder, 1,333 bytes are tails of the other two large runs. No other original interval reaches 16 KiB. If the 8.1 envelopes hold, another **164–396 KiB** requires actual qualification, relocation or compression. With 20% contingency that becomes roughly **200–479 KiB** beyond the trial. Other screened bytes alone fall short at the high end, even before fragmentation and reader exclusions.

| Planned use | 8.1 ROM envelope | Placement and next evidence |
| --- | ---: | --- |
| Foundation and unfinished-save rescue | 16–32 KiB | The trial meets the lower bound. Put bounded initialization, validation and save management here. Measure the linked native test and all trampolines before adding UI. |
| Full character inheritance | 8–16 KiB | Stream bank-local descriptors. Check hooks, dormant characters, reserve growth and event exceptions independently. |
| Items and equipment | 4–12 KiB | Prefer cold tables with long addresses. Keep the existing growth pool and measure name expansion first. |
| Maze geometry and navigation | 48–96 KiB | Use bank-local compressed resources and existing decoders with bounded input. Split by room. Test WRAM plane dimensions and loading time. |
| Encounters, bosses and progression | 24–64 KiB | Keep hot paths in FastROM where possible. Put infrequent setup and data behind reviewed entry points. Measure real battle lag and DMA. |
| Narrative and additional events | 80–192 KiB | Model encoded text, guards and markers first. Respect the event VM's 16-bit cursor and local end. Never put new events below the 4D marker base without a separately reviewed change. |

**The complete edition remains plausible within 8 MiB, with substantial work still required.** The trial alone funds only the smallest foundation. For another contiguous region, audit 44 first, including the archive boundary, followed by 40. In parallel planning, the [packing tests](phase8-resources.md) show the six help blocks going from 178,048 bytes to 52,716 with LZ, or 92,592 as tile dictionaries. The eight measured blocks together go from 277,804 to 70,514 with LZ, an upper bound of 207,290 bytes gross. The six are a subset. Take **zero** allocation credit until the reader, index overhead, random access, scratch, VRAM output and latency are proved. A small help block with an exact decompression and rendering oracle is the next fallback if 4D becomes unavailable. Revisit the largest text and map estimates with a real encoded slice before considering any mapping change.

### Save and memory decision

The [hardware matrix](phase8c1-board.md) supports 32 KiB as the experimental baseline. The original service consumes 2 + 3 × 2,730 = 8,192 bytes. It has no guaranteed spare byte. With the first 8 KiB protected, 32 KiB leaves 24,576 bytes, exactly six 4,096-byte pages. The [proposed page envelope](phase8-inheritance.md#proposed-save-contract-for-review) is 64 bytes of overhead, 2,730 base, 1,056 profiles and 246 other. This leaves no unassigned slack. There is no persisted 8C1 format. No original file should be opened for writing.

16 KiB passed the same loaders and showed no compatibility advantage. After the first 8 KiB it fits only two of the six proposed pages. An 8 KiB reduced rescue would require a separate decision on a valid donor, distinct empty destination, limited transfers and weaker rollback. Never silently choose it after detecting a mismatched board. For WRAM, no global reservation exists. Test 256–512 bytes of transient work in the next phase and prove lifetimes before using stock buffers.

## Reproduction

Use the repository root and an unedited, full private installation. The [8.1 setup](phase8.md#repeat-the-study) documents the pinned inputs, optional Python readers, original-game build and existing review toolchain. No dependency on a sibling checkout is introduced. Tested on arm64 macOS with Python 3.9.6, WLA 65816 and SPC700 10.7a, WLALINK 5.22a and the [identified emulator builds](phase8c1-board.md). Keep the existing `REVIEW_BIN` and `REVIEW_PYTHON` setup for the Phase 6 review.

```sh
make test-phase8 test-phase8c1
umask 077
unset ROM TRANSLATION_REFERENCE
cores="$HOME/Library/Application Support/RetroArch/cores"
export SFC_CORE="$cores/snes9x_libretro.dylib"
export ACCURACY_CORE="$cores/bsnes2014_accuracy_libretro.dylib"
export BSNES_CORE="$cores/bsnes_libretro.dylib"
export MESEN_BIN=/Applications/Mesen.app/Contents/MacOS/Mesen

make regression repack accounting
make review
make english-fresh english-regression
PYTHONPATH="$PWD/local/phase8/packages" make phase8-research
make phase8c1
make ci test-english
```

The first line is ROM-free. The 11 new unit tests also passed with file reads denied under build, private and local. Run the remaining commands serially. To repeat the full compatibility table, supply all listed libraries. Balanced and Performance are discovered beside Accuracy. bsnes 115 is optional if `BSNES_CORE` is unset. A smaller run supports only its recorded implementations. Other builds may change the known failure set. Investigate changed results before updating expectations.

* `make phase8c1-boards` runs the page, file, mapping, mismatch and 32 KiB controller tests after the current Japanese and English builds. `make phase8c1` includes those checks plus all required investigations and comparisons. The programs use standard Python, existing WLA and the isolated emulator workers. There is no install or gameplay step in this target.
* To repeat a component use `python3 -B -m research.c1.references`, substituting `pages`, `play`, `timing`, `planes`, `openings`, `campaign`, `matrix`, `synchrony` or `report`. The separate `adjacent` diagnostic reads the display report and logs any unmatched publication groups. It does not decide release. Recreate the matrix before the diagnostic.
* [Report generation](../research/c1/report.py) checks the baseline pins, ledger, bank partitions, fixtures, emulator identities, required tests and generated bank table. Keep all detailed evidence, including `receipt.json`, in ignored `build/phase8c1/`. Use ignored `local/phase8c1/` for optional run logs. Survey captures and long controller runs reuse verified keyed output. For a truly cold run use a clean private workspace or move the 8C1 output aside. Re-run the full sequence after input or tool changes. A standalone report reads existing measurements. The complete working set here, including optional diagnostics and early comparisons, used approximately 780 MiB under the ignored 8C1 build directory.
* [Offline tests](../research/c1/test_c1.py) reject misaligned, overlapping, out-of-bank, oversized, duplicate, reserved, wrongly mapped or unsupported requests. They check checksum rollback, guard bytes, wrap and fixed transfers, direct and indirect evidence, frame stride, alias corruption, header sizes and the precise historical auto-map exception. Positive native controls remain essential.

## Decision requested before 8C2

**Follow-up.** The proposed research limits were used for the [completed 8C2 proof](phase8c2.md). The original recommendation follows. See [decisions for 8D](phase8c2.md#decisions-for-8d) for the current gate.

Approve or revise the **32 KiB separate board and 16 KiB research reservation** for the [next goal](phase8-roadmap.md#decisions-and-suggested-next-goal). Decide whether a real console and flash-cart test is mandatory before player-facing release. I recommend requiring that evidence before promising reliable saves on those devices. Neither approval is needed to retain these research results.

For 8C2, start with a host transaction model and an isolated native harness. Test every donor and destination pair, incompatible input rejection, generation selection and wrap, interrupted writes through the final marker, reread validation, cold reopen, full media, rollback and immutable source bytes. Include known checksum limitations and primary versus backup selection. Track native space, timing, stack and work-buffer lifetimes. Keep stock 8 KiB validation in [the existing codec](../tools/persistence.py), [mapper](../english/layout.py) and [worker](../tools/review/retro_worker.py). Introduce a separate, size-aware board and media adapter only in the approved follow-up.

Eventually a single optional composition driver could apply named WLA sections to the verified English layout, pass the checked physical extents and pointer contracts into the linker, produce separate headers, board metadata and a distinct save namespace, then gate all three editions independently. The demonstration divides 16 KiB into 8 KiB long-call code, 4 KiB local data and 4 KiB long-addressed data purely to exercise the validator. That split is adjustable within the trial. No `make enhanced` target, gameplay changes, transaction implementation or migration belongs to this phase.
