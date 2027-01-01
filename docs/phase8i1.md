# After the fourth Gate and the Kyrdlund mayor · 8I1

**Original private story build.** The [8I2 review](phase8i2-review.md) includes the two follow-up inn fixes. [8H3d](phase8h3d.md) remains separately playable. The [8I2 investigation](phase8i2.md) ran against unmodified Enhanced. The story build includes no quest corrections, balance changes or release patch.

## Start here

Open `build/phase8/story-review/index.html`. Copy the folder path, press ⇧⌘G in Finder, paste and press Return. Double-click the numbered file. Choose **Continue → slot 1**, then press **A** facing the nearby actor. Save in **slot 2**. Quit Mesen before switching launchers. Retry from slot 1 for a different choice. These are boosted, disposable saves.

| Start | What to check |
| --- | --- |
| **00 Julian** | The group gathers at the inn. Watch the walk, lighting, memo, warning and clue after waking. Walk south to check control. |
| **02 Sarah** | She is trying to save the Boy. Check the speaker, name and sense of the warning. |
| **03 Thomas** | He is alone and knows about the eastern route. Check the solo narration and the Flowing Sands clue. |
| **08 Mayor** | Ask for 10,000, speak again, save, quit and reload. Check the curt response. Retry from slot 1 for the punch and departure. |

There is no need to replay the Maze. Other direct dream starts are **01 Ellen**, **04 Khalid**, **05 Mikhail**, **06 Monika** and **07 Katarina**. Odd numbers in 00–07 use the known eastern route. Khalid recognizes the Naj Desert even on the other branch. **09** offers only two choices after escaping the trap. **10** has no trap history. **11** has already been paid. **12** starts before a real last Gate fight. **13** starts at the Floor 10 pedestal. Step north there to play or defer the Boy’s interlude.

These starts use isolated positions and actors. In a normal game the dream follows the fourth victory and the original Lance conversation. Talking to Anna ordinarily does not replay it. The mayor’s new choices require the trap to have happened on this build. Older saves lack that history. The game does not guess based on rat quest progress alone.

## Fourth Gate

The [story link](../research/maze/aftermath.py) compares the Japanese Rev 1 sequence and the English event owners with the local remaster scripts. Source lines refer to the pinned event database. Event IDs below are hexadecimal. Positions and map numbers are decimal.

- The four entries 6C3, 61A, 69B and 57F select 6C6, 61D, 6A0 and 582 respectively when the stored count is 4. Normal fourth victory 74B and Gwayne’s 6EE increment it to 5 and converge on 74D. See [native count semantics](phase8-study.md#8h1a2--what-the-gate-count-means).
- Keep the original party changes, Lance scene and return. Replace only the last four bytes of English 75D at file offset 71E9F6. The new continuation first replays the original actor reset and local exit. This reaches map 144 at (39,17) from 145. The remaster checks additional content at L35814 before the new sequence at L35868–36582.
- Branch on the high half of F4BC, flag A4 equal to 3, at planning, at the desert and after waking. The protagonist’s response distinguishes Sarah from the other leads. At the inn, map 141, use the actual party graphics and stop adding walkers at the active party size. The original rest service 4F06 restores the three paired resources. The solo version has its own narration.
- The desert uses map 372. The vision uses an event-specific version of 594 with four figures and a central light. The ordinary map remains available outside that event. Use native dimming, flashes, movement, pauses and effect 169 for the warning. The remaster’s movie layers are represented by SFC field effects. No movie or audio files are bundled. The return is map 142 at (27,34) facing south, matching L36424.
- English adaptations include generic party or lone-traveler narration and eight shortened clues for the unknown route. The special `ffshop` branch at L36421 was found in reference test setup. It is excluded from the ordinary route. Check the rhythm of the vision and the clarity of the clue by eye and ear.

## Kyrdlund

The mayor’s event 00B tests Trade and rat quest stages 0, 1 and 6 first, matching L42391–42398. Redirect three bytes at 737E5C only after those checks. The repeat greeting and confrontation follow L42399–42413 and L44020–44092.

| State at conversation | Result |
| --- | --- |
| No trap history | Ordinary greeting |
| Trapped, rats undefeated | Punch him or walk away |
| Trapped, rats defeated | Demand 10,000 aurum, punch him or walk away |
| Previously punched or left | Ordinary greeting, no second decision |
| Already compensated | Curt reply, no second payment |

The native increment in 01E records the trap. The two assignments in 019 record victory, including Nina’s branch. The original flag handlers run in all cases. The added checks match the relocated command pointers at 67:1FB6, 6D:074A and 6D:074F. This avoids reacting to unrelated flag changes. A chest inventory check excludes conflicts with indices 132–134. Bits 10, 20 and 40 hex of F4FA hold trap eligibility, victory and payment in the existing save layout. Resolving a choice clears eligibility. Only payment sets bit 40. No slot or file format changes.

The source’s L44079–44080 encodes 10,000 little-endian and calls the money service. The English menu names the amount directly. The native [4F19 routine](../src/code/event_choices.asm) fills the purse to 10,000 and sends the excess to the reserve. This fixed grant uses the same split with a saturated 32-bit reserve to prevent rollover. The 08 start changes **8,250 + 45,000** to **10,000 + 53,250**. An already full reserve cannot accept additional overflow. Punching uses a short turn reaction with a field sound. Neither nonpayment choice changes funds.

## Evidence

Run `make test-phase8i1` for offline checks. With the [private setup](../DEVELOPMENT.md), `make phase8i1` also verifies the 27 rooms, links both candidates, runs the [acceptance checks](../research/maze/aftermath_run.py) and creates a fresh launcher folder. The guide, `checks.json`, `report.json`, emulator captures and traces stay under `build/phase8/story-review/`. Use the guide to find the active launcher folder. No personal battery is used. Only SNES port mappings, type and turbo settings are copied when available. The script checks live battery separation and read-only seeds, then cold-boots copies of all 14 exports in Mesen and verifies position, leader and expected action.

- **Controller routes.** Four prepared entrances use the original events and real fights. The observed room pairs were 809→801, 292→296, 356→357 and 54→24. All then reached 145→144→141→372→594→142. The direct tests cover both clue states for eight leads and all party sizes from one through six. The [192 order checks](../research/maze/closures.py) execute native flag operations for every permutation with both initial counts, both Bune routes and both Mikhail states. These are flag replays, including Gwayne, rather than 192 full battle tours.
- **Persistence.** The opening checks compare all eight leads with ordinary Enhanced and reload its opening saves. Mikhail’s moving NPC data can differ from Enhanced and is checked against 8H3d. Dream tests cold-load saved returns and walk south. The Floor 10 tests cover all 16 stored counts, deferral, reloading, resumption and the completed interlude. The mayor tests cover Trade, the three original stages, both rat victories, trap, all five choice paths, untouched and paid histories, empty, carry, full, overflow and saturated funds. After the trap and victories, committed quest bytes are moved into a house fixture to skip the walk. The tests save, cold-load and talk again. New Game+ resets story and Maze progress from the trap, paid and Sarah dream saves. No full original campaign or physical hardware run was performed.
- **Timing.** The three Mesen samples recorded 8,950 field interrupts and no sprite range or tile fetch overflow. These samples measure the field routines between the hooks in [integration.lua](../research/maze/integration.lua). The earlier forest timing and Yama battle sprite observations remain open.

| Sample | Interrupts | Latest scanline | Peak master clocks |
| --- | ---: | ---: | ---: |
| Julian, party of six | 3,735 | 249 | 33,862 |
| Thomas, solo | 3,735 | 248 | 32,556 |
| Payment | 1,480 | 246 | 29,284 |

## Placement and remaining space

The approved 8H3d image rebuilt to `8be51dbf5bef13355bbdc373b186f0099ae83d6e1ab18ac922bf441075c01f29`. The new private image is `6b8c8c8117ce07d42d309d5595d01f46b2dfb5f4d70dbe8885c8850eadff0073`. The ordinary Enhanced base hash is pinned in the runner. All earlier map layers, 178 patrol routes, 80 encounters and 392 prior script records compare with the control after accounting for the 19 added local event IDs and their relocated references. All 74 additional measured dialogue entries fit their windows.

The 484,992-byte protected pool holds 475,474 payload bytes and 5,204 guard bytes. The seven redirected bytes in existing English owners are accounted for separately. The usable remainder fell from 15,703 to **2,748 bytes in 255 ranges**, with a largest span of **206 bytes**. All 240 local slots are occupied. The directory has 460 records across eight pages. Static and sampled alias checks passed. Review allocation before further additions. No general-purpose decoder or expansion was added.

**Stop here for player review.** The launchers are private. No changes to recruitment, menus, combat or publication are part of this review.
