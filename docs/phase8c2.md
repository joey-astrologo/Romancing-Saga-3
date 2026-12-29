# Phase 8C2 · Save transaction proof

[Plan](../PLAN.md) · [8C1 allocation](phase8c1.md) · [Board tests](phase8c1-board.md) · [Carry proposal](phase8-inheritance.md) · [Roadmap](phase8-roadmap.md)

**Result — the separate 32 KiB design passed the isolated tests.** A prepared child can occupy an empty slot without touching its donor. A save or rollback can replace the older page while the current generation remains readable until the new commit. The important tradeoffs are recovery policy and time. One damaged copy freezes all writes in this experiment. A six-page scan took up to about 609 ms and a full transaction took up to about 933 ms on the measured Mesen setup.

Keep the 32 KiB option for discussion. [Decisions for 8D](#decisions-for-8d) include whether to accept that recovery policy and how to schedule save work. **8D has not started.** There is no Enhanced build, game hook, transfer of player progress or personal save input. Every emulator run uses disposable copies or generated inputs.

## What passed

| Experiment | Evidence | Scope |
| --- | --- | --- |
| [Host sweep](../research/c2/proof.py) | 35 accepted transactions × 4,098 byte prefixes = **143,430** fresh selections | All 4,097 stores and the no-write boundary. Compare the full backing buffer with a separate prefix implementation. Check every non-target byte and the prior or new selection. |
| [Native comparison](../research/c2/native.py) | **150** Snes9x boots and resets, 35 accepted, **115 refused** | Compare all three selected rows and origins, readable fallback, write inhibition, locks when writable, result and full SRAM. Reset reissues the original request. No stale second advance. |
| [Mesen trace](../research/c2/trace.py) | **562** boots with reset and an independent read | 150 ordinary completions, 35 × 11 = **385** stops, 3 × 9 = **27** fault injections. Match every SRAM byte address and value in order, including zero stores on refusal. |
| [Cross-loader exchange](../research/c2/exchange.py) | **81** cold producer/consumer pairs and **198** per-loader controls | Nine writers create distinct linked children at generation zero via wrap. Every reader, including the same implementation in a new process, must recognize the generated key and roll back. |
| [Stock controls](../research/c2/compatibility.py) | 16 generated saves, 20 occupied records | Eight openings each on Japanese Rev 1 and English. Verify the stock reader, deny import, recheck source bytes. |
| [ROM-free suite](../research/c2/test_c2.py) | 15 tests | Layout, envelope, negative controls, generation, links, reset boundaries, trace checks and import policy. |

The [fixtures](../research/c2/fixtures.py) include all six distinct donor/destination pairs, the three self-targets, occupied destinations, a full board, three linked slots with further saves, stale requests and protected rollbacks. The host also crosses all eight old and eight new leader IDs with every legal slot pair (384). Those are identity and storage tests. No game event runs during the transaction and no inheritance rules are inferred from the synthetic bodies.

## Experimental layout

Use exactly 32,768 bytes on the [verified mapping](phase8c1-board.md). The earlier 8 KiB and 16 KiB controls alias upper banks. The host adapter refuses a wrong size before launching the test. A native cartridge alone cannot determine the actual board from the header. No destructive size test is safe on a player's file.

| Physical extent, inclusive | CPU address | Treatment |
| --- | --- | --- |
| `0000–1FFF` | `30:6000–7FFF` | Protected canary, opaque to the native reader and writer |
| `2000–3FFF` | `31:6000–7FFF` | Logical slot 0, pages A and B |
| `4000–5FFF` | `32:6000–7FFF` | Logical slot 1, pages A and B |
| `6000–7FFF` | `33:6000–7FFF` | Logical slot 2, pages A and B |

A starts at `6000` and B at `7000` within each slot bank. Page size is 4,096 bytes. All multi-byte fields are little endian. Fixed offsets keep damaged lengths out of pointer arithmetic. The [host model](../research/c2/model.py) and the [65816 validator](../research/c2/validate.asm) implement these checks separately.

| Offset (hex) | Bytes | Meaning |
| --- | ---: | --- |
| `000–007` | 8 | ASCII `RSX2`, schema 1, feature byte 1, logical slot 0–2, origin kind 0 or 1 |
| `008–00B` | 4 | Generation modulo 65,536 and its ones' complement |
| `00C–013` | 8 | Header, stock, profile and extension lengths, fixed at 58, 2,730, 1,056 and 246 |
| `014–01B` | 8 | Donor slot or `FF`, profile count 33, donor generation and CRC32. Roots must have zero generation and CRC in this reference. |
| `01C–039` | 30 | Reserved zeroes, checked on read |
| `03A–AE3` | 2,730 | Slot-seeded stock checksum followed by the packed record |
| `AE4–F03` | 1,056 | 33 records of 32 bytes in canonical ID order |
| `F04–FF9` | 246 | Opaque test extension, included in the CRC |
| `FFA–FFD` | 4 | Reflected IEEE CRC32 over bytes `000–FF9` |
| `FFE–FFF` | 2 | Inverse `5A` and commit `A5`, written separately |

The bound is exact. The 64 bytes of overhead include the reserved zeroes and trailer. The other 4,032 bytes are the prepared body. No further unallocated space remains in a page. The first bank stays outside the budget. The maximum fixture fills all 33 profiles, level bytes at 63, every opaque extension byte, six party and 21 reserve IDs including ID 32, 32 stacks of 99, wallet 10,000, 24 byte-sized storage counters at 99 and 232 packed counters at 15. The fixture builder rejects an overlarge count before nibble packing could discard its high bits. Once packed, such a loss cannot be inferred from the bytes.

**Validation boundary.** The stock check follows the [existing codec](../tools/persistence.py), with a second calculation used to build the fixtures. Carry propagates within each group of four additions. A two-word change in a test record can leave that sum unchanged. The outer CRC detected the change. Both checks address accidental errors only.

The conservative envelope requires a leader below 8, party size 1–6, a nonempty active party, unique present IDs below 33, sensible wallet and counts, and zero count for an empty bag cell. A profile carries its ordinal, flags 0, 1 or 3, twelve level bytes and 18 additional bytes. Absent profiles must have a zero tail. Cases include invalid records resealed with **both** correct checksums. Spell semantics, equipment, plot flags, paired characters, death, names and the extra bytes have no approved meaning here. Use a fresh schema if those rules or lengths change.

## Selection and ownership

1. Scan both pages of all three slots. Only a completely `FF` page is erased. Unexpected markers or a failed CRC indicate damage. A committed unknown signature, schema or feature blocks selection. A well-sealed page with an invalid identity, length, reserved field, donor shape or body also blocks selection.
2. Accept a single good page beside an erased page. If the other page is damaged, expose the good copy for local read-only recovery. With neither page valid, distinguish an empty slot from an unreadable one. Unknown committed data takes precedence over a familiar sibling. Never reinterpret it as permission to downgrade.
3. Two good pages must name the same origin. Choose B when `(B − A) mod 65536 = 1` and A for `FFFF`. This handles `FFFF → 0000` in either orientation. A tie, even with identical copies, a half-range difference or any other gap is a conflict. Only adjacent generations arise from this writer.
4. [Walk donor references](../research/c2/select.asm) by logical slot, selected generation and CRC. Reject self-links, broken or stale chains and cycles for writing. Pin each donor, including ancestors. A local recovery read identifies a valid page even when another dependency is damaged. It does not authorize a fork. **Any** uncertain slot or dependency freezes every mutation. This protects a donor whose identifying link could be in damaged data.
5. [Prepare](../research/c2/plan.asm) only a confirmed, supported request. Creation needs a clean empty slot and no origin. A fork needs a distinct empty slot and the exact selected donor key. Updates and rollback need the destination's current key, a writable slot and no new donor argument. Rollback also needs a valid prior generation and takes no new body. A stale preview cannot silently change its source. No overwrite of an occupied fork destination, automatic eviction, silent repair, release or import operation exists.

A fork records provenance and checks an **already prepared** destination body. It never derives carried stats from the donor. Updating a linked child preserves its origin. Rollback writes the previous body as a new generation in the inactive page. The prior body is already there and can be read in place. The former active page survives. A second rollback can therefore reverse the first. This is one-generation undo. Long-term recovery still needs independent backups.

## Interruption and fault evidence

The [writer](../research/c2/write.asm) computes the intended CRC before writing. It clears the inactive commit byte and reads it back first. It checks the target CRC against the planned CRC and the stored CRC, with the marker still clear. Only then does it publish `A5`. It validates the entire committed page again before reporting success.

| Checkpoint | Stores completed | Expected cold selection |
| --- | ---: | --- |
| 1. Preflight | 0 | Original selection, destination still empty for creation |
| 2. Marker cleared and verified | 1 | Prior active copy or no valid destination |
| 3. Header | 59 | Same |
| 4. Stock snapshot | 2,789 | Same |
| 5. Profiles | 3,845 | Same |
| 6. Extension | 4,091 | Same |
| 7. CRC | 4,095 | Same |
| 8. Inverse | 4,096 | Same |
| 9. Readback verified | 4,096 | Same |
| 10. Final marker | 4,097 | New generation |
| 11. Post-commit confirmation | 4,097 | New generation |

The prefix sweep models persistence in CPU byte order. It selects again from bytes alone, including the boundary between bytes of a 16-bit store. The native bus trace checks the same order. A [Mesen observer](../research/c2/trace.lua) parks execution at the named checkpoint, takes an SRAM and WRAM snapshot, changes only the disposable command to read and requests a reset. The harness repaints its scratch and stack on entry. The reset must reselect the expected page and issue no SRAM stores. The individual byte cuts run on the host. The 385 staged cuts use the CPU.

Faults were applied separately to a new child, an overwrite across wrap and a linked rollback. A stuck commit byte during invalidation stops after one attempted store. Corruption in the header, stock record, profile, extension, CRC or inverse prevents the final marker. A change just after readback or a damaged final marker produces a failed post-check. Each injected fault returned a verification error and the reset saw the prior selection or no valid child. A failed first write can leave a dirty, unusable slot. During overwrite the inactive history can be lost. The active copy and donor remain intact under this model.

**Limits.** Ordered persistence, stable board mapping and exclusive access are assumptions. The checks do not prove behavior during battery failure, writes reordered by a frontend, torn filesystem replacement, total loss of both pages, deliberate forgery, or an interrupt modifying a live input buffer. Erasing both pages also erases any dependency recorded only there. A successful final store can survive a reset before the caller sees success. Reselect on recovery and require a new confirmation. A generation and CRC pair is a stale-request check with finite range, never a permanent or authenticated identity.

## Cold exchange and compatibility

Reuse the [8C1 worker](../research/c1/worker.py) and [board controls](phase8c1-board.md) in isolated temporary homes. Each consumer starts in a fresh process with only the produced 32 KiB save and its own cartridge. All 81 producer/consumer combinations gave the same rollback bytes per producer, with both the canary bank and the donor bank preserved. The 22 controls per loader cover all nine pairs, import, unknown version, pinned donor, full board, linked save and read plus replay after each of four cuts (invalidation, profiles, verification and commit).

| Paths | Persistence surface | Evidence |
| --- | --- | --- |
| Mesen | Lua bridge for generated seed and snapshots | Native bus trace, reset, fresh-process transfer |
| Snes9x plus bsnes2014 Accuracy, Balanced and Performance with explicit metadata | libretro memory handles | Complete buffers before and after reset, cold transfer |
| bsnes 115 and the three bsnes2014 direct BML loads | Core-owned `game.srm` or `save.ram` | Close, unload, process exit, read exact file, reopen, then require a successful generation-specific mutation |

The file-only paths expose final bytes. They lack an independent WRAM view or pre-reset write trace. The first two rows test controlled exports, with no claim about desktop frontend autosave timing. All bsnes2014 automatic mappings remain excluded under the [prior ROM-window failures](phase8c1-board.md). Repeat the board proof after changing emulators or hardware. Actual console and flash-cart power loss remain untested.

**Stock compatibility is read-only.** The controls use generated Snes9x game saves and a declared edition, exact 8,192-byte length, valid cursor, explicit slot, index-specific checksum and the limited semantic envelope. Four additional occupied records come from the two three-slot controls. A valid checksum cannot identify a language or revision. No autodetection is attempted. Tests reject unknown editions, wrong lengths, slot/cursor errors, empty, corrupted, wrong-seed and invalid resealed records. For each captured control, place its unmodified bytes in the protected canary bank of a separate disposable board, leave all six pages empty and issue the unsupported import command. Both implementations refuse and the original control is rechecked. No converter, name translation, live file fallback, expansion in place or downgrade exists. Compatibility with arbitrary late saves and special rosters remains open.

## Native cost and lifetime

The [test cartridge builder](../research/c2/native.py) uses the [8C1 ownership check](../research/c1/reserve.py) on the exact English image and ledger. The [entry](../research/c2/entry.asm) forces blank, masks interrupts, runs a single long call and halts. A temporary copy changes the two reset jumps, SRAM exponents and checksum pairs. Restoring those fields and the declared trial extents must reproduce every English byte. There is no call from gameplay.

| Address in bank 4D, inclusive | Reserved bytes | Use |
| --- | ---: | --- |
| `1400–14FF` | 256 | Reset harness, return stamp and alignment gap |
| `1500–1B6B` | 1,644 | Instrumented scanner, validator, planner and writer |
| `3C00–3FFF` | 1,024 | Two 256-entry CRC tables of 16-bit halves |
| `4300–430D` | 14 | Test command, key, length and pause control |
| `4400–53FF` | 4,096 | Test staging page, with the prepared body at offset 58 |
| **Total** | **7,034** | **9,350** unassigned inside the research reservation only |

The transaction and tables account for 2,668 bytes. The contiguous WLA output including the aligned entry is 1,900 bytes before tables. The 16 KiB reservation is still experimental. Zero bytes were allocated in a production image.

* The harness poisons the first 256 bytes of WRAM and the 256-byte stack window on every boot. Direct page `0000–00C9` spans **202 bytes** from initialization to return, including holes. The first 32 hold pointers, status, CRC and scan state. `30–5F` holds the three pre-write selections through planning. `60–80` is transient ID scratch, reused per validation. `90–C9` holds the intended header from planning through emission. The test reads residual diagnostic state after return. No cross-call lifetime is required.
* The deepest observed stack write was `1FE9` with starting S at `1FFF`, **23 bytes** including the caller's long call. Watch all WRAM writes during the call, reject accesses outside scratch and the test stack, and compare A, X, Y, S, status, DBR, D and program bank on normal return. The test caller uses native mode, 16-bit registers, D = `0200`, DBR = 0 and decimal mode clear. No asynchronous interrupt stack use was measured.
* No 4 KiB WRAM copy was needed here. The prepared input is stable ROM or the already validated rollback page, read before invalidation for the planned CRC and again while writing. Real packing needs a lifetime proof for the **entire** source until copying is complete. Neither direct page zero nor a 4,032-byte stable staging area has been granted in the running game.

Mesen measures from the caller's JSL through return, with checkpoints included, at 21,477,270 master clocks per second. These are emulated times for this build, excluding harness setup, frontend I/O and gameplay.

| Case | CPU cycles | Master clocks | ms |
| --- | ---: | ---: | ---: |
| First creation | 1,132,670 | 9,115,878 | 424.44 |
| Fork 0 to 1 | 1,359,366 | 10,949,636 | 509.82 |
| Wrap slot 2 | 1,583,932 | 12,766,976 | 594.44 |
| Saturated body, six valid pages | 2,481,500 | 20,031,080 | 932.66 |
| Three-slot chain, rollback | 2,481,796 | 20,033,076 | 932.76 |

The largest ordinary read after reset took 13,072,448 master clocks (608.66 ms). In the linked rollback, preflight ended at 709.75 ms, the writer finished the inverse byte at 741.99 ms, readback finished at 831.52 ms and final validation ended at 932.74 ms. Scanning and validation dominate the measured time. A one-frame hook would exceed its budget. Revisit scheduling before any playable save work.

## Reproduction

Run from the repository root. The first two targets require only Python and the checked-in sources. The second includes the first and writes a small host receipt. All 15 unit tests also passed with reads denied under the local, private and build directories.

```sh
umask 077
make test-phase8c2
make phase8c2-host
```

For the complete run, first follow [8C1 reproduction](phase8c1.md#reproduction), including its full regression sequence, private input setup, WLA tools and emulator variables. Supply **all** nine supported paths for this matrix, including `BSNES_CORE` and the Balanced and Performance builds beside Accuracy. Then run serially in the same environment.

```sh
make phase8c2
make ci test-english test-phase8 test-phase8c1 test-phase8c2
git diff --check
```

The full target repeats the host sweep, rechecks the 8C1 report and runs `compatibility`, `native`, `trace`, `exchange` and `report` in that order. For a focused repeat use e.g. `python3 -B -m research.c2.trace`. The [reconciler](../research/c2/report.py) checks selected generations indirectly through the required native runs, reconciles trace prefixes and full output hashes, validates loader coverage and verifies the baseline hashes and layout. A report alone reads existing measurements. Rerun the full target after changing sources or tools.

Keep `build/phase8c2/` private. Its JSON files include timing, labels, byte counts, trace digests and the final `receipt.json` with tool and evidence hashes. Only the generated opening controls use a persistent, input-keyed cache. All transaction carts, emulator homes, traces and reopened media use temporary directories. For a cold run use a fresh private installation or move the 8C2 output aside. No dependency on a sibling repository was introduced.

Existing Japanese regression, repack and accounting, Phase 6 review, fresh English build and regression, 8.1 research and 8C1 checks passed. The English patch is regenerated and reapplied by the [existing patch tool](../english/patch.py). The original Japanese image and the rebuilt image agree.

| Artifact | SHA-256 |
| --- | --- |
| Japanese Rev 1, 4 MiB | `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897` |
| English, 8 MiB | `44b222d1e104e456519f14ead5803641cd0efb63c402b5ea513f420b4704fedd` |
| English BPS | `9eb993a0b05657542f63ba8c9149475e27297ed189e680fbb0118d3c3516dab3` |

## Decisions for 8D

1. **Link scope.** I recommend limiting 8D1 to the proposed [independent link](phase8-roadmap.md), with feature-off equality, separate output and save names, allocation and patch controls. Keep the transaction cartridge out of the game. Reapprove exact ROM and WRAM ownership against the live callers before 8D2.
2. **Media and recovery.** Retain the separate 32 KiB board for supported loaders. Decide how to provision genuinely blank media, explain damaged files, back up before repair, release a pin explicitly and handle three occupied slots. This experiment treats zero-filled media as damaged. It cannot reclaim space or clear a broken chain. A recovery screen needs a safe path for players who can load but cannot save.
3. **Responsiveness.** Measure an interruptible implementation in a controlled menu with stable inputs. Budget stack including interrupts, prove D and DBR handling, check audio, controller response, DMA and display timing, and repeat the reset tests across any scheduler boundaries. Never reuse the proof's scratch addresses by assumption.
4. **Eligibility and migration.** Agree on fresh-start defaults, name entry, allowable donor fields, hero exceptions, linked cycles and actual profile/extension allocation. The safest first playable path uses only saves produced by that future edition. Stock conversion needs separate approval and tests on copies with definite edition and provenance.
5. **Release evidence.** Require cold power-cycle and interrupted-save tests on the intended console and flash cart before promising support. Check actual frontend file replacement and crash behavior. Keep personal saves out of these tests.

**Fallback.** If reliable 32 KiB decoding, staging lifetime or scheduling cannot be established, stop writes on that configuration. Preserve the two current builds. Discuss the [limited 8 KiB rescue](phase8-inheritance.md) separately, with a valid donor, an empty distinct destination and a narrower carry policy. It loses the six-page recovery model and persistent profiles. A 16 KiB board cannot fit these six pages. No automatic fallback, truncation or migration is safe.
