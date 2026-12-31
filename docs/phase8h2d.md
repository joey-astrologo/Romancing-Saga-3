# Phantom Maze through Point 4

[Third relay](phase8h2b.md) · [Roadmap](phase8-roadmap.md) · [Build runner](../research/maze/fourth_run.py) · [Controller checks](../research/maze/fourth_checks.py)

This private 8H2c–8H2d playtest ends at the Floor 20 pedestal. Point 4 offers a return to the entrance or a stay on Floor 20. The summit and Yama remain outside this build.

## Start a playtest

Open `build/phase8/maze-fourth/index.html` and use **Copy path** in Finder’s Go to Folder dialog. Double-click a numbered launcher, choose **Continue → slot 1** and save in slot 2 or 3. Quit Mesen before switching starts. Reopen the same launcher to resume. Keep the old sessions with their original cartridges.

The guide has 21 navigable maps with separate controls for exits, arrivals, fragments, story markers and patrols. The gallery pairs the last Point 3 build with the new candidate. Use **Save notes** to keep your checklist and comments locally.

| Start | Review |
| --- | --- |
| **33-boy-away** | Check your usual controls. Press A, choose to follow, then watch the Temple bells, the crossing under the Bridge and the rescue. |
| **34-boy-member** | Check controls again after changing launchers. The Boy steps out of the party. Compare dialogue and the elephant’s reaction. |
| **39-point3** | Go north and choose Point 3. It now takes you to Floor 16. Follow the voices through Floor 19, speak to the figure on Floor 20, then go north after the reward. |
| 16, 27 and 29 | Check Bella at the chair, Boris on the way to and from the table, the port exit, and Sarah on both Continue and the party menu. |
| 38 and 41 | Start at the Floor 15 seal or skip directly to Floor 16. |
| 42–44 and 50 | Press A for the Woodland. Compare the Boy absent, present, a second attempt or Sarah as leader. Refusing leaves the figure available. |
| 45–46 | Check storage delivery with a full bag. When both are full, free a bag row and talk again. The fight should stay cleared. |
| 47–49 | Register Point 4, try its hub return, or use the ordinary opening party for a defeat and retry. |

Starts 26–39, 41–48 and 50 have 930 HP, 180 WP, level 48 in five weapon groups and four mastered arts. Gekkabijin has Bullrush and Scattered Petals. The Dragon Scale Blade has Gale Slash and Doppelslasher. These boosts belong to the disposable starts.

## What changed

- New launcher profiles inherit both regular Mesen SNES ports at build time. Only the four mappings, device type and turbo speed for each port are copied. The regular settings file is read only. Each launcher has a separate writable battery, a frozen seed and its own profile. Later controller changes in one profile stay local to it.
- Generated names use the eight-byte English fields from the Enhanced image. Both Sarah starts use Sarah’s own field. The comparison gallery shows the change in the Continue and party menus.
- Bella stops clear of the chair. Boris goes behind the table during the walk. The port actors remain above the floor as they move north. The Temple uses transparent foreground details on the chase path and adjusts priority at the near side of the bells. The Boy emerges from beneath the span on the Bridge. The SFC camera and available foreground tiles still limit the staging. The Temple fit leaves 51 foreground-mask pixels differing near walkable terrain. The backing art is unchanged.
- Maze speech uses the supplied window commands and measured English line widths. The game has three native sizes. The compiler reserves room for the pause indicator and keeps explicit pauses. Across 378 compiled readings including lead variants, 25 use small boxes, 155 medium and 198 large. Three medium requests grew to large to fit English. Choice menus have their own layouts.
- Point 3 leads to Floor 16. The five new floors have 46 fixed patrols with 496 waypoints. The 12 new fragments lead to the Woodland memory, the decision to help, Zahhak and the Deathshard. After a full-bag victory the game tries storage. When both are full, the pedestal waits until the reward is claimed. The hub offers all four checkpoints, the beginning and cancel.
- Floor 18 would have filled all 32 trigger cells. The game also uses the end of the action table for live state. Two five-cell strips now use one action apiece, reducing the room to 24 entries. All ten physical positions still trigger their own strip and keep the player’s coordinates. The exit to Floor 17 stays clear of the live bytes.

## Verification

The candidate SHA-256 is `a8bfa87cef6910de603b708b3312586520764e85010aafcd787ed8f3f19edf30`. The preceding Point 3 control rebuilt to `2183b462b59fcccfff590a9f6df5f8dd682a6b14199bcd18b9be38a17454150c`. The private evidence is in `build/phase8/maze-fourth/report.json`.

- The offline suite passed 117 tests. The source inventory check verified 27 rooms and 47 renders. The controller report includes 210 Snes9x trials and all 51 cold starts. The launcher audit checked 51 pairs of separate writable and frozen files against their tested seeds and compared both port settings in every profile.
- Mesen ran from start 39 to the hub in 53,089 frames without live memory edits after loading the disposable battery. It touched groups 96, 253 and 99, read all 12 fragments, entered the Woodland, defeated Zahhak at 12,600 starting HP, took the Deathshard, registered Point 4 and saved into slot 2. Snes9x loaded that slot and returned to Floor 20 through the hub menu. This continuous run starts at Point 3. The preceding areas have targeted regression checks.
- Every new patrol was observed in Mesen. All 19 new encounter groups passed command and first stable action checks, covering 1,184 mapped cells. The checks include overlap, tile ownership, position, allocation and the sampled sprite overflow flags. Zahhak uses the full 20-block pool, with separate per-cell palette data. Groups 103 and 251 use compact graphics for specific enemies. All 18 roaming groups were played back through field return. The 60 earlier formation records matched the previous build.
- Tests covered both Boy identities, the absent and present Woodland victories, Sarah’s opening, refusal with cold retry, loss and retry, full storage, later claims and repeat collection. Both Floor 18 strips were tested on every cell, with cold reloads on the last two rows. All four hub destinations, restart, cancel, and staying or returning from the seals were exercised. The eight real opening names were compared with generated defaults.
- New Game+ started from a disposable copy of the connected run’s save. The source stayed intact, the new adventure cleared Maze progress, and the four rewards carried into the new run. The ordinary opening save also loaded in the Enhanced control. Keep active Maze saves in their matching private builds.
- Earlier checks include the discovery conversation, Khalid’s movement, both reveals, Tatyana’s battle and refusal, four variants of the interlude, both Wanderlust victories, the Gate boundary, and 192 permutations of native Gate event flag changes. Those permutations test the flag logic without playing every Gate battle.

Physical controllers, console hardware, every attack frame and every possible English line break still need player review. The guide uses actual emulator captures. Woodland offscreen movements are shortened for the SFC camera. Enemy profiles were compared with the supplied reference data. Combat calculations, timing and drop rolls still use the SFC engine.

## Storage and event directory

The local table holds 207 of 240 entries. Lead-specific readings use 16-bit references in five pages, bringing the total to 297 records with 295 unique bodies. The linked reader checked all records. Bodies take 44,129 bytes and the index takes 1,505 bytes. The prior 32 KiB battery layout remains intact. The fourth fragment count uses the high nibble at F4F5, completion and registration use bits 2 and 1 at F501, and refusal and pending delivery use bits 2 and 3 at F4EB. The reserved bits were checked against all 211 native chest indices.

| Audited mirror storage | Bytes |
| --- | ---: |
| Candidate spans | 484,992 |
| Occupied | 438,519 |
| Guard bytes | 2,516 |
| Free before guards for future allocations | 43,957 |
| Usable across 860 ranges | 40,003 |
| Largest contiguous range | 7,689 |

The marker plane uses five owned bytes separately. The link leaves unmarked leading and trailing bytes alone. Static checks, ordinary English room, forest and court observations, and Enhanced Continue and New Game+ traces found no conflicting access in the guarded allocations. Future allocations still need their own audit.

## Reproduce

Use `make test-phase8h2d` for the offline suite. Prepare the [private inputs](phase8g2.md#reproduce), Enhanced build, local Python packages, WLA-DX, Mesen and Snes9x. Set `ROM`, `MESEN_BIN` and `SFC_CORE`. Run `umask 077` and `make phase8h2d` for a new session. The runner can reuse Mesen observations matching the cartridge, script, emulator and seed. Use `MAZE_COLD=1` for fresh field captures. Keep all private inputs, playtest images, reports, saves and captures local.
