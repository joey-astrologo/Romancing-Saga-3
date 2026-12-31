# 8G2 · Morning playtest findings

For the updated launchers and results see the [fixed patrol revision](phase8g2-stable.md). This page describes the original chapter.

[Playtest checklist](phase8g2-playtest.md) · [Chapter](phase8g2.md) · [Boss checks](phase8g2-review.md) · [Patrol evidence](phase8-study.md)

## Getting past the wish prompt

The Floor 5 seal gives a hint while the reward is outstanding. From its center walk straight south. Cross the east–west junction, continue down the narrow passage and enter the wider dark dead end. A figure stands near its bottom at logical (37,44). Face the figure, press A and choose “I’ll protect her!” Defeat the Pale Nymph, receive the Princess’s Necklace and return north. A full bag and full storage can leave the reward pending. Make room and speak again. The isolated 05 start puts Julian next to the figure.

The entire center line from (37,8) through (37,43) is walkable. The dark floor makes this route easy to miss. Consider a clearer landmark or clue if needed after playtesting.

The player completed the round trip from the Floor 5 podium to the entrance and back via Point 1. This ends the current chapter. [8H1b](phase8h1a.md) will connect Point 1 to the Floor 6 landing.

## Field observations

* **Missing guardian on the first 01 landing.** The [starter](../research/maze/starts.py) sets the discovery flag and [drops unrelated NPCs](../research/maze/board.py) without inserting the guardian. Entering from the regional map loads the full actor list. The seal itself also checks the victory flag. Returning to the steps without the Sphinx after victory is expected. Add the guardian to a future 01 fixture for consistent presentation.
* **Shadows while running.** [AdjustFieldPose](../src/code/field_sprites.asm) deliberately substitutes alternate graphics for flagged non-player actors while the [run latch](../src/code/field_input.asm) is active. The relevant code at C0:7341 and C0:7E0B matches Japanese v1.1. The Snes9x Floor 1 test from 04 showed the enemies when walking and only shadows when dashing. The SNES pad mask is Y plus a direction. The physical key depends on the controller mapping.
* **Skipped memories.** These use the regular 2C [dialogue wait](../src/code/event_effects.asm). [Pad repeat](../src/code/boot_chain.asm) compares the whole pad word. Releasing a direction while continuing to hold Run can report Run as a new input. The masks in the wait routine accept that bit. Continuous input also repeats after a delay. Both C0:088B and C0:26CF match Japanese v1.1.
* **Reproduction.** Start one step south of the first Floor 1 voice at logical (22,51) using a disposable staged save. In Snes9x hold Up and Y on frames 910–959. Release both together, or release Y first and hold Up through 983. Both still showed the first page at 1185. Holding Y alone through 983 instead advanced to the second page. Holding both through 1149 reached the third page. A standalone release of Run did not cause the skip in this test.
* **Difficulty and caption.** The player liked the individual fights with the boosted party. Keep stats unchanged, test the approved fixed patrols separately and use the approved “Sphinx’s Riddle” caption in the next build. Ordinary campaign balance still needs a representative party.

### Khalid’s memory

The six actors glide in the Courtyard. [March](../research/maze/episode.asm) changes positions and animation indices but omits the pose refresh that [StoreActorFrame](../src/code/actor_landings.asm) requests with bit `$80` of `wObjectAttr`. [ComposeFieldSprite](../src/code/field_sprites.asm) then reuses the existing tiles.

In Snes9x, start from the 05 member fixture with inputs `920a 1060:1400:60a`. At frames 1468, 1492, 1516 and 1540 the lead actor moved from X 106 to 128. The pose indices cycled through 1, 2, 3, 0 while the graphics stayed the same. In a disposable replay, requesting a refresh for slots 1–6 at each pose change (frames 1269 through 1533, every 24 frames) produced alternating steps and a standing pose at the final marks. All six positions matched the baseline at each sample. The test battery was unchanged.

This was a diagnostic in emulator memory. For the next build, request the refresh when the pose changes, then check both groups on approach and at rest in Mesen, including the retry.

## Formation review

Use the [private chapter prerequisites](phase8g2.md#reproduce) and run `make phase8g2-formations`. Open `build/phase8/maze-formations/index.html` for the paired Mesen captures and `report.json` for measurements. The [review](../research/maze/formations.py) rebuilds the pinned chapter in memory, uses isolated controller fixtures and checks the test battery after each battle sample. It never opens an installed playtest profile. Keep the output private. The traces contain disposable save data. Set `MAZE_COLD=1` to refresh captures or `MAZE_JOBS=1` to run sequentially.

The [roster test](../research/maze/trials.py) verifies the members entering battle. This additional diagnostic checks their actual bounds, block assignments and the last writer of each occupied background cell. It compares a command frame with a frame after ten consecutive samples in the mapped state. Successful execution means the measurement completed. **Nine of 18 roaming groups are flagged in the original test build.** These are known failures to resolve before extending the playable chapter.

| Location | Groups | Observed problem |
| --- | --- | --- |
| Floor 1 | 146 | Eight cells overwritten |
| Floor 2 | 148 | Six cells overwritten |
| Floor 3 | 149 | Third enemy wraps past the left edge onto the party side |
| Floor 3 | 154 | Six cells overwritten |
| Floor 4 | 155, 156 | Each needs 24 blocks and overwrites 14 cells |
| Floor 5 | 157 | Needs 24 blocks and overwrites 14 cells |
| Floor 5 | 161, 162 | Six cells overwritten in each, including the hair in 162 |

The Pyroclast screenshot matches Floor 5 group 157 (script 6557). The command capture at frame 1360 shows the same broken lower-left enemy. Both copies of enemy 118 need six blocks each, and the fourth enemy received invalid block indices 251, 253 and 254. Count this sighting under 157.

The other nine roaming groups and the two bosses had no such issue in either sample. This does not cover every animation, battle party, death or status change. Snes9x independently reproduced the wrap and the three corrupt groups at the command menu.

### Why these groups fail

* [Encounter installation](../research/maze/encounters.py) chooses row 2 for four enemies and row 4 for three. The [explicit roster path](../src/code/battle_groups.asm) does not run the random encounter size checks. [BuildEnemyBounds](../src/code/battle_bounds.asm) subtracts width minus one from the right edge. In 149 the flower is 12 units wide with right edge 8. Its left edge becomes −3, stored as FD hex. Halving that byte and scaling the low byte places the image at X 224.
* [AllocateEnemyBlocks](../src/code/enemy_graphics.asm) searches for free bytes without an upper bound. The ordinary pool has 20 blocks. Four 2×3 images need 24. The affected encounters actually used indices beyond 19. This is an out-of-range working memory write, so moving the pictures alone cannot fix these fights. No test battery changed.
* [FxUseEnemyMap](../src/code/effect_layers.asm) draws successive enemies onto a single tilemap during actions. In 162 the second image replaces the first at columns 5–7, rows 5–6. Those six cells account for the hair disappearing when changing rendering modes. The sampled mapped frames did not report sprite range or time overflow. This leaves open other sources of flicker in unsampled frames.

### Next revision

Fit the actual enemy art with non-overlapping rectangles, preserving each roster, order, selection and target behavior. Enforce the graphics budget before loading. All three over-budget groups in this chapter contain duplicates. Investigate sharing identical tiles with safe lifetime tracking when one enemy dies, transforms or has its image cleared. Verify survivors, targeting, effects, drops and retreat as well as both capture phases. A different layout alone cannot address the allocator.

The other 56 roaming groups have a static block estimate only. With one allocation per enemy, scripts 6565, 6592, 6648, 6651 and 6503 exceed 20 blocks on Floors 7, 12, 15, 16 and 20 respectively. Script 6648 needs 27 blocks even counting only distinct enemy IDs. Revisit the packing strategy before that floor. No later encounter has been installed by this review.
