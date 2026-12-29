# Phase 8.1 · Remaster investigation and capacity study

[Plan](../PLAN.md) · [Development](../DEVELOPMENT.md) · [Baseline counts](../research/baseline.json)

**Original 8.1 recommendation.** Pursue a restart from an unfinished save first. Prove the save transaction and a small allocation before touching the title menu. Keep an 8 MiB board, budget a separate 32 KiB Enhanced save for full character inheritance, and keep an 8 KiB reduced alternative if compatibility requires it. 8.1 itself enabled no game changes. The research base is `890d8c5` on `phase8-remaster`, shared with main.

| Question | Findings and evidence |
| --- | --- |
| Can a stuck player restart safely? | [New Game+ rules, field map, capacity and failure cases](phase8-inheritance.md). The remaster accepts progress before completion. The original has no spare fourth slot. |
| What is actually new? | [Difference catalogue, equipment, Maze and narrative](phase8-content.md). Four additional accessory records, six boss variants and one well-supported new dungeon complex. Others need stronger evidence. |
| Where would it fit? | [Resource and compatibility assessment](phase8-resources.md) and [every bank](phase8-banks.md). No new byte is approved for use. Three low windows survived a bounded destructive substitution in memory. |
| What should we approve next? | [Current architecture, work packages, effort, risks and decision gates](phase8-roadmap.md). |

**Follow-up.** [8C1](phase8c1.md) qualifies a bounded 16 KiB trial and tests separate 32 KiB SRAM. [8C2](phase8c2.md) tests recoverable save transactions within those limits. See [8D](phase8d.md), [8E](phase8e.md) and [8F](phase8f.md) for the playable candidate with three independent slots, safe first use and item changes on a separate 32 KiB board. The earlier transaction study remains historical evidence. The Japanese and English targets remain unchanged.

## Evidence boundaries

**Verified** means an artifact, static instruction path, script, measured invariant or explicitly identified emulator experiment on the stated version. A static finding describes a possible path. **Corroborated** means independent sources agree, without necessarily observing play. **Reported** attributes a claim to its source. **Estimate** and **proposal** are engineering judgments. **Open** includes unknown or conflicting reachability. None of the remaster findings represents playing through a live remaster, exercising a save editor on personal files or covering every port and patch. Method numbers are decimal MethodDef rows of the pinned Unity managed image. Offsets include the method header. L numbers identify the archived event listing, independent of localization. SFC bus addresses, event IDs and item codes use hex unless noted. Table row and floor numbers normally use decimal.

A row can have a good semantic match and still be unreachable. Require an entry point, satisfiable conditions, a usable award or effect and a reachable exit before marking a route playable. Check both Japanese sources before labeling a longer English line an addition. Playable remaster content can repurpose an SFC record that was never encountered in ordinary play.

## Reusable evidence

| Local source | Scope and intended reuse |
| --- | --- |
| [Ownership](../analysis/ownership.json), [formats](formats.md), [memory](memory.md), [Japanese review](phase6.md) | 64 banks, CPU and SPC listings, symbolic scripts, 511 resource families, 30,592 physical units and 937 views. Reuse readers, packers, Mesen boundary tests and original byte ownership. Opaque dispositions remain protected. |
| [English integration](phase7-report.md), [layout](../english/layout.py), [exchange](../english/exchange.py) | Two headers, fixed addresses, replicas, translation module extents, labels, edit assertions, event rendering, differential routes, save matrix, board-aware replay and independently applied BPS. English has its own fixes. Compare mechanics to Rev 1 separately. |
| [Archived translation project](storage.md#historical-verification-and-remaster-research) | Isolated pinned source supplies the original archive and glyph readers, `tools/remaster.py`, `sfc.py`, schema, alignment, event reconstruction and comparison builds. `private/reference/work/rs3.sqlite` reproduces byte for byte from six inputs. Earlier checkout is dispensable. Use the report and archive fingerprints to distinguish input versions. |
| SQLite projections | 18 selected assets, 9,835 archive entries, 5,475 string rows, 838 glyphs, 1,943 stock slots, 3,072 pointers, 87,246 script lines, 5,997 message units, 6,323 candidates, 721 descriptions and 411 description matches. Existing 27 comparison rows are historical comparisons, not a remaster change list. |
| Local remaster | [Input pins](../research/__init__.py) bind the managed assembly, archive directory and payload, database and two cartridges. Read metadata, literal constructors, selected control flow, registered floor names, attributes and scripts. No execution of the managed game, no texture or audio conversion. No trusted live sequence captures, late-game inherited save matrix or physical board results. |
| Other projects | The Shiren WLA-DX example informs separate feature objects and test-only defines. The FD-to-cartridge project informs pinned baselines and explicit negative tests. Both are architectural references only. |

The historical jump list has 703 entries and omits the new dungeon. The runtime registry is the authority for this comparison. A guide or a translated name can suggest a lead. Prefer the reader, its producer and an independently matched context before adopting it. Direct English and Japanese references appear beside the relevant findings in the other guides.

## Repeat the study

Work from the repository root. Use an unedited [full private installation](storage.md), including the original research inputs, remaster archive and managed assembly, and the [English regression prerequisites](english.md#regression). Restore the private fixtures after a fresh installation. Configure WLA-DX, Mesen and `SFC_CORE` for Snes9x as in [development](../DEVELOPMENT.md). The complete control suites also use `ACCURACY_CORE`. Run serially. The synthetic tests require Python and repository code only.

```sh
make test-phase8

umask 077
unset TRANSLATION_REFERENCE
make private-research-check
make regression repack accounting
make review
make english-fresh english-regression
```

The preceding commands are the full baseline sequence. With current stock listings, English manifest and historical fixtures, `make match english-check english-saves` refreshes the core inputs to the analysis. Use the full sequence for a new verification claim. The reported run used Python 3.9.6 and SQLite 3.43.2 for the archive. Install the optional readers into an empty local directory once, from a trusted package source or wheel cache.

```sh
python3 -m pip install --target local/phase8/packages dnfile==0.17.0 dncil==1.0.2 pefile==2024.8.26
PYTHONPATH="$PWD/local/phase8/packages" make phase8-research
```

There is no package installation in Make. Neither production link imports the study. The package path is limited to that invocation. `research.compare` needs the two managed readers. All reports and test cartridges belong in ignored `build/phase8/`. Treat the **entire** directory as private. Do not publish raw event commands, managed data, names, addresses joined with payloads, save fixtures, emulator traces or modified ROMs. Inputs in `private/` are read-only. Separate work from personal emulator profiles.

| Rerun with `python3 -B -m` | Inputs and private outputs in execution order |
| --- | --- |
| [research.compare](../research/compare.py) | [Managed](../research/managed.py) reads 13 literal arrays, two sparse battle setters, selected calls, stores and filter fields. [Floor reader](../research/floors.py) checks the archive extents and FLOR data. `comparison.json` gives totals. `records`, `rooms`, `map-links`, `names`, `people`, `gear`, `shops`, `combat`, `messages`, `commands`, `maze` and `inheritance` are detailed JSON indexes. Keep every candidate and every failure. |
| [research.media](../research/media.py) | Verify hashes of generated exchange fixtures and model failed saves in memory. `media.json` records slot shape, cut and capacity results. |
| [research.probes](../research/probes.py) | WLA-DX/Mesen native shop, reserve growth and terrain tests in disposable Japanese copies. `native.json` summarizes observations. |
| [research.space](../research/space.py) | Join both ledgers and listings, run [bus probes](../research/bus.lua) on English, reuse keyed captures and test packing. `space.json` gives counts and timing. `banks.json` contains each bank, static bases, touched offsets, screened half-open file ranges and raw literal hits. Requires `rooms.json`. |
| [research.stress](../research/stress.py) | Re-check every tested window against the pinned manifest before paired cold Snes9x replays. `stress.json` records probe identity, checkpoints and save hashes. |
| [research.report](../research/report.py) | Check the room, boss, first grant and message figures in the catalogue against the private evidence. Check aggregate and cross-report invariants, including an observed boundary read. Regenerate `findings.json` and `phase8-banks.md` privately and require exact equality with reviewed summaries. Compare differences before revising any baseline. |

Inspect a field with `python3 -m json.tool build/phase8/comparison.json`. For a dungeon actor join `rooms[name].actors[].event` to the key in `maze.json`, then use its explicit slot-to-enemy mapping and `combat.enemies`. For an item use the decimal string form of the hex ID as a `gear` key. Script pair references there are remaster lines. SFC grant references are hex script IDs. The scripts do not claim to decide general reachability.

## Checks and limits

The [synthetic tests](../research/test_research.py) cover archive extent and truncation, compressed actor templates, unknown expressions and missing element stores, sparse slots, literal grants, ambiguous joins, invalid saves and indices, forbidden substitutions, incomplete ledgers, truncated traces and route drift. The private checks add independent comparisons to the native readers and baseline files. A mismatched pin or newer managed assembly requires fresh source review. A missing input can still allow the synthetic suite, never a passing private report.

The Phase 8.1 control run passed private database reconstruction, Japanese regression, repack, accounting and independent review, and the English fresh build and 58-report regression. The [Phase 7 output identities](phase7-report.md#decision) remain the acceptance criteria for the Japanese image, English image and BPS. These checks say nothing about a future Enhanced edition passing them.
