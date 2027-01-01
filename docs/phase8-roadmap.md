# Enhanced edition · Architecture and decision gates

[Phase 8.1](phase8.md) · [Rules](phase8-inheritance.md) · [Content](phase8-content.md) · [Capacity](phase8-resources.md)

**Status** — Enhanced 1.0 includes [8F4](phase8f4.md). [Build and play New Game+](phase8d.md) from any healthy Enhanced v5 save. Player review of the [private Phantom Maze build](phase8h3d.md) is complete. The [two story additions](phase8i1.md) are ready for private review. The [quest audit](phase8i2.md) is investigation only. Release builds remain unchanged.

## Product boundaries

| Target | Contract |
| --- | --- |
| `make` | Existing 4 MiB Rev 1 match. Keep Japanese byte ownership, rebuild, script, native, SPC and resource checks unchanged. |
| `make english` | Existing 8 MiB English link and BPS. Preserve exact bytes, ordinary gameplay, saves and current regression controls. |
| `make enhanced` | English source inputs plus approved additions. Separate identity, output, save namespace and ledger. Produce ROM, manifest, symbols, listing, board metadata and one BPS against clean Japanese Rev 1. No patch chain or remaster installation for play. |

### Source and build model

1. Keep `src/`, `tools/resources/`, `english/` and the private translation catalogue as the upstream owners. [Enhanced](../enhanced/build.py) owns the composition driver, dependency manifest, feature-specific WLA-DX code and versioned save codec. Controller fixtures and reader probes live in its tests. Keep research tools and inputs out of the build graph.
2. The [planner](../enhanced/layout.py) consumes the existing English section definitions, relocations and consumers before final placement. Require a disabled-feature link to match English before authorizing a delta. Use deterministic named overrides, with the superseded owner, expected old digest and new consumer recorded. Do not layer arbitrary binary edits over an existing translated ROM.
3. Give each hook one verified instruction range and one owner, including any shadow. Validate PBR, DBR, direct page, accumulator and index width, flags, stack, displaced instructions, interrupts and all interior callers. Use local stubs only where necessary, explicit long calls and matched returns, separate WLA objects and generated symbols. Keep feature choice in composition, limiting conditional assembly to necessary interfaces. Protect Japanese and English even when configuration changes.
4. Define language-neutral IDs for item, character, monster, room, trigger, flag and reward. Generate validated SFC representations and explicit versioned mappings. Separate dialogue, labels, menu widths and graphics from gameplay. Reuse the English renderer now. A future Japanese enhanced build would supply separate strings and rendering bindings. Keep any private editorial inputs in an ignored, fingerprinted catalogue. No extraction of remaster assets during an ordinary link.
5. Require a bank manifest covering every byte once. Reconcile overrides, aliases, header sizes, checksums, replicas, pointer widths, compression readers, alignment, guard bytes, WRAM lifetimes, video queues and save version. Fail on overflow or unresolved ownership. Keep a private build root such as `build/enhanced/` with feature set, input digests, tool versions, allocation report and reversible probes. Cache only with complete keys. Verify warm and empty builds independently.
6. Generate a separate BPS via the existing [patch workflow](../english/patch.py). Reject wrong source size or hash. Apply independently to the clean Japanese image, compare the entire output and both checksum pairs, and check unintended differences against the matched English control. Use a distinct filename and save location even in emulator tests. Protect private ROMs, reference files, captures, personal saves and patches from Git.

## Work packages

Effort is recommended reasoning intensity. Work is a relative **engineering** estimate including tests, not a time promise. One unit is roughly one bounded reader or data change with a native check and regression. Engine changes with new runtime state carry wide uncertainty. Rows can be approved individually. Later goals depend on earlier exit results and the selected scope.

| Goal | Effort · work | Deliverable and acceptance |
| --- | --- | --- |
| **8C1 · Allocation and board proof** [Complete](phase8c1.md) | Extra High · 3–5 | Select a minimally sized interior range from the three [candidates](phase8-resources.md), audit readers and add positive and negative probes. Verify a contiguous initial code budget or named bank-local segments totaling at least 16 KiB, with an alternate relocation plan. Test address aliases and SRAM pages, header metadata, cold save/reload and explicit boards. Report unsupported hardware. No production gameplay. |
| **8C2 · Save transaction proof** [Complete](phase8c2.md) | Extra High · 3–5 | Implement a disposable host model and native test harness for the approved [save sketch](phase8-inheritance.md). Prove source immutability, semantic validation, capacity, interrupted writes, generation selection, migration refusal, rollback and power cycles. Test every slot pair. Limit to 8 KiB rescue if full-board or lifetime tests fail and that fallback is approved. |
| **8D1 · Independent link** [Complete](phase8d.md) | High · 2–3 | Feature-off output equals English, separate paths, conflict and overflow controls, verified BPS application. The identity-only test stays separate from gameplay. |
| **8D2 · Playable rescue** [Complete](phase8d.md) | Extra High · 4–7 | Restart from a valid unfinished donor, choose a different or same hero, save and recover. The independent-slot rules below supersede the original empty-slot restriction. 8F4 replaces the transfer summary with a party preview. Transfer only reviewed wallet, storage and mastery. No clear gate. Include early and late trapped donors, all eight starts, ordinary New and Continue, interruption and reload. |
| **8E1 · Personal development** [Complete](phase8e.md) | Extra High · 5–9 | Apply per-character proficiency, spells, maxima, hero specialties, legal outside growth, first join and reserve paths. Test all 64 old/new leader pairs, LP, never-joined members, full parties and reserves, spell exclusions and compact-to-live round trips. |
| **8E2 · Exceptions and repeated cycles** [Complete](phase8e.md) | Extra High · 3–6 | Resolve Charl, Herman/Black, transformed or locked gear, uniqueness, minigame and formation policy. Compare three consecutive cycles, deaths, alternate openings, story locks, overflow and ordinary recruit/dismiss behavior. Document every deliberate deviation. Finish a local NG+ candidate before expanding scope. |
| **8E3a · Independent saves** [Complete](phase8d.md) | Extra High | Save an unfinished or completed restart in any of three independent slots. Confirm occupied replacements. Exercise all nine pairs, full media, automatic recovery, resets and delayed recruitment after reusing both older pages. |
| **8E3b · Remaster inheritance** [Complete](phase8e.md) | Extra High | Reconcile the supplied build with Japanese and English guides. Verify character development, imported equipment, mastery, formations, army and Trade in repeated runs. Record SFC limits. |
| **8E4 · First save** [Complete](phase8d.md#mesen-first-launch) | Extra High | Confirm first use on a genuinely fresh random board. Refuse suspect saves, recheck after the prompt and cover interruption, overwrite and recovery. |
| **8E5 · Extended play** [Complete](phase8d.md#isolation-and-extended-play) | Extra High | Isolate profiles. Exercise recruitment, battles, repeated saves, both game modes, original ending, credits and reset. |
| **8F1 · Existing items** [Complete](phase8f.md) | High | Developed shield sale and approved Cryptkeeper staff change. Check other sources and the relic reward. Verify Taotie's native recipe and drop without adding the encounter. |
| **8F2 · Four accessories** [Complete](phase8f.md) | Extra High | Names, help, menu, effects, mastery, bag, equipment, storage, persistence and NG+ with controlled grants only. |
| **8F3 · Local integration** [Complete](phase8f.md) | Extra High | Build both ways, audit owners, apply both patches independently, test the nine supported loader configurations and preserve the original outputs. |
| **8F4 · Native New Game+** [Complete](phase8f4.md) | Extra High | Route New Game through the previous-data question, three saves, party confirmation and character setup. Preserve automatic backups, remove manual restore and verify cancellation without writes. |
| **8G1a–b · Map research and art conversion** [Complete offline](phase8g1.md) | Extra High | All 27 rooms, remaster coordinate alignment, editable SFC exports, room and shared graphics budgets, local viewer and fast testing plan. |
| **8G1b2 · Memory art and foreground** [Art approved](phase8g1b2.md) | Extra High | Revised five memories, first-pass scenery over field 592 terrain, dining chair priority and static edge tests. |
| **8G1c · Native rendering experiment** [Complete in Mesen](phase8g1c.md) | Extra High | Verified Floor 11, hub, camera limits, priorities, moving chair crossings, timing and returns on disposable copies. |
| **8G1d · Native walking** [Complete in Mesen](phase8g1d.md) | Extra High | Trial directory, guarded placement, shared pages, real terrain, provisional doors, private Continue starts and cold reloads in three rooms. |
| **8G1e · Storage and event transfer** [Complete](phase8g1e.md#reader-and-event-contract) | Extra High | Forced cross-bank splits, measured bounds, scripted hub choice, cancellation and destination rejection. |
| **8G1 · Map and script extension** [Private test complete](phase8g1e.md) | Extra High | One opt-in image, 27 isolated starts, 54 transfers, Mesen and Snes9x exchange. Story gates use temporary choices. |
| **8G2 · First playable Maze segment** [Private review](phase8g2.md) | Extra High | Anna reveal, hub, Sphinx, first five rooms, Khalid memory, Pale Nymph and necklace, return and checkpoint. Verify before/after Muse, refusal, death, party variants, full bag, save/load and NG+. Re-estimate the remaining floors from this segment. |
| **8G2e–g · [Chapter review](phase8g2-review.md)** | Extra High | Connected controller routes, loss and reload, boss comparison, isolated banner correction and paged event storage verified. See the [subsequent field review](phase8g2-stable.md). |
| **8H1a · [Tatiana and gate research](phase8h1a.md)** | Extra High | Family scene, Taotie, rewards, workshop and relay evidence recorded. No playable extension. |
| **8G2h–j · [Patrols and persistence](phase8-study.md)** | Extra High | Compare prescribed routes with both walks, test eight openings and inventory limits, cost an optional dictionary reader. Review encounter pressure first. |
| **8H1a2 and 8H4a · [Gate and HP probes](phase8-study.md)** | Extra High | Native Gate flag tests and a guarded 65,535 HP experiment. The summit trial now includes the guard. |
| **8H1b · [Second block](phase8h1b.md)** | Extra High | Private playtest through Point 2. Verify Tatyana, the reward paths, Taotie Pattern development, all 39 battle pairs, both seal readings and safe returns. |
| **8H1c–8H2b · [Third block](phase8h2b.md)** | Extra High | Private playtest through Point 3. Scene and railing fixes, fourth Gate, the Boy’s interlude, 52 patrols, Temple, Bridge, Wanderlust and the Expert Ring. |
| **8H2c–8H2d · [Fourth block](phase8h2d.md)** | Extra High | Private through Point 4. Includes English window sizing, scene polish, 46 new patrols, Woodland, Zahhak, Deathshard and checkpoint returns. |
| **8H2e · [Temple and Woodland revision](phase8h2e.md)** | Private review | Correct the stair route, tower outlines, flight and conversation depth. Compare with the preceding Point 4 build. |
| **8H3a–c · [Summit](phase8h3.md)** | Private review | Point 4, Yama at 65,535 HP, Sarah’s memory, Master Ring, repeat visits, loss and NG+ checks. |
| **8H3d · [Integration](phase8h3d.md)** | Review complete | Anna through Yama, all eight leads, gate and relay checks, repeated NG+, original adventure comparisons and capacity. |
| **8I1a · [Fourth Gate dream](phase8i1.md#fourth-gate)** | Private review | Four last-Gate routes, all eight leads, both eastern clues, solo and party rest, vision and return to Lance. |
| **8I1b · [Kyrdlund mayor](phase8i1.md#kyrdlund)** | Private review | Trap and victory history, two or three choices, one-time 10,000 aurum compensation and repeat conversations. |
| **8I2 · [Quest continuity](phase8i2.md)** | Investigation | Review Yang Fan’s timing bits, the circus ticket and jungle state, Muse’s bedside interaction and the two control quests before approving fixes. |
| **8I3 · Battle mechanics** | High | Prioritize Wormhole. Compare the original Rev 1 and remaster behavior for each reported issue. Preserve intentional mechanics and review evidence before changing balance. |
| **8I4 · Recruitment** | Closed | Preserve original recruitment limits, party and reserve behavior. No expansion, record recycling or save changes. |
| **8I5 · Descriptions and optional stats** | Optional | Consider clearer spell and technique descriptions first. Consider showing equipment weight and formation speed only if useful and easy to fit. |
| **8I6 · Final polish** | High | Review forest contact timing, battle sprite limits, item availability, encounter and AI differences, dialogue consistency and storage. |
| **8J · Independent release review** | Extra High · 4–8 | Repeat clean and warm links, all three target suites, independent BPS application, exact differences, recovery, performance, older and current cores, explicit maps and physical smoke tests where available. Publish no private evidence. Report limitations before a release decision. |

### Resource envelopes

The table retains the initial estimates. The [8F4 link](phase8f4.md) occupies **13,790 of 16,384 bytes** in 4D:1400–53FF and **5,024 of 12,288 bytes** in 44:1000–3FFF. The largest gaps inside those windows are 2,331 and 4,608 bytes respectively. Existing English text and graphics have separate owners. Check alignment, aliases, bus traffic and live readers before assigning space. The 24 KiB English growth reservation remains intact.

| Scope | Incremental ROM estimate | Other budget and justification |
| --- | ---: | --- |
| Foundation and rescue | 16–32 KiB | Small native hooks, menu text, validation, reader/writer and transfer masks. Aim for 256–512 bytes of transient workspace plus existing buffers after lifetime review. No new per-frame DMA planned. |
| Character profiles and exceptions | 8–16 KiB | Stream individual records, budget 1,056 bytes per page for 33 profiles. Verify at most one merge per character per cycle. |
| Items and effects | 4–12 KiB | Small descriptors and effect routines plus indexed text. Separately protect the **existing** 24 KiB growth reservation. No additional persistent copies of gear unless approved. |
| Maze geometry and navigation | 48–96 KiB | About 19 KiB of matched medians and a rough 17–26 KiB large-room projection before navigation, splitting, overlays and alignment. Require SFC tileset reuse. |
| Encounters, native changes and progression | 24–64 KiB | 80 guarded compositions plus redirects, variants, scripts and state checks. Start with 32–64 bytes of extension state per page. Include actor safety and 16-bit HP risk. |
| Narrative, staging and extra scenes | 80–192 KiB | At one byte per character the main English window alone suggests 45.5 kB before control sequences, variants, labels and extra scenes. Trial actual text encoding and rendering, including new glyph cost. |
| **Combined working range** | **180–412 KiB** | Excludes large new art and audio, which are outside scope. Add a 20% contingency for fragmentation and integration when planning (roughly 216–495 KiB). |

The upper estimate approaches the entire 528.5 KiB lower-window screen and exceeds the 409.6 KiB present in spans at least 1 KiB after contingency. Fragmentation, unproved aliases, future dictionary needs and actual text sizes can shrink it sharply. Pursue one proved owner relocation or targeted paging if needed. Do not rely on expanding ROM size. Those estimates predate the remaster art study. [8G1b](phase8g1.md#resource-measurements) measured 362,007 bytes of static art and layouts with page sharing. [8G1b2](phase8g1b2.md#cost-and-tradeoffs) brings the model to 374,340 bytes including experimental edges. The [8G1d model](phase8g1d.md#placement) reaches 391,941 bytes with terrain and numbered markers. Verify fragmentation, readers and remaining costs before approving space.

## Risk register

| Severity | Failure and affected goals | Mitigation and next deciding observation |
| --- | --- | --- |
| Critical | Donor loss or corrupt restart, 8C–E | Separate namespace, immutable selection through preview, explicit confirmation for occupied saves, strict semantic checks and two pages per slot. Test interrupted writes, version rejection, failed reload and entire-file loss separately. |
| Critical | SRAM aliases, core-specific mapping and power loss, 8C/J | Independent patterns per page, reverse and alias reads, cold save/reopen, filesystem lengths and hardware power cycles. Use the supported 32 KiB mappings. Qualify any additional board separately. |
| Critical | Live mirror or boundary read, 8C onward | Trap all aliases, classify actual readers, pair independent fill variants against late paths, enforce exact ownership and rollback. Any unexplained touch blocks the range. |
| High | Story lock, accidental recruitment, copied relic or duplicated growth, 8D–H | Fresh story initialization, canonical identities, deny-by-default transfers, separate consumed bits and ordinary replay controls. Confirm no-clear and repeated cycles. |
| High | Engine index overflow, VM corruption, 7F collision or Yama truncation, 8F–H | Bounds and unsupported-mode rejection, sparse slots, battle-local HP, map high-water traces, VM depth tests and validation against independent decoders. |
| High | Hidden timing cost or visual regression, 8D–J | Measure DMA completion, IRQ/NMI and CPU headroom, use original palettes and queues, record deterministic and naturally variable frames separately. |
| Medium | False matches, platform-specific changes or scope drift | Pin source versions, distinguish guides from executed evidence, compare native readers and Japanese scripts, require explicit decisions on uncertain changes. |
| Medium | Translation dependency or private material enters public tree | Keep optional study separate, run file audit, regenerate from private inputs, exclude ROMs, game data, databases, saves and derived patches. |

## Next goal

Pause for [private player review](phase8i1.md#start-here) of the fourth Gate dream and the mayor. The approved [Maze integration](phase8h3d.md) remains separately available. No quest corrections, later work or publication have been approved in this pass.

Review the [8I2 evidence](phase8i2.md) before selecting corrections. The strongest candidate is the mismatch between Yang Fan’s battle result and the field event. Confirm the affected treasure guards first. The [latest capacity check](phase8i1.md#placement-and-remaining-space) leaves 2,748 usable bytes, with a largest span of 206 bytes and all local script IDs occupied.

## Scope decisions for 8I and 8J

**8I3.** Verify Wormhole activation, eligible spells, counters, target, cost and turn cleanup. Investigate evasion learning, shield and status interactions, transformed weapons and Commander Mode unlocks. Check escape and double charging against Rev 1 first. Keep clone techniques intact. Retain Elder Ape and Gel behavior pending evidence. Avoid importing reported remaster regressions in tactics, sword state or equipment duplication.

**8I4 is closed.** The [party code](../src/code/membership.asm) allows six members. The [reserve service](../src/code/reserve_roster.asm) scans 27 minus party size. That leaves 21 reserve records with a full party. The [save tests](phase8-inheritance.md#measured-capacity-and-hazards) confirm the combined capacity. Event eligibility is separate. [SFC recruitment notes](https://w.atwiki.jp/aniwotawiki/pages/14666.html) count all eight protagonists from the start and report that many first-time joins close at 22 counted characters, with exceptions by character and event. Preserve those rules and existing NG+ behavior.

**8I5 is a review only.** Compare spell and technique help against actual effects and available window space. Equipment weight and formation speed displays are lower priority. Leave storage organization, walk/run defaults, targeting, menu navigation and treasure presentation unchanged. Keep three manual slots. Exclude autosave and quick reset.

**8I6 and 8J.** Revisit the [forest timing and battle sprite observations](phase8h3d.md#original-adventure-and-performance) and measure storage before optimizing. Carry the [save workflow](phase8d.md), [inheritance exceptions](phase8e.md) and [item changes](phase8f.md) into production regression tests. Verify the Enhanced patch independently and keep Japanese and English builds unchanged. Physical hardware checks remain open. Publication requires a separate decision.

**Completed goal, 8C2 · Extra High**

> On phase8-remaster, complete only Phase 8C2, Save Transaction Proof. Use one primary agent. Start with the 8C1 evidence, separate 32 KiB board and 16 KiB experimental ROM reservation. Use only disposable generated fixtures, a host model and isolated WLA-DX test cartridges. Test all donor and destination slot combinations, malformed and unsupported data, generation selection and wrap, incomplete writes and reset at each stage. Demonstrate immutable donor bytes, safe rejection, capacity, rollback, cold reload and interoperability on the supported mappings. Measure native size, scratch lifetime, stack and timing. Test import refusal and compatibility without implementing production migration. Document the evidence, gaps, fallback and decisions for 8D. Recheck the unchanged Japanese ROM, English ROM and BPS and existing regressions. Preserve all uncommitted work. Keep sibling repositories read-only and personal files untouched. No gameplay changes, production Enhanced target, commit, merge, push or publication. Stop for discussion before 8D.

See the [save proof](phase8c2.md) for measured results at that checkpoint.
