# Memory and register guide

See [English memory use](english.md#source-and-memory-contracts) for ExHiROM aliasing, live text buffers, register widths and save hazards.

All addresses and bit masks here are hexadecimal. Strides and counts in [the machine-readable map](../analysis/memory.json) are decimal. Each field lists its byte offset, width, storage type and interpretation. `count` repeats the structure at `stride` bytes. Unlisted bytes remain outside the field claims. For example, the event stack stores a three-byte cursor followed by an exclusive word limit, but its allocation alone cannot prove the safe recursion depth.

## Find an access

Run `make memory-review` after [setup](../DEVELOPMENT.md). Start with [the aliases](../src/wram.asm) or [register definitions](../src/hardware.asm). Inspect `build/phase6/memory.json` with the following command.

```sh
python3 - <<'PY'
import json
from pathlib import Path
m = json.loads(Path("build/phase6/memory.json").read_text())
key = "wC1TrackControl"
print(m["fields"][key], m["aliases"][key]["roles"])
for pc in m["aliases"][key]["uses"][:4]:
    print(pc, m["sites"][pc])
PY
```

The symbol has an unindexed base at 7E:ADA0. A word write there can set both control and attributes. A byte read may test only activation. At a use, follow `module` and `line` and look up the containing section in [the routine graph](routines.md). `reference` includes address constants and vectors. An indirect access records the location and width of **pointer storage**. The operation refers to the target, so a write through the pointer need not change the pointer. Sample locations and widths are separate sets over captured pre-instruction registers. They do not prove a particular pair, all possible indices or that the instruction completed. Block moves are indexed separately in the resource references. Unobserved sites retain their source context.

## Direct page and data bank

`direct` lists the sampled native PCs at each D. `changes` lists the stack, bank and direct-page instructions and contexts, including unsampled ones. TCD installs the full A value. PLD takes two bytes from the current stack, which may hold a saved register or a constructed argument. MVN and MVP change DBR to the destination bank. Bank-zero offsets below 2000 alias the low 8 KiB of 7E. Absolute instructions with DBR=7E can address WRAM even at 2100. Direct-page instructions always start in bank zero.

| D | Context verified in the samples | Caution |
| --- | --- | --- |
| 0000 | Startup, event service, field and presentation | Offset 8D is both initial sprite countdown and event argument. Cursor 78 includes bank at 7A. |
| 0300, 0400 | Army service, glyph rasterizer | Squadron and troop accesses can use DBR=7F while arithmetic scratch remains in 7E. |
| 0600 | Menu, atlas, hero selection and slots | The roster copier and slot service share pointer storage. Preserve the outer state before nested use. |
| 0900 | Battle logic | The RNG index is a word at +14. Do not conflate it with a field clock or encounter selector. |
| 0A00 | Trade tasks | C4:41E4 installs this page for the counted wait by inspection. That TCD site lacks a sample. |
| 1000, 1200 | Backdrop runs and shared decompression | Different workspace from a caller's default D. Check the bank of each indirect source. |
| 1C00 | CPU-side APU driver | Offset 00 shares storage with cpuMailbox and wSoundCommand. |
| 2100, 4200, 4300 | [Trade display and DMA](../src/code/trade_devices.asm) | Hardware pages. [Dashboard](../src/code/trade_dashboard.asm) sets the PPU and channels 0 and 2 through direct offsets before restoring 0A00. |

## Lifetimes and saving

* A live party uses six 128-byte records at 7E:F000. HP, LP, WP and JP each have a current and a maximum field. The [member model](../tools/members.py) explains the progress increase, the retained gaps, the 48-byte reserve stride and which parts of a compact member survive. A slot stores only 41 bytes per member. Template restoration and reserve growth are different operations.
* The [shared runs](../tools/persistence.py) begin at slot offset F8. `persistent` lists the slot offsets and nibble selection for each covered WRAM byte. Two ranges compress pairs. F30D is left live. FA49..FA5B occurs twice. A later write may shadow an earlier restored value. A shared-run entry identifies storage, not a guarantee that a later initializer leaves it intact.
* The three 0AAA-byte slots follow two metadata bytes in the 30:6000 aperture. 7E:43DE is a staging area, also used for a shorter preview and reused in unrelated services. The [slot codec](../src/code/save_codec.asm) writes bytes beginning at +2. Do not overwrite the last five bytes without understanding how the checksum incorporates them.
* The [actor packer](../src/code/field_snapshot.asm) maps 32 live 40-byte hex records at D99A to 18-byte hex records at FB00. Task 3B reads packed X and Y from the previous slot. With slot zero the pair comes from FAED and FAEE. The [isolated paired test](../tools/review/snapshots.py) checks both cases with synthetic inputs. FE suppresses the active marker but the rest of that row is still written. Already inactive rows preserve stale payload. FB16 receives the run lock then clears during restore. The timer loop expects a nonzero interval.
* 7E:AD00..AF1F holds field OAM. Combat tracks start at AD9E, overlapping 386 bytes. At 3D86 the hero star clock gives way to a specialty row, and bag pages use that address later. `overlaps` describes only pairs in the checked structures. Other equal-address names are leads, including biased array bases such as FA76 for one-based relation indices.

## Video and sound

`registers` indexes observed processor operands touching each port, including the high byte of a word. These are CPU-side samples. DMA writes through B-bus ports require separate evidence such as the [interrupt suite](../tools/interrupts.py).

* VRAM uses 2115 for the increment mode, 2116/17 for the **word** address and 2118/19 for the low and high lanes. Multiply a word destination by two before indexing a raw byte capture. Planar uploads, tile maps and the mode 7 mixed lanes depend on that distinction. CGRAM selects a color at 2121 and receives a low and high byte at 2122. RGB components occupy bits 0..4, 5..9 and 10..14. OAM uses 2102/03 and 2104. The field service starts channel 6 with 0220 bytes including 20 high-table bytes.
* Channel c has base 4300 + 10 × c. Offset 0 selects transfer pattern and control, 1 the low B-bus register number, 2..4 the A-bus address. 5..6 hold DMA length or indirect HDMA address. 7 holds the indirect bank. 420B starts channels immediately and 420C arms HDMA. Shadow masks are not writes to those registers. The field word-scroll initializer builds two indirect runs at C825 referencing 224 words at C425. Channel 3 in the legend uses indirect mode 42 and a different table at D780. Respect the active scene's ownership.
* ARAM is a different address space. In the [driver](../src/spc/driver.asm) page zero holds masks, pointers and hardware. Page one is temporarily selected for voice counters. Program and table spans start at 0200. DSP DIR=20 selects start and loop pairs at 2000. Transfer entries at 3100 have four-byte stride. The [scheduler](../src/spc/scheduler.asm) enables timers zero and one with targets 27 and 80. F4..F7 communicate with the CPU ports at 2140..2143. Readback and outgoing latches have separate direction.
* F2 selects the DSP address, F3 exchanges data. Voice stride is 10. Offsets 04..07 select sample number, envelope and gain. Global 4C/5C key voices on/off. 2D, 3D and 4D select pitch modulation, noise and echo. 6C bit 5 inhibits echo writes. 7D sets delay in 0800-byte units and 6D selects the initial page. [Delay changes](../src/spc/state.asm) mute echo, save the old delay and reposition the area below F100 before re-enabling writes. This documents driver interfaces only. Keep all audio assets private.
