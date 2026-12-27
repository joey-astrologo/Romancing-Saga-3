# Phase 1 · Matching build and startup evidence

[Commands](../DEVELOPMENT.md#build-and-analysis-commands) · [Plan](../PLAN.md) · [Progress](progress.md)

**Historical Phase 1 snapshot.** See [Phase 2](phase2.md) for the current build. The permanent WLA-DX build matches the original 4,194,304 bytes, SHA-256 `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897`. It needs only the original private input, Python and WLA-DX. Mesen is used for regression. No event codec, translation tools or English changes enter the link.

## Byte ownership

The [ledger](../analysis/ownership.json) names five reviewed sections. Three explicit opaque ranges expand to 65 bank-local sections. Together these account for 70 sections covering every byte exactly once. Numbers in the interval column are hexadecimal file offsets, end excluded.

| File interval | Owner | Bytes |
| --- | --- | ---: |
| `[000000,00FF00)` | Opaque portion of C0 | 65,280 |
| `[00FF00,00FF07)` | ResetEntry | 7 |
| `[00FF07,00FF0A)` | NativeNmi | 3 |
| `[00FF0A,00FF0D)` | NativeIrq | 3 |
| `[00FF0D,00FFB0)` | Opaque gap before extended header | 163 |
| `[00FFB0,00FFE0)` | CartridgeHeader | 48 |
| `[00FFE0,010000)` | CpuVectors | 32 |
| `[010000,400000)` | 63 opaque banks C1–FF | 4,128,768 |

Fixed sections give an independent size even when a missing byte would equal linker fill. The [audit](../tools/audit.py) checks every section's file position, bank, address and length. It also checks the five explicit end labels and reconstructs reviewed spans from WLA listings. The size inferred from the last symbol in a file is never used. Only the six reviewed instructions are recognized for code credit. Additional instruction forms require extending and testing the audit. Structured data credit is limited to the two validated header and vector layouts.

## Entry contracts

Canonical linker labels use C0. The CPU fetches the interrupt vectors through bank zero. Preserve both views. See [assembly](../src/code/entry.asm), [WRAM slots](../src/wram.asm) and [vectors](../src/data/vectors.asm).

| Entry | Trigger and assumptions | Effects and exit |
| --- | --- | --- |
| ResetEntry at 00:FF00 | Emulation reset vector at 00:FFFC. No caller-provided data. E=1. | SEI masks IRQ. CLC and XCE leave E=0 and carry set. M=X=1. JML transfers to C0:0000. No stack access or WRAM writes in the stub. No return. |
| NativeNmi at 00:FF07 | Native NMI vector at 00:FFEA. The CPU has already stacked the interrupt frame. Reads the 24-bit little-endian slot at 00:1300, mirrored at 7E:1300. | JML changes PBR:PC. No changes to data registers, flags or stack by the stub. Handler is responsible for the continuation. Observed transfer to FF:00B1. |
| NativeIrq at 00:FF0A | Native IRQ vector at 00:FFEE. Reads a distinct slot at 00:1303, mirrored at 7E:1303. | Same long indirect transfer semantics. The slot was written during boot. **No IRQ dispatch observed.** Runtime destination remains open. |

The slot names indicate how they are consumed. Nothing establishes that these six WRAM bytes retain the same values throughout the game. Mesen reports the following during the 180-frame test. The write callback's PC describes CPU state at the time of the write and may already point beyond the store instruction.

| Frame counter | Observed bus writes | CPU locations sampled |
| --- | --- | --- |
| 0 | Six zero writes to 7E:1300–1305 | C0:001C |
| 9 | Both low words receive 00B1, then both bank bytes receive FF via the bank-zero mirror | C0:0BF9, 0BFD, 0C05, 0C09 |
| 32 | Both slots receive the same values again | C0:0055, 0059, 0061, 0065 |
| 59–179 | 121 entries through 00:FF07. Both live pointers read FF:00B1 at each observation. The next watched execution is FF:00B1. | NMI and handler hooks, no IRQ stub hits |

## Validation and limits

Run `make regression` with the private input as described in the [development guide](../DEVELOPMENT.md). The suite covers the following.

- [Synthetic tests](../tests/test_phase1.py) check HiROM edge cases and exclusions, identity rejection, section ownership, symbols, progress credit, input hygiene and boot comparisons.
- [Isolated build tests](../tests/rebuild.py) use temporary directories with spaces in their names. Two independent cold builds and a warm relink produced identical ROMs, symbol files, JSON and Markdown reports. WLALINK includes a timestamp in listings, so per-run listing hashes in the manifest can vary.
- The input checks rejected a 512-byte header, truncation, double size, a revision-byte edit and a single changed byte before creating any build artifacts. The tests also rejected stale progress and rebuilt a damaged object.
- Changing the reset jump operand by one failed at `00FF04` (`C0:FF04`) under ResetEntry. Replacing SEI with a literal equivalent preserved the match and reduced CPU credit to 12 bytes. Removing the final FF still produced an identical ROM through linker fill. The section-size audit rejected it.
- [Paired boot tests](../tests/mesen/boot.lua) use separate temporary homes, no controller, no memory edits and no savestates. [Python checks](../tools/smoke.py) require the observed reset order, mode switch, 18 pointer writes, live pointers, 121 paired transfers and completion marker. The observer monitors selected addresses only. These boots do not establish what the handlers do, all possible targets, gameplay correctness or hardware timing.

**Cold-boot variability.** Exact trace comparison initially failed. Eight further boots of the original alone showed late variation in N, Z and C starting at frame 149. For every individual jump we still require identical full P, E, DBR and D at the NMI and handler callbacks. Between boots we mask only N/Z/C at those two callbacks from frame 149 onward. Five further original/rebuild pairs passed with 9–15 differing NMI status samples per pair. The raw observations remain in `build/original.tsv` and `build/rebuilt.tsv`. Their hashes and variation count are in `build/smoke.json`. Treat frame counters as expectations for this specific [tested Mesen build](experiments.md#local-environment).

**Local cost.** A representative macOS arm64 run with Python 3.9.6 took 0.024 s for verification, 0.024 s to stage and assemble, 0.015 s to link and 0.044 s to compare, audit and publish. Fresh Python invocations in isolated directories took about 0.14–0.15 s for a cold build and 0.12 s for a warm build. Each emulator run took about 0.7 s. These are observations, not time limits. Keep the fast match separate from execution checks.

## Phase 1 stop point

The original startup routine at C0:0000, handler at FF:00B1, event VM and remaining regions are still opaque. Future work should preserve original bus context and keep possible IRQ targets separate from observed transfers. Phase 2 subsequently covered the start of C0:0000 and two event blocks.
