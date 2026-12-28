# Phase 4 · Native engine disassembly

[Acceptance criteria](../PLAN.md#phase-4--expand-by-subsystem--complete) · [Development](../DEVELOPMENT.md) · [Progress](progress.md) · [Investigation queue](../analysis/queue.json)

## Reproducing the survey

Use the [private input](../DEVELOPMENT.md#private-inputs) and run `make survey`. This matches first, then captures the first 65 frames of the unassisted boot on original and rebuilt copies. Fresh Mesen homes isolate the runs. The capture cache key includes the image, script, emulator and route. `make regression` refreshes both. The [Lua observer](../tests/mesen/survey.lua) aggregates execution by bus PC, E/M/X, DBR and D. It retains the first register sample, count, first and last frames, and counts consecutive PC pairs. It resamples mode after width or bank changes. Flags and register values within a repeated context can vary. An edge into an interrupt stub is not evidence of a foreground call.

| Private file under `build/survey/` | Interpretation |
| --- | --- |
| `original/` and `rebuilt/` | Trace `survey.tsv`, provenance `run.json` and emulator diagnostics |
| `report.json` | Instruction contexts, source matches, per-bank counts, actual edges, calls keyed by callee, memory operand bases and queue |
| `candidate.asm` | Independently reassembled observations with reviewed symbols where known |
| `startup/candidate.asm` | Independent static prediction for reset, the first leaf and continuation through the long call at C0:0048 |

The [survey](../tools/survey.py) checks incoming and outgoing counts, ROM opcodes, widths, physical overlaps, known data exclusions, direct control transfers and WLA listing lengths. It compares sampled PCs, registers and transition counts across both boots with the [timing check](#boot-timing). No observation promotes itself into source. The [candidate emitter](../tools/pilot.py) deduplicates mirror addresses, preserves long bank identity, substitutes branch and call labels and checks actual assembled output against the input for every instruction.

`memory_bases` records an encoded base before indexing and DBR or direct-page context from the CPU. An address below 2000 in a low WRAM mirror is normalized to bank 7E. Indirect memory operations identify pointer locations. Use focused read/write hooks to establish actual effective addresses, indexed ranges or access timing. `calls` includes observed JSR/JSL and indirect calls. Jumps, returns and interrupts are separate in `edges`. `queue` contains unreviewed physical starts, direct successors absent from this route, observed indirect edges, non-ROM execution and the tracked follow-ups. A route cannot discover a wholly unexecuted island on its own.

## 4A · Analysis infrastructure

- [Opcode matrix](../tools/opcodes.py) and [synthetic corpus](../tests/opcodes.py) cover all 256 encodings twice. WLA assembles and links both operand-width configurations and the tests compare every emitted byte and instruction extent. This tests syntax and encoding. Execution semantics require separate tests.
- [Static traversal](../tools/flow.py) tracks E, M, X, carry, DBR and D. Conditional branches split, known carry prunes impossible paths, and status restores lose unproven widths. Unknown entry width, disputed ownership or a branch into an operand blocks emission. Unmodeled instructions with exceptional control flow stop the path. A call needs an explicit site, opcode, target and compatible entry summary to resume. Indexed transfers stay unresolved until identified separately.
- The [startup cross-check](../tools/frontier.py) verifies that the leaf at C0:0B98 ends at RTS with A8 and X16, checks the observed stack change and return to C0:0025, and follows both region outcomes through the C0:0048 call. It predicts 76 starts with 75 observed. Only the jump at C0:0045 is unobserved. The [opening analysis](phase2.md) separately checks the branch-heavy selector and the indexed dispatch. `make analyze` records all 48 word slots, retaining aliases and identifying 12 live ones.
- The first paired survey aggregated 1,028,703 execution callbacks into 1,290 physical starts covering 2,952 bytes, 1,345 distinct PC pairs, 37 call targets, 267 memory operand bases and 37 missing direct successors. Each trace occupied 93,451 bytes. At the Phase 3 baseline 26 of these starts overlapped reviewed source. The remaining 1,264 were candidates. The route reaches banks C0, C6 and FF, including a bank-zero mirror. The reports separate observed and accepted counts.
- [Synthetic controls](../tests/test_survey.py) exercise malformed traffic, disallowed data execution, call-site mismatches, width loss, aliases, word table limits, indexed bases and false targets. No global rule makes arbitrary return states or indirect targets safe.

The 4A checkpoint passed 40 ROM-free and 39 private tests, 512 synthetic WLA encodings, fresh paired surveys, the existing boot, dialogue and variant proofs, two cold matches, a warm rebuild and negative builds. Fresh and cached survey reports compared byte-for-byte. The matched ROM and accepted code totals were unchanged.

## 4B · Startup and handoff

Run `make opening` for the Julian controller route from cold power through event 846’s first pause. The paired captures, reassembled candidates and index live under `build/opening/`. This route uses [the same inputs](../tests/mesen/julian.lua) as the focused dialogue proof. Identical starts, E/M/X, DBR, D and ordinary edge sets are required. Preserve the original transition counts and compare them in `comparison.edge_count_changes`. A VBlank can land at a different instruction in the wait loop. Counts and interrupted PCs can therefore vary even with identical controller input. The separate 65-frame check verifies the two measured timing profiles below.

### Order and register contracts

All addresses below are hexadecimal unless identified as counts. Native entries use A8 and 16-bit X and Y except where stated. The [initialization](../src/code/startup.asm) and [service checks](../tools/frontier.py) record 45 bus accesses, including each byte lane of both interrupt pointer installations, and check selected loop counts on both images.

1. Reset at 00:FF00 masks IRQ and enters native mode. C0:0000 sets S=1F7F, DBR=7E and D=0000. The temporary stack traffic ends before 32,768 word stores clear 7E:0000–FFFF. This loop never enters bank 7F.
2. C0:0022 calls C0:0B98 with S=1F7D inside the leaf. It forces blank, disables interrupts, HDMA and DMA, resets queues at 0100, 1400 and 1900, selects FastROM and writes FF:00B1 to 1300 and 1303. RTS to C0:0025 restores S=1F7F. STAT78 reads 83 on these NTSC runs. The other path jumps to C0:0A83, builds a screen and spins at 0B32. This is a static finding.
3. [CPU sound service](../src/code/sound_io.asm) at C6:0000 saves the caller registers and selects DBR=00 and D=1C00. S=1F72 at C6:004D. Six blocks pass through 15,929 iterations of the byte loop. RTL returns to C0:004C. The caller reinstalls both vectors, posts F3 with argument zero and calls FF:0640. Return at C0:0079 restores A, X, Y, DBR, D, S and widths. No payload is included in these measurements.
4. [Field initialization](../src/code/boot_chain.asm) resets the queues and [display](../src/code/video_init.asm). The [work areas](../src/code/workareas.asm) include the tables below. FF:3423 saves S=1F7C at direct-page D2. [Presentation](../src/code/presentation.asm) expands four RLE lanes from EB:0800, with 8,192 writes to each of the even and odd ports in 7F on this first call. The two pairs start at byte offsets 0 and 10 in each 20-byte tile. CPU uploads 0500 words at VRAM 6000, 2000 at 0000, clears 0400 at 5000, sets 12 map entries at 51AA and sends 256 CGRAM bytes. Compressed input and palette remain opaque.
5. At frame 120, input branches from FF:5A48 to FF:5A4B with S=1F77. FF:5A78 restores S=1F7C. RTL reaches C0:0092 with S=1F7F. The advance flag takes C0:0095 to C0:00DA. Service 05 through C5:0003 eventually leaves a zero at 7E:0600. The caller explicitly resets register widths, D and DBR, then clears the play clock and enqueues 08 00. [The VM](phase2.md) selects event 800. C0:0176 calls RunFieldFrame 117 times starting at frame 772. There are 116 corresponding returns before the test ends in the next iteration. Other opening paths and the C5 service internals require separate work.

### Memory and display boundaries

| Region | Startup effect |
| --- | --- |
| 7E:AD00 | Set Y=F0 in 128 four-byte records, clear the 32 high bytes at AF00. Other low fields survive this helper. |
| VRAM, word units | Direct clears at 6000 + 2000, 2800 + 1000, 3000 + 0020, 5800 + 0800 and 0000 + 0020. The 3000 clear is entirely inside an earlier range. A conditional 0100-word restore at 7F00 is separate. |
| 7E:B000 and B100 | Clear 0100 and 0800 bytes respectively. Four D5A7 records spaced 40 bytes apart have only their first byte cleared. |
| 7E:D99A | Initialize selected fields of 32 records with stride 40. Offset 06 receives word 108D. Offset 1D becomes one in the first record only. |
| 7E:E21F, B918, D178 | Invalidate 32 four-byte entries, 16 byte slots and the first byte of 22 records spaced 10 bytes apart. D019 selects an unobserved alternative for B918. |
| 7E:C825, CA98 | Two indirect tables with 100 and 124 lines each. C425 gets 224 words of 00FF via a seed and 446 overlapping MVN transfers. CA9F gets 224 bytes of 0F. Channel assignment requires separate evidence. |

The [WRAM definitions](../src/wram.asm) distinguish direct-page aliases from persistent fields. For example 8D is a countdown during initialization and an event argument during selection. These contracts describe the named callers and lifetimes. Unobserved paths remain in the [queue](../analysis/queue.json).

## 4C · Interrupts and hardware transfers

Run `make interrupts`. The [probe](../tests/mesen/interrupts.lua) follows the same controller recipe until the first pause in 846. [Validation](../tools/interrupts.py) checks the live slot, register set, S and native interrupt frame at the stub, handler and RTI, then compares the complete ordered series of monitored writes. The 24-bit return PC and status are sampled directly from the stack. `build/interrupts/report.json` gives per-image interrupt and transfer timing in frames, scanlines, horizontal and master clocks. Write callbacks give the PC **after** the store. The `vectors` index separates reviewed instructions and unmatched byte patterns.

An initial fixed 1,290-frame experiment produced one extra OAM transfer in one run. The second enable after map setup occurred at frame 1,033 or 1,034. The event boundary instead yielded identical workloads on the paired runs, while retaining timing differences. At the 4C regression both ended after 1,289 frames. All 954 NMIs entered on line 225. Default RTIs were on lines 231–248, C5 RTIs on 230–259. No IRQ entry was observed. All 17 sampled NMITIMEN writes were 00 or 81. The monitor saw 42 vector byte writes including the WRAM clear, four queue resets, one post-bootstrap install, and the C5 save/restore interval.

### Active handlers

- [FieldVBlank](../src/code/field_irq.asm), FF:00B1 to FF:030C, 432 entries. DBR becomes 7E before the absolute load at FF:00C6. The bus hook confirms 7E:4210, a WRAM read. With DBR=00 the handler drains three lists through the native stack pointer. Offset EC saves the real interrupt stack. The handler restores S before the next subroutine call. It resets the three cursors, commits scroll latches, reads both controllers after the automatic poll, clears direct-page offset 00 and increments the word at 14. A static reset chord can instead abandon the frame.
- [MenuVBlank](../src/code/menu_irq.asm), C5:F3C5 to C5:F50F, 522 entries. Selector 05 takes over after saving the previous NMI at 7E:3D80. The IRQ slot stays unchanged. This handler forces D=0600, including when interrupted at D=1200, and reads 00:4210. Byte 0605 signals the foreground wait at C5:F955. The foreground updates play time separately. The C5 restore disables interrupts before writing back the saved NMI. The sibling translation’s `docs/cinnamon-shop.md` and `docs/sage-menu.md` independently identify the wait and mode 07 warehouse target. Only mode 05 reached the full menu takeover here.

### Monitored transfers

The [bus check](../tools/interrupts.py) matched 20,664 writes. Transfer sizes below are requested byte counts from the channel registers at MDMAEN. They exclude CPU stores and HDMA. The report retains direction-relevant mode flags, A-bus addresses, destination selectors, frame and scanline per request. OAM and CGRAM selectors are reset by the measured callers. VRAM addresses are word indices.

| Path | Channel and source | Destination | Requests | Bytes |
| --- | --- | --- | ---: | ---: |
| Default sprites | 6, 7E:AD00 | OAM | 432 | 235,008 |
| 0100 list | 2, variable | VRAM or CGRAM | 94 | 4,264 |
| 1400 list | 2, variable | VRAM | 1,387 | 44,384 |
| C5 sprites | 0, 7E:2000 | OAM | 495 | 269,280 |
| C5 first buffer | 0, 7E:2224 | VRAM | 365 | 140,160 |
| C5 second buffer | 0, 7E:2B28 | VRAM | 27 | 25,664 |
| C5 foreground setup | 0, ED and 7E | VRAM or CGRAM | 15 | 39,040 |
| Total | | | 2,815 | 757,800 |

The 0100 command contains flags, destination word, 24-bit address and byte count. Bit 6 selects CGRAM, bit 4 in the VRAM path selects an unobserved reverse transfer, and bit 3 selects a fixed source on VRAM writes. Zero terminates. Each 1400 entry is a nonzero byte count, VRAM address and 24-bit source. All observed counts were 32. The 1900 list contains a command word and payload word, with positive commands writing VRAM words and high bits 10 or 11 selecting palette or low-lane writes. Zero terminates. In C5 the second VRAM buffer suppresses OAM in precisely its 27 active frames. The third buffer at 3728 stayed idle.

C5 enabled channel 2 HDMA 522 times. The direct mode 1 table at 7E:57A8 targets WH2 and WH3. Counts 43, 64, 84, 28, 85 and 00 describe 216 scanlines, 24 data bytes and six control bytes. The monitor reads the counts at enable time. Actual per-line pixels are outside this check. The default handler’s channel 3 BG2 scroll and channel 5 color paths remain static.

### Other vector owners

At 4C the [alternate handlers](../src/code/alternate_irq.asm) had static evidence. See [4N](integration.md#indirect-transfers) for the later live coverage. The [slot scan](../tools/slots.py) considers direct unindexed STA, STX, STY and STZ, plus long STA to a WRAM alias. At this checkpoint 75 of 80 matches coincide with reviewed instructions. DBR, indexed, indirect and self-modifying writers need independent evidence. The five unclassified patterns remain in the queue. The following entries and RTI sites are checked in each build of the interrupt report.

| Target | Static role and boundary |
| --- | --- |
| C0:CF98 | Vertical IRQ at line 112. Read TIMEUP, force blank, delay 500 iterations and restore display. C0:CF84 clears I before completing the slot update. |
| C1:CEE0 | Shadow registers, two groups of alternating line pointers, OAM from CC00, palette from CA00 and configurable channel 7 transfer. |
| C3:3586, 476F, FC62 | D=0300, DBR=7F. Related service chains, controller sampling and a frame tick. The third omits the chord comparison. |
| C4:407A, 4165 | D=0A00 task selection, clock and possible reset. IRQ returns immediately. Three saved words at 1210 cover both slots. |
| C5:1D85 | Alternate C5 service. Two palette ranges, a five-row low-lane cycle, variable transfer and shared pad location. |
| EA:B2E3 | Two pointer pairs, sprite and full palette transfers, conditional VRAM uploads. The branch at B42D skips a transfer later reconstructed as UploadExtraSceneBlock. |
| FE:A032, A0B2 | NMI saves the interrupted address at 09FA. RTI runs FE:B859, which ultimately uses JML [09FA]. IRQ blanks and reads TIMEUP. |
| FF:9614 | Both slots can point to a small transfer handler that applies channel masks and acknowledges the frame. |

The [native tables](../src/data/transfers.asm) have separate [reader and extent checks](../tools/tables.py). C4:40A9 uses twice a one-based bit number, leaving the return BRA at 40AC executable. Twelve words follow at 40AE, the last targeting the RTS at C4:0021. This does not prove all bits can be requested. Two five-word series at C5:1D71 and 1D7B supply destination and source addresses for the same row index. All 44 bytes are counted as structured data. The complete byte match tests encoding, while the [unresolved queue](../analysis/queue.json) retains alternate-route verification.

### Boot timing

During 4D a paired survey differed at the C6:0632 sound-port wait. In a 30-run set including that pair, the same ROM produced two distinct traces. Twenty-eight took 28 polls, with the first OPHCT sample at 43 and 54,824 iterations at C0:066E. Two took 26 polls, sampled 0A and took 54,830 iterations. X at C6:0645 equals 0400 minus the number of failed polls. The [comparison](../tools/frontier.py) verifies each complete combination of observed counts, loop edges, X values and A values carried from the two counter samples. It refuses mixed combinations and unmeasured timings. All other sampled fields still compare exactly. `timing` in the report identifies both profiles and whether both surveys matched exactly. Preserve both traces before investigating a new profile.

## 4D · Foreground and scheduling

Run `make controls` and `make actions` for independent, controller-only probes. The private results are `build/input/report.json` and `build/actions/report.json`. Use `make opening` to cross-reference all reviewed source in `build/opening/report.json`. Its `native` key provides [module and section counts](../tools/native.py), direct calls and observed callers, exit PCs and hit counts, indirect sites, outstanding direct targets, conflicting claims and variable users by source file. A use count measures references to a WRAM symbol. Several names can share storage across contexts.

### Frame variants

The main path consumes actions, steps the 32 objects, checks field controls, enters the VM, rebuilds sprites, services timed jobs and prepares display work. WaitForVBlank coordinates with the default handler. After acknowledgement the remaining display and scroll jobs run. [Scheduler](../src/code/scheduler.asm) and [frame jobs](../src/code/frame_jobs.asm) separate this order from the behavior of individual field, event and graphics operations.

| Entry | Opening calls | Foreground returns |
| --- | ---: | --- |
| 0695 | 1 | Short setup sequence returns once to 0A37, which enters 06B0 inside the full frame |
| 06AA | 117 plus the interior call | 116 to 0179 and one to 0A3A. The last loop call remains in progress at capture end |
| 06D6 | 3 | Short event sequence returns once to 2448 and twice to 2504 |
| 06EB | 207 plus one at 06F1 and three at 06F4 | 210 returns, one nested frame in progress. This path omits the VM tick |

Calls from the 24xx waits include two 96-call sites. The event-safe loop handles repeat work without recursively starting the VM. Transfer-only entry 0714 brackets a wait with offset 8B set. The alternate VRAM paths use the same 0100 packet layout as the NMI reader. The paired clears at 03FF enqueue two commands per frame, while 04DF and 05CA use one command per frame. They are static on these routes.

### Controller behavior

The [input experiment](../tests/mesen/input.lua) uses the opening controls until frame 1040, then schedules A, A+B, B and release. [Validation](../tools/controls.py) matches samples from JOY1, the 16-bit frame tick, pre-call memory, exit PC, stack and result against an independent per-call model. It checks 329 repeat calls against 333 field samples. The four additional NMI samples occur when the foreground does not run the repeat call that frame. Start at frame 120 also reaches 0092 and 00DA with the expected repeat word.

| Frame | Held word | Result |
| --- | --- | --- |
| 1090 | 0080 | Publish A immediately. Delay becomes 30 |
| 1120, 1135 | 0080 | Publish after 30 calls, then after 15 |
| 1150–1154 | 8080 | Both masks have A. Reset the delay to 30 each call, leave the output and previous mask untouched |
| 1155 | 8000 | Publish B, set previous to B |
| 1160 | 0000 | Publish release and clear previous |

The decrement wraps from 00 to FF on an idle first call. Input storage at 01 and 03 is distinct from the C5 pad word at 0603. The [byte-range helper](../src/code/scheduler.asm) uses the low byte of three times the state plus a phase cycling through 0–14, then hardware division by the inclusive range length. A zero length after byte wrap returns the unscaled state. This is a static interpretation, not evidence for a specific combat RNG.

### Action and event boundary

`EnqueueFieldAction` takes A16 in queue order. It writes the command pair at D6BD plus the word offset at D6BB, the actor metadata at D6CD plus that offset, then an FF terminator. The duplicate path, implicit actor Y=FFFF and explicit actor path have distinct effects. The observed caller always passed FFFF. The consumer checks busy byte D6B9, skips invalid codes across five positions and tail-jumps through a [32-word table](../src/data/actions.asm) with Y pushed. The shift loop moves command words through the terminator. Metadata is outside that loop.

The [action probe](../tools/actions.py) verifies all 32 single-packet lifetimes, including both compaction paths. Slots 00–0B swap command and parameter for event selection. The first two event selections, 800 and 846, show the idle and nested cases. The second saves the old cursor, bank and end word at D51D and raises depth to one. Action 11 records the previous location and starts a transfer. Action 17 reaches a second table of 132 words. Sixteen slots share the skip target. There is no assembly bounds check at B1C2. The analysis rejects larger indices. The opening exercised subcommands 20, 22, 26, 27 and 2E respectively 5, 1, 12, 7 and 4 times. Slot 54 statically connects to the line-112 IRQ setup. The probe ends at the first pause in 846 with cursor 1440. These packet counts do not establish the full semantics of their callees.

### Controller timing correction during 4E

Two original-image runs first sampled FF:0376 after the transition on frame 1034 or 1035. In both, the sample has tick 00B1, event 846 and cursor 13DF. A fixed frame 1090 would press A one repeat tick earlier in the latter run and include a different idle publication at 1085. The input experiment now schedules each pulse and its stop relative to that verified sample. Physical frame numbers remain in the trace. The frame table above is on the 1034 timeline. Both alignments give exactly the same 333-sample and 329-call report. A mismatched anchor is a regression.

## 4E · Field event interpreter

Run `make vm`. The [archive join](../tools/vm.py) checks every encoded instruction against the ROM at its own address. Its report at `build/vm/report.json` includes ordered slots, shared addresses, names, per-ID canonical counts, fixed and variable cursor behavior, alternate interpretations, measured executions and controlled cases. Contents stay local.

| Table | Slots | Distinct addresses within table | Named assembly slots | Canonical slots | Observed slots |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Primary 20–4F](../src/data/event_handlers.asm) | 48 | 45 | 48 | 43 | 24 |
| Extended 4F00–4F5D | 94 | 88 | 94 | 66 | 7 |
| [Queued action](../src/data/actions.asm) | 32 | 19 | 17 | 23 | 4 |
| Action 17 subcommand | 132 | 117 | 18 | 72 | 11 |

Canonical counts use the 89,126 operations in the 3,072-record reconstruction. They include 56,022 glyphs, 26,129 commands, 3,787 low action pairs, 1,842 calls and 1,346 transfer operands. Empty IDs occupy 347 directory entries. The primary 4F count includes extended instructions. The 2,741 action 17 pairs contribute to both action levels. Menu 30 payloads, gated destinations, alternate views and non-script producers do not constitute additional canonical action dispatches. Observed slots use the 3,400-frame [Julian replay](../tests/mesen/vm.lua), including non-script packet processing. The 16 [controlled ticks](../tests/mesen/vm_cases.lua) are separate.

### Dispatch and cursor

- The [core](../src/code/event_core.asm) expects A8, X16, D zero and DBR 7E. Low pairs 00–0F and 17–19 submit and process immediately, with Y derived from the actor when available. Other low pairs defer processing. Codes 20–23 share the wide-glyph reader. Bytes 50–FF select a short glyph. Both readers retry if the slot needs opening.
- The 4F prefix increments the cursor before indexing. The limit of 94 comes from the physical boundary at the [choice color ramp](../src/data/choice_gradient.asm), consumed at C0:387F. There is no selector bounds check. Primary 46, extended 4F, 53 and 58–5C share a one-byte skip at 1C8C. Primary 2D, 3F, 44, 46 and 49 and 28 extended slots have no canonical instances. An absent slot may still occur in a generated stream. Two candidate islands near 2507 and 25BA remain opaque.
- [Path checks](../tools/vm_paths.py) follow local branches and jumps from each named entry using audited instruction lengths. They count 16-bit cursor increments from the opcode or extended selector and compare the resulting widths to the archive. Call sites assume return with the caller's widths and cursor for this local check. Dynamic stops are explicit, including counts, menu indexing, 4F29 and terminal commands. These are structural checks. Only observed paths have runtime support.
- [Conditional transfers](../src/code/event_logic.asm) inspect the chosen address at stride two. A first byte below 0C replaces the current range. Otherwise the next tick starts inline, even when an instruction exceeds the apparent slot. The ordinary low pair instead reaches B847 through the work queue and saves a return. 32 replaces directly. 2E pops. 43 drops the chain. Equality with the exclusive end also pops, with no overshoot check.
- Eight-bit depth at 77 indexes five-byte frames at D51D. Each contains the cursor word, bank and end word. The ID at D51B stays unchanged on pop. Exhausted suffixes pop again before restoring a bank. The [substitution path](../src/code/event_text.asm) also pushes a frame to enter D56D in bank 7E. Sixteen frames would meet this buffer. No bounds guard was found. A name reader tests length before the lead byte and copies a continuation unconditionally.
- [Choice recording](../src/code/event_choices.asm) stores a count and 15 tile words per row, with destinations at D502. The space from D3C2 to D502 fits ten rows. This layout alone does not establish a runtime maximum. 27 accepts B as FF, 31 suppresses it. 2F jumps into the selected pair. 30 enqueues one pair and skips the table. Both map FF to the last row. The two palette passes leave Y at zero for the 2×2 tile expander. [Effects and waits](../src/code/event_effects.asm) include the two twenty-frame pause intervals, color transitions and CPU-side mailbox protocol.
- [Item handlers](../src/code/event_items.asm) distinguish FF item markers from zero counts. 42 uses the first matching or zero-count stack and branches separately for a full bag and count 99. Storage transfers via 2A76 saturate at 99. 4F50 saturates at 255. Equipment searches assume at least one member, eight slots per record and an 80-hex byte stride. Later character work must check those assumptions against other callers.

### Runtime checks

The paired replay visits 800, 846, 848 and 849. It checks 339 ROM dispatches and two WRAM glyphs, the target registers of both indexed jumps, observed cursor successors, three pops and the replacement of 846 by 848. The name stream ends at 7E:D56F, returns to FC:150B and eventually unwinds through the already exhausted 800 range. Captures retain timing. The comparison allows at most one frame of drift per sample while requiring every other field and sample order to match.

The separate WRAM fixtures supply starting states before a single interpreter tick, then inspect the result at C0:06B6. They check empty 074, inherited menu rows in 033 and 5F8, choice FF, queued pairs including 4D4D, both nibble positions, and all three grant outcomes at FB:0F3C. The full-bag branch executes the embedded 301 transfer. A forced seventh row reaches FC:9D68 and FC:A1AC inside the last 33 operation of A77 and A8F respectively. This confirms alternate addresses only. Neither natural selection nor relocation safety follows from these fixtures.

**Timing and scratch ownership.** The VM route moves one A pulse from frame 1290 to 1294. At 1290 a one-frame difference can miss the wait and delay subsequent dialogue by a full 30-frame input cycle. A separate same-image difference at C0:B05D with event 848 and cursor FC:1838 showed 8D equal to A7AA or 0000 after enqueueing 0511. That scratch word is no longer the queued operand. The probe now checks D6BD+Y at both indexed action dispatchers, matches all 67 submissions in order and verifies the secondary selector sequence independently. It continues to compare 8D at other sites.

## 4F · Dialogue windows and glyphs

`make dialogue` validates two name scenes, two controller-only room choices and two isolated re-entry conditions. The [common route helpers](../tests/mesen/routes.lua) and [dialogue probe](../tests/mesen/dialogue.lua) adapt the translation project's Japanese opening schedule. No sibling files are needed. Each cold run uses a temporary home and verified image. The paired traces, including private RGB samples, remain under `build/dialogue/`. The cache includes both Lua sources, case, ROM and executable digests. The [checks](../tools/dialogue.py) run every time, including on cache hits. [Pins](../analysis/dialogue.json) contain digests only.

### From bytes to VRAM

- [Window code](../src/code/windows.asm) uses a 16-byte descriptor at FD:EB00 plus index times 16. IDs below eight take the preset into account. A requested origin can override the descriptor. The placement path can change orientation and close overlapping slots. It tests four records at D5A7, stride 40 hex. The slot index and byte offset are D598 and D5A5. See the [field names](../src/wram.asm).
- Coordinates and dimensions of the outer frame are in map tiles. Offsets 17 and 18 hex inside the slot hold the text inset. Width, height, column and row at D5C0–D5C3 are text units. For the tested nine-column, three-row interior the initial map word is 2800 plus (top + inset Y) × 32 plus left + inset X. Two tile rows make one text row. The prompt is three tiles back from each far edge. 1610 pushes a synthetic return to 160C, then X. Six [tail handlers](../src/data/window_tails.asm) pull X and return through the upload call.
- [Glyph rendering](../src/code/glyphs.asm) maps a single byte to code minus 50 hex and a two-byte code to code minus 2000 hex. In bank EC, groups of eight occupy 256 bytes. Within a group the first scanline starts at 16 times the remaining index. The two horizontal bytes are eight apart. After eight lines the next seven rows begin 128 bytes below the first. The renderer generates a surrounding plane before dispatch through [eight phases](../src/data/glyph_phases.asm).
- Text advances by 14 pixels inside 16-pixel tile groups. The phase sequence starts at 0 and cycles E, C, A, 8, 6, 4, 2. Phase 2 rotates the tile pair without advancing the column. The other phases increase the column by one and the VRAM word by two. At the right edge a newline resets phase and column. At the bottom, two one-tile shifts scroll an entire line, free outgoing tiles and move menu destinations back 40 hex words. The B000 owner array encodes slot plus one. Allocation wraps from 255 to 32 with no full-pool exit observed in the code.
- Each draw is checked against the script token, incremented cursor, glyph index, EC offset, bounds, phase, slot state and final map address. The 2C pause stops at the opcode. The paired exit probe observes a later accepted input at 274F before further VM fetches. Each tested name pause spans a screen capture. The checker computes the foreground directly from the font words and compares every name pixel, including blank space.

### Routes and outcomes

| Route | Fetches | Draws | Observed result |
| --- | ---: | ---: | --- |
| Julian, fixed Sarah name | 219 | 106 | FD:1490, two bytes, 47 foreground pixels |
| Sarah, entered name | 225 | 112 | 7E:F300, eight bytes, 177 foreground pixels |
| Katarina, wait | 47 | 25 | First row transfers at FB:08F6 to 40D, flag 81 becomes 3 |
| Katarina, prepare | 48 | 25 | Second row executes 2E at FB:08F8, flag stays 2, room closes |
| Block actor | 6 | 0 | Re-entry changes F485 from FC to FA, ends at FB:08C0 |
| Block story | 8 | 0 | Re-entry changes F4AA from 02 to 03, ends at FB:08C7 |

Both 846 cases suspend at FC:1509, read the substitution from D56D and resume at FC:150B. Both finish the scene in event 848. For 401 the first visit has flags 81 and 37 equal to 1 and A. It transfers to 842 at FB:08B9. The unaltered second visit follows event 400 with flags 2 and C. It reaches both 26 opcodes, scrolls at FB:08E9, waits at FB:08F3 with two rows and dispatches at FB:08F5. Only the two blocked tests write a nibble of WRAM.

The visible picture is 256×224, starting at row seven of Mesen's 239-line buffer. Room prompt and option hashes cover the same 168×56 region as the sibling test. A single pulsing red highlight color is normalized within the two rows. The selected row and glyph shapes must match. Fixed-name and room pins agree with the earlier Japanese tests. The entered name uses frame 1918 during the FC:1512 wait. The previous frame 1950 can include changes at the next pause. During repeated runs the wait outcome at frame 9770 also showed a seven-pixel variation near the right edge. Accept only listed full-frame hashes, including the two earlier sibling references and the observed additional timing variant. The raw buffer digest stays in each report. All paired state sequences must agree after stripping the frame column. Timing is retained in both traces and in the pause records.

## 4G · Menus and interface

Run `make menus`. The two [room checkpoints](../tests/mesen/room.lua) start at cold boot and save on NMI entry at frame 7800 with lead ID 7 and no active event. Each image gets its own state. An isolated home loads only the corresponding state, with a digest in the cache key. All twelve cases check the room, map 025F, coordinates (0128,0070) and initial wallet of 100. The controller schedule adapts the Japanese field menu, item help and shop probes in the sibling project. This suite never loads translation code.

### Calls and memory

- [Service entry](../src/code/menu_irq.asm) saves the caller stack at 0740. The C5 handler uses D=0600 and DBR=7E. The low byte of 0600 selects the service and 0601 supplies an argument. On the standard menu path the argument can hide the last row. See [initialization and lists](../src/code/menu_lists.asm).
- [Navigation](../src/code/menu_controls.asm) reads pad word 0603. Three direction and tick pairs at 3D77, 3D7B and 3D7D work with the VBlank timer. A and B have separate release latches. Each must be alone. Result 0606 is 1 or 2, shared with the next call's argument area. Select can discard nested returns for service zero. The reset chord and alternative repeat speed have static evidence only.
- Command 06D6 wraps through eight rows on the tested path. Rows 0..2 first choose a member at 06D7. Row 0 goes to the equipment screen and row 3 to the bag. The [panel](../src/code/menu_status.asm) scales the member index by 80 hex and renders a title, resources, seven stats, five levels, up to two school entries and the equipment totals. Display adjustments at 4F81 are separate from persistent stats. Flag masks, special gear bonuses and palette thresholds are static interpretations.
- [Menu text](../src/code/menu_text.asm) uses a transfer staging area at 2B28, a tile queue at 3FDE and direct-page work pointers. The number writer uses five [decimal divisors](../src/data/menu_numbers.asm), suppresses leading zeros and always emits the units digit. The text path can queue a fixed span, blanks or a stream of positions and tile pairs. The fixed field checks the start of the next glyph against the byte count. The final two-byte read can straddle the end.

### Inventory and recovery

[Inventory](../src/code/inventory.asm) works with 32 live ID/count pairs at F32A. Consolidation on entry merges duplicate IDs and caps counts. The page builder compacts nonempty pairs, takes a 64-byte snapshot at 4F05 and tracks its size at 4F04. Pages contain eight stacks. The cursor at 06DB wraps within a page. A second selection on another pair swaps both bytes. Destination row eight moves to storage at F36A indexed by ID. Two groups can store 99 instead of nine.

The [effect table](../src/data/field_items.asm) has 32 flag/amount words for E0..FF. The enable bit controls both highlighting and item eligibility. Fields 1A, 1C and 18 are current/maximum byte pairs in a party record. A target must have at least one unequal pair. Increment arrays 3DA2 and 3DA6 contain the low and high parts of the gain times eight. Per-field fractional carry at 3DAA accumulates over 32 steps. This is independent of the screen refresh rate.

The four [item fixtures](../tests/mesen/items.lua) write only disposable WRAM at entry. [Validation](../tools/items.py) compares all six bytes at every increment against the capped linear prediction. E0 restores 30 on one target. E9 selects the group path and restores all three fields on the one-member test party. The full-stat case consumes nothing. Swapping stacks then depositing ID 03 removes that pair, adds two to storage and compacts the survivors. Group iteration with more than one member remains untested.

### Buying and selling

[Service 08](../src/code/shop.asm) indexes [stock](../src/data/shops.asm) by selector times ten. The 40 lists contain up to ten IDs and use FF padding. Selectors 20..27 additionally consult recipe unlocks. The separate price array has 255 item words and a final FFFF position. [Layout checks](../tools/tables.py) verify both readers, row termination, price bounds and the flag/amount format.

- The shop cases substitute service 08, selector 02, funds and stacks on entry. Every subsequent decision comes from controller input. The price of ID 09 is 600. The prompt writes a zero-count reservation in slot eight. Increasing to two and cancelling leaves the ID but debits nothing. Buying one then selling one 6A for half of 9999 gives 5000 − 600 + 4999 = 9399. All 64 bag bytes are checked at each sampled decision.
- Zero cash, a matching stack at 99 and a full bag without a match each leave the purchase screen and funds unchanged. A later valid sale still succeeds. Two [overflow cases](../tests/mesen/overflow.lua) start at 9999, remove the last copy, keep 10000 on hand, then add 4998 to the reserve at F31C. One carries into the high word and one saturates at FFFFFFFF. The sale path assumes the live item exists. The removal loop has no general search bound.

### Paired observations

The [menu probe](../tests/mesen/menus.lua) uses no fixtures for the wrap and equipment paths. It checks both directions at the top and bottom, status, gear, picker cancellation, inventory navigation and return. Equipment and wallet stay unchanged. [Screen digests](../analysis/menus.json) cover full 512×478 RGB menu frames and the 256×239 room after exit. Both navigation exits are pinned. They differ at 15 pixels within x=85..90 and y=91..97. All sampled menu frames matched exactly across the pair.

[Checks](../tools/menus.py) compare the screen and state sequences, bank starts, opcode, first M/X, DBR and D. Scratch values can differ, including the play clock. The four item cases and two overflow cases additionally require identical event logs. [Coverage](../tools/route_coverage.py) reconciles observed widths and physical ownership against current listings on each run. First observations are samples, with no inferred execution counts or branch coverage. The overflow probe reports sites only. The combined C5 and item probes observed 8,209 starts and 17,729 instruction bytes, including 5,296 reviewed starts and 11,735 reviewed bytes. The remaining 2,913 observed starts include equipment, help and sprite work. This is a route-specific measure, with overlap against the separate opening survey. See private `build/menus/report.json` and `build/menus/starts.json`.

**VM timing during 4G.** After packet 0511 at frame 1674 in event 848 the interpreter resumed at FC:1838 on frame 1838 or 1840. In that pair all 2,554 samples had the same non-clock fields. The last 1,054 were two frames apart. The comparison permits that difference only at the measured packet, cursor, preceding frame and two exact resume frames, and requires the same offset for every remaining row. The earlier one-frame rule stands elsewhere. A negative test rejects a shifted wait start, new resume timing, changed register or further drift.

**Correction from the 4H pilot.** The room choice executed C0:3840 with M=0. Both HighlightChoice and UnhighlightChoice select a word mask before branching to SetChoicePalette. The earlier draft decoded two AND operands as bytes and introduced a false BRK. The corrected loop masks the low eight bits, multiplies by 32 and updates each tile word in place. Both versions encoded the same bytes. The corrected listing matches all measured instruction boundaries. The [new width audit](../tools/widths.py) independently walks direct successor edges from known REP/SEP changes and declared immediates. It stops at opaque code, unknown calls on return, status restores and mode exchange. At this checkpoint 2,594 of 3,135 width-sensitive immediates have preceding local constraints. The other 541 have no independent width constraint from this check. This check cannot detect mutually consistent wrong assumptions at independent entries.

## 4H · Field and world

Run `make field` after the exact build. The [controller schedule](../tests/mesen/field_control.lua) starts each ROM from its own independently reached Katarina checkpoint. The stairs path derives from the translation workspace's opening route. No flag, map or actor writes are injected. The private reports in `build/field/` separate frame results (`report.json`), first observed C0 PCs (`starts.json`), and static F8 parsing (`maps.json`). [Checks](../tools/field.py) join instruction length, opcode and context to the current link. The original and rebuilt traces agree at all sampled sites.

### Loader and exits

- [LoadFieldMap](../src/code/map_loader.asm) uses D=0000, DBR=7E, a byte accumulator at entry and 16-bit indexes. The word at D0A7 selects two adjacent reads from [F8:0500](../src/data/map_directory.asm). The 896 slots end at the first record, F8:0C00. There are 662 distinct targets and 50 backward steps. The final adjacent read would cross into the first record. No claim that every possible ten-bit map selector is safe.
- The [parser](../tools/field_maps.py) bounds each prefix at the next **physical** start or the bank end. It walks layout pointers, limits, optional sections, actor masks and the FF-ended word list. All 662 prefixes fit. Their 47,316 bytes are still opaque in the build. The 2,701 candidate actors include 1,071 gates. A record with bit 0 saves the template for later records. Bits 5..1 replace groups of 2, 3, 1, 2 and 2 bytes. An inherited field with no in-record definition stays unknown. Bit 6 tests a packed flag against inclusive nibble limits. Even IDs use the high nibble. Failed gates leave the destination slot available.
- [Plane allocation](../src/code/map_objects.asm) uses width × height = N. At 7F:0000 and +N are flags and terrain IDs. Occupancy starts at +2N and +2N+N/4. Each row advances width/4. Two subsequent layer starts are 5N/2 and 9N/2. The two observed maps are 64×96 and 64×64 cells. Each load checks both directory reads, twenty intermediate Y offsets, bounds, buffer pointers and sizes, live slot count, actor X/Y and action. The [observer](../tests/mesen/maps.lua) captures candidate bytes before the gate and installed records after it.
- [Action 10](../src/code/transitions.asm) saves opposite facing, map ID and cell at FE00, multiplies the argument by five in an eight-bit accumulator, and indexes the preceding map's continuation. The destination uses flags, a little-endian word masked to ten bits, then unsigned X and Y in eight-pixel units. The probe checks the pointer, fade and reload path, facing, anchor positions and return to field control. The two 11-byte tails at F8:B67C and B6E1 each have ten bytes followed by FF. The last prefix ends at F8:E105 with no subsequent directory bound. Unobserved tails remain unclassified.

| Action frame | Source → destination | Descriptor | Arrival pixels, decimal | F4AA | NPC slots |
| ---: | --- | --- | --- | ---: | ---: |
| 8261 | 025F → 0256 | F8:C0A4 | 416, 336 | 2 | 4 |
| 9010 | 0256 → 025F | F8:BE85 | 104, 296 | 2 | 4 |
| 9278 | 025F → 025F | F8:C0A9 | 96, 184 | 3 | 7 |

Both visits to 025F attempt nine records. Flag 81 changes from 2 to 3, admitting four records gated to 3 in place of one gated to 2. The last three records bypass the gate. Counting changes to D0A7 alone misses the third load.

### Actors and motion

The [task runner](../src/code/actor_tasks.asm) uses Y = slot × 64 at D99A. Bytes 10..13 hex are the two pixel words. The script base at +19 and cursor at +1B form an F8 pointer. Mode +1E selects fetch or update, task +1F selects a [vector](../src/data/actor_tasks.asm). A nonzero mode fetches, FF rewinds NPCs and restores the leader's default sequence. Immediate commands can tail-dispatch in the same frame. The two tables contain 68 slots each with 61 distinct start targets and 25 distinct update targets. All have reviewed entry instructions. Twenty-seven update slots point to the shared RTS. That alone does not show that the commands are unused.

- [Commands](../src/code/actor_commands.asm) set pose, pace, occupancy, script and event state. [Movement commands](../src/code/actor_motion.asm) set heading, signed deltas, masks and counts. The retry variant rewinds two bytes when blocked. [Proximity](../src/code/actor_proximity.asm) can replace the cursor using +2D and +2E. [Landing](../src/code/actor_landings.asm) checks trigger cells and the pending contact, then tests forced floor and slope movement. A successful chain can discard a near return to skip the old task.
- [Update routines](../src/code/actor_ticks.asm) distinguish animation time, movement mask, phase and remaining command units. C0:7132 rotates the two axis masks at +27 and +28 independently. A set bit applies the delta, corrects one wrap and updates the draw key on a Y step. C0:5210 culls outside the expanded viewport, releases sprite slots and inserts visible actors into the descending four-byte list at E21C. The [motion probe](../tests/mesen/motion.lua) checks 736 paired before/after records and 6,933 indirect jumps against the linked tables. It exercises nine start slots and four tick slots. Most special commands have static evidence only.
- [Terrain](../src/code/terrain.asm) combines cell flags, F9:A400 property pairs, actor layer and candidate edges. [Footprint checks](../src/code/footprints.asm) remove the old mask and test the proposed one, with restoration on rejection. [Interactions](../src/code/interactions.asm) project a facing mask and scan actors. Across the routes, 1,158 property pairs and 655 shifted mask intersections were checked. Four intersections were nonzero.
- [Input](../src/code/field_input.asm), [camera](../src/code/camera.asm), [origin](../src/code/camera_origin.asm) and [scroll](../src/code/scroll.asm) use different coordinates. For unassisted movement on 025F the observed first scroll pair is X−136 clamped to 0..152 and Y−256 clamped to −128..0, stored modulo 65536. All 844 eligible samples pass. The arrival anchors use the map limits and a separate 12-pixel bias.

### Route evidence and limits

The wall route moves right 88, down 16, left 80 and up 16 pixels. The two south redirects occur while holding right. Fifty consecutive north-input frames remain fixed at (304,112). The north route stays still and contacts actor 3, reaching 406, 40B and 40A. The stairs route supplies three additional redirects, events 400, 401 and 40D and the transfers above. At frame 9800 the leader is at (112,184). Of 8,434 sampled C0 starts, 6,599 are reviewed (14,318 of 18,395 observed instruction bytes). The 1,835 pending starts include further camera, streaming, rendering and action code. The [queue](../analysis/queue.json) also tracks the unknown callers, bypassed code and unobserved map cases. No world-wide reachability claim follows from two maps.

## 4I · Characters

Run `make characters`. [Six membership cases](../tests/mesen/recruit.lua) start at the independently reached room on each image. They supply command 17, its selector and scratch operands in disposable WRAM at C0:B013. The reserve capacity, progress and packing cases also supply explicit starting data. There are 38 command dispatches, eight calls of service 02, eleven of 03 and fifteen of 04. The [Python model](../tools/members.py) predicts the active and reserve arrays including retained bytes, both counts, membership flags, seen bits, funds and bag after each command. The [checks](../tools/characters.py) verify the actual service sequence, before and after states and first instruction contexts.

### Active records

The six members at F000 have stride 80 hex. F319 holds the active count. [Field actions](../src/code/membership.asm) run with D=0 and DBR=7E. C5 services switch to D=0600. The following offsets are hexadecimal.

| Offset | Observed or static contract |
| --- | --- |
| 00..03 | ID, type, title and flags |
| 14..17 | Current and maximum HP, little-endian words |
| 18..1D | LP, WP and JP, each current then maximum byte |
| 1E..24 | Seven base stats. Menu adjustments have their own staging area |
| 25..29 | Five weapon levels |
| 2A..2F | Four school levels followed by an opposed pair |
| 30..36 | Other level and metadata. 32 chooses award order. 34..35 holds a usage mask in battle |
| 37..46 | Eight techniques and eight spells |
| 47..4E | Four upper equipment IDs and four armor IDs. FF is empty |
| 50..56 | Template traits. Chosen leader path can keep 51 and 53 |
| 7A | Counter advanced on a battle check without growth |

[FF:6A37](../src/code/member_template.asm) indexes [48 template records](../src/data/members.asm) of 48 bytes at FE:0600. It overwrites specific fields and leaves gaps, including 59..5A. Initial HP uses the low ten bits of the template word and an optional 15 per eight F532 units. Level bytes can add one per sixteen. Initial WP and JP are the sum of the corresponding levels plus twice the largest, capped at 250. The FF:6A33 leader entry increments 96 and branches to shared code. The preservation branch assumes that increment doesn't wrap.

- Action 23 can overwrite or append. It bypasses reserve lookup. Action 26 rejects ID 2F and higher, and refuses a seventh member. A reserve miss initializes a new record and sets the seen bit. A hit restores and removes the stored record. Membership flag A uses a packed nibble. IDs 21..28 share reserve ID 12 and flag 42. The active variant is reinstated after a hit.
- Actions 27 and 28 protect slot zero. They pack by ID or slot respectively, then compact on success. Actions 29 and 2A skip reserve and can dismiss the leader if party size exceeds one. The boundary fixture exercises this on a disposable copy. The slot-based handlers rely on valid caller input. 2B and 62 implement repeated and depleted-member removal with static evidence. A missing ID and a full 25-slot search with two active members both left the tested party unchanged.
- The [reserve services](../src/code/reserve_roster.asm) scan only 27 minus the current party size. F560 is the count, F561 starts 26 physical records of 30 hex bytes each. An FF ID marks a free record. Packing writes offsets 00..29 and retains the final six bytes. When filling a hole the last contiguous record moves into it, and only the vacated ID is cleared. The look-ahead can read FA41.
- Compact offsets 00..08 hold ID, type, max HP, current LP and both WP and JP pairs. Offset 09 shares one flag with the first weapon level. 0A..0C are four little-endian six-bit levels. 0D and 0E select only one school each. 0F..10 copy fields 30..31, then 11..28 store all 24 technique, spell and gear bytes. 29 saves F532. The fixture round-trips levels 36, 43, 21, 58 and 33. A separate synthetic test toggles all 24 packed bits independently.
- Restoring zeroes the full active record, then fills saved fields and a subset of the template. The seven base stats are zero at this boundary. LP refills. HP refills to the stored maximum **before** applying the unsigned byte difference in F532. For ID 03, the first increase from 0 to 32 produces 75/135 HP. The next from 32 to 56 produces 135/180. Flagged levels grow by the high nibble of each difference. These samples end at action retirement. They do not establish the next refresh of the displayed stats.

### Equipment

The [controller sequence](../tests/mesen/gear.lua) follows the sibling Yew equipment route through the armor picker. Wear, takeoff and cancel use the room unchanged. The capacity fixture fills the bag with 32 distinct other stacks. At [C5:579F](../src/code/equipment.asm), DA is the gear slot, D7 the member, 22 the member byte offset. The [candidate list](../src/code/gear_values.asm) at 4F04 excludes the current ID, empty stacks and conflicting classes. C5:713D gathers masks from the other slots. The [preview](../src/code/gear_preview.asm) temporarily changes the member ID at the selected equipment offset, computes totals, then restores that item and the two defenses. The adjusted stat can still reflect the candidate.

| Operation | Item at F04B | Defense pair | Adjusted stat | Inventory result |
| --- | --- | --- | ---: | --- |
| Initial | A9 | 3, 3 | 46 | One 90, one C0 |
| Replace | 90 | 9, 4 | 44 | Return A9 then debit 90 |
| Unequip | FF | 0, 0 | 46 | Return A9 |
| Cancel or fail to return item | A9 | 3, 3 | 46 | Unchanged relative to starting bag |

For each row the independent calculation reads the nine-byte armor records at FE:0180. It adds defenses with byte arithmetic and a per-step cap of 99, applies the stat bonus, subtracts half the summed weight with a floor at zero and doubles. All 128 active member bytes are compared around the edit. The lock scan at 5872 increments Y an extra time on armor. Its effects on different loadouts need additional coverage.

### Battle growth

The [Julian checkpoint](../tests/mesen/forest.lua) reaches map 0250 by controller at frame 9800 with six members. The [award route](../tests/mesen/growth.lua) presses R at 10560..10563, then resumes A pulses. It reaches victory and event B44. This timing draws on the sibling battle and Aspen probes. Each emulator uses the state from its own image. No battle memory is written by this probe.

Five records at 2280 with stride 80 hex are visited in ID order 4, 0, 1, 2, 3. The [growth routine](../src/code/battle_growth.asm) uses D=0900. [Checks](../tools/growth.py) compare each actor's action mask, level, HP, rank, affinities, capacity, dry counter and penalty against the threshold bytes at 1489. Entries 0B and 0C retain scratch state and are skipped. Each of the 80 selector reads is checked against one of [eight orders](../src/data/growth.asm). A gain requires a positive threshold and a draw **plus one** strictly below it. Later thresholds can be reduced by half the integer square root of the twelve levels.

All 17 [range draws](../src/code/battle_math.asm) matched the indexed byte at D7:E63C reduced modulo the inclusive range. Equal or inverted bounds return zero without advancing. The HP increment uses the stat at 21 divided by four, plus two, plus a draw from one to the quotient. ID 00 gains 6 to reach 81 and ID 02 gains 8 to reach 78. Both maxima and the refilled current HP match the field party after victory. The sixth member remains at 65. WP, JP and level checks ran, but successful non-HP awards and the fallback minimum-HP path need further runtime evidence.

Across all eleven cases `build/characters/report.json` and `starts.json` record 8,128 sampled starts and 17,218 bytes, including 6,024 reviewed starts and 12,909 reviewed bytes. Of the 2,104 remaining starts, 1,996 are in C5, 107 in C2 and one in FF. The earlier menu routes now reach 6,094 reviewed starts. Route sets overlap.

## 4J · Combat

`make combat` replays the [six forest encounters](../tests/mesen/combat.lua) from the [Julian controller checkpoint](../tests/mesen/forest.lua) on both images. [The verifier](../tools/combat.py) compares every non-CPU row including full phase snapshots, plus all first PC/opcode and width, carry, DBR and D contexts. `build/combat/report.json` retains round order, AI choices, individual writes, draws with direct callers, damage and changes to field records. `starts.json` reconciles both probed ranges with WLA. Of 15,746 distinct starts covering 34,138 bytes in C2 and FE:9000..FFFF, 3,676 starts covering 7,943 bytes are reviewed. This counts first observations, not instruction frequency.

| Case | Distinguishing input after frame 9800 | Rounds started | Range calls | HP damage results | Field frame |
| --- | --- | ---: | ---: | ---: | ---: |
| escape | R at 10500, resume A at 10560 | 1 | 21 | 0 | 10720 |
| victory | R at 10560, resume A at 10620 | 1 | 123 | 5 | 12371 |
| normal | A every 30 frames | 2 | 138 | 5 | 13242 |
| skill | Down 10680, A 10710, Up 10730, A from 10755 | 2 | 143 | 6 | 13108 |
| spell | Left 10860, A 10898 then regular pulses | 1 | 109 | 5 | 12733 |
| defeat | Normal inputs and one WRAM intervention | 1 | 45 | 1 | 11610 |

The first five use controller input only. The last uses the same setup and AI as normal through a positive damaging attack against a party member. At C2:9A81 set the selected member's HP to one and the other four to zero with fallen status. Snapshots bracket the write and the verifier reconstructs every changed byte. The probe leaves the roll, target, damage, result and ROM alone. Earlier removal of every valid target during selection can leave the live-slot retry loop spinning. This test establishes the loss path and return to C0:B013, not subsequent story recovery.

### Encounter and turn records

[Entry](../src/code/encounter.asm) saves the stack at 7E1917. The ordinary path resolves the FE:7F5B encounter index, consumes six header bytes, builds both sides and increments a saturating encounter count. From C2:0033 the [phase table](../src/data/battle_tables.asm) at 0058 drives round setup, input, party preparation, AI and action execution in order 0, 1, 3, 2, 4. Phase 5 handles periodic effects between rounds. Exit bit 0 in direct-page 1B redirects to rewards and cleanup. Outcome 0/2 is victory, 2/0 defeat and 3/0 escape. The nibble table at 0849 shares 11 finalization entries. Ordinary escape exits directly after input. A result may resume battle if cleanup clears the exit bit.

D is 0900 and DBR is 7E in the turn routines. These are lifetime-specific overlays.

| Location, hex | Layout |
| --- | --- |
| 2000, 2280 | Two actor arrays with stride 80. The encounter uses two enemies and five deployed party members in order 04,00,01,02,03. |
| Actor +04..09, +0C..13 | Status masks, two condition timers and temporary stat modifiers |
| Actor +14..1D | Current and maximum HP words, LP pair, WP pair, JP pair |
| Actor +34 | Word recording weapon or spell categories for the growth pass |
| Enemy +37..48 | Two pages of eight actions and one weapon ID per page |
| 153D, 1597 | Six 15-byte command slots per side including a special slot. Actor IDs at 0..4, target at 5, type at 6, bank and action at 7..8, weapon at A. High bit of actor/target selects enemy. |
| 160F, 1611, 162B | Execution cursor, ordered pointers terminated by FFFF, initiative bytes |
| 164B, 1681 | Nine-byte work records per side |
| DP 9E, A0, B0, B6, B8 | Command, result, action data, target, acting character. A0 doubles as best candidate during sorting. |
| Result +1, +5, +6..A, +B, +C | Flag word, landed count, attempt codes, change flags, reported amount word |

[Enemy selection](../src/code/battle_ai.asm) selects a page and derives the upper slot bound from rank, enemy byte 0B, encounter and round. All 12 sampled choices match the actor list and weapon. The [target check](../src/code/battle_target.asm) compares a draw against up to five FE:68CB cumulative thresholds, stride 11, and validates status and range. Target 0C indicates absence in the live target search, 0D disables a turn. [Order](../src/code/battle_turn.asm) repeatedly takes the first largest positive speed. Tests reconstruct the sorted list, its terminator, cleared scores and the executed prefix, since killing the last opponent can abort the rest.

### Calculations and observations

Every one of 579 range calls at 35 distinct direct call sites is checked against the indexed byte, range, output and next index. The reported caller subtracts two from the JSR return word. A wrapper such as RollBattlePercent can serve several consumers. The draws include equal bounds which return zero without advancing. The tests check individual calls, not a prediction of elapsed frames between them.

- [Accuracy](../src/code/battle_hit.asm) uses a weapon requirement of four times the low three bits of FE:0000 + 4 × weapon. The three exercised curves use different combinations of stats DD and DE, proficiency E1 and target evasion. A 1..100 draw succeeds through equality. Victory includes 89 against 72, attempt code 3 with no damage write. An earlier successful strike on actor 2280 logs a damage word of zero and rewrites 170 HP unchanged.
- [Power](../src/code/battle_power.asm) combines four times action power per landed hit, a scaled stat term, a weapon term and a level draw. The BF spell uses a distinct stat term and omits the normal weapon roll. The independent Python functions retain low-word truncations. Defense E0 and half actor byte 21 reduce the factor from 128. Multiply by base power EB, shift right seven, subtract defense times FE:3174 and floor at zero. The observed later modifiers leave these 22 results unchanged. They can change other encounters.
- [Damage](../src/code/battle_damage.asm) compares HP with the adjusted word at E9. Enemy KO clears LP and invalidates the slot. The loss case takes ID 02 from one HP to zero and LP 10 to 9. [Condition handling](../src/code/battle_status.asm) includes the 02 bit set on actor 2280 by C2:9FC5 and cleared by [FE:E92E](../src/code/battle_sides.asm) in the skill route. The same round restores enemy HP from 7 to 11.
- [Payment](../src/code/battle_cost.asm) uses byte 0D bit 5 to select JP. Action 38 spends WP 10 to 9 and does 81 damage. Action BF spends JP 6 to 5 and deals 61 and 41 to separate enemies. The field carries both deductions in their respective runs. Each active member's HP refills to maximum at handoff. The normal route raises ID 03 max WP to 12. The spell route raises ID 01 level byte 26 from 1 to 2. The [4I growth proof](#battle-growth) still supplies the more detailed selector and threshold check.

All changed bytes in the watched actor ranges are replayed across phase boundaries. The final copy checks LP, WP, JP, max HP, eleven levels and dry count by identity. Special modes, other AI scripts, additional effects and non-HP award probability paths remain separate investigations.

## 4K · Persistence

`make persistence` uses the [save controller](../tests/mesen/persistence.lua) adapted from the sibling project's `tools/slot_session.py` and `docs/savegame.md`. It starts at Katarina's verified room checkpoint on each image, initializes only the 8 KiB SRAM window to FF and uses the normal menu. Each load starts **a fresh process at reset**, with only a private 8 KiB copy written to the CPU's 30:6000..7FFF window before the first instruction. No writer savestate is passed to a reader. This exercises the cartridge code, independent of any emulator's file naming or automatic battery flush behavior.

### Service and layout

[RunSlotService](../src/code/save_codec.asm) at C5:ECCA uses D=0600, operation at +06 and zero-based index at +07. Operations 0, 1 and 2 load, store and inspect respectively. SRAM byte 0 stays FF on these routes. Byte 1 remembers the last selection. [Offsets](../src/data/save_slots.asm) are relative to 6002. The three 2,730-byte slots start at 6002, 6AAC and 7556 and fill the window. Masking the index with 3 still permits an out-of-table read. The [save](../src/code/save_menu.asm) and [load](../src/code/load_menu.asm) cursors wrap 1..3 and subtract one at the call.

The first word is a check value seeded with the one-based slot number. Read 341 groups of four little-endian words starting at +2. Within each group ADC propagates carry. Between groups CPY clears it. Discard carry after the last group. The preview compares the sum before publishing any [row fields](../src/code/save_preview.asm). The full copy computes it again, but PLP restores incoming Z before the caller's BNE. The verified rejection is at the menu preview check. Do not rely on a direct call to the copy routine to reject invalid data.

| Slot offset, hex | Source in bank 7E | Meaning |
| --- | --- | --- |
| 000 | Computed | Two-byte check value, written last within the slot |
| 002 | F000..F2FF or F951 onward | Six records of 41 bytes. The [member packer](../src/code/reserve_roster.asm) retains identity, maximum HP, LP, points, levels, techniques and gear. Inactive positions use consecutive reserve records starting at 21. Only a copied reserve advances that pointer. |
| 0F8 | F300..F30C | Name, traits and play time through seconds. Skip the live frame counter at F30D. |
| 105 | F30E..F371 | Includes location, party count, cash and inventory |
| 169 | F372..F449 | Two low nibbles per byte, earlier value first in the low half |
| 1D5 | F44A..F459 | Sixteen full bytes |
| 1E5 | F45A..F469 | Eight packed pairs |
| 1ED | F46A..F55F | Includes actor and story flags, progress and encounter counters |
| 2E3 | F561..F950 | First 21 reserve records. Count byte F560 is skipped. |
| 6D3 | FA41..FA5B | 27 bytes, overlapping the next source range |
| 6EE | FA49..FDFF | The second copy wins on restore |
| AA5 | 4E83..4E87 | Five existing buffer bytes included in the sum. Both serializers stop before these bytes. |

[Python checks](../tools/persistence.py) reconstruct the entire payload from the work area and the five preceding buffer values. These five were all FF here, with uninitialized-read diagnostics from Mesen. Their value on other paths is unknown. The preview takes max LP from the character template and skips preview byte 7. During comparison ignore pre-reset random WRAM, incoming DP38 before it is overwritten, and the unpersisted subsecond counter at save entry (range checked, observed one frame apart). No SRAM byte is ignored.

### Replay evidence

Pair the following on original and rebuild. The controller saves slot one, cancels an overwrite, accepts a later overwrite, saves two and then three. Verify seven complete SRAM snapshots including unchanged cancellation, four commits, the previews and final cursor. Select each slot on a separate cold restart by changing only byte 1 when needed. Each restores protagonist 07 with her eight name bytes and 145 HP in room 025F at 0128,0070. Actor byte F485 is FC and story byte F4AA is 02. Repacking restored values reproduces the payload. No reader changes SRAM.

A flipped bit at slot offset 4AB, a flipped bit at AA9 and a whole FF slot each fail on confirmation while other slots are valid. A fully blank SRAM fails the initial descending scan and never enters the slot picker. The [harness](../tools/survey.py) keys each restart by the digest of its input. `build/persistence/report.json` and `starts.json` record 5,814 sampled starts over 12,428 bytes, of which 3,877 starts and 8,488 bytes are reviewed.

## 4L · Special systems

Run `make special`. The [verifier](../tools/special.py) checks 31 paired scenarios on the Japanese target. Each uses a WRAM fixture. `build/special/report.json` retains outcome comparisons, script requests, rank changes, tournament masks, trace fingerprints and starts seen on only one side. `starts.json` combines 18,937 distinct starts in the instrumented ranges, with 5,934 reviewed (13,004 bytes) at this checkpoint. The two images can take different random branches. Check arithmetic and sorting independently against the actual inputs on **each** side before comparing results.

The translation project's Japanese business, trade panels, commander, training, bracket, tank and fusion tests informed the controls and hooks. All executable probes here live in [tests/mesen](../tests/mesen/). No translated code or data participates in the build. Addresses below are hex. Prices, counts and rates are decimal.

### Field gateways

[Queued actions](../src/code/strategy_field.asm) pass scenario 15 to C3 at C0:B92C. Action 16 and extended 17:18 select the interactive and automatic map paths. [Region selection](../src/code/world_region.asm) walks eleven-byte options at C3:336C. A accepts a valid pair, X invokes C5 and B can exit at the origin when unlocked. Trace the alternate 80 caller at C0:BA19 separately. Extended 17:10 transfers through C0:BA49 to C4. The ACB business route instead uses [town action 13](../src/code/strategy_restore.asm). Field restore calls BE47 and rejoins BC53.

[Other extended actions](../src/code/mode_entries.asm) include 17:17 for the bracket, 19 for EA:8000, 1A for C3:FC03 and its FA:B281 captions, 1B for C2:0006 and 1C for training preparation. 4D installs the FD:E000 lesson diagram at VRAM 3000, 4E restores the field. The staff action loops if its target ever returns. C0:B030 is a shared internal removal point with Y already set.

### Army script and training

* [Entry and frame loop](../src/code/army_loop.asm) switch to DBR 7F, D 0300 at C3:0000, set up the scenario at 431B and run 4398 with conditional pause via 1FD5. Exit 441F counts troop types and conditionally updates saturating history at 7E:FAF8 for a matching leader. Follow B40 for the field consequence.
* [Interpreter](../src/code/army_script.asm) at 4729 clears 7E:F4A3 and 7F:7F61 for evaluation, reads EF scripts via [58]+Y and dispatches at 577E using doubled command bytes 00..5F. FF is special. The [tables](../src/data/army_data.asm) contain 96 handler vectors, a secondary five-way dispatch, 16 group offsets with stride 19 and 12 leader selectors. Handler source includes the [conditions](../src/code/army_tests.asm) and [results](../src/code/army_results.asm). A reviewed vector does not imply a runtime hit.
* `strategy` redirects Julian's 846 to 85B. The initial sides are 20 and 40. 7F:6CD1..4 hold current and initial counts in pairs. Exclusions are at 6CEB and 6CEE. Group bases are 6CF9 and 7C86. At 5EBB after frame 2200 set one live count equal to its exclusions. Compute bits 0 and 1 for zero opposing and friendly strength and bits 6 and 7 for greater enemy or equal strength. Verify EF:BD73 command 22, nested BF7B tests 2B..31 and command 38 at BFE8 or BFF1. Result 80 returns via 024E to idle map 0262. Result 08 reaches reset through B40, leaving F4A3 at 16.
* `orders` queues AAE in the initialized Katarina room. Standby exits, the guide covers four pages, and AB0 preparation opens menu 0A and stores 05 at FAC9. Starting AAF reaches scenario 2. This test stops at entry. The separate goblin fixture covers both army outcomes.

### Treasury and commerce

`court` queues 910 with industry 80, approval 100 and D8 set to 5. 914 selects the levy, 90E applies it. At FC:5AB2..5AEE verify EF10 scratch, including intermediate products. Income is `((approval * industry) >> 8) * rate << 8`. New approval is `(approval * (255 - 5 * rate)) >> 8`. Rates 10, 20 and 40 give 79,360, 158,720 and 317,440 in the F31C/E reserve, with approval 80, 60 and 21. At 100,000 or more, 961 offers spending. Decline at the middle rate and keep the balance at FC:6E5F. Accept at the heavy rate and leave 217,440 at FC:6E55. Zero approval reaches 915. Quitting and refusal for insufficient approval leave the treasury untouched.

`commerce` uses the initialized room because redirecting the early 846 request did not restore the field correctly. ACB with DC set goes through AE2, 13:0A, C0:BC29 and [C4:0000](../src/code/trade_session.asm), D 0A00, DBR 7E. At [71D6](../src/code/trade_negotiation.asm) after acceleration, stage +2 at FFFE or −2 at 0001. Native addition clamps at a limit and sets 4A to 01 or FF. [Settlement](../src/code/trade_outcome.asm) at 74A0 charges 20,400 against 100,000. FA69 moves from 64 to 65 or 63. The successful 762B acquisition sets property 89 in the FA49 bitmap (FA54 bit 1). Rebuilding ownership at 0C7F changes B859 from 15 to 95 on success. F54E advances from 1 to 2 and cash reaches 510,812 or 391,408. B cancellation leaves the entire sampled 96-byte account unchanged. Verify persistence past C4:C466, C0:BC53 and AE1 at FC:AD4D on idle map 025F.

[Rankings](../src/code/trade_ranking.asm) at B000 use eight-byte records containing owner, ID and a little-endian 48-bit valuation. Check descending order, a unique owner zero, CDD0 as its **one-based rank**, and CDD2 as its valuation. Opening rank is 40 of 94 at 1,954,000. Other companies can move during the period. Preserve both rankings even when the player outcomes agree.

### Commander, lessons and tank

`commander` changes F329 at C2:0BCF during the first forest fight. [Window](../src/code/commander_window.asm) and [input](../src/code/commander_input.asm) use one selection through 1E49 and 271D, with moves at 14ED and items at 14F8. Test empty list rejection at 2B64, B back from formation, command bytes at 1588 and party action at 153D. Victory returns 0200. R and confirmation escape with result 3 and leave the enemy at 74 HP. Both restore map 0250.

`lessons` redirects Julian's active field script with the correct bank and limit. In Anna's 984 path choose the later topic through 985, 98C and 98D. The four choices reach 990..993 and change F52E from C0 to E0, D0, C8 or C4 before the diagram. Test absence of scrolls and a missing selection via 98E as separate no-change exits. The two tank variants enter 5B4 or 5B5 with flag 85 set to 3. Follow 5B6, battle 7A or 7B, result 30 and B42..B44 to DA or 28 on map 00C1 or 01EE.

### Tournament

[Menu 09](../src/code/tournament.asm) starts at C5:C080. [Draw slots and tree](../src/data/tournament_data.asm) represent two position lists of eight and four and a 67-byte split-marker tree for four rounds. [Line rendering](../src/code/tournament_lines.asm) and the [menu roll](../src/code/menu_roll.asm) have separate source. The editable archive now uses schema 2 and adds 16 fixed eight-byte Japanese team names at FD:5960. Slots 0 and 10 decimal share a spelling. Twelve missing glyph mappings were checked against the sibling's Japanese teams records. Original Phase 3 fields were compared before changing the archive fingerprint.

`bracket` redirects 846 to 5CC and skips FB:9756..97A6. Check rejection draws, twelve labels through C5:F669, four lanes per 512-byte label, 070C active mask (MSB first, F0FF initially), 070F history, and three distinct matching high-resolution screens. A enters C2 formation. Losing through 5CD and 5D0 yields F4A3 = 20 and B44 on map C1 in this redirected Julian context.

For advancement clear only the first opponent's HP at each of five initial C2:1DF4 entries. Native success 02 triggers C5:C5E3 for four first pairs and another battle. A separate simulation replaces 02 with 00 at C5:C0D2 on the second board, checks all eleven matches and stops at frame 7000 before the divergent script continues. C656 uses PPU result bit 2 to select a loser with exceptions for the player and higher-class teams (ID at least ten). The final displays stage round four at C197 with and without a player win. These are panel tests, not evidence of winning four full rounds.

## 4M · Story and presentation

Run `make story`. [Story verification](../tools/story.py) compares 15 cold-start pairs on the two Japanese images. The sibling's prologue, attract, ending ship and staff roll probes supplied timing and roster leads. Inputs and WRAM interventions are local in [tests/mesen](../tests/mesen/). Keep `build/story/report.json` and `starts.json` private. The matrix records frame budgets, assistance, request lists, event sequence hashes, map changes, branch inputs, outcomes, timing and RGB differences. Individual traces retain every sampled cursor and actor state.

The checkpoint has 21,675 distinct CPU starts in the hooked ranges, 17,137 reviewed (38,232 bytes). All three ending probes have complete listing coverage **within their hooks**. Across the 15 scenarios the verifier checked 16,136 VM steps per side against the cartridge, plus 1,086 in temporary 7E:D5xx scripts. These counts include repeated fetches. Original and rebuilt requests and sampled VM steps matched in sequence with frame numbers removed. Neither side had unique sampled starts. Of 59 picture pairs, 21 differed on animated scenes. Require the static staff cards and coast to match exactly. Retain the remaining pixel counts for investigation. The timing and rendering claims are narrower than ROM identity.

### Controller matrix

[Grid](../src/code/hero_grid.asm) service 05 uses two groups of four. `opening(slot,false)` pulses Start, selects the lower group for slots 4..7, moves down by slot modulo four, accepts default name, star and specialty, then pulses A. At C5:8A57 check X = 34 × slot for EF:8000. At 8A85 X = 4 × slot selects the [FE:961B record](../src/data/hero_data.asm). At 8B59 use **member ID** × 8. Verify the first member's sprite, ID and equal current and maximum HP at C0:0156.

All paths request 800 first. IDs and maps in this table are hexadecimal. HP and party sizes are decimal. The [short runs](../tests/mesen/heroes.lua) stop at 9,800 frames except Mikhail at 6,400 and Katarina at 7,800. Two [longer replays](../tests/mesen/chapter.lua) check the entire request prefix again and bring Mikhail and Monika to idle control at 17,600 and 14,900 respectively.

| Slot and hero | Member | HP | Opening requests after 800 | Map path through idle control | Party |
| --- | ---: | ---: | --- | --- | ---: |
| 0 Julian | 0 | 75 | 846 848 849 84A 84C B4B B49 | 24B 249 24A 250 | 6 |
| 1 Thomas | 3 | 75 | 846 848 849 84A 84B 84C B4B B49 | 24B 249 24A 250 | 6 |
| 2 Mikhail | 5 | 150 | 844 848 849 845 852 then 858 85A B39 B3A B3B | 24D 24C 249 252 24E 24F 24E 262 | 2 |
| 3 Khalid | 4 | 175 | 847 84A 84C B4B B49 | 24A 251 24A 250 | 6 |
| 4 Sarah | 2 | 55 | 846 848 849 84A 84B 84C B4B B49 | 24B 249 24A 250 | 6 |
| 5 Ellen | 1 | 100 | 846 848 849 84A 84C B4B B49 | 24B 249 24A 250 | 6 |
| 6 Monika | 6 | 50 | 840 841 401 842 843 848 849 84A then 84C B4B 84D B49 | 255 258 255 256 25F 249 24A 250 | 6 |
| 7 Katarina | 7 | 145 | 840 841 401 842 B48 B3A | 255 258 255 256 25F | 1 |

[Name entry](../src/code/hero_name.asm) has two 9 × 11 Japanese key planes with FF holes. [Trait code](../src/code/hero_traits.asm) uses FE:0600 + 48 × member and template offsets 28 and 2A. Verify X twice on the template, then twice the chosen specialty at C5:9651. FE:9706 supplies the level offset and item. Choice 8 increments F030, outside the five weapon levels used for WP. Its effect needs a separate trace.

Six openings cross FC:1836 (11 05). Action 11 reads the FC:FB00 directory and invokes [BeginMapTransfer](../src/code/transitions.asm). The twelve measured spans to FC:1838 took 165..167 frames. FF:687C was first seen 159..161 frames after issue, FF:6900 three or four frames later and the VM resumed three frames after that on map 249. Some controller runs already differed by one 30-frame input period before the transfer. These measurements do not change the narrower paired timing check in `make vm`.

### Automatic presentation

[Legend probe](../tests/mesen/legend.lua) leaves the controller alone for 18,000 frames. [Presentation](../src/code/legend.asm) uses [text](../src/code/legend_text.asm), sprite and palette helpers. Check FF:3935 and 3970 at both ends of four ranges bounded by FC:093D, 09C9, 0A76, 0B3E and 0BD7. After 805..808, 809 and eight B4C requests, actions 19:F0..F3 and 15:10 have entered C2 four times and C3 once. Follow C0:00C4, 00DA, the [title](../src/code/title.asm), [reveal](../src/code/title_reveal.asm), FF:3423 and another 805. A second run presses Start at frame 2500 in 805 and reaches the title through 00DA without the demos.

### Assisted endings

[Ending probe](../tests/mesen/ending.lua) has three independent routes. Early redirection of the first 846 request straight to AE4 stalled on field restore. For both long runs, first let Julian reach map 24B at FC:142E. Replace the live VM cursor, limit and ID with AE4 at FC:B01A..B0FE. These exercise the ending from an initialized field. They give no evidence for the prerequisites of an unassisted final victory.

* `pair` sets F319 to two and the high nibble of F483 to C. The party starts with IDs 0 and 1. Following B2C, 885 occurs twice. FC:B0DD reads flag AD with F4C0 low nibble two. The story enters AED and AEE. AF0 at FC:B1CB tests 32 and skips to AF1 at FC:B26B. Four 2B FF holds.
* `convoy` sets six members with IDs 0, 17, 30, 14, 34 and 24 decimal. The five replacements receive sprite types, HP and a byte at +1B. F483 remains AA. Six 885 requests precede AE5..AEE. AF0 continues at FC:B1D0. Ten holds.
* `staff` redirects request 846 to AF1 and starts eight bytes before the limit, FC:B2A6. Verify 2B 20, 4F 0D, 2B 20 and 17 1B. This path isolates the credit cards.

AE4 enters EA:8000 with NMI FF:00B1. The [scene setup](../src/code/cinematic.asm) uses D=0600 with a 544-byte OAM buffer at 2000, register shadows and channel transfers. NMI becomes EA:B2E3. Follow the [initial groups](../src/code/scene_first.asm), six motion vectors at 8630, [Mode 7 and orbit points](../src/code/scene_second.asm), [window effects](../src/code/scene_windows.asm), [vector math](../src/code/scene_vectors.asm) and [third sequence](../src/code/scene_third.asm). The field NMI is restored before the C3 calls.

The four [captions](../src/code/caption_scene.asm) install C3:FC62. At FC59 verify input selectors 1, 7, 6 and 4 against 130E and FA:B281 + 8 × selector. Program numbers are 38, 3E, 3D and 3B hex. The [animation interpreter](../src/code/caption_vm.asm) indexes EF:DF00 or DF88. D9:B300 groups have twelve-byte spawn records, each specifying a count. Actor stride is 54 bytes. Secondary slots begin at offset 12FC hex (slot 90 decimal). [217 command records](../src/data/caption_data.asm) at C3:BC41 contain two local targets, step, flags and a final word. Bit zero yields. Bit one saves the cursor. Both dispatch columns are recorded independently of handler coverage.

### Staff and terminal screen

All three routes reach C0:BB7C and [C2:FD6F](../src/code/staff_roll.asm). [Data](../src/data/staff_data.asm) covers D7:EA3C..EE0A inclusive. [Python](../tools/credits.py) independently parses 17 twenty-byte demo records, 17 fourteen-byte actions, five DMA records, 31 objects, 18 page pointers and FF-terminated lists, and 63 position pairs. Check line, ID, X, Y, D7 pointer and page against EB:ED47. Line indexing continues across pages. Each C2:FED2..FEDA hold lasts 180 frames. Check both [interlude](../src/code/staff_demo.asm) cursors before advancement. After the eighteenth card, both palette halves brighten, the cursors are EB90 and EC7E, NMI is FE:A032 and the [terminal display](../src/code/staff_video.asm) reaches the wait loop at C2:FF05.

## 4N · Native integration

The [64-bank review](integration.md) reconciles 198,317 reviewed starts and 104,682 observed starts in the primary physical listing. All 152 indirect sites have an identified mechanism. The [combat interrupt return](integration.md#indirect-transfers) and [dual-width bid exit](integration.md#bidding) include independent runtime checks. The [coverage report](coverage.md) keeps static code, executions, typed tables and opaque storage separate. See the [progress report](progress.md) for deltas, limitations and the next decision.
