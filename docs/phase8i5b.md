# 8I5b · Combined Enhanced 2.0 playtest

This private build brings together the [formation battles](phase8i3b.md), [evasion rule and menu decisions](phase8i5.md). One cartridge uses one isolated Mesen profile and three disposable Continue slots. The test launcher and checklist are in the local build output. Keep this practice image separate from ordinary saves.

## Play once

Open `build/phase8/combined-playtest/index.html` for the exact launcher, checklist and in-game captures. Double-click `Play.command`. Choose **Continue**. All three saves start in Muse’s room in Pidona Old Town. Leave Charl alone. Use **Select** to open the menu before the first battle.

1. **Equipment → Julian.** Check **Wt 10**. Choose Knight’s Armor to browse replacements. The usual signed defense differences occupy the weight column during comparisons. Cancel to restore 10. Equip Leather Armor to see 6. Press R to check Ellen’s 7. The readout should follow the member and clear old digits.
2. **Skills → Julian.** Press Up from Sword and choose Forget to view the equipped list. Highlight Flash Arrow and Headsplitter. Wait for both pages, then back out with B without deleting anything.
3. **Spells → Julian.** Read Water of Life, Lunar Light and Glamor Glow. Press R to switch to Ellen for Earth Heal. Back out to the field with B.

**Press R in the room** to start the slot’s practice round. In Formation Skill, press Down once and confirm with A. Confirm the target if asked. At the HP summary press A. Stop at the second round. Reset in Mesen and load the next slot. There is no need to finish a fight or save.

| Play time | Order | Look for |
| --- | --- | --- |
| 0:01 | Wormhole | Two Shadow Bolts. Each triggers a reply that starts with the caster. Only the other two allies act separately. |
| 0:02 | Wormhole | Physical attacks. No reply. The three casters get their turns after the other two allies. |
| 0:03 | Reverse Delta | Three active members can select and perform the combination under Open Delta. |

The Wormhole order spends two formation points once, then one point returns at the round break. The shared display uses WP. The tests handle evasion odds automatically.

## What ships in this test

- The [linker](../research/battles/integration.py) starts with the pinned private 8I3b parent. The [evasion helper](../research/battles/evasion.asm) changes only the learning comparison. SFC eligibility, normal techniques, mastery and RNG consumption stay intact. Earlier sparks can reduce the chance. The reference was the supplied managed code.
- The six **Effect** edits replace seven 832-byte pages in place. Earth Heal and Lunar Light drop a second page. Both pointers in each shortened entry reference the first page. The retired bytes stay allocated. The four range proposals and two copy edits remain out.
- [Weight](../research/battles/weight.asm) saves the armor sum on the stack before C5:678D halves it. A paired 16-bit store writes the same two defense bytes. C5:67EC consumes the saved byte and uses the existing three-cell packet and decimal renderer. The label uses the blank leading cell of the equipment Page graphic at 65:DE00. C5:61F1 substitutes a blank in that header, preserving both page numbers and the slash. The display code occupies 105 bytes at 54:13C0. No new persistent field, extra DMA transfer or formation speed display is required.
- Only the [disposable practice overlay](../research/battles/drill.asm) uses the reserve starting at 54:1600. The temporary slots have visible test minutes and wallet values 8301–8303. The latter select the practice case in room 769. The script swaps the reserve once, sets the command prerequisites and extends enemy HP for the demonstration. Ordinary new games and player saves are outside this playtest.

## Reproduction and checks

Run `make test-phase8i5b` offline. For `make phase8i5b`, supply the private 8I2 prerequisites, its untouched generated start 15, the local reference data, WLA-DX and Mesen. Each successful run creates a fresh profile with a copy of the two SNES port settings when available. The [builder](../research/battles/combined.py) lists its launcher in `build/phase8/combined-playtest/report.json`. The generated cartridge, practice seed, settings and captures stay local.

The [checks](../research/battles/combined_checks.py) cover 52 cold starts. The 42 evasion and technique comparisons use the unmarked control save. The other ten boots cover the slot list and arrival, three actual rounds, two help routes and four equipment routes including comparisons with 8I3b. The first battle follows an equipment change in the same session. The menu checks read back VRAM for all six entries, including the automatic second page and return. They compare the defense rows, resistance details, page label and status values, with four successive removals through zero. Animated portraits and cursors can differ between boots.

The production links, public patches and older launchers remain separate. Hardware and full campaign verification belong to later integration.
