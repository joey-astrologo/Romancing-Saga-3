# Phase 6 · Japanese completion review

[Acceptance gates](../PLAN.md#phase-6--japanese-completion-review--complete) · [5N findings](phase5.md) · [Progress definitions](progress.md) · [Development](../DEVELOPMENT.md)

**6A–6N complete.** Start with the [final reconciliation](#6n--final-reconciliation), [remaining investigations](#exceptions-and-next-investigations) and [readiness decisions](#readiness-and-phase-7-recommendation). The Japanese build matches exactly. Documentation and safe editing remain partial. Phase 7 has not started.

## 6A · Independent baseline

**2026-12-28.** The 5N input, link and SHA-256 matched before source changes. Git advanced to `381d995` during the audit. Its source, analysis and tests matched the isolated working copy. `make regression` passed 260 ROM-free and 59 private tests, the 512-case opcode matrix, four wraps, paired scenarios, resource and SPC probes, event 846 and negative controls. Two clean builds took 16.334 and 16.166 seconds. A warm link took 2.814 seconds. `make repack` independently reproduced all records and views. Both generated coverage summaries compared equal to the recorded versions.

[The census](../tools/review/census.py) parses the stock ledger and WLA listings independently of the project's build audit and decoder. It compares every emitted opcode span to stock, checks primary and alternate SPC coverage separately, rejoins actual scenario index rows and counts symbols at direct call and declared slot targets. For slots it takes the table locations and bank assignments from the native catalog and rereads the words from the input. It checks addresses and receipt hashes for disjoint resources, replicas and the reverse edit. Semantic classifications, scenario provenance, the ten alternate SPC offsets and edit outcomes still depend on the documented evidence and probes. The census cannot establish them from hashes alone.

| Measurement at 5N | Independently checked result |
| --- | --- |
| Image | 4,194,304 bytes, 64 banks, 10,525 bank-bounded owners |
| CPU | 198,317 starts, 434,412 bytes, 104,682 observed starts occupying 228,905 bytes |
| CPU destinations | 5,221 named targets and 152 indirect sites with dispositions |
| SPC | 3,341 primary plus ten alternate starts, 6,912 instruction bytes and 630 table bytes. Both captures recorded 2,063 starts. |
| WRAM symbols | 3,682 definitions, 3,631 referenced by CPU assembly outside comments |
| Typed records and assets | 3,101,521 bytes including SPC tables, 30,409 records in 485 physical resource families and 937 secondary views in 23 additional families |
| Copies and unresolved | 17,675 verified duplicate bytes and 633,784 opaque bytes in 509 intervals |
| Review inventory | 74 native and 14 cross-resource questions, 18 routine contracts, 39 glossary entries in 13 families |
| Edit scope | 13 named resource IDs and one event. The event changes FC:1436, two checksum bytes and twelve first-line pixels. |

### Independent toolchain

The normal install used macOS arm64, Python 3.9.6 and the [recorded executable fingerprints](experiments.md#local-environment). A second build used Python 3.11.15 and separately compiled [WLA-DX source at c4d58c0](https://github.com/vhelin/wla-dx/tree/c4d58c0cb3d134d30f61a1c5ab928a924591450e). The input was a read-only local Git archive of that revision, extracted only into private output. No build ran in a sibling repository. Use [upstream installation instructions](https://github.com/vhelin/wla-dx/blob/c4d58c0cb3d134d30f61a1c5ab928a924591450e/INSTALL.md) with a local source copy. CMake 4.1.1 accepted the following commands.

```sh
cmake -S "$WLA_SOURCE" -B build/review-wla -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build build/review-wla --parallel 3 --target wla-65816 wla-spc700 wlalink
export REVIEW_BIN="$PWD/build/review-wla/binaries"
export REVIEW_PYTHON=/opt/homebrew/bin/python3.11
```

The two installations share hardware, OS and Mesen. They use different Python interpreters and differently hashed assembler and linker binaries of the same banner versions. The separate build used only copied project files, an external cartridge copy, empty home and temporary directories, and a tool path excluding the original WLA binaries. The standard build has no emulator or network step. This is dependency isolation on one host, without an OS-level network isolation claim.

On the 5N snapshot the first alternative link agreed on the ROM, symbols, generated sources, object files and serialized data. All 488 listing differences were in the date line. The reference manifest retains raw artifact hashes. [The comparison](../tools/review/repro.py) verifies those before removing just the WLALINK date line for comparison. Tool fingerprints and cache keys appropriately differ across installations. `make clean-review` at the 6A checkpoint compared all 990 artifacts and 508 exports and verified cold assembly followed by cache reuse.

### Cold navigation discrepancy

The fresh 5N run stopped at the original navigation field screenshot. Menu frames matched, but the returned field had digest `f2a62ad8…`. The original image also produced this frame later on the existing installation. The first difference was 15 pixels within x=85..90, y=91..97. Three 50-frame traces found a total of 22 affected coordinates and changes to just CGRAM entries 40, 41 and 45. The two tile patterns each use 12, one and two foreground pixels respectively. Red at entry 40 rises and falls between 12 and 20. A display captured at end-of-frame can still show a previous palette.

[The revised probe](../tests/mesen/menus.lua) reads the final 37 frames' color words and tile cells without moving the original input or screenshot times. [The check](../tools/menu_phase.py) validates the color equations and bounded transitions, verifies the final patch against the actual screenshot and recovers both observed poses. Recoloring each pose to the reference levels must reproduce **all four** historical full-frame hashes, including the entire static background. Only the three measured colors change. The menu references, route, bag, wallet, command and entry checks are unchanged. No crop is excluded from comparison. The initial six replay checks covered navigation, inventory and sale from two cold starts.

## 6B · Native evidence

**Region check.** [Snes9x 1.63 af870e0](../tools/review/core_checks.py) accepted the `snes9x_region` option for PAL and NTSC. On each original and rebuilt PAL replay, frames 60 and 180 had display control 0F and row cursor 29E9 at direct-page offsets 84 and 8D. All 1,024 BG3 words matched a 0030 fill with 96 indices starting at 2929. VRAM byte offsets 6000..65FF matched FF:D90B. Decoding the two planes, palette at FF:E00B and scanlines 1..224 predicted every displayed pixel. NTSC frames changed and the cursor differed. This demonstrates the alternate outcome on a PAL-configured core. It adds no sampled PCs to the Mesen survey.

The [libretro worker](../tools/review/retro_worker.py) follows the [libretro ABI](https://github.com/libretro/RetroArch/blob/master/libretro-common/include/libretro.h) and [Snes9x environment settings](https://github.com/snes9xgit/snes9x/blob/master/libretro/libretro.cpp). The sibling translation project's `tools/core_boot.py` suggested the separate worker, controller and screen comparison approach. No translation module, translated cartridge or shared save is used. The worker discards sound callbacks. Every invocation uses a new process, HOME, game path, save and configuration directory.

### Investigation ledger

[The historical questions](../analysis/queue.json) retain the Phase 4 evidence. [The review](../analysis/native-review.json) tracks ten resolved, 48 bounded and 16 open. Resolved means the specific question has evidence. Bounded means part has been established and the next question is narrower. Open means the decisive entry or consumer is still missing. All 64 non-final answers have a proposed test. The [audit](../tools/review/native.py) joins the two by ID and site and adds exact incoming edges, section entry references, owner, evidence groups and observed M/X, D, DBR and E tuples to `build/phase6/native.json`. Run `make native-review` after regression with `SFC_CORE` set. Additional scenarios are a separate provenance layer.

* Re-read the operands of 34,851 edge records including 2,740 table entries, four jumps through the bank-zero reset mirror and the generated [portrait copy](integration.md#runtime-generated-trade-copy). The 152 indirect sites include 144 indexed, three vector and five other indirect cases. Rechecked 404 recorded slot tuples against their words, destination banks and instruction boundaries. These tuples are evidence attached to sites and can overlap. Static candidates and active interrupted PCs have separate checks.
* 104,857 distinct sampled PC and state combinations. The 156 PCs with more than one state need particular care during edits. All 19,273 sampled width-sensitive immediate starts agree with the primary listing. The [alternate trade decode](integration.md) still shares bytes with the primary view. The sampled tuples are first contexts, not all executions.
* None of the 94 isolated section starts had a hit. Seven contain internal entries with external edges or observations. There are no PER, PEI or PEA opcodes at reviewed CPU starts. Of 206 immediate word loads followed by a matching push, three established synthesized return addresses remain valid. Nine possible RTS words pointing to isolated starts or intervals of up to 32 bytes were all 0003 in C4. Eight are scroll counters with balanced PLA and DEC after a drawing call. At 42F7 the unlock loop saves Y then X and restores them on both paths. This test cannot rule out runtime arithmetic, nonadjacent pushes or an unknown program producing a stack frame.
* The 408 earlier long-transfer shapes are down to 93 after the Phase 5 allocations. None of those 93 targets a known long entry. D2:806C, D2:909C and D5:9291 are 2,162, 2,910 and 815 bytes into FieldPages IDs 23, 22 and 02 hex. EB:7827 is 8,712 bytes into TitlePlanes/0002. FE:0F46, 14F6 and 183E begin 14-byte PlayerAttacks rows. No new executable ownership follows.
* The unattended opening reaches 0092 and 0097 with S=1F7F at frame 6823 on the recorded pair. Restart through 00C4 abandons eight stack bytes. S returns to 1F7F at 00CC. Restart was 23 frames apart in this sample. Order and the stack values are checked independently of the frame number.

### Boundary probes

[Paired Mesen cases](../tools/review/edge_cases.py) execute stock instructions in temporary WLA test windows. The exact cut points are declared in the cases. These results do not establish a controller route.

* FF at [CaptureEventOrigin](../src/code/event_choices.asm) writes zero to the actor field. Distinct sentinels prove the effective address crosses into 7F:196A. [Action queue](../src/code/scheduler.asm) append number eight replaces the oldest actor byte with FF. The subsequent shift moves the complete terminator word and leaves metadata in place. The original Julian VM sample reached depth two and a four-byte action cursor on both images.
* The choice-eight [specialty](../src/code/hero_traits.asm) increments F030 outside the five-level WP calculation. The subsequent school clear preserves the increment. This isolated test stops at 96E0 before rendering. See 6I for the subsequent controller route. [SpellPrice](../src/code/menu_schools.asm) returns A16 on AB and FF but A8 on missing ID 01. All 2,240 FD fixed slots across 15 groups, including 256 eight-byte names and 16 teams, consume whole glyphs at full stored width.
* [Shop compaction](../src/code/shop.asm) stops before drawing at A749. Eight selectors times five unlock masks compare every output ID, empty slot and filter value. There are 25 non-FF positions lacking a recipe, one at selector 24 and eight each at 25..27. All test F4E2 bit 7. The material read at index 48 returns the first encounter unlock candidate. These are lookup observations, without a claim that each store can be visited.
* 39 [portrait](../src/code/trade_portraits.asm) layouts fit exactly before the reversal table. Of 23 indexed calls, 19 load pose 1. Four in a static cycle recover a saved pose. The masked phase selects 0,1,2,1. Class bases 0,21,30 plus those selectors fit. This proves bounds for those call sequences only.

### Forest clock discrepancy

The next cold failure occurred at the five-actor growth test. Same roster, player, map and input, but first battle setup shifted by 30 frames in one replay. Six additional original-cartridge cold starts showed both expected and alternate outcomes. Two reproduced all 65,536 bank-7E bytes of the accepted checkpoint and the 927-line award trace length. An earlier setup frame alone was insufficient to predict victory. [Battle setup](../src/code/battle_setup.asm) multiplies the play frame by 16 to seed its random index.

[Clock identification](../tests/mesen/forest_phase.lua) inspects a disposable savestate **before any battle inputs**. The existing scenario requires VBlank counter 40, play frames 53, field word 1189 at 000A and the second actor at (161,464), all decimal. The original map, party, HP and position checks still apply to every capture. [Fixture acquisition](../tools/routes.py) retains other phases under the cold run or `forest/clocks` and reports each. After 24 attempts without the specified input state it fails. A battle failure is never retried by this mechanism. There is no edit to RAM, the controller sequence, expected damage, growth, frame checks or accepted battle output. Cross-clock outcomes should be tested separately.

## 6C · Resources and ownership

[The residual audit](../tools/review/residual.py) rejoins every remaining interval with its rule, access index, transfer evidence, directory leads, repeated runs and any partial readers. It also looks for separate bank and address loads near DMA writes, a blind spot in an index of explicit long operands. Those hits are leads only. It verifies all 509 original addresses and sizes against a digest of the ordered 5N register after undoing the four documented changes in memory. The build itself uses the current [ownership manifest](../analysis/ownership.json).

| 5N interval | 6C evidence and disposition |
| --- | --- |
| CD:0C21 | Sixteen complete blank plane pages. Each separately decodes and repacks, and the next sixteen independently encoded 68-byte FieldPages reproduce all 1,088 bytes exactly. One verified replica. No independent loader or selectable ID inferred. |
| D9:C400 | [Atlas setup](../src/code/atlas.asm) selects D9 at 0463 after loading C400 and length 16A0. A timed atlas fixture checks each VRAM byte. The snapshot on the immediately following instruction still shows the old values in Mesen. At 0475 all 181 four-plane tiles agree including 117 trailing blank cells. The 1,376 zeros starting at DAA0 remain opaque. |
| EB:F0D5 | [Staff DMA](../src/code/staff_video.asm) sets fixed source, mode 1 and count FFFF. An isolated call after marking the last word  A55A clears 65,535 bytes and leaves A5. The zero is one typed constant with a reader. It is unavailable as padding. |
| FE:38CF | [FindArtClass](../src/code/menu_art_list.asm) skips the first byte. Its D4 count and 90 local action comparisons have a [typed owner](../tools/resources/boundaries.py). An absent 09 reaches 39A4, a test tag in the last local byte stops at 392A. The remaining 122 comparisons still belong to WeaponMasks and SparkWeapons. FE:38CF remains open. No assertion that this was intended as a valid sixteenth category. |

The matching link now has 10,527 owners, 3,107,405 structured bytes (+5,884), 18,763 duplicate bytes (+1,088) and 626,812 opaque bytes (−6,972). CPU and SPC measures did not change. The new three families have 183 records for a total of 30,592 in 488 families plus 937 secondary views in 23 families. Counts do not imply edit safety. The 507 residuals comprise 434,119 private bytes in 186 intervals, 160,715 FF bytes in 163, the 580-byte compressed map, a 30-byte credit and 31,368 other bytes in 156. Zero proven free padding. All 93 remaining apparent long transfers occur in 52 private payload spans. No new execution claim.

**Storage with unresolved purpose.** D8:DC00 gives 2,048 decoded bytes and exactly repacks. The two immediate DC00 operands found in FF are masks at 18FE and 1E30. The known source directory does not point here. CD:0C21 as an immediate in C4 is the destination of a WRAM move. DC:FCE0 agrees with multiple isolated tiles on a single set bit, too little evidence to assign a specific copy relationship. Keep repeated bytes, the 44 bytes after the D8 candidate, the ED heading suffix, the FA zero regions and other [unresolved intervals](../analysis/dispositions.json) private. The new-game copy still reads 126 bytes in six such spans. A fallback digit references FA:B225. Forced strip selectors read 384 distinct bytes inside an FF run. None of those intervals is freely reusable.

### Cross-owner tests

[Current decisions](../analysis/resource-review.json) retain all 14 [earlier questions](../analysis/resource-issues.json). The [tests](../tools/review/limits.py) use the following distinctions.

* The **unassisted title loop** executes the 809 script sequence at FC:0CB9..0CC1. At 0CBD it requests battle F2. [ReadEncounterWaveFields](../src/code/battle_parameters.asm) reads eight bytes of F3 and **four of F4**, correcting the earlier F3-only interpretation. The fifth F4 byte at 8BDC is zero. SelectWaveScript returns FFFF and the demonstration advances to F3 without calling TryWaveRefill. The probability byte at 8BDB is also zero. All 30 distinct reads are checked in both images.
* **Staged map** replaces map 0256 with 0175 during the controller stairs transition. Descriptor 775F keeps the 64 × 128 extent even after a 64 × 64 primary patch. The cells reader touches every address BDDE..BE97, including the first 20 bytes of MapLayers/34BE84. Isolated checks verify both grid sizes. The ten other exceptions concern local command 10 exit indices beyond their descriptor's list. Paired calls through C1DF with saved Y stop before the fade. The computed pointers and first flag reads all land inside a following descriptor. Two hypothetical destination IDs exceed 895. These probes establish neither a walkable trigger nor a safe exit.
* **Assisted ending** uses the pair entry from AE4. EA:9FF8 consumes 116 bytes also owned by D9 tiles. The [symbolic producer](../tools/resources/conditional.py) predicts all 12,288 bytes including 126 inherited and 765 untouched. 3,446 differ from pre-call state. VRAM at byte offset 8000 matches after DMA. Keep the other 5N seed tests because inherited content can change in another context.
* **Isolated presentation** dispatches the fourth appended record of E9:C89B through C1:3A66. Its embedded 24 operand at E9:0124 selects FxStop, changing AF to 2F. The C1 test window is 6000..9FFF to leave both the handler and descriptor table intact. The second EA:C226 row stays inactive. E9:5DF7 and 67BE use B8 from the following opcode as a packet selector. Both yield 12 tracks with actor FF or 13 with actor 03. Appended command bytes and actor IDs match independently.
* **Isolated graphics** tests all 16 extended menu selectors, proving 64-byte spacing but a 127-byte read span, last byte ED:C67E. On both sprite lists, four attribute combinations and both vertical modes agree on OAM including the high table. Wrapped coordinates bring each normally clipped shared piece into view. The two excess caption writes hit 7F:B959 and B95B. The following 16 × 16 tile converter replaces the entire 16 KiB upload source before its transfer.

See 6H–K for coupled readers, saves, dialogue and timing, and [the remaining investigations](#exceptions-and-next-investigations) for follow-up after these checks.

## 6D · Source review

`make source-review` scans the complete include sets offline. The detailed JSON under `build/phase6/source-{cpu,spc}.json` gives declaration locations, token uses, equal-valued constants, case variants, instruction and comment counts, branch targets, weak names and unannotated literal candidates per module and subsystem. A duplicate symbol, missing simple branch destination or stale [long table base](../src/rom_tables.asm) fails. Equal values are advisory because lifetimes and address spaces differ. The scan is lexical. It cannot infer the meaning of immediates, indexed offsets or computed targets. WLA, opcode checks, linked symbols and the transfer review remain authoritative.

At the 6D checkpoint all 198,317 CPU listing addresses and instruction sizes agreed with 5N. All 3,341 primary SPC instructions assembled and the ten overlapping entries still decoded. The ROM matched. 493 CPU, table and declaration files and 11 SPC files had no case-only collisions. The 69 replaced local CPU names describe control flow in hero setup, trade gauge resolution, action and reaction binding, and the track dispatcher. 62 SPC names cover DSP state, echo delay, resumable port transfers and voice cleanup. Six new store-site labels tie self-modified operands to their instructions. Names do not confer contract or execution credit.

* The 315 literal long accesses to bank-zero PPU and CPU I/O now use [register names](../src/hardware.asm). The caption VM uses an absolute bank cursor. The 34 long table bases link callers to physical resource families even across object files. Offsets still denote bytes. A base is no guarantee of an in-range read. Long literals dropped from 2,398 to 1,377.
* [Hero setup](../src/code/hero_traits.asm) distinguishes the star preview clock at 3D86 from the later weapon row at the same address. Nine physical rows hold five star names then four blanks. Template offsets 28 and 2A agree with the member encoder. [Shop code](../src/code/shop.asm) exposes stack size, count and sentinel. [Presentation](../src/code/effect_tracks.asm) distinguishes descriptor yield from slot activity despite a shared mask.
* The audio review covers executable driver logic only. [Transfer code](../src/spc/transfer.asm) patches the addresses of the port stores. [State code](../src/spc/state.asm) disables echo writes while changing delay and counts a nonzero timer sample once in the polling loop. Music and samples remain private.
* Keep the single generator for the opaque, data and resource wrappers. Its bank, origin, forced section and optional start/end symbols derive from the ledger. Their many repetitive INCBINs earn no credit themselves. The data build separately checks the typed records, copies and SPC listing. Retain the small direct assembly tables, whose reader-side addresses are already checked.
* 9,240 CPU and 284 SPC local names still match the relative-address or placeholder heuristic. A relative branch label can be useful even when it has no independent purpose. Keep unconfirmed immediates, bank bases used with different cursors and shared scratch storage explicit. Revisit them with the routine and memory indexes. Do not translate weak-label counts into an undocumented-function count.

## 6E · Routine contracts

[Routine guide](routines.md) · [Additional contracts](../analysis/routines.json) · [Validation](../tools/review/routines.py)

55 CPU contracts cover 2,150 physical bytes of 434,412, up from 18 and 458. Every CPU subsystem has at least three. Nine driver contracts cover 237 of 6,912 bytes, including the alternate reading at 13EF counted once. Five have observed entries and four are static. All 55 CPU contracts have an observed entry mode. Across both processors the union is 2,387 bytes. Named destinations, 42 internal CPU entries, 3,418 explicit cross-section transfers and continuations, and static call graphs are indexed separately. Check the `groups` breakdown in `build/phase6/routines.json`. The guide links interfaces across subsystems, with examples of conditional returns, tail dispatch, register lifetimes, nested calls and active-slot requirements. Keep the rest of the graph outside contract credit.

## 6F · Memory architecture

[Memory guide](memory.md) · [Layouts](../analysis/memory.json) · [Access audit](../tools/review/memory.py) · [Actor oracle](../tools/review/snapshots.py)

The audit joins the 77,327 access and move instructions to source, widths, bank contexts and pre-instruction samples. All 3,631 original aliases in use remain referenced. The new star clock and six previously unused names for slot, trade and battle operands bring the count to **3,638 used of 3,683 definitions**. This file includes sLastSlot in SRAM and bank-zero mirror addresses. It is a count of source symbols, not distinct WRAM locations. Of the 3,638, 2,953 have a sampled unindexed base. No one name resolved to multiple normalized bases in these samples. 45 unused definitions remain searchable with their original spellings. Keep them as unconfirmed leads. In particular a named mask base need not appear as a memory operand.

31 checked layouts contain 172 non-overlapping field definitions within their respective views. Six repeat a record at a stride. Thirty fields are masks or bit storage. Four pairs of views have intersecting extents. 131 fields have sampled CPU base evidence. Others include driver registers, immediate address constants and snapshot fields. These metrics measure different properties. The new isolated actor round trip checks 5,640 bytes per image including two entire packed and expanded arrays. The task 3B canary result is included in [the active native review](../analysis/native-review.json). It does not prove a naturally active slot-zero task 3B.

Twelve direct pages were seen. All 33 TCD and 110 PLD sites are indexed alongside DBR changes, pushes and block moves. 150 hardware byte addresses are represented by sampled operands including both lanes of word accesses. An additional 44 raw long mailbox literals now use bank-zero names. Long literal count after 6F is 1,333. Physical coverage is unchanged. SRAM mapping in this step concerns the codec. Session and emulator exchange are separate checks.

### Opening and hero capture checks

The next cold replay reached Monika's FC:1943 after the historical frame 9800 cutoff. [The hero probe](../tests/mesen/heroes.lua) still samples 9800. It now observes through 9825 within the following wait and requires the same event sequence through FC:1950. This keeps the original state test separate from the event timing test.

The original repeated legend scene can legitimately match its previous appearance pixel for pixel. Other samples differed in 81 wave pixels. The [replay](../tools/story.py) now requires two distinct frames on **each** visit to 805, at +480 and +500. Check D77C against the animation timer, D813 + twice the phase against the HDMA pointer, the scanline control and the FFF4 scroll. Unrelated scenes must still be distinct. The six cold shoreline traces showed 11,830 differing pixels between adjacent states as BG1 advanced from F1 to F0. Check each of frames 477–483 against four pinned full-frame images in sequence, require both central states and require frame 480 to show one of them. Retain both full central images for exact paired comparison. Both installations passed loop and skip. Animated differences remain in the route reports. The primary suite passed all 15 story pairs. See [negative controls](../tests/test_schemas.py).

## 6G · Resource reference

`make schema-review` joins 488 physical families with 23 assembly views. It checks 30,592 primary and 937 secondary records including the three new families. There are 1,382 top-level fields and 1,212 distinct nested paths including array elements. The checked descriptions cover 268 top-level fields across 51 families and 94 nested paths across 22 families. [The reference](formats.md) distinguishes these from 1,537 encoder-mapped scalar paths across 333 families. A mapped field can still have unknown semantics. Coverage of individual bit positions is tested for gaps and overlap during those encodings. None of the physical or secondary record bodies straddles a bank boundary. Fifteen families span multiple banks.

Of 1,774 distinct layer and cell source records, 161 have repeat uses and 158 have more than one descriptor owner referring to them. All 896 logical map IDs resolve once. Separate tags record every source offset and patch. The new [strict parser](../tools/resources/strict.py) rejects duplicate keys and nonintegral JSON syntax and compares nested booleans separately from integers. The record writer rejects malformed children and terminator collisions. Additional checks bound hero row, starting school, skill and weapon selectors and lock the header shared by scenarios 15 and 16 decimal. The historical HeroSchools.star key compares F052. HeroSpecialties' last skill offset reaches F030. Both exceptions remain visible.

## 6H · Editing

[The workshop](editing.md) tested 15 additional fixed IDs, distinct from the 13 older proofs. The 28 include a fixed-budget recompressed dictionary map, a pre-existing plane run edit and representations owned by assembly. The menu trial covers two **additional** IDs, one bounded resize transaction and one actual change of start address. Its directory update is a dependency. Two separate event edits remain outside those 30 resource IDs.

* Encounters/0000 scale, Enemies/0020 HP, player and enemy action 0001 power, Armor/0061 weight, MemberTemplates/0001 strength at both progression extremes, ChanceCurves/000A at equal levels, Troops/0003 defense, Orders/0004 uses, Firms/0001 weight at two levels and StaffPositions/0001 line X reached their expected reader outputs. The additional CLI power trial at four also wrote and re-read a private copy and its inverse.
* MapCells/170BA6 changed the single square at (26,47) in both 32×64 grids for maps 104 and 586. The harness loads both original descriptor pointers. The terrain bytes stay fixed. FieldPalettes/0000 changed three rows in each of color sets 7 and 9 under layout zero. BackdropMaps/0000 changed one dictionary byte at displacement 444 and one expanded tile. JapaneseFont/0350 changed a single staged bit in label 0006.
* MenuStrings/0006 and 0007 changed from four and two bytes to three each. The stored pointer decreased by one. The only other changes were three adjacent text bytes and two checksum bytes. The neighboring labels still staged identically.
* The original event 846 test still passes. On the second event path, 401 at FB:08DB changed one question mark to an exclamation mark. Of 177 controller observations only the glyph and font lookup differed after removing frame numbers. The 25 changed pixels within the prompt reappeared 16 lines higher in the choice view. Both box fingerprints and the identical outcome screen are checked. All new trials restored the original digest. Isolated reader calls demonstrate the tested effects, without establishing whole-game safety.


## 6I · Gameplay

`make gameplay-review` runs [24 paired cases](../tools/review/gameplay.py) beyond the core suite. The historical ten input groups remain independently reproducible. The extended report is `build/phase6/gameplay/report.json` and the per-PC evidence is `starts.json` under that same directory. A PC hit in a sampled bank is evidence for that instruction alone. Coverage is bounded by callback ranges. One run may see a different number of instructions from another. These are measurements from the first reviewed run.

| Input | Cases | Observed CPU starts in group |
| --- | ---: | ---: |
| Cold controller | 10 | 1,074 |
| Staged room | 9 | 19,421 |
| Staged forest | 2 | 761 |
| Other assisted | 3 | 10,966 |
| Union of extensions | 24 | 31,662 |

The 69,716 instruction bytes include 4,700 bytes at 2,184 starts outside the prior 104,682, bringing the combined sample to 106,866 starts spanning 233,605 bytes. 73 more indexed entries were hit. None required an ownership change. The controller group measures [formation](../tests/mesen/formation.lua) instructions. Specialty watches exact writes without adding CPU coverage. None of the extension counts credit the isolated calls in 6B. A second pair for each army checkpoint tests reproducibility without additional credit.

* For each protagonist, follow the chapter, check the request chain and party, inspect the second member's equipment (first if solo), enter formation, navigate, accept and return to the field. Six-member parties change formation 10 to 9. Mikhail's two-person and Katarina's solo cases keep 29 and 31. Check identity, funds, bag contents, persistent attributes, the C5 → C2 handoff, NMI vectors C5:F3C5 → FE:A032 → FF:00B1 and the entire 512×478 and 256×239 views. The three monitored ranges provide 159 distinct conditional outcomes on 104 sites. At 55 both outcomes occur. Each observed successor is checked against the branch displacement. This does not measure every branch outside the probe.
* [Specialty](../tests/mesen/specialty.lua) wraps from zero to eight with Up. Both routes reach event 846. The last entry really increments F030. [InitializeMemberTraits](../src/code/member_template.asm) overwrites the byte after the preview, explaining why it isn't a permanent WP bonus. [The roster relay](../tools/characters.py) removes a middle reserve entry and follows the aliased recruit chain 33 → 18 → 40.
* [Spell counter](../tests/mesen/counter.lua) stages funds and school state. Paying exactly 300 buys AB. 299, a full book and declining school replacement all leave the player intact. Confirming removes B2/B3. Track the live book and JP after leaving the menu. [Award](../tests/mesen/award.lua) plays through a forest battle, changes the action category and draw index at award entry and checks every roll and field transfer for all five participants. Member 4 gains the first school level or max JP. The latter path crosses C2:DD35 and reaches index 423. Neither input proves the ordinary frequency of such an award.
* [Court and commerce](../tests/mesen/review_routes.lua) bracket the 100,000 proposal gate by one unit. In trade, drive the gauge by controller after assisted entry. Check the disappearance of 86 and 105 before the purchase of firm 89, payout, rank 40 → 41, 95 competitors, cash 1,847,727, valuation 2,221,727 and next negotiation for 86. The bracket draw and Zweig lesson both return to map 193 through different battle outcomes.
* The [army drill](../tests/mesen/drill.lua) starts with 20 and 30 soldiers. Two independently created states yielded 5/10 and 6/20 at frame 13,800. The first 256 random bytes matched. At C3:5C54 against EF:9967 (20), frame 9,211 used index 179 and 63, while 9,210 used index 105 and 5. Replaying **each state on each cartridge** reproduced the state-specific casualties and complete instrumented transcript. The random cursor advances at different times. Earlier timing provenance remains open.
* Assisted AE4 with three members calls 885 three times, adds AEB/AEC, holds five panels, checks 1,089 VM steps, 100 requests and all 18 staff pages and 63 lines. The first pair agreed on script, callbacks, all 8,150 sampled PCs and the first credits page. It differed at movie 9500, all five panels and the final screen. The last three panels and credits were two frames earlier on one run. Render comparisons stay separate from outcome checks. See 6K for the common-state test.

The report ranks unobserved entries by references and indirect sites by table size, then lists cold blocks per subsystem, single-outcome branches and declared reader blocks with no sample per family. First pursue BlendPictureBatch (41 incoming records), ResolvePartnerTotal (39) and RandomRange (30). Extend probes to C1 and C2 call boundaries and C3:BBE9, 4A18, 55B6 and 611E. Exercise action and animation consumers with selected partners and army commands. The first run left 2,311 indexed entries and 61 indirect sites without samples. A block hit alone cannot demonstrate a specific data access.

## 6J · Save interchange

Run `make persistence exchange`. [The original suite](../tools/persistence.py) exercises blank media, three slot selections, overwriting, cancellation, invalid checksums, erasure and full-slot checksums. [The exchange suite](../tools/review/exchange.py) passes only temporary SRAM from a writer to a new process running the **other** cartridge. No savestate crosses the load boundary. See `build/phase6/exchange.json` for digests, field summaries, screens and snapshot differences.

[30:6000..7FFF](../src/data/save_slots.asm) spans exactly 8,192 bytes. Offset zero survives these paths unchanged. Offset one supplies the initial cursor, `(value+1) & 3` with zero changed to one. Successful save and load store the zero-based index. 6002..6AAB, 6AAC..7555 and 7556..7FFF contain the three 2,730-byte slots. [The service](../src/code/save_codec.asm) masks with 03 but the table has no fourth entry.

| Relative slot bytes (hex, inclusive) | Input before save | Behavior |
| --- | --- | --- |
| 000..001 | index + 1 seed | Sum 341 groups of four little-endian words, discarding carry between groups. Store after payload. |
| 002..0F7 | F000..F2FF | Six × 41 compact bytes. Inactive positions carry reserve rows beginning at F951. |
| 0F8..104, 105..168 | F300..F30C, F30E..F371 | Skip subsecond clock F30D. Name, play time, party, money, formation and bag. |
| 169..1D4, 1D5..1E4, 1E5..1EC | F372..F449, F44A..F459, F45A..F469 | Low nibbles in pairs, then sixteen full bytes, then pairs again. |
| 1ED..2E2, 2E3..6D2 | F46A..F55F, F561..F950 | Progress and events. Skip F560. First 21 reserve records at stride 48. |
| 6D3..6ED, 6EE..7A4 | FA41..FA5B, FA49..FAFF | Second copy wins across 19 repeated bytes, including firm holdings. |
| 7A5..AA4 | FB00..FDFF | 32 [field actors](../src/code/field_snapshot.asm) at stride 24 including position, task and resume state. |
| AA5..AA9 | 7E:4E83..4E87 | Inherited buffer contents, summed but skipped on expansion. |

Independent length and carry calculations agree with the original codec. Both directions restored Katarina in 25F, Mikhail and Khalid in 262 and Julian's six-person party in 250. The test checks the load buffer, every expanded run and the repacked active and reserve members. Each route moves eight pixels right, opens equipment, selects a second member when present and checks party, gear, bag, funds, flags, formation, progress and holdings again. Menu entry compacts live items and canonicalizes zero-count bag entries to FF/00.

[Controlled cases](../tests/mesen/exchange.lua) give offset zero a marker, set the slot byte to FE, change the bag quantity and give the two copies of FA49 conflicting values with a valid sum. Only quantity and effective holdings changed in the monitored attributes. [A five-byte marker](../tests/mesen/family_save.lua) immediately before packing survived intact in slot zero. The ordinary first saves sampled FF there. This does not establish a guaranteed initializer.

Timing of damage matters. Flipping the last payload byte after selection at C5:EE1A produces A=1 at EE1D, but the restored status still has Z set. Execution continues at EE1F and the checked party loads. No such fault was injected on the ordinary routes. This explains why validating the preview before loading is important. Preserve this behavior on the matching branch.

## 6K · Independent core checks

`make cross-core` runs the [region test](#6b--native-evidence), SRAM exchange and [independent playback](../tools/review/platforms.py). Set `SFC_CORE` to the absolute path of a trusted Snes9x libretro library. Set `ACCURACY_CORE` for the additional bsnes2014 Accuracy run. No frontend or user preferences are loaded. The worker accepts software video only and requires 8 KiB SRAM and 128 KiB WRAM. Snes9x exposes 64 KiB VRAM too. See `build/phase6/region.json` and `platforms.json` for versions, binary digests, region, sample times, frame hashes and differences.

* Snes9x 1.63 af870e0, NTSC default, software RGB565 at 256 or 512 × 224, controller port 1. Both cartridges play the three opening routes, write, restart and load in both directions across Mesen and Snes9x. Every Snes9x cartridge pair agrees on saves and sampled pictures. bsnes2014 v094 Accuracy 3c1394e (512 × 224 XRGB8888) independently loaded the three-slot Katarina file, moved, selected equipment and left the file unchanged on both cartridges. The separate bsnes library returned zero bytes for both requested memory buffers. It earned no verification credit. These tests use local binaries and do not certify physical hardware.
* The first Snes9x and Mesen Katarina sessions produced identical full SRAM. This is not universal. Independent cold runs differ in moving actor snapshots and therefore sums. Compare each file to its own live state, account for every changed byte by row and field, and reject changes outside that region or to actor presence or graphic. The first alternate environment differed from the first Katarina file by 24 bytes across the three slots. Preserve the individual file hashes.
* Snes9x was already in combat at frame 9,800 on one continuous forest route. Open the save menu from 9,500 instead. On reload, waiting until 840 for Select lets a roaming enemy interrupt the transition on one Mesen-produced file. Both Snes9x cartridges still used FF:00B1 at 841, switched to FF:9614 by 860 and to FE:A032 by 900. Another file reached C5:F3C5 on both cartridges. The same late inputs succeeded on Mesen. Retain the late experiment, then move the entire input sequence forward 180 frames for reliable cross-session equipment checks.
* With the same Snes9x-written files, the first Mesen comparison at frames 720 and 810 differed in persistent WRAM only at the live subsecond clock. Entering the menu can refresh the actor snapshot. Visible pixels at the nominal frames differed by 15/15 (room), 661/890 (forest), 1,464/822 (court), and 64, 32 and 64 respectively per 512-wide equipment field. Scene and state agree. These screen deltas are recorded, not declared equivalent. Comparing adjacent frames yielded complete matches in the room and court. Moving forest actors and small equipment-region differences remain timing or rendering questions.
* [The cold timing probe](../tests/mesen/synchrony.lua) observes NMI entry, DMA writes, HDMA enable and every ExchangeApuToken return. Reset WRAM varies on Mesen and showed 55 on Snes9x. Watched fields were clear by frame ten. At frame 180 the number of completed exchanges varied with boot state. By frame 480 all 8,909 returned the expected incremented seven-bit token and restored P. The two cores agreed on the sampled command buffer. This is a CPU-side protocol observation. It does not compare sound output or trace internal Snes9x processor flags.
* Compare the entire visible areas at RGB5 precision. At frame 480, 49,152 VRAM bytes agree. At 1,280 and 1,300, 54,272 agree. The remaining bytes match **each core's own frame-one VRAM** in two explicit intervals. Snes9x begins with zeros while Mesen varies. The wave uses HDMA mask 08, cursor FC:09C9, scroll FFF4, phase `(tick >> 2) & 15` and table pointer `D813 + 2 × phase`. All 26 cold captures per image matched a Snes9x picture within four frames in the investigation. The automated search is bounded at eight, retaining all matches. It separately matches scroll, cursor, tick, pointer and phase. Their intersection contained 21 and 20 simultaneous matches on the reviewed pair. A delayed frame publication and a shifted game clock are different measurements.

### Common-state animation comparison

`make animation-review` uses Mesen and `SFC_CORE`. [A single unedited NMI](../tests/mesen/phase_seed.lua) before the first input supplies each pair. [The observer](../tests/mesen/matched_phase.lua) compares the entire logged sequence, including CPU samples, DMA count and mask, scene and staff cursors, NMI vector and each sampled byte of VRAM, CGRAM and OAM. The four endings use the documented assisted entry. The title loop receives no assistance. Its first FF:3423 occurs before the checkpoint, at frame 38 on the reference cold run. Compare the cold sequence independently and then every recorded scene, request and VM operand from frame 60 onward.

| Paired replay | Checkpoints | Different nominal frames on this run |
| --- | ---: | --- |
| Two members | 9 | movie 9500, end |
| Three members | 10 | movie 9500, panels 2 and 4, end |
| Convoy | 15 | movie 9500, panels 6 and 8, end |
| Direct staff | 19 | None |
| Title loop | 14 | shore 477, 480 and 483, both early wave samples |

All 67 logged state comparisons agreed. Fifteen framebuffer comparisons differed at the requested times. The three delayed end images matched at the next read. All 18 static staff pages matched directly. The seeded shore image at 477 on the rebuild matched Snes9x 472..474. Compare all seven 256×239 images including borders, with Snes9x color expansion and blank border rows checked against the four existing references. Keep the original cold pin and ordering checks. The private report retains the moving frames that do not agree.

[The additional sampling experiment](../tests/mesen/review/cadence.lua) fixes the same pre-input state and reads all 24 buffers at 9488..9511 twice per image, with eight full video-memory checks per run. All four non-picture transcripts agreed. Pair one shared no exact images, pair two matched 23 of 24 times. Original one and rebuild two matched all 24. The two rebuilt runs shared **zero** exact images. This variation can occur with a single cartridge. The buffer can repeat across multiple callbacks. The experiment does not distinguish host presentation timing from unsampled PPU behavior. A hardware capture remains desirable. Use `build/phase6/animation/report.json` and `cadence.json` to inspect all trials. Do not substitute the most favorable pair for the first result.

## 6L · Build and verification

* [The matching build](../tools/build.py) gives the WLA objects separate versioned keys. Main uses the assembly includes. Opaque uses the verified input, ledger, generated source and memory map. Data also depends on the Python producer tree, Japanese tables and SPC source. Relinking and the physical audit always run. The top-level receipt includes the core tools, including [the room phase check](../tools/menu_phase.py). Separate review utilities do not produce stock objects. Rerun `make review` after changing them. [Independent comparison](../tools/review/repro.py) hashes every artifact and normalizes only the date line in WLA listings.
* Check the receipt schema, exact product set, file digests and object keys before reuse. `progress` rejects a missing listing. `match` regenerates it without reassembly. A corrupt archive invalidates data.o. Suspect objects are replaced only after verification. [Rebuild tests](../tests/rebuild.py) also break a reset operand, replace an instruction with a raw byte and omit a terminal FF. The raw directive loses instruction credit. The omitted byte fails even though linker fill recreates the expected image.
* An exclusive OS lock prevents racing publishers. Each verified file replaces its predecessor in the same filesystem, with backups retained until the new manifest is written last. [Injected I/O and keyboard interruptions](../tests/test_publication.py) restore the old files. A forced process kill can leave temporary files or a partially published set without a valid manifest. Run `make match` again. This is local recovery, without a crash-proof filesystem transaction or protection from a malicious cache. Keep builds serial within one workspace.
* [The Git guard](../tools/check_files.py) checks index object IDs, types and lengths in one batch and prunes private trees before walking. Elapsed time here fell from 5.583 to 0.559 seconds on the same worktree. It still checks staged contents separately. An isolated `make ci` passed without ROM, build tree, WLA binaries or emulator on PATH. It ran 311 synthetic tests, the source scan and guide checks. No network step is part of any build.
* In the first regression after the cache changes, cold matches took 16.264 and 16.367 seconds. Reusing all three objects took 3.002 seconds. Recovering a missing listing took 2.853 seconds. A corrupt archive required 14.156 seconds. Measurements include the Python process and checks. These are samples on one host and vary under concurrent test load. Cold emulator coverage costs substantially more than WLA. The controlled alternative build, complete core regression, export and comparison with 328 supplied capture receipts took 6m48s on this machine.

## 6M · Developer usability

[First build and first change](walkthrough.md) follows C2:B77B through the action schema and reversible power edit. It then demonstrates an out-of-domain failure without a cartridge. [The guide check](../tools/review/guides.py) checks project-local links, heading anchors, examples and Make targets, skipping literal code when reading navigation. External URLs are outside this offline check. The [routine guide](routines.md), [memory guide](memory.md), [format guide](formats.md) and [workshop](editing.md) link to the private generated indexes. The historical reports describe their own checkpoints. The two coverage documents are generated from the current reference run.

For a clean audit, keep the Japanese cartridge outside `build/`, configure the [emulator libraries](#6k--independent-core-checks) and optional [second compiler](#independent-toolchain), then run these commands **serially**.

```sh
make ci
make regression repack accounting
make review
REVIEW_CAPTURE_CACHE="$PWD/build" make second-suite
cmp "$ROM" build/rs3.sfc
```

The final command before `cmp` supplies only content-keyed capture material for repeatability. It still builds from source with fresh objects, a new link and a new private export. For independent controller observations use a separate source tree with no `build/`, run `make regression repack accounting` there and point `OTHER_BUILD` at that output. Run `python3 -B -m tools.review.outcomes` in the first tree. It reports differences in `build/phase6/cold.json` and checks the outcomes associated with every differing PC. A raw coverage difference requires review even when the cartridge matches.

## 6N · Final reconciliation

**Japanese Rev 1, 2026-12-28.** `make regression repack accounting`, `make review` and the controlled second suite passed. The [completion criteria](progress.md#completion) support maintaining the Japanese target and making bounded changes in private experiments. The strongest evidence concerns byte identity, physical ownership and reversible encoding. The largest remaining risks for a change are undocumented caller assumptions, shared storage, timing and the small set of changes actually exercised in game.

### Reproduction and acceptance evidence

The final linked image and the private input compare equal over 4,194,304 bytes. Both SHA-256 values are `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897`. The [independent census](../tools/review/census.py), [outcome comparison](../tools/review/outcomes.py) and [final checks](../tools/review/gate.py) complement the matching build. Inspect `build/phase6/gate.json` after `make review`. It binds the measurements to the current build receipt. Retain the underlying research reports for details and counterexamples. Follow [the reproduction sequence](#6m--developer-usability) to regenerate them.

| Final local run | First clean | Second clean | Warm | Regression, repack and accounting |
| --- | ---: | ---: | ---: | ---: |
| Reference tools | 17.100 s | 17.044 s | 3.150 s | 7m39.826s |
| Separate WLA build, Python 3.11, independent controller captures | 14.283 s | 14.162 s | 2.633 s | 6m57.515s |

Both runs passed 311 ROM-free and 59 private tests, up from 260 and 59. These counts exclude the opcode matrix, four wrap checks, negative builds, Mesen scenarios, edit experiments and extended review commands. Each suite used a mixture of fresh probes and validated capture inputs. The independent cold captures were collected separately before the timed run. Concurrent work and reuse make these samples unsuitable for comparing interpreter speed.

A third, controlled run of the full suite in a fresh source copy reused 328 keyed reference captures. It took 6m56.831s. All 990 build artifacts compared equal after the WLA date normalization described in 6A. All 511 private exports compared byte for byte. Progress, symbols, discovery, both coverage reports and accounting values agreed. Manifest hashes still describe the original files, including listing dates. Individual capture hashes are checked in their own trees and excluded from the cross-tree accounting comparison. The environments share one machine. Tests on another OS and physical hardware remain outstanding.

### What the ledger establishes

* **6A–C.** 10,527 adjacent, disjoint spans cover 64 banks of 65,536 bytes each. The [bank tables](resource-coverage.md) and [5N comparison](progress.md#phase-6--completion-review) account for the increase of two owners. The final sum is 434,412 CPU instruction bytes, 6,912 driver instruction bytes, 3,107,405 structured bytes, 18,763 copies and 626,812 opaque bytes. Structured storage includes 172,693 existing typed bytes, 630 driver table bytes and 2,934,082 resource bytes. The 6,972 bytes removed from opaque storage split into 5,884 re-encoded bytes and 1,088 verified copy bytes. There is no unassigned byte, implicit fill or proven padding.
* No new executable span was established. The independent checks retain all 198,317 CPU and 3,351 driver starts, including ten alternate driver starts sharing already counted bytes. All current direct and indexed targets have source. All 152 indirect sites have evidence and a disposition. No known processor instructions remain in the opaque intervals. Unknown callers, calculated transfers and unobserved execution remain possible. No region was assigned by absence of execution.
* **6D–F.** The source, contract and memory indexes cover the 17 CPU groups and the driver. The 5,221 named CPU destinations and 160 indexed driver destinations have different inclusion rules. Reviewed contracts rose from 18 to 64, covering 2,387 distinct instruction bytes versus 458. See [the interfaces](routines.md) and [the 31 memory layouts](memory.md) before changing a routine. Of 172 fields, 131 have sampled base evidence. The seven additional names used by assembly include alternate uses of existing storage.
* **6G–H.** All 30,592 primary records and 937 secondary views round-trip. Of 571 named consumer entries, 418 appear in the core captures, up from 416 of 569. The checked top-level glossary grew from 39 fields to 268. The [workshop](editing.md) and core proofs together exercise 28 fixed IDs in 19 families, one resize across two more IDs and two event edits. These include checks on staged or isolated readers. The gate replays the recorded byte differences of the new trials against the original, recomputes variant hashes and verifies both checksum words and restoration. General repacking into new banks remains unproven.
* **6I–K.** The eight protagonists, additional branch trials, disposable SRAM exchange and independent playback passed their state checks. Mesen and Snes9x exchanged saves in both directions across three openings. bsnes2014 Accuracy adds a separate load and gameplay check. The post-selection corruption case in 6J exposes an original flag dependency. Preserve the pre-load validation. The 67 common-state checkpoints agreed on logged state. Keep the 15 nominal picture mismatches in 6K visible alongside the repeat experiment.
* **6L–N.** The source-only checks, independent builds, recovery tests, walkthrough and documentation checks cover different failure modes. Run the full sequence after changing stock production or evidence code. A successful link alone cannot certify the private fixtures or explain timing differences.

### Execution evidence by input

The [checked-in core table](coverage.md) keeps the same scenario population as 5N. The figures below combine it with 24 further paired cases. Each row is a union of sampled physical addresses within its input class. The rows overlap. A saved checkpoint reached by controller is seeded. State intervention is assisted. Separate test media and isolated calls receive no cold-controller credit.

| Reference evidence | CPU starts | Instruction bytes |
| --- | ---: | ---: |
| Cold controller | 23,705 | 51,061 |
| Seeded controller | 42,692 | 92,633 |
| Either controller category | 55,895 | 121,204 |
| Assisted | 77,431 | 169,760 |
| Disposable test media category | 3,709 | 8,012 |
| Core reference | 104,682 | 228,905 |
| Additional addresses from 6I | 2,184 | 4,700 |
| Complete reference union | 106,866 | 233,605 |

50,964 starts occurred only with assistance. Across the selected branch windows, 104 sites yielded 159 distinct outcomes and 55 sites took both paths. The paired SPC sample remains 2,063 starts. The full program has many paths outside these windows.

The second cold population covered **104,517 core starts and 228,552 bytes**. In `build/phase6/cold.json` the reference alone contains 137 atlas starts, 19 failed commerce starts and nine army victory starts after taking the union. Before deduplicating across cases the respective differences are 164, 19 and 14. The independent bracket advance adds 16 starts to that case, all seen elsewhere in the reference. Each of these four cases returned identical recorded outcomes across populations. There is no new opcode or size conflict. This leaves a real observation difference of 165 starts and 353 bytes. Keep the reference reproducible with its capture inputs and investigate divergent traces before replacing it.

### Exceptions and next investigations

The [native register](../analysis/native-review.json) closes 10 of 74 questions. Another 48 have narrower bounds and 16 remain open. The [resource register](../analysis/resource-review.json) closes five of 14, bounds eight and leaves the D6:C000 pose-copy reader open. Every outstanding ID has a next test. The historical queues preserve the original question, including interpretations corrected here. Examples include the F2 wave's reads into F4, the slot validation flags, the last specialty preview and the two aliasing track selectors. In the FA:8000 investigation the common-state comparison requested at 6C has now been run in 6K. The remaining question concerns presentation timing after equivalent sampled transfers.

Of the 507 [opaque intervals](../analysis/dispositions.json), 186 contain 434,119 bytes of verified private dependencies. Keep those inputs private. The other 321 intervals comprise 160,715 uniform bytes, one 580-byte candidate map, a recognized 30-byte credit and 31,368 other bytes in 156 intervals. All remain reserved to their existing owners. An isolated decode or a run of FF provides insufficient evidence for allocation.

These priorities reflect the risk to future changes.

1. **Protect changes to text and saves.** Trace conditional FD substitutions and menu tokens through both branches and the next save. Compare the variant recruit normalization and the two projections of shared equipment after a cold restore. Guard the duplicated FA49..FA5B bytes and the inherited five-byte slot tail. A future importer should reject a malformed preview before the flagged load path.
2. **Separate input timing from rendering.** Log the completed PPU frame alongside the transfer queue, raster position and capture callback for the 6K movie window. Repeat the control on identical images and compare with an independent capture. Trace the RNG cursor back to the first differing update in the army drill. Keep cold counts and the precisely seeded regression separate.
3. **Find consumers before changing storage.** Watch D6 on the other protagonists, trace natural 0175 map entries and verify the ten exit spill triggers. Seek the D8:DC00 producer before promoting its stream. Sample FE:38CF and the later comparison rows and watch for extended menu strip selectors. Protect every alias and preserve private audio payloads.
4. **Extend the contract and route samples.** Start with the high-reference entries and army orders in 6I. Add the entry state, exceptional exits and observed caller to the contract register. Pair each new semantic field with an invalid example and a reader test. Keep the 61 unsampled indirect sites in the route backlog even though their static dispositions are complete.

### Readiness and Phase 7 recommendation

| Decision | Assessment | Constraint |
| --- | --- | --- |
| Continued Japanese maintenance | **Ready.** Repeated byte matches, a complete physical map, independent encoders and automated checks give a reliable baseline. | Only 64 contracts meet the documentation rule. Consult callers and scratch lifetimes before changing any other interface. |
| Practical modification | **Ready for the tested operations.** Use a private copy and an explicit difference budget, reader observation and rollback. | Shared records, sequence lengths, packed sizes and cross-bank moves require their own tests. No general free-space allocator is justified. |
| English integration | **Ready for a separately approved pilot.** Keep the existing translation read-only and reproduce its behavior against the Japanese interfaces. | Text growth, font banks, substitution, layout, pointer reach and save compatibility require per-path evidence. A whole translation port has not been validated. |
| Remaster features | **Ready for feasibility research only.** Compare one behavior at a time and define its SFC implementation independently. | Numeric IDs alone do not establish shared semantics. Measure CPU, VBlank, ROM, WRAM and save costs before choosing a feature. |
| Public source release | **Hold for separate authorization and review.** The private build and offline source-only checks provide a starting point. | Audit rights, third-party licenses, source and history, test fixtures, source-derived tables and the proposed release archive. Rebuild from a sanitized export on another installation. No release review or publication is implied here. |

If Phase 7 is authorized, begin with the two name substitutions in event 846 using a separate build target. Record each variant's dependency digests, address map, pointer and text budgets, expected visual changes and rollback. Test the surrounding dialogue, return to field, save exchange and unchanged Japanese hash on every trial. Keep the [translation inventory](inventory.md) as a reference. Defer any shared expansion scheme until the pilot establishes actual space requirements. No English or remaster implementation is part of Phase 6.
