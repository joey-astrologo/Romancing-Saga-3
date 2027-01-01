# Phase 7 engineering assessment

[Development guide](english.md) · [Investigations and controls](phase7.md) · [Japanese review](phase6.md)

This assessment records the original Phase 7 translation of Japanese v1.1. See the [English menu update](english.md#english-menu-update) for the current patch, checksums and regression test.

## Decision

Use the source-built English edition for private playtesting. Preserve the original Japanese target and use Blackberry as a diagnostic reference. The new linker fixes a reproducible ending hang, a missing set of tournament labels and unsafe storage and accumulator assumptions. The older English image is unsuitable as a final reference for those behaviors.

| Verified input or output | SHA-256 |
| --- | --- |
| Japanese source and stock output, 4,194,304 bytes | `3efa91f18cc6cd012bc213ff421813c113df51e62f68180cc54c782f21616897` |
| Blackberry private control, 8,388,608 bytes | `decd9d7fafe669a68df0338cb7ce60dd8381516642a06942067a2609ad2b506d` |
| English production, 8,388,608 bytes | `44b222d1e104e456519f14ead5803641cd0efb63c402b5ea513f420b4704fedd` |
| Private BPS against Japanese, 2,438,070 bytes | `9eb993a0b05657542f63ba8c9149475e27297ed189e680fbb0118d3c3516dab3` |

See [build, verification and recovery](english.md#build). Reproduce the evidence with `make regression repack accounting`, `make review` and `make english english-regression` after private import. The English suite writes `build/english/assessment.json` with the fingerprints of 58 evidence files. Below, plain report names refer to `build/english/`. The historical inventory, observed producers and campaign checks reside under `build/phase7/`. The [notebook](phase7.md) preserves the experiments and explains earlier failed builds.

## Acceptance by milestone

| Milestone | Evidence and limit |
| --- | --- |
| 7A | Verified stock and independently applied the historical IPS. Remade Blackberry from the isolated source. Traced 138 release pairs, 3,450 archived sources, 343 WLA products and the original owners. See `history.json` and `migration.json`. |
| 7B | Two stock-preserving links. Verified a separate stock ExHiROM control and 9,880-frame Snes9x replay. The production manifest accounts for 27,522 intervals. The old Accuracy auto-map needs a board. |
| 7C | Imported the sealed catalog and 19 resource sets. Verified 1,280 scripts, 255 item substitutions, 1,943 term slots and the source-to-installation join. Private override tests include text, glyphs and dictionary growth. |
| 7D | Ported fonts, proportional names, keyboard and mixed fallback. Verified bounds, live buffer paths, transfer descriptors, name lengths and video memory. Restored both copies of the alternate transfer. See [entry contracts](english.md#source-and-memory-contracts). |
| 7E | Six Mesen paths compare 846 and 401, including two assisted early returns. The arrest reaches matching final party and flags. The reversible prompt edit changes one byte and 58 pixels. |
| 7F | `coverage.json` classifies 3,072 original slots, 2,725 nonempty, 56,022 glyph observations, 556 choices and 17 queued operations. It checks source bytes, branches, speaker overrides, selectors and exceptional views. |
| 7G | Compiled fixed names, art, variable pools, menu/help records and prices. Across 46 three-way model cases, three equipment routes start at controller checkpoints without injections. The other 43 cases are assisted and include special systems. |
| 7H | Escape, victory, normal attack, skill, spell, defeat and four commander scenarios use a forest checkpoint. Tested live and controlled RNG separately. Added 588 isolated combat outcomes per build and three fallback cases per English version. |
| 7I | Verified court and trade calculations, army dispatch, lessons and tournament paths. Matched 22 business routes and 356 synchronous video samples. Twelve additional soldier tests exercise the four inherited training options across all three games. |
| 7J | Rebuilt scene and graphical lettering. Checked 104 epilogue screens across 18 scenarios, 23 Abyss and 76 epilogue handoffs, eight party panels, 18 staff cards and the final logo. These endings use assistance. |
| 7K | Independent Japanese resource and consumer checks in `residual.json`, `coverage.json` and the system scans. Reviewed all 134 partial or control-only comparisons and the prior investigation register. The winning tournament path exposed a genuine omission. |
| 7L | `editorial.json` contains the wording register, 89 historical sections, 765 terms, 16 source flags and 235 live width checks. Keep record 61940 open for a human reading. A private gallery supports further review. |
| 7M | Verified Mesen, Snes9x and bsnes2014 Accuracy with the explicit board, media exchange, rejection, overwrite, reload, unmodified name bytes and the timing exceptions below. |
| 7N | Eight cold controller routes and three longer Julian routes. Separate controller checkpoints, assisted encounters and routine probes. No uninterrupted campaign clear. |
| 7O | Verified all historical differences, current owners and dependency hashes, isolated imports, repeated clean and warm links, suites and patch round trip. See [readiness](#readiness). |

## Physical and historical reconciliation

The stock ledger and original matching metrics remain separate. Japanese retains 198,317 reviewed 65816 starts, 3,351 SPC700 starts, 30,592 physical resource records and 937 secondary records. The 626,812 opaque bytes remain classified as before. The new observation at [C2:C730](../src/code/battle_extra_effects.asm) documents the actor-indexed resistance mask without altering Japanese output.

Use the original Japanese file repeated twice as the 8 MiB **comparison baseline**. In `reconciliation.json` each byte has one status.

| Against that baseline | Bytes |
| --- | ---: |
| Unchanged in both English builds | 6,076,489 |
| Blackberry change retained exactly | 2,293,988 |
| Blackberry change reverted to original | 10,801 |
| Blackberry change revised | 1,427 |
| New change where Blackberry matched stock | 5,903 |
| **Total** | **8,388,608** |

All 2,306,216 surviving historical differences have evidence. All 138 stages contribute retained bytes. The earlier sequence also overwrote 321,188 and restored 36,920 historical values, counting the duplicated lineage at expansion. These transition counts overlap physical locations. Of 54,909 candidate placements, 40,619 are retained, 13,256 superseded, 745 replaced and 289 mixed. Multiple matches can describe one product. The migration inventory has zero unmatched entries. Source assignments, observed writes, placement claims and final bytes answer different questions.

The entire 18,131-byte difference from Blackberry is classified across 152 ledger entries. `assessment.json` gives totals by reason. `reconciliation.json` gives specific boundaries, hashes and changed byte counts.

| Change group | Different bytes | Why |
| --- | ---: | --- |
| Original alternate transfer and shadow | 10,158 | Restore both full 7,680-byte resources. Each had 5,079 differences. Keep the music and audio assets in their private stock slices. |
| Names, keyboard and callers | 5,303 | Relink in EF:60DE–74E4. Check local transfers, long callers, eight skill lists and wallet reads. |
| Mirror and inaccessible residue | 938 | Follow the revised sources and restore the hidden five-byte remnant. |
| Skill list positions and stock guards | 943 | Retain the empty movie frame, adjacent terminators and actor, map and palette data. Blackberry hangs in the victory movie. |
| Wipe and actor lettering with callers | 231 | Move lettering out of live white palette and actor data. |
| Wallet and camp | 148 | Preserve movie/map boundaries and the final troop byte. |
| Zweig | 396 | Install five position labels in the original 512-byte sheet. |
| Spell fallback | 6 | Prevent A8 from decoding a word immediate as an unintended write to 09F0. |
| Header checksums | 8 | Validate both copies. |

Of the 8 MiB, 4,037,917 bytes are shared stock, 1,917,181 are shared mirror, 133,318 are explicit replicas and 14,862 are declared padding. The other 2,285,330 bytes cover English sections including headers, code, tables, relocated materials, art and text. All 42 categories are in the manifest. No interval is an unrestricted free-space grant. The 24,576-byte 43:0000–5FFF window is reserved for item atlas growth. Its bytes already have owners. The hidden 65,536 bytes in banks 7E/7F cannot serve as ordinary ROM space.

There are 410 WLA files under `english/asm`. The module listing join covers 392 contributing files and 12 superseded inputs. Six support files cover the selector and name and redraw paths. The 96,166-byte assembly category includes embedded tables. Its 41,843 listing starts include dormant paths. Reviewed 298 split statements, 8,281 direct edges and 7,318 paths to a status-sensitive operand. The analysis stops at calls, unknown status or missing fragments. Keep these numbers separate from stock reviewed starts and from observed execution.

## Translation coverage

**Later playtest finding.** The checks below missed two ways the game displays a name at runtime. Start 15 exposed Japanese in the dream party picker and in Charl’s command header. See the [party name comparison](phase8i2-review.md#battle-names) for the new tests and private builds. The findings below describe the scope of the original assessment.

**Field.** The 3,072 slots divide into 347 empty, 605 without literals, 781 indexed triples, nine irregular triples, three numeric actors, 1,177 ordinary, six speakers, six inline views, one after a return, four prologue art, four native redirections and 129 helpers or diagnostics. These are original entry types. The English compiler emits 1,265 direct scripts, nine indirect scripts and six speaker bodies, occupying 396,220 bytes. Four more direct entries select prologue artwork. The compiler verifies 68,513 marker positions, 8,965 whole lines, 1,453 cells and 235 live templates. Inline and shared text make the counts non-additive across views.

Of 556 original choices, 513 select directly, 19 delegate, 16 use name rows, four use forge logic and four redirect. The 536 physical English selection commands have a separate site comparison. 5CC moves three to 7AD. A1A, A76, A77, A8E, A8F, B2E and B2F use replacement logic. This is structural coverage. Many permutations of flags and party composition lack a recorded play session.

**Menus and graphics.** The independent stock join covers 511 physical and secondary families and 3,522 fixed or variable text views, including 24 zero-length entries. Of these, 2,582 have explicit labels. The remainder include composed outputs, graphic readers, controls, blank and numbered entries. The inventory includes 255 firms and 467 trade message pointers, 26 towns, 153 lettered army messages, 87 numbered army placeholders and 15 controls. It also examines 320 large layouts, 12,543 tiles, 256 compressed battle streams and 11 map cases. The [system-by-system findings](phase7.md#independent-checks-and-tournament-correction--7fk) describe the separate byte-pattern scan. An opaque region containing glyph-like bytes can remain unresolved without evidence that the game displays them.

**Language and layout.** All 3,022 association records have dispositions. The independent comparison found 1,930 text hits, 178 branches, 119 called scripts, 337 group hits, eight joined passages, three logged corrections and 447 substitutions. Of those records, 3,005 occur in the script index. The other 17 resolve to prologue 805–808, forge 972, army 977 and Zweig 7AC, 7AD and 7AF–7B2. See `editorial.delegated`. The 126 partial and eight control-only cases carry separate evidence. Of 765 glossary comparisons, 637 match directly, 76 carry edits, 47 lack a mapping and five use another slot. Keep those distinctions when checking consistency. No claim of human approval of 3,022 translations follows from a string match.

The register preserves four earlier wording fixes at 08C, 51E and 6C9. Five new rows document the Japanese position labels and their English replacements at FE:FA00. No speculative rewrite of the existing dialogue was necessary. The 7,381 layout cases include widths for 168 names, 43 numbers and 24 item templates. The eight-W name at 53:AA2E in 909 uses the full 128 foreground pixels. Check its outline on the target display.

### Investigation register

The [original questions](../translation/review.json) remain reproducible inputs. The following dispositions use the same keys. The machine-readable join is `assessment.review`.

| Key | Finding and continuing action |
| --- | --- |
| audio | Both complete C6 transfer copies restored. Protect the whole resource, even when a particular upload is unobserved. |
| owners | Rehomed the unsafe skill, wipe, troop, actor and map overlaps. Check the extra terminator byte beyond the structured movie end. Other opaque tail data remains subject to its stock owner. |
| mapping | The unreachable mirror residue is restored. Use the explicit board for the old Accuracy core and test further targets separately. |
| field | 08C selects a salutation or 0ED. 414 preserves two exits and the overlapping window. 51F is the cost lookup reached from 4F6. BAC is omitted by 021 and 5E1. A77/A8F share the replacement label and retain the overlapping forge views. |
| rank | Winning traces consume 2P–5P. Position 1P required a forced cell. The loss route alone would have missed the original writing. |
| formations | Preserve the secondary FD:0140–027F table. The masked extra byte at the boundary is not evidence of a second menu. Keep monitoring uncommon party sizes. |
| diagnostic | The skipped C3:33F9 panel is separate from FA:B226. Forced 85B at depth one shows the old Japanese speech. The normal AAC paths for Mikhail and Khalid both take the translated speech at depth zero. |
| staff | Preserve the six unselected entries 53–58 of 69. All 63 selected lines verified, with 37,786 foreground pixels and 180-tick holds. |
| association | All 134 partial or control-only dispositions remain inspectable. The official Radom line 61940 and Japanese FC:3109 differ over responsibility for the betrayal. Retain the approved English meaning for human review. |
| presentation | Check the glossary gaps, wide-name edges, army reading time and actor-specific screens privately. An exact rendered line can still say the wrong thing. |
| timing | Preserve the approved Muse hold. Keep natural and controlled RNG observations separate in Zweig, trade and battle. |
| history | Every difference is joined to source and a final owner. Historical code that is unreachable after replacement stays out of the execution count. |

The 11 residual event cases resolve to role branches 469, 472, 490 and 492, Thomas gate 553, post-return 48E, initial fallback 4B1, ticket table 4F6, camp punctuation 852, pub speaker gates B32 and diagnostic numbers BFB. No confirmed ordinary player-visible Japanese omission remains in the audited population. The original stock reader, diagnostic entries and private assets remain present where required. Continue checking unusual callers and the ED:9306 and FF:BB42 opaque tails if new evidence appears.

## Readiness

| Intended use | Assessment |
| --- | --- |
| Japanese disassembly maintenance | **Ready.** The existing build, export, private review and clean reconstruction still pass. Retain the opaque classifications, hardware caveats and stock checks. |
| English maintenance | **Ready with the private bundle.** Keep both manifests, a stock control and the migration archive. Recheck register widths and consumers on each hook change. |
| English editing | **Ready for bounded edits.** Line, template, label, item, heading and pixel changes have working examples. General reflow, pointer growth, unusual graphics and cross-bank moves require individual review. |
| Full private playtesting | **Ready.** Use the [checklist](english.md#private-playtest), approved hash, isolated saves and an appropriate mapper. Complete a normal campaign before drawing conclusions about late progression. |
| Public patch release | **Hold.** The private BPS is verified. Obtain separate authorization and rights review, resolve editorial sign-off, check mapper portability and hardware, and finish human end-to-end and visual testing. No release was made. |
| Phase 8 investigation | **Ready for planning after approval.** Establish a separate baseline. Do not import behavior from the remaster on the basis of localization IDs. |

## Gameplay and compatibility

**Uninterrupted controller evidence.** Twenty-four cold openings cover the three images and eight protagonists. The two English builds match each other at the sampled states. Compare the stock version at equivalent field arrivals because text duration affects when the next command is accepted. Eight additional English routes total 366,477 frames per image. Julian, Thomas, Sarah, Ellen and Monika reach separate camp scripts. Mikhail and Khalid pass through the army battle to B40. Katarina reaches 410, 411, 401, 40D, 413 and 414 and enters the B4A palace battle. The three Julian routes total 266,972 frames per English image. They cover Leonid, the audience, the two recruitment orders and a different response. Each overwrites the saved game after restarting and reloads across editions. These totals include repeated openings. They measure controller execution, not unique gameplay time.

**Checkpoints and assistance.** The equipment and media cases reuse saves or controller-derived states. The 46-case model suite includes inventory, carry and wallet caps, counter errors, roster packing, recruitment, formation and fusion lessons, army orders, court and tournament. The ten combat and commander controls compare game-state models with the same forest checkpoint. Five non-escape battle cases also retain uncorrected English timing. The first affected RNG index is one behind stock. Uncontrolled trade simulations can also diverge because the clock seeds bids. See the [trade comparison](phase7.md#runtime-checkpoint--7gj-and-7mn). Inputs are aligned in separate tests to check those calculations. No production RNG patch is present.

The ending tests load a controller-written Katarina save, queue A22 or A24 and advance to the final battle command. Wins clear five enemy HP fields at the first round. The defeat probe leaves them intact. Both complete victory traces enter the movie on frame 3,939 and resume on 14,636. The Japanese final logo occurs at 41,201 and English at 42,758 in the retained runs. Blackberry stalls at AE4. The separate voyage and staff checks bypass that earlier failure. No evidence here establishes an ordinary full clear.

**Presentation.** The [pilot tests](../english/pilot_check.py) compare complete revealed name frames and seven synchronous video samples. Water rotates three palette entries one frame apart. During 40D the Mesen frontend can repeat frames. Snes9x matches all 32 consecutive samples on both English images. The moving light and the rest of each Mesen screen resolve separately to that sequence. `scenarios/finale/clocks.json` records 750 movie checkpoints plus 10,456 alternate VBlanks per completed observation. The lead-in can vary by two frames on the original cartridge. The tests require the exact 10,697-frame run on both images as well as equivalent internal timing on every trial.

The local `gallery/<English SHA-256>/index.html` has 2,194 samples and 1,379 distinct pictures for this run. Of the 61 additional scenario pictures, 18 differed at the identical frame. Inspection showed cursor and selected-color changes, character motion, fade or mosaic timing, unit movement and result animations. The snapshots supplement the state checks. Two deliberately invalid entries deserve attention. Forcing AAE without AAC wraps the highlighted label. All four correct menu states pass via the soldier. Nesting 85B under an unrelated conversation bypasses the translated Radom speaker. Both proper controller routes use English. The gallery retains and labels the artificial cases.

**Saves.** All eight default heroes wrote saves in three builds. The 99 read combinations cover the full 72-case Snes9x matrix plus 27 Accuracy loads for three heroes. Eighteen more cases cover one- and eight-letter custom names. Three Mesen media suites include 21 restarts, overwrite, cancel, invalid checksums, erased and blank copies. No in-game delete option was found. Erasure replaces a slot on an expendable copy. The two English versions agree byte for byte under the same tested inputs. Japanese writes can differ in seconds and moving actor snapshots, with matching party, flags and inventory at the compared arrivals. All three editions preserved loaded name bytes. The alphabets differ. **Keep separate saves. No name conversion is applied.**

**Mapper.** The old Accuracy core misreads 448 of 3,968 probes when given the bare SFC. The explicit board passes all probes, nine cold saves, six restarts and a 38,000-frame paired route with 185 pictures. Compare cold captures with the same initial WRAM. A boot at another time can give different battle timing even for identical ROMs. File-backed saves and libretro metadata are checked separately. No compatibility guarantee is implied for other automatic mappers or real hardware.

## Next investigation after approval

1. Preserve both unmodified outputs, register the English version and use the Japanese mechanics and save layout as controls. Finish the normal progression, name, presentation and mapper checks before evaluating a change against them.
2. Inventory proposed remaster features by player-visible behavior, original event or native entry, storage, input and persistence requirements. Keep localized wording and new gameplay decisions separate.
3. Select one reversible isolated prototype with a controlled game-state comparison and a bounded ROM, WRAM, VRAM and transfer budget. Resolve save migration and board requirements before allocating additional storage or proposing wider integration.

No remaster functionality was implemented.
