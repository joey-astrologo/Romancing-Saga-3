# Romancing SaGa 3 · Japanese v1.1

**Phase 5 complete through 5N.** The Japanese Super Famicom build reproduces all **4,194,304 bytes** of Rev 1. The [Phase 5 report](docs/phase5.md) covers 30,409 independently rebuilt resource records, a separate SPC700 driver link and the disposition of every remaining input slice. [Resource coverage](docs/resource-coverage.md) separates 485 physical families from 23 additional views of assembly tables. The [native review](docs/integration.md) reconciles all 104,682 observed 65816 starts. Full-game execution, documentation and editing across coupled records remain open.

The [editable data pilot](docs/phase3.md) rebuilds every event, the fixed character and team names and the battle message directory. A controller-only Mesen test verifies a reversible punctuation change in Julian’s opening.

## Build and check

With Python 3.9+, Make, `wla-65816` and `wla-spc700` 10.7a and WLALINK 5.22a on your path, run from the project root. Set `ROM` to your own [verified input](#target-fingerprint). The following example uses the existing sibling layout.

```sh
export ROM='../romancing saga 3/roms/Romancing SaGa 3 (V1.1) (J).smc'
make match
make progress
```

The verified ROM is `build/rs3.sfc`. Its symbols, listings, [byte counts](docs/progress.md) and local build manifest are under `build/`. The matching build needs no sibling code, network, emulator or remaster data. Run `make test` for ROM-free checks or `make regression` with the input and Mesen for the full suite. For the [Phase 2 pilot](docs/phase2.md), run `make analyze` with Mesen to compare static analysis, reviewed assembly and a controller-only replay of Julian’s opening. It reuses validated captures.

Run `make test-data` for private codec checks or `make edit-proof` for the isolated Mesen variant. Inspect `build/pilot.json` for readable Japanese text, control operations and branch slots in events 401 and 846.

| Current producer | Bytes |
| --- | ---: |
| [Reviewed 65816 instructions](src/code/) | 434,412 |
| [Native tables](src/data/) | 24,894 |
| [Header](src/data/header.asm) and [vectors](src/data/vectors.asm) | 80 |
| [Event VM instructions and end words](tools/events/event_rebuild.py) | 145,401 |
| [Character names, teams and battle directory](tools/data.py) | 2,318 |
| [Re-encoded resources](tools/resources/) | 2,928,198 |
| [SPC700 instructions](src/spc/) | 6,912 |
| SPC700 tables | 630 |
| [Verified copies](tools/resources/replicas.py) | 17,675 |
| [Opaque slices](analysis/dispositions.json) | 633,784 |
| **Total** | **4,194,304** |

The total amount of native code is unknown. The 89,126 event operations are VM instructions. The opening replay verifies the event 846 edit. Isolated Mesen probes verify 13 additional resource edits.\n\nUse `make inspect FAMILY=Enemies` to see an example, `make scripts` for the Japanese event index and `make repack` to verify private exports. After `make regression`, `make accounting` reproduces the [family and bank totals](docs/resource-coverage.md). See the [private workflow](DEVELOPMENT.md#private-resources--phase-5).

| Start here | What it answers |
| --- | --- |
| [Phase 5 findings](docs/phase5.md) | Formats, compression, editable fields, runtime checks and remaining limitations |
| [Resource coverage](docs/resource-coverage.md) | Counts by family, milestone and bank |
| [Native coverage](docs/coverage.md) | Assembly, observed starts, entry points and remaining bytes by subsystem and bank |
| [Phase 4 evidence](docs/phase4.md) | Native engine, paired startup surveys and pending investigations |
| [Phase 3 evidence](docs/phase3.md) | Archive schema, editable fields, replay, diff and rollback |
| [Phase 2 evidence](docs/phase2.md) | Static analysis, live register widths, event lookup and handler dispatch |
| [Phase 1 evidence](docs/phase1.md) | Matching build, cold boots, interrupt contracts and negative tests |
| [Phase 0 findings](docs/feasibility.md) | What worked, which tools fit, where earlier research helps |
| [Translation inventory](docs/inventory.md) | Which exact files, tables, traces and hazards to revisit |
| [Experiment notebook](docs/experiments.md) | How to repeat the WLA-DX, Python, Mesen and snes2asm checks |
| [Project plan](PLAN.md) | Completed milestones, open decisions and later phases |
| [Development guide](DEVELOPMENT.md) | How to organize source, capture evidence and test changes |
| [Progress rules](docs/progress.md) | How to count ownership, understanding, editability and execution separately |

## Target fingerprint

Use a private, headerless Japanese Rev 1 dump. A filename extension does not identify the revision. Reject every size or digest mismatch, including a 512-byte copier header. Never strip or patch the original in place.

| Field | Verified value |
| --- | --- |
| Bytes | 4,194,304 · 64 banks × 65,536 |
| SHA-256 | `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897` |
| SHA-1 | `ed50ac054f664175a2004d3b7423daad3021fb7b` |
| CRC32 | `6C50C2CF` |
| Header | `ROMANCING SAGA3` · map `31` · type `02` · revision `01` · 8 KiB SRAM |
| Checksum / complement | `860B` / `79F4` |

Keep ROMs, reconstructed images, dumps, generated event archives and saves outside version control. The build reads the input and writes only local outputs. Emulator sessions use temporary copies. No download is needed for the game. See [handling private inputs](DEVELOPMENT.md#private-inputs).
