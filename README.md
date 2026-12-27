# Romancing SaGa 3 · Japanese v1.1

**Phase 4 in progress.** The Japanese Super Famicom build reproduces all 4,194,304 bytes of the original cartridge. Reviewed source covers reset, video and work areas, CPU sound initialization, opening presentation, field loop, interrupt handlers and DMA services, scheduling, controls, queued actions, the field event interpreter, dialogue windows and glyph rendering, menu navigation, member panels, inventory, shops, map loading, movement, collision, actor tasks, camera, party and reserve records, equipment, combat, battle growth, save and load, army scripts, trade, commander and tournament systems, all eight opening selections, automatic presentation, ending scenes, credits, cartridge header and CPU vectors. The [editable data pilot](docs/phase3.md) rebuilds every event, the fixed character and team names and the battle message directory. A controller-only Mesen test verifies a reversible punctuation change in Julian’s opening.

## Build and check

With Python 3.9+, Make, WLA W65816 10.7a and WLALINK 5.22a on your path, run from the project root. Set `ROM` to your own [verified input](#target-fingerprint). The following example uses the existing sibling layout.

```sh
export ROM='../romancing saga 3/roms/Romancing SaGa 3 (V1.1) (J).smc'
make match
make progress
```

The verified ROM is `build/rs3.sfc`. Its symbols, listings, [byte counts](docs/progress.md) and local build manifest are under `build/`. The matching build needs no sibling code, network, emulator or remaster data. Run `make test` for ROM-free checks or `make regression` with the input and Mesen for the full suite. For the [Phase 2 pilot](docs/phase2.md), run `make analyze` with Mesen to compare static analysis, reviewed assembly and a controller-only replay of Julian’s opening. It reuses validated captures.

Run `make test-data` for private codec checks or `make edit-proof` for the isolated Mesen variant. Inspect `build/pilot.json` for readable Japanese text, control operations and branch slots in events 401 and 846.

| Current producer | Bytes |
| --- | ---: |
| [Reviewed 65816 instructions](src/code/) | 239,391 |
| [Native tables](src/data/) | 13,693 |
| [Header](src/data/header.asm) and [vectors](src/data/vectors.asm) | 80 |
| [Event VM instructions and end words](tools/events/event_rebuild.py) | 145,401 |
| [Character names, teams and battle directory](tools/data.py) | 2,318 |
| Opaque slices | 3,793,421 |

The total amount of native code is unknown. The 89,126 event operations are VM instructions. Only the tested edit to event 846 has in-game evidence.

| Start here | What it answers |
| --- | --- |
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
