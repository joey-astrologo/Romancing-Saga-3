# Building and editing English

The two editions share one source tree. Start with the [Japanese toolchain](walkthrough.md) and the verified, unheadered Japanese v1.1 dump. The English target links additional WLA-DX modules and compiled translation records to that verified output. English edits never enter the stock link. [Engineering results](phase7-report.md) · [Investigation log](phase7.md) · [Playtest checklist](#private-playtest)

## Title demo update

Leave the game running from startup for just under three minutes without pressing any buttons. In the second demo battle, Julian rides a dragon and calls out **Twin Spike!**. The [speech fix](../research/maze/intro_fix.py) uses the existing English attack name.

After building both December 29 editions, run `make intro-release` to create the two combined ZIPs under `build/intro-release/`. These include the party name fix below. Use **one** BPS for your edition. Choose the clean Japanese v1.1 patch, the December 29 update, or the `update-from-party-names.bps` update if you already applied the January 1 name fix.

| Edition | Party name fix input CRC32 | Combined ROM CRC32 | Combined ROM SHA-256 |
| --- | --- | --- | --- |
| Standard English | `141437E3` | `AA06154A` | `7caecef143239a22cc239b1329a672e0b95ba62b850f8e6dd57dc217c60b37d9` |
| Enhanced 1.0 | `0F0E8E6A` | `6DCCE78E` | `2d0592fc24be849ca749bbcf5bf743508436873ae81705b32d6fe8ca64c90349` |

With the private emulator setup, `make intro-check` rebuilds the ZIPs and [replays](../research/maze/intro_review.py) their patched outputs in Snes9x. It checks the lettering, compares the surrounding scene and samples the other demo attacks. See `rs3-en-before.png`, `rs3-en-after.png` and the corresponding `rs3-enhanced` captures in `build/intro-release/review/`.

## Party name fix

The January 1 fix covers the party picker in Muse’s Dream and companion names in the battle command window. The [emulator comparison](phase8i2-review.md#battle-names) covers 41 name records. Run `make party-release` after building both December 29 editions to reproduce the [two archives](../research/maze/party_release.py) in `build/party-release/`. This separate target preserves the original builds for comparison.

Choose **one** BPS in the matching ZIP. Use `from-jp` for clean, headerless Japanese v1.1 or `update-from` for the exact December 29 ROM of the same edition. Both routes yield the same corrected ROM within an edition. Back up your in-game save and load it with Continue. Standard English uses 8 KiB saves and Enhanced 1.0 uses 32 KiB RS3N v5 saves. Keep them separate.

| Edition | December 29 input CRC32 | Corrected ROM SHA-256 |
| --- | --- | --- |
| Standard English | `9A2E2975` | `9fc591d27fec81de9b5396c263851450d2ea65b044f4d4d7a3dcfed4bbbacd69` |
| Enhanced 1.0 | `4581C567` | `e82c468f4202eed1e40e4e83165e7157917cb584db8e2a72e29a5925de991f9f` |

## English menu update

The December 29 build restores weapon names after closing a Skills list or equipping a technique. Inventory now says **Discard**, matching the remaster. Selecting that row sends the stack to storage subject to the original count limits. Press B to cancel. The command text is editable at `["windows","discard"]` in the resource overrides.

| Standard English file | Bytes | SHA-256 |
| --- | ---: | --- |
| `rs3-en.bps` | 2,438,079 | `de0cd5be8be23042d8eccf244cc5c57ef735f6364c0556fefba701162ed19eb3` |
| `rs3.sfc` | 8,388,608 | `11c9050306e47da1ecaae01da2ef6250f3a7f4a986344b81db8b36e13af174e0` |

Use the patch on the clean Japanese source listed below. The English battery format remains 8 KiB. The [Phase 7 assessment](phase7-report.md) records the earlier release.

Run `make english-menus` with `SFC_CORE` set to the Snes9x libretro library after building. The test starts Julian, removes his Broadsword, checks the highlighted label and cancellation, moves the sword to storage and opens Ellen's Skills. It compares the live category graphics with the English atlas after returning, entering Forget and switching party members.

The return hook at C5:4051 reuses the entry upload before rebuilding the panel. The inventory renderer maps three D6 cells to Discard and shares blank name tiles to keep the table sizes fixed. The release audit dereferences all 28 Tomahawk name and help cells and checks them against the earlier translation.

## Build

Use a private working directory. Make defaults to `private/roms/rs3-jp-v1.1.sfc`. An absolute `ROM` path overrides that choice. You can [restore the entire private directory](storage.md) before building.

```sh
make match
make english
make english-check
```

`make english` needs a **private source bundle**. If it is absent, use the import below. Stock maintenance and `make ci test-english` work without English assets. Normal production uses Python 3.9+ with its standard library, Make, WLA-DX and the private sources. The Japanese ROM is `build/rs3.sfc`. Both `make english` and `make english-fresh` place the English ROM `rs3.sfc` and its verified patch `rs3-en.bps` together in `build/english/english/`. Each build has a manifest. A stock mismatch always stops the link.

| Private input | Validation |
| --- | --- |
| Original 4 MiB ROM | SHA-256 `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897` |
| `private/english/catalog/` | 1,285 JSON files. SHA-256 `7289563b503e23958121c1afb11732c4f0153205a1f1cf92c2cde7d3a2dbd533` of the canonical path to file digest mapping from `english.catalog.fingerprint` |
| `private/english/resources/` | Nineteen JSON files with [individual hashes](../translation/sources.json). SHA-256 of that list file is `c1c2503c91dea3a2472d0b66a5b53a1b63786424371f8027cf677b334b944abc` |
| Optional `private/english/edits.json` and `resources-edits.json` | Private overrides. Absence means an empty list. The manifest records both list digests. |

Keep the private directories backed up separately, including the edit lists. The bundle contains extracted graphics and localization material. Do not put it in Git. Production needs neither a reference checkout nor an existing English binary or patch. See [the isolated build](../english/reproduce.py) for the minimum copied tree and environment.

### First private import

Run once in a fresh workspace with the pinned translation history and authorized materials available. This is the only workflow that needs the old releases as inputs. Use Python with Pillow and NumPy available, Make, Git, tar and the toolchain above. The importer uses `git archive` at `b8eb57dd6e1341a9e07f32f64bff3b5530146ffd`, [source inputs](../translation/reference.json) and [release fingerprints](../translation/history.json). See also the [route fixture list](../translation/fixtures.json). Keep enough space for several GiB of captures and temporary copies.

```sh
make prepare-english-reference
make english-bootstrap
make english-fixtures
```

By default both setup commands read `private/reference/`, including its pinned Git bundle, historical releases and selected work files. For the original Git checkout layout instead, set `TRANSLATION_REFERENCE` to its absolute path. Only reference preparation and uncached fixture copies read that location. All historical tools execute inside `build/phase7/ref`. Preparation refuses to replace an existing archive. With a good staged reference, resume at `make english-bootstrap` or the relevant serial step below. Investigate any digest failure before proceeding. Keep failing workspaces for comparison. Start in a separate directory to redo an import.

| Step | What it verifies or creates |
| --- | --- |
| `make migration` | Historical releases, independent IPS application, source remake, producer traces, owner and change indexes |
| `make english-import` | WLA source products and the sealed field catalog |
| `make english-art-reference` | Drawing and material traces for the private art import |
| `make english-plan` | Placement checks, assembly links, font, art, menu, battle and scene sources |
| `make english-resources` | Diagnostic candidate comparison and sealed resources. Run on the unedited baseline |
| `make english english-check` | Independent production output with all safety relocations, then recompile and compare |

`make renderer-probe`, `make english-candidate` and `make candidate-pilot` reproduce development controls. Those ROMs retain historical defects. For playing, use only the production path.

### Verification and recovery

* `make english` validates and reuses a current result. `make english-fresh english-check` relinks from source and verifies again. Both use a keyed WLA object cache. The comparison target rejects stale output even when a source-only change leaves the bytes identical. A damaged object warrants an isolated build and investigation.
* `make english-repro` runs clean, warm and comparison links in temporary trees below `local/`, with fresh homes, no historical checkout and no audit code. To repeat on a second toolchain also set `REVIEW_BIN` to the directory of the independent WLA binaries and `REVIEW_PYTHON` to the absolute interpreter path.
* `make english-patch` regenerates `build/english/english/rs3-en.bps` from a verified English build. All three export paths keep an identical patch and `checks.json` in `build/english/private/` for existing scripts. The exporter encodes twice and independently decodes against the verified source. The patch has source, target and patch CRCs. Verify the SHA-256 too. It targets the original Japanese ROM. Applying it to an expanded or copier-headered image will fail. Keep it private.
* `make english-board` writes a digest-specific folder below `build/english/board/`. Copy both `manifest.bml` and `program.rom` to a **new private play directory**, then open the manifest for the tested bsnes2014 Accuracy v094 core. Its automatic map for a standalone SFC hides fourteen ROM half-banks and can crash during the first conversation. A new folder also isolates `save.ram`. Mesen and Snes9x use the ordinary SFC.

## Editing

Use a disposable workspace for the first exercise. Both edit files are UTF-8 JSON lists. Preserve previous lists separately. Append a new object only for an unused key. For a revision to an existing entry, keep its original `before` value and update the proposed value and evidence. The tools reject stale source, duplicate keys and invalid controls. Never edit the sealed files or the link manifest.

```sh
python3 -B -m english.catalog show 401
python3 -B -m english.catalog search Julian
python3 -B -m english.catalog show 61940
python3 -B -m english.resources Shop
```

`show` takes a three-digit event ID or a decimal localization record. `search` includes the archive, Japanese and official terms. Check speaker, caller, inherited windows and shared uses in `build/english/coverage.json` and `editorial.json`. The location in a result is the **decimal command offset within its English script**. A shared translation can occur in several physical scripts.

For the field exercise, inspect offset 27 of 401. The following command prints a valid disposable entry for `private/english/edits.json` without writing it.

```sh
python3 -B - <<'PY'
from english.catalog import Catalog, shared
import json
row = next(r for r in Catalog(shared()).entry("401")["body"] if r[0] == 27)
assert row[1] == "line" and row[-1].endswith("?")
print(json.dumps([dict(event="401", offset=27, before=row[-1], after=row[-1][:-1]+"!",
                       reason="Disposable punctuation test", evidence="401 prompt")], indent=2))
PY
```

Only complete `line` and `template` rows support these edits. Preserve the name, quantity or item placeholder and its position requirements. The compiler regenerates overlapping cells and checks glyphs, fixed cell budget, end cursor and markers. Single interrupted cells, a new page, script growth or a control-flow change require a source and pointer review. Check every alias, inbound jump, character width, alignment, local-bank limit and marker plane first.

A separate example for `private/english/resources-edits.json` exercises the item dictionary.

```json
[
  {
    "path": ["labels", "menu", "items", 0, 1],
    "before": "Balm",
    "after": "Salve",
    "reason": "Disposable item width test",
    "evidence": "Inventory row zero"
  }
]
```

Paths alternate object names with zero-based numeric indices as needed. `english.resources.FIELDS` enumerates accepted paths. The baseline contains 6,249 nonempty fields exposed by the editor, including pixel rows, split labels and duplicates. Some fields have extra restrictions. For example, place 57 shares field tiles. Item growth can move the dictionary to 43:0000–5FFF and relink its reader. Verify corresponding battle, narrative and shop labels separately. A local wording change does not rename every occurrence automatically.

For pixel work, inspect `build/english/edits.json` after `make english-edits`. Its `edits` list contains five working examples, including a recolored pixel, lettering, help, window and item edits. Copy individual records to the private override list. Use `.`, `+`, `#` and `@` at unchanged row length for the indexed art grids. Preserve palette meaning, transparency, frame boundaries and shared dictionary cells. Check the result during transitions and with cursor highlights. Shapes built from multiple sheets and compacted scripts need their own generator changes.

```sh
python3 -B -m english.catalog compare
make catalog-check english english-check
```

Compare the two manifests and save screenshots in a private work directory. Test the actual destination and a neighboring unchanged record. Restore the previous edit lists and rebuild. Confirm the original hash. `make english-pilot english-edits` performs both exercises in memory with Mesen and requires the baseline inputs. The full integration suite intentionally checks the unedited reference. For an approved permanent change, preserve this control, document old and new wording, source and location, add a focused test and review the expected differences before changing baseline fingerprints.

## Source and memory contracts

Read `english/build.py` → `resources.link` → `sections.integrated` → `layout.link`. `translation/` holds hashes, placement recipes, symbol bindings and investigation keys suitable for source control. `english/asm/modules/` contains WLA inputs, including spans from historical generators. `english/audit/` holds one-time importers and cross-checks. `english/relocations.py` centralizes differences from the historical allocator. Run `make english-audit` after changes to a hook. Check the old and new listing, status width, direct destinations and any split instruction before assuming an equal byte sequence is safe.

The ledger tuples in `build/english/english/manifest.json` give half-open **file** bounds, name, kind, source and SHA-256. Every allocation stays in one physical bank. Pass a local bank when a reference has two bytes. Use `english.layout.physical` and `address` for ROM, `sram` for the 8 KiB save window, and `extent` for alignment and transfer restrictions. Do not infer free space from filler, duplicates or a shadow. C0–FF point into the first half. 40–7D point into the second. The upper halves of the last two banks use 3E/3F. The lower halves hidden behind WRAM remain unallocated. The headers at offsets 00FFB0 and 40FFB0 carry the ExHiROM size, map and shared checksum. Validate both reset paths and vectors.

The following entry points are the first places to check when changing text or storage. Addresses are bus addresses unless described as file offsets. A8/A16 refer to the accumulator, X16 to both index registers. DP denotes direct page. See the [stock memory map](memory.md) and [renderer findings](phase7.md#7d--name-and-renderer-pilot) before reserving scratch.

| Routine and source | Entry and lifetime | Return or constraint |
| --- | --- | --- |
| `selector.asm`, 41:58E0 | A16 and X16, event ID at DP 8D, original end in A. Store the end before trying 41:0000 + 5 × ID. Save P/A/X. | A zero bank keeps the original. On hit update 78–7A and 7B–7C together. Restore, force A8 and RTL. Preserve alignment NOPs. |
| `keyboard.asm`, C5:2860 | The name editor retains the stock cursor indices. C5:2B00 contains local pointers into the EF glyph atlases. 78–7A belongs to the current glyph read. | Use the existing menu tile expander. Never reinterpret every byte in another text table as a keyboard code. |
| `player.asm`, EF:7390 | A8 after FA:5B10 found a WRAM token. Compare live F300 against D56D, DBR 7E. | Unrelated names continue through the original or mixed reader. Recheck the bounds before drawing. |
| `proportional.asm`, EF:7200 | A8/X16, DBR 7E. D56D holds up to eight codes. DP 78 is advanced. DP 93/96 track position and width. D33F and D35F are the current 32-byte plane buffers. | Compose one block at a time and handle attached punctuation. An empty block drops only the local return before FF:282C. Preserve the original per-token pace. |
| `mixed.asm`, EF:6900 | A8/X16 in the original glyph loop. Validate bank 7E and bounds before selecting the narrow or wide atlas. | Return to FF:2045 after row expansion. Keep the 0900 atlas displacement. |
| `age.asm` and `direct.asm` | Roster age enters from FF:FA22 with A16 and DBR 7E after name cells are queued. Direct redraw at F836 shares the old DMA setup and low return words. | Use the tail of the current name row. Recheck title, profile and inventory callers if the staging order changes. |
| `inventory.asm` | C5:D768 after the FF sentinel, A8 and eight cells. DP 06 is the active tile destination, 38/3A the column pair. | Pass the word index and its carry into the dictionary bank. Reuse DF0E, restore X/Y/P and RTS. The edit proof guards save code at C5:FF70. |
| `trade_money.asm` | C4:3C9A after rounding. DBR 7E and X addresses least significant packed pairs first. | Amount returns via C4:3D09. Preserve the currency tile and 128-pixel bid fields. 0A00 only represents a funding estimate on the relevant screen. |
| `wallet_english.asm` | C2:CFAA and C2:CFBD, overflow text after payment. Verify label, numeric geometry and native glyph overlap. | Retain one- to four-digit geometry and ordinary rounding. Long transfers cross fragments. |
| `army_radom.asm` | 53:2D00 checks FC:3107, end 31D8, B40 and DP 77 equal to zero. | Only this top-level speaker enters 53:2800 via C0:2095. Other contexts resume at C0:1C8C. |
| `dispatch_5b.asm` | Two late misses in the spell reader leave A8. The fallback at 6A:9000 reads a word. | Route through 5B:F4E9 for REP before the existing transfer. `english.audit.spell` checks both paths and an earlier A16 miss. |

The plane buffers, DP words, pending DMA descriptors and selection attributes are transient. Do not reuse them across a nested call or interrupt without a lifetime check. Keep WLA status declarations beside the branch joining different widths. For drawing changes check glyph advances, the final foreground pixel and outline, cell count, DMA source and size, tilemap bias, priority, VBlank completion, HDMA effects, palette pulses and OAM in motion. The checks sample specific transfers and live windows. There is no universal cycle or VRAM budget for an arbitrary new string.

## Regression

Use the [Japanese environment setup](../DEVELOPMENT.md#phase-6-review-tools) including `MESEN_BIN` if needed. Set `SFC_CORE` and `ACCURACY_CORE` to compatible local Snes9x and bsnes2014 Accuracy libretro libraries. Set `REVIEW_BIN` and `REVIEW_PYTHON` for the independent compiler pass. Keep private reports and emulator histories on local disk. Run targets serially in a workspace containing the verified import. After restoring a backup into a fresh checkout, run all three [import commands](#first-private-import) once to reconstruct the historical reports. Normal production can skip them.

```sh
make ci test-english
make regression repack accounting
make review
make english english-regression
```

The English gate checks one **unedited release candidate**. Each change of baseline needs a reviewed delta and new evidence. If it fails, keep the logs, correct the cause and run the relevant target directly. Then rerun the complete gate. The local `build/english/assessment.json` joins the reports after success. Timing and picture caches include private material. Use a fresh isolated workspace for an uncached rerun.

| Target group | Scope |
| --- | --- |
| `english-coverage`, `english-editorial`, `english-audit` | Japanese and English consumers, fixed terms, width, migration, WLA, resistance, spell fallback and Radom |
| `english-pilot`, `english-edits` | Mesen 846 and 401, complete arrest, Snes9x reveal and reversible edits |
| `english-journeys`, `english-loanne`, `english-accuracy` | Openings, controller routes, post-recruitment media, explicit board |
| `english-saves`, `english-palace` | Media matrix, damaged copies, custom names, palace walks |
| `english-models`, `english-battles`, `english-watch` | Game-state checks, tournament flags and positions, formation reads |
| `english-business`, `english-finale`, `english-endings` | Trade, final encounter returns, movie timeline, voyage, epilogues and staff |
| `english-gallery` | Local HTML index by ROM digest, with assisted routes labelled. Includes the soldier menu and artificial counterexamples |

## Private playtest

Use a fresh profile, clean SRAM and the [current production hash](#english-menu-update). Keep Japanese, Blackberry and current English saves separate. Transfer only a copy of an 8,192-byte SRAM file after closing the emulator. Never exchange savestates between editions. Typed names can change appearance across languages. Retain the original file even if the game loads. Back up media outside build and cache directories.

1. Start from power-on with each hero. Try default, one-letter and eight-wide names. Check introduction, speaker, choices, recruitment order and first save. Continue a real save after a full restart.
2. Follow an ordinary full route to the end. Record major quest choices, optional towns, party changes, equipment, inn/shop and forge use. Check both successful and refused transactions and cancellation.
3. Look for overflow, cut outlines, unreadable fast cards, broken punctuation and displaced cursors. Focus on 53:AA2E, the eight-W palace line, formation lessons, army training, the Radom speaker and rare monster drops. Record the preceding choice as well as the offending screen.
4. Exercise commander and normal play, fleeing, defeat and recovery, resistance, growth, inventory and wallet limits. Check late tournament wins, alternate orders and business negotiations on real progression.
5. Play the final encounters without HP intervention, including the alternative route. Follow each available ending, epilogue and party composition to the logo. Review every staff page, music transitions and reading speed.
6. Compare a second emulator from a fresh save. Before any broader release, test target hardware or flash cartridge mapping separately. Review the unresolved wording and official localization permissions privately.

For a finding record the ROM digest, core/version and mapper, hero and name, last normal save point, route and choice, expected and actual behavior, screenshot or input log and whether anything was forced. Reproduce from a copied save. If the English references differ, inspect the owner and caller. If both English builds fail, check stock game state and the official wording independently. Add a small regression before closing the issue.
