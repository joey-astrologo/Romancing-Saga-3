# Phase 8C1 · Cartridge and performance evidence

[Decision and reproduction](phase8c1.md) · [Bank accounting](phase8c1-banks.md) · [Save assessment](phase8-inheritance.md)

**Recommend an 8 MiB FastROM ExHiROM image with a separate 32 KiB battery-backed save for the next experiment.** Use the ordinary board decoder, no coprocessor. Every tested core supported the additional pages with an appropriate map. The old automatic bsnes2014 layout remains incompatible with the actual translation. No real cartridge has been qualified.

## Board contract

* Keep map mode 35, type 02 (ROM, RAM and battery), ROM exponent 0D and NTSC region. The SRAM exponent at file 00:FFD8 and 40:FFD8 changes from 03 to 05 in test copies. 04 tests the intermediate size. The units are KiB, so `1024 << 5` is 32,768 bytes. Preserve reset at 00:FF00, regenerate both checksum/complement pairs at FFDC–FFDF after changes and require the same 16-bit image sum. See [header fields](https://sneslab.net/wiki/SNES_ROM_Header) and the [sd2snes loader](https://github.com/mrehkopf/sd2snes/blob/master/src/smc.c#L246-L313).
* [ExHiROM](https://snes.nesdev.org/wiki/ExHiROM) uses C0–FF for the primary 4 MiB with upper halves also at 80–BF. 40–7D expose expansion banks. 00–3F expose expansion upper halves. WRAM at 7E and 7F hides 64 KiB of file data. Never decode I/O holes as ROM. Keep 70–7D full on a compatible implementation.
* In 20–3F and A0–BF, 6000–7FFF is an 8 KiB aperture. Expected offset is `((bank & (pages - 1)) << 13) | (address & 0x1FFF)`. The tested page counts are 1, 2 and 4. Use 30–33 as canonical addresses. The high bank bit and bank bits above the page index mirror the selected page. Do not cross 7FFF with one transfer. Consecutive banks are separated by other bus regions.

| Bank example | 8 KiB | 16 KiB | 32 KiB physical file range |
| --- | --- | --- | --- |
| 30, 34, 20, B0 | 0 | 0 | 0000–1FFF |
| 31, 35, 21, B1 | 0 | 1 | 2000–3FFF |
| 32, 36, 22, B2 | 0 | 0 | 4000–5FFF |
| 33, 37, 23, B3 | 0 | 1 | 6000–7FFF |

For the tested bsnes2014 boards use the [Phase 7 BML template](../english/replay.py) with `ram name=save.ram size=0x8000`. Keep `map id=ram address=20-3f,a0-bf:6000-7fff mask=0xe000` and both full ROM windows. The mask removes the unused address bits so increasing the backing size exposes the bank index. Keep the file and metadata paths consistent. Never reuse a launch directory or basename from a production game.

## What the tests prove

The [WLA harness](../research/c1/native.py), [page program](../research/c1/pages.py), [libretro worker](../research/c1/worker.py) and [Mesen adapter](../research/c1/pages.lua) use temporary homes and only generated seeds. The code runs in a resealed disposable English copy with all three candidates perturbed. It replaces reset with an isolated jump, blanks the display and disables gameplay. It has no save codec. Each size runs the following sequence in fresh processes.

1. Start with nonuniform synthetic data. Native MVN reads all four windows, then writes four different 8,192-byte sequences selected by address. A narrow board must wrap exactly every one or two pages. Compare complete backing stores, including the last byte. Read all four logical pages via 20–23 and B0–B3 and both boundary words at all 64 ports. This distinguishes size from decoding.
2. Reset and repeat. Export a file, start a fresh process, change only bank 32, and compare the three preserved pages on the full board. Reset again. Reopen in a third process with SRAM writes disabled and require exact contents. Compare the pre-write copy with the prior file where WRAM is observable.
3. In each memory-handle run, also read 3,968 words at 1 KiB spacing in 40–7D. A separate program copies **every byte** of the three windows into WRAM. File-only runs use a separate report cartridge with a reset counter, the sampled words and per-window mismatch counts obtained against comparison copies in the primary ROM. The report has its own empty synthetic seed. File-only coverage lacks independent WRAM and individual alias snapshots.
4. In the negative experiment a real Accuracy loader accepted a 32 KiB header and an explicit 8 KiB board. Only the final logical page survived the four writes. The pre-write alias check rejected this configuration. Detection in the lab is destructive to the synthetic test media. A future game must never perform such probing against a player file.

The adapters exercise either libretro memory exported by a controlled frontend, core file I/O, or a test-runner bridge. A reset reuses one initialized core. A cold test closes it and starts a new process with the resulting bytes. These are orderly persistence checks. They cannot establish battery retention, power-loss safety, concurrent host writes or flash firmware flush guarantees.

### Compatibility observed

All 36 size and loader combinations used 8, 16 and 32 KiB. Each produced the expected size and contents. SHA-256 prefixes identify the actual binaries. The full hashes stay in the local receipts.

| Tested implementation | Save path | ROM words wrong out of 3,968 at each size | Entire 71,424-byte trial |
| --- | --- | ---: | --- |
| Mesen `ce4446a92096` | test runner, exact backing size, Lua bridge to a temporary file | 0 | pass |
| Snes9x 1.63 af870e0 `f8176c8eb3df` | libretro memory, temporary frontend file | 0 | pass |
| bsnes 115 `5d5ceff4a22e` | core-owned `game.srm` | 0 | pass |
| bsnes2014 v094 3c1394e Accuracy `24feb732d575`, Balanced `aa616241ead0` and Performance `48ea3358a3ca`, automatic | libretro memory | **448 each** | pass in isolation, incompatible for gameplay |
| Same three, explicit metadata | libretro memory | 0 each | pass |
| Same three, direct BML load | core-owned `save.ram` | 0 each | pass |

The 2014 automatic failures are exactly the 32 low-half samples per bank in 70–7D at every size. This is a 458,752-byte region with 448 sampled failures, not a count of every wrong byte. The [Phase 7 failure](phase7.md) already affected 74:7010 and could crash the opening. A passing 4D trial does nothing to fix those dependencies. Require metadata or BML for these builds. bsnes 115 returns zero WRAM and SRAM handles in this setup. Its [libretro adapter](https://github.com/libretro/bsnes/blob/master/bsnes/target-libretro/libretro.cpp#L718-L739) saves on unload. Using actual file results avoids mistaking unsupported handles for absent memory.

[Additional gameplay control](../research/c1/play.py) uses an unmodified reset path, the 32 KiB header, a blank first page and synthetic high pages. Mesen, Snes9x, bsnes 115 and Accuracy with metadata ran the same 10,180-frame Katarina controller route, with and without the combined substitution. All eight runs produced identical complete 32 KiB results, cursor 2, three independently checked stock slots and the original 24,576 guard bytes. This establishes stock writes on the larger board. It cannot validate a future transaction. No claim for every frontend or core version. ares was available as an interactive app without a verified isolated headless capture path here.

### Physical evidence and remaining tests

* **Retail precedent.** [SHVC-LJ3M-01](https://snescentral.com/pcbboards.php?chip=SHVC-LJ3M-01) and [mode 25](https://sneslab.net/wiki/Map_Mode_25) establish an ordinary ExHiROM family. The [48 Mbit Tales of Phantasia board](https://snescentral.com/article.php?id=1020) is precedent for the mapping. The specific 64 Mbit ROM plus 256 Kbit save combination still requires its own decoder and retention tests.
* **Documented flash support.** [FXPAK Pro](https://krikzz.com/our-products/cartridges/fxpak-pro.html) and [sd2snes](https://sd2snes.de/blog/features) list capacity above 64 Mbit and automatic SRAM saving. The [firmware](https://github.com/mrehkopf/sd2snes/blob/master/src/smc.c) has an ExHiROM mapping case and computes save size from the header. Its [change history](https://github.com/mrehkopf/sd2snes/blob/master/CHANGELOG) records a fix for HiROM SRAM larger than 8 KiB. This is encouraging, with no verified firmware, FPGA revision, SD card or console for this exact configuration.
* **Ordinary hardware hypothesis.** A ROM fast enough for the existing FastROM accesses and 32 KiB of battery-backed parallel RAM with two page-select lines can implement this mapping. The console bus supplies those bank bits. A board that ties the extra address lines low would alias. Header changes alone cannot add RAM or change physical wiring. Avoid hardware-specific hooks and extra processors.
* **Qualification still required.** Record console, board, firmware, settings and card. Use a unique throwaway title and directory, hooks and cheats off. Display or export actual probe results, check each page and the lower 70–7D words, perform multiple reset, clean shutdown and cold reload cycles, then compare the 32,768-byte file on a host. Follow the [sd2snes FAQ](https://sd2snes.de/blog/faq) guidance to allow at least 2–3 seconds after an in-game save and wait for write activity to finish. Verify behavior on each firmware. A delayed SD snapshot can lose a completed in-RAM transaction. Plan independent recovery testing on expendable media before claiming power-loss tolerance.

## CPU placement and execution

The [native timing test](../research/c1/timing.py) samples Mesen master clocks at the caller immediately before JSL and after RTL. All stubs execute a bank-local additive pass over 32 words. They save P, DBR, D, A, X, Y, set DBR from PBR, change direct page and restore all caller state including stack depth. The caller is in C0 and the body and data move together. The C2 location is a disposable reference.

| Target | MEMSEL 0 | MEMSEL 1 |
| --- | ---: | ---: |
| C2:1400 | 5,086 | 4,182 |
| 40:3000 | 5,126 | 5,118 |
| 44:1000 | 5,126 | 5,118 |
| 4D:1400 | 5,126 | 5,118 |

[SNES timing](https://snes.nesdev.org/wiki/Timing) distinguishes six-clock fast accesses from eight-clock slow accesses. The low expansion windows remain slow. With FastROM enabled this particular call cost about 22% more in 4D. The totals include transfer, save/restore and scanline refresh alignment. They do not predict every instruction mix. A long call changes PBR, leaving DBR alone. Use explicit long addresses for system registers and WRAM while DBR is local. Preserve width flags and direct page. A local JSR cannot cross banks.

The 512-pass 4D loop took 2,305,268 master clocks, with six native NMIs while DBR was 4D and D was 0600. S moved from 1FFF to 1FF2 inside the callee, including the three-byte long return. At ISR entry it was 1FEE. The test ISR saved three more bytes, for 20 bytes maximal explicit use including the hardware frame. The sum, interrupted registers, caller flags and S checked out. This custom ISR proves a calling pattern only. Repeat with the actual interrupt dispatch, real stack high-water marks, IRQ and caller liveness before integrating. Avoid long interrupt masking, shared direct-page aliases and running a full save scan in NMI.

At 224 visible NTSC lines, the gross 37-line window is roughly 50,468 master clocks. Subtract about 1,480 for refresh. [DMA](https://snes.nesdev.org/wiki/Timing) costs eight clocks per byte plus channel and setup overhead, even with FastROM. About 6,123 bytes is an optimistic ceiling before CPU work, other transfers, HDMA conflicts and scheduling. The [8.1 observations](phase8-resources.md) peaked at 3,072 bytes on each of three routes. The difference is not reserved headroom. Keep validation and initialization in the main loop, split long work at tested boundaries and prefer no new recurring transfers.

No globally safe WRAM was established. Keep a provisional 256–512 byte transient target. Prove the lifetime of each byte before reusing 7E:43DE staging, 7E:F000 live data or any decompression workspace. Stream records rather than buffering two additional pages. The test program's WRAM contents and stack placement confer no in-game ownership.
