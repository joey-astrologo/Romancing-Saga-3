# Temple and Woodland playtest

[Point 4 route](phase8h2d.md) · [Roadmap](phase8-roadmap.md) · [Scene checks](../research/maze/scene_checks.py)

This private revision still ends at Point 4. Open `build/phase8/maze-stairs/stairs.html` and press **Play** to compare the previous and revised stair walks. Drag the slider or use the arrow keys to follow the purple-clad figure’s feet. The focused playtest records its launcher folder in `stair-session.json` beside the comparison.

The full build produces `build/phase8/maze-stairs/index.html`. Select **Compare movement** for the two lower bells at 4× zoom and four comparisons with 8H2d. Earlier guides in `maze-polish` and `maze-bells` still open their original builds.

## Play the scenes

Paste the session path into Finder’s **Go to Folder** dialog (⇧⌘G). The full guide also offers **Copy path**. Double-click a launcher, choose **Continue → slot 1** and press **A**. Save in slot 2 or 3 and quit Mesen before switching.

| Launcher | What to watch |
| --- | --- |
| **33 · Boy absent** | Check the gold tips on both bells below the door. The Boy passes behind the left tip and the purple-clad figure passes behind the right one. Watch both wings clear the upper bell and check the walk down the stairs. Select **Follow them** to reach the Bridge. |
| **42 · Woodland** | Both parents stay visible as they step up to the tree, speak and step away. |
| **34 and 43** | Replay the same memories with the Boy in the party. |

The [other starts](phase8h2d.md#start-a-playtest) retain their numbers. Each new launcher has its own battery and inherits the regular Mesen SNES controller mappings at creation. Keep earlier profiles and saves with the corresponding cartridge.

## Changes and constraints

The first Temple pass favored two towers and the ground reachable in free movement. The scripted chase also passes through cells outside that area. The revised fit gives five small towers and two intersecting tips first choice of transparent tiles. It matches the source silhouette along the chase and reduces the mismatch count near walkable terrain from 51 pixels to zero. Ground actors can disappear briefly behind solid stone or gold.

The SFC conversion replaced the two lower tips with grass colors while keeping their foreground outlines. The first comparison used the converted background as its color reference, so it missed the green tips. The revised build reuses the two transparent foreground tiles from the intact upper left bell. Each lower tip changes 18 pixels. The grass behind the bells, the foreground outlines and the source artwork are unchanged.

The Temple has 640 tile slots. The private build reuses the last four offscreen columns of its map copy. The fixed shot covers horizontal pixels 44 through 299. At the new east camera limit the viewport ends before pixel 384, where the padding begins. The build checks the entire retained background before replacing the two tips and checks the exact area changed afterward. If a later scene moves the camera or introduces another actor path, recheck the bounds and silhouette coverage.

The field renderer promotes both halves of the flying enemy in the Temple only. In Woodland it promotes the two parents at the tree, restoring ordinary depth once clear of the branches.

Temple event 22139 (`move_data3c8`) calls for three down-left steps from (22, 10) to (19, 13). The pursuer then walks west to (15, 13) before turning south beside the temple. The SFC map adds four columns to those X coordinates. Advancing both axes on the same tick keeps him on the staircase and puts the westward crossing 32 pixels above the old row 17 route. A 46-frame pause facing left after the flash uses the time saved by the diagonal walk. This SFC timing choice preserves the lower bell crossing, final position and next dialogue cue.

## Verification

The private runner checks the previous cartridges’ digests before comparing them. It checks each pixel of movement on the stairs and the landing, including all 24 diagonal increments. The automated comparison replays 1,596 Temple frames and 490 Woodland frames against a disposable copy that draws the actors in front. It reapplies the reference foreground, allowing the flying enemy to clear the tower and the pursuer to walk in front of the upper bell’s base when south of it. It then checks every pixel in each sampled frame. The comparison copy is never exported. These windows cover the reported movements and conversation. They exclude the Temple text over the masonry. The feeling of the stair movement and physical controller operation still warrant player review.

The Wanderlust test follows defeat, a controllable Floor 15 return and a fresh fight at full boss HP. This replaces the old assumption that a loss always occurs at one frame. The playtest also exercises both party branches, refusal and retry, save and reload, and the route through the fourth checkpoint.

The automated Point 3 run uses basic attacks and can lose. After a battle defeat with unchanged save data, the runner can restart from the same seed up to three times with different waits at the Floor 17 corridor. It records those defeats in `route.defeats`. A passing run must still complete the entire route, win the fight, register Point 4, save, reload and verify New Game+. A timeout or a missing checkpoint fails the test.

Use `make test-phase8h2e` for the offline suite. With the [private inputs](phase8h2d.md#reproduce), run `umask 077` and `make phase8h2e`. The full run writes verification details, storage accounting and the fresh session path to `build/phase8/maze-stairs/report.json`. Keep all test images and saves local.
