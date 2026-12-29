# Romancing SaGa 3 — Super Famicom Disassembly and English Translation

Build the original Japanese v1.1 game byte for byte, or play it in English. Both editions share the same WLA-DX assembly codebase. The English translation follows the official Steam script where it fits the Super Famicom game and uses the same names and terminology for material unique to the original.

[Build instructions](#build-and-check) · [English editing guide](docs/english.md) · [Project roadmap](PLAN.md)

<p align="center">
  <a href="screenshots/story-dialogue.png"><img src="screenshots/story-dialogue.png" width="512" alt="Khalid and El Noor speak beside the water. She asks him to stop calling her princess."></a>
  <br>
  <em>Khalid’s opening · A reunion by the water</em>
</p>

## Screenshots

These screenshots come from **Blackberry**, the earlier English translation build. Select an image to see it at its original size. The [English integration report](docs/phase7-report.md) explains what changed in this edition.

| Character selection | Battle |
| :---: | :---: |
| [<img src="screenshots/character-select.png" width="420" alt="The character book lists Julian, Thomas, Mikhail and Khalid with their ages and titles.">](screenshots/character-select.png) | [<img src="screenshots/battle.png" width="420" alt="Khalid selects Artful Slash from his battle commands.">](screenshots/battle.png) |
| Choose one of eight protagonists. | Pick a technique for Khalid’s next attack. |
| **Business** | **Army battle** |
| [<img src="screenshots/business.png" width="420" alt="Julian Company compares the cost and projected earnings of Pidona Fisheries.">](screenshots/business.png) | [<img src="screenshots/army-battle.png" width="420" alt="Two armies face off with All Charge highlighted in the orders menu.">](screenshots/army-battle.png) |
| Decide whether to acquire Pidona Fisheries. | Order a charge, hold your ground or withdraw. |

## Build and check

You’ll need **Python 3.9+**, **Make**, and the WLA-DX tools `wla-65816` and `wla-spc700` 10.7a and `wlalink` 5.22a on your `PATH`. See the [toolchain instructions](docs/walkthrough.md#install-and-verify) for setup.

All editions use your own [headerless Japanese v1.1 ROM](#target-fingerprint). Put it at `private/roms/rs3-jp-v1.1.sfc` or set `ROM` to an absolute path outside `build/`. English and Enhanced also need private translation sources. All three builds work without the old translation checkout. Git excludes private inputs and generated games.

**Restoring an existing setup?** In a fresh checkout without `private/`, keep the backup and its `.sha256` file together and run the following first. See [backups and recovery](docs/storage.md) for details.

```sh
make private-restore BACKUP="/path/to/rs3-private.zip"
```

### Japanese

```sh
make
```

This runs `make match`, checks all **4,194,304 bytes** against your original and writes `build/rs3.sfc`.

### English

With `private/english/catalog/` and `private/english/resources/` in place, run the commands below. If you need to recreate those sources from historical material, follow the [one-time import](docs/english.md#first-private-import).

```sh
make english
make english-check
```

`make english` builds Japanese first, links the English edition and verifies that applying the BPS patch to your original ROM reproduces the English build. `make english-check` independently repeats the English link and compares the result.

| Output | File |
| --- | --- |
| Japanese v1.1 ROM · 4 MiB | `build/rs3.sfc` |
| English ExHiROM · 8 MiB | `build/english/english/rs3.sfc` |
| English BPS patch | `build/english/english/rs3-en.bps` |

To regenerate the patch for an existing verified build, run `make english-patch`. Apply it only to an unmodified Japanese v1.1 dump. The English ROM already contains the translation.

**Updating an earlier English copy** — Apply the [menu update](docs/english.md#english-menu-update) to a fresh, headerless Japanese v1.1 ROM. Back up your in-game save, keep the same English ROM filename and restart the emulator. Choose Continue to load your save. Avoid loading a save state made with the older ROM.

### Enhanced · New Game+ preview

With the same inputs as English, run the following from the project root.

```sh
make enhanced
make enhanced-check
```

Open `build/enhanced/rs3-enhanced.sfc` in Mesen or Snes9x. The standalone `build/enhanced/rs3-enhanced.bps` applies directly to clean Japanese v1.1. **Let the emulator create its own 32 KiB save.** Keep the Enhanced filename and a dedicated save folder. Existing Enhanced v5 battery saves work. Keep Japanese, English and older prototype saves separate.

**Mesen first launch** — Open the ROM normally. When saving for the first time on randomized memory, you may see **No saves found. Erase all data?** On a fresh cartridge press **Left**, then **A**. This initializes all three slots. The first write takes about two seconds. Wait for the save notice. If you expected existing saves, keep **No** selected and see [recovery](docs/phase8d.md#mesen-first-launch).

1. Choose **New Game**. At **Start game with previous data?**, press **A** on **No** to start normally. Save during play. Even an unfinished adventure can be used for New Game+.
2. To restart, choose **New Game** again. Press **Up** and **A** for **Yes**. Use **Up/Down** and **A** to select one of the three saves. **B** goes back.
3. Check the party and slot number. At **Load this save data?**, the cursor starts on **No**. Choose **Yes** to pick any protagonist and begin their story with inherited progress. **Continue** still resumes a saved adventure.
4. Use **Save** as usual. All three slots are available, even on a full board. Confirm replacement if you choose an occupied slot. You can save over the source itself.

Selecting a source leaves all saves untouched. Each slot keeps its own progress for later recruits. If a save is interrupted, **Continue** automatically uses a surviving valid copy when possible. There is no manual restore button. Keep a separate backup for emulator or filesystem failures.

After the credits, reset and choose a manual save from the title. There is no automatic clear save.

Enhanced also changes two [item sources](docs/phase8f.md). After developing the Dragon Scale Shield you can buy another for 9,999 and a Dragon Scale. Cryptkeeper carries the Runic Staff. The original Staff of Glory quest reward remains. The four new accessories are available only in test fixtures until their Phantom Dungeon events are implemented.

See [save recovery and tested emulators](docs/phase8d.md) and [what carries over](docs/phase8e.md). This local playtest uses **RS3N version 5**. Physical cartridges remain untested.

## Playtesting

Open the English ROM in Mesen or Snes9x. For **bsnes2014 Accuracy v094**, run `make english-board` and follow the [board setup instructions](docs/english.md#verification-and-recovery). Its automatic mapping can crash during the first conversation.

Keep separate saves for Japanese and English. Custom names use different character encodings. If you find untranslated text, clipping or a gameplay issue, record your protagonist, location, emulator version and the last action before the problem. A screenshot or short input log helps. See the [private playtest checklist](docs/english.md#private-playtest).

## Project notes

- [Japanese completion review](docs/phase6.md) and [English integration report](docs/phase7-report.md)
- [First build and first change](docs/walkthrough.md) and [English text and graphics editing](docs/english.md#editing)
- [Development guide](DEVELOPMENT.md) and [project plan](PLAN.md)

Run `make ci test-english` for ROM-free checks. For the private suites, see the [Japanese review tools](DEVELOPMENT.md#phase-6-review-tools) and [English regression instructions](docs/english.md#regression).

<details>
<summary>Japanese disassembly coverage and verification</summary>

The [physical ledger](analysis/ownership.json) covers all 64 banks. WLA-DX assembles 198,317 reviewed 65816 instructions and a separate SPC700 driver. The [resource pipeline](docs/resource-coverage.md) rebuilds 30,592 records in 488 physical families. Another 937 records in 23 views describe existing assembly tables and add no bytes. The remaining 626,812 opaque bytes include private asset dependencies and unresolved material.

Run `make progress` for the byte counts, `make analyze` for the [analysis pilot](docs/phase2.md) or `make regression` for the core suite with Mesen. Use `make test-data` for private codec checks or `make edit-proof` for the isolated Mesen variant. Inspect `build/pilot.json` for readable Japanese text, control operations and branch slots in events 401 and 846.

| Current producer | Bytes |
| --- | ---: |
| [Reviewed 65816 instructions](src/code/) | 434,412 |
| [Native tables](src/data/) | 24,894 |
| [Header](src/data/header.asm) and [vectors](src/data/vectors.asm) | 80 |
| [Event VM instructions and end words](tools/events/event_rebuild.py) | 145,401 |
| [Character names, teams and battle directory](tools/data.py) | 2,318 |
| [Re-encoded resources](tools/resources/) | 2,934,082 |
| [SPC700 instructions](src/spc/) | 6,912 |
| SPC700 tables | 630 |
| [Verified copies](tools/resources/replicas.py) | 18,763 |
| [Opaque slices](analysis/dispositions.json) | 626,812 |
| **Total** | **4,194,304** |

The total amount of native code is unknown. The 89,126 event operations are VM instructions. The opening replay verifies the event 846 edit. The core regression tests 13 fixed resource IDs. [The workshop](docs/editing.md) adds 15 fixed IDs, a two-label relocation and event 401. These proofs cover specific fields, sizes and consumers.

Use `make inspect FAMILY=Enemies` to see an example, `make scripts` for the Japanese event index and `make repack` to verify private exports. After `make regression`, `make accounting` reproduces the [family and bank totals](docs/resource-coverage.md). See the [private workflow](DEVELOPMENT.md#private-resources--phase-5).

</details>

<details>
<summary>Documentation by topic and project phase</summary>

| Start here | What it answers |
| --- | --- |
| [Completion review](docs/phase6.md) | Independent build, open investigations, measured changes and readiness |
| [Developer walkthrough](docs/walkthrough.md) | Install, trace an attack, follow an alias, edit privately and add a regression |
| [Routine contracts](docs/routines.md) and [memory guide](docs/memory.md) | Locate a caller, evaluate entry state and distinguish overlapping memory views |
| [Format reference](docs/formats.md) and [editing workshop](docs/editing.md) | Find a record, understand dependencies and verify a reversible change |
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

</details>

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
