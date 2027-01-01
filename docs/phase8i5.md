# 8I3c and 8I5 · Evasions and menu review

**Current playtest.** Use the [single combined build](phase8i5b.md). The earlier review below remains available for comparison.

**Private Enhanced 2.0 study.** Open `build/phase8/skills-review/index.html` locally. The first tab points to the [three unchanged 8I3b practice starts](phase8i3b.md). The other tabs explain the evasion experiment, show the English help comparisons and let you preview two possible menu changes. No additional manual battles are required.

## Decisions for the player

1. Check both Wormhole orders and Reverse Delta. One round each is enough.
2. Decide whether Enhanced should follow the remaster's learning calculation. The first spark gets a small lift. Prior technique sparks can make learning an evasion **harder** than on SFC. The page separates the two effects.
3. Consider the six corrections about effects first. Four range labels and two English cleanups can be decided separately.
4. The total armor weight is the more practical display. Formation speed is useful as a reference. A second in-game page adds more interaction and the units need explaining.

## 8I3c · Evasion learning

The [audit](../research/battles/skills_audit.py) reads the supplied managed assembly as data. The IL offsets refer to that pinned file. The remaster was not run.

- **Eligibility.** [TryBattleEvasion and CanLearnEvasion](../src/code/battle_learning.asm) require an enemy attack on an eligible ally, exclude the guest slot and check the evasion bit, link and target status. An equipped evasion avoids the hit before the checks for learning space and existing mastery. A mastered evasion left off the character cannot be learned again. Managed methods 4774, 4777, 5432 and 3841 also distinguish the equipped and learning paths. The enemy link is one-based in the managed record. The learning table already uses zero-based IDs.
- **Status differences.** SFC checks target byte 5 with mask F8 before testing equipment, then byte 6 with mask 0F when learning. The managed methods 4969 and 4927 test a living player, stone, paralysis, sleep, nightmare, stun and blindness. An SFC target with byte 6 set to 80 could still learn. Guest, sleep and low secondary condition controls did not reach the roll. Adding the managed blindness rule could also disable an equipped evasion. Keep eligibility separate from this change. No equivalence is assumed for every status or guest.
- **Attacks.** All 256 enemy rows agree on the 48 equipment links. The 45 learnable attacks match on skill and difficulty, covering 29 evasions. Headbutt 1D, Hooking Slash 3D and Bonecrusher 4A have difficulty FF and no matching managed learning row. Only equipped use is available at normal levels. Four additional flags at 1C, 2D, 2F and 31 have no associated evasion. No attack or skill IDs changed.
- **Attacker levels.** Comparing 320 enemy templates by position found five different spark levels. The [private Maze records](../research/maze/encounters.py) already supply the managed values for Sphinx (20), Pale Nymph (23), Taotie (24), Wanderlust (26) and Zahhak (28). Yama uses 36. The audit checks all six linked local records and preserves every global spark level.
- **Roll.** For a difficulty gap clamped to −10 through +10, both use the same 21 favored values. Call the value T and the number of earlier sparks C. [SFC](../src/code/battle_sparks.asm) accepts `roll + 1 < T`. Managed 3841 calls 3838 with both switches on. It accepts `roll < floor(T × max(8 − C, 0) / 8)`. At a gap of 9 and C of 0, only the managed comparison accepts zero. At equal levels the SFC accepts 24 byte values and the managed rule accepts 25, then 21 after one earlier spark.
- **Sequence and mastery.** Managed 3839, 3840 and 5446 write the counter. The direct evasion learning path does not increment it. The [prototype](../research/battles/evasion.asm) reads the existing SFC counter at 143C. Both the count history and the RNG sequence can diverge from the remaster. In particular the SFC keeps a draw at zero chance, while 3838 can return early. Mastery after evasion uses a separate path, including managed 5442 and the existing SFC mastery queue. No changes to mastery, rings or ordinary techniques are proposed here.

The [linker](../research/battles/evasion.py) checks the precise 8I3b parent. It replaces twelve bytes at C2:AACA–AAD5, retaining the call to C2:C0D5 and the original branch at AAD6. The 54-byte helper at 54:1380–13B5 sits between the earlier private code and drills. It restores X, reuses the native threshold and draw, and writes no new persistent state. Only those two ranges and checksum pairs change. No evasion cartridge is distributed.

**Verification.** Each of 21 bands × 9 counter values was checked against all 256 possible rolls. The [SFC random table](../src/code/battle_math.asm) has 1,024 positions with unequal frequencies. Zero occurs nine times and 22 is absent. Across the 45 learnable attacks × 38 distinct original enemy levels, 1,252 pairs gain successful table positions at C of 0. At C of 1, 1,087 pairs lose positions and 623 are unchanged. This includes hypothetical pairings and gives no estimate of how frequently a player will spark.

The [temporary WRAM probes](../research/battles/evasion.lua) exercise both images in Mesen. Twelve boundary and counter cases, seven eligibility controls and two ordinary sword controls amount to 42 cold starts. They check the native draw cursor, decision, installed Skull Splitter entry, damage path, counter and return to the next menu. Both Supernova traces match across versions, including the deliberately stale slot. These are controlled tests. They do not guarantee identical future turns after a newly learned evasion changes a battle.

## 8I5 · English help

The [fit check](../research/battles/help_review.py) compares every installed page against the English compiler, checks the source against the pinned reference database and reads back both sets through the real help directory. All 145 current entries match remaster English after whitespace normalization. The audit compares base price, damage channels, area, group, range and execution routine. It handles the all-MP sentinel and whole-byte parameters used instead of split attack counts. Dragon's Descent, Feather Seal, Revive and Shadow Servant have differing first parameters in their special routines. Treat these as separate behavior questions. The audit does not establish identical damage formulas, resistance, field use or all secondary effects.

| Recommendation | Evidence |
| --- | --- |
| Flash Arrow and Headsplitter | Both flag sets support the enemy group for Flash Arrow and close range for both. [Extra effects](../src/code/battle_extra_effects.asm) include blindness and the same strength reduction as Bonecrusher, respectively. |
| Earth Heal and Water of Life | [Recovery data](../src/code/battle_conditions.asm) and managed method 5523 give sleep at 15 and paralysis at 30. |
| Lunar Light | Both recovery paths clear blindness at 20. |
| Glamor Glow | Both target the enemy group. [Charm resolution](../src/code/battle_single_effects.asm) and methods 5503 and 5553 check eligible pairs. Avoid promising a guaranteed effect. |
| Tiger Break, Megahawk, Libation and Corona | Review range separately. The SFC 40 hex flag and managed remote flag agree. Some group and ally actions may see little practical difference. |
| Lithic Thrust and Aim | Remove a double space and smooth an awkward phrase. |
| Keep Thunder Kick | Damage mask 42 hex includes both blunt and lightning. The Japanese speed idiom alone would give a misleading reason to remove lightning. |

The 12 edits fit the current two-line, 208-pixel pages. The longest proposed row reaches 202 pixels. Three entries drop a second page, taking active pages from 229 to 226. The dry fit leaves the three retired blocks in place and claims no free space. The browser reads native tile rows compiled with the English font. These are text previews. An in-game timing and paging pass would follow selection.

## Optional displays

- **Equipment.** The [expanded armor table](../enhanced/accessories.py) matches 128 original rows and the four accessories for weight and both base defenses. [UpdateGearSummary](../src/code/menu_status.asm) already totals the low six bits across four slots. Capture that sum before the shift. The shift halves the total rounded down, reducing speed to a minimum of zero. Weight alone does not include direct stat bonuses. The largest single weight is 15, so two digits suffice. The label and value each fit the 24 pixels cleared beside the two defense rows. A real build must preserve the preview while swapping gear, removing the last piece and showing resistances.
- **Formation.** [ApplyFormationSpeed](../src/code/battle_deferred.asm) applies signed multiples of a quarter of post-armor speed, rounded down before multiplying. Managed 4857, 5055 and the seven values in 10786 agree for the active positions of all 21 named formations. A broken formation disables the modifier. All descriptions use both lines in [Y help](../english/asm/modules/menu_formation_help.asm). The preview uses a separate 136-pixel page and signed steps in slot order. More work would be needed for input, timing, the plus glyph and a clear explanation of the units.

## Reproduce privately

Run `make test-phase8i5` for offline tests. Run `make phase8i5` with the private prerequisites of [8I3b](phase8i3b.md) and the previously staged drills. This rebuilds the parent in memory, verifies the existing launchers, images and disposable seeds before and after Mesen, and writes the review, data and logs to `build/phase8/skills-review/`. Use the same folder as the original review for this step. Run `make phase8i3b` first only if the drills need to be created. Keep the generated material local. No production build, release patch or player save is an output.
