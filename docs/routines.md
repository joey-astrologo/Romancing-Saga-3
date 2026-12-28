# Japanese routine guide

The [English routine contracts](english.md#source-and-memory-contracts) cover additional selector, name, transaction, dialogue and combat paths. Keep those entry states separate from the Japanese contracts.

Run `make routine-review` after the [private setup](../DEVELOPMENT.md). Open `build/phase6/routines.md` for a navigable contract guide and the CPU destination table. `build/phase6/routines.json` is the graph and evidence index. It is generated locally. Use hexadecimal addresses without punctuation. CPU addresses use the canonical HiROM bank even when execution used a mirror. Driver addresses are in ARAM.

## From a caller to a contract

1. Look up `C13A66` under `entries`. The `sources` include a JSR from C13A32. The target is DispatchBattleCommand in [effect_tracks](../src/code/effect_tracks.asm).
2. Follow `sections.StepBattleTracks.calls`. The caller records a length *after* the callee returns. An opcode that changes that byte changes the next PC. The 80 bit on the **slot** permits execution. The same bit in the **command descriptor** yields until next frame. A side-filter rejection can still consume bytes.
3. Read the matching `rows` element. The early RTS paths and final indirect JMP share the return pushed by the caller. The transfer wait saves Y. The caller expects that track index back. Use `sections.DispatchBattleCommand.indirect` and the [transfer catalog](integration.md) to investigate the possible handlers. See [the private command probes](../tools/review/limits.py) for the distinction between dispatch and natural reachability.
4. Check `entries` for other callers, internal entry flags, observed modes and scenarios. `sections` includes incoming and outbound cross-section branches, including physical continuations marked `next`. `resumes` lists hand-built returns. `driver.entries` and `driver.edges` use an independent four-digit address space. A slot source points into data. It does not identify the instruction that read the slot.

## Interfaces by subsystem

| Subsystem | Evidence to start with | Caller and ownership constraints |
| --- | --- | --- |
| Startup | [Boot chain](../src/code/boot_chain.asm) and InitializeWordScanlines | Copy forward over the just-written word. Overlap propagates the seed through 224 rows. An ordinary non-overlapping copy would be wrong. |
| Interrupts | [Menu](../src/code/menu_irq.asm) and [field](../src/code/field_irq.asm) vectors | D and DBR can change on the service boundary. UploadFieldSprites needs register visibility in bank zero. TickMenuPlayClock uses the WRAM bank. |
| Scheduling and input | [Frame jobs](../src/code/frame_jobs.asm) and FinishFieldFrame | Transfer, lightweight and full frames run different services. An acknowledged VBlank can be followed by line effects, band changes and a field window before the next VM tick. |
| CPU sound interface | [Sound I/O](../src/code/sound_io.asm) and EndApuSession | FF substitutes one argument. C6 installs a temporary direct page. The receiver must echo E0 then move on, even if the sender repeats the request. |
| Event VM | [Dispatch](../src/code/event_core.asm), TickEventVm and PopEventRange | Five-byte script frames and CPU stack frames are independent. Empty ranges can collapse in one tick. Cancel can discard the script stack and still wait for a window. |
| Dialogue | [Glyphs](../src/code/glyphs.asm) and AllocateTextTile | The current slot owns tile groups. A full reachable pool cannot report failure. The next window update must release space first. |
| Field and maps | [Terrain](../src/code/terrain.asm) and ReadTerrainCell | Object steps consult the row-major cell grid. The word fetch can touch a byte beyond the cell before masking to the table selector. |
| Story and presentation | [Hero traits](../src/code/hero_traits.asm) and HeroTemplateIndex | The grid slot selects a member before template scaling. An ID, a grid slot and a byte displacement are separate quantities. |
| Party and growth | [Membership](../src/code/membership.asm), PackMemberRun and UnpackMemberRun | Six live members use an 80 hex stride. The packer copies selected fields, with a byte run length that must be positive. |
| Menus and shops | [Shop](../src/code/shop.asm) and AddOneBagItem | Test A after the call. P was saved. Removal assumes a live stack. Revalidate inventory after changing a staged purchase. |
| Persistence | [Save menu](../src/code/save_menu.asm) and LoadSelectedSlot | Validate the slot before the load operation. The sum helper restores caller flags, so its value in A and the branch after the JSR are different evidence. |
| World and atlas | [Atlas](../src/code/atlas.asm) and SplitAtlasBgr | The atlas uses D=0600 and a temporary NMI. Do not pass priority as color bit 15 or the returned blue component can exceed 31. |
| Combat and battle interface | [Battle parameters](../src/code/battle_parameters.asm), LocateBattleActor and RollBattleRange | The tagged actor selects one of two WRAM arrays. Range sampling advances a separate table cursor only for increasing bounds. |
| Combat presentation | [Tracks](../src/code/effect_tracks.asm) and CountActiveTracks | Packet fields create tracks. Ten slots can be reserved for reactions. Count and step are post-tested loops, so their guard belongs at the caller. |
| Tournament and commander | TestBracketSlot, EliminateBracketSlot and CommanderPageRight | History is MSB first per byte. Restoring Y changes the flags after the mask test. The command display also crosses into battle row services. |
| Trade and shared services | [Tactics](../src/code/trade_tactics.asm) and EvaluateTradeCondition | Market clauses combine predicate results in stream order. A shared group list can influence multiple firm calculations and presentation paths. |
| Army | [Roster](../src/code/army_roster.asm), IndexArmySquad and DivideArmyByte | Select a squad before multiplying its index by eight. A zero divisor preserves the dividend as the quotient. Do not infer this convention from the processor divider. |
| SPC700 | [Host transfer](../src/spc/transfer.asm) and [echo](../src/spc/state.asm) | The DSP selector survives WriteDsp. Delay changes disable writes and restart timer one. SetTimerRate branches into a different instruction's operand. Count its bytes once. |

## Evidence policy

[Legacy rows](../analysis/contracts.json) are retained with their original effects and limits. [Additional rows](../analysis/routines.json) use exclusive ends, caller or slot, entry mode, purpose, inputs, result, volatile state, stack notes and effects. CPU mode arrays are E, P masked with 30 hex, DBR and D in decimal. Arithmetic assumes normal binary mode. Entry witnesses do not prove every possible invocation has that state. Driver P=0 denotes page-zero addressing, a reviewed precondition. The [voice counters](../src/spc/voices.asm) temporarily use page one between SETP and CLRP. The driver visit trace establishes execution only.

The [checker](../tools/review/routines.py) correlates linked listing boundaries, static sources, observed CPU contexts, terminal opcodes, external exits, call sites and interval unions. Driver symbols and instructions come from a fresh driver link checked against stock. No claims extend transitively into callees or adjacent tails. Hand review establishes semantics. Recheck them after a caller, lifetime or format changes. The 6,667 CPU sections include fragments, shared bodies and fallthroughs. The 5,221 named destinations and 160 SPC CALL or vector targets are navigation aids. Neither population is a proven total of distinct routines.
