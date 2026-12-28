# Reusable evidence

Phase 7 adds the [historical comparison](phase7.md) and [installation assessment](phase7-report.md). The imported materials remain private.

[Findings](feasibility.md) · [Experiments](experiments.md) · [Development](../DEVELOPMENT.md)

## Translation project

Paths below are relative to `../romancing saga 3` at `b8eb57dd6e1341a9e07f32f64bff3b5530146ffd`. The snapshot includes 627 Markdown files in docs, 1,513 Python files under tools, 289 assembly files, 699 Python test files matching `tests/test*.py` and 322 Lua files in tests/mesen. These are file counts. This study sampled key subsystems and ran the [selected checks](experiments.md), not the entire translation suite.

Start from the verified Japanese input, then follow its original readers. Patch modules often mix stock byte assertions, intermediate English prerequisites and new payloads. A guard on a translated parent does not establish what is at that address on Rev 1. Preserve the source revision, path, symbol, original digest, test and qualification with every imported fact.

### Highest return first

| Files and entry points | Evidence worth extracting | Review limit |
| --- | --- | --- |
| `tools/sfc.py` (SHA256, BANKS, FIXED, event_ranges), `docs/formats.md` | Identity, file conventions, text tokenization, 11 fixed tables totaling 1,943 slots and 18,546 bytes | Validate table-specific terminators and padding. Record every unknown glyph. |
| `tools/event_rebuild.py` (extract, encode, reinsert), `tools/windows.py` (Op, Program), `docs/event-rebuild.md` | Structured JP bytecode, end tables, strict rebuild and metadata comparison | Extract the JP core from regression imports. The current writer enforces original positions and lengths. It is a preservation oracle. |
| `tools/event_{widths,extended,rows,tail,menu_context,overlaps}.py`, `tests/test_event*.py` | Dispatcher guards, menu inheritance, alternate edges, and same-byte call/branch rejection | Keep the conservative simulator separate from archive-only forms. Preserve rejected examples as tests. |
| `tools/room.py`, `tools/opening.py`, `docs/dialogue.md`, `docs/opening.md`, `tests/mesen/opening.lua` | JP event 401 (70 bytes, two choices) and 846 (459 bytes, dynamic name). High-value integration routes. | Record first-visit gate and both answers separately. Separate natural controller input from injected state. |
| `tools/japanese_discovery.py` (FD, POOLS), `tools/discovery_art.py`, `docs/phase7a2.md` | Extended FD inventory, candidate pointer scans, font and image signatures, diagnostic branch C3:33F9, staff sheet FA:6000 | False positives include numeric comparisons and tile data. Rank tiles FE:FA00 and additional formations still need consumer evidence. |
| `tools/sprite_streams.py` (streams, decode), `docs/sprite-streams.md`, `docs/battle-graphics.md` | 256 three-byte pointers at E2:8000, loader C1:A9F4, 32 tiles per stream. Study decoded 94,545 stored bytes. | ID 63 hex ends at E2:FFFE before two gap bytes. End of last stream is E3:F453 exclusive. FF can paint pixels. A previous patch froze battle after occupying a live stream. |
| `tools/battle_inventory.py`, `tools/azalea.py`, `docs/business.md`, `docs/skill-help.md` | Relative battle directory, business fee representation and skill-to-help mapping at FE:94C3 | Recheck patch-specific readers, units and sentinel meanings against JP. See [message numbering](feasibility.md#a-checked-japanese-lead). |
| `tools/original_map.py`, `docs/original-map.md`, `tests/mesen/original-map.lua` | F8:0500 map pointer table, maps 1BF and 1C7, jump and camera behavior | Assisted rooftop fixture supplies a local jump pointer. It establishes the destination behavior only. |
| `tools/regression.py`, `tools/core_boot.py`, `tools/savegame.py`, `docs/savegame.md` | Disposable homes, SHA checks, four SRAM patterns, controller routes, separate-process save/load on bsnes, bsnes2014 Accuracy and Snes9x | Recreate private fixtures from JP. Distinguish savestate replay from real SRAM restart. Mask only known variable image regions. |
| `tools/cartridge.py`, `tools/relocation.py`, `asm/room.asm`, `asm/event_bank.asm`, `docs/blackberry.md` | Hook contracts, register preservation, WLA idioms, proportional rendering, bank limits and failure cases | These are translation changes. The Blackberry target is 8 MiB ExHiROM. Keep its map and inserted routines out of the stock ledger. |
| `tools/remaster.py`, `tools/event_alignment.py`, `docs/feasibility.md`, `docs/formats.md` | Unity TextAsset metadata, command-aware grouping, provenance for localized names and route matches | Later variants only. Keep private assets and SQLite files local. Slot and remaster IDs can disagree. |

### Event archive verified in Phase 0

File intervals are hexadecimal, end excluded. Each starts with 1,024 cumulative little-endian end offsets relative to bank + `0800`. Start each entry at the previous end, initially zero. Equal consecutive ends preserve empty IDs. The three intervals contain 6,144 directory bytes and 139,257 body bytes.

| CPU bank | Physical interval incl. table | Body bytes | Empty IDs¹ | FF bytes immediately following |
| --- | --- | ---: | ---: | ---: |
| FA | `[3A0000,3A57D7)` | 20,439 | 50 | 2,089 |
| FB | `[3B0000,3BFFF9)` | 63,481 | 159 | 7 |
| FC | `[3C0000,3CE029)` | 55,337 | 138 | 3,415 |

¹ Empty counts by bank from `docs/relocation.md`. The study confirmed 347 total, 2,725 nonempty records and all three FF run lengths. Other data begins at FA:6000 and FC:ED80. **No space is declared free.**

The conservative decoder holds 180 nonempty entries (10,765 bytes) raw. Extended mode covers all entries, with residual semantic uncertainty. Preserve alternate reads of 08C and 414, external edges of 51F and BAC, and unknown runtime row limits on **A77 and A8F**. A forced seventh option can reinterpret an operand. Block edits to the latter pair pending natural traces. Represent alternate interpretations as views of a single physical owner.

### Where to look in the CPU code

These are leads from the sibling, not accepted symbols. Hexadecimal addresses with a colon are bus addresses.

| Evidence | Proposed investigation |
| --- | --- |
| Event selection near C0:1B4C, dispatch C0:1BC6, tables C0:3AD6 and C0:3B36 | Follow a known event ID into the active cursor. Establish direct-page base and lifetime before naming operands. Verify the table stride and each handler's exit. |
| Name handler C0:3188, paths C0:3196 and C0:31CB | Compare protagonist byte 7E:F000 to the token argument. Watch fixed records at FD:1480 and player name buffer 7E:F300 under both paths. |
| Save observations at 7E:F014, 7E:F485 and 7E:F4AA | Check HP width, flag nibbles and changes across save/reload. Derive record fields only after confirming writers and indexing. |
| File 2C0000 and BG3 draw path in `docs/dialogue-font.md` | Validate single-bit font indexing, outline and tile packing. Compare a rendered choice to its source glyphs. |
| FD fixed items 0280, enemies 0A80, characters 1480, skills 27C0 and companies 3E40 | Match strides 8, 8, 8, 10 and 14 to actual consumers. Resolve gaps separately. |

Nine candidate FD directories from `tools/japanese_discovery.py:POOLS` use the following **bank-relative** starts, pool bases and word counts. Count includes the boundary word where present. Check each reader before applying one indexing rule across all nine.

| Group | Directory | Pool | Words |
| --- | --- | --- | ---: |
| Help | 6000 | 6200 | 186 |
| Business | 7800 | 7D00 | 537 |
| Battle | 9800 | 9A00 | 71 |
| Staff | A800 | A900 | 70 |
| Tactics | B000 | B094 | 74 |
| Army | C000 | C200 | 256 |
| Menu A | F800 | F897 | 24 |
| Menu B | F8E3 | F943 | 14 |
| Menu C | F976 | FA08 | 73 |

## Shiren references

- `../Shiren/shiren-revamp-fixes` at `332fcab25d0196866d8fc4b52cabadabdcc769b1` supplies a close WLA model. Inspect `rominfo.asm` for the 64-bank map, `includes.asm` for common definitions, `code.asm` for grouping, `wram.asm` for RAM sections and `structs/structs.asm` for types. Use its separation of code, data, graphics, text and SPC sources. Make the final comparison mandatory here. The reference Makefile has a translation target and a commented-out hash check.
- `../shiren-fd2fsmb` at `4c41ca79badb4e2fedbe0919f79a8666f334ece9` provides a useful pattern in `DEVELOPMENT.md`, `tools/regression.py` and `tools/test.py`. Put identity and commands first, separate focused checks from full runs, record reviewed hashes before and after execution, and keep hardware findings, failure examples and open questions easy to find. Its patch chain and ROM revisions are unrelated to RS3.
