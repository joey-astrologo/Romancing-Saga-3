# Phantom Maze summit · 8H3a–c

This private playtest connects Point 4 to Yama, Sarah’s memory and the Master Ring. The summit concludes the Maze. The player can leave and resume the ordinary adventure. Stop for player feedback here, before 8H3d.

## Start a playtest

Open `build/phase8/maze-summit/index.html`. Copy the folder path into Finder’s Go to Folder (⇧⌘G). Double-click a launcher and choose **Continue → slot 1**. Use slot 2 for your own test save. Quit Mesen between launchers. Each has a separate profile, live battery and preserved starting battery. Only the SNES port mappings and controller options are inherited. Keep earlier saves with their original builds.

| Start | What to try |
| --- | --- |
| **52-yama** | Press A. Try R during command selection. Pick Scattered Petals under Gekkabijin for each fighter. After victory, check the walk in Sinon, the eclipse, the return conversation and a single Master Ring. |
| **53-yama-sarah** | Compare Sarah’s name and point of view with Julian’s. Check that speakers, pointers and movement agree. |
| **48-point4** | Step north, select Point 4, walk up the central path, then face Yama and press A. |
| **47-point4-seal**, **51-summit-seal** | Try both pedestal options from Floor 20, with Julian and Sarah respectively. Walking south from the summit entrance takes you back to Floor 20. |
| **54-yama-loss** | The opening party is weak. After defeat, Continue from slot 1 and check the fight starts fresh. |
| **55-master-storage**, **56-master-full** | Try a full bag, then a full bag and full storage. In 56, save and reload, free a bag slot and step on Yama’s spot, two steps north. Cross it again to check for duplicates. |
| **57-summit-cleared**, **58-master-claim** | Check the open path to the hub and back, or collect an outstanding Ring without replaying the battle. |
| **59-summit-early** | One earlier memory is missing. Expect a warning and a return to the hub. |

The fast summit starts have 930 HP, level 50 weapon skills, sword arts and stacked defensive gear for testing. The party is deliberately stronger than a normal opening party. None of the starters equip the prize. The full-storage fixture already has nine copies in storage. All launchers share the same read-only test cartridge and full-strength boss.

## Reference and adaptation

- The supplied event table at lines 19664 and 19832 sends Point 4 to `d40in22` at (32,60). Lines 20082–20103 register the relay once and offer ascent or return to the entrance. Lines 23242–23394 check four memories, send an incomplete party back, disable retreat and call battle 182. The active script goes directly into combat. The [chapter](../research/maze/summit.py) keeps the original south and north exits and uses (32,33) for the encounter and any outstanding claim.
- The one-based battle number selects group 181, order 6581, enemy 12. The [battle profile](../research/maze/encounters.py) uses **65,535 HP** instead of 66,666, a reduction of 1,131. Ordinary enemy 12 remains at 14,662. The supplied pattern is 2, rank 5, growth and spark levels 36, drop rule 34. The secondary action page 163 is blank in the native table. A private lookup supplies its eight actions only for this group in this room. Page 160 stays native. The [audit](../research/maze/bosses.py) checks the profile, action projections, drop row and unchanged global tables.
- The six-byte carry check at C2:A444 applies to the **shared healing routine in this test cartridge**. Carry from the addition saturates at the target’s maximum. The earlier [arithmetic study](phase8-study.md#8h4a--yama-at-the-16-bit-limit) covers the overflow risk and limitations of other routines.
- The script runs `addsarah` before granting F9. Lines 25287–25526 cover the memory and the return to (32,35). The [adaptation](../research/maze/eclipse.py) uses a temporary native Sinon instance, camera (44,39), adjusted walking marks, three actors, field lighting and native cues. The eclipse movie, soundtrack and exact remaster camera effects are outside this adaptation. Name insertions use default English names. The sequence changes no party membership.
- Lines 25534–27362 choose spoken responses by protagonist and companion presence, including the reserve. The event library shares repeated windows with lead-specific continuations. The [source comparison](../research/maze/summit_trace.py) follows the supplied branches and compares the resulting order of speakers and encoded dialogue against the linked events. It checks 105 source lines across 96 valid lead and companion combinations. Only Julian and Sarah received complete emulator victories in this pass.
- The Master Ring is a scripted prize, separate from random drops. Two unused treasure bits at F4F3 track pending (10 hex) and delivered (20 hex). The linker checks those indices against the native chest records. A full bag sends the Ring to storage. If storage is full too, the claim persists until there is room. This last fallback protects the prize on SFC. The defeated actor leaves the collision map before the field allocates its slots. Revisits neither repeat the fight nor grant another Ring.

## Verification

The [runner](../research/maze/summit_run.py) and [controller scenarios](../research/maze/summit_checks.py) use generated SRAM only.

- Snes9x followed 28,400 frames from the Point 4 hub through combat, the memory and the award. The two protagonist runs and both overflow runs each started with 65,535 HP, wrote slot 2 through the menu and cold-loaded it. A separate defeat run showed recovery from 65,419 back to 65,535 and a fresh full-health retry. A temporary one-HP diagnostic copy helped position the memory during development. It was never exported or used for acceptance.
- Mesen saw the blocked R request and ten validated commands over five turns, including secondary actions. The stable battle image used 15 of 20 blocks. All 60 map cells and their palette data matched. No range or time overflow appeared in that sample. This does not establish identical RNG, every skill effect or every frame of every animation.
- The arithmetic suite ran 45 controls and repeated the 42 guarded cases on the linked image. These include scripted damage, removal, healing, a resolved drain transfer and regeneration. Drain hit chances and other transformations still need separate checks.
- The completion slot survived a return through the hub. A copy of the pending slot was resealed with one free bag space to check recovery and repeated crossings. A completed Julian donor produced a fresh NG+ opening with cleared Maze progress and one Master Ring. The ordinary Enhanced image could load that opening. Six extra Expert Rings came from the test equipment.
- All 60 starts cold-loaded. The launcher audit checks independent battery files, matching frozen seeds, private profiles and inherited SNES port settings. The [8H2e image](phase8h2e.md) rebuilt to its recorded digest. The previous 79 groups, 178 patrols, old dialogue targets and map art were compared. Pixel checks covered 1,596 Temple frames and 490 Woodland frames.
- The audited mirror regions total 484,992 bytes. Payloads occupy 462,642 bytes. Guards leave **15,703 usable bytes across 670 ranges**, with a largest span of 1,472 bytes. The directory holds 221 local IDs and 392 total records. Static checks, English room, forest and court traces and Enhanced Continue and NG+ controls found no overlap with the protected allocations. Later additions need their own checks.

**Remaining review.** Check physical controls, battle pacing, the eclipse and speaker staging, and the return path. Full campaign integration, actual playthroughs for the other six leads, optional-content controls and release verification remain separate. No release artifact is produced.

## Reproduce

Use `make test-phase8h3` for the offline suite. For a new session prepare the [private inputs](phase8g2.md#reproduce), Enhanced image, WLA-DX, local Python packages, Mesen and Snes9x. Set `ROM`, `MESEN_BIN` and `SFC_CORE`. Run `umask 077` and `make phase8h3`. The local guide, captures and `report.json` are in `build/phase8/maze-summit/`. The report includes the exact cartridge digest, addresses, comparisons, controller results and session path. Keep these files local.
