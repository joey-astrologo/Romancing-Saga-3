# Phantom Maze · Chapter 1 with fixed patrols

The [Point 2 preview](phase8h1b.md) includes the subsequent playable work through Floor 10.

This private revision ends at **Point 1 on Floor 5**. The [first review](phase8g2-playtest.md) stays available for comparison. Keep the profiles, saves, captures, reference files and cartridges local. No release patch is produced.

## Start a playtest

Open `build/phase8/maze-revision/index.html`. Copy the displayed folder into Finder’s Go to Folder (⌘⇧G). Double-click **01-map.command** and choose **Continue → slot 1**. Save to slot 2 or 3. Reopen the same launcher to resume. Quit Mesen before switching starts. Each of the 15 launchers has its own profile, starting save and working battery.

| Start | What to check |
| --- | --- |
| 01 Map | Walk north. The Sphinx should already be on the stairs. Going south to the regional map and coming back should show the same guardian. After victory you return to the steps and the guardian stays gone. |
| 02 Sphinx | Look for **Sphinx’s Riddle** during combat. The guardian continues to use the existing battle effects. |
| 04 Encounter | Step north into Floor 1. Wait at the landing, then walk five steps north to cross a patrol. Watch for enemies turning at the same corners. Try a save and reload while the enemies are moving. |
| Floors 3–5 | Check the flower on Floor 3, both rear enemies in the large groups on Floors 4–5, and the hair during attacks on Floor 5. Try defeating the two matching enemies in opposite orders. Check that the survivor stays visible. |
| 05 Member and 08 Retry | Talk to the figure. Watch the feet of both groups in the Courtyard. They should step as they approach and stand still when they stop. After returning to Floor 5 try waiting where you land. |
| 11 Relay and 12 Resume | Activate the checkpoint, return to the hub, save and reload. Point 1 should return you to the podium. Check that the reward stays with you and the figure remains gone. |

On Floor 5, **walk south from the podium**, straight across the junction into the dark passage. Speak to the figure at the far end, protect the princess and defeat the Pale Nymph. After receiving the Princess’s Necklace, head north to the podium. If both storage and inventory are full, make a free item slot and speak again. The checkpoint round trip finishes this playtest.

While running, symbols can turn into shadows. The original controls also let held input advance dialogue. Release Run before stepping onto a story trigger to read at your own pace. See the [input reproductions](phase8g2-formations.md#field-observations). Report the floor, enemy or action, whether it happened in the menu or during an attack, and a screenshot if convenient.

## Reproduce

Use the [original chapter prerequisites](phase8g2.md#reproduce) through the artwork preparation step. Run `make test-phase8g2-stable` for synthetic tests. Run `make phase8g2-stable` with the prepared local inputs, WLA-DX, Mesen and Snes9x to check the control and generate a fresh session. Use `MAZE_JOBS=1` to run serially or `MAZE_COLD=1` to request new emulator captures. The [runner](../research/maze/stabilize.py) rebuilds the original chapter in memory, checks the pinned control and starter, and compares all encounter members and ordering before testing the revision.

Look under `build/phase8/maze-revision/`. The guide has annotated floor maps and Mesen captures. Open `battles.html` to compare command and action views. See `report.json` for the session, digests, inputs, patrol and battle measurements, progression and save checks. Rebuilding refreshes the report and creates another session without opening any previous profile.

## Battle evidence

The [first review](phase8g2-formations.md#formation-review) found nine failures among 18 roaming groups. The [revision](../research/maze/revision.py) keeps the same monster IDs, order, target navigation rows and enemy stats. The room-specific [assembly](../research/maze/episode.asm) supplies new image corners to those nine groups. The other nine and both bosses use their original layouts.

| Groups | Change | Regression check |
| --- | --- | --- |
| 146, 148, 154, 161, 162 | Separate the images, including the tall hair on Floor 5. | Reject intersecting rectangles before linking. Check each displayed cell against its intended image in battle. |
| 149 | Keep the large flower within the left 160 pixels. | Reject wrap in either axis and inspect both views of the party side. |
| 155, 156, 157 | Four 6-block images formerly needed 24 blocks from a pool of 20. The two identical rear images share six blocks, bringing usage to 18. | Confirm separate actors and identical block IDs. Defeat one, verify that its twin keeps all six blocks, then verify their release on the last defeat. |

The [emulator checks](../research/maze/revision_checks.py) exercise all nine through actions, cleanup and the return to the field in Snes9x. Each shared pair went from two owners to one to zero. A separate test feeds the recorded image descriptors to the [native removal path](../research/maze/retire.asm) in both orders and checks the tile buffer. The first removal must leave the buffer unchanged. The second must erase exactly six 512-byte blocks.

I reviewed all 40 Mesen captures, one command view and one mapped action view per fight. No image wrapped, lost cells or exceeded the block pool. The command window can still cover part of an enemy until the action starts. The captures sample two states per group. Other attacks, palette effects and every individual frame remain outside that guarantee.

## Field and progression

The [movement scripts](phase8-study.md#8g2h--why-the-courtyard-return-feels-busy) supply 296 waypoints across 36 patrols. Two destinations require turns, giving 298 entries after splitting those moves into vertical and horizontal legs. The SFC task uses the saved object branch byte as its waypoint cursor. It steps vertically first, then horizontally, and repeats the target list. The native game handles blocked steps and contact. Exact remaster movement speed, respawn timing and collision behavior remain unmeasured.

Each 8,500-frame Mesen floor test enters through a door. All 6, 8, 4, 8 and 10 symbols respectively matched their prescribed cells through initial travel and at least one complete repeat. Saving mid-step and using Continue preserved the six moving Floor 1 patrols. Defeating one left five. Both idle Courtyard returns kept all ten Floor 5 symbols active. The closest came within 14 cells by Manhattan distance.

| Return to Floor 5 | Earlier pursuit · frames until battle | Fixed patrols · uninterrupted frames observed |
| --- | ---: | ---: |
| Decline | 290 | 3,574 |
| Victory | 984 | 5,656 |

The connected replay started from the same slot 1 bytes as 01, visited all five floors and the Courtyard, obtained the necklace and reached the hub in **56,582 frames**. The party met the Sphinx, six roaming groups and the Pale Nymph. Roaming contacts by floor were **2, 0, 0, 1, 3**. The [pursuit runs](phase8g2-playtest.md#what-difficulty-means-here) had 10 and 17 roaming fights. This sample shows that the player can avoid entire floors of battles. It does not predict a typical encounter count. Starts 00–13 give the party 930 HP and other boosts for review. Assess normal campaign difficulty separately.

The Sphinx is present in the initial 01 save and on re-entry before victory. Winning clears the guardian. The opening action now reads **Sphinx’s Riddle** and retains the prior effect. The Courtyard requests a sprite refresh only when the pose changes. The member and retry tests compare all six actors’ positions and actual graphics at four marks, including the final standing pose.

## Verification record

Verified private cartridge SHA-256 `b65b30630754e56a3286e0e1844066deb44b814107f094b663eb10b0965676f9`. The space report lists 97,050 usable bytes remaining.

- 98 offline tests passed. The original opening battle matched all 18 hits and 119 party samples. Seven of 25 visual samples differed within the permitted floating damage-number area.
- 20 paired battle checks verified 1,356 occupied cells. Peak allocation was 20 blocks. No sampled mapped frame raised the sprite range or time overflow flags.
- 89 controller cases covered the guardian, losses and retries, room links, story choices, storage overflow, rewards, saving and reloading. The connected run saved to slot 2. A cold Continue retained the 12 fragments, one necklace and the cleared bosses. Point 1 returned the party to the Floor 5 podium.
- All 15 launchers had tested starting saves and separate working batteries. A disposable copy of the 01 disk save passed a Mesen cold boot, step and menu round trip. The Japanese, English and released enhanced build targets remain separate.
