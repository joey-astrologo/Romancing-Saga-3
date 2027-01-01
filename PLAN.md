# Project plan

[Overview](README.md) · [Findings](docs/feasibility.md) · [Development](DEVELOPMENT.md) · [Progress](docs/progress.md)

**Status** — Phases 0 through 7 are complete. [4A–4M evidence](docs/phase4.md), [4N reconciliation](docs/integration.md) and [measured progress](docs/progress.md) describe the scope. See [Phase 5 results](docs/phase5.md) and [resource coverage](docs/resource-coverage.md). See the [Japanese assessment](docs/phase6.md#6n--final-reconciliation) for the limits of tested changes. See the [English engineering assessment](docs/phase7-report.md) and [editing guide](docs/english.md). [Phase 8.1](docs/phase8.md), [8C1](docs/phase8c1.md) and [8C2](docs/phase8c2.md) cover research and isolated experiments. The [Enhanced New Game+ candidate](docs/phase8d.md) is ready for local playtesting through [8F4](docs/phase8f4.md). The [revised Phantom Dungeon memories](docs/phase8g1b2.md) passed visual review. The [native rendering experiment](docs/phase8g1c.md) passed in Mesen. Review the permanent space and movement plan next. There is too little evidence to estimate the effort for full documentation from the size of the ROM.

## Phase 0 · Feasibility — complete

- [x] Fingerprint Rev 1 and independently repeat the preliminary matching experiment in temporary storage.
- [x] Check the event archive and a graphics boundary reader, sample Mesen startup and reproduce a tool failure without using game bytes.
- [x] Survey English and Japanese resources, the translation project and both Shiren references.
- [x] Propose a build layout, evidence rules, tests and measurable exit conditions.
- [x] Review findings and authorize the Phase 1 pilot.

## Phase 1 · Prove a maintainable matching build — complete

Steps 1A–1D passed. Reproduce with `make regression` as described in [Development](DEVELOPMENT.md).

| Step | Smallest useful change | Acceptance check |
| --- | --- | --- |
| 1A. Identity and ownership | Python verifier, explicit private ROM path, tested HiROM map, one interval ledger for all 64 banks | Reject headered, translated, wrong-revision, truncated and single-byte-altered inputs before extraction. Detect gaps, aliases counted twice and overlapping owners. |
| 1B. First link | Pinned WLA-DX tools, fixed bank origins, explicit temporary slices, symbol output and comparison report | Two clean builds in different directories and a warm rebuild match the target. Remove one owned byte in a negative test and require failure even if it was FF. No output repair. |
| 1C. First source | Replace only the 13-byte entry block with reviewed instructions. Model the header and vectors separately with literal reserved values. Name the two indirect slots with evidence. | Prove all boundaries from listings and labels. Test reset at its execution mirror. Capture NMI dispatch and the pointer writes. Mark IRQ unobserved until exercised. No guess at its destination. |
| 1D. Review | Run the boot probe on original and rebuilt copies, export progress and time each stage | Check the initial state transition and NMI, review all differences and unresolved edges. Demonstrate a deliberate operand change fails at the expected offset. Removing a mnemonic in favor of a raw equivalent must lower coverage. |

**Pilot boundary.** The rest stays opaque. No whole-ROM auto-generated listing, event migration, English hooks or feature patches. The normal build must work with only the private JP input and declared tools, with no sibling checkout, emulator, remaster database or network. If the linker silently fills holes or changes reserved header bytes, fix placement and auditing before expanding scope.

## Phase 2 · Analysis pilot — complete

- [x] Trace native startup and a controller-only opening. Verify two event boundaries, including slot zero.
- [x] Compare a state-aware traversal with hand-written WLA listings and live CPU starts. Check conflicting widths, unknown states, data overlaps and return boundaries.
- [x] Follow event 846 from C0:1B4C through the interpreter gate and indexed dispatch to the first dialogue pause. Record sampled and unresolved transfers separately.
- [x] Reassemble the candidate independently and accept 127 new reviewed instruction bytes into the exact build. Document [scope, review effort, discrepancies and limits](docs/phase2.md).

## Phase 3 · Editable data pilot — complete

- [x] Isolate the JP codec and its tests. Preserve all 3,072 IDs, end words, empty slots, inherited menus, overlaps and aliases through serialization, re-encoding and semantic comparison.
- [x] Produce readable views for 401 and 846. Rebuild a fixed FD table and the battle message directory. Reconcile eight new data sections with the exact link.
- [x] Verify a reversible same-size edit in a separate variant. Check the full allowed diff, observe the changed glyph and execution in Mesen, and reject unsafe menu edits. Limit editability credit to the [tested field](docs/phase3.md#one-observed-edit).

## Phase 4 · Expand by subsystem — complete

Each row covers the subsystem across the Japanese target. The checks below are minimum evidence for closure. A trace of one path only establishes that path. For every slice apply the [review checklist](DEVELOPMENT.md#review-checklist), identify callers, register and memory contracts, reconstruct native code and associated typed tables, and document WRAM ownership and lifetime. Cross-check instruction starts and lengths against source listings and execution. Require an exact match after each group, fresh regressions at milestones, negative tests for new formats and reproducible evidence for behavior claims.

Track discovered, reviewed, executed, documented and unresolved work separately. Queue conflicts, indirect targets, untested branches and unreachable islands with evidence and a next investigation. Continue independent work while investigating gaps. Never count tentative output as accepted source. Phase closure requires reconciling outstanding native code across subsystems in 4N.

| ID | Scope | Required demonstrations |
| --- | --- | --- |
| 4A | Analysis automation | Cover all 256 65816 opcodes, both immediate widths and all addressing modes with synthetic reassembly tests. Validate state joins, calls and returns, pointer tables, mirrors and disputed code/data. Generate reusable candidates, symbol references, call graphs, memory access indexes, per-bank metrics and a persistent queue. Compare traversal, listings and Mesen on startup, branches and indirect dispatch. Reproduce reports from clean and cached inputs. |
| 4B | Startup | Follow reset through the first subroutine, return, memory and device setup to main execution. Reconcile clear ranges, stack and bank transitions, initialization order and interrupt pointer stores on paired cold boots. |
| 4C | Interrupts and hardware services | Account for NMI and IRQ vectors, pointer writers, handler targets, save/restore and exits. Trace enable conditions and DMA/HDMA channel setup, data sources, sizes, destinations and frame timing. Distinguish dormant paths from observed transfers. |
| 4D | Main engine | Reconstruct scheduling, game-state dispatch, input sampling, repeat/edge behavior and shared utilities. Trace idle, pressed, held and released controls through state changes. Inventory dispatch slots, callers, returns and per-frame storage. |
| 4E | Field event VM | Account for all primary and extended slots including shared and unused entries, cursor updates, calls, transfers, queued actions and returns. Compare operands and handler paths with the 3,072-record archive. Test empty IDs, inherited menus, branching and overlapping views. |
| 4F | Dialogue | Trace glyph and substitution readers through window layout, rendering and wait/resume. Exercise both 846 name paths and 401 first-visit gates and both responses. Check bounds, visible output and post-dialogue state. |
| 4G | Menus and interface | Identify screen dispatch, cursor, lists and inventory, shop and status operations. Exercise navigation boundaries, confirmation, cancellation and invalid transactions. Verify memory and visible results. |
| 4H | Field and world | Reconstruct map transitions, movement, collision, NPC events, camera and scrolling. Exercise blocked and free movement, interactions, entry and exit, and verify coordinates, flags and map state. |
| 4I | Characters | Map party and reserve structures, recruit/remove, inventory, equipment, derived stats and growth. Verify offsets and lifetimes across membership, equip and growth changes, including invalid and capacity cases. |
| 4J | Combat | Cover encounter setup, turn flow, AI, targeting, damage, status, skills, magic, rewards and return. Compare controlled outcomes for hit/miss, victory, escape and defeat. Trace RNG consumers and reconcile changed fields with calculations. |
| 4K | Persistence | Account for SRAM layout, slot validation, save/load and persistent flags. Verify save, restart and restore, and rejection of damaged or empty slots using disposable local copies. |
| 4L | Special systems | Catalog trade, army battles, minigames and character-specific modes. Document each entry, update and exit. Test success, failure and cancellation where supported, including lasting changes. |
| 4M | Story and presentation | Trace all eight protagonist routes, divergent outcomes, major cutscenes, endings and credits. Maintain a route matrix with prerequisites, controller or fixture provenance, branch decisions, transitions and outcomes. |
| 4N | Native integration | Reconcile all 64 banks against native references, dynamic starts, indirect tables, copied code and candidate islands. Resolve remaining native code and conflicting classifications. Report every outstanding uncertainty with evidence. Reproduce clean and incremental matches, full regression and per-subsystem coverage. |

**4N exit review.** All 64 banks reconcile to 4,194,304 bytes. Every observed physical start and every current direct or table destination has reviewed source. There are 152 checked indirect sites. The second stream at C4:67BB has an independent assembly proof. The [coverage tables](docs/coverage.md) and [open investigations](analysis/queue.json) distinguish static code, route evidence, shared entries and unresolved regions. Remaining work includes unseen callers, IRQ timing, asset readers, private data and further routine contracts. The phase gate does not imply that all executable bytes are known.

## Phase 5 · Assets and remaining bytes — complete

**Baseline.** Rechecked the 4N fingerprint, ledger, [coverage](docs/coverage.md), 176 synthetic and 43 private tests before implementation. Start from 3,587,199 opaque bytes in 182 bank-bounded spans. Account for each stored byte once, including spans crossing a bank, aliases and unused tails. Preserve 4N observations, exceptions and the 74 native investigations. No changes in sibling workspaces, no external distribution, no canonical edits and no Phase 6 or 7 without separate approval.

**Common acceptance criteria.** For every resource family track the expected ID domain, physical ranges, aliases, consumers, format evidence, private extraction, successful decode, exact reconstruction, conservative edit scope, runtime observations and exceptions. Check independently derived bounds, reserved values and pointer domains. Use negative synthetic tests and private complete-population comparisons for each implemented format. Rebuild from serialized fields with the original bytes withheld from the encoder. Test repeatability, exact placement, payload length and SHA-256 before giving stored-byte credit. Keep decoded-only resources, preserved tails and unresolved packing choices in the appropriate uncredited category. Test reversible edits on representative fields in private copies with an allowed-difference check, consumer verification and exact rollback. Keep separate counts of static versus observed consumers and of IDs versus unique spans.

| Step | Dependencies | Work and evidence required for closure |
| --- | --- | --- |
| 5A · Discovery | 4N | Account for all 64 banks and every opaque span. Index original assembly readers and writers, long bases, indirect and DMA leads, loaders and directory candidates with confidence, provenance and dependencies. Reproduce a stable inventory and ranked investigation queue. Reject gaps, overlaps, stale evidence and false promotion of pattern hits. |
| 5B · Compression | 5A | Reconstruct unpackers from the instruction listings. Exercise literal, run, overlap, boundary, truncation, invalid offset, terminator and noncanonical choices. Compare all identified streams against independent readers and test exact deterministic repacking, shared storage and tails. Record every undecodable or unmatched case with reason. |
| 5C · Fonts and text | 5A–B | Reconcile Japanese glyph maps, fonts, fixed records and text directories with glyph consumers. Account for the eleven sibling fixed-table leads and validate control codes, aliases, padding and multibyte boundaries. Demonstrate reversible text and font views and verify representative rendering. |
| 5D · Sprites | 5A–C | Trace character, NPC, enemy and object graphic selection to tile and OAM readers. Audit all 256 E2:8000 entries, animation directories, frame references and gaps. Verify reversible private representations and representative live transfers or rendered frames. |
| 5E · Graphics | 5A–D | Reconcile planar tiles, maps, palette and layer directories and animation metadata. Test bit order, tile and palette bounds, priority and flip fields and exact stored representations. Compare representative loader results with VRAM and CGRAM traffic. |
| 5F · Maps | 5A–E | Revisit all F8 directory IDs, shared offsets and the 662 known physical prefixes. Account for layers, terrain, collision, environmental fields, transitions, exits, objects, NPCs and event links. Check world and regional navigation data. Produce inspectable and editable records with bounded private edits, validate in paired map and movement probes. |
| 5G · Combat | 5A–B, 4J | Reconcile enemy stats, resistances, drops, rewards, groups, formations, AI, targeting and special behaviors with selectors, effects and display references. Validate record populations and sentinel behavior. Compare representative values, decisions and calculations to paired encounters. |
| 5H · Items and abilities | 5C, 5G | Decode weapon, armor, item, shop, skill, technique and magic data. Validate masks, costs, restrictions, learning and effect links. Check all 256 player records, shared defaults and null cases. Verify edit rollback and consumer agreement with menu, shop and combat evidence. |
| 5I · Party | 5G–H | Reconcile templates, starting equipment, recruitment and variant IDs, affinities, formations, bonuses and growth tables with WRAM records. Check membership, equipment, derived stats and actual growth outcomes, including limits. |
| 5J · Events | 5C, 5F, 5H–I | Expand symbolic views and semantic validation across all 3,072 event IDs. Inventory operands, control codes, flags, calls, menus, dependencies, shared ranges and exceptional entries. Preserve all archive round trips, overlapping views and the event 846 proof. Check natural and staged dialogue paths. |
| 5K · Special systems | 5G–J | Reconstruct firm, location, product, condition and economic inputs, troop types, commanders, orders, scenarios, tournament, government and other supported minigame data. Check 255 trade rule intervals, cross-references, gate outcomes and calculations against the 4L/4N fixtures. Extend probes for uncovered consumers where practical. |
| 5L · Presentation | 5C–F, 5J–K | Reconcile sequence definitions, animation metadata, timings, character-specific selection, scene directories, endings and staff resources. Check all eight opening selections, the ending branches and all eighteen credit cards against the 4M observations. Distinguish animated timing differences. |
| 5M · Sound driver | 5A–B, 4N | Evaluate open-source SPC700 tools. Map the CPU mailbox, bootstrap blocks, transfer destinations, executable driver, samples and private payload boundaries. Reassemble proven executable spans separately and check uploaded addresses, sizes and observed transfers. Retain music and audio through verified private slices. No musical reconstruction or distribution. |
| 5N · Reconciliation | 5A–M | Rejoin native and resource evidence across all 64 banks. Revisit every gap, overlap, duplicate, potential code island, alignment and fill candidate. Give every remaining opaque interval a specific reason, evidence and next investigation. Verify two clean links, a warm link, private asset regeneration, the complete regression suite and public counts versus 4N. |

**Exit review.** Complete the practical reconstruction work across all fourteen rows. Include reproducible make targets, source and test locations, field and structure documentation, per-family and per-bank counts, verified edits, observed consumers, unresolved limitations and Phase 6 recommendations. Investigate failures and continue independent work while preserving conflicting evidence. A decode, generated listing, byte array, address pattern, FF run or output hash alone cannot satisfy a row. Maintain [the working report](docs/phase5.md) at each verified checkpoint.

**5N result.** All fourteen [acceptance reviews](docs/phase5.md#exit-review) passed. The matching link includes 2,928,198 resource bytes, 7,542 driver and table bytes and 17,675 bytes of verified copies. All 633,784 remaining opaque bytes have [individual dispositions](analysis/dispositions.json). `make regression` passed both clean links, the warm link, 260 synthetic tests and 59 private tests. `make repack` verified 31,346 records and views. See [review recommendations](docs/phase5.md#recommended-phase-6-review) before moving on.

## Phase 6 · Japanese completion review — complete

**Target.** Review the Japanese project at the [5N checkpoint](docs/phase5.md#exit-review) against the [reporting rules](docs/progress.md#reporting-rules) and [completion criteria](docs/progress.md#completion). Keep matching, reconstruction, semantic documentation, demonstrated edits and execution separate. Record results, exceptions, reproducible commands and the next investigation in [Phase 6 evidence](docs/phase6.md). Start from the entire working tree including unstaged work. Keep siblings read-only, tests isolated, game and audio assets private and every experiment outside the stock link.

| Step | Depends on | Work and evidence required for closure |
| --- | --- | --- |
| 6A · Reproducibility | 5N | Independently check the 4 MiB digest, all 64 bank totals, 10,525 spans, record and replica hashes, starts, entries and evidence counts. Run the complete regression, repack and accounting in clean and incremental trees. Provision a separate toolchain where possible. Compare artifacts, symbols, manifests, exports and summaries and explain all variations. Record environment and dependency isolation. |
| 6B · Native investigations | 6A | Recheck each of the 74 historical questions against current source, callers, operand and execution context. Audit all indirect sites, unobserved entries, synthesized or stacked returns, copied code, alternate widths and candidate islands. Use targeted probes to close questions. Retain the original record and document the outcome, evidence, uncertainty and next test for every ID. Recheck with 6I–K evidence. |
| 6C · Resource investigations | 6A–B | Audit all 509 original intervals and 14 cross-owner issues. Recheck FE:8BBF, F4:BDDE, D8:F400, four presentation overlaps, unindexed pages, map and fill candidates. Validate new ownership with independent readers, round trips and disjoint physical ranges. Check the final dispositions against the ledger and preserve unresolved cases. |
| 6D · Assembly quality | 6B–C | Scan all CPU and SPC modules and generated source forms for unresolved names, duplicates, unsupported constants, weak labels and inconsistent usage. Review by subsystem. Replace proven operands and labels, explain algorithms and unusual behavior. Compare listings and link bytes after changes. Report remaining ambiguous cases. |
| 6E · Contracts | 6B, 6D | Index entries, exits, calls, shared tails and dependencies. Add reviewed contracts across each of 17 CPU subsystems and SPC. Check purpose, caller, entry state, widths, D, DBR, inputs, outputs, clobbers, stack, exits and memory effects with evidence. Measure distinct reviewed contracts and union bytes independent of inferred facts. |
| 6F · Memory | 6D–E | Audit all 3,631 referenced aliases and unused definitions. Join reads and writes to contexts, fields, bit layouts, buffers, arrays and lifetimes. Check DP changes, reuse, persistence and hardware views including SRAM, VRAM, CGRAM, OAM, DMA, HDMA, ARAM and DSP. Publish reproducible maps and separate counts of verified and unresolved fields. |
| 6G · Resource reference | 6C, 6E–F | Audit 485 physical and 23 secondary families, all 1,378 original top-level keys and nested structures. Record IDs, layouts, scales, encodings, sentinel values, sharing, restrictions and consumers. Expand the checked glossary from 39 fields in 13 families. Validate types, bounds and dependencies including malformed cases. Generate indexes that distinguish observed domains from accepted ranges and semantic claims. |
| 6H · Editing | 6C, 6F–G | Preserve the 13 ID proofs and event 846. Add a reproducible private editing workflow with examples across major subsystems, including coupled consumers. Verify exact difference sets, bounds, pointers, checksum, native effects and reversal. Evaluate packed length, bank limits and relocation. Demonstrate bounded resizing or relocation where safe. Publish the supported scope and failure cases. |
| 6I · Gameplay | 6B–C, 6H | Rank unvisited entries, branches and consumers. Expand controller routes across the eight protagonists where practical. Compare stock and rebuild across field, dialogue, menu, growth, combat, trade, army, minigames and scene transitions. Track observed starts, outcomes, contexts and rendered state by natural, seeded, assisted and isolated provenance. Revisit any unresolved differences. |
| 6J · Persistence | 6F, 6I | Audit all SRAM allocations, metadata, checksums, slot handling, rejection and overwrite behavior. Test original-to-rebuild and rebuild-to-original save exchange with independent sessions and post-load gameplay. Verify representative persistent fields, corruption and synthetic formats. Use only disposable SRAM. |
| 6K · Independent core | 6I–J | Evaluate independent cores. Actually run a second implementation with isolated state. Record versions, settings, boot, inputs, representative rendering, timing and save interchange. Check hardware-sensitive behavior and compare animation at equivalent transfer and scene states. Identify model, fixture and game differences explicitly. |
| 6L · Build quality | 6A–K | Audit cache keys, stale and missing artifacts, failure and interruption behavior. Improve diagnostics, maintainability, performance and Make targets. Measure cold and incremental costs. Exercise ROM-free automation without private data, verify offline builds and retain all negative controls. |
| 6M · Developer review | 6D–L | Update installation, build, source, memory, schema and test guides. Walk through locating a routine, following data, editing privately and adding a test. Validate commands, paths, anchors, examples, generated references and reported measurements. Describe future architectural constraints without implementing variants. |
| 6N · Completion gate | 6A–M | Repeat the independent audit on final source. Reconcile 64 banks, both processors, every resource and overlapping range, every indirect site, disputed region, queue item and remaining opaque interval. Verify clean and warm builds, exports, all regressions, saves, independent core and documentation. Compare with 5N. Report limitations, prioritized follow-up and separate readiness assessments for maintenance, practical edits, translation, remaster investigation and potential public release. |

**Exit conditions.** Every row must have reproducible evidence. Cross-dependent investigations can proceed together. Retain negative results and explicit reasons for unresolved semantics or private dependencies. No unreviewed code/data disputes, known executable spans left in opaque storage, unaccounted bytes, hidden failures, silent repairs, or credit for speculative fill. Preserve the distinction between reviewed code, names, inferred facts, complete contracts, live consumers and the specific edits tested. Run the full final suite. Keep the Japanese target identical and stop before Phase 7. No staging, commits or publication.

**6N result.** All fourteen milestones passed their acceptance checks. `make regression repack accounting` and `make review` passed with the Japanese digest unchanged. The [final report](docs/phase6.md#6n--final-reconciliation) compares reference and independent runs. The [exceptions](docs/phase6.md#exceptions-and-next-investigations) include 507 opaque intervals, limited semantic coverage and timing-sensitive captures. See the [five readiness assessments](docs/phase6.md#readiness-and-phase-7-recommendation) before choosing a variant.

## Phase 7 · English translation — complete

Develop on `phase7/english`. Preserve a single source tree with separate stock and English outputs. Record commands, source versions, measurements, discrepancies, next tests and milestone evidence in [the English report](docs/phase7.md). Japanese v1.1 governs gameplay. The translation source explains intent. Blackberry supplies observed English behavior. Private localization records supply wording. Investigate disagreements across these sources. A matching English image alone cannot close a milestone.

| Milestone | Requires | Required work and acceptance evidence |
| --- | --- | --- |
| 7A · Baselines and migration | 6N | Recheck stock, core regression and review. Verify Blackberry by SHA, independent IPS application and isolated source build. Index historical parents and surviving changes by source, ownership, consumer and purpose, including both halves, opaque spans and C6:86F3. Inventory assets, tests and prior decisions. |
| 7B · Dual builds | 7A | Verify clean and incremental independent targets. Check ExHiROM mapping, aliases, headers, checksum, reset, SRAM and ordinary gameplay. Reconcile all 8 MiB against named sections and generated references. Reject overlaps, wrong banks, bad alignment and overflow. |
| 7C · Translation sources | 7A–B | Index source associations, speakers, groups, shared text, substitutions, controls, terms, IDs and graphics. Compile and inspect editable records from pinned private inputs. Test invalid IDs, references, glyphs, templates and missing or duplicate records. |
| 7D · English rendering | 7B–C | Assemble renderers and keyboard, document scratch and video memory, verify variable and fixed widths, tile edges, counters, names and substitutions with bounds and transfer tests. Rehome unsafe allocations. |
| 7E · Pilot | 7D | Trace both name paths in 846 and both answers, first visit and early exits in 401. Compare original, Blackberry and English dispatch, glyphs, choices, wait and return. Test neighbors, relocation and a reversible source edit before scaling. |
| 7F · Events | 7E | Account for 3,072 slots, 2,725 nonempty records and 556 choice sites. Recompile all translations and verify actions, control flow, shared continuations, caller redirects and alternate views including 08C, 414, 51F, BAC, A77 and A8F. Track original writing by path. |
| 7G · Interface | 7D–F | Rebuild character setup, fixed tables, variable pools, equipment, shops, help and menus. Test bounds, multi-page text, long names, cursor and cancel, transactions and gameplay state. |
| 7H · Battle | 7D–G | Rebuild battle messages, commands and graphics. Compare targeting, statuses, results, growth, rewards, overflow and representative bosses against combat models and live captures. |
| 7I · Special systems | 7F–H | Verify translated trade, army, court, tournament, character and minigame systems. Exercise entry, choices, cancellations, successes and failures. Check economy, flags and return state. Separate diagnostics. |
| 7J · Graphics and endings | 7D–I | Check graphical writing, compression, palettes, title, tutorials, maps, openings, ending branches, final panels, staff and logo. Compare ordering, state and presentation. Verify private audio integrity. |
| 7K · Completeness | 7F–J | Derive a separate Japanese consumer inventory. Reconcile all known text, control paths, graphical writing, original glyphs, 126 partial matches and eight control-only entries. Verify installed visibility or document an evidence-backed exception per item. |
| 7L · Editorial | 7K | Check wording, speakers, names and terminology against source. Review positioning, timing, breaks, substitutions, clipping and the earlier polish queue. Log before and after, evidence and location for every correction. Test corrections. |
| 7M · Parity | 7E–L | Compare all three images with Mesen and independent core evidence. Check original logic, timing, RNG and bidirectional disposable SRAM exchange, including name encoding, deletion, invalid saves and restored play. |
| 7N · Routes | 7M | Exercise eight protagonist openings, linked routes, quests, difficult branches, persistence, final battles and endings. Pursue full controller playthroughs. Separate assisted, seeded and natural evidence. Publish a remaining human checklist. |
| 7O · Independent review | 7A–N | Reconcile every change and owner, rerun isolated clean and warm builds and full suites, prove English production independence, generate and independently apply a local BPS and evaluate IPS. Document editing, dependencies, differences, limitations and six readiness decisions. |

**Exit conditions.** Require stock byte identity throughout, deterministic English output, source-level integration and explicit resource ownership. Resolve substantive ordinary-play omissions, regressions and unsafe edits. Keep counterexamples, measure observed behavior separately from static coverage and distinguish automated review from human approval. Keep all private inputs, captures and patches local. No staging, commit, merge or distribution.

**7O result.** All fifteen milestones have [review evidence](docs/phase7-report.md#acceptance-by-milestone). The original Japanese output still matches byte for byte. The English edition passes the source, ROM, gameplay, media, emulator and patch gates. Use it for private playtesting with [separate saves and the correct mapper](docs/english.md#private-playtest). Human editorial approval, uninterrupted full-game playthroughs and release authorization remain outstanding.

## Phase 7.1 · Local inputs and storage

The [storage guide](docs/storage.md) describes the private inputs for each build, the pinned historical reference, independent research database reconstruction, backup and recovery, and optional cleanup previews. Keep the Japanese and English targets independent of the earlier checkout. The backup excludes generated test captures and personal saves stored outside the private tree. Review any cleanup of the earlier project separately.

## Phase 8 · Optional Enhanced edition

- [x] **8A** Compare pinned sources, investigate unfinished-save inheritance, classify additional items, maps, encounters and story changes. See [the investigation](docs/phase8.md), [inheritance](docs/phase8-inheritance.md) and [catalogue](docs/phase8-content.md).
- [x] **8B** Account for [all banks](docs/phase8-banks.md), test bounded substitutions, native readers, save scenarios and packing. See [constraints and unresolved allocations](docs/phase8-resources.md).
- [x] **8C1** [Allocation and board proof](docs/phase8c1.md). Reserve an experimental 16 KiB at 4D:1400–53FF against the pinned English build. Keep all production owners. [Reconciled bank table](docs/phase8c1-banks.md).
- [x] **8C2** [Save transaction proof](docs/phase8c2.md). Tested generated media on the separate 32 KiB board, including interruption, cold exchange and rollback. The [recovery and scheduling decisions](docs/phase8c2.md#decisions-for-8d) informed 8D.
- [x] **8D1** [Independent link](docs/phase8d.md). Separate Enhanced cartridge and direct patch, reversible ownership and exact English control.
- [x] **8D2** [Playable rescue](docs/phase8d.md). Title selection, preview, fresh starts, 32 KiB journal and recovery. Tested all eight openings and six slot pairs.
- [x] **8E1** [Personal development](docs/phase8e.md). Merge once on first appearance, test all 64 leader pairs, ordinary recruitment and full reserves.
- [x] **8E2** [Exceptions and cycles](docs/phase8e.md). First equipment, alias, world reset and consecutive restart tests. The 8E3 work below supersedes its slot and inheritance rules.
- [x] **8E3a** [Independent slots](docs/phase8d.md). All nine source and destination pairs, full boards, overwrite confirmation, cancellation, automatic recovery, cold loads and delayed recruitment after reuse.
- [x] **8E3b** [Remaster inheritance](docs/phase8e.md). Match applicable development, equipment, mastery, formation, army and Trade behavior. Record SFC differences and native reader tests.
- [x] **8E4** [Safe first save](docs/phase8d.md#mesen-first-launch). Handle random power-on SRAM with consent and revalidation. Preserve prior saves, recovery and overwrite behavior.
- [x] **8E5** [Isolated playtests](docs/phase8d.md#isolation-and-extended-play). Exercise real battles, recruitment, repeated saving, credits and manual reset.
- [x] **8F1** [Availability](docs/phase8f.md). Developed Dragon Scale Shield and Cryptkeeper substitution. Test Taotie rewards without adding an encounter.
- [x] **8F2** [Four accessories](docs/phase8f.md). Implement, test and inherit them using disposable grants.
- [x] **8F3** [Local candidate](docs/phase8d.md#combined-local-candidate). Compare builds, patches, owners, loader behavior and regressions. Stop for review.
- [x] **8F4** [Native New Game+](docs/phase8f4.md). Select and confirm a previous party inside New Game. Keep ordinary Continue, automatic fallback and three independent saves. Remove manual restore.
- [x] **8G1a–b** [Offline map and graphics study](docs/phase8g1.md) with a disposable save plan for the first playable rooms.
- [x] **8G1b2** [Memory art and foreground study](docs/phase8g1b2.md) approved for native testing.
- [x] **8G1c** [Native field and foreground tests](docs/phase8g1c.md) on disposable images.
- [x] **8G1d** [Walk the hub, Floor 1 and intact Floor 11](docs/phase8g1d.md) in Mesen. Measured placement and identified fragmentation.
- [x] **8G1e** [Prove guarded fragmented storage and a reversible field action](docs/phase8g1e.md#reader-and-event-contract) with Mesen.
- [x] **8G1** [Connect the 27 private rooms](docs/phase8g1e.md) with provisional script access, isolated starts, save exchange and review routes.
- [x] **8G2a–d** [First playable Phantom Maze chapter](docs/phase8g2.md) with packed layouts, Anna and world entry, Sphinx, Floors 1–5, Khalid, Pale Nymph, necklace and first checkpoint. Private review only.
- [x] **8G2e–g** [Connected play, boss checks and event storage](docs/phase8g2-review.md). The Sphinx banner correction and paged reader remain independent experiments.
- [x] **8H1a** [Second relay research](docs/phase8h1a.md). Trace the family scene, Taotie, grants, drops, development and gate states. No playable extension.
- [x] **8G2h–j** [Patrols, repeated visits and dialogue compression](docs/phase8-study.md). Compare the first five floors, exercise all eight openings and measure optional storage.
- [x] **8H1a2 and 8H4a** [Gate and Yama experiments](docs/phase8-study.md). Isolated native tests cover closure order and guarded healing at 65,535 HP. See 8H3a–c for the private encounter.
- [x] **8G2 combat review** [Check 20 battle layouts in both rendering modes](docs/phase8g2-formations.md) and estimate the remaining roaming groups.
- [x] **8G2 battle graphics** [Chapter 1 revision](docs/phase8g2-stable.md). Resolve the nine flagged layouts, enforce the 20-block limit, check attacks and removals, and apply the approved Sphinx’s Riddle caption. Enemy stats and rosters stay unchanged.
- [x] **8G2 field fixes** Restore walking poses for all six actors in [Khalid’s memory](docs/phase8g2-formations.md#khalids-memory). Verify the final poses and retry. Include the Sphinx on the initial 01 landing and check its absence after victory.
- [x] **8G2 fixed patrols** Adopt the 36 remaster patrol loops on Floors 1–5. Compare contacts and Courtyard returns with the [morning playtest](docs/phase8g2-playtest.md).
- [x] **8G2 floor doors** [Eight approaches](docs/phase8h1b.md) keep the player visible. Open the panel and request the cue at the threshold. Verify both directions.
- [x] **8G2 Courtyard scrolling** [Check the six actors](docs/phase8h1b.md) on first visit and retry. Hold the camera still and move one pixel every three frames.
- [x] **8H1b** [Connect Point 1 through Point 2](docs/phase8h1b.md). Include Tatyana’s memory, Taotie, rewards, paged events, the Gate readings and both return paths. Private review only.
- [x] **8H1c–8H2b** [Third relay playtest](docs/phase8h2b.md). Refine the first two memories and railing depth. Connect the Boy interlude, Floors 11–15, Wanderlust, the Expert Ring and Point 3.
- [x] **8H2c–8H2d** [Fourth relay playtest](docs/phase8h2d.md). Refine scene depth, fit English windows, extend event dispatch and connect Point 3 through Floor 20, the Woodland, Zahhak, the Deathshard and Point 4.
- [x] **8H2e** [Temple and Woodland](docs/phase8h2e.md). Fit bell outlines, restage the stairs, keep the flying enemy above the bell and bring the parents in front of the tree.
- [x] **8H3a–c** [Summit playtest](docs/phase8h3.md). Connect Point 4, Yama, Sarah’s memory and the Master Ring. Check defeat, return visits, storage, reload and NG+ on disposable media.
- [x] **8H3d** [Private integration](docs/phase8h3d.md). Player review complete. Keep the quiet pauses and Katarina’s short response. Track the forest timing and battle sprite observations in 8I6.
- [x] **8I1a** [Fourth Gate dream](docs/phase8i1.md#fourth-gate) review complete, including party turns and arrowless narration in the [quest candidate](docs/phase8i2-review.md).
- [x] **8I1b** [Kyrdlund mayor](docs/phase8i1.md#kyrdlund) review complete. Preserve all compensation outcomes.
- [x] **8I2** [Quest review](docs/phase8i2-review.md) complete. The player approved Muse and Charl starts 14–16. Automated tests covered Yang Fan’s guards. Preserve the Fire Fortress shortcut and original Vanguard scene.
- [x] **8I3a** [Battle investigation](docs/phase8i3-review.md). Compared 33 controlled Rev 1 cases with the supplied remaster code.
- [x] **8I3b** [Private formation prototype](docs/phase8i3b.md). Correct the Open Delta unlock and prototype Wormhole. The combined playtest includes all three rounds.
- [x] **8I3c** [Evasion review](docs/phase8i5.md). Test the remaster learning calculation separately on 8I3b. Keep the original technique roll and eligibility checks. Approved for Enhanced 2.0.
- [x] **8I4** Closed by decision. Keep SFC recruitment rules, party size, reserve capacity and the existing save format.
- [x] **8I5** [Private menu review](docs/phase8i5.md). Compare all 145 help entries, fit 12 proposals and preview total armor weight and formation speed. Selected six effect corrections and weight. Omit formation speed.
- [x] **8I5b** [Combined private playtest](docs/phase8i5b.md). One cartridge and three slots for the 8I3b rounds, 8I3c learning and 8I5 menus. Player review pending.
- [ ] **8I6** Review encounter timing, sprite limits, item access, AI, dialogue consistency and cartridge space.
- [ ] **8J** Integrate the selected work into the production build and independently verify the patch, recovery and compatibility before any release decision.

See [the proposed goals, workload and exit tests](docs/phase8-roadmap.md). Preserve both production links and the English BPS byte for byte. Keep additions outside the matching and translation owners. Protect saves and require positive allocation evidence. No game changes are part of 8.1.

## Cost and decision points

- Measure cold and warm wall time, peak trace storage, distinct new instruction starts per route, reviewed routines per hour and time spent resolving disagreements. Reuse evidence across unchanged regions.
- After Phase 2, sample a branch-heavy routine, an indirect dispatcher and a mixed code/data region. Forecast by subsystem and difficulty using review time from those samples. Show uncertainty for unknown bytes separately.
- Prefer a small Python adapter to maintaining a fork. Reconsider an external disassembler if it passes the mapper, mode-join and deterministic-output tests and reduces review time. Add workers only after measuring a bottleneck and establishing disjoint byte ownership.
- If a codec cannot recreate the original packing, retain private input slices and report the deficit. If routes vary with power-on state, separate seeded fixtures from cold boots before accepting new evidence.
