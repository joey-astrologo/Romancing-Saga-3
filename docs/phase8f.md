# Enhanced · Item availability and equipment

[Engineering record](phase8d.md) · [Research and sources](phase8-content.md) · [Roadmap](phase8-roadmap.md)

## 8F1 · Existing items

Two data changes are part of the Enhanced link. Japanese and English keep their original tables. IDs in the text are hexadecimal except enemy, shop, recipe, chest and reward row numbers, which are decimal.

* **Dragon Scale Shield (56).** Shop 36, position five, at FE:9934 now sells the developed shield. The original Rondache (59) is still in shops 7 and 20 at 240. Recipe 40 checks the encounter requirement and consumes a Dragon Scale (DC) to begin work. The armor smith delivers the first shield. Event AA7 then sets F4E1 bit 7. Buying another costs 9,999 and one more scale. The original scale chest 73 and drop row 60 remain.
* **Cryptkeeper (enemy 70).** Weapon B at FE:4675 now holds Runic Staff (2D). The second weapon can be taken by the counter, or awarded through the fourth column of row 26 if still present. The selector FE reads the live equipment. No additional drop was added. Runic Staff also has chest entries 55 and 74. The five relics in event 06A still include Staff of Glory (2C). That staff is excluded from NG+ and the Runic Staff carries over.
* **Taotie (enemy 43).** The native win service sets unlock 2 at F4DA bit 5. Recipe 39 can then develop Taotie Pattern (CC), with no ingredient. Its delivery sets F4E0 bit 0 and unlocks the 8,000 sale. Myst Ring (D6) is the fourth entry in drop row 19. Taotie Eye (8B) is enemy equipment. The encounter is still pending. These results use a disposable test enemy, with no change to encounter tables or global ranks.

[Executable checks](../enhanced/tests/availability.py) run C2:055F and 19BD, C2:C18B, the full four-column selector, C2:B1C4 and FE:EBE4. The roll at index 73 skips the empty first column, fails the next two and succeeds on the fourth. Index 0 fails. Repeating the service, stealing before drops, protected gear, full hands, full inventory and 99-item stacks are separate cases. The test omits only the success notice in the drop harness. It drives workshop event A8D with a single eligible choice, checks ordering, revisits while busy, advances the remaining timer and verifies delivery. Actual shop input covers insufficient funds, cancellation, missing material, capacity, filtering and purchases. A separate assisted event 06A victory checks all five relic grants and the full-bag fallback in Mesen. Test setup supplies prerequisites and boss HP assistance. It does not play the complete quest or establish access to a future dungeon.

### Other acquisition gaps

The [8.1 source index](phase8-content.md#restored-access-substitutions-and-exclusions) produced 46 empty SFC search results. Checking the five equipment fields across all 320 enemy templates splits the 42 outside the accessory work as follows. An equipped enemy alone does not establish a player reward.

| IDs | Disposition |
| --- | --- |
| 1D, 4C, 5C | Enemy gear in two, one and two templates respectively. Keep transfer restrictions, transformation behavior and existing quest rules. |
| 76, 78–85, 89–8F | Enemy equipment, including eight users of Chain Vest and three of Taotie Eye. No general entitlement to enemy armor. |
| 38, 4D, 4E | Check transformed weapon states independently of ordinary acquisition. |
| 93, A5, A7, AC, C2 | No verified new producer in this comparison. Keep current availability. |
| BF, DF, F5 | Silver Glove, Dream Gem and Chocobo Card need event-specific evidence for any new source. |
| EE, FA–FD, FF | Five unassigned entries and the empty sentinel. Reserved. |

F6–F9 have specific remaster grant sites. None is assigned to a shop, chest, starter, event or drop in this milestone.

## 8F2 · Four accessories

These are Enhanced equipment definitions. Only the tests grant them. The [source comparison](phase8-content.md) identifies their future one-time script sites in the supplied build. This phase adds no dungeon, scene, reward event, starting item or debug menu.

| ID | In-game name | Per copy | Additional effect |
| --- | --- | --- | --- |
| F6 | Princess's Necklace | Will +5 | Khalid alone gains Charm +5 per copy. Anyone can equip it. |
| F7 | Mage Ring | Magic +5 | Halve fixed personal magic costs. The English game calls the pool MP. |
| F8 | Expert Ring | Strength +5 | Halve fixed personal weapon skill costs in WP. |
| F9 | Master Ring | Dexterity +5 | Increase the wearer's chance of mastering an eligible weapon technique. |

### Evidence and rules

Method numbers refer to the [pinned remaster assembly](phase8.md). These are static observations. The runtime results below are from the Super Famicom implementation.

* **Equipment.** The last four armor rows, 5105 and 5261 give the common defense of three, zero weight, the individual bonuses and the character test. Base physical, base magic and all eight individual defense channels gain three per piece. Stat additions accumulate. The special cost and mastery flags are boolean. The necklace checks the wearer's identity, ID 4, independently in menus and combat. A second ring adds another five to its stat and leaves the special effect at one application.
* **Points.** 4997 and 4998 halve a fixed cost with integer division before further discounts. A one-point move becomes free. A seven-point move costs three, or two after an eligible single-point discount. Preserve the original waiver, specialist and member tests, cost doubling, full-pool moves and commander rules. Camp lists reflect the equipment-adjusted base. Battle affordability, the command display, payment and weapon mastery use the effective battle cost.
* **Mastery.** 5613 calls 3835 and 3836. The base limit is `30 − floor(7 × effective WP / 4)`. With F9 use `floor(3 × limit / 2)` and accept a roll from 0 through 255 at or below the result. For seven WP that includes 27 and excludes 28. With Expert Ring as well it includes 37 and excludes 38. The SFC comparison normally uses `roll + 1`. Add one to the boosted limit only. Preserve its original strict comparison for ordinary actions without the effect. Retain the native random stream, known and queued checks, cap of four results, guest and shared exclusions and separate spark roll. The managed exclusions cover 169–219 and 230. The SFC weapon caller already stops at 169 inclusive. The added eligibility check stops 169 from getting a ring roll.
* **Evasion.** The identity of the acting unit matters. 5578 supplies the acting unit, 5432 exits for player attackers and 5442 reads the attacker's cost and mastery flag on success. The target receives the evasion notice. A defender's rings therefore confer no extra mastery chance here. The SFC evasion calculation and cost stay intact. Enemy action 38 against a character with evasion 220 succeeds in avoiding the hit even when the mastery roll fails.
* **Counts.** 9447, 9449 and 9450 cap these four at nine in the bag and in storage. 9471 applies the same cap on restart. The [writers](../enhanced/asm/accessories.asm) keep the existing capacity behavior for other IDs. Grant refusal, duplicate stack consolidation, warehouse transfer, forced equipment removal, storage grants, battle results and combined restart totals have distinct entry points. A full bag stack refuses a withdrawal. A forced removal into a full stack uses the game's existing storage fallback. The native price table already contains the value ten for all four. This does not add a vendor.

### Implementation and tests

[Definitions and bindings](../enhanced/accessories.py) preserve IDs in the existing bag, equipment, reserve and storage records. F6–F9 alone join the armor class. The original 128 nine-byte records are copied verbatim to the front of a 160-row table. Entries above DF are padded except the four named records. The 31 long indexed armor loads use the new base or the two conditional stat readers. Empty FF remains a sentinel. The field-effect bytes for F6–F9 are zero. Existing weapons, shields, transformations and recovery IDs keep their classes.

The menu reuses the English name atlas, accessory icon and two-line help renderer. The new row selector uses previously empty cells in the English description owner. It restores line height when returning to another item. Only the new ink uses the bank 44 block move. No new DMA channel, per-frame service, page field or source-save link was added.

| Test | Observations |
| --- | --- |
| [Native equipment and learning](../enhanced/tests/accessories.py) | Ten loadouts including duplicates and removal, seven stats, ten defenses, 42 camp costs, 20 battle display and deduction cases and 24 mastery checks. Exercise both callers, threshold edges, exclusions, draw counts, already-known, duplicate and full-queue cases. |
| [Count limits](../enhanced/tests/accessory_limits.py) | All 256 storage positions, counts at eight and nine, adjacent high IDs, event grant and overflow, dismissal, store and battle grants. Only the script dispatch after the operation is stubbed in the event harness. |
| [Controller and persistence](../enhanced/tests/accessory_play.py) | A disposable grant, ordinary equip, removal and recomputation, deposit and withdrawal, four equipped items saved and cold-loaded on each supported mapping. Test bag, active, dismissed and stored copies in one restart and another cycle without duplication. |
| [Live readers](../enhanced/tests/item_readers.py) | Controlled forest loadouts on a real six-member opening. Khalid is fifth on the field and first in combat. Backstab displayed and spent 3 of 30 WP. Dancing Leaves displayed and spent 2 of 30 MP. Check inventory redraw after visiting ordinary items. Compare every visible pixel in the item pane independently of the animated portrait. |
| [Reference](../enhanced/tests/reference.py) | Optional private comparison of all four armor rows, stat columns, valuation, carry and equipment mapping after the research build. No remaster dependency for linking. |

## 8F3 · Integration record

[Build and test instructions](phase8d.md#repeating-the-review) · [Historical 8F3 hashes](phase8d.md#combined-local-candidate) · [Current 8F4 build](phase8f4.md#local-build) · [Loader modes](phase8c1-board.md)

### Space and reader evidence

The [8C1 study](phase8c1.md) initially held all of 44. The original primary C4 code and tables remain in place. The English control contains a shared mirror at 44:0000–5FBE, followed by an archive at 44:5FBF. The new plan bounds two owners inside that mirror and keeps the remaining bytes unchanged. The prior static audit covered long and indexed operands, block moves and preceding-bank accesses. Its 76 paired Mesen routes tested the wider 44:0000–5EFF range under substitution. The linked tests below identify actual readers. They do not authorize other uses of the bank.

| CPU interval, inclusive | Claimed | Use |
| --- | ---: | --- |
| 4D:1400–53FF | 14,388 of 16,384 | WLA-DX code, title and prompt, filters, tables and save services |
| 44:1000–159F | 1,440 | Expanded armor. F9 starts 1,377 bytes from the table base. |
| 44:2000–2DFF | 3,584 | Eight help lines. The existing renderer stages 64 bytes per cell in WRAM. |

Bank 4D has 1,996 bytes split across five gaps. The largest is 1,733. The two data blocks occupy 5,024 bytes of the 12,288-byte 44:1000–3FFF window. Its gaps are 2,656 and 4,608 bytes. Both banks keep their surrounding holds. The 24 KiB English item growth reservation in bank 43 is untouched.

On the four-item equip and save tape, the Mesen callback observed 2,737 armor reads, 7,168 tile reads, no other reads or execution in the screened range and no DMA through bank 44. A disposable Snes9x control changed all other screened mirror bytes and retained all seven sampled menu images and bonuses. Clearing only the new text affected the four help views and the equipped-item view. Clearing one stat mask affected the status view and removed exactly five Will. These controls distinguish the intended consumers from coincidental unused bytes.

The [independent reader](../enhanced/tests/integration.py) applied the 2,438,070-byte English patch and 2,458,460-byte Enhanced patch separately to Japanese Rev 1. It checked all BPS CRCs, complete outputs, both header checksum pairs, 27,765 Enhanced ledger entries and the old and new contents of every replacement. The linker reverses 139 named extents, including shadows, both headers and the entire four-part name dictionary with its unchanged tail. Exactly 33,812 bytes differ from English. Resolving glyph pointers for every one of the 255 item labels showed changes only at F6–F9. Both cold and warm links reproduced all seven artifacts including the manifest. The identity-only control covered 79,740 frames across the eight openings.

### Review boundary

No full campaign, remaster runtime replay, physical board qualification or public release is claimed. The first-use screen remains a deliberate choice on random media. Use cold boots with v5 battery saves when changing builds. Save states can include old code, pending work and a copy of the battery. Keep the superseded ROM and any states together as backups. Test actual item awards, event text, inventory overflow and repeatability when the relevant Phantom Dungeon events are approved. No event or placement work for 8G is included here.
