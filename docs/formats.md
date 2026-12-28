# Japanese data reference

The [English source guide](english.md) describes the private field catalog, assembly recipes, placement ledger, resource edits and BPS output. The stock formats below remain unchanged.

Run `make schema-review` after the [private build](../README.md). Open `build/phase6/schemas.md` for the field tables and links to readers. The companion `schemas.json` supports lookup by family, path, ID or consumer. These generated files stay local. The project tracks the [top-level definitions](../analysis/structures.json) and [nested definitions](../analysis/nested.json). Add a meaning only after reviewing the reader, record encoder and relevant tests. The generator rejects a path absent from the current release. All other fields are explicitly unresolved in this index.

## From a field to code

`make inspect FAMILY=HeroSchools` prints six secondary views of a table already owned by assembly. For row 0000 inspect its storage and code in the local index.

```sh
python3 - <<'PY'
import json
from pathlib import Path
data = json.loads(Path("build/phase6/schemas.json").read_text())
school = data["families"]["HeroSchools"]
print(school["addresses"]["0000"], school["modules"], school["aliases"])
print(school["paths"]["star"])
PY
```

The rule occupies four bytes beginning at FE:96EE. [The encoder](../tools/resources/party.py) checks the specialty, aptitude row, mask and starting school selector. Follow SelectHeroRecord, ApplyHeroSpecialty and SetHeroStartingMagic in the linked sources. The skill code indexes from F025, the school code from F02A. Use [the actor layout](memory.md) and check C5:96AF before interpreting the key `star`. A reader link identifies a relevant routine. The aliases report all named memory uses in its section, including those unrelated to this particular field.

## Interpreting the index

* ID keys are uppercase hex padded to **at least** four digits. They can be offsets. Use `addresses` for actual starts and lengths, especially for sparse directories, variable records and bank changes. `holes` counts absent integers between the endpoints and cannot establish available space. An ID can resolve via a repeated directory word. Secondary views consume zero additional physical bytes.
* Ranges are measured separately for each type. Lists and strings report lengths including repeated elements, with strings measured in Unicode characters. An encoded Japanese character can consume two bytes. A path ending in `[]` describes one element. Repeated components are counted once per path per family.
* A storage tuple gives first displacement, last displacement, distinct positions, scalar width in bytes, endian order, low bit, bit count and inclusive unsigned bounds. Bit zero is the least significant bit **after** applying byte order. Bounds reflect the scalar operation. A signed magnitude modifier, for instance, is a separate amount and subtract flag. Check custom constraints in the encoder. An allowed integer can still reference the wrong record. For a custom stream use its dedicated codec. No offset is inferred from the order of JSON keys.
* [The trade template](../tools/resources/market.py) starts at EF:0000 or EF:2FC0. Both initializers copy 128 bytes to FA49. The defined TradeSave fields occupy the first 99. Levels are low nibble first. Group and tactic flags and the six-byte balance persist. Compare the [memory map](../analysis/memory.json) and [trade checks](../tools/resources/market_checks.py). Never assume the other 29 bytes are free.
* [The army directory](../tools/resources/army.py) indexes 32 formations with 28 distinct bodies. Shares and rank attributes are separate vectors. The fifth opposition pair of scenario 000F is read from 0010's first two bytes. Conditional types fall back to zero on a failed flag test. The count can come from WRAM instead. Check both sides after changing a roster.
* For a logical map ID use `maps.ids` with a decimal string key. For a source record use `maps.layers` with its full resource key. Each result gives the descriptor, byte displacement into the record, plane or terrain selector and patch. Check every referencing descriptor and every logical alias. See [the boundary evidence](phase6.md#6c--resources-and-ownership) before changing an exit count, following a spill or moving a plane.

Use [the family report](resource-coverage.md) to distinguish record and reader counts from live execution. A matching encoder establishes reconstruction. It takes a separate experiment to verify an edit.
