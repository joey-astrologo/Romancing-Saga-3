# Enhanced edition · Engineering record

[Roadmap](phase8-roadmap.md) · [Development](../DEVELOPMENT.md) · [Save proof](phase8c2.md) · [Transfer rules and full slots](phase8e.md)

**Local playtest through [8F3](phase8f.md).** The cartridge uses RS3N schema 5. An existing 8E3b v5 battery save can continue here. For a new game let the emulator create the board. Earlier schemas, the 8C2 harness and both stock editions have incompatible formats. No remaster installation is needed. For a quick start see the [README](../README.md#enhanced--new-game-preview).

## 8D1 · Independent link

The optional `make enhanced` target starts from the matching Japanese assembly and the same private English inputs as `make english`. See the [English setup](english.md). Outputs stay under ignored `build/enhanced/`. Keep the new basename and a separate save directory. Never supply a Japanese or English save to the new cartridge. Use disposable media during development.

| File | Purpose |
| --- | --- |
| `rs3-enhanced.sfc` | 8 MiB ExHiROM with a distinct internal title, game code and 32 KiB SRAM declaration |
| `rs3-enhanced.bps` | Single patch from clean Japanese Rev 1, with a checked round trip |
| `board/rs3-enhanced.bml` and `board/program.rom` | Separate loader directory for explicit bsnes2014 mapping. See [tested mappings and exclusions](phase8c1-board.md). |
| `manifest.json`, `rs3-enhanced.sym` and `rs3-enhanced.lst` | Full owner ledger, source and tool hashes, replacements, Enhanced symbols and WLA listing |

Run `make test-enhanced` for offline controls. Run `make enhanced-check` after a link to recompile the product into an empty destination and compare every artifact. The [driver](../enhanced/build.py) always verifies the Japanese digest and English control, creates its own artifact set and checks the direct patch against the original image. The existing WLA object cache is keyed by the English compiler. Enhanced units are assembled anew. Only the wall-clock line of the WLA listing is omitted. No existing save file is opened by the linker.

The [planner](../enhanced/layout.py) consumes the source section plan, Japanese backing and named replicas. The 27,522-row upstream control must reproduce the [8C1 image and ledger](phase8c1.md). The feature-off path serializes those original parts exactly. Enabled features must claim a checked physical extent with a consumer and previous digest. The planner validates protected ranges, primary and shadow owners, both headers, checksums and complete coverage, then reverses every declared replacement and compares the entire control. Any English edits need a new review before Enhanced linking. Neither Japanese nor English depends on this target.

The initial identity-only control placed 16 bytes inside `4D:1400–53FF`. Its SHA-256 is `f2d682318d8972610d5afda7c58e670303de42286c3d10996b280e4fb4a32a7f`. Two links and two independent checks agreed. Run `python3 -B -m enhanced.tests.boundary` on the private installation for the [controller replay](../enhanced/tests/boundary.py). It reconstructs this control separately and watches the [8C1 windows](phase8c1.md) for execution, data access and transfers. Eight openings reached their expected field positions over 79,740 frames without any unexpected window access or change to the generated erased board. This control predates the gameplay hooks. The old engine in this fixture still expects 8 KiB. Its only purpose is regression testing.

## 8D2 · From an unfinished save

Use a dedicated 32 KiB board on a supported loader. Save normally during play. Any intact v5 slot can start a new cycle. There is no ending test or dependency on how far you got. The SFC game still decides when you can save. This build adds no autosave or special post-credits file.

1. At the title screen press **X**. Use **Up/Down** to highlight a saved adventure. Press **A** to view the projected gold, number of storage types, mastered arts including evasions, and past members. **B** backs out. The caps notice means at least one eligible stack would lose excess copies.
2. Press **A** to continue to the ordinary hero, name and specialty screens. The chosen save remains unchanged. You can restart as any hero. Only the [reviewed fields](phase8e.md) transfer.
3. Use **Save** when ready. The cursor suggests the first empty slot or the source if all three are occupied. Move it freely. Confirm the normal overwrite prompt to replace any occupied slot. Cancel with **B**. Leaving the game before a successful save loses the unsaved run, as in a normal game.
4. **Continue** reads the most recent valid page for your selected slot. For one-step recovery, press **X** at the title, highlight the slot, press **Y** and confirm with **A**. **B** cancels. Restoring the prior page also restores its ordinary or NG+ mode. The displaced adventure becomes the new backup.

### 8E3a · Three independent saves

The original 8D2 design kept a protected source. 8E3a removed the links, locks and export procedure. Its v4 feasibility build used 9,944 bytes and passed the independence tests before inheritance changes began. It is superseded by v5. Both prototypes and player saves from other editions stay separate. There is no conversion path.

The only reference to the chosen source lives in the running game. A session carries slot, page, generation and CRC. The first successful save copies all pending development, records who already received it and rebinds the live game to that new page. Later saves repeat this operation even when the destination changes. A self-overwrite writes into the other page of the same slot. Undo can restore the previous run even if every other slot has since changed. No slot depends on another slot or its backup.

### Persistence and recovery

* Use the [8C1 map](phase8c1-board.md). A consistent fill of FF, 00 or 60 works immediately. After first use, bank 30 is a read-only guard checked against this pattern. The [confirmed setup](#mesen-first-launch) is the only writer to that bank. The 32 KiB length and address decoding must be enforced by the loader. A non-destructive native check cannot distinguish two erased banks from a mirror. There is no small-board mode, stock migration or automatic repair.
* [Slots](../enhanced/asm/slots.asm), [validation](../enhanced/asm/validate.asm), [commit planning](../enhanced/asm/commit.asm) and [writing](../enhanced/asm/write.asm) implement the [8C2 extents](phase8c2.md) using **RS3N**. The separate research format is rejected. C5 still creates the 2,730-byte body from the live game. The five nonsaved bytes are zeroed and the slot-seeded checksum is computed over this exact body. Fixed page sizes, generation complement, identity, CRC32, tag, roster and inventory checks precede use. The page header records ordinary or NG+ mode in byte 7. In decimal header offsets, byte 20 is FF, byte 21 is the record count and bytes 22–57 are zero. The generation and its complement are per slot. Adjacent generations include 65535 followed by 0. Ties and gaps are invalid. See [v5 page layout](phase8e.md#save-page-layout).
* The writer rescans before saving, comparing the menu selection and any live pending source against the validated pages. It invalidates the target page, writes the header, body, profiles, extension and CRC, reads back, commits the marker last, then validates again. A stale request cannot silently select a different save. A failed write suppresses the normal success notice. Wait for the notice before closing your emulator.
* A torn write with one valid copy leaves that slot available to **Continue** as **READ**. Save the recovered run to another healthy slot. The affected slot remains unavailable for overwrite, undo and NG+ selection. An **UNAVAILABLE** row cannot be used as a source. A foreign committed version or an invalid board guard disables writing and NG+ board-wide. Preserve the whole board externally before recovery. No page is automatically repaired. Two pages protect against interrupted page writes within a functioning board. They cannot recover deletion, emulation errors or a host that fails to flush the entire save file.

### Mesen first launch

**Open the ROM normally.** Mesen can give a new cartridge 32 KiB of random bytes. You can keep those settings. Start an ordinary game, open Save and select a slot. If the game asks **No saves found. Erase all data?**, the selection starts on **No**. Only on a new cartridge with no progress to keep, press **Left**, then **A** for **Yes**. Wait for the save notice. Allow about two seconds for the write itself after confirming setup. Later saves use the ordinary slot and overwrite prompts.

**When in doubt, leave it on No.** A or B cancels without changing any battery bytes. The setup question covers the entire 32 KiB, including all three slots. Looking at the title, **X**, Continue or the Save menu never formats anything. On random media the title can still report **READ ONLY / CHECK SAVES** until that first save. If you expected progress, preserve the battery file and any states before trying recovery. A state can replace the emulator's entire battery image. Use a distinct filename for any fresh start.

[First-use checks](../enhanced/asm/init.asm) run only during ordinary saving on a board that failed the guard. They look for stock slot checksums in each bank, mirrored data, journal signatures, page dimensions, padding and commit evidence. Each 4 KiB page must contain every high and low nibble in distributed samples. This is a conservative heuristic. Random bytes cannot prove the absence of every possible file format. The game refuses recognizable media and requires deliberate consent even on a candidate. It repeats the checks and compares a full-board CRC32 immediately before writing.

After consent, setup writes and verifies a retry marker, clears and verifies words from the end of the board, clears the marker last, rescans and uses the normal journal writer. A reset during the sweep requires fresh consent before resuming. Once the sweep is over, normal torn-page rules apply. Avoid powering off during any save. The loader must provide the full supported board.

[Tests](../enhanced/tests/first_use.py) launch Mesen with a new disposable profile and no battery file, check its random contents at the prompt, and verify an actual disk reload and overwrite in a second process. Separate cases inject arbitrary bytes on eight libretro paths, change the board during confirmation, exercise refusals and cut power with a real emulator reset. Isolated copies of the reported Julian state also reproduced the earlier refusal after battle. The new path saved the same party, cold-loaded it and wrote a second generation. Player files are never part of the regression suite.

### Native boundaries

[Bindings](../enhanced/assembly.py) validate complete displaced bytes and record shadows. The adapters enter in A8, XY16, DBR 7E with D=0000 for the field and D=0600 inside menu services. C5:ECCA saves X, Y, P and DBR. The preview adapter restores D and returns Z before the existing row reader at C5:ED7E. Load rechecks the selected generation, restores the base, count extensions, join history and consumption flags and propagates failure to the caller. The save service uses 7E:43DE after packing and reuses that space only after the body write. The private direct page is 1E00–1EFF. Session memory at 1F80–1FFF sits above the normal stack top 1F7F. The sound driver's 1D00 page and FE10 name area remain outside these allocations.

Long operations are synchronous. The foreground waits, with ordinary interrupt service available. C5 consumes a **fresh** blank after the scan to avoid reusing a stale transfer-ready flag. The title uses queued BG1 tiles 180–1BF and four palette rows. Title-only map and projection scratch are at 7F:4800 and 7F:4C00. The original hero and name readers run after acceptance. The C0:EE43 adapter executes the displaced reserve clear and validates the donor after fresh initialization, before applying the same projection as the preview.

### Historical 8D2 test record

The isolated 8D2 review build was `2a225d929f7a6780dcd51c3f387cac1c1a4d784353f102a4f6d6a26b5a9c5497`. It occupied 8,147 bytes of the trial window including tables. Its full-board and lock behavior below was superseded in 8E3a. The links here point to the current regression modules. Only generated media were used.

* [Openings](../enhanced/tests/rescue.py) ran eight ordinary and eight restarted heroes to a playable field, wrote the indicated row, checked all six distinct source and destination combinations, and loaded them in new processes. The inventory cases use controlled donor contents. The fresh comparison uses the matching stage of the game because the menu can change learned flags beyond the carry mask.
* [Refusal tests](../enhanced/tests/safety.py) rejected 33 damaged or unsupported inputs, stale title and overwrite requests, locked rows and a full destination list. Cancellation, ordinary new saves on all three supported fills, hero-selection cancellation, rollback and wrap to generation 0 passed. A controlled low-LP save made with the game's writer loaded on Abyss map 1E9, then restarted with fresh rank and LP. This checks one late-game location.
* [Mesen](../enhanced/tests/runtime.py) tracked 9,060 frames through a restart and save and another 1,650 through Continue and an overwrite. It observed the expected title transfers of 2,048 and 128 bytes, stack accesses down to 1F3F, one input poll per frame after startup and APU port traffic. The WRAM monitor samples dense direct-page loops. These measurements cannot exclude every unusual stack or audio condition.
* [Power tests](../enhanced/tests/power.py) recorded every store, issued actual resets at all eleven checkpoints in separate boots and injected five readback faults. The overwrite took about 35 menu NMIs with one valid page. The old page survived all cuts before commit, and a separately launched Snes9x read the expected page after every test. The test checks each run's exact bus write sequence. NPC animation timers can differ between runs.
* [Exchange](../enhanced/tests/boards.py) booted a generated Snes9x root, saved twice across separate processes, then loaded and resaved an NG+ child. Every output reopened on Snes9x. All nine [supported modes](phase8c1-board.md) passed. For bsnes 115 supply only the ordinary ROM and its dedicated save. Keep the 2014 BML in its separate folder.

## Repeating the review

Use the [development environment](../DEVELOPMENT.md#enhanced-development). The check requires the existing Enhanced output so that a changed input or missing file fails before a clean comparison. The optional last command exercises the older identity-only control. Run from the repository root.

```sh
umask 077
make enhanced
make enhanced-repro
make enhanced-regression
python3 -B -m enhanced.tests.boundary
```

The [isolated build](../enhanced/tests/clean.py) starts from a temporary source tree, the explicitly selected Japanese ROM and private English JSON inputs. It omits the previous build tree, research and tests. Both the initial link with empty caches and the repeat with warm caches reproduced every artifact, including the manifest.

The regression includes `make test-enhanced` and `make enhanced-check`. For an optional [private comparison with the remaster](phase8e.md#how-the-rules-were-chosen), use `python3 -B -m enhanced.tests.reference` after the study. The ROM-free suite includes 36,882 write prefixes across three slots and three write scenarios. This counts the two endpoints of each 4,097-store stream. The independent host reader rejects interrupted test images. The game separately allows read-only access to a surviving page. Native resets cover the eleven transaction checkpoints.

The target runs `python3 -B -m enhanced.tests.NAME` for each module below in order. To repeat a single stage, first generate the matching upstream files with this same link. Each libretro run opens a new isolated home. Mesen can reuse surveys keyed by image, probe, emulator and input. The captures stay private in `build/enhanced/tests/`. In particular, `restart/240.png`, `360.png`, `450.png` and `535.png` show the title hint, source list and two views of the summary.

| Module | What it checks on the combined candidate |
| --- | --- |
| `rescue` | Eight ordinary and eight restarted openings, all six different-slot pairs, item counts and a cold reload. Check the preview against the resulting storage. |
| `safety` | 47 invalid media or schema cases, stale actions, blank fills, cancellation, wrap, isolation, undo and a save in the Abyss with 1 LP. |
| `power` | Trace all 4,097 stores. Reset at eleven checkpoints and on either side of the marker during the first self-overwrite. Inject five readback faults. Reboot and check the selected copy. |
| `boards` | Nine loader configurations. Mesen, Snes9x, bsnes 115 and the Accuracy, Balanced and Performance bsnes2014 cores with either explicit metadata or file-backed BML. Avoid automatic bsnes2014 mapping. |
| `first_use` | Unseeded Mesen disk persistence, eight randomized libretro modes, all slots, cancel, changed and recognizable media, failed readback and four resets. |
| `runtime` | CPU state, stack, workspace, input and queued graphics. Snes9x checks 30 non-silent batches per sampled 30-frame audio window. This measures continuity only. |
| `growth`, `independence`, `joins` | 64 protagonist transitions, all nine occupied-slot pairs, delayed joins after reuse of source and backup, cold saves and full reserves. |
| `cycles`, `history`, `readers`, `battles` | [Gear, old and current forms, repeated cycles, native consumers and longer routes](phase8e.md#playtest-evidence-and-limits). |
| `forest` | Julian before and after a restart, ordinary field combat, three consecutive saves, cold Continue, overwrite and another restart. |
| `ending` | Controlled final encounter with the English regression's boss HP assistance, original credits and manual reset. |
| `availability` | Workshop, stealing, battle rewards, capacity, quest and carry controls for [8F1](phase8f.md). |
| `accessories`, `accessory_limits` | Native equipment, point costs, mastery and quantity limits. |
| `accessory_play`, `item_readers` | Menu and warehouse controls, all loaders, battle costs, cold saves, two restarts and disposable reader tests. |

### Isolation and extended play

[The Mesen helper](../tools/mesen.py) creates a new profile under the run's temporary directory. It sets the macOS Foundation home as well as HOME and XDG paths. HOME alone did not isolate MesenCE's battery directory on macOS. The default settings supply a standard controller, random power-on memory and file access for the repository's own Lua observers. The runner never copies player settings or starts with a personal saves directory. [The libretro runner](../enhanced/tests/retro.py) uses a fresh process and generated media per test. Keep these homes and basenames separate from normal play.

[Archived translation checks](../english/audit/prepare.py) run Mesen through a private wrapper. It preserves the Lua input directory in HOME and allocates fresh Foundation and XDG paths on each launch. [Isolation tests](../enhanced/tests/test_profiles.py) check both launch paths. The [spell counter probe](../tests/mesen/counter.lua) now records WRAM and video state before frame 8,350 to synchronize the spell offer capture at turbo speed. Both sides must still pass the original display checks.

The [extended army victory check](integration.md) had two different motion traces from identical ROMs and inputs. Clearing WRAM alone left the timing difference. On the same emulator, two independent `AllOnes` profiles gave identical 11,177-start traces, including every start observed in the random and zero-fill comparison runs. This one assisted test now checks complete trace identity and includes the fill in its cache key. The [revised counts](progress.md) are observations of existing Japanese code. The ordinary army tests, all player paths and all first-use tests retain their previous memory settings.

The [forest route](../enhanced/tests/forest.py) uses only the controller after power-on. Enemy movement differs from the original English tape. The Enhanced route takes a fight, returns control to Julian's six-person party, saves three times, resumes from disk, saves again and restarts from that same slot. It covers 26,890 frames on an ordinary start and 27,250 after NG+, before cold reload. The separate [recruitment tests](../enhanced/tests/joins.py) use controlled event commands for late arrivals and dismissals. The full-roster check runs before a roaming enemy can reach the party. It verifies field dispatch and consumption of the request before comparing the two rosters.

[Ending tests](../enhanced/tests/ending.py) queue the final battle and zero the enemies' HP once at the first round, just as the English verification does. Both ordinary and restarted runs then follow the original victory path. They match the control's 101 event requests, 750 movie checkpoints, 18 staff pages and 63 line selections. The terminal logo at C2:FF05 remains animated through button presses. After a real Mesen reset, the title accepts X and starts NG+ from the existing save. No battery writes occurred in either 65,500-frame test. This covers the ending transition, not the difficulty of winning normally.

### Timing in v5

Mesen recorded the following intervals between the C5:ED20 save call and C5:ED24 return. All four cases include validation and readback. They exclude menu setup, the confirmation prompt and the success animation.

| Playtest | NMIs | Approximate wait at 60 Hz |
| --- | ---: | ---: |
| First save on randomized memory, including the sweep after consent | 105 | 1.75 s |
| First restart into an empty slot with one occupied page | 38 | 0.63 s |
| Continue and replace the restarted game | 44 | 0.73 s |
| Restart over the source with six populated pages and generation wrap | 67 | 1.12 s |

The full-board trace covers 9,410 frames, including title input, the opening, a confirmed overwrite and return. The lowest stack write in that test was 1F3D. The first-use, restart and reload traces cover 9,081, 9,060 and 1,650 frames respectively with a low of 1F3F. All four observed the expected calling conventions, input polling, APU traffic and no unexpected sampled workspace owners. The title uses queued 2,048-byte and 128-byte transfers. The separate power probe measured 37 NMIs in the single-page overwrite case. These are observations on generated boards. The synchronous menu delay is visible and the player should wait for the save notice.

## December 29 menu update

Enhanced includes the [standard English fixes](english.md#english-menu-update) and a separate correction for first use on randomized SRAM. Previously a video interrupt could upload the overwrite text while the game was still replacing it with the initialization warning. The renderer now leaves transfer B idle until the final pixel is ready, then waits for the upload to complete. It clears the entire Empty label for setup only. Cancelling restores the selected row. Setup still defaults to No and requires positive confirmation before any write.

The RS3N v5 format, inheritance rules, and ordinary overwrite choices are unchanged. Build both editions, set `SFC_CORE` to Snes9x and run `make enhanced-menus` to check the three setup rows, warning graphics, cancellation and ordinary confirmation. Run `python3 -B -m enhanced.tests.integration` to verify the two independent patches against the original Japanese ROM with `ROM` set to its path.

| Enhanced file | SHA-256 |
| --- | --- |
| `rs3-enhanced.sfc` | `0ad1db1274a34cf22d66765717b203463c1dfd1d72e8f3470e0de548e22807d0` |
| `rs3-enhanced.bps` | `da720c4e52026340280e4591b2649d5dad21ac2cc912d85d44d577639877bc5a` |

## Combined local candidate

The following checksums and full-suite results describe the earlier 8F3 build before the menu update.

The [8F3 candidate](phase8f.md) adds the first-save prompt, item changes and four testable accessories to the 8E3b link. The independent [integration check](../enhanced/tests/integration.py) compares all three builds and applies each patch to clean Japanese Rev 1. Run `python3 -B -m enhanced.tests.integration` after building English and Enhanced. The 8E3b Enhanced image began with SHA-256 `7ef01dfb00ca`. It used 12,627 bytes in bank 4D. Both versions use the same v5 page format.

| File | SHA-256 |
| --- | --- |
| `build/rs3.sfc` | `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897` |
| `build/english/english/rs3.sfc` | `44b222d1e104e456519f14ead5803641cd0efb63c402b5ea513f420b4704fedd` |
| `build/english/english/rs3-en.bps` | `9eb993a0b05657542f63ba8c9149475e27297ed189e680fbb0118d3c3516dab3` |
| `build/enhanced/rs3-enhanced.sfc` | `6dccb8b33a2c32ea5521a32f40a3ff09020b06fe4402c7da94680d32e16c7fe8` |
| `build/enhanced/rs3-enhanced.bps` | `65df4e41dd48e07a2e8da2822bcc1e93d9d1fc7a84881e323f151686eaefaafc` |

For this 8F3 build, the Japanese regression, repack, accounting and independent review passed. A clean rebuild reproduced 990 artifacts and 511 exports. The English fresh build and 58-report regression, 8.1 research, 8C1 and 8C2 also passed. Enhanced passed all 16 host tests, the combined runtime suite, cold and warm reproduction and the private reference and integration checks. Their [reproduction instructions](phase8c1.md#reproduction) remain separate. The first three file identities above match the pre-Enhanced controls. A separate local BPS reader also applied each patch to the Japanese source and verified all bytes against the respective output. The [Japanese animation review](../tools/review/animation.py) still reports frame differences in moving scenes even when CPU, DMA, VRAM, palette and sprite records agree. The English comparison to the earlier translation also retains visual differences for inspection in the private gallery. These results establish reproducible builds and the tested behavior. They do not establish frame-by-frame visual identity, physical board compatibility or a complete story playthrough.
