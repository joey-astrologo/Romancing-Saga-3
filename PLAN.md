# Project plan

[Overview](README.md) · [Findings](docs/feasibility.md) · [Development](DEVELOPMENT.md) · [Progress](docs/progress.md)

**Status** — Phases 0 through 5 are complete. [4A–4M evidence](docs/phase4.md), [4N reconciliation](docs/integration.md) and [measured progress](docs/progress.md) describe the scope. See [Phase 5 results](docs/phase5.md) and [resource coverage](docs/resource-coverage.md). Phase 6 and 7 await separate approval. There is too little evidence to estimate the effort for full documentation from the size of the ROM.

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

## Later milestones for discussion

| Phase | Work in order | Gate before expansion |
| --- | --- | --- |
| 6 · Japanese completion review | Rebuild offline in a clean environment, publish the accounting and recheck documented routines, variables, structures and editable data. | Apply [completion criteria](docs/progress.md#completion). Keep exceptions visible. Reproduce gameplay, save and cross-core checks independently of the translation. |
| 7 · Optional variants | Port English by subsystem behind a separate target. Consider individual remaster features only after specifying their SFC behavior, storage, performance and save impact. | Japanese target stays identical. Each variant has its own address map, versioned dependencies, tests and rollback. Require separate agreement on content, compatibility and release scope. |

A useful first variant experiment would compare the two name-substitution paths in event 846 with the existing English build. That exercises text expansion, WRAM, rendering and return flow without assuming an 8 MiB layout for the original. Never infer a remaster correspondence from equal numeric IDs alone.

## Cost and decision points

- Measure cold and warm wall time, peak trace storage, distinct new instruction starts per route, reviewed routines per hour and time spent resolving disagreements. Reuse evidence across unchanged regions.
- After Phase 2, sample a branch-heavy routine, an indirect dispatcher and a mixed code/data region. Forecast by subsystem and difficulty using review time from those samples. Show uncertainty for unknown bytes separately.
- Prefer a small Python adapter to maintaining a fork. Reconsider an external disassembler if it passes the mapper, mode-join and deterministic-output tests and reduces review time. Add workers only after measuring a bottleneck and establishing disjoint byte ownership.
- If a codec cannot recreate the original packing, retain private input slices and report the deficit. If routes vary with power-on state, separate seeded fixtures from cold boots before accepting new evidence.
