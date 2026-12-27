# Phase 0 findings

[Overview](../README.md) · [Reproduction](experiments.md) · [Inventory](inventory.md) · [Plan](../PLAN.md)

**Proceed to a small pilot after review.** WLA-DX can emit the correct image. Python already has useful checks for specific RS3 formats. Mesen can supply the execution context that a static pass lacks. The expensive part will be proving what each region means, including the parts no tested route visits.

## What the experiment establishes

The earlier rebuild was a useful lead. For this study a fresh temporary project used the Japanese file and an exported snapshot of the translation tools. It reconstructed the events through a JSON round trip and independently assembled the entry stubs. It did not depend on a saved experimental build.

| Check | Observed result | Limit |
| --- | --- | --- |
| Input | Header, revision, checksums and digests agree with the [fingerprint](../README.md#target-fingerprint) | Applies only to this dump |
| Python | 31 selected event tests passed. Extended extraction produced 89,126 VM operations and no held records. A separate reader bounded 256 sprite streams. | Event metadata is stronger than byte identity alone. The sprite check did not recompress assets. |
| WLA-DX | Literal comparison and SHA-256 matched. Symbols located the three stubs at C0:FF00, C0:FF07 and C0:FF0A. | Header, vectors and all other native code remained original slices. No source accepted into this project. |
| Mesen | Two rebuilt cold boots and one original boot produced identical selected first hits over 180 end-of-frame callbacks each. Reset entered at 00:FF00, left emulation mode and reached C0:0000. First native NMI stub hit at frame counter 59. | No IRQ stub hit, no controller route, no broad behavioral claim. Frame 59 is an observation, not a universal timing contract. |
| snes2asm | The default recursive path failed on a synthetic 4 MiB HiROM at a long jump to C0:0000. | Specific to the [tested revision and fixture](experiments.md#synthetic-snes2asm-test). No RS3-wide tool run. |

Two traps are visible even in this small trial. The linker placed reset at the conventional FastROM address while Mesen executed its bank-zero alias. Also, the final stub's automatic size symbol included subsequent raw bytes up to the end of the image. Symbol differences alone cannot measure function sizes. Use explicit end labels, a byte ledger and assembled spans.

## Public prior work

I searched GitHub repository names and descriptions and the public web in English and Japanese. Terms included `Romancing SaGa 3 disassembly`, `RS3 65816`, `romasaga3`, `ロマサガ3 逆アセンブル`, `ロマンシングサガ3 解析データ`, `3E70`, `構造体` and `バイナリ`. I could not verify a public project with a source build, instructions and a matching Japanese Rev 1 digest. This is a search result, not a claim of absence. Private, unindexed and lost work remains possible.

| Source | Practical use and confidence |
| --- | --- |
| [ゴルのリンク＆アーカイブ](https://kun22.net/rs3/rs3a.html) | Reports that 3E70's analysis and disassembly pages disappeared. Points to historical T. Kawanishi discussion logs. Evidence of earlier reverse engineering, with no reproducible build established. |
| [romancing @Wiki analysis index](https://w.atwiki.jp/romancing/pages/38.html), [tools](https://w.atwiki.jp/romancing/pages/10.html) and [structure definitions](https://w.atwiki.jp/romancing/pages/40.html) | Leads for character conversion, graphics and fixed-record schemas. Select the RS3 subsection, record the patch context and rederive each stride from the original. The font lead at file 2C0000 agrees with the sibling's BG3 trace. |
| [Battle message format](https://w.atwiki.jp/romancing/pages/43.html) | A particularly useful cross-check. The wiki describes a relative directory and a special message numbering convention. See the local validation below. |
| [Regional map objects](https://w.atwiki.jp/romancing/pages/130.html) | Describes 12-byte stock entries with display flags, location and event fields. Explicitly warns that RS3.12 changes offsets from region 07. Validate against the original map consumer before importing any labels. |
| [Sound format notes](https://w.atwiki.jp/romancing/pages/46.html) | Leads for distinguishing instrument selection, sequence data and driver responsibilities. No ROM ranges accepted from this page. |
| [GCGX strategy and analysis](https://gamecentergx.at-ninja.jp/rs3/) and [RS3 resource index](https://romancing-saga-3.blogspot.com/p/rs3-resources.html) | GCGX reports primarily testing SFC v1.1 and also covers other editions. Use mechanics and route descriptions to design tests. Confirm edition and code path before naming a routine. |
| [FF6 disassembly](https://github.com/everything8215/ff6) | Useful precedent for extracting assets locally and separating versions. Its documented Japanese fill difference illustrates why even unused RS3 bytes must be preserved. |

### A checked Japanese lead

At file `3D9800` the first 71 little-endian words form a nondecreasing directory. Entries 46–49 decimal are empty. The word at `3D9864` is `013C`. Relative to `3D9A00` this gives `3D9B3C`, matching the translation's `tools/azalea.py` guard. The wiki's special message 00 is directory index **50 decimal**, not slot zero of the entire table. Word 70 is `02AD`, so the last occupied byte under this interpretation is `3D9CAC`, also consistent with the Japanese notes. Compare `tools/battle_inventory.py:directory`. This verifies the arithmetic on Rev 1. It does not prove every proposed message-set field or that adjacent space is safe to reuse.

## Tool decisions

| Tool and evidence | Fit | Decision |
| --- | --- | --- |
| [WLA-DX](https://github.com/vhelin/wla-dx) and [assembler directives](https://wla-dx.readthedocs.io/en/latest/asmdiv.html) · tested locally | Fixed 64 KiB banks, explicit origins, `.BASE`, width directives, macros, RAM sections and symbol export. Installed assembler 10.7a and linker 5.22a passed. | Build authority. Pin both binaries and test syntax on that pair. Keep header bytes explicit and compare the unmodified linker output. |
| Python · tested locally | Deterministic interval validation, codecs, CLI orchestration, diff reporting and tests. The imported event reader already distinguishes byte-identical operations by context. | Use a small standard-library core. Keep generated suggestions outside reviewed source. Avoid importing the whole translation pipeline. |
| [Mesen 2](https://github.com/SourMesen/Mesen2) and [Lua API](https://github.com/SourMesen/Mesen2/blob/master/UI/Debugger/Documentation/LuaDocumentation.json) · tested locally | Headless callbacks exposed bank, PC, status, emulation mode, direct page and data bank. Route selection determines coverage. | Primary dynamic evidence. Retain compact observations and isolated replay recipes. An emulator is unnecessary for a routine matching link. |
| [snes2asm](https://github.com/nathancassano/snes2asm) · source review and synthetic test | Python, YAML, asset decoders, WLA project output and control-flow discovery are a close fit. The tested [mapper](https://github.com/nathancassano/snes2asm/blob/04023b0b589042b212f30c92ec7acf6e6bd010e4/snes2asm/cartridge.py#L101-L120) mishandles high banks. The [traversal](https://github.com/nathancassano/snes2asm/blob/04023b0b589042b212f30c92ec7acf6e6bd010e4/snes2asm/disassembler.py#L377-L449) marks one state per location and stops on revisits. | Keep optional. Retest after mapper changes, then stress conflicting M/X paths, PLP, indirect jumps and tables. A successful export still needs classification review. |
| [DiztinGUIsh](https://github.com/DizTools/DiztinGUIsh), [help](https://github.com/DizTools/DiztinGUIsh/blob/master/Diz.App.Winforms/dist/docs/HELP.md) and [trace workflow](https://github.com/DizTools/DiztinGUIsh/blob/master/TRACE%20CAPTURE%20INSTRUCTIONS.md) · documentation review | Interactive classification, flags, labels, comments, BSNES/BizHawk evidence and live capture are useful. The documented workflow centers on WinForms, BSNES tooling and Asar export. | Optional second opinion on a difficult region. No verified Mesen trace interchange or lossless WLA export in this study. Avoid requiring a GUI database or a second assembler. |
| [andlabs/65816disasm](https://github.com/andlabs/65816disasm) · documentation review | Scriptable Go analyzer with HighROM support and flow control hints. Its documentation calls out uncertain index widths. | Compare candidate boundaries on a small fixture. Verify map and width handling first. |
| [Ghidra SNES extension](https://github.com/joshleaves/ghidra-snes) · documentation review | HiROM loading, 65816 language, mirrors, WRAM and register labels can aid cross-reference and structure analysis. | Optional investigator's tool. Verify effective addresses and export small, reviewable facts. Keep the project build independent of a Ghidra workspace. |

Use the [WDC processor reference](https://www.westerndesigncenter.com/wdc/documentation/w65c816s.pdf) for instruction semantics and mode bits. Use the Super Famicom development wiki's [bus map](https://wiki.superfamicom.org/memory-mapping) and [header guide](https://wiki.superfamicom.org/writing-the-header) alongside actual cartridge checks. Separate CPU semantics from console-specific mapping and timing. Record provenance and review upstream licenses before incorporating any third-party code or definitions.
