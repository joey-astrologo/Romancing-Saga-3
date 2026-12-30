# 8G2e–g · First chapter review

[Playtest guide](phase8g2.md) · [Next chapter research](phase8h1a.md) · [Roadmap](phase8-roadmap.md)

## Play the original first

For this review, use the existing numbered commands in `build/phase8/playtest/episode-nmh47nty`. Open `build/phase8/maze-episode/index.html` for the original maps and controls. Choose **Continue → slot 1**. Save to a spare slot in that session. Reopening the same launcher keeps its progress. The new comparison page at `build/phase8/maze-expedition/index.html` includes the two Sphinx banners and measured encounter counts.

1. **01 Map** gives the most useful playthrough. Walk south, then find Phantom Maze near Fort Edessa in the Pidona region. Defeat the guardian, follow the northern exits and speak to the figure on Floor 5. Watch how often enemies catch you on Floors 4 and 5, particularly on returning from the Courtyard. Can you get your bearings and reach the seal comfortably?
2. **05 Khalid** isolates the decision. Decline, save, reload and protect the princess. Check the pacing, the return position and one necklace. **06** and **07** compare Khalid leading and absent.
3. **11 Relay** and **12 Resume** isolate the wording and destination. Try both staying and returning. Point 1 currently lands on the Floor 5 side. The next block is still pending.

Most review parties have 930 HP and strong gear. Use them for exploration. Difficulty with a party built during an ordinary campaign remains open. **14 Loss** uses the opening party to check defeat.

## Reproduce

Run `make test-phase8g2-night` for 72 offline tests, including eight new checks for event storage, malformed traces and the drop model. The full run uses the [prepared 8G2 inputs](phase8g2.md#reproduce), WLA-DX, both emulator paths, pinned reference files and the existing offline artwork. Once those are ready, run only the following command for this study.

```sh
make phase8g2-night
```

[The runner](../research/maze/overnight.py) links in memory and keeps its evidence under `build/phase8/maze-expedition/`. It writes a local review page, `report.json`, emulator observations and controller logs. It creates no launcher, player battery or distributable patch. The report includes test seeds by digest, addresses, battle decisions, capacities and device results. Keep the entire directory private. The traces include test save bytes. The original chapter and lab targets stay independent.

The runner reuses verified Mesen observations when the test inputs match. Set `MAZE_COLD=1` for fresh observations and `MAZE_JOBS=1` for serial case execution. Snes9x replays its cases on each run. Frame numbers and contact counts are examples from these runs. When investigating a failure, check the last `step`, `pulse` and `pad` in `control/survey.tsv` or `paged/survey.tsv` and the matching ROM and seed hashes before comparing timing.

| In-memory image | SHA-256 |
| --- | --- |
| Existing 27-room lab | `d33b92403851ce46e4d46955971dc604807ea02d7d1c907cd0087b83cd01eefd` |
| Original chapter | `e0853afe36d46b112da70d01be56c6d354f20b3f6037efebe7a716279080128b` |
| Paged chapter | `aa9813da4d21fea9deee76e2d3ef48d6a3d70a19763b45403cb0c12a94ea498d` |
| Capacity test | `178b0dc850cec2d4da76cf37a13a6d9d743bc4e356cd20a633e71a9617a262e9` |
| Banner correction alone | `e2ff736be90e67abb292634fe6cd26df29dfdc7f512b99755de0e56d4918c98a` |

## 8G2e · Connected play and recovery

[The route](../research/maze/expedition.py) reconstructs the 01 starter from a disposable Julian opening. It normalizes the lead actor’s standing bit and reseals the packet before boot. The seed matches the original 01 digest `718d269ec643ecfe87c22c108799a26e4ebf59f2b6b639eb643441e169872872`. After loading that initial battery the [Mesen driver](../research/maze/expedition.lua) uses controller input only. It reads position and event state, follows walkable paths, and advances dialogue and combat with A. No intervening warps, injected contacts, HP edits or save states.

| Run | Frames | F1 | F2 | F3 | F4 | F5 | Roaming | Bosses |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Original | 105,211 | 1 | 2 | 1 | 5 | 8 | 17 | 2 |
| Paged | 81,117 | 2 | 1 | 1 | 4 | 6 | 14 | 2 |

Both runs enter from the world map and visit rooms 896 → 897–901 → 918 → 901 → 896. They reach all 12 fragments and the guardian, Khalid, protection, victory, reward, oath, relay and return events. The progress byte at 7E:F505 advances through 01, 03, 07, 4F, 1F and 3F. The temporary claim bit clears when the necklace is granted. The trace checks the leader and positive HP at every battle start, including 7,200 and 4,500 for the bosses. The [isolated symbol tests](../research/maze/trials.py) check every member of all 18 formations.

Each run makes an in-game hub save to slot 2, checks the journal and opens those bytes on a cold Snes9x instance. Continue restores (32,26) in the hub. Point 1 returns to Floor 5 at native (41,17), logical (37,9). The checks require all fragments, exactly one F6 in the bag, zero in storage, no active boss, no escape lock and no additional save write.

Five additional Snes9x cases cover two unboosted defeats, title reloads and second attempts at full enemy HP without credit or media changes, plus declining, saving, cold reloading and winning on the changed answer. The Anna and pre-Muse cases still start separately. Neither route proves a continuous run from Muse, balance, every party composition or hardware compatibility. The two timings reflect different contacts and rolls. There is no basis here for a speed comparison or a spawn-rate change.

## 8G2f · Boss comparisons

[The audit](../research/maze/bosses.py) reads the supplied, hash-checked managed assembly and SQLite reference. Method numbers identify MethodDef rows and offsets are decimal. It decodes the actual linked 25-byte profiles, checks the original FE bank, matches all 12 core and 10 other fields for each boss and resolves AI pages by ID **and** eight ordered slots. Full comparisons live in `report.json` under `bosses`.

| Field | Sphinx | Pale Nymph |
| --- | --- | --- |
| Script / group / native enemy | 6576 / 176 / 252 | 6577 / 177 / 91 |
| HP, ordinary to chapter | 14,500 → 7,200 | 4,755 → 4,500 |
| STR / DEX / speed / endurance | 13 / 18 / 20 / 32 | 8 / 10 / 12 / 30 |
| INT / will / charm | 20 / 35 / 22 | 22 / 22 / 16 |
| Weapon / spell / growth | 16 / 20 / 28 | 12 / 22 / 33 |
| Spark, ordinary to chapter | 36 → 20 | 32 → 23 |
| Pattern / base action rank | 7 / 4 | 2 / 5 |
| Primary page | 97 · 17, 15, 143, 11, 25, 25, 28, 28 | 177 · 130, 130, 129, 129, 131, 131, 131, 131 |
| Secondary page | 98 · eight copies of 132 | 167 · 170, 171, 174, 185, 171, 187, 173, 173 |
| Drop rule / prize byte | 17 / 2 | 32 / 0 |
| Eligible items in order | Supreme Balm, Morax Leather, Dead Heart | Puissance Liquor, Heliotrope, Edelweiss |

**Sphinx.** Method 10708 at 226–248 returns the forced first-turn branch and then pattern 1. Method 3711+387 calls the first-turn lookup. The array loaded by 10786 from field 14348 maps enemy 252 to action 132. The [native pattern](../src/code/battle_ai_slots.asm) uses the last secondary slot and switches to pattern 1. Its regular page roll favors the primary on six of eight values. The other named actions include Feral Pounce, Scratch, Terrifying Wail, Needles and Gliding Spikes. Action 11 lacks a corresponding archive name. Retain it as an ID until its actual resolution is traced.

**Pale Nymph.** The first page contains three Pollen variants. The second contains Wind Dart, Snooze, Suction, Berserk, Stoneskin and Binding Thorns. Pattern 2 nominally splits the page roll four and four. Method 3714 can select the secondary early based on position and a random draw. The [SFC selector](../src/code/battle_ai.asm) also has an early secondary path. The two conditions still need paired position tests.

**What ran.** The [read-only Mesen hooks](../research/maze/bosses.lua) at C2:56D9, 56E9 and 572D distinguish selection, proposal and validated command. The observed action sequences were 132, 11, 15, 25 and 129, 130, 171, 131, 130. Command 171 switched to the spell bank. Each sequence samples one fight. A validated command alone cannot establish a hit, damage, status, animation or frequency.

**What differs.** Accuracy, power, packed attempts/scale and displayed cost inputs agree for the selected pages. Effect and evasion IDs agree after converting the reference from one-based indexing. Some managed rows represent a packed byte as a single value, including action 132. Separate fields and gameplay effects need their own checks. Method 3711+627–857 and C2:5A43 both add a growth difference divided by 32 and a turn/dungeon term to the base rank, capped at seven. The random bounds differ. Method 10713 builds a usable list, while the SFC validates a chosen action and can fall back. Preserve SFC resolution pending controlled comparisons.

**The visible difference.** The SFC label for action 132 matches the Japanese text also used by slot 241. Its English banner says *Corpse Moss*. The reference distinguishes enemy skill strings 133 (*Sphinx’s Riddle*) and 242 (*Corpse Moss*). The [separate correction](../research/maze/caption.py) renders the first title in the existing five-cell window. A [guarded draw](../research/maze/caption.asm) checks the hub, encounter 176, enemy 252 and the exact battle window. It costs 320 art bytes, 111 code bytes, two guard pairs and one four-byte call replacement. Mesen checked both 160-byte strips and the victory. Four isolated draws preserved A/X/Y and retained the old text when the room, group or enemy changed. Four guardian routes checked refusal, bypass prevention, victory and defeat. The original and paged chapter images retain the earlier wording. Review the side-by-side captures before adopting the change.

**Rewards.** Both boss rules skip column one. The observed victories tested all three remaining selectors and awarded no random item. F6 is a separate story grant. Method 4007+142 loads 16, 32 and 64 from field 14167, adds one before `Sys.Rand` at 1294–1296 and accepts zero. Method 10804 uses an exclusive upper bound. This gives 17, 33 and 65 possible results. The [native routine](../src/code/battle_rewards.asm) passes inclusive maxima 15, 31 and 63 to [RollBattleRange](../src/code/battle_math.asm). It cycles through 1,024 table bytes. Enumerating every starting index once for a single eligible enemy with these three real items and space to accept any yields 877 misses and 85, 39 and 23 successes in column order. That is a model of the SFC table under stated conditions. Real starting positions, inventory, earlier rolls and additional enemies affect results. Leave global odds unchanged.

## 8G2g · Event capacity

[The library](../research/maze/library.py) keeps ordinary actor entries, tests and two-byte choices in D00–DEF, up to 240 local labels. The [optional reader](../research/maze/episode.asm) adds `4E FB` followed by a little-endian 16-bit continuation ID. It retains the owning event in D51B. Invalid indices fall back to the end entry. The maximum count is 65,535 with IDs 0–65,534. One four-byte pointer per 64 records leads to five-byte rows containing a 24-bit address and bank-local exclusive end. Link only at explicit event boundaries. Each unit must fit a single guarded span. Identical units and common tails can share storage.

| Build | Records / pages | Index | Bodies | Interpreter | Total charged | Guards | Usable | Largest |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Original | 80 / flat | 640 | 10,157 | 922 | 379,933 | 1,484 | 98,902 | 14,112 |
| Paged | 83 / 2 | 423 | 10,169 | 987 | 379,793 | 1,504 | 99,042 | 14,112 |
| Capacity test | 592 / 10 | 3,000 | 67,837 | 987 | 440,056 | 3,580 | 38,108 | 14,094 |

All amounts are physical bytes in the same 484,992-byte pool. The linker charges headers, guards and fragmentation separately from usable room. The paged version gains 140 usable bytes even with three deliberate continuations. All bodies are read back independently. The capacity test exercises IDs 589, 590 and 591 through Anna, fragment 12 and the memory retry. It passed 53 Snes9x cases. The small paged build passed the connected route, 81 existing Snes9x cases, nine Mesen visual routes, NG+ exchange, address scans and the 20,900-frame opening comparison. The latter matched 18 damage events and 119 party snapshots.

The [measurement](../research/maze/dialogue.py) covers 537 source messages across L19454–27374, 608 per-message readings and 515 unique encodings. Text alone costs 71,738 bytes before sharing and 57,910 after sharing. The stress image adds these readings with end commands alongside the actual first chapter, including overlap. Unapproved lines have no entry from gameplay. Future names and substitutions use examples. The 38,108 usable bytes still have to cover real new logic, actors, effects, encounters, hooks and any new art. Recheck capacity after each block. The paged design is ready for review. Keep the original builder as the comparison path.
