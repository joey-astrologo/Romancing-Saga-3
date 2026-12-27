# Development guide

[Study notebook](docs/experiments.md) · [Evidence inventory](docs/inventory.md) · [Progress rules](docs/progress.md) · [Milestones](PLAN.md)

**Current status** — [Phase 1](docs/phase1.md) has a working matching build, byte audit, negative tests and paired Mesen boot test. [Phase 2](docs/phase2.md) adds a bounded context-aware traversal and a controller-only route through Julian’s first dialogue. [Phase 3](docs/phase3.md) adds the Japanese event archive, two FD tables and an isolated in-game edit proof. [Phase 4](docs/phase4.md) expands the native source using static and observed control flow.

## Private inputs

Read an explicit path to a private dump and fail on any mismatch with the [target fingerprint](README.md#target-fingerprint). From this workspace the following read-only check works with the existing sibling layout.

```sh
export ROM='../romancing saga 3/roms/Romancing SaGa 3 (V1.1) (J).smc'
wc -c < "$ROM"
shasum -a 256 "$ROM"
```

Never invoke a sibling build or test runner in its checkout. Some commands write databases, captures or release artifacts. For experiments export only the needed tracked files to temporary storage. Copy the verified input there for any emulator or third-party tool. Use a new home, working directory and SRAM for each session. Verify the input hash again after use.

Keep original games, reconstructed images, per-bank slices, extracted assets, generated script archives, remaster data, save files, traces and emulator state local. The [ignore rules](.gitignore) cover common names and output trees. They cannot detect renamed files or protect tracked files. Review staged paths, sizes and content. Run `make check-files` after staging. It inspects the Git index when a checkout has a local .git entry, or the source tree outside local directories in a standalone workspace. It allows only known text source types, rejects known image hashes and catches common archive signatures, large payloads, NUL bytes, long encoded runs and assembly dumps. This is a heuristic check. Review staged content manually as well. Run ROM-dependent checks privately. Public automation can use invented fixtures.

## Build and analysis commands

Run from the project root after exporting `ROM` as above. The normal build requires Python 3.9+ with the standard library and the exact assembler and linker versions below on PATH. The Makefile is a thin entry point. Use `python3 -B -m tools.build match` for direct invocation. Pinning is by tool banner version. The local manifest also records executable hashes. See [tested binary fingerprints](docs/experiments.md#local-environment).

```sh
make test
make verify
make match
make progress
make smoke
make analyze
make survey
make opening
make interrupts
make controls
make actions
make vm
make dialogue
make menus
make field
make characters
make combat
make persistence
make special
make story
make reach
make integration
make test-data
make edit-proof
make regression
```

| Command | Behavior |
| --- | --- |
| `make test` | Source checks and ROM-free unit tests. No assembler or emulator required. |
| `make verify` | Require exact size, digest, decoded header, checksum, vectors, partition and tool banners for wla-65816 10.7a and wlalink 5.22a. No extraction. |
| `make match` | Verify, assemble changed objects and always relink. Check all bytes, output SHA-256, sections, labels and listings. Publish verified artifacts. |
| `make progress` | Revalidate local artifacts and input fingerprints against the current source and tools. Regenerate JSON and Markdown. No private input path required. |
| `make smoke` | Match, then boot original and rebuilt copies with fresh isolated homes for 180 frames each. |
| `make survey` | Match and compare 65-frame startup runs. Reassemble candidates and index transitions and operand bases. See [Phase 4](docs/phase4.md). |
| `make controls` | Compare hardware reads with the foreground repeat model and replay the held A+B experiment. |
| `make integration` | Join existing private observations against the current 64-bank listing and emit the [work queue](docs/integration.md). Run the full regression first in a clean workspace. |
| `make reach` | Check extended army, encounter, ending and generated trade code probes. |
| `make story` | Verify the eight openings, automatic presentation, two assisted ending branches and all staff cards in 15 paired runs. See [4M](docs/phase4.md#4m--story-and-presentation). |
| `make special` | Verify 31 paired scenarios and independently derive army, government, trade and tournament results. See [4L](docs/phase4.md#4l--special-systems). |
| `make persistence` | Verify all three slots and restart on clean, damaged and blank disposable SRAM. See [4K](docs/phase4.md#4k--persistence). |
| `make combat` | Compare six encounters from the Julian checkpoint, verify turn selection, draws, outcomes and field changes. [4J](docs/phase4.md#4j--combat) describes the defeat fixture. |
| `make characters` | Verify member and reserve packing, recruitment, capacity, equipment preview and commit, and controller-only battle growth. See [4I](docs/phase4.md#4i--characters). |
| `make field` | Replay three controller routes, check terrain, motion and exits, scan F8 records and compare actor state against the loader. See [4H](docs/phase4.md#4h--field-and-world). |
| `make menus` | Pair controller and disposable WRAM probes for navigation, status, inventory, item effects, stock, sale and reserve arithmetic. See [4G](docs/phase4.md#4g--menus-and-interface). |
| `make dialogue` | Compare 846 and 401 paths, glyph addresses, cursor advances, RGB and post-dialogue state. Cold pairs take several minutes. Subsequent runs validate cached traces. See [4F](docs/phase4.md#4f--dialogue-windows-and-glyphs). |
| `make vm` | Audit interpreter slots and cursor paths against all archive records. Replay 3,400 frames on each image and check 16 disposable WRAM cases. See [4E](docs/phase4.md#4e--field-event-interpreter). |
| `make actions` | Check paired action queues, packet layout, dispatch, stack and the nested event handoff. |
| `make interrupts` | Match and audit paired NMI stack frames, vector writers, DMA and HDMA traffic through the first pause. |
| `make opening` | Match and compare the full Julian route through the first pause. Verify the stack unwind and field loop. Reuse validated aggregate traces. |
| `make analyze` | Match, obtain paired controller-only traces, compare the traversal to execution and WLA listings, and independently reassemble a candidate. Reuse intact captures for the same input, emulator and Lua recipe. |
| `make test-data` | Run the private Japanese archive, menu, FD and reversible edit checks using Python and the verified ROM only. |
| `make edit-proof` | Match, verify the isolated event 846 variant and compare the opening replay with the stock capture. Reuse only a verified stock capture. |
| `make regression` | Run ROM-free and private tests, the full synthetic opcode matrix, match, paired startup and opening surveys, fresh interrupt, controller and queue probes, paired startup, validated dialogue, menu, field, character, combat, persistence, special, story and extended captures, native integration, the variant proof, the analysis comparison, two clean-room builds, warm rebuild and negative controls. |

For emulator runs set `MESEN_BIN` to an executable path if Mesen is outside `/Applications/Mesen.app/Contents/MacOS/Mesen`. Mesen 2 must support Lua and `--testrunner`. The baseline comes from the measured macOS build. A missing emulator or timeout fails the requested smoke test. Use the logs and compare both traces before changing the expected observations.

### Source and output

| Location | Responsibility |
| --- | --- |
| [analysis/ownership.json](analysis/ownership.json) | Ordered, half-open file intervals. Every gap causes failure. Explicit opaque runs expand at bank boundaries. |
| [src/main.asm](src/main.asm), [src/rominfo.asm](src/rominfo.asm), [linkfile](linkfile) | Reviewed includes, physical map and object order. |
| [src/code/entry.asm](src/code/entry.asm), [src/wram.asm](src/wram.asm) | Native entry points and bank-zero slot constants. |
| [src/code/startup.asm](src/code/startup.asm), [src/code/events.asm](src/code/events.asm) | Reviewed startup, event selection and dispatch code. |
| [tools/flow.py](tools/flow.py), [tools/pilot.py](tools/pilot.py), [tools/route.py](tools/route.py) | Bounded decoder, independent WLA comparison and [route validation](tests/mesen/pilot.lua). |
| [src/data/header.asm](src/data/header.asm), [src/data/vectors.asm](src/data/vectors.asm) | Explicit extended header and vectors. Independent Python field model in [tools/cartridge.py](tools/cartridge.py). |
| [tools/events](tools/events), [tools/data.py](tools/data.py) | Event reader, typed encoders, FD tables, private archive and producer audit. |
| [tools/edit.py](tools/edit.py), [tools/proof.py](tools/proof.py) | Guarded experimental glyph edits, rollback and [visual evidence](docs/phase3.md#one-observed-edit). |
| [tools/build.py](tools/build.py), [tools/audit.py](tools/audit.py) | Input provenance, object cache, fixed opaque sections, link, span reconciliation and progress. |
| [tests](tests), [tools/smoke.py](tools/smoke.py) | Synthetic tests, isolated negative builds, Lua cold-boot observations and validation. |
| `build/` | Ignored private outputs. ROM, symbols, listings under code/ and data/, cached objects, manifest, progress reports, emulator traces and logs. |

Temporary staging holds private input slices for `opaque.asm` and independently encoded products for `data.asm`. Both generated assembly files remain for review. The binary inputs expire after linking. The archive, readable pilot view and data hashes stay under `build/`. A cached `data.o` requires all three artifacts to pass their digest checks. The build reuses a cached object only when the tool, input and dependency key and the object's digest agree. Every link gets a fresh output. A failed comparison or audit leaves the last verified ROM in place. Check command exit status. Never use the presence of an old file as evidence that the latest build passed.

To investigate a failure, use the first reported offset, owner and bus address. Compare the corresponding listing with the section and explicit end labels in `build/rs3.sym`. A mismatch in an experimental source edit requires correcting the source or classification. Never modify linked bytes to conceal a difference. If progress detects stale inputs, rerun `make match`. The regression command builds in two fresh directories without touching the normal cache.

## Address and naming conventions

- Record headerless file offsets as six hex digits and physical intervals as `[start,end)`. Write bus addresses as `BB:AAAA`. Use bank-relative offsets only with a stated bank. Record whether IDs are hexadecimal or decimal.
- For this target, canonical bus = `0xC00000 + offset` for `0 <= offset < 0x400000`. Map C0–FF in full, 40–7D as the corresponding low-speed mirrors, and only the upper halves of 00–3F and 80–BF to ROM. Apply the low 22-bit mask **after** classifying the bus range. Keep the original execution bank for branches, timing and evidence. Never project 7E/7F WRAM, SRAM or I/O onto ROM.
- Test `00:FF00`, `80:FF00`, `40:FF00` and `C0:FF00` → `00FF00`, `C0:0000` → `000000`, `FD:1480` → `3D1480` and `FF:FFFF` → `3FFFFF`. Reject `00:1300`, `80:2100`, `30:6000` and `7E:F000` as ROM. Keep a separate future ExHiROM mapper.
- Use stable provisional labels such as `Sub_C01B4C`, `Data_FD1480` and `wUnknown_F000`. Promote to purpose-based names such as `ResolveEventRange` only after evidence review. Preserve an alias history. Name local branches by action and constants by domain. Document width, signedness, stride, count and lifetime for fields. Qualify reused scratch memory by subsystem and direct-page base.
- For each routine record the original entry and exits, known callers, purpose, arguments, results, clobbers, E/M/X and DBR/D assumptions, stack effects, hardware or memory writes, and the evidence that justifies the name. Identify speculative comments explicitly. Explain invariants and intent in comments.

## Analysis loop

The current pilot follows this workflow on four bounded windows. Start with [the comparison and stop reasons](docs/phase2.md). Inspect `build/analysis/report.json` and the per-run traces before changing seeds. Any cache reuse still reruns validation and independent candidate assembly. Generated candidates never enter the link automatically. Extend opcode support with a fixture and a reviewed boundary before expanding the windows. DMA, copied code and general call summaries are future cases.

1. **Seed.** Read and validate vectors. Seed only supported targets, observed execution starts and checked call sites. Keep inherited patch sites as candidates until their original bytes and consumer agree. Distinguish the pointer at 00:1300 from the destination it contains.
2. **Observe.** Use narrow Mesen execute/read/write callbacks. Record run ID, ROM and emulator hashes, route version, seed, frame, bank:PC, status, emulation flag, DBR, direct page, effective address and target when known. Capture writes to indirect slots and match the next target. Include DMA source, count and destination when investigating transfers. Record copied code in its execution address space.
3. **Traverse.** Queue basic blocks by bus PC and CPU context. Track E, M, X and carry when relevant to XCE. In emulation assume 8-bit accumulator/index widths. Propagate REP/SEP, preserve state per edge, model bank-local branches and distinguish short and long calls and returns. At PLP, RTI, unknown callees or ambiguous joins, propagate only proven state. Stop before an uncertain immediate length. Resolve jump tables only with a bounded index, proven element type and destination evidence. Keep unseen targets open.
4. **Reconcile.** Compare observed starts, reads, static edges and declared data. Maintain alternate contexts per physical offset. Distinguish fetches from operands, inline arguments, VM bytecode and tables. Flag disagreements for a narrow replay. Never let the newest trace overwrite an earlier state.
5. **Propose.** Emit a reviewable candidate with explicit operand sizes and `.ACCU` / `.INDEX` state where needed. Check direct-page vs absolute, long vs bank-local and exact branch displacement. Assemble each isolated candidate and compare its byte span. Ambiguity stays in the review queue. Generators must never overwrite reviewed source.
6. **Accept.** Promote only after comparing the full link, checking negative tests and recording evidence and progress changes. Run the shortest affected route first. Refresh broader baselines only after explaining observed differences.

### Evidence and test design

| Layer | Required cases as the relevant module lands |
| --- | --- |
| Synthetic | Boundary and invalid bus examples above, both immediate widths, conflicting branch states, unknown PLP, indirect targets, bank wrap, code/data overlap, invalid ledger, stale cache, wrong input and deliberate single-byte corruption |
| Format | Decode → serialize → reload → encode → re-extract. Compare bytes and semantics. Include empty records, aliasing, truncated streams, bad lengths, out-of-range pointers and a same-byte change to call semantics. |
| Matching | Separate output path, compare with original and expected digest. Report first changed file offset, canonical bus address, source owner and affected span. Compare clean and incremental runs. |
| Mesen | Bound time and frame count. Require exit status, a completion marker and expected observations. Separate no-input cold boot, controller-only, seeded, save-state and forced fixtures. Test 401 choices, 846 names, combat, map transitions, business and army as evidence grows. |
| Compatibility | Restart from fresh SRAM and from real saves. Compare gameplay-visible state and selected video regions across cores. Check hardware-sensitive timing and eventual variants on hardware when available. Do not infer timing accuracy from a single emulator. |

Aggregate hits by PC and context in memory with counts, first occurrence and observed successors. Save full traces only around new conflicts. Key replay caches by route, seed, stimulus, script, emulator and cartridge digests. Record skipped or incomplete routes explicitly. Avoid whole-ROM per-instruction Lua logging during routine tests.

## Review checklist

- [ ] Original digest, tool versions, scope, evidence provenance and uncertainty recorded.
- [ ] Exact interval owners, explicit ends, meaningful names, alias views, register assumptions and structure details reviewed.
- [ ] Synthetic and relevant negative tests pass. Clean and warm links match without repair.
- [ ] New behavior claims have a reproducible trace or static justification. Forced paths are labeled. Unobserved alternatives remain open.
- [ ] [Progress delta](docs/progress.md) reconciles to 4 MiB. Follow-up questions and test limits are visible.
- [ ] Staged content contains only intended source and documentation. No private inputs or generated payloads. Sibling checkout unchanged.
