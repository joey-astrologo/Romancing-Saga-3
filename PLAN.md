# Project plan

[Overview](README.md) · [Findings](docs/feasibility.md) · [Development](DEVELOPMENT.md) · [Progress](docs/progress.md)

**Status** — Phase 3 is complete. See [data and edit results](docs/phase3.md). Phase 4 is authorized through 4N. [4A through 4M are complete](docs/phase4.md). Work is in progress on 4N. There is too little evidence to estimate the effort for full documentation from the size of the ROM.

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

## Phase 4 · Expand by subsystem — active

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

Do not begin Phase 5 or variants without separate approval. Preserve sibling checkouts read-only and keep private evidence under ignored output roots.

## Later milestones for discussion

| Phase | Work in order | Gate before expansion |
| --- | --- | --- |
| 5 · Assets and remaining bytes | Pair graphics, fonts, palettes, compressed maps and other streams with readers and exact encoders. Separate CPU upload routines, SPC700 driver code and private asset data. Investigate padding, stale bytes and alternate interpretations. | Re-encode identical stored bytes, including boundaries and padding, or retain an explicit unresolved owner. Audit all 64 banks and reconcile static and dynamic evidence. |
| 6 · Japanese completion review | Rebuild offline in a clean environment, publish the accounting and recheck documented routines, variables, structures and editable data. | Apply [completion criteria](docs/progress.md#completion). Keep exceptions visible. Reproduce gameplay, save and cross-core checks independently of the translation. |
| 7 · Optional variants | Port English by subsystem behind a separate target. Consider individual remaster features only after specifying their SFC behavior, storage, performance and save impact. | Japanese target stays identical. Each variant has its own address map, versioned dependencies, tests and rollback. Require separate agreement on content, compatibility and release scope. |

A useful first variant experiment would compare the two name-substitution paths in event 846 with the existing English build. That exercises text expansion, WRAM, rendering and return flow without assuming an 8 MiB layout for the original. Never infer a remaster correspondence from equal numeric IDs alone.

## Cost and decision points

- Measure cold and warm wall time, peak trace storage, distinct new instruction starts per route, reviewed routines per hour and time spent resolving disagreements. Reuse evidence across unchanged regions.
- After Phase 2, sample a branch-heavy routine, an indirect dispatcher and a mixed code/data region. Forecast by subsystem and difficulty using review time from those samples. Show uncertainty for unknown bytes separately.
- Prefer a small Python adapter to maintaining a fork. Reconsider an external disassembler if it passes the mapper, mode-join and deterministic-output tests and reduces review time. Add workers only after measuring a bottleneck and establishing disjoint byte ownership.
- If a codec cannot recreate the original packing, retain private input slices and report the deficit. If routes vary with power-on state, separate seeded fixtures from cold boots before accepting new evidence.
