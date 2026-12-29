# Measuring progress

[English progress](phase7-report.md) counts installed products, consumer checks and runtime evidence separately. The stock byte ledger below stays independent.

[Plan](../PLAN.md) · [Development](../DEVELOPMENT.md) · [Phase 0 results](feasibility.md)

A matching build answers one yes/no question. Report **physical representation**, **understanding**, **editability** and **runtime observations** alongside it. Never combine these into a single completion score.

## Phase 6 · Completion review

[Final assessment](phase6.md#6n--final-reconciliation) · [Full evidence](phase6.md) · [Bank and family counts](resource-coverage.md) · [Core CPU coverage](coverage.md) · [How to reproduce](../DEVELOPMENT.md#phase-6-review-tools)

| Measurement | 5N | 6N |
| --- | ---: | ---: |
| Physical owners | 10,525 | 10,527 |
| Reviewed 65816 and SPC700 instruction bytes | 434,412 + 6,912 | 434,412 + 6,912 |
| Structured bytes with tables and driver data | 3,101,521 | 3,107,405 |
| Verified copies | 17,675 | 18,763 |
| Opaque intervals and bytes | 509 / 633,784 | 507 / 626,812 |
| Proven fill and unassigned bytes | 0 / 0 | 0 / 0 |
| Resource records / secondary views | 30,409 / 937 | 30,592 / 937 |
| Named CPU entries | 5,221 | 5,221 |
| CPU contracts / union bytes | 18 / 458 | 55 / 2,150 |
| SPC contracts / union bytes in this register | 0 / 0 | 9 / 237 |
| Used aliases | 3,631 | 3,638 |
| Top-level glossary keys / indexed keys | 39 / 1,378 | 268 / 1,382 |
| Fixed resource IDs exercised | 13 | 28 |
| Relocation specimens | 0 | 1 shared menu boundary |
| Event edits with gameplay evidence | 1 | 2 |
| Observed CPU starts / bytes on reference inputs | 104,682 / 228,905 | 106,866 / 233,605 |

**6N checkpoint, 2026-12-28.** The core regression passed 311 ROM-free and 59 private tests, two clean builds and a warm rebuild. All 31,529 units repacked. The extended review passed, including the independent core and the [reference comparison](phase6.md#execution-evidence-by-input). See the [exception register summary](phase6.md#exceptions-and-next-investigations) for continuing work.

The CPU observation comparison adds the extended scenarios. [The core table](coverage.md) still counts the original ten groups, including its original contract subset. Read the [full contract index](routines.md), [memory guide](memory.md) and [schema counts](formats.md) separately. At 6N, 418 of 571 named resource consumer entries appeared in the core captures. This does not prove that all records feeding any of them were actually read. Cold runs can cover different PCs. Neither instruction hits nor decoded output sizes earn physical byte credit.

**Updated core sample in 8F3.** The [fixed army power-on test](integration.md) covers 240 more instruction starts in C3, 501 more instruction bytes, five more entries and the second reader of `ArmyMotions`. The current core sample has **104,922 starts, 229,406 bytes and 419 of 571 resource readers**. The 24 paired review scenarios bring the combined observation to 107,026 starts and 233,956 bytes. The table above retains the historical 6N counts. The Japanese ROM, instruction boundaries and ownership totals did not change.

## Phase 5 · Resource reconstruction

The [Phase 5 report](phase5.md) explains the checks behind these measurements. Use [resource coverage](resource-coverage.md) for the current successor to the 508-family baseline and 64 banks and [native coverage](coverage.md) for the 17 CPU subsystems. `make progress` reports the link. `make accounting` checks the larger evidence set after `make regression`.

| Exclusive producer | 4N bytes | 5N bytes | Change |
| --- | ---: | ---: | ---: |
| 65816 instructions | 434,412 | 434,412 | 0 |
| Existing typed records, assembly tables, vectors and header | 172,693 | 172,693 | 0 |
| Re-encoded resources | 0 | 2,928,198 | +2,928,198 |
| SPC700 instructions | 0 | 6,912 | +6,912 |
| SPC700 tables | 0 | 630 | +630 |
| Verified copies | 0 | 17,675 | +17,675 |
| Proven fill | 0 | 0 | 0 |
| Private and unresolved opaque slices | 3,587,199 | 633,784 | −2,953,415 |
| Total | 4,194,304 | 4,194,304 | 0 |

**Representation at 5N.** Typed data including encoded assets covered 3,101,521 bytes. The physical resource pipeline decodes and exactly re-encodes 30,409 units. Another 937 views reproduce pre-existing assembly tables without expanding that total. Seventeen unindexed candidate decodes remain opaque despite matching their input. The [current dispositions](../analysis/dispositions.json) supersede the 509 at 5N. See [the four changes](phase6.md#6c--resources-and-ownership). No credit for the decoded size, shared references, repeated FF or private audio.

**Evidence at 5N.** 198,317 reviewed 65816 starts include all 104,682 measured starts. The SPC700 has 3,351 reviewed starts including ten alternate entries. The paired boot test observes 2,063. Of 569 associated CPU reader entries, 416 executed in the integrated scenarios. A reader hit cannot establish that all referring IDs were selected. The 1,378 top-level schema fields are distinct within each family. The separate [glossary](../analysis/structures.json) then documented 39 of them in 13 families by name. Runtime edit proofs cover 13 resource IDs and event 846. The [14 cross-resource issues](../analysis/resource-issues.json) complement the 74 native investigations.

**5N checkpoint, 2026-12-28.** Phase 5 complete. Both clean links and the incremental link passed `make regression`, including 260 ROM-free tests, 59 private tests and paired runtime checks. `make repack` independently verified all 31,346 records and views. [Reproduction results](phase5.md#reproducibility-checks) include timings and negative controls.

## Phase 4 · Native expansion

### 4N checkpoint · Phase 4 complete

The Japanese build matches **4,194,304 bytes**. [Native integration](integration.md) joins the current WLA listing to ten evidence groups across all 64 physical banks. The [coverage tables](coverage.md) report source, observed starts and entries for 17 subsystems. No Phase 5 work is included.

| Measure | End of Phase 4 | Net change since Phase 3 | Net change since 4M |
| --- | ---: | ---: | ---: |
| Reviewed 65816 starts | 198,317 | +198,242 | +142,217 |
| Reviewed instruction bytes | 434,412 | +434,272 | +311,138 |
| Native table bytes | 24,894 | +24,894 | +14,249 |
| Other typed bytes | 147,799 | +128 | 0 |
| Opaque bytes | 3,587,199 | −459,294 | −325,387 |
| Unassigned bytes | 0 | 0 | 0 |

**Source and understanding.** There are 6,667 CPU sections across 404 assembly modules and 458 native table sections. The 5,221 named entry addresses include 3,336 direct call targets and 1,948 dispatch destinations, with 63 shared between those sets. Of the 5,221, 2,837 executed at least once. These counts include alternate entries, stubs and shared tails. The first [audited contract register](../analysis/contracts.json) explicitly covers 18 routines and 458 bytes across the 17 groups. Many more routines have source comments and subsystem notes. Only the register receives the stricter contract count. The [development guide](../DEVELOPMENT.md#refresh-the-native-checkpoint) defines the checks.

The source index records 3,631 referenced WRAM and direct-page aliases. Aliases can share physical bytes. See [field actors](integration.md#actor-lifetimes-and-queued-actions), [combat packets](integration.md#command-lifetime-and-effects), [presentation tracks](integration.md#track-contract), [trade sides](integration.md#bidding) and [persistence](phase4.md#4k--persistence) for field layouts and reuse. Typed data totals 172,693 bytes, including the Japanese event archive, names, battle directory, header, vectors and native tables. This does not expand the tested edit scope beyond the Phase 3 proof.

**Runtime.** All 104,682 distinct starts in the primary observations have reviewed source. These cover 228,905 instruction bytes. The remaining 93,635 reviewed starts (205,507 bytes) have static evidence only within this survey. There are no unresolved observations, direct destinations, table destinations or open boundary conflicts in the current join. The [bid-window overlap](integration.md#bidding) accounts for an additional interpretation of six bytes without double credit. [Generated trade code](integration.md#runtime-generated-trade-copy) executed 146 times per side without adding cartridge bytes. [Combat interrupt checks](integration.md#indirect-transfers) verified 1,062 returns per side. The reports distinguish fixture setup and controller input. Timing profiles, animated scene differences and unobserved IRQ paths remain visible.

**Regression.** On 2026-12-27, `make regression` passed 176 ROM-free tests, 43 private tests, 256 opcodes at two widths, four bank wraps, paired scenarios and the reversible event 846 proof. Two clean builds and a warm link matched the target. Negative checks covered invalid inputs, stale and corrupted artifacts, operand changes, raw-byte substitution and missing FF. A cached `make integration` reused all three objects and reproduced [the coverage snapshot](coverage.md) exactly. An independent sum across 7,265 ledger records and 7,318 bank-bounded spans agreed with all 64 rows.

**Limitations.** 182 opaque ranges occupy 85.53% of the image. The proportion of all native code identified remains unknown. The [74 investigations](../analysis/queue.json) include unobserved handlers, candidate islands, possible alternate entries, bounds, register behavior and route coverage. In particular 94 section starts have no incoming edge in the current model. The 408 apparent long-transfer patterns in opaque ranges have no credit as code. The [title correction](integration.md#display-contracts) removed a false second RTS.

**Historical recommendation.** Review the remaining native uncertainties before authorizing a first Phase 5 asset family. A useful initial test would pair one already traced map or interface stream with its reader, exact stored boundaries, a deterministic encoder and a reversible private edit. Keep the Japanese target unchanged and retain opaque ownership until the original bytes can be reproduced. Translation and remaster changes remain separate later work.

### 4M checkpoint

[4M](phase4.md#4m--story-and-presentation) passed. **56,100 reviewed starts and 123,274 native bytes** in 1,905 CPU sections across 111 modules. Gains since 4L are 13,923 starts, 31,166 instruction bytes and 2,995 typed table bytes. Since Phase 3 gains are 56,025 starts and 123,134 instruction bytes. Typed data including header and vectors totals 158,444 bytes, of which 10,645 are native tables. Opaque slices occupy 3,912,586 bytes. The opening index records 804 named reviewed static call targets, 198 named executed targets, 1,405 referenced WRAM aliases and 547 pending direct destinations. The opening covers 12,753 reviewed starts with 4,391 pending and no conflicts.

All 114 ROM-free and 43 private tests, the WLA matrix, paired emulator checks, clean and warm matches and negative controls passed. The 15 paired story routes cover 17,137 reviewed starts of 21,675 sampled. All eight openings reached idle field control. Two assisted ending branches and an isolated staff route reached the final display. Animated screen differences remain visible in the route matrix.

### 4L checkpoint

[4L](phase4.md#4l--special-systems) passed. **42,177 reviewed starts and 92,108 native bytes** in 1,578 CPU sections across 85 modules. Gains since 4K are 6,677 starts, 14,436 instruction bytes, 469 typed table bytes and 128 Japanese team name bytes. Since Phase 3 gains are 42,102 starts and 91,968 instruction bytes. Typed data including header and vectors totals 155,449 bytes, of which 7,650 are native tables. Opaque slices occupy 3,946,747 bytes. The opening index records 592 named reviewed static call targets, 181 named executed targets, 1,031 referenced WRAM aliases and 496 pending direct destinations. The opening covers 10,218 reviewed starts with 6,926 pending and no conflicts.

All 110 ROM-free and 43 private tests, the WLA matrix, paired emulator checks, clean and warm matches and negative controls passed. The 31 paired special mode fixtures cover 5,934 reviewed starts of 18,937 sampled, including government, army and training, tournament, commerce, commander, tank and magic lessons.

### 4K checkpoint

[4K](phase4.md#4k--persistence) passed. **35,500 reviewed starts and 77,672 native bytes** in 1,231 CPU sections across 68 modules. Gains since 4J are 1,588 starts, 3,371 instruction bytes and six typed table bytes. Since Phase 3 gains are 35,425 starts and 77,532 instruction bytes. Typed data including header and vectors totals 154,852 bytes, of which 7,181 are native tables. Opaque slices occupy 3,961,780 bytes. The opening index records 474 named reviewed static call targets, 180 named executed targets, 850 referenced WRAM aliases and 317 pending direct destinations. The opening covers 10,216 reviewed starts with 6,928 pending and no conflicts.

All 103 ROM-free and 43 private tests, the WLA matrix, paired emulator checks, clean and warm matches and negative controls passed. The writer and seven cold restarts cover 3,877 reviewed starts of 5,814 sampled. The verifier reconstructs all three slots and checks overwrite, cancellation, restored flags, blank and damaged copies.

### 4J checkpoint

[4J](phase4.md#4j--combat) passed. **33,912 reviewed starts and 74,301 native bytes** in 1,188 CPU sections across 64 modules. Gains since 4I are 3,925 starts, 8,605 instruction bytes and 44 typed table bytes. Since Phase 3 gains are 33,837 starts and 74,161 instruction bytes. Typed data including header and vectors totals 154,846 bytes, of which 7,175 are native tables. Opaque slices occupy 3,965,157 bytes. The opening index records 458 named reviewed static call targets, 177 named executed targets, 824 referenced WRAM aliases and 315 pending direct destinations. The opening covers 10,125 reviewed starts with 7,019 pending and no conflicts.

The full regression passed with 98 ROM-free and 43 private tests, paired emulator checks, the WLA matrix, clean and warm matches and negative controls. The six combat cases include five controller routes and a controlled defeat. They cover 3,676 reviewed starts of 15,746 sampled. All 579 range calls and 22 damage results match the independent model.

### 4I checkpoint

[4I](phase4.md#4i--characters) passed. **29,987 reviewed starts and 65,696 native bytes** in 1,049 CPU sections across 54 modules. Gains since 4H are 4,042 starts, 8,468 instruction bytes and 3,221 typed table bytes. Since Phase 3 gains are 29,912 starts and 65,556 instruction bytes. Typed data including header and vectors totals 154,802 bytes, of which 7,131 are native tables. Opaque slices occupy 3,973,806 bytes. The opening index records 350 named reviewed static call targets, 177 named executed targets, 766 referenced WRAM aliases and 145 pending direct destinations. The opening covers 10,124 reviewed starts with 7,020 pending and no conflicts.

The 93 ROM-free and 42 private tests, WLA matrix, paired Mesen regression, exact clean and warm builds and negative rebuilds passed. Eleven paired cases cover 6,024 of 8,128 observed starts. The 38 party commands, four gear transactions and a controller-only victory verify active and reserve records, packing and capacity, preview lifetimes and HP gains. The remaining 2,104 sampled starts include menu helpers and C2 routines for the upcoming combat work.

### 4H checkpoint

[4H](phase4.md#4h--field-and-world) passed. **25,945 reviewed starts and 57,228 native bytes** in 918 CPU sections across 45 modules. The field milestone added 8,791 starts, 19,449 instruction bytes and 2,176 typed table bytes. Since Phase 3 gains are 25,870 starts and 57,088 instruction bytes. Typed data including header and vectors totals 151,581 bytes, of which 3,910 are native tables. Opaque slices occupy 3,985,495 bytes. The opening index records 291 named reviewed static call targets, 156 named executed targets, 661 referenced WRAM aliases and 136 pending direct destinations. It covers 8,825 reviewed starts with 8,319 pending and no observed conflicts.

The 84 ROM-free and 41 private tests, WLA matrix, paired Mesen regression, exact clean and warm builds and negative rebuilds passed. Three field routes cover 6,599 reviewed starts of 8,434 sampled. The map parser walks all 662 distinct prefixes without claiming their bytes. The directory and actor tables are in the build. Two maps, three loads, 15 live NPC records, 736 movement updates and 6,933 dispatches have paired runtime checks. Next is membership, equipment and growth in 4I.

### 4G checkpoint

[4G](phase4.md#4g--menus-and-interface) passed. **17,154 reviewed starts and 37,779 native bytes** in 545 CPU sections across 28 modules. Gains since 4F are 5,150 starts, 10,975 instruction bytes and 986 typed table bytes. Since Phase 3 gains are 17,079 starts and 37,639 instruction bytes. Typed data totals 149,405 bytes including 1,734 native table bytes. Opaque slices occupy 4,007,120 bytes. The index finds 219 named reviewed static call targets, 126 named targets on the opening route, 461 referenced WRAM aliases and 83 pending direct destinations. The opening reaches 6,672 reviewed starts with 10,472 pending. No observed conflicts remain on the tested routes.

Twelve paired menu cases passed, including 64 recovery updates and two reserve boundaries. Of 8,209 C5 starts sampled by the bank probes, 5,296 have reviewed instructions. The gate passed 76 ROM-free and 39 private tests, opcode and wrap checks, clean and warm matches, paired emulator regression and negative builds. The first 4H trace exposed a previously incorrect immediate width in choice highlighting. Correcting it preserved both byte and instruction totals.

### 4F checkpoint

[4F](phase4.md#4f--dialogue-windows-and-glyphs) passed. **12,004 reviewed starts and 26,804 native bytes** in 411 CPU sections across 22 modules. Since 4E this adds 3,082 starts, 5,981 instruction bytes and 28 table bytes. Since Phase 3 it adds 11,929 starts and 26,664 instruction bytes. Typed data totals 148,419 bytes, including 748 native table bytes. Opaque slices occupy 4,019,081 bytes. Of 17,144 opening starts, 5,299 have reviewed instructions and 11,845 remain candidates. The index finds 143 named reviewed static call targets, 97 executed, 340 referenced WRAM aliases, 69 pending direct destinations and zero observed ownership conflicts.

The suite passed 65 ROM-free and 39 private tests, the opcode and bank checks, clean and warm matches, negative builds and paired Mesen checks. Six dialogue cases verify both name sources, room gates and both replies. The controller route to Katarina’s room now supplies independent per-image checkpoints for menus in 4G.

### 4E checkpoint

[4E](phase4.md#4e--field-event-interpreter) passed. **8,922 reviewed starts and 20,823 native bytes** in 353 CPU sections. The gain from 4D is 3,531 starts and 7,960 bytes. The gain since Phase 3 is 8,847 starts and 20,683 bytes. Typed data totals 148,391 bytes, including 720 native table bytes. Opaque slices occupy 4,025,090 bytes. The opening reaches 3,251 reviewed starts and 77 named reviewed call targets. Its 13,893 pending starts remain candidates. The index finds 107 named static reviewed call targets, 80 outstanding direct destinations and no observed ownership conflicts.

The gate passed 60 ROM-free and 39 private tests, opcode checks, clean and warm matches, negative builds and paired Mesen probes. The extended controller route checks 341 dispatches and 67 complete packet lifetimes. Sixteen additional single-tick experiments exercise the VM boundary cases. Every primary and extended VM slot has a named handler. Other subsystems still own much of the downstream work, including queued actions. Next is dialogue rendering in 4F.

### 4D checkpoint

[4D](phase4.md) passed. **5,391 reviewed starts and 12,863 native bytes** in 178 CPU sections, up 989 starts and 2,190 bytes since 4C or 5,316 starts and 12,723 bytes since Phase 3. Typed data totals 148,043 bytes, including 372 native table bytes. Opaque slices occupy 4,033,398 bytes. The opening reaches 2,873 of the reviewed starts and 73 named reviewed call targets. Its 14,271 pending starts remain candidates. The static index finds 77 named reviewed call targets and 204 referenced WRAM definitions including aliases.

The suite passed 55 ROM-free and 39 private tests, the encoding matrix, matches, negative builds and paired Mesen checks including 333 input samples, 329 repeat calls, 32 action packets and 29 subcommands. The boot comparison recognizes two measured timing profiles. See [verification notes](phase4.md) and the [queue](../analysis/queue.json). Next is the field interpreter in 4E.

### 4C checkpoint

[4C](phase4.md#4c--interrupts-and-hardware-transfers) passed. The current build has **4,402 reviewed starts and 10,673 native bytes**, up 2,926 starts and 7,231 bytes since 4B. The increase from Phase 3 is 4,327 starts and 10,533 bytes. There are 137 named CPU sections. All 1,290 starts on boot65 have source. The opening reaches 2,518 reviewed starts and 49 named reviewed call targets. Its 14,626 pending starts are candidates. Two of fourteen identified interrupt entries have execution evidence here. The active hardware probe checked 954 returns, 2,815 DMA transfers and 522 HDMA enables on both images.

Typed data totals 147,715 bytes including the new 44 native table bytes. Opaque slices account for 4,035,916 bytes. The suite passed 50 ROM-free and 39 private tests plus the 512-case opcode matrix and four bank-wrap cases, full matches, negative builds, boot, opening and edit checks. Next is scheduling and controller behavior in 4D.

### 4B checkpoint

[4A and 4B](phase4.md) passed. The 4B checkpoint has 1,476 reviewed 65816 instruction starts in 3,442 bytes, up 1,401 starts and 3,302 bytes from Phase 3. Its 54 named CPU sections include partial routines, branch blocks and wrappers. The opening invoked 37 distinct named reviewed call targets plus a separate interior entry at C0:06B0. The [source](../src/code/) and [memory map](../src/wram.asm) cover startup, device setup, work areas, presentation and field entry. The [investigation queue](../analysis/queue.json) records remaining hypotheses. Next work covers interrupts and hardware transfers.

| 4B route | Observed starts | Also reviewed | Pending | Observed bytes |
| --- | ---: | ---: | ---: | ---: |
| Cold boot, 65 frames | 1,290 | 1,103 | 187 | 2,952 |
| Julian to first pause | 17,144 | 1,294 | 15,850 | 36,609 |

These sets overlap. The opening index includes 293 distinct call targets, 1,271 operand bases and 58 observed indirect edges. Structured bytes remain at 147,671 including header and vectors. Opaque bytes fall to 4,043,191. The 4B gate passed 44 ROM-free and 39 private tests, 512 synthetic encodings, cold and warm matches, rollback, negative controls and paired Mesen checks.

## Phase 3 · Historical checkpoint

The [data pilot](phase3.md) moves 147,591 bytes out of opaque slices. There are 85 sections. The 69 raw inclusions and eight independently regenerated data inclusions use the same WLA directive. Only the latter have a verified typed producer, record-level tests, product hashes and an exact linked span. The native instruction count stays at 75 starts.

| Producer | Bytes | Change from Phase 2 |
| --- | ---: | ---: |
| 65816 | 140 | 0 |
| Header and vectors | 80 | 0 |
| Event ends | 6,144 | +6,144 |
| Event VM | 139,257 | +139,257 |
| Character names | 2,048 | +2,048 |
| Battle message directory | 142 | +142 |
| Opaque | 4,046,493 | −147,591 |
| Unassigned | 0 | 0 |

| Data set | Round-tripped | Empty | Consumer-tested edit | Remaining scope |
| --- | ---: | ---: | --- | --- |
| Event slots | 3,072/3,072 | 347 | One glyph in 846 | 2,724 other populated events and all other fields lack an in-play edit proof |
| Character names | 256/256 | 0 | None | All 256 await runtime verification |
| Battle spans | 70/70 | 4 | None | All 70 are read-only, including the four empty spans |

The edit command allows limited offline experiments in 401, 846 and character names. Menus and relocation remain locked. The script archive contains 89,126 VM operations and no held bytes. No new native routine or WRAM contract is claimed. See `build/data.json` for ambiguity records and `build/variant/report.json` for execution evidence.

## Phase 2 · Historical snapshot

The [analysis pilot](phase2.md) adds 37 bytes of startup code, 67 bytes of event selection and 23 bytes of dispatch. The permanent build now has 75 instruction starts across six named CPU sections. Sampled execution covers the three new sections and reset. The Phase 1 boot also exercised NMI. IRQ execution remains unobserved. A section may represent only part of a routine.

| Producer | Bytes | Change from Phase 1 |
| --- | ---: | ---: |
| 65816 | 140 | +127 |
| Header and vectors | 80 | 0 |
| Opaque | 4,194,084 | −127 |
| Unassigned | 0 | 0 |

The ledger expands to 75 sections, including 67 binary inclusions. `build/progress.json` accounts for physical source. `build/analysis/report.json` compares the 73 starts inside the pilot with reviewed listings and Mesen. The two interrupt stubs are outside that comparison. Every script, handler table and handler body remains opaque. No editable records certified. The denominator for whole-game native code coverage remains unknown.

## Phase 1 · Historical snapshot

`make match` writes the expanded ledger and per-bank totals to `build/progress.json`. `make progress` independently rechecks the verified products and regenerates that report and `build/progress.md`. At Phase 1, deltas used the empty project at the end of Phase 0. Current deltas use Phase 2.

| Producer | Accepted bytes | Basis |
| --- | ---: | --- |
| 65816 | 13 | Six instructions in three named stubs, verified against source listings |
| Header | 48 | Independent field round trip, including 16-byte extended header |
| Vectors | 32 | Sixteen words checked individually, including reserved entries |
| Opaque | 4,194,211 | 65 fixed incbins, including all event banks |
| Unassigned | 0 | 70 sections cover all 64 banks |

The [entry contracts](phase1.md#entry-contracts) document three stubs and two 24-bit WRAM slots. Two stubs were observed executing. The IRQ transfer remains unobserved. These are entry stubs, with no claim of complete handler analysis. No editable game records certified. No estimate of total executable bytes. The JSON reflects source representation, while `build/smoke.json` records execution separately.

## Phase 0 · Historical experiment

| Physical source in the disposable experiment | Bytes | Share of image |
| --- | ---: | ---: |
| Original slices, including header and vectors | 4,048,890 | 96.53306% |
| Event bodies regenerated from operations | 139,257 | 3.32015% |
| Event end tables regenerated from lengths | 6,144 | 0.14648% |
| 65816 mnemonic output | 13 | 0.00031% |
| **Total** | **4,194,304** | **100%** |

The assembler consumed 4,194,291 bytes via binary inclusions. Of these, 145,401 had a verified structured producer. Count the producer and record the inclusion mechanism separately. The 89,126 event operations belong to a script VM. They contribute zero 65816 instruction bytes.

**Project baseline at the end of Phase 0** — There was no persistent matching build then. All 4,194,304 bytes are unassigned, zero accepted instruction bytes, zero documented routines, zero certified editable records. Percentage of all native code disassembled is **unknown**. This does not discard earlier knowledge. It keeps experimental and inherited evidence separate from audited project source.

## Ledger conventions

One primary owner for each physical half-open interval `[start,end)`. Use sorted integer file offsets, stable IDs, bank boundaries, source path and symbol, producer kind, role, evidence IDs, confidence, tests and outstanding questions. Store bus aliases and overlapping reads as secondary views. Split mixed code and inline tables at actual boundaries. Record non-contiguous functions as sets of spans. Cross-bank objects may share one logical ID.

| Exclusive producer kind | Qualification for byte credit |
| --- | --- |
| Unassigned | No owner yet. Permitted during planning only. |
| Opaque | Slices of the input, byte dumps, literal arrays without a schema, incbins of unvalidated transforms and raw macro expansions. Reformatting changes nothing. |
| Native instructions | Verified instruction boundaries, appropriate processor and addressing mode, review of reachability or static evidence, and mnemonic source matching the emitted interval. Separate 65816 and SPC700 totals. |
| Structured data | Typed records, pointers, header fields or VM instructions regenerated from validated fields. Require independent boundary checks and exact encode/decode tests. Split out any held bytes. |
| Re-encoded assets | Editable source with a deterministic encoder reproducing the original stored stream. Report compressed ROM bytes once. Track decoded dimensions separately. |
| Verified copy | Exact replica derived from a verified encoded source with matching physical extent. Exclude from structured and independent asset totals. |
| Explicit fill | Exactly reproduced run with evidence for its bounds and meaning. An FF scan alone is opaque. Fill never earns code or structured-data credit. |

Track role independently, for example `65816`, `SPC700`, `event`, `graphics`, `directory`, `unknown`. A confirmed code region may still be opaque. A decoded asset without an exact encoder is still opaque for representation. A disputed CPU/data overlap gets a conflict flag and stays opaque pending review. Count an emitted macro by its audited expansion. Treat copied ROM data executed in WRAM and uploaded SPC code as distinct runtime views of stored bytes.

## Reporting rules

1. **Integrity** — Check sorted intervals for positive lengths, exact adjacency from 0 through 4,194,304, 65,536 bytes per bank and no duplicate owner. Compare actual writes, explicit end labels and producer outputs with the ledger. Reject implicit fill, overlap and unaccounted bytes even on a matching hash. Record input and output size, SHA-256 and first differing offset.
2. **Representation** — Sum lengths per producer and bank. Show absolute and delta bytes. Divide only by the fixed image size for image shares. Label native mnemonic bytes divided by confirmed native bytes as coverage of *identified code*, with both counts and the unknown pool visible. A zero denominator is N/A. Report unresolved candidate code separately.
3. **Understanding** — For each processor, track unique confirmed routines, meaningful names and documented contracts. A documented routine needs purpose, caller/entry state, inputs and outputs, clobbers, memory effects, exits, relevant evidence and caveats. Exclude auto-labels and stubs with only address comments. Count shared tails once. Report documented native bytes as the union of qualifying spans, excluding contested shared spans. Count typed WRAM fields, bitfields, structures, known lifetimes and unresolved aliases separately.
4. **Data usability** — Per format show indexed, decoded, round-tripped, safe-to-edit and blocked records over an explicit population. Report empty slots separately. An edit test must change a field, validate allowed byte changes and references, observe its consumer where applicable, then revert to the exact original. Distinguish same-size edits from relocation. A passing specimen qualifies only the tested scope.
5. **Execution** — Report distinct observed physical instruction starts and contexts, read ranges, exercised branch outcomes, indirect targets and replay scenarios by provenance. Count instruction bytes only after validating length. Mark observations from natural, seeded and assisted routes separately. Reads include operands, tables and DMA traffic. Never infer code from reads or dead space from lack of hits.
6. **Quality** — Publish differences from the previous ledger, open conflicts and unresolved transfers, tests run/skipped, evidence versions and reasons for regressions. A corrected classification can lower a metric. Keep the correction and explain it.

For example, replacing 32 raw bytes with 32 literal byte directives changes no score. Replacing them with a checked four-record schema moves 32 bytes from opaque to structured. A trace exercising two records adds two consumer observations and no new source bytes. Calling a routine through both `00:FF00` and `C0:FF00` adds execution contexts without duplicating the owner.

## Completion

Require repeated clean byte matches, no gaps, no unreviewed code/data disputes, no known processor code hidden in opaque spans, reviewed function and memory contracts, tested schemas for editable game data, and a disposition for each indirect edge and unidentified region. Audit exceptions by ID, extent, evidence and reason. A local asset dependency can remain where appropriate, but any unresolved opaque data, uncertain semantics or blocked format must remain visible in the release claim. A matching milestone alone does not justify calling the project fully documented.
