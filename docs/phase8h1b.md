# 8H1b · Phantom Maze through Point 2

[First chapter](phase8g2-stable.md) · [Reference findings](phase8h1a.md) · [Gate tests](phase8-study.md) · [Roadmap](phase8-roadmap.md)

This private preview connects the entrance and Floors 1–10. **Point 2 on Floor 10 is the end of this build.** Both seal readings let you stay or return to the entrance. There is no playable path to Floor 11 or the Boy detour.

## Start a playtest

Open `build/phase8/maze-second/index.html`. Copy the session path into Finder’s Go to Folder with ⇧⌘G. Double-click **15-floor6.command**, choose **Continue → slot 1**, step north and select **Keep going**. Start 01 instead for the route from the entrance. Quit Mesen before changing launchers. Use slot 2 or 3 to preserve the starting position in slot 1.

Each launcher has its own cartridge name, profile, read-only seed and working battery. Open the same launcher to resume. Rebuilding creates a separate session. Keep saves with their matching test cartridge. The public builds lack these rooms. Most starts use a boosted test party with six equipped Mage Rings. The memory awards one additional ring.

For a short replay, open **26-floor5-arts.command**, choose **Continue → slot 1** and press **A** to start Khalid’s memory. Choose **I'll protect her!** to fight. Use Gekkabijin for Bullrush and Scattered Petals, or switch to the Dragon Scale Blade for Gale Slash and Doppelslasher. All six characters have these four arts equipped and mastered, plus room to spark another art. The opening uses the same isolated encounter as 05. Patrols resume on returning from the memory. Earlier sessions with only 00–25 still have **05-khalid-member.command** for the original quick start.

| Start | What to check |
| --- | --- |
| 01 Map | Walk north to the Sphinx. Try leaving to the world map and returning. Listen for the sound at a floor door and check Julian’s head as he approaches. Return through the south exit to check the closed door. |
| 05 Member and 08 Retry | Watch both groups approach in the Courtyard. Check the spacing, steps and stop. The camera should hold still. |
| 11 Relay and 12 Resume | Try all choices. Point 1 leads to Floor 6. Keeping the checkpoint and starting again from Floor 1 should leave the rewards intact. |
| 15 Floor 6 | Walk north for the second series of patrols. Try a few fights, including the paired enemies on Floor 7. Watch the survivors as enemies vanish. |
| 16 Away, 17 Member and 18 Alias | Press A. Compare the first lines, watch the Dining Room and try **Run away**. Speak again and choose **Talk**. The member and alias should both get Tatyana’s response. |
| 19 Retry and 20 Loss | Try the second conversation or challenge Taotie with ordinary opening equipment. Check a fresh attempt after defeat. |
| 21 Storage and 22 Pending | Win with a packed bag. In 22, make a free row and speak to the figure again. The ring should arrive once, without another fight. |
| 23 Low and 24 Open | Step north. Check the warning before the fourth Gate closure and the trial boundary after it. Test both return choices. |
| 25 Point 2 | Step north and try Point 2, Point 1, the beginning and Cancel. Point 2 puts you south of the seal on Floor 10. |
| 26 Floor 5 arts | Replay the Courtyard with equipped arts. Check both weapon menus and watch for HP and sword growth after the fight. |

On Floors 5 and 10, follow the passage south from the pedestal to the figure. Resolve the memory and collect the reward, then head north. On Floor 5, protect the princess. On Floor 10, choose **Talk**. Check the atlas for the blue exits, green arrivals and violet figures. You can switch off the patrols and fragments independently. The notes form saves to a local text file.

Running can leave only the enemies’ shadows visible. Release Run before entering a dialogue trigger to avoid advancing the text. These are the [original input behaviors](phase8g2-formations.md#field-observations).

### Growth in the test saves

The accelerated party starts with 930 HP, level 48 in all five weapon groups and 180 WP. The [growth calculation](../src/code/battle_growth.asm) compares HP and weapon levels with enemy rank and character affinity. WP uses a separate [capacity calculation](../src/code/growth_tables.asm) that reaches 250 for this party. In the Pale Nymph replay all five sword thresholds were zero and two characters gained WP. Start 26 uses 650 HP, level 26 and the same 180 WP. It leaves the encounter data and growth rules unchanged. Individual gains still depend on actions and rolls.

### Playtest feedback for the next build

The playtest reached Point 2 on Floor 10 and showed the expected Abyss warning before the fourth Gate closure. The floor doors and walking animations felt good. Keep the strong party for quick retests. The WP observation was a question about progression. Pair the Floor 5 shortcut and four equipped arts with the original 930 HP and level 48 weapons for the next playtest. The lower stats in the current 26 launcher were for checking growth.

**Railings.** Check the Dining Room stairs, hub and podiums on Floors 5 and 10. At the Floor 10 seal the back rail covers Julian’s hair while he stands on the circle in front of it. The same clipping is visible on the siblings in the Dining Room. Check both sides with the actor’s feet as the depth reference. The railing should cover a character behind it and leave the head visible when the character stands in front. Preserve the existing walking animation and check other podiums that reuse this artwork.

**Memory scenes**

* The remaster’s Courtyard event at lines 20676–20697 removes Ludwig and the three soldiers together with `move_data430`, waits, then brings in the enemy with `move_data431`. Check the four accelerating flashes in each stage, the dimming, sound cues and enemy zoom. The current alternating effect can briefly overlap the sprites.
* Check Khalid’s visible turns and the princess’s disappearance on both branches.
* In the Dining Room, Tatyana looks left and right, turns up, and reacts to two sound cues with pauses. She hides immediately after her line. Restore that lead-in and stagger the siblings’ entrances as in lines 21281–21301. Keep the instant hide here.
* Before Taotie appears, the other three characters blink out together. After a short pause Taotie blinks in. Reuse the Courtyard effects and check the dimming, sound and zoom against lines 21535–21562.

## Reproduce

Prepare the pinned [builds, inputs and artwork](phase8g2.md#reproduce) through `make phase8g1`. Use the same WLA-DX, Python packages, Mesen and Snes9x core. Keep the private reference files in their original ignored locations.

```sh
umask 077
make test-phase8h1b
make phase8h1b
```

The first target runs 105 offline tests. The second also verifies 27 room products, reconstructs the approved Chapter 1 control in memory, compares the original encounters and event IDs, links the private preview and runs the [verification driver](../research/maze/relay.py). Set `MAZE_COLD=1` to refresh emulator traces or `MAZE_JOBS=1` to serialize independent cases. The verified captures otherwise depend on the exact image, seed and script. No previous session is required.

Look in `build/phase8/maze-second/` for the atlas and playtest instructions in `index.html`, the two views of every fight in `battles.html`, and measurements and session details in `report.json`. All screenshots, generated art, emulator files, databases and cartridge data stay local. No patch is generated.

## Verification and limits

- **Field.** The [second chapter](../research/maze/second.py) drops foreground priority on the door panel on Floors 1–4 and 6–9. At the threshold the native cue 53 hex plays and the panel clears for the fade. Room data stays closed for the return. The [controller checks](../research/maze/second_checks.py) trace the cue, panel and destination on all eight approaches. The Courtyard camera stays fixed. The six actors now advance one pixel every three frames across 96 pixels. Both approaches retain their walking poses, spacing and final marks.
- **Progression.** Mesen traveled from the 01 fixture to the world map and back, through ten floors, 24 fragments, both scenes and 14 battles, including all three bosses. The 84,337-frame run used controller input after boot. It committed a hub save to slot 2. Snes9x resumed it and reached Point 2. A disposable restart inherited the necklace and seven Mage Rings, reset Maze progress and cleared the Pattern unlock. Regular Continue, saves, NG+ and a field battle were compared to Enhanced. The allowed differences in floating damage-number timing remain documented in the checks.
- **Encounters.** The 44 new routes bring the total to 80. Every slot followed its approach and a full loop. All 36 roaming groups and three bosses passed the [two-state renderer audit](../research/maze/formations.py). The nine previous adjustments and 18 second-block groups also ran through actions and cleanup. Groups 155–157 and 165 share only the last identical image pair. Tests retire either copy first and verify the last release. The two captured views sample a command and an action. Other attacks, effects and party layouts still benefit from playtesting.
- **Family.** The scene uses active party rows including reserves. The suite covers all eight leads, identity 18, aliases 33–40 and a dismissed member. Story choices cover refusal, a cold retry, loss, victory and an already completed visit. The Dining Room is a scripted scene. The remaster’s dialogue comes from local inputs. The field staging and menu layout are SFC adaptations.
- **Rewards.** Taotie has 8,600 HP, spark level 24 and pages 30 and 37. The [reward checks](../research/maze/second_rewards.py) keep the native selectors. Four battles pin the random stream at reward selection to observe a miss, Twig of Life, Morax Leather and Myst Ring. The unique Mage Ring is independent. The Enhanced bag and warehouse limit is nine copies per stack. A full bag tries storage. When both are full the figure holds a claim. The seal waits until collection. The rare audit compares 46 group/enemy combinations and exercises the four featured rare selectors, weapon removal, full hands and the independent Staff of Glory quest. The native attack formulas and random distribution remain in use.
- **Workshop.** The saved win unlocks recipe 39. A separate refused save stays locked. The harness queues real smith and shop interactions, makes one smith available, marks competing projects finished and advances the 15-turn timer after observing a pending order. It never supplies the Pattern unlock. It checks delivery, a slot 3 save, reload, repeat entry, cancellation, rejection at 7,999 and purchase for 8,000. This is an accelerated workshop test. The connected walk ends at the hub.
- **Gate.** The seal reads the high nibble at 7E:F4B0 without changing either half. Values 0–4 give the blocked reading. From 5 onward the preview announces its endpoint. Both branches set Point 2 and allow a safe return. Separate [native flag replays](../research/maze/closures.py) check 192 closure sequences covering all orders and both initial states. They exercise event commands in isolation. The full campaign through four Gate battles and the next detour remain outside this preview.

## Storage

The [paged reader](../research/maze/library.py) links 144 local event IDs and three continuations in three pages. The 147 bodies occupy 20,622 bytes and their directory takes 747. A separate reader checks every body and bank boundary. After guards, 83,501 usable bytes remain in the audited mirror areas. The largest contiguous span is 14,058 bytes. This is the measured free space on this link. It does not guarantee that every remaining scene fits. The experimental phrase decoder stays disabled.

The save layout is unchanged. The preview verifies the reserved bits against the 211 treasure indices. F501 bit 3 records arrival and its high nibble counts second-chapter fragments. F505 bit 7 adds Point 2. F506 bits 5–7 record the first choice, an outstanding claim and collection. The existing first checkpoint, necklace and first fragments remain independent. The native workshop still owns F4DA bit 5 and F4E0 bit 0.
