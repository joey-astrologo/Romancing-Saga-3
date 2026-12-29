# 8F4 · New Game+ inside New Game

[Build and play](../README.md#enhanced--new-game-preview) · [Save recovery](phase8d.md#persistence-and-recovery) · [Inheritance](phase8e.md) · [Roadmap](phase8-roadmap.md)

The Enhanced title still offers **New Game** and **Continue**. To resume where you saved, use **Continue**. To start another story with inherited progress, use **New Game**. The five Switch photos supplied for review establish the order of the screens. The SFC version keeps its own book menus, three slots, sprites, hand cursor, sounds and fades.

## Controls

Use **Up/Down** to move, **A** to choose and **B** to go back. Both questions initially select **No**. Release the button between choices.

| Screen | Choice | Result |
| --- | --- | --- |
| Start game with previous data? | No | Ordinary character setup |
| | Yes | Highlight the first eligible save, or the previous row on return |
| | B | Return to the title |
| Select a save | A on a healthy slot | Show the saved party, HP, LP and slot number |
| | A on Empty or Unavailable | Stay in the picker |
| | B | Return to the first question |
| Load this save data? | No or B | Return to the picker |
| | Yes | Choose a new protagonist, name and specialty |
| First character setup screen | B | Discard the pending restart and return to the picker, or to the first question for an ordinary game |

The party screen identifies which adventure you picked. The new game starts with the new protagonist's opening party and story. The [transfer rules](phase8e.md) still apply, including mastery and equipment limits. There is no separate carry summary.

Any healthy v5 manual save works, including an unfinished adventure. With no eligible source, **Yes** is dimmed, **No** remains selected and the question says **No usable save data.** A damaged slot with one surviving page can still be resumed through **Continue**. Save the recovered game in a different healthy slot. When changing ROM versions, use a cold boot with the battery file. An emulator state may contain older code and its own copy of the battery.

## What can change a save

**Choosing, confirming or cancelling a source never writes to the battery.** A later in-game Save can replace any healthy slot, including the source, after the normal overwrite confirmation. All three slots remain independent. Each has two pages. On overwrite the game verifies the replacement before committing it and keeps the older page. Continue selects the latest valid page automatically. Neither X nor Y can restore an older adventure. Keep an external backup for loss of the whole battery file.

The first-use **Erase all data?** prompt belongs to [initializing random memory](phase8d.md#mesen-first-launch) during an actual save. It is separate from both New Game questions.

## Implementation

* [NewGameFlow](../enhanced/asm/title.asm) intercepts the character setup call at C0:0116. Each screen uses a complete C5 menu service with its own initialization and shutdown. Selector 05 remains the original character setup. Stage zero passes selector 01 to ordinary Continue. Stages 1–3 supply the question, source list and party page. The original title no longer needs any extra graphics or button handler.
* [The C5 bridge](../enhanced/labels.py) fits inside the displaced checksum code after C5:ED2A. The linker checks the original bytes and mirrors the change. The menu uses its own NMI transfer queue. The 64 Mode 5 text cells at 4D:4800 use the English font and occupy 2,048 bytes. The picker uses free BG2 tiles 3C0–3F7 and preserves the English time, location and empty row graphics.
* [CheckPreview](../enhanced/asm/service.asm) filters the rows for the source list. Only ordinary Continue may reach the load operation at C5:850E. The picker returns after the preview. [DrawParty](../enhanced/asm/party.asm) copies the first 274 bytes of the checked save body into the disposable C5 buffer. It reads the saved protagonist name and the native ally names, and draws up to six members without unpacking a live party.
* The menu compares the selected slot and page identity on entry to the party screen and again after confirmation. A mismatch returns to the question. Only final acceptance sets a pending restart. Back from character setup clears it. [BeginCarry](../enhanced/asm/carry.asm) checks the page again after character initialization and applies the existing rules once. The save schema remains RS3N v5.

## Replay and evidence

Start from the [private emulator setup](phase8c1.md#reproduction) with the clean Japanese input and English resources. Keep build output and test saves private. From the project root, run the following commands for a focused replay.

```sh
umask 077
make enhanced
python3 -B -m enhanced.tests.rescue
python3 -B -m enhanced.tests.new_game
python3 -B -m enhanced.tests.runtime
```

The [controller test](../enhanced/tests/new_game.py) reads both halves of live BG2 cells, compares populated and empty rows with Continue, checks a six-person preview and verifies clean character setup after backing out. A second run confirms a save with 9,876 gold, backs out from character setup and reaches the ordinary opening with 100 gold and fresh storage. Mesen watches all 32 KiB of SRAM and the load entry during selection and cancellation, including Y presses on a slot with two valid generations. Its generated screenshots stay under `build/enhanced/tests/`.

| Folder | Captured frames |
| --- | --- |
| `restart/` | 260 title, 500 question, 720 picker, 1000 single-member preview, 1220 character setup |
| `newGame/` | 720 mixed board, 1000 six-member preview, 1220 setup, 1830 title after backing out |

Run the [full regression](phase8d.md#repeating-the-review) for interruption, reload, combat, inheritance and item controls. Use `make enhanced-repro` for cold and warm builds. With both products built, run `python3 -B -m enhanced.tests.integration` to apply the two patches independently to Japanese Rev 1 and audit every replacement.

In a separate visual check, all eight [libretro loader configurations](phase8c1-board.md) returned 512×224 frames at the two questions, the picker and character setup. All preserved the initial battery contents. The Mesen captures above include the extra border rows.

For the compatibility check, the [prior menu-fix build](phase8d.md#december-29-menu-update) generated an ordinary save and an NG+ save on disposable media. Both resumed on 8F4. Each was also used to start a new cycle and overwritten in its own slot. Both resulting saves resumed on the prior build. No player files were used.

## Local build

| File under `build/enhanced/` | SHA-256 |
| --- | --- |
| `rs3-enhanced.sfc` | `03ef2f885ba67bcf3e11e212bebb53dce9b79492b49296e0eb78719cfd1b4ce8` |
| `rs3-enhanced.bps` | `783d1f9f53cbafc97eae5490a5673de8b2f67f1cd017e8c68662fcba8db3db15` |

The direct patch is 2,458,074 bytes. The independent audit counted 27,780 owner ranges and 33,418 bytes differing from standard English. The Japanese and standard English ROMs and the standard English patch retained their pinned digests. Testing covers emulation and generated saves. Physical hardware and a full campaign remain untested. This is the review point before 8G.
