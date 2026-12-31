# 8G2 · Phantom Maze, the first five floors

For the updated launchers and results see the [fixed patrol revision](phase8g2-stable.md). This page describes the original chapter.

[Roadmap](phase8-roadmap.md) · [Source inventory](phase8-content.md#state-and-revisit-requirements) · [Separate 27-room lab](phase8g1e.md) · [Development](../DEVELOPMENT.md)

This is an opt-in playtest. The three normal builds and their save workflows remain independent. Keep the cartridge, data files and test saves local. Use only the numbered launchers for these tests. The released game has no map descriptors for these new rooms.

## Play locally

Open `build/phase8/maze-episode/index.html`. Copy the session folder shown there into Finder’s Go to Folder, double-click a numbered command and select **Continue → slot 1**. Each launcher has its own ROM name, Mesen profile, working battery and read-only seed. Use slot 2 or 3 for a checkpoint. Opening the launcher again keeps that session’s progress. Rebuilding generates a new folder and leaves old sessions alone.

| Start | What to do |
| --- | --- |
| 00 Anna | Press A in Lance. Choose the dream serum, say yes and finish Anna’s story. Try 13 to see the earlier menu. |
| 01 Map | Walk south out of the entrance onto the Pidona region. Move up from Fort Edessa, then a little right. Select **Phantom Maze**. Walk north and speak to the guardian. |
| 02 Sphinx | Press A. Try declining and asking again. After winning, walk onto the seal to the north. |
| 03 Floor 1, 04 Encounter | Step north. These begin at the seal so that entry creates the moving enemies. The second skips the introductory speech. |
| 05–07 Khalid | Speak to the figure with Khalid in the party, leading or absent. The Courtyard plays as a scene. Refuse for a second chance, or protect the princess and fight. |
| 08 Retry, 09 Full bag, 10 Full storage | Revisit after refusing, send the reward to storage or free a bag row and speak again. One victory suffices. |
| 11 Relay, 12 Resume | Step north. Return to the hub or stay. From the hub try Point 1, restart on Floor 1 or cancel. |
| 14 Loss | Fight with the unboosted opening party. Reload the untouched starter after a loss. |

For a connected dungeon run, start at **01**. Follow the northern exits through the first four floors. On Floor 5 speak to the figure at logical (37,44), then continue north to (37,8). The chapter ends at the first checkpoint. Point 1 returns to the near side of this seal at (37,9). Floor 6 belongs to 8H1. The old lab still supports free movement on all 27 maps, including the later sets used for scripted scenes.

The starters are edited copies of the project’s controller-generated Julian opening. Most use 930 HP and strong equipment to speed up review. Position, nearby actors, travel flags and story conditions are staged. The Anna and map starts are independent. Use the area map near Pidona in a normal playthrough after unlocking the destination. The launcher list and screenshots belong to this chapter alone.

## Reproduce

Use the [8G1 prerequisites](phase8g1e.md#reproduce) and [pinned managed readers](phase8.md#repeat-the-study). The latter live in `local/phase8/packages`. Prepare the verified builds and artwork once.

```sh
umask 077
export ROM="$PWD/private/roms/rs3-jp-v1.1.sfc"
export MESEN_BIN=/Applications/Mesen.app/Contents/MacOS/Mesen
export SFC_CORE="$HOME/Library/Application Support/RetroArch/cores/snes9x_libretro.dylib"
make match english enhanced english-check enhanced-check
make phase8g1
make phase8g2-full
```

* `make test-phase8g2` runs the 64 synthetic tests without game data or emulators.
* `make phase8g2` verifies the prepared art, links the chapter and generates a fresh set of starts and floor maps without the full replay suite.
* `make phase8g2-full` also verifies the compact pack on all 27 maps, runs the two-core checks and includes a Mesen gallery. Use `MAZE_COLD=1` to refresh the Mesen captures and `MAZE_JOBS=1` for serial checks.
* Inspect `build/phase8/maze-compact.json` and `build/phase8/maze-episode/report.json` for byte ownership, input and output digests, traces, budgets and session paths. Running either chapter target refreshes the guide and report. No release patch is generated.

## 8G2a · Storage and script budget

[Row packing](../research/maze/strips.py) groups consecutive literals on one scanline. The five-byte header keeps the native output length. The high X bit distinguishes a run from a single cell. The decoder restores coordinates and unit rectangle prefixes. Block moves stage packed data at the end of its destination, then the [65816 reader](../research/maze/atlas.asm) expands forward. The host proves that output never overwrites unread input and compares the restored program byte for byte. Incompressible streams stay literal. No cropping, palette changes, art edits or SRAM growth were needed.

| Link | Plane programs | Usable after guards | Largest single span |
| --- | ---: | ---: | ---: |
| [Original 8G1](phase8g1e.md#space-and-ownership) | 151,445 | 41,498 | 12,513 |
| Same 27 rooms with packing | 78,847 | 115,508 | 14,166 |
| Chapter with all maps retained | 78,847 | 98,902 | 14,112 |

The chapter uses 379,933 of the 484,992 candidate bytes and 1,484 bytes of existing guards. The linker reserves two bytes at either end of new allocations. Of the remaining usable space only 55,689 bytes occur in pieces of at least 256 bytes. The 139 streams use 192 pieces. An additional 162 bytes of hooks and 93 bytes of owned text marks fall outside the mirror budget. The original ledger exclusion rules still apply. Static references, sampled English paths and the two Enhanced startup routes show no observed conflict. This does not prove safety for every computed address, DMA read or late-game path.

The [encoder](../research/maze/dialogue.py) measures actual bold cells with the English font, 208-pixel wrap, four rows, native breaks, waits, pauses and eight protagonist substitutions. Counts include scripted alternatives and exclude empty readings. The projection uses example substitutions for unresolved future names and art references. It is an estimate of the text pool. The linked blocks also contain commands and menus and omit obsolete paths.

| Source window | Units | Nonempty readings | All encoded bytes | Shared bytes | Five-byte pointers |
| --- | ---: | ---: | ---: | ---: | ---: |
| L19454–20905 and L23401–23700 | 126 | 146 | 13,711 | 12,596 | 575 |
| L19454–27374 | 537 | 608 | 71,738 | 57,910 | 2,575 |

The actual 80 blocks occupy 10,157 bytes plus 640 for the directory and 922 for the interpreter and hooks’ target code. Encounter rows and profiles take 1,106 bytes. Regional data, transfer and label graphics use 2,899 bytes. Map records and the transfer program also change. Net cost against the packed lab is **16,606 usable bytes**.

[Forecast](../research/maze/campaign.py) · Charge 47,314 more bytes for shared text and pointers, 1,600 for guards, 1,792 for another 56 encounter rows and 228 for four more bosses. This leaves **47,968 bytes before remaining logic**, including the cost of fitting code into fragmented space. Three more directories and scripts of the current shape could exceed the 240 local block IDs even if the bytes fit. Introduce chapter-local target tables and split long readings at page boundaries before adding the next block. Rebudget using real emitted code for each memory. The detour, summit, wider HP handling and AI remain unpriced.

## 8G2b · Discovery and entrance

[Chapter link](../research/maze/episode.py) · The original actor on Lance map 144 at (41,23) still runs event 984. Its early three-topic conversation remains intact. Only the expanded 985 conversation checks the low nibble at F4C5 for D through F. These are the Muse states from the reference at L68758–81. The five original subjects retain their original event targets. The new sixth topic offers Anna’s explanation and commits discovery only after the last page. This build is itself the additional-content switch.

The regional reader uses a private copy of the original point lists. A final entry for the Pidona region at (104,40) shares the existing page visibility condition and also requires discovery. The label uses the existing English font and the location name **Phantom Maze**. Selecting it queues action 0E and enters map 896 at (32,60). The southern path returns to the area map. The original city table and its indices stay intact.

The entrance guardian and the north seal check the same victory bit. Refusal allows another conversation. A win reloads the hub at (32,26) without the guardian. The next seal crossing gives the appropriate opening line once. A previously unlocked checkpoint adds a three-way prompt.

## 8G2c · Live floors

* Maps 897–901 have 6, 8, 4, 8 and 10 mobile symbols. [Encounter translation](../research/maze/encounters.py) reads the pinned managed groups for scripts 6545–6562. Sparse positions are made contiguous in source order for native SFC formations. The first four floors use twelve ordered memory fragments at source trigger cells. The saved high-water mark prevents repeats, including a return through earlier thresholds.
* Sphinx and Pale Nymph use scripts 6576 and 6577, battle-local enemy rows 252 and 91, 7,200 and 4,500 HP, and spark levels 20 and 23. They set the boss escape restriction. Only the chapter maps and Courtyard can request the private rows. The game retains the SFC sprites, movement families, battle backdrop, AI and drop logic. Parameter matching alone does not establish remaster behavior or balance.
* The [event reader](../research/maze/episode.asm) uses the D00–DEF range for this build. It handles field action 0D on the scoped maps, extends opcode 4E for local control flow and uses the English fallback to classify unmarked chapter glyphs. Existing dialogue takes its regular dispatch path. The scene code hides Julian before the Courtyard fades in and moves six actors to their marks. It never gives free movement on this set.

## 8G2d · Khalid, reward and checkpoint

The revised source at L20110–20904 permits Khalid to be absent. The earlier unused rejection branch is skipped. The first exchange and replay use the high nibble at F484 to distinguish protagonist (C), member (A) and absent. After declining, the figure remains available on Floor 5 and the next conversation changes. After victory the protagonist or member has an extra oath. The Courtyard is scripted with a staged approach, dialogue, choice, disappearance effect, encounter and return. Member dialogue uses a neutral window. Fixed spellings use the project’s names. Movement and the effect timings are SFC adaptations.

The necklace is the existing Enhanced F6 accessory. A native item grant tries the bag first. A full bag sends one to storage. If both are full, a pending claim survives saving and reloading. Speak again with space available. The figure disappears after delivery. The northern seal checks the delivered state, records the first checkpoint and offers return or stay. Subsequent visits can use that checkpoint without claiming a second prize.

### Persistence

| Location in live WRAM | Packed v5 body | Purpose |
| --- | --- | --- |
| 7E:F505 | 0x288 | Flags 01 discovered, 02 Sphinx defeated, 04 intro seen, 08 memory seen, 10 delivered, 20 checkpoint, 40 pending. Bit 80 reserved. |
| 7E:F507 high nibble | 0x28A high nibble | Highest fragment ordinal, 0–12. Low nibble preserved. |

The linker checks all 211 ordinary chest indices before borrowing unused treasure positions 216–223 and 236–239. The existing journal covers these bytes. No new save version, side file or locked source slot is required. The field save name uses place 94. The NG+ replay resets both progress fields and transfers one eligible necklace to storage. The parent remains selectable. Ordinary scripted writes with computed indices, including event opcode 47, are still a release audit item.

## Verification and review boundary

[Automated routes](../research/maze/trials.py) use real controller input after loading disposable saves. Each saved transition checks the packet and compares unrelated slots. The first full chapter link has SHA-256 `e0853afe36d46b112da70d01be56c6d354f20b3f6037efebe7a716279080128b`.

* **81 Snes9x cases** cover the short Anna menu, Muse C/D/E/F, refusal and repeat discovery, one original topic, hidden and visible map destination, Sphinx refusal, victory into Floor 1 and defeat, all nine inter-room door directions, the first mobile encounter, all 18 groups on isolated contacts, all twelve fragments, early and late repeat suppression, memory refusal and retry, defeat, full-HP victories for all three party cases, reward storage and deferred claim, save/load, return, stay, resume, restart, cancel and NG+ reload. The deferred-claim test frees a row in a copy of the in-game save. No battle HP edits are used.
* **Mesen** checks nine visual sequences, including both boss battles and the return with exactly one necklace across the entire bag. The compact map comparison independently checks each of the 27 rooms. A disk-only boot verifies that the private profile reads and preserves the expected battery and can enter and leave the menu. The guide skips blank fades. Each generated starter’s digest must occur in a tested controller route.
* **Compatibility** uses a Snes9x journal save in Mesen, creates an NG+ child in Mesen and reloads it in Snes9x and the released Enhanced build on the ordinary opening map. The 20,900-frame paired opening compares 127 state samples, 119 party snapshots, 18 damage events and rendered views. The pre-existing comparison permits localized movement of the floating damage number and the saved lead actor’s pace bit with its dependent checksums.
* **Limits** · These checks join independently prepared door, event and combat tests. They do not cover a continuous campaign from Muse through the seal, every route to Lance, every possible party, or physical hardware. The enemy movement, backdrop, formation spacing, effects and remaster AI deserve hands-on review. No changes were made to the approved art or to production targets.

### Next decision

Play the route from the map and try the three Khalid starts. Review encounter frequency and difficulty with an ordinary party, the scripted pacing and the checkpoint wording. Decide whether to adjust this chapter before 8H1. The next block would move Point 1 to the Floor 6 landing, add Tatiana and Taotie, and test the Abyss Gate boundary. That work is outside this build.
