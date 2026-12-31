# 8H1c–8H2b · Phantom Maze through Point 3

[Previous playtest](phase8h1b.md) · [Gate research](phase8-study.md) · [Roadmap](phase8-roadmap.md)

**The playable route ends at Point 3 on Floor 15.** This is a private preview for the Phantom Maze branch. It has a separate build target, cartridge and saves. The Japanese, English and Enhanced releases do not contain this route.

## Start a playtest

Open `build/phase8/maze-third/index.html`. Use **Copy path** and paste it into Finder’s Go to Folder with ⇧⌘G. Double-click **27-boy-open.command**, choose **Continue → slot 1**, step north and select **Keep going**. All four Gates are already closed in this start. There is no need to replay Floors 1–10.

Quit Mesen before switching launchers. Each start has its own profile and battery. Save in slot 2 or 3 and use that same launcher to resume. Keep slot 1 for replays. Keep earlier sessions with their matching cartridges.

| Start | What to check |
| --- | --- |
| 26 · Floor 5 and 16 · Dining Room | Press A. Watch Khalid turn, the group disappear, Tatyana look around and the siblings come down the stairs. Check hair and feet on both sides of the railing. |
| 23 · Seal and 27 · Boy | Compare the warning with the open route. Try returning to the entrance. Select Point 2 and approach the pedestal again. |
| 28–30 · Variants | Compare the Boy in reserve, Sarah leading and a party with room to spare. Check who speaks and who is in the party afterward. |
| 31 · Floor 11 and 32 · Point 2 | Check the direct return after the interlude. Follow the voices on Floors 11–14. The atlas shows arrivals, exits, story marks, fragments and patrols independently. |
| 33–35 · Floor 15 | Press A. Try **Wait here**, speak again, then **Follow them**. Check the Temple chase, Bridge rescue and Wanderlust. Start 34 includes the Boy. |
| 36–37 · Expert Ring | With a full bag, check storage. When both are full, free a row and speak again. Check that the ring arrives exactly once. |
| 38–40 · Finish or retry | Start 38 at the pedestal after collecting the ring. Return to the hub, save and try Point 3. Start 39 skips to the hub. Start 40 uses ordinary gear to make defeat easy to test. |

**Floor 15 directions.** If you arrive near the pedestal, go south to the figure. The Temple and Bridge are scripted scenes. After the fight, collect the Expert Ring and head north to register Point 3. Choose to stay or return to the hub. Point 3 brings you back near the Floor 15 pedestal. Point 2 goes straight to Floor 11 once the interlude has finished. An earlier checkpoint preserves later progress.

Starts 26–39 use 930 HP, 180 WP and level 48 in all five weapon groups. All six characters in start 26 have Bullrush and Scattered Petals on Gekkabijin plus Gale Slash and Doppelslasher on the Dragon Scale Blade. The four arts are mastered and equipped with space for another spark. These changes apply to disposable test parties. Growth rules and roaming enemy stats stay intact.

## What changed

- [Courtyard and Dining Room](../research/maze/staging.py) use the supplied event tracks for turns, pauses, alternating visibility and staggered movement. At the two knocks Tatyana looks around and hides immediately after her line. The siblings enter 33 frames apart in the trace. At each enemy reveal the outgoing group flashes together four times, clears, then the enemy flashes in. Mesen recorded brightness 15 → 8 → 15 and the relevant sound calls. The original field walking and door routines remain in use.
- [Railings](../research/maze/episode.asm) use the actor’s ground position to raise both halves of the sprite on the near side. The hub, Dining Room and podiums on 5, 10 and 15 have bounded checks. The guide includes front and rear views and the walking scene.
- [Fourth Gate and interlude](../research/maze/interlude.py) follow the supplied event data at lines 24520–25275. The high nibble at F4B0 reaches 5 on the fourth closure. Values 0–4 register Point 2 and block further travel. At 5 or higher, returning to the entrance defers the interlude. Finishing it records completion on arrival at Floor 11. The detour uses native maps 594 → 534 → 594 → 41 → 594 with temporary actors and exits limited to the event.
- **Recruitment.** The interlude contains no command to add or dismiss the Boy. The Floor 15 event selects the current-member or absent branch at lines 21798–21801 before the history check at 21804. The preview checks the live roster including reserve and both Boy IDs. It leaves recruitment to the ordinary game. Sarah has her own farewell. The [third memory](../research/maze/childhood.py) also checks the elephant’s state and remembers a refusal.
- **Encounters.** All 52 new patrols follow fixed paths. Group 192 reuses the identical graphics of two enemies. Group 248 uses smaller 64×64 versions of the three 96×96 pictures within this formation. Both keep the original rosters. The [private boss profile](../research/maze/encounters.py) uses Wanderlust at 11,600 HP, action pages 55 and 155, pattern 1 and rank 6. The regular enemy record remains separate.

## Verification

The [controller tests](../research/maze/third_checks.py) and [build runner](../research/maze/third_run.py) write evidence to `build/phase8/maze-third/report.json`. The guide includes scene captures and command/action pairs for all 21 added battles.

- Mesen completed two connected walks. The earlier route ran 83,679 frames with 14 fights through Point 2. A separate fourth-Gate start ran 59,690 frames through the interlude, all 12 fragments, the Temple, Bridge, Wanderlust, Point 3 and the hub with seven fights. These walks used controller inputs. The Gate study replayed native flag commands for 192 cases covering 24 orders. It did not play four full Gate battles in sequence.
- Snes9x checked all 16 Gate values, all eight protagonists with their opening parties relocated to the two conversations, party sizes from one to six, an inactive sixth record, deferral and a cold resume. Both versions of the Temple refusal were saved, reloaded and retried. A loss gave no credit. Tests cover direct delivery, storage, a pending claim, both ways to free space and repeat interactions.
- All 20 roaming groups returned to the field in controller tests. Groups 192 and 197 used a sword art to survive the test. All 21 formations fit the 20-block budget and passed the sampled graphics and scanline checks. Wanderlust proposed actions 159, 9, 9 and 9 in the observed battle. This samples possible actions and rendering states. It does not exhaust every spell, effect or party configuration.
- A real slot 2 save survived a cold Continue and return to Point 3. A copy went through the NG+ menu into Julian’s opening. Maze progress cleared, and the necklace, seven Mage Rings including six from test equipment, and one Expert Ring carried over. The normal opening positions matched Enhanced. On the Point 2 NG+ sample the forest patrol reached combat sooner than Enhanced. The previous private build matched this build at frames 660, 720 and 900, including the encounter at 900.
- **Presentation limits.** The field renderer uses fixed-size sprite pieces. The remaster’s `zoomObj` would need separately scaled pictures or a different rendering path. The preview uses the flashes, dimming and native battle transition. Sound checks confirm cue dispatch. Please judge timing and sound by ear. Testing was on emulators, with no physical cartridge test.

## Storage and reproduction

The 8 MiB image has **56,205 allocatable bytes** left in the audited mirror ranges. The largest span is 13,914 bytes. The event directory uses 238 of 240 local IDs and 241 records across four pages. Plan another directory or extend dispatch before adding the fourth block. The independent reader checks each event and bank boundary. The earlier Point 2 build still reproduces its recorded hash.

The save layout stays the same. F4FD bits 1–4 count fragments, bit 5 records the interlude, bit 6 records the reward and bit 7 records Point 3. F503 bits 5 and 6 track retry and pending delivery. These bits were checked against all 211 native treasure indices. A pending reward keeps the figure available and the pedestal closed until collection.

Use `make test-phase8h2b` for the offline suite. For the full run prepare the [private inputs](phase8g2.md#reproduce) through `make phase8g1`, WLA-DX, the local Python packages, Mesen and Snes9x. Set `ROM`, `MESEN_BIN` and `SFC_CORE`. Run `umask 077` and `make phase8h2b`. Each run makes a new launcher directory. Keep cartridges, saves, reference data, captures and reports local.
