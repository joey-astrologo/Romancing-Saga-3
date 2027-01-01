# Inn and quest review · 8I2

**Private review complete.** On January 1, 2027, the player approved starts 14–16 covering sleeping Muse, the English party and battle names, and the return to the house after Charl goes alone. Automated checks covered the optional Yang Fan comparisons in starts 17–21.

The [original story build](phase8i1.md), [Maze integration](phase8h3d.md) and ordinary build targets remain available. The [original investigation](phase8i2.md) describes the unmodified behavior. This pass leaves combat balance, the save format and the original Vanguard scene alone.

## Start here

Use **16** for the quickest check of the party list. Open `build/phase8/quest-review/index.html` and copy the latest playtest folder path. Press ⇧⌘G in Finder, paste the path and press Return. Double-click a numbered launcher. Choose **Continue → slot 1** and press **A**. Save in **slot 2** and quit Mesen before switching. Earlier folders retain the prior build.

| Start | What to look for |
| --- | --- |
| **00 Julian** | As the party steps out, each traveler should face the direction of travel on the turn. The following narration has no speaker tail. Stop when the desert appears. |
| **03 Thomas** | The wider solo narration fits the window. The small continue prompt in the lower right is intentional. |
| **14 Sleeping Muse** | Julian starts at the head of the bed, facing down. Press A. Muse should stay asleep. Walk right, then down around the bed and over to Charl. Face him and press A. He should respond normally. |
| **15 Charl** | Talk to Charl again after his explanation. Choose “I’ll go with you.” Check all six names and the shorter lists as you choose who enters the dream. Check Charl’s name above Long Spear in combat. |
| **16 Charl, quick check** | This skips the explanation in 15. Press A and choose “I’ll go with you” to check the names. Alternatively, let Charl go alone. After Muse wakes, leave and re-enter. You should have control immediately, with Muse awake and Charl by the table. |

Optional comparisons use prepared quest stages. **17** keeps the first treasure guard even after 20 hours. Compare **18 → 19** at the second chest and **20 → 21** at the third. In each pair the guard should disappear in the later start. The separate encounter in the second room stays. Starts 00–13 are fresh copies of the [earlier scenarios](phase8i1.md#start-here).

The [exporter](../research/maze/quest_guide.py) loads the additional rooms, uses the native save menu and prepares slot 1 from the saved state. Every launcher has a private profile, a read-only seed and its own writable battery. Only supported SNES controls are inherited. The build checks the room, party leader and response to input on cold boots of copies of all 22 saves in Mesen. Keep the saves with their matching cartridge.

## The two changes at the inn

The walking animation used to update the facing graphic at the next eight-pixel boundary. [Stride](../research/maze/episode.asm) requests a refresh on the first step in a new direction during the inn gathering. Paths, timing, final poses and the desert scene are unchanged. Comparing all 483 frames from 1270 through 1752 with 8I1 found five differences lasting 14–16 frames each. The guide shows frame 1286 from both runs.

The supplied remaster uses centered narration at lines 35951 and 35990. For messages 35953 and 35992 the [dialogue builder](../research/maze/dialogue.py) uses the SFC's fixed window command `3C` with descriptors `23` (22×8) and `22` (32×10). The speaker tail at `$D5AF` is clear for both versions and still present in ordinary conversation. Line breaks, page counts and width checks match 8I1. Only script records 225 and 226 differ.

## Yang Fan

The [comparison of the two releases](https://www.kitcc.org/~pyansu/romasaga3.html) and the Japanese [diversion](https://wikiwiki.jp/sagadic/%E3%80%90%E9%99%BD%E5%8B%95%E4%BD%9C%E6%88%A6%E3%80%91) and [encounter](https://wikiwiki.jp/sagadic/%E3%80%90%E9%BB%84%E4%BA%AC%E3%80%91) lists support removing two optional treasure encounters at 10 and 20 hours. The supplied remaster records also separate the first guard from those two thresholds.

The [candidate](../research/maze/quest.py) changes three operands in event `A10` from flag `72` to `73`, reading the elapsed bits from the low half of `$F4A3`. The army script, result calculation and mandatory encounter command `19 40` in `A11` are unchanged. The [battle probes](../research/maze/quest_review.py) run the default orders and check for arrival at `A11`. For the four timed cases the probe reduces the remaining countdown to one tick at each requested boundary. The game produces its own elapsed count, result and guard tier. The early control uses normal timer speed.

| Diversion | Returned byte | Original A6 | Candidate A6 | Optional treasure guards present |
| --- | --- | --- | --- | --- |
| Early | 08 | 0 | 0 | First, second, third |
| 1 hour | 08 | 0 | 0 | First, second, third |
| 5 hours | 81 | 0 | 1 | First, second, third |
| 10 hours | 82 | 0 | 2 | First, third |
| 20 hours | 0C | 0 | 3 | First |

The remaster uses a distinct condition (304) for the first guard. Here the SFC guard keeps its original encounter across all four diversion tiers. Both entries, 448 and 449, point to the same private 76-byte descriptor with both local exits intact. The [exit checks](../research/maze/quest_checks.py) dispatch both exits from each entry and verify arrival at 458 (16,34) and 457 (60,20). Actor checks cover all four tiers in 448, 449, 458, 460 and 461, including the encounter that always remains in 458. The guard checks load the resulting tiers independently of the army runs.

## Muse and Charl

Starts 14–16 now include the earlier visit about Gon. The original introduction (event `554`) sets bit 0 of flag `B5`. On re-entry the house checks that bit separately from the dream stage in `B7`. Earlier shortcut saves skipped the introduction and left the bit clear, so the scene could replay with the wrong actors and reset the quest. This correction applies only to newly generated test saves.

The [return test](../research/maze/quest_checks.py) loads 16 and uses controller input to let Charl go alone, leave and re-enter the house. It checks that the completed stage persists, both Charl and awake Muse are present, and Julian has control. The apparent death and Charl getting up when Muse wakes are scripted.

The first version of start 14 placed Julian inside the bed at (11,17). The interaction ran even though the bed blocked movement. The corrected [save generator](../research/maze/quest_guide.py) walks from Charl to (11,12) and faces down before saving. On a cold load the test presses A, checks that the quest stage stays at 9, walks back to (22,23) and starts Charl’s conversation. This correction only changes the test save. Reopen launcher 14 and use Continue, slot 1.

In room 769 both actors can invoke `55D`. The [reported remaster fix](https://www.kitcc.org/~pyansu/romasaga3.html) prevents starting Charl’s dialogue through sleeping Muse. Both supplied remaster actor records still point to that dispatcher, so the exact implementation there remains unknown.

The SFC [event selector](../research/maze/episode.asm) ends the interaction silently only for that event in room 769, at Pidona stages 9 and A, when the addressed actor is the sleeping picture (158). It reuses an empty event and adds no quest state. Tests cover both stages, a changed actor slot when Charl is absent, the child and a different Muse variant. Charl still starts `55E` and `55F` at the appropriate stages and reaches D on the tested acceptance path. Anna's ordinary and additional topics remain accessible under their existing conditions.

### Dream party selection

Choosing to go with Charl exposed an untranslated party list in the ordinary Enhanced build too. The original Japanese name bytes serve as identifiers in the English game. The [English pub reader](../english/asm/modules/rosemary_pub_names.asm) handles its own callers, but the dream uses a different calling sequence. The opt-in [field reader](../research/maze/party_names.asm) now recognizes the two lists in room 769 and passes the live party slot from command `39` to that same renderer. `B2F` includes the leader and `B2E` lists companions. A player-entered English name still goes to the custom name renderer. No save data or party selection rules change.

The [replay](../research/maze/quest_checks.py) compares the foreground pixels of each name with the English font on starts 15 and 16. It checks the six-, five-, four- and three-row lists, a custom leader name and the resulting party after selecting Julian, Sarah, Khalid and Ellen. Charl joins them. The separate stay-behind check still reaches stage D. The guide includes the first and third lists. These samples cover the reported party and a renamed leader, leaving other recruit combinations for future testing.

### Battle names

Start 15 exposed a separate problem in the English command header. On a normal turn, the [old reader](../english/asm/modules/battle_grove.asm) has an eight-entry table. Two special encounter cases use [a separate override](../english/asm/modules/pansy.asm). The rest can fall through to the original Japanese renderer even with a fully translated weapon list. This also affects the standard English release.

The [shared correction](../research/maze/party_names.asm) gets both the width and the outline and ink planes from the existing English party graphics for IDs 8–40. The game still handles the first eight entries and typed names through the established readers. The comparison uses 41 SFC name IDs including aliases and alternate records. It makes no assumption that all are separately recruitable. The remaster’s second Charl ID (41) does not apply to the SFC game. The code uses 509 bytes in a verified English padding section at `54:1000` plus three four-byte redirects. This allocation is separate from the guarded Maze pool.

Run `make party-names` after `make phase8i2` with the same emulator environment. The [review](../research/maze/party_review.py) uses a fresh copy of the generated start 15 seed. Snes9x checks the first two dream lists and the camp names. Mesen queues a native encounter on the loaded map, takes the actual party through its first five turns and then changes only the last battle actor’s name index on repeated turns. It compares both pixel rows in memory and all bright foreground pixels on screen with the English letters. This tests the command header independently of enemy choice. It does not replay every recruitment or special battle message.

Open `build/phase8/party-review/index.html` for the side-by-side captures. The English and Enhanced subfolders contain separate private candidate ROMs and patches. Both patches apply to clean Japanese v1.1. Ordinary build products and prior playtest folders stay unchanged. The standard English test uses a temporary 8 KiB battery and the Enhanced tests use disposable RS3N media.

## Julian’s title demo

Twin Spike at `$FD:3B8E` fell below the English battle speech lookup’s lower bound of `$3BC0`. The [fix](../research/maze/intro_fix.py) extends the directory back five slots and renders “Twin Spike!” with the existing font. Four empty slots preserve the original fallback for the intervening moves. The [combined release](english.md#title-demo-update) and new 8I2 builds share these edits. Existing playtest folders retain the earlier image.

## Fire Fortress and control quests

**Keep the shortcut.** The [version comparison](https://www.kitcc.org/~pyansu/romasaga3.html) reports that it persists in the remaster. The [ticket route](https://snow-covered.com/saga/post-1247/) also works in the tested SFC conditions. With the circus placed in town 2 and Fairyville known, the paid and unpaid trials went from the booth through the regional map and atlas to Fairyville (553), then down the vine into the jungle (333). Payment reduced 100 aurum to 90 and left temporary flag AD at F. Walking away kept 100 and AD at zero.

At frame 4830 both trials repositioned the party inside 333 at (42,36) without setting the color, streak or reveal flag. Walking down triggered `6B8`. Only the paying party reached 345 and revealed the fortress. The unpaid party reached 332. The walk from the vine to that exit remains unverified. Separate fixtures check matching choices from zero through three, a wrong choice resetting two to zero, the threshold exit and the normal `6C0` entrance reset. A valid random roll can be zero, so the probe checks the multiplication result as well as the color.

Galatea’s active and cleared prayer states, all three Vanguard payments and the captain's follow-up passed on the control and candidate. No edits were made to those quests. The [earlier gaps](phase8i2.md#galatea-and-vanguard) for abandoned battles and complete ship activation remain.

## Verification and capacity

Run `make test-phase8i2` offline. With the [private setup](../DEVELOPMENT.md) used for 8I1, `make phase8i2` builds controls and the candidate, runs the checks and creates a new launcher folder. The [runner](../research/maze/quest_run.py) keeps `report.json`, `checks.json`, replay captures and traces under `build/phase8/quest-review/`. These are local review materials. No patch is packaged.

- **Regression coverage** includes 58 groups and 93 story replays, four final Gate battles, 192 flag-order combinations, eight leads with both clue states, all party sizes, the mayor’s choices and money limits, reloads, New Game+, openings, Anna and Floor 10. Three Mesen samples covered 8,950 field interrupts without a reported sprite limit or late interrupt. This is emulator coverage. A full campaign, physical hardware and the [earlier timing observations](phase8h3d.md) remain outside these checks.
- **Preservation** covers all 27 Maze maps, 178 patrol routes, 80 encounters, 392 earlier records and the hashes of Enhanced, 8H3d and 8I1. The 8I1 image still hashes to `6b8c8c8117ce07d42d309d5595d01f46b2dfb5f4d70dbe8885c8850eadff0073`. The reviewed candidate before the title demo fix hashes to `95cd8a51726eb5019ad0a5702e54daee3679c26b24a2dafab47d19331290ee06`. The rebuilt image hashes to `262954a121baf39a3a8cd2739b58c4bad25a78b3b1e3ec0f537aa353856b0f80`. Only the speech edits and cartridge checksums changed.
- **Space** in the 484,992-byte pool includes 475,737 payload bytes and 5,240 guard bytes. Of 4,015 raw free bytes, **2,479 are usable in 246 ranges**. The largest is **134 bytes**. Usable space fell by 269 bytes from 8I1. All 240 local event IDs remain occupied, with 460 records across eight pages.

Check placement again before extending the build for [8I3](phase8-roadmap.md#next-goal).
