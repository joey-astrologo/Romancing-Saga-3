# Phase 3 · Japanese data and a reversible edit

[Development](../DEVELOPMENT.md) · [Byte ledger](progress.md) · [Opening route](phase2.md) · [Plan](../PLAN.md)

**Result** — The matching link now consumes 147,591 bytes regenerated from structured records. All 3,072 event IDs, 256 fixed names and 70 battle message spans survive a serialized round trip. One edit has a verified in-game effect. Julian’s first line changes from 「異常なし！」 to 「異常なし？」. Reversing the edit through the encoder restores the exact Japanese image.

## Reproduction

Set `ROM` and optionally `MESEN_BIN` as in [Development](../DEVELOPMENT.md#build-and-analysis-commands). All outputs below are private.

```sh
make match
make progress
make test-data
make edit-proof
```

| Local output | How to use it |
| --- | --- |
| `build/pilot.json` | Read events 401 and 846 with canonical bus addresses, Japanese text, named commands, hexadecimal operands and branch slots. |
| `build/archive.json` | Inspect the full machine-readable source used by the encoders. JSON integers are decimal. Event IDs are three-digit hex strings. File offsets are absolute. |
| `build/data.json` | Review the archive and eight producer hashes, totals, row bounds and unresolved paths. |
| `build/data.asm` and `build/rs3.sym` | Check the fixed sections and their exact linked boundaries. Temporary binary inputs expire after linking. |
| `build/analysis/original/` and `build/variant/` | Compare `dialogue.png`, `dialogue.mask`, `pilot.tsv` and `run.json`. The latter directory holds `opening.sfc` and the edit proof in `report.json`. |

The archive is regenerated from the verified image. Manual edits to cached outputs invalidate them. To experiment with a single field, use the [editor](../tools/edit.py) with a hex ID, canonical bus address, expected glyph and replacement. Each invocation starts with stock Rev 1 and writes a separate digest-named image under `build/edits/` after validating the reverse edit. Examples from the tests follow.

```sh
python3 -B -m tools.edit event 846 FC:1436 '！' '？'
python3 -B -m tools.edit event 401 FB:08DB '？' '！'
python3 -B -m tools.edit name 02 FD:1490 サ カ
```

The editor permits glyphs in the room prompt before selection, the first opening speech and the non-padding text of fixed names. It checks the old token, boundary and encoded width. The pilot alphabet is deliberately limited. For instance, `python3 -B -m tools.edit event 401 FB:08E0 成 異` fails even though both glyphs take two bytes. That address belongs to an option. Menu edits, directory edits, moves, text expansion and changes to commands are locked.

## Ownership and round trip

The [ledger](../analysis/ownership.json) separates the following producers. End offsets are exclusive. Opaque bank tails retain their own owners, including the last seven bytes of FB. No free space is inferred.

| Bank | End words, file | Body, file | Populated | Empty | Body bytes |
| --- | --- | --- | ---: | ---: | ---: |
| FA | 3A0000–3A0800 | 3A0800–3A57D7 | 974 | 50 | 20,439 |
| FB | 3B0000–3B0800 | 3B0800–3BFFF9 | 865 | 159 | 63,481 |
| FC | 3C0000–3C0800 | 3C0800–3CE029 | 886 | 138 | 55,337 |

Each bank starts with 1,024 little-endian end words relative to bank offset `0800`. The previous end is the next start. Slot zero starts at relative zero. Repeated ends preserve empty IDs. The [reader](../tools/events/sfc.py) checks bounds. The [encoder](../tools/events/event_rebuild.py) regenerates each word from the cumulative lengths and checks the stored word, ID, position and size. The 6,144 directory bytes plus 139,257 script bytes represent 89,126 operations. The conservative reader still holds 180 records covering 10,765 bytes. The matching path requires the extended reader to leave zero held bytes.

An operation is `[code, arguments, count]`. Codes −1 and −2 distinguish a destination from a call using the same big-endian event ID. The count describes the contextual choice or action table. The [decoder](../tools/events/windows.py) also tracks slot boundaries, command-specific byte order, counted fills and inherited menus. Supplemental widths are pinned to interpreter paths. These widths establish storage only.

- **401** occupies `FB:08B4–08FA`. An early gate can transfer to 842. The two-choice dispatch at `FB:08F5` selects destination 40D or an inline end pair. Both end bytes survive. The tests reject changing the count from two to three even when the bytes are identical.
- **846** occupies `FC:1399–1564`. The first pause is at `FC:1440`. A later name token at `FC:1509` requests ID 02. The final transfer targets 848. The tested route stops before name substitution.
- **Shared bytes** have one physical owner. Seven alternate edges cover 08C, 414, 51F and BAC, including external cursors. Eighteen grant edges retain their source, operand address and target. In 853 two grant instructions can read the same destination 323 at file `3C28B0`. Three separate destinations in 725 reference 728.
- **Menus** retain the unused ninth queue slot in 4F6, carried selection in 684, and row bounds for 565, B2D, 944–946, 916 and 93B–93C. A77 and A8F have six linear slots and an overlapping possible seventh interpretation. Their live row limits remain unknown.

The [FD producers](../tools/data.py) rebuild 256 eight-byte records at `3D1480–3D1C80`. A lead byte from 20 through 23 consumes a second byte. Tokenize before counting trailing 50 spaces. All 924 padding bytes and all 256 slots survive, including duplicate names among the 238 distinct strings. The [157-glyph mapping](../analysis/pilot-glyphs.json) covers these names and the two pilot events.

The battle directory at `3D9800–3D988E` consists of 71 little-endian words regenerated from 70 span lengths. Decimal slots 46–49 are empty. Slots 46 through 50 share the offset `013C`. [Special message 00](feasibility.md#a-checked-japanese-lead) uses slot 50 at `FD:9B3C`. The final word `02AD` gives `FD:9CAD` relative to `FD:9A00`. The intervening gap and all 685 payload bytes remain opaque.

A cold build writes the archive, reloads it, encodes the eight products, checks their bytes, then compares decoded metadata against the reloaded records. It pins the canonical UTF-8 archive hash in [tools/data.py](../tools/data.py) to catch silent changes of interpretation. Review semantic differences before updating that fingerprint. WLA assembles the generated sections into `data.o`. The audit checks the ledger, section sizes, labels, receipt and linked image. A warm build reuses verified products only while input, tools, source, generated assembly and artifact digests agree.

## One observed edit

The [proof](../tools/proof.py) re-encodes event 846 in a copy of the matched build and recalculates its checksum pair. A second calculation predicts the checksum from the glyph delta. The complete allowed diff has three changed bytes.

| File | Bus | Stock | Variant | Field |
| --- | --- | --- | --- | --- |
| 00FFDC | C0:FFDC | F4 | F3 | Complement low byte |
| 00FFDE | C0:FFDE | 0B | 0C | Checksum low byte |
| 3C1436 | FC:1436 | EA | EB | Exclamation mark to question mark |

Variant SHA-256 is `ad93fb89f11f6be48e3999de2911236ce17a0df25b1b3841bfa6b7fd6b291979`. The inverse decodes the variant and re-encodes the original glyph. The result must match every byte of [Rev 1](../README.md#target-fingerprint). The stock link never adjusts its header.

The [Mesen script](../tests/mesen/pilot.lua) drives the opening using only Start and A. Both runs reach 57 dispatches and 31 indexed jumps. After excluding frame timestamps, the watched traces differ only in the `FC:1436` read and the accumulator low byte at the next five observed CPU starts. The first-line mask differs at 12 pixels, all within x 157–161 and y 146–150 of Mesen’s 256×239 buffer. Both mask hashes must match the reviewed captures. The mask samples x 96–239 and y 144–159. The saved PNG omits overscan rows. A cold boot may draw another second-line glyph before the screenshot, so comparing entire frames would reject valid runs.

## Validation and limits

`make regression` includes 32 ROM-free tests and 39 private tests, paired boot and opening runs, the variant replay and isolated build failures. Representative local runs took about 1.47 s for a cold match, 0.14 s for a warm match and 4.3–4.5 s per opening. The original and rebuilt captures are fresh in regression. The proof reuses that verified original. A corrupted archive forces regeneration and a stale progress request fails.

The [codec](../tools/events) and [private tests](../tests/events) adapt the Japanese readers and five event suites from the translation project at `b8eb57dd6e1341a9e07f32f64bff3b5530146ffd`. The [inventory](inventory.md) identifies the original files. The command names and forms draw on `opening.py`, `room.py` and `sinon.py`. The pilot mapping uses the translation project's glyph readings. No sibling checkout, database, emulator or network is needed to match.

Only the 846 punctuation edit has a replay. The 401 prompt, a two-byte glyph in 846 and name slot 02 have offline diff and rollback tests. The 401 branches, dynamic name paths, battle readers and ambiguous loop limits need further runtime evidence. No English hooks, remaster content or additional native disassembly entered this phase.
