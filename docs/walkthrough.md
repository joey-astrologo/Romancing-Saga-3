# First build and first change

For the other build target, follow the [English setup and first private edits](english.md). The examples below use Japanese v1.1.

Start in the project root. [The target](../README.md#target-fingerprint) is a headerless Japanese Rev 1 cartridge. All generated game data belongs in the ignored `build/` directory. The assembler, Python code and tests do not need a checkout of another game or translation.

## Install and verify

1. Install Python 3.9 or newer, Make and Git. The measured interpreters are 3.9.6 and 3.11.15. Run `make ci` before setting any game paths. This runs the synthetic tests, file guard, examples and assembly review with the Python standard library. The Git check also reads staged versions when present.
2. Put WLA-DX `wla-65816` and `wla-spc700` 10.7a and `wlalink` 5.22a on PATH. To build the measured revision from local source, follow [the CMake example](phase6.md#independent-toolchain), then run `export PATH="$REVIEW_BIN:$PATH"`. An executable for the wrong architecture or an older assembler can fail even with the right name.
3. Set `ROM` to your private file outside `build/`. In this workspace the [sibling example](../DEVELOPMENT.md#private-inputs) reads only that file. The example below assumes a private copy in `roms/`. The file extension is immaterial.

```sh
export ROM="$PWD/roms/jp-rev1.sfc"
make verify
make match
cmp "$ROM" build/rs3.sfc
make progress
```

`verify` checks size, internal fields, checksum, SHA-256 and tool banners. Stop if it rejects the input. `match` links and compares all four MiB and reconciles the listings and section sizes. A silent `cmp` means equality. `progress` rechecks recorded artifacts without the cartridge. For a clean comparison use `make clean-review`. It builds in temporary storage. No deletion of an existing project or its private caches is necessary.

For live checks, install Mesen 2 with Lua and testrunner support. Set `MESEN_BIN` to the executable itself if outside the default location in [Development](../DEVELOPMENT.md#build-and-analysis-commands). Give cold captures time to finish. Run `make regression repack accounting` serially. A second independent SNES core is required only by the [extended checks](phase6.md#6k--independent-core-checks).

## Follow a routine and variable

```sh
grep ' ReadActionParameters$' build/rs3.sym
grep -n 'battlePower' src/code/battle_cost.asm
grep -n 'wMemberLevel30' src/wram.asm src/code/member_template.asm
```

The [battle reader](../src/code/battle_cost.asm) begins at C2:B77B. File position 02B77B is the canonical address minus C00000. Look up the same PC in `build/code/battle_cost.lst` and match its opcode and label. The caller supplies a long pointer at the direct-page offset `battleData`. The first two reads select accuracy and power. Do not assume a direct-page symbol alone identifies a global address. Run `make routine-review` after regression. Look up the section under `sections` in `build/phase6/routines.json` to see calls and return paths. Follow [this worked example](routines.md#from-a-caller-to-a-contract) for a dispatch table.

For an indexed WRAM example use `make memory-review`. Find `aliases.wMemberLevel30` in `build/phase6/memory.json`. It points to 7E:F030 with sites FF:6B8D, C5:EC20 and C5:EC26. The first is an indexed store in [InitializeMemberTraits](../src/code/member_template.asm). A search for this alias misses C5:9664, which uses **another base plus X**. [The controller test](../tests/mesen/specialty.lua) watches the effective address instead. It proves the later correction on Julian's route. Look for alternate bases and lifetimes in [the memory guide](memory.md) before renaming fields.

## Trace an attack into the engine

```sh
make inspect FAMILY=PlayerAttacks
make repack
make schema-review
```

Open `families.PlayerAttacks` in `build/phase6/schemas.json`. The [directory](../tools/resources/skills.py) starts at FE:0F00. The [record](../tools/resources/actions.py) has 14 bytes, unlike the 16-byte enemy form. Record 0001 therefore starts at FE:0F0E and its power byte is FE:0F0F. Locate the current export using the directory printed by `make repack`. Read key `0001` in `PlayerAttacks.json`. Older export directories remain available, so don't select one by alphabetical order.

Run `python3 -B -m tools.review.workshop --id PlayerAttacks/0001 --value 4`. The reader should report the new power while neighboring parameters survive. [The editing guide](editing.md#change-one-value) explains how to keep the private image and reverse it. For a variable-length counterexample use [the two-label move](editing.md#resize-without-growing-the-pool). Never edit exports in place or use an experimental result as `ROM`.

## Add a regression

This synthetic example sets the high and low nibbles differently to detect a swapped field. `make docs-check` runs it. Adapt it to a new case in a `unittest.TestCase` method under `tests/test_*.py`. Check both the interpreted values and the encoded bytes. Add an invalid value to ensure the writer rejects a spill.

```pycon
>>> from tools.resources.actions import action
>>> from tools.resources.packing import Reader
>>> from tools.resources.records import decode, encode
>>> sample = bytes([0, 4, 0x32]) + bytes(11)
>>> fields = decode(action, Reader(sample))
>>> fields["power"], fields["scale"], fields["attempts"]
(4, 2, 3)
>>> encode(action, fields) == sample
True
>>> try:
...     encode(action, dict(fields, scale=16))
... except ValueError:
...     print("rejected")
rejected

```

Run `python3 -B -m unittest discover -s tests -p test_battle_parameters.py` for an existing small example, then `make ci`. Put actual Japanese expectations in `tests/events/` and use `make test-data`. For a live regression start with [the route harness](../tools/routes.py), record the input provenance, require the first discriminating state as well as the final output and compare both cartridges. Touching a Lua recipe invalidates its cached observations. Run the full suite before updating published measurements.
