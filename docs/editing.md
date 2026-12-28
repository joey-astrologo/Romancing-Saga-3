# Private editing workshop

For English, use the [private text and art workflow](english.md#editing). Keep its override files outside the stock workshop.

Start from `make repack`. This verifies a stock link, creates read-only-by-convention family exports and re-encodes the exported data. Keep the originals intact. For a field's physical representation see [the generated reference](formats.md). Use `make workshop` to run all 15 additional fixed-record checks, the menu relocation and the controller dialogue proof. The [older suite](phase5.md) remains in `make resource-proof` and `make edit-proof`. All experiments are local and disposable.

## Change one value

```sh
python3 -B -m tools.review.workshop --list
python3 -B -m tools.review.workshop --id PlayerAttacks/0001 --value 4
python3 -B -m tools.review.workshop --id PlayerAttacks/0001 --value 4 --write
```

The sample changes power from 2 to 4. Expect changes only at FE:0F0F and the complementary header bytes C0:FFDC and FFDE. The real parameter reader must return the edited value with the same pointer, accuracy, attempts, scale and parameter. The uninstrumented edited ROM, exact reverse edit and receipt appear under `build/phase6/workshop/private/<variant SHA-256>/` only with `--write`. Compare `restored.sfc` to `build/rs3.sfc` with `cmp`. Running the identical command verifies any existing files there. Keep the whole directory private. Never run a trial with a personal save.

The CLI decodes from the verified link again, changes only the allowed field and passes it to the original encoder. The rule bounds are the workshop's trial limits. They do not define every legal game value. A no-op, size change, extra byte, spill outside the bit mask, overlap with a replica source, invalid reference, stale image or absent observable effect stops the experiment. The changed-byte indexes in a receipt refer to the concatenated **checked outputs**, excluding unexamined scratch RAM. `readers` lists related readers of that unit. See [checks](../tools/review/workshop.py) for which ones the trial actually invokes. The tests apply a second, isolated probe overlay to run the stock code. They never write the probe overlay into the deliverable.

## Resize without growing the pool

Run `python3 -B -m tools.review.workshop --id menu`. The default swaps the boundary glyphs of MenuStrings 0006 and 0007. For other Japanese test strings use `--labels` followed by two quoted labels. Each must have two display cells. The first must encode to three bytes and the second to three. Use the [Japanese alphabet](../analysis/japanese.json), counting codes above FF as two bytes. Avoid control tokens. The CLI verifies that both rendered strings change.

The word at FD:F984 is relative to FA08. The second string moves from FA55 to FA54 without moving either outside neighbor. There is no alignment requirement on the byte stream. The 16-bit offset, fixed bank, original directory extent, combined six-byte budget and cell counts are mandatory. The check follows every directory word, decodes and re-encodes the text pools, then uses SelectMenuString and RenderMenuString for all four labels 0005 through 0008. It checks the 24-bit pointer and every staged byte. The ordinary encoder continues to reject relocation. This experiment establishes a local move for this pair only. Screen wrapping, embedded raw pointers elsewhere and other language encodings require separate audits.

## Extend a trial

1. Check the readers, secondary views, exceptions, hardcoded offsets, aliases and duplicate ranges in the [reference](formats.md) and [investigations](phase6.md). Locate every consumer you intend to test. For a compressed body, compute the new code stream and dictionary first. Reuse a stream only when all copies, distances, terminators and output bounds still agree.
2. For a single-byte effect add a rule specifying a field path, relative byte, allowed bits, sample and bounds. Add a case producing expected output from the fields. The stock and edited cases must execute identical test code. Keep a second case for a shared record. Test malformed values and a second, distinct valid value when possible.
3. For a larger change use a separate explicit transaction. [The transaction checks](../tools/review/transaction.py) compare the incremental checksum against the sum of the entire candidate and reverse just the declared differences. Two adjacent pointers can also define the preceding record's length. Preserve zero-length records, directory terminators, bank-local pointers, loader alignment and DMA source limits. Demand a separate link and controller proof before claiming general support.
4. Run `make workshop`, inspect the local report and rerun `make match`. Use `make regression` after changing the stock tools. Skip unsupported records until a justified reader and rollback test are available. Do not allocate uniform FF runs, decoded candidates, neighboring owner tails, unused-looking directory entries, or the private audio blocks.

The [event 401 test](../tools/review/edit_dialogue.py) takes the controller route to the room choice. Use `python3 -B -m tools.edit --help` for the separate fixed-width name and speech tool. Changing a branch, control code, script length, interpreter cursor or menu token requires a different test.
