# Cartridge, memory and engine capacity

[Study](phase8.md) · [Bank audit](phase8-banks.md) · [Save assessment](phase8-inheritance.md) · [Proposed work](phase8-roadmap.md)

**Stay within 8 MiB.** The existing translation has enough promising leads to justify a small allocation proof. Current approved additional storage is **0 ROM bytes, 0 persistent SRAM bytes and no globally free WRAM or video range established**. Measurements below apply to the unedited inputs only. New equipment names alone can move a dictionary and change the plan.

See the subsequent [8C1 proof](phase8c1.md) and [reconciled expansion budget](phase8c1-banks.md) for the experimental reservation. The current tables include the [English menu update](english.md#english-menu-update). The return hook uses four bytes in C5 and nine previously reserved bytes in 5D. The available trial windows are unchanged.

## Physical accounting

[The bank table](phase8-banks.md) pairs all 64 Japanese file banks with the 64 English primary and 64 expansion banks. [The audit](../research/space.py) checks the Japanese [claim ledger](../analysis/ownership.json), English physical layout, each interval digest, shared source and replica equality. A difference in ownership is not necessarily a byte difference.

| Bytes | Japanese 4 MiB | English first 4 MiB | English second 4 MiB |
| --- | ---: | ---: | ---: |
| Identical stock under shared ownership | — | 4,037,913 | 1,917,181 |
| Explicit English copies of the modified primary | — | 0 | 133,318 |
| English padding | — | 1,238 | 13,615 |
| Other English owners, including headers | — | 155,153 | 2,130,190 |
| CPU / SPC instructions | 434,412 / 6,912 | — | — |
| Event bodies / ends | 139,257 / 6,144 | — | — |
| Primary resources / explicit replicas | 2,934,082 / 18,763 | — | — |
| Opaque with dispositions | 626,812 | — | — |
| Native and SPC tables, names, teams, battle index, header and vectors | 27,922 | — | — |
| **Total** | **4,194,304** | **4,194,304** | **4,194,304** |

The Japanese link has 10,527 physical owners. See [resource accounting](resource-coverage.md) for distinctions between structured data and opaque material. The English manifest has 27,522 intervals including 1,371 replicas and 311 explicit padding spans. Protect entire headers and vectors (file 00:FFB0 and 40:FFB0 through FFFF), the 13-byte reset area at FF00 in both, both sets of checksum words, all named translations and the [section composition](../english/sections.py) replicas. Preserve still-live original readers. Never classify padding by fill value alone.

### Board model and exclusions

Use [the existing physical decoder](../english/layout.py) and [SNESdev ExHiROM reference](https://snes.nesdev.org/wiki/ExHiROM). C0–FF maps the primary, also visible in upper 80–BF. Expansion full banks 40–7D have upper aliases in 00–3D. Upper 3E–3F covers the final two file-bank upper halves. CPU 7E–7F is WRAM. The bottom halves of file 7E and 7F have no ordinary ROM address. Lower system windows also contain RAM, registers and SRAM. A 16-bit reference retains bank context. A long pointer cannot make a bank-local increment carry. DMA increments or decrements the low 16 bits only. Respect alignment, source stride, split words, fall-through and overlapping readers.

Classify the **1,917,181 stock mirror bytes only**, removing earlier rows before later rows. The other expansion owners do not enter this screen.

| Disposition | Bytes | Decision |
| --- | ---: | --- |
| Hidden low halves | 65,536 | Cannot place runtime data there on this board. |
| Dictionary reserve | 24,576 | Preserve 43:0000–5FFF. [Item atlas](../english/menus.py) already fills C4:CF60 and C5:FC00 extents. Growth moves the entire dictionary. C5:FF70 is live save code. |
| Reset area and observed boundary | 14 | Protect all 13 veneer bytes and 42:265C. Six mirror bytes had positive reference evidence. Protection exceeds the observed extent. |
| Upper windows with aliases | 1,099,596 | Hold pending bank-local, DBR, relative and aliased reader proof. |
| Remaining low 70–7D | 186,318 | Avoid new allocations here given the documented old-core failure. Current dependencies already require correct mapping. |
| Lower 40–6F candidates | 541,141 | 1,497 ledger-bounded spans after the preceding screen. Retain unresolved status until proved individually. |

Contiguity matters. 128 spans at least 1 KiB total 419,426 bytes. Seven at least 8 KiB total 113,217. Three at least 16 KiB total 72,757. Largest 25,718. These nested totals cannot be added. They are pre-alignment and omit pointer, veneer, padding and verification costs.

### What the research actually tested

* **Static.** Start with 198,317 reviewed Japanese CPU starts, retaining four-byte long and long-indexed instructions unchanged at the same positions in English. Four operands target reset at 40:FF00. No retained long-indexed base with a full 16-bit positive displacement interval intersected the three trial spans below. The supporting discovery index has 77,327 access, 4,725 indirect, 1,064 DMA-register, 137 copy, 3,942 transfer and 1,080 base entries. These categories are clues, not a solved pointer graph. The scan misses recomposed addresses, self-modification, DBR-local addressing, carried or wrapped indexing, code changed or added in English and multi-byte reads starting outside a span.
* **Dynamic.** [Mesen callbacks](../research/bus.lua) filter on physical expansion and convert reported bus addresses back to file offsets. Include forward MDMA ROM sources reconstructed from bank-zero 420B writes. Require the reset execution and vector controls, route length, leader, party and field state. Three cold openings touched 38,861 distinct expansion bytes, 38,855 assigned to other English owners and six mirror bytes. No direct hits on padding or replicas here. HDMA, alias register writes, hardware fetch behavior and other play paths are incomplete.
* **Boundary counterexample.** Court frame 10,517 reached 42:265C immediately beyond event 85A's [422000,42265C) placement. CPU returned PC FA:5C30 with P=04 and cursor 42:265B. [Latin compositor](../english/asm/modules/room.asm) `Next` reads a word through DP 78 and then masks to the low byte. The second byte was fetched even though its value is discarded. Treat the fetch as a guard and test other script ends.
* **Substitution.** [Stress test](../research/stress.py) checks membership, mapping and headers before XORing A5 through three windows together in a private copy, resealing both headers, then pairing Snes9x runs. Seven checkpoints for each of eight starts matched on WRAM, VRAM and video, with final saves equal. This is evidence for those sampled routes. Other registers, every intermediate frame, HDMA, audio and late gameplay were not compared. A combined substitution cannot isolate which span caused a future failure.

| Trial, inclusive bus bounds | Bytes | Raw three-byte little-endian matches in the image | Direct bases / sampled hits |
| --- | ---: | ---: | ---: |
| 40:2000–7FFF | 24,576 | 25,382 | 0 / 0 |
| 44:0000–5EFF | 24,320 | 12,292 | 0 / 0 |
| 4D:0000–57FF | 22,528 | 6,584 | 0 / 0 |

Raw byte triples include graphics and instruction boundaries. Equating them with proven references is as misleading as ignoring all of them. **71,424 tested bytes are a subset of the screen.** Do not subtract that amount from live ownership.

**Allocation gate.** Choose one small interior slice. Independently check every address alias, bank register, English module link, local table and boundary consumer, block move, indirect pointer, DMA/HDMA and variable length. Trace candidate reads during the full available gameplay matrix, including failure/reload, menus, battles, special modes and endings. Vary fills independently, add bus traps, require deterministic matches or explain timing drift. Enforce a named reservation and exact allowed differences with negative overlap, bank-crossing, overflow and active-reader controls. Roll back byte for byte. If unresolved references remain, use a proved relocation or shrink the feature. A positive probe without consumer accounting is insufficient.

### Packing alternatives

| Trial | Measured result | Condition for use |
| --- | --- | --- |
| Native-format LZ round trip in Python | PartyFull, CaptainGlyphs and Help 46–4B total 277,804 bytes, compressed to 70,514, gross reduction 207,290. | [Codec](../tools/resources/packing.py) verifies byte recovery. The current consumers may require random access. Prove size limit, independent pages, offsets, scratch, decoder compatibility and menu latency. A 64,000-byte resource cannot simply expand into a live bank. |
| 16-byte dictionary estimate | Per-resource distinct blocks plus two-byte indexes would total 132,374, gross reduction 145,430. | Model only, no native timing test. Reuse an indexed glyph reader where shapes match. Check aligned DMA and references after moving all consumers. Savings overlap the LZ experiment. |
| Shared replicas, padding and relocation | 133,318 replica bytes and 14,853 padding bytes exist. Zero approved. | Prefer redirecting a complete, named, bank-independent owner with proved consumers. A local word, replicated upper-bank call or fall-through can require both copies. Do not spend the same space twice. |
| Additional maps | Round-tripped real SFC map descriptors and unpatched layer sources with matching primary dimensions. For 17 matching target sizes, weighted medians sum to 19,434 bytes before sharing. | Excludes novel art, patches, event bodies and ten large rooms without exact analogues. No automatic remaster-to-SFC conversion. |

Map sample counts and **medians / 90th percentiles in bytes** are 32×64 (75, 415/681), 64×64 (338, 628/1,210), 64×96 (43, 1,297/2,639), 96×64 (33, 1,073/2,088), 96×96 (26, 1,278/1,907). For the ten 128×96 maps, a simple area scale from 96×96 suggests about 17–26 KiB combined. Treat it as a sensitivity check only. Geometry, new tiles and trigger density dominate. Validate by encoding an actual large floor before budgeting the rest.

## Working memory, video and timing

[Memory guide](memory.md), [structured memory map](../analysis/memory.json), [Phase 5 readers](phase5.md) and [native review](phase6.md) supply the lifetime evidence. A free location must be free for an entire operation, including interrupt and overlay readers.

* **WRAM 128 KiB.** 7E:43DE is the 2,730-byte save staging area with shorter preview and unrelated uses. 7E:F000 onward holds live party and persistence, FB00–FDFF actor snapshots. 7E:AD00–AF1F field OAM overlaps combat tracks at AD9E. DP and DBR change by service. Keep a proposed 256–512-byte restart workspace transient at title time, stream individual profiles from validated SRAM if feasible and prove stack/NMI safety before assigning an address. Avoid persistent global buffers. [Save capacity, checksums and format options](phase8-inheritance.md) cover SRAM.
* **7F map planes.** [AllocateFieldPlanes](../src/code/map_objects.asm) derives offsets from primary size. For area A cells, budget two A-byte grids, two A/4 planes and 2A bytes per full-size tile layer. Same-dimension single/double estimates are 4.5A/6.5A. For 96×96 this is 41,472/59,904. For 128×96 it is 55,296/79,872. The latter double case exceeds a bank by 14,336 bytes before other users. Check smaller overlays and the third source separately. Prefer one full layer with reused scenery or subdivide the largest floors. Revalidate collision, warp coordinates, camera bounds, visibility and seam behavior.
* **Bounded native result.** [Grid probe](../research/probes.py) fed compact flag rectangles and run data to the SFC reader for 64×96, 96×96 and 128×96. Mesen returned 55,296 bytes in aggregate across the two tested grids per size, including last row and corner tests. This sum happens to equal the single-layer estimate for the largest layout. It did **not** test a complete rendered map, intermediate WRAM overlap or a second layer.
* **VRAM 64 KiB**, addressed in words at 2116/17. One 32×32 tilemap screen costs 2,048 bytes, 128 4bpp tiles cost 4,096, a 2bpp glyph tile 16. **CGRAM 512 bytes** holds 256 colors, 32 bytes per 16-color palette. **OAM 544 bytes**, 128 entries with [32 sprites and 34 eight-pixel slivers per scanline](https://snes.nesdev.org/wiki/Sprites). The current channel 6 upload can consume all OAM. Preserve the [port and palette rules](https://snes.nesdev.org/wiki/Reading_and_writing_PPU_memory). Reuse existing actors, monster art, palettes, tilesets and fonts. Budget zero additional permanent video storage. Trial a dark palette or window before a scrolling overlay. Test priority masks, overflow, fades, damage numerals and return from battle.
* **DMA and HDMA.** Field word scroll uses channel data at C825/C425, legend channel 3 uses D780. Eight channels are multiplexed. Never appropriate a channel based on a quiet frame. Use existing queues, no speculative visible-line uploads. Keep APU transfers, SPC ARAM and music behavior unchanged.
* **CPU.** At normal NTSC 224-line display, lines 225–261 give about 37 × 1,364 = 50,468 master clocks gross. Approximate refresh alone costs 1,480. At eight clocks per DMA byte that leaves about 6,123 bytes before startup, channel changes, NMI work, HDMA interaction, line variation and guard time. See [timing](https://snes.nesdev.org/wiki/Timing) and [DMA](https://snes.nesdev.org/wiki/DMA_registers). PAL and overscan have different budgets. Moving fast bank fetches from C0+ with MEMSEL active to 40–7D can change six-clock ROM access to eight. Profile actual hot loops, interrupt duration and missed input, especially when adding branches, arithmetic or decompression.

### English DMA sample

Count nonzero-traffic frames only, summing transfer sizes when bank-zero MDMA starts on scanlines 225–261. The busiest destinations were B-bus 04, 18 and 22 (OAM, VRAM and CGRAM). These are start observations, without exact end times. The [private report](../research/space.py) retains per-route channels and destination totals.

| Route | Frames | With sampled traffic | Median bytes | p95 | Peak |
| --- | ---: | ---: | ---: | ---: | ---: |
| Room | 8,100 | 7,346 | 544 | 1,152 | 3,072 |
| Forest | 9,480 | 8,690 | 608 | 1,312 | 3,072 |
| Court | 12,000 | 10,884 | 608 | 1,536 | 3,072 |

No extra per-frame allowance is established. A transfer starting late can overrun despite a small total. Test VRAM and palette updates during blanking, load transitions under forced blank, track peak end H/V and compare against an unmodified cold replay with matched WRAM. Exercise battle effects, long names, dialogs and fade/HDMA concurrently. Measure real hardware before promising timing.

## Engine limits and extension decisions

| Owner | Existing constraint | Proposed path |
| --- | --- | --- |
| [Scripts](../tools/events/symbolic.py), [VM](../src/code/event_core.asm) | 3,072 IDs, 347 empty, 12 groups of 256, 16-bit cursors and ends. Field queue commands 00–0B select an event high byte. Five-byte return entries between D51D and D56D give 16 physical positions before text storage. | Edit bounded existing bodies as data. Empty scripts can be callable no-ops or shared ends. Audit inbound edges, overlapping parses, choices and maximum nesting. New domains require a bank-aware dispatcher and call/return handling. Do not emit 0C as if it were automatically a script page. |
| [Map loader](../src/code/map_loader.asm) and [map records](../tools/resources/maps.py) | 896 F8:0500 directory words, 662 physical prefixes, 47,316 prefix bytes. Reads current and next with fixed bank F8. 1,443 local five-byte exits, 256 globals at FC:FB00. Low ten destination bits leave a theoretical 128 additional indices. | Preserve aliases and flags. Registry 894 already collides, gap 895 is no guarantee. Remap the 27 symbolic rooms to an extension directory with explicit length and bank. Check **all** load, resume, world, exit, collision and save consumers. Local exits are preferable where possible. |
| [Field objects](../src/code/map_objects.asm) and [snapshots](../src/code/field_snapshot.asm) | 2,701 actor candidates with 10-byte templates, inherited fields, condition ranges and task IDs. 32 saved actors × 24 bytes. Peak raw Maze row count 14. | Encode supported actors and local triggers as data. Verify simultaneous dynamic objects, task allocation, skipped templates, camera, respawn and snapshots after reload. High managed event IDs require translation. |
| Chests and flags | 211 chest rows, 256 chest bits, special scripted content. F46A–F4E9 overlaps other state. Neither unused bit counts nor unobserved writes prove availability. | Use a versioned extension for new state. Start with a 32–64 byte allowance for option, reveal, checkpoints, episodes, completion, 48 fragment bits and reward claims, plus explicit migration tests. No new physical chest needed for the known awards. |
| [Gear](../tools/resources/gear.py), prices, shop, crafting | ID byte with FF sentinels. FE:0020 72 weapons, FE:0140 16 shields, FE:0180 128 armor × 9, E0–FF field-use interpretation. 40 shops × 10, 48 recipes, 16 encounter unlock rows. | Shop substitution is data-sized. New accessories require native classification, effect, text, help, menu and persistence checks. Widening every item ID would cross saves, events and UI. Avoid it. |
| [Monsters](../tools/resources/enemies.py), [encounters](../tools/resources/encounters.py) | FE:3F8B 320 × 25, 16-bit HP, mixed selectors including 13-bit transformation IDs plus flags. FE:5ECB 256 pages × 8, 64 six-bit drop rows at FE:678B, 256 encounter entries, 16 enemy layouts. | Prefer encounter-local variants and position tables over global expansion. Keep the ordinary battle service. Verify multi-foe dimensions, compaction, callbacks, XP, drops, spark levels and Yama's native HP logic. |
| [Actions](../tools/resources/actions.py), [party](../tools/resources/party.py) | 256 player and 256 enemy attack slots, 32 formation rows, 96 combinations and 48 templates. Narrow indexes, masks and current/known skill lists depend on these bounds. | Use original actions and positions where verified. Add narrowly scoped execution modifiers with explicit rounding, status and AI tests. No general new skill ID scheme justified. |
| English [menus](../english/menus.py), [room compositor](../english/asm/modules/room.asm), [font and overlays](phase7.md) | 1,280 translated event placements. Span tests and resume comparisons include cursor values and banks. Dictionary growth already has a reserved path. | Emit from the existing vocabulary and script tools, retain layout and pagination checks, update cursor-sensitive assembly and user-facing labels together. Extend data only where the pointer and renderer contracts hold. Validate full-width words, guard reads and all alternate replies. |

## Compatibility matrix

| Platform | Evidence | Remaining work |
| --- | --- | --- |
| Mesen | Existing English routes, new bus traces, isolated Japanese native readers. | Verify expanded SRAM mapping and file persistence, all modified addresses, shutdown and reload. |
| Snes9x libretro | Existing mapping suite, save exchange and new eight paired substitutions on current English. | Verify a new board header, extra SRAM pages and timing on the intended versions. |
| bsnes2014 Accuracy v094 | [Phase 7 investigation](phase7.md) and [assessment](phase7-report.md) show 448 of 3,968 samples wrong on auto-map in lower 70–7D, including an opening crash. The [explicit board](../english/replay.py) passed 3,968/3,968, nine cold saves, six restarts and a 38,000-frame route. | A bare-image failure already exists. Verify an updated explicit board including save size, then test modern bsnes and ares separately. Do not generalize to an entire emulator family. |
| SFC cartridge and flash cartridge | [sd2snes features](https://sd2snes.de/blog/features) lists capacity up to 96 Mbit. A 64 Mbit image fits that size specification. | Capacity does not establish ExHiROM decoding, low-bank reads, 32 KiB battery backing or file flush. Test a recorded board model, firmware, region, real cold reset and power-off persistence. No physical verification here. |

Prefer the existing 8 MiB ExHiROM arrangement, ordinary 65816 and existing PPU/APU. Extra mappers, enhancement chips, audio streaming or exceeding the exposed ROM windows would narrow compatibility. If proofs fail, rescope or relocate verified resources before changing the hardware target.
