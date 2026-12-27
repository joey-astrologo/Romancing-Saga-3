# Phase 2 · From reset to the first dialogue

[Run the pilot](../DEVELOPMENT.md#build-and-analysis-commands) · [Progress](progress.md) · [Plan](../PLAN.md)

**Result.** The independent traversal, hand-written WLA source listings and observed execution agree on 73 instruction starts in four bounded windows. The generated candidate reassembled to the same 134 bytes. The permanent build still matches all 4,194,304 bytes. Three sections contributed 127 new instruction bytes. The pilot includes the previously reviewed seven-byte reset entry and excludes both interrupt stubs.

| Execution window, end excluded | Starts | Bytes | Review evidence |
| --- | ---: | ---: | --- |
| 00:FF00–FF07 | 4 | 7 | [Reset entry](../src/code/entry.asm), reset vector and cold execution |
| C0:0000–0025 | 21 | 37 | [Startup](../src/code/startup.asm), CPU widths, DBR, D and clear loop |
| C0:1B4C–1B8F | 36 | 67 | [Event selection](../src/code/events.asm), two paths, store results and directory reads |
| C0:1BC6–1BDD | 12 | 23 | [Dispatch](../src/code/events.asm), two range tests and indexed transfer |

The startup search allows execution through C0:007F. It stops at the first call because there is no known return contract. The other windows bound reset, selection and dispatch. [The analyzer](../tools/pilot.py) takes the reset target from the vector and seeds two independently observed VM entry contexts. It does not infer the whole route to gameplay from reset. The [hand-written listings](../src/main.asm) supply an independent boundary reference after traversal.

## How to reproduce

After setting `ROM` and, if needed, `MESEN_BIN` per [Development](../DEVELOPMENT.md), run `make analyze`. Run `make regression` for a fresh paired capture, Phase 1 boot checks and all negative builds. The analyzer never writes reviewed source. The following files are local under `build/analysis/`.

| Output | Use |
| --- | --- |
| `report.json` | Per-run comparisons, six static stops, branch edges, contexts, instruction sizes, sample counts, dynamic targets and conflicts. Start here for disagreements. |
| `candidate.asm` | Regenerated WLA proposal. The tool assembles it separately in temporary storage, then checks each listed position, length and byte span. Only an accepted candidate is retained. |
| `original/` and `rebuilt/` | Each contains run.json with input, tool, script and artifact hashes, the text trace pilot.tsv, dialogue.png for visual review, and mesen.log. |

The [Lua observer](../tests/mesen/pilot.lua) starts from power-on with a fresh home and no save. It presses Start and A only. There are no state loads, memory writes, forced encounters or translated hooks. The timing adapts the Julian input schedule in the [translation inventory](inventory.md). The command makes no calls into that checkout. The observer takes a screenshot and exits at the end of the first pause frame. A 1,600-frame cap and process timeouts catch failed routes.

## What the code does

### InitializeWorkRam

Reset transfers to C0:0000. SEI, CLC and XCE leave the CPU native with IRQ masked. SEP selects an 8-bit accumulator and REP selects 16-bit indices. The immediate at C0:0007 is a **16-bit** load of the stack top `1F7F`. The load at C0:000B uses an **8-bit** immediate for bank `7E`. PHA/PLB installs DBR. PHX/PLD sets D to zero. The temporary pushes balance before the clear.

At C0:0014 REP makes A 16-bit. STZ writes a word to DBR:0000 indexed by X. Two increments and BNE repeat until X wraps. Mesen counted 32,768 passes, with X at 0000, 0002 and FFFE in the retained iterations. The complete 64 KiB of bank 7E is covered by the loop arithmetic. No claim is made about bank 7F. SEP restores 8-bit A before JSR C0:0B98. Startup changes S, X, A, P, E, D, DBR and WRAM. The callee and continuation are still opaque.

### SelectEventRange

Both observed calls have native mode, 16-bit indices, decimal mode clear, D=0000 and DBR=7E. See [WRAM definitions](../src/wram.asm). The selector copies the 16-bit request at direct-page offset 8D to 7E:D51B. The high six bits select the directory bank relative to FA. The low ten bits select a cumulative end word. The 24-bit directory pointer at 90 points to bank offset zero. The first body starts at 0800, after 1,024 two-byte ends. There is no range check here.

| Request | Observed predecessor | Actual table reads | Live cursor and exclusive end |
| --- | --- | --- | --- |
| 800 | C0:1B48, the JSL before the selector | FC:0000–0001 | FC:0800–08EF |
| 846 | C0:1B46, BRA into the selector | FC:008A–008D | FC:1399–1564 |

For slot zero the code sets Y to FFFE. Two increments wrap to zero and avoid reading a previous word. For slot 46 hex, the prior and current ends are 0B99 and 0D64. Adding 0800 yields a **459-byte** interval. Mesen observed those reads and the resulting active flag, event ID, cursor bank and both bounds. The selector modifies A, Y, flags and direct-page state, leaves X unchanged, and exits through RTS with A8=1 and Y equal to twice the slot. It makes no local stack pushes. The probes establish those predecessors, not every possible caller.

The gate on the next frame reached C0:1B93, 1B95, 1B98, 1B9B, 1BB6, 1BB8 and 1BBA with the same live event bounds. The first fetch at C0:1BC6 read FC:1399. Those seven intervening starts remain observations only. This is a transition via shared state, not a direct call from the selector to the interpreter.

### DispatchEventByte

The VM enters with A8, X16, D=0000 and a 24-bit cursor at 78. The handler dispatch reads a byte through that cursor. Below 20 hex it branches to C0:1BDD. At 50 or above it branches to C0:1C29. The middle class doubles the byte minus 20 hex, stores the low byte at 8D and clears 8E. Loading X from the pair produces an even index from 00 to 5E. JMP (3AD6,X) reads a little-endian word in program bank C0. The indexed path changes A, X, flags and scratch bytes 8D–8E. Y and the stack are untouched by this block. All exits transfer control elsewhere.

Of 57 VM fetches through the first pause, 15 took the lower branch, 11 took the upper branch and 31 jumped through the table. [Validation](../tools/route.py) checks each sampled script address and byte, computed X, both actual table reads and the next watched handler entry. Twelve slots led to eleven distinct targets. Entries 22 and 23 share C0:1C50.

| Cursor | Byte | X | Word address | Observed target |
| --- | --- | --- | --- | --- |
| FC:1399 | 33 | 0026 | C0:3AFC | C0:2F5F |
| FC:1430 | 22 | 0004 | C0:3ADA | C0:1C50 |
| FC:1440 | 2C | 0018 | C0:3AEE | C0:26C9 |

The game read all 17 bytes from FC:1430 through FC:1440. Both captured screens showed Julian's first dialogue. The observer registers candidate handler addresses before collecting reads. Only transfers with live reads and execution get credit. The remaining 36 slots, destinations beyond the sampled entries, event bytes and table data stay opaque. No editable event records are claimed.

## Accuracy, review effort and limits

- **Static comparison.** Zero extra starts against the reviewed listings, zero missed reviewed or observed starts, zero differing instruction lengths and zero incompatible observed states within the windows. Each run sampled 95 distinct execution addresses overall. The other 22 are two predecessors, seven gate PCs, two outer exits and eleven handler targets outside the scoring windows. No whole-ROM accuracy estimate follows from this targeted sample.
- **Review effort.** One primary agent reviewed 69 new instructions across three blocks, four conditional branches, two selector cases, twelve live table slots and six static stops. The manual work concentrated on stack-derived DBR/D, slot-zero wrap, scratch reuse and separating delayed dispatch from selection. One timing disagreement required a second endpoint design. Setup, debugging and review were interleaved, so there is no reliable routines-per-hour estimate.
- **Timing variation.** A fixed 1,320-frame cutoff yielded either 57 or 62 fetches. A one-frame shift changed whether the controller advanced past the pause. The accepted test stops at the pause itself. It compares the ordered watched execution, register samples and reads while retaining raw frame numbers separately. The pause appeared on counters 1288 and 1289. Screenshot hashes can vary across boots. Screens are for inspection. The test does not require identical pixels.
- **Diagnostics.** The tested Mesen build reported uninitialized reads in bank 7F on both original and rebuilt cartridges. Logs are retained. No RAM initialization workaround was applied, and no cause for the timing variation is inferred.
- **Cost.** On this Mac each cold capture took about 4.4 seconds and produced a 33,072-byte trace. The two traces totaled 66,144 bytes. A cached analysis including the match took about 0.3 seconds. Full traces of all 32,768 loop iterations are unnecessary. The observer stores three iterations and a count. Sample counts represent recorded callbacks, not global execution frequencies.
- **Unresolved edges.** The JSR target C0:0B98 and return state at C0:0025, the caller-dependent RTS at C0:1B8E, the indexed transfer at C0:1BDA and the exits at C0:1BDD and C0:1C29 account for the six static stops. The Phase 1 IRQ observation gap remains open.

[The traversal](../tools/flow.py) supports 50 opcodes in this pilot. It follows branch and jump targets using the original program bank, tracks E/M/X and carry, and stops at unknown widths or missing opcodes. PLB and PLD invalidate bank and direct-page knowledge. Their actual results come from traces and manual review. The worklist retains separate incoming states. Overlaps, conflicting widths and code/data disagreements block emission and trigger a fresh traversal without the disputed paths. [Synthetic tests](../tests/test_flow.py) exercise these cases, including conflicts across bus aliases. No real ambiguity was silently resolved to make the match pass.

**Phase boundary.** The analysis pilot ends here. Keep the 36 unobserved slots open. The subsequent [data pilot](phase3.md) reuses the route and adds a first-line mask to the local capture files.
