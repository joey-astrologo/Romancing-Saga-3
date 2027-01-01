# Development guide

[Study notebook](docs/experiments.md) · [Evidence inventory](docs/inventory.md) · [Progress rules](docs/progress.md) · [Milestones](PLAN.md)

**First visit.** Start with the [installation and development walkthrough](docs/walkthrough.md). See [Phase 6](docs/phase6.md) for the current results, review tools and remaining limitations.

**Earlier checkpoints** — [Phase 1](docs/phase1.md) has a working matching build, byte audit, negative tests and paired Mesen boot test. [Phase 2](docs/phase2.md) adds a bounded context-aware traversal and a controller-only route through Julian’s first dialogue. [Phase 3](docs/phase3.md) adds the Japanese event archive, two FD tables and an isolated in-game edit proof. [Phase 4](docs/phase4.md) completed the [native integration review](docs/integration.md) and [subsystem coverage report](docs/coverage.md). [Phase 5](docs/phase5.md) adds private resource reconstruction, a separate SPC700 link and a [bank and family audit](docs/resource-coverage.md).

## English development

Read the [English build and editing guide](docs/english.md) before importing anything. `make test-english` is the ROM-free suite. `make english` links the private sources with the verified Japanese build. `make english-check` audits and repeats that link. `make english-regression` exercises the unedited baseline with the additional historical controls and three emulator implementations. Consult the [assessment](docs/phase7-report.md) and [development log](docs/phase7.md) for expected differences. Preserve the historical input archive and separate evidence directories. Do not run reference generators in a sibling checkout.

## Enhanced development

Read [build, controls and recovery](docs/phase8d.md) and [character and item policy](docs/phase8e.md). Use the ordinary Japanese and private English source inputs. The link does not need a remaster installation, English ROM or prior research results. Keep all products, saves, patches and captures under ignored private paths. Play in a dedicated save directory outside the build tree.

| Command | Purpose |
| --- | --- |
| `make test-enhanced` | ROM-free ownership, format, journal interruption, inheritance and refusal checks |
| `make enhanced` | Match Japanese, compose from the pinned English source sections and link the additional WLA-DX code into `build/enhanced/` |
| `make enhanced-check` | After linking, repeat in an empty output directory, compare artifacts and verify the patch |
| `make enhanced-repro` | Compare both cold and warm links in a temporary source tree with no initial objects, research, captures or prior builds |
| `make enhanced-regression` | Run `enhanced-check`, replay the menus and regenerate the disposable saves for the emulator suites |

For regression use the [8C1 emulator environment](docs/phase8c1.md#reproduction) with Mesen, Snes9x, bsnes and all three bsnes2014 cores, and the [English regression inputs](docs/english.md). Run the commands in order from the project root with `umask 077`. The emulator suites use isolated homes and generated media. Keep `build/enhanced/tests/` disposable and avoid simultaneous runs sharing those paths. See the [review sequence](docs/phase8d.md#repeating-the-review) for component checks. For the [New Game+ controls and captures](docs/phase8f4.md#replay-and-evidence), run `python3 -B -m enhanced.tests.rescue` followed by `python3 -B -m enhanced.tests.new_game` after linking.

Use `python3 -B -m enhanced.tests.integration` after building **both** English and Enhanced to apply each BPS independently to the same clean Japanese input. This read-only check requires the unedited English control. It also compares the ownership ledger against both ROMs and reads all 255 menu labels from the linked images. For the controlled item fixtures and private reference checks see [8F](docs/phase8f.md).

The current local candidate uses RS3N v5. Each of the three slots owns two complete pages. Let the emulator create its own 32 KiB file. See [first use](docs/phase8d.md#mesen-first-launch) for the confirmation on random memory. Keep earlier prototypes intact. No player file conversion, linked saves or export command is needed. See [8E3 development and native readers](docs/phase8e.md) for the schema and tests. A private BPS must reproduce the Enhanced image from clean Japanese Rev 1 in one application.

## Optional Phase 8 research

For the [8G1 offline Phantom Dungeon viewer](docs/phase8g1.md#reproduce), use `make test-phase8g1` with NumPy and Pillow. With both pinned builds and the private research files available, `make phase8g1` rebuilds and verifies `build/phase8/maze-preview/index.html` and its local assets, including the [revised memories and foreground tests](docs/phase8g1b2.md). No emulator or player save is required.

For [8G1c native field tests](docs/phase8g1c.md#local-review), use `make test-phase8g1c` without private files. With the three verified builds, private inputs and Mesen, run `make phase8g1c` or `make phase8g1c-replay` to reuse the offline exports. Open `build/phase8/maze-field/index.html` for the captures. Keep the gallery and its linked traces private.

For the [8G1d walking trial](docs/phase8g1d.md), use `make test-phase8g1d` without private files. After preparing the same exports, Enhanced build and Mesen, run `make phase8g1d`. Review `build/phase8/maze-walk/index.html` and use `MAZE_LEGACY=1 make maze-playtest SCENARIO=hub` for a new isolated session. Choose Continue and slot 1. Keep each test save with its matching private test cartridge. No dungeon IDs are assigned in any release.

For the [full private walkthrough](docs/phase8g1e.md), run `make test-phase8g1e` for the synthetic suite. With the prepared exports and Enhanced image, set `MESEN_BIN` and `SFC_CORE`, then run `make phase8g1-full`. The guide at `build/phase8/maze-atlas/index.html` covers all 27 isolated launches, routes and returns. For a fresh individual session use `make maze-playtest SCENARIO=woodland` or `make maze-prepare SCENARIO=floor15`. Keep each battery file inside its test profile. Released Enhanced v5 has no dungeon map reader.

For the [first playable Phantom Maze chapter](docs/phase8g2.md), run `make test-phase8g2` for the offline tests. With the prepared art, builds and private dependencies use `make phase8g2` for fresh launchers or `make phase8g2-full` for the Mesen gallery, Snes9x checks and storage report. Open `build/phase8/maze-episode/index.html` and select Continue, slot 1 in a numbered launcher. Keep its saves separate from the lab and released builds.

For the [private preview through Point 2](docs/phase8h1b.md), run `make test-phase8h1b` offline or `make phase8h1b` with the prepared inputs. Open `build/phase8/maze-second/index.html` for the isolated starts, maps and captures. The playtest stops on Floor 10.

For the [private preview through Point 3](docs/phase8h2b.md), use `make test-phase8h2b` offline or `make phase8h2b` with the same private inputs and emulators. Open `build/phase8/maze-third/index.html` and start with **27-boy-open.command**. This target creates a separate session and stops at Floor 15.

For the [private preview through Point 4](docs/phase8h2d.md), use `make test-phase8h2d` offline or `make phase8h2d` with the same private setup. Open `build/phase8/maze-fourth/index.html`. Use **39-point3.command** for the new floors or **42-woods-away.command** for the Woodland. Each new profile inherits the SNES port mappings present when the guide was built.

For the [Temple and Woodland revision](docs/phase8h2e.md), run `make test-phase8h2e` offline or `make phase8h2e` with the private inputs. Open `build/phase8/maze-stairs/stairs.html` to compare the two walks. The full build writes the launcher guide to `build/phase8/maze-stairs/index.html`. Start with 33 for the diagonal descent and two gold bell tips and 42 for Woodland. Keep previous launchers and saves with their original builds.

For the [private integration playtest](docs/phase8h3d.md), use `make test-phase8h3d` offline or `make phase8h3d` with the private inputs below. Open `build/phase8/maze-integration/index.html`. Use 53 for Sarah, 65 for Katarina or 66 to start at Anna with the Gates closed. Each run creates new, isolated Mesen profiles. Keep saves with their matching build.

For the [fourth Gate and Kyrdlund playtest](docs/phase8i1.md), use `make test-phase8i1` offline or `make phase8i1` with the private inputs. Open `build/phase8/story-review/index.html` for the fresh Mesen folder. Try 00, 02, 03 and 08 with Continue → slot 1. The [quest audit](docs/phase8i2.md) uses disposable fixtures on the unchanged Enhanced base. Neither target packages a patch.

For the [inn polish and quest review](docs/phase8i2-review.md), use `make test-phase8i2` offline or `make phase8i2` with the same private inputs. Open `build/phase8/quest-review/index.html`. Use starts 00, 03, 14 and 15 first. The previous story folder and production targets remain separate. Run `make party-names` afterwards to compare the [standard and corrected party names](docs/phase8i2-review.md#battle-names) in `build/phase8/party-review/index.html`.

For the [8I3 battle review](docs/phase8i3-review.md), use `make test-phase8i3` offline or `make phase8i3` with the private assembly, verified Rev 1 image, Mesen and the generated start 15 seed. Open `build/phase8/battle-review/index.html` locally. The harness uses temporary media and requires no new patch.

For the [8I3b private formation prototype](docs/phase8i3b.md), run `make test-phase8i3b` offline or `make phase8i3b` with the private 8I2 inputs and start 15. Open `build/phase8/battle-playtest/index.html` for the three disposable one-round sessions and the verification report.

For the [combined 8I3c and 8I5 review](docs/phase8i5.md), run `make test-phase8i5` offline or `make phase8i5` with the 8I3b inputs and existing practice sessions. Open `build/phase8/skills-review/index.html` locally for the three original drills, the evasion calculator, the English copy comparisons and both optional menu previews.

For the [single playable 8I5b build](docs/phase8i5b.md), run `make test-phase8i5b` offline or `make phase8i5b` with the private 8I2 inputs, original start 15 and Mesen. Open `build/phase8/combined-playtest/index.html` for the new launcher and checklist. This target leaves earlier practice sessions in place.

For the [January 1 party name fix](docs/english.md#party-name-fix), run `make party-release` with the December 29 English and Enhanced builds and their manifests in place. It verifies the original and corrected ROM hashes, writes two ZIPs under `build/party-release/` and checks both patch routes in each ZIP. This target needs no Maze build, remaster data or playtest saves.

For the [private summit playtest](docs/phase8h3.md), run `make test-phase8h3` offline or `make phase8h3` with the same private inputs. Open `build/phase8/maze-summit/index.html`. Start at 48 for the hub, 52 for the fight or 53 for Sarah. The guide points to a fresh set of launcher profiles. Keep each save with its own test cartridge.

For the [fixed patrol revision](docs/phase8g2-stable.md), run `make test-phase8g2-stable` offline or `make phase8g2-stable` for the complete private review and a new isolated session. Use `build/phase8/maze-revision/index.html` to find its launchers and compare the battle captures.

For the [connected chapter review](docs/phase8g2-review.md), use `make test-phase8g2-night` offline or `make phase8g2-night` with the same private inputs and emulators. The latter checks the original chapter, two event storage variants and an isolated Sphinx caption correction. It includes the [second relay research controls](docs/phase8h1a.md). Open `build/phase8/maze-expedition/index.html` for results. This target keeps existing sessions intact and writes separate, private evidence.

For the [patrol, persistence, storage, Gate and Yama study](docs/phase8-study.md), run `make test-phase8g2-study` offline or `make phase8g2-study` with the prepared chapter inputs. Open `build/phase8/maze-study/index.html` for the five patrol plots. The companion `report.json` includes all experiments. Use `MAZE_COLD=1` for fresh Mesen traces in this separate folder. No playtest installation is required.

See the [study and reproduction sequence](docs/phase8.md#repeat-the-study). Run `make test-phase8` without private inputs. After preparing the full private baseline, original research database, emulator fixtures and isolated Python readers, run `PYTHONPATH="$PWD/local/phase8/packages" make phase8-research`. Review [counts](research/baseline.json) and [bank partitions](docs/phase8-banks.md). All detailed results stay under ignored `build/phase8/`. Never add them to the public tree. These research checks are optional for all three builds. See the [Enhanced roadmap](docs/phase8-roadmap.md).

For [8C1 reproduction](docs/phase8c1.md#reproduction), use `make test-phase8c1` without ROMs. The optional `make phase8c1-boards` exercises synthetic media on disposable cartridges. After the full baseline sequence, `make phase8c1` includes those checks, the candidate audit, timing and gameplay comparisons and the [updated budget](docs/phase8c1-banks.md). Treat everything under `build/phase8c1/` as private. Neither production target reads these results.

For the [8C2 save proof](docs/phase8c2.md#reproduction), use `make test-phase8c2` for the unit tests or `make phase8c2-host` to include every write prefix. Both work without ROMs. Run `make phase8c2` after the full 8C1 sequence with all listed cores. It uses only generated saves and isolated cartridges. Keep `build/phase8c2/` private.

## Private inputs

Make reads `private/roms/rs3-jp-v1.1.sfc` by default and checks the [target fingerprint](README.md#target-fingerprint). An explicit `ROM` overrides the default. Set an absolute path for direct Python commands. See [private backups and storage](docs/storage.md) for the English sources, independent reference history and cleanup previews.

```sh
export ROM="$PWD/private/roms/rs3-jp-v1.1.sfc"
wc -c < "$ROM"
shasum -a 256 "$ROM"
```

Never invoke a sibling build or test runner in its checkout. Some commands write databases, captures or release artifacts. For experiments export only the needed tracked files to temporary storage. Copy the verified input there for any emulator or third-party tool. Use a new home, working directory and SRAM for each session. Verify the input hash again after use.

Keep original games, reconstructed images, per-bank slices, extracted assets, generated script archives, remaster data, save files, traces and emulator state local. The [ignore rules](.gitignore) cover common names and output trees. They cannot detect renamed files or protect tracked files. Review staged paths, sizes and content. Run `make check-files` after staging. It inspects the source tree outside local directories and also the staged Git blobs when a local .git entry exists. The literal limit counts data directives and comments while discounting simple single-byte CPU operands. The five README screenshots are allowed only at the paths and SHA-256 hashes listed in `tools/check_files.py`. For all other files the guard requires known text source types, rejects known ROM hashes and catches common archive signatures, large payloads, NUL bytes, long encoded runs and assembly dumps. This is a heuristic check. Review staged content manually as well. Run ROM-dependent checks privately. Public automation can use invented fixtures.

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
| `make verify` | Require exact size, digest, decoded header, checksum, vectors, partition and tool banners for wla-65816 and wla-spc700 10.7a and wlalink 5.22a. No extraction. |
| `make match` | Verify, assemble changed objects and always relink. Check all bytes, output SHA-256, sections, labels and listings. Publish verified artifacts. |
| `make progress` | Revalidate local artifacts and input fingerprints against the current source and tools. Regenerate JSON and Markdown. No private input path required. |
| `make smoke` | Match, then boot original and rebuilt copies with fresh isolated homes for 180 frames each. |
| `make survey` | Match and compare 65-frame startup runs. Reassemble candidates and index transitions and operand bases. See [Phase 4](docs/phase4.md). |
| `make controls` | Compare hardware reads with the foreground repeat model and replay the held A+B experiment. |
| `make integration` | Join existing private observations against the current 64-bank listing and emit the [work queue](docs/integration.md). Run the full regression first in a clean workspace. |
| `make reach` | Check extended army, encounter, interrupt return, ending, generated trade code, dual-width bid exit, region map, atlas and menu probes. |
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
| `make regression` | Run ROM-free and private tests, the full synthetic opcode matrix, match, paired startup and opening surveys, fresh interrupt, controller and queue probes, validated dialogue, menu, field, character, combat, persistence, special, story and extended captures, native integration, resource and SPC probes, discovery, accounting, the variant proof, the analysis comparison, two clean-room builds, warm rebuild and negative controls. |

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
| [tools/integration.py](tools/integration.py), [tools/reconcile.py](tools/reconcile.py), [tools/native_report.py](tools/native_report.py) | Physical observations, transfer contracts, hidden-entry leads and per-module coverage. |
| [tests](tests), [tools/smoke.py](tools/smoke.py) | Synthetic tests, isolated negative builds, Lua cold-boot observations and validation. |
| `build/` | Ignored private outputs. ROM, symbols, listings under code/ and data/, cached objects, manifest, progress reports, emulator traces and logs. |

Temporary staging holds private input slices for `opaque.asm` and independently encoded products for `data.asm`. Both generated assembly files remain for review. The binary inputs expire after linking. The archive, readable pilot view and data hashes stay under `build/`. A cached `data.o` requires all three artifacts to pass their digest checks. The build reuses a cached object only when the tool, input and dependency key and the object's digest agree. Every link gets a fresh output. A failed comparison or audit leaves the last verified ROM in place. Check command exit status. Never use the presence of an old file as evidence that the latest build passed.

To investigate a failure, use the first reported offset, owner and bus address. Compare the corresponding listing with the section and explicit end labels in `build/rs3.sym`. A mismatch in an experimental source edit requires correcting the source or classification. Never modify linked bytes to conceal a difference. If progress detects stale inputs, rerun `make match`. The regression command builds in two fresh directories without touching the normal cache.

### Refresh the native checkpoint

1. Use `make regression` for the first run or after changing the capture logic. It verifies the private input and capture keys, runs the paired routes and joins all ten groups. Individual probes can reuse validated captures. The clean-room builds use fresh assembler outputs. The ordinary matching build never depends on these observations.
2. After a source-only change, use `make integration` to rejoin existing reports against the current listing. Check `build/integration/work.json`, `gaps.json` and `catalog.json`. A new module needs a primary reporting role in `tools/reconcile.py`. Add transfer readers, sentinels and offset checks to the relevant table module. A newly discovered path needs independent evidence and an owner before closure.
3. Review the local `coverage.md` against [the checked-in snapshot](docs/coverage.md). Use `diff -u docs/coverage.md build/integration/coverage.md`. Regenerate the public file from the local Markdown after reviewing differences. Keep private JSON, emulator state and build products ignored. Avoid assuming that independent runs interrupt the exact same instruction.
4. The full regression rejects unresolved starts, missing destinations, transfer conflicts, unresolved slots, unclassified WRAM executions and unnamed entries. The ordinary integration command retains work in progress for investigation. Both enforce recognized indirect transfer mechanisms and fail on contradictory instruction evidence.

[Routine contracts](analysis/contracts.json) use canonical bus addresses. `caller` names a direct site or a dispatch word. `mode` is the observed tuple `[E, P & 0x30, DBR, D]` as decimal integers. For instance `[0,32,126,2304]` is native A8/X16 with DBR=7E and D=0900. The checked mode is a witnessed entry, not an exhaustive caller restriction. The audit requires a named, nonduplicate CPU section, the caller or slot, matching mode, reviewed boundaries and the documented return opcode. It checks the presence of the semantic fields. Human review of purpose, memory effects, clobbers and preconditions is still essential. This original register counts only self-contained sections. See the [extended register](analysis/routines.json) and [contract guide](docs/routines.md) for additional CPU and SPC entries. Preserve shared tails separately when extending it.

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

## Private resources · Phase 5

Use the existing ROM and toolchain setup. All of these rebuild and verify the link first. Keep the value of `ROM` outside `build/`.

| Command | Purpose |
| --- | --- |
| `make discover` | Index the reviewed listing, unresolved intervals and matching Julian DMA traffic. Requires Mesen. |
| `make inspect` | Print counts by family. Add `FAMILY=SharedLz` for that private JSON view. |
| `make extract` | Export one JSON file per family below `build/resources/extract/<archive SHA-256>-<view digest>/`. Preserve existing exports and reject a changed file. Copy it elsewhere under `build/` for experiments. |
| `make repack` | Verify those exports, run independent encoding and compare each result with Rev 1. Also check the serialized archive digest after regenerating. |
| `make resource-proof` | Run isolated native decoder comparisons and reversible resource experiments. Requires Mesen. |

`tools/resources/archive.py` is the registration point. A Unit has a family, original selector or offset, file range, fields, encoder, reader symbols and owning milestone. Use one unit for shared storage and keep aliases in the referring directory. Prove the reader and add malformed and private population tests before extracting more bytes. Developer-only `python3 -B -m tools.resources.archive` reruns all codecs then updates the ledger for new disjoint sections within opaque owners. Check the diff. It refuses to resize or remove existing sections. No automatic claiming during a build.

On a cold build `resources.json` is serialized, read back and fed to encoders without supplying them ROM bytes. Products must match before assembly. Adjacent units from the same family share a named bank-bounded section in generated `resources.asm`, included by `data.asm`. `resource-report.json` gives per-record readers, size and SHA-256, physical totals by family and bank, and hashes of assembled products. Cached data objects require matching artifacts. WLALINK output goes through the existing comparison and ownership audit without modification.

Tests in `tests/test_packing.py` use invented bytes. Private tests use `tests/events/`, the existing data-only discovery root. `tests/mesen/resource_probe.lua` runs only on disposable test harnesses. `tools/resources/probe.py` uses WLA-DX to put test calls in the specified bank in a 16 KiB window selected by `window(bank)` and redirect the reset jump in a separate temporary image. Keep all accessed readers and resources outside those windows. Run each in an isolated home and compare WRAM with the Python model. A synthetic call proves decoder behavior on the chosen input. Keep it separate from gameplay reachability.

`make inspect` also lists secondary views of existing typed assembly under `asm`. `make extract` and `make repack` include these checked views in a directory identified by the physical archive digest and a suffix for the secondary schema and values. Edit only copies under ignored private output.

Use `make scripts` for the three private Japanese event files and the incoming-reference and flag index. Each script ID is `Event_` plus three uppercase hex digits. Exported locations are bus addresses. The context metadata inherited from the archival decoder uses file offsets. Keep edits private and fixed in length. `tools.events.symbolic.pack` accepts a view, original file offset, command/action reverse maps and supplemental formats. `make scripts` verifies all fields against canonical views before packing. The separate `make edit-proof` remains the authorized example for runtime edits. Resource probes use bank-specific windows in `tools/resources/probe.py`. C0 and C2 use 6800..A7FF, C1 uses 4000..7FFF, C5 uses 0000..3FFF. Unlisted banks default to 8000..BFFF.

`make resource-proof` also runs the trade, army and cinematic checks. The C3 and EA shims occupy C000..FFFF to keep the army constructors and scene patch reader intact. These harnesses exercise original routines in isolation. The paired game routes in `make special` and `make story` remain separate. For combat choreography, inspect `TrackLists` alongside `TrackPrograms`. Their keys use file offsets. Script PCs are bank-local. The two coupled B8 packet selectors and two overlong append operations described in [5L](docs/phase5.md#5l--presentation-and-endings) must retain their overlaps.

### Separate SPC700 link

Install `wla-spc700` 10.7a alongside `wla-65816`. `make match` stages `src/spc/driver.asm` with its includes in the temporary tree. A separate 64 KiB ARAM link emits ten products for `resources.asm`. Source, opcode, byte length, static flow, listing, ownership and linked bytes must agree. The data object cache includes every SPC source and `spc-report.json`. `make spc` exercises a separate emulator test, also included in `make resource-proof` and `make regression`. Its report under `build/resources/spc/` includes only driver and transport observations, lengths, positions and hashes. Preserve the underlying private audio ranges. Changing a pointer or length requires reviewing both the CPU and ARAM allocation first.

### Reproducing the resource audit

Run `make regression` first. This runs the probes with separate temporary cartridges, checks the inventory against the link and compares the native and resource evidence. Follow with `make repack` to verify the individual family exports, then `make accounting` for a repeat check of the current reports. Missing or changed evidence requires a fresh regression. Compare the two public summaries locally.

```sh
make regression
make repack
make accounting
cmp "$ROM" build/rs3.sfc
cmp docs/coverage.md build/integration/coverage.md
cmp docs/resource-coverage.md build/resources/coverage.md
make check-files
```

* [Accounting](tools/resources/accounting.py) joins bank ownership, assembly consumers, distinct observed entry points, edit IDs and field definitions. `build/resources/accounting.json` carries the full family lists and separate exception, CPU and SPC totals. `build/resource-report.json` has the physical record locations. For the native cross-reference use `build/integration/catalog.json`. Only the two Markdown summaries above are intended for the public documentation.
* Update [dispositions](analysis/dispositions.json) whenever splitting or claiming an opaque interval. A row has canonical bank and address, decimal byte count, rule and optional private block key. The rule supplies status, evidence and next check. A split block retains its logical ID across banks. The rows must agree in order and size with the bank-bounded ledger, native gap audit and discovery report. Keep [resource issues](analysis/resource-issues.json) for open questions spanning multiple owners. The ranked discovery queue contains leads and may still include already assessed private data.
* Use the [glossary](analysis/structures.json) for documented family fields. It is a conservative subset of the schema commentary in the modules and [milestone report](docs/phase5.md). A declared key alone earns no documentation credit. Keep views in the original assembly owner. For a duplicate, [replicas](tools/resources/replicas.py) must identify an exact slice of a verified encoded product and prove its extent and equality on every build.
* For a private experiment use a deep copy of the decoded fields, `Unit.pack` and [differences](tools/resources/runtime.py) with an exact allowlist of file offsets. Recheck shared ranges, dependency fields and the destination before adding a new probe. For example, [the E8 flip test](tools/resources/residual_checks.py) changes one cell, requires one byte at +4 and checks the rendered tile attributes. Restore every changed byte in memory, verify the input and stock encoding, and keep all emulator harnesses outside the canonical link. The normal match and export targets reject edits.

## Phase 6 review tools

Run `make regression` and `make repack` on the current sources first. `make census` rechecks accounting evidence and performs an independent join over the CPU and SPC listings, observable PCs, ownership, resource hashes and remaining dispositions. It writes `build/phase6/census.json`. Run a new regression after source or evidence changes.

* `make clean-review` performs a fresh build and a warm repack in a new temporary directory. Compare the reference products, including machine-readable progress, symbols and every exported family. The first link has no previous artifacts. The second Make invocation must reuse all three verified objects.
* `make second-suite` also runs the full suite in that tree, including fresh Mesen fixtures and an independent capture index. Allow time for cold routes. Compare the generated accounting, discovery and coverage reports. Configure `REVIEW_BIN` as a directory containing all three WLA tools and `REVIEW_PYTHON` as the interpreter path for a [separate installation](docs/phase6.md#independent-toolchain). The defaults use the current installation. The temporary tree includes no sibling sources. For a controlled toolchain comparison set `REVIEW_CAPTURE_CACHE="$PWD/build"`. Only keyed capture inputs are eligible for reuse. No generated analysis, objects or link artifacts transfer. Without it, cold route populations can differ. A differing coverage summary fails the strict comparison and requires a separate explanation.
* `make region-check` requires `SFC_CORE` pointing to a trusted local Snes9x libretro library built for your interpreter's architecture. The library runs in an isolated child process. See [the region observations](docs/phase6.md#6b--native-evidence) and `build/phase6/region.json`. No RetroArch profile or personal save is loaded.
* `make native-review` adds the historical question join, cross-checks of all indexed edges and indirect sites, Mesen boundary probes and the region check. `make resource-review` compares physical changes with the 5N register and runs the [reader tests](docs/phase6.md#6c--resources-and-ownership). Both use the existing regression captures. Inspect `build/phase6/native.json`, `limits.json` and `residual.json` in that directory.

### Source checks

Run `make source-review` without a ROM. Look up a name in `build/phase6/source-cpu.json` under `symbols` for its file, line and lexical use count. Look under `review` for relative labels and unexplained literals. Run `make match` after every assembly change. Keep addressing suffixes and separate physical owner labels from long table constants. See [the source audit](docs/phase6.md#6d--source-review).

Run `make routine-review` for [the routine graph](docs/routines.md), then `make memory-review` for the [memory maps](docs/memory.md). See the worked examples in both guides. The graph includes static edges without claiming they were taken. A memory use's width is contextual. Rebuild after changing declarations to avoid stale listing line numbers.

Run `make schema-review` for the [field and ID reference](docs/formats.md), including reader locations, WRAM links, map alias lists and encoder bit layouts. Keep inspected and edited copies separate from the immutable export tree.

See [the private editing workshop](docs/editing.md) for `make workshop`, the tested fixed-field CLI, bounded Japanese text relocation, checksum, runtime assertions and rollback.

`make gameplay-review` adds [the extended gameplay matrix](docs/phase6.md#6i--gameplay). Open the private report under `build/phase6/gameplay`. Use `analysis.entries` for unsampled call targets and `analysis.branches.single` for branches seen in only one direction. Inspect `routes` for the input source before interpreting any hit.

Run `make persistence exchange` for [the SRAM guide](docs/phase6.md#6j--save-interchange). Set `SFC_CORE` to a local Snes9x libretro library and optionally `ACCURACY_CORE` to bsnes2014 Accuracy. Run `make cross-core` for [the independent tests](docs/phase6.md#6k--independent-core-checks). These use new temporary environments and need no frontend directories.

`make animation-review` compares the original and rebuilt cartridges from the same pre-input NMI. It retains raw framebuffer mismatches. `make review` runs the extended checks and final join, including `clean-review`. It needs a current core regression, WLA, Mesen and `SFC_CORE`. The [final reconciliation](docs/phase6.md#6n--final-reconciliation) produces `build/phase6/gate.json` with the current manifest digest. Run review commands serially. The final join compares the generated coverage summaries with the reference in `docs/`. If the live counts differ, compare captures using [the independent replay procedure](docs/phase6.md#6m--developer-usability) and account for differences before updating a reference. See [build recovery](docs/phase6.md#6l--build-and-verification) before investigating a stale cache.
