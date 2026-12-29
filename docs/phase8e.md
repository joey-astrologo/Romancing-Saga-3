# Enhanced edition · New Game+ inheritance

[How to play and recover saves](phase8d.md#8d2--from-an-unfinished-save) · [Remaster evidence](phase8-inheritance.md) · [Roadmap](phase8-roadmap.md)

**8F3 local candidate, RS3N v5.** Pick any healthy Enhanced save, including an unfinished adventure. Choose any of the eight protagonists. The game starts the chosen story from the beginning. Old party members still need to be recruited. Stuck late in the game with one LP? Your new hero starts healthy. The old party's wallet, eligible equipment, development and learned abilities can help even if you switch heroes.

### When all three slots are full

Press **X** at the title, select the adventure to inherit with **Up/Down**, press **A** for the summary, then **A** to choose a hero. **B** goes back. Play until you can save. Pick **any** slot, including the source, and confirm replacement. There is no cycle counter or reserved slot. After the first successful save, you can overwrite both older copies of the source without affecting later recruits. **Y** on the source list offers a confirmed undo when that slot has two good pages. See [recovery and damaged media](phase8d.md#persistence-and-recovery) before using a board that reports an error.

The [preview and restart](../enhanced/asm/carry.asm) share a calculation. **Party gold** includes the minimum. **Storage types** counts distinct eligible stacks after combining goods. **Arts and evasions** counts eligible mastered bits even when a new game also grants them. **Past members** counts eligible histories including former members still waiting to appear. An item cap warning indicates lost excess copies. Excluded objects are omitted without raising that warning. This is the transfer before opening events, shop access or fresh grants.

## How the rules were chosen

The [pinned remaster study](phase8-inheritance.md#remaster-entry-and-restart) is the primary evidence. Numbers such as 9471 are method rows in that build. We traced the managed code and initialized arrays locally, then checked the corresponding SFC templates, readers and save paths. These are static observations of the supplied remaster and runtime tests of the SFC candidate. Platform-specific remaster behavior remains untested.

After [repeating the private study](phase8.md), run `python3 -B -m enhanced.tests.reference`. The [cross-check](../enhanced/tests/reference.py) compares the two filters, equipment locks, 32 proficiency rows, 31 applicable templates and eight guardians. The normal build uses [small reviewed tables](../enhanced/rules.py) and the matching Japanese data. It needs no study files or remaster installation.

8E1 introduced one-time development on first appearance. 8E2 added aliases, a preview and consecutive runs. 8E3a replaced the protected source and separate copy operation with [independent pages](phase8d.md#8e3a--three-independent-saves). 8E3b supersedes the early specialty floor, joint Herman/Black record, one-copy caps, deductions for starter supplies and broad resets of formations, army and business knowledge. Earlier prototype media are incompatible.

## Characters and progression

[Profiles](../enhanced/asm/profiles.asm), [first appearances](../enhanced/asm/join.asm) and [form changes](../enhanced/asm/forms.asm) translate methods 9471, 9463, 9562–64 and 9083 into the SFC roster.

* **A new hero.** Choose name, star and specialty again. Appearance, attributes, health, starting gear and equipped techniques come from fresh initialization. The creation screen shows this fresh template. Inspect the merged stats in the party menu. Inherited weapon proficiency gains one specialty point only when it equals the corresponding default. Choosing the same specialty repeatedly cannot increase an already trained value that way. With no weapon and no school, use the character's guardian school and supply five JP only if JP was zero. School indices by SFC hero ID are 4, 2, 2, 3, 0, 4, 1, 0.
* **Development.** Carry five weapon, four elemental, two celestial and one general level, each capped at 50. The compact SFC member holds one elemental and one celestial selector. Preserve and refill WP and JP maxima up to 250. The new leader skips ordinary point recalculation. Old HP, spent LP, injury and incapacitation do not carry. The remaster heals to the existing LP maximum. SFC uses the character's fresh LP convention, including Leonid's special value, because the compact record cannot represent an arbitrary separate maximum.
* **Outside growth.** Use active records from the just-packed body and live 48-byte reserve rows, including up to five whose timestamps disappear when packed into 41 bytes. Method 9463 motivates a nonnegative difference between progress and dismissal rank. Each complete 16 points adds one to eligible template levels. Only an existing matching school can grow. General growth applies to IDs 3 and 5. Waiting members also get 15 HP per eight applicable points on top of fresh HP when flagged, up to 999. A reset rank below an old timestamp earns zero. A pending profile records credit already given in this run, so saving twice at the same rank adds nothing. A new cycle starts a new credit calculation.
* **Never joined.** The remaster keeps initialized players outside the active roster. For a missing eligible character, start from the cartridge template, project old progress and, when progress was positive, calculate initial WP and JP from the corresponding level sum plus twice the highest level. Keep this development available for future recruitment. It grants no membership, gear or story access.
* **Once per run.** Merge at C0:EE43 for the leader, or after FF:6A37 at C0:D4BF or C0:D530 for a new arrival. The opening can initialize a reserve before a visible recruitment. A return via C0:D543 uses that run's own compact reserve and normal growth. A save retains both consumption flags and remaining development. Old custom gear has already been counted. On a further restart an eligible former member can supply their reset default gear.

### Characters with multiple forms

IDs here are decimal. Active beats reserve, then the first qualifying row wins for aliases. The game decides when a form appears.

| SFC identity | Treatment |
| --- | --- |
| Charl 16 | Keep development and reset quest state. Silver Glove BF is excluded. The remaster synchronizes 16 and 41. SFC 41 is unrelated and cannot supply a second Charl. |
| Herman 22 and Black 26 | Keep separate histories. Event 61E changes the live ID in place. Capture the earlier levels, book and equipment before C0:36A5 writes 26. A later Herman uses that earlier development. The normal transformation takes Herman's stats again, so gains made only as Black can be lost. Gear still on both can be banked twice. A directly initialized 26 uses his own record. His reset loadout contributes nothing. This matches the reported [Herman and Black quirks](https://gcgx.games/rs3/re/newgame). |
| Young Boy 9 and 32 | One history under 9. |
| Tatyana 18 and 33–40 | One history under 18. Fresh events determine the name. |
| 27 and 41–46 | No applicable SFC player equivalent for the remaster's extra history, or outside the transferable roster. Skip gear and profiles. |

The SFC opening event 800 quietly adds and dismisses the other seven protagonists. Tracking real membership separately at C0:EF15 avoids banking all eight loadouts on the first restart. Compare remaster start dispatch 5957 and join tracking 9083. The tested first saves give six contributing heroes on forest routes, Mikhail and Khalid on Mikhail's route, and Katarina alone on hers. Their historic eligibility follows the save across cycles.

## Magic, arts and formations

* The [spell filter](../enhanced/rules.py) preserves the order of unique usable spells AA–D3 in a retained school. B0, B7, BE and C5 are removed by the first filter in 9471. These are Dragon's Descent, Revive, Hypergravity and Hasten Time. Leonid uses his own template for vampire skills. Shop, scroll and story unlocks start fresh.
* Keep global mastery of 104 weapon arts and 38 evasions D8–FD using the native category tables and F50A bit order. Reset equipped moves to defaults. SFC has no corresponding persistent per-character remaster `_waza_getting` archive here. An unmastered spark alone does not grant party mastery.
* [Knowledge](../enhanced/asm/knowledge.asm) combines learned five-member formations 0–10 at F320–21 with opening and real join grants. The direct formation hook covers IDs below 32. Variant IDs 32–40 use the original battle formation reader at C2:10A5. Their grant can therefore wait until a battle. Smaller parties use size-dependent arrangements. Remaster bit 19 has no direct SFC representation. Retain 40 learned formation skill flags at F52A–2E using FE:3F4B. Leave F52F–31, current placement and commander setup fresh. The [English guide](https://romancing-saga-3.blogspot.com/p/remaster.html) also reports retention of formations and sparked formation techniques. Availability still depends on the party and battle situation.

## Items, equipment and money

Item IDs are zero-based hexadecimal. Add the old storage, all positive bag stacks and qualifying equipped items with saturation. Put the result into storage. The new bag, equipment, story grants and access to storage follow the fresh opening. Starter equipment can accumulate each cycle, as described by [GameWith](https://gamewith.jp/romasaga3/article/show/580508). Repeated grants and duplicates are intentional where the remaster permits them. No extra uniqueness cap or automatic subtraction applies.

| Eligible ID range after exclusions | Maximum per ID | Count of IDs |
| --- | ---: | ---: |
| 08–DF, F6–F9 | 9 | 199 |
| 00–07, E0–ED, F1–F5, FE | 99 | 28 |

* [The 23 exclusions](phase8-inheritance.md#exact-storage-filter-for-this-image) come directly from initialized field 14312. Omit 13, 16, 1B, 25, 2C, 34, 41, 48, 4C, 4F, 57, 66, 71, 94, B2, B7, BF, C7, D7, D8, DF, EF and F0. Also skip EE, FA–FD and the FF empty marker. The four [remaster accessories](phase8f.md) have assigned IDs F6–F9. There are 227 eligible IDs in total. The pre-handover crystal 07, transformed Masquerade 4D and Pelt F3 qualify, in agreement with [GameCenter GX](https://gcgx.games/rs3/re/newgame).
* Compare each of eight equipped slots with the same default slot. Skip a matching fixed item there. The native lock set is 0D, 28, 70, 71, 72, 86, 87 and 9F. Normal numeric exclusions still apply everywhere. Enforce equipment class. A genuine item 00 is distinct from an empty slot. No evidence establishes a general sweep of special stashes.
* The original codec keeps only four bits of F0–FE counts. An original round trip could turn 99 into 3. [Extra count bits](../enhanced/asm/knowledge.asm) restore them on load. Native storage readers at C5:79D3 and C5:7A10 now allow 99 for E0–F5 and FA–FE and nine for F6–F9 in ordinary and restarted Enhanced games. Other editions keep their original codec.
* Inherit the wallet with a minimum of 100. Reject a source above the SFC limit of 10,000. **Savings reset.** This agrees with the explicit savings clear in 9471 and [GameWith](https://gamewith.jp/romasaga3/article/show/580508). The [English overview](https://romancing-saga-3.blogspot.com/p/remaster.html) describes bank carry differently. Trade cash and national funds are separate.

## Military, Trade and world resets

**Army.** Carry 48 known orders at FADE–E3 and 16 formations at FAEA–EB in addition to the fresh hero's defaults. Retain only the upper half of F4D7 for tactics development, the exception at event flag 218 in 9471. Events 91E and 930 read and advance it. Troop state, current deployment and equipped orders come from the new scenario. The SFC hero presets differ from method 9421, with some extra initial unlocks. Keep those presets including Khalid's special setup. [GameCenter GX](https://gcgx.games/rs3/re/newgame) also lists retained army formations and orders.

**Trade.** Method 10932 resets holdings to 86, 105, 198 and 199, leaves group 42, removes negotiation 9 (Fullbright) and rebuilds the business state. Carry the six cash bytes at FA8B and the 18 negotiation bits at FA9D except bit 9. Keep them through the actual request-1 startup at C4:BBE4, even after saving before the introduction. Start in period 1. Use the SFC venture defaults at EF:2FC0 for fixed town and trust data. This cannot reproduce every randomized remaster value. The [Japanese guide](https://gcgx.games/rs3/re/newgame) mentions both retention and reset of group skills, and retention of total assets. We followed the observed group reset and preserved liquid funds. SFC recomputes value from the new holdings. Separate old asset valuation remains unverified.

**Fresh world.** Let ordinary initialization and the chosen story supply the clock, location, party, scenario, progression rank, encounter counters, chests, workshops, treasury, minigame progress and event flags apart from the documented knowledge. There is no imported difficulty multiplier, autosave or post-credits file. This work covers content already present on SFC.

## Save page layout

[8E3a persistence](phase8d.md#persistence-and-recovery) uses a 32 KiB board. Bank 30 is a guard after [first use](phase8d.md#mesen-first-launch). Each of 31, 32 and 33 has two 4,096-byte pages, at 6000 and 7000. The two pages are the current and previous generation of one slot. Both contain a complete save. All offsets below are hexadecimal, lengths and field values decimal unless marked. Multibyte fields are little endian.

| Page offsets | RS3N v5 contents |
| --- | --- |
| 000–00B | ASCII RS3N, version 5, feature byte 1, slot 0–2, mode 0 ordinary or 1 NG+, generation and its 16-bit complement |
| 00C–039 | Four lengths of 58, 2730, 1056 and 246. At 014–015 store FF hex and 33 decimal. Zero the rest. No source or parent identifier. |
| 03A–AE3 | SFC body including the slot-seeded sum. Recompute it for the destination. |
| AE4–F03 | 33 records of 32 bytes. Rows 27 and 32 remain empty apart from their ordinals. |
| F04–F23 | One first-appearance flag per canonical ID, independent of the current story |
| F24–F32 | High nibble of each count F0–FE. Require zero low nibble here and total at most 99 including the low nibble from the body. |
| F33–F52 | 32 outside-growth credits, 0–15 |
| F53–F72 | 32 dismissal ranks for calculating future growth |
| F73 | Real prior membership for the eight heroes, low bit first |
| F74–FF9 | 134 reserved zero bytes |
| FFA–FFF | CRC32 over the first 4,090 bytes, then 5A and A5 hex. Commit the final byte last. |

Record offsets here are decimal. Byte 0 is the ordinal. Byte 1 is 0 absent, 1 active, 3 reserve, 4 dormant or 5 earlier Herman (22 only). These describe provenance, independent of the new party. An absent record is zero after its ordinal. Bytes 2–13 are the twelve levels, 14–15 the WP and JP maxima, 16–23 the compact spell book padded with FF hex, and 24–31 the eligible gear encoded as ID plus one with zero for empty. See the [cartridge validator](../enhanced/asm/validate.asm) and [independent test reader](../enhanced/tests/journal.py).

## Playtest evidence and limits

Run [the regression](phase8d.md#repeating-the-review) after linking. All media are disposable. Several tests set up hard-to-reach states by editing live WRAM, queuing real field operations or preparing checked pages. Controller runs and direct consumer tests cover different behaviors.

* [Rescue](../enhanced/tests/rescue.py) uses all eight ordinary and restarted openings. [Growth](../enhanced/tests/growth.py) runs eight controlled donors through all eight choices, compares the hero, party and waiting profiles and uses a new process for Continue. [Joins](../enhanced/tests/joins.py) checks both specialty paths, a reserve miss, set-at-slot, dismissal, rejoin, ordinary recruitment and the 6 + 21 and 1 + 26 roster limits.
* [Independence](../enhanced/tests/independence.py) fills every slot and tests all nine source and destination choices, including overwriting the two old source pages and recruiting later. Another test stays in one session after picking slot 1. It saves to 2, 1, 1 and 3 and recruits a waiting member after both old copies are gone. [Cycles](../enhanced/tests/cycles.py) runs Katarina → Mikhail → Katarina → Katarina on the same board, checking cold reloads, identity aliases, exclusions, retained flags and world resets.
* [History](../enhanced/tests/history.py) exercises all 256 storage counts, 32 full bag stacks, a waiting character across repeated saves and a later rank, and the actual final 17 bytes of event 61E via the queued field interpreter. It changes gear and levels across the transformation, saves and reloads, restarts over the same slot and recruits Herman. The rest of the Forneus storyline was outside this test.
* [Native readers](../enhanced/tests/readers.py) put cold-loaded state into disposable WLA test images. They execute Trade startup and negotiation selection, C2 formation, combination and evasion lookups, storage lists and the C5 army order and formation lists. The army list renderer is bypassed. These probes establish actual reader behavior for selected inputs.
* [Longer controller routes](../enhanced/tests/battles.py) enter Katarina's palace battle through frame 25,500 and take Mikhail through an army battle to camp 0262, save and cold reload. The palace route samples combat without requiring victory. A separate controlled Abyss save exercises rescue at one LP. The selector has no completion check. Full playthroughs, an actual post-ending save, every story transformation, live remaster comparisons and [physical hardware qualification](phase8c1-board.md) remain untested.
