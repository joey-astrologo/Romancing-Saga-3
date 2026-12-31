# 8H1a · Tatiana, Taotie and the second relay

The [Point 2 preview](phase8h1b.md) includes the subsequent playable work through Floor 10.

[First chapter review](phase8g2-review.md) · [Maze inventory](phase8-content.md) · [Existing items](phase8f.md) · [Roadmap](phase8-roadmap.md)

**Research only.** The first chapter still ends at Point 1 on Floor 5. These findings describe the supplied reference and the acceptance tests for 8H1b. The next block has no new playable entrance, story flag, encounter or reward in this change.

## Evidence

[The reference checks](../research/maze/boundary.py) use the local SQLite event, message and name tables, the five private navigation records, the English event catalog, and the pinned managed tables read by [the comparison tooling](../research/managed.py). L numbers refer to `events.line` in the supplied database. The local report under `build/phase8/maze-expedition/report.json` records 65 checked instruction locations in `next.anchors`, the symbol groups in `next.opportunities` and the Taotie comparison in `bosses.taotie`. Reproduce with [the chapter checks](phase8g2-review.md#reproduce). Keep the source files and generated evidence local.

### Entry and memory

* Point 1 jumps to `d40in7` at (9,69), L19776, and tests `fdmem02` for its first arrival. The following logical landings in `in8` through `in11` are (46,37), (24,19), (8,69) and (44,69). These are source coordinates before the SFC map margins. On Floor 10 the actor at (44,45) uses event 3067, picture 18 and condition 257 in range 0–14. The northern trigger at (44,8) has action [12,4]. The actor, return cell, seal and blocked resume cell are on the connected terrain.
* L20907–21119 checks `ftatrem`. F ends the exchange, 2 takes the retry route, and the initial route takes `dtat001`. Both entries branch on `ftatjan == A`. The present and absent versions have separate lines. The live entry bypasses the older `memchk5` and protagonist branches following the unconditional transfers. All 12 `nameTat` substitutions among the 73 family messages are in those bypassed sections. Do not gate the memory on recruitment. The source name at character string 19 is **Tatyana**. Keep the project’s established display spelling and [identity 18 with aliases 33–40](phase8e.md) distinct from the planning name Tatiana.
* L21075, 21111, 21197 and 21223 all transfer to `d40ev2` at (16,32) for `dtat006`. Stage the dining room as a scene. Preserve the approved artwork and check chair priority only at visible actor marks. No free exploration is required by this sequence.
* L21428–21436 maps **Talk** to `__1237` and **Run away** to `__1236`. Running records 2 at L21452 and returns to `in11` (44,46). Talking sets the no-escape bit and requests battle 179 at L21563–21565. After victory the script returns to the same cell at L21697 and tests membership again. The two endings grant F7 once, try storage on bag failure, set the state to F and enable the seal at (44,8), L21726–21749 and L21759–21781.

**Acceptance tests.** Reach the encounter naturally from Point 1. Repeat with Tatyana absent, present, an alias, and a dismissed recruit. Verify the native membership flag against each party before translating it into the new branch. Exercise first visit, refusal, save, reload, changed dialogue, death, successful retry, and a completed revisit. The actor should be available after refusal and absent after completion. Test the seal before talking, after a refusal, after a loss and after both victory branches. Capture each transition, prevent unintended contacts during dialogue, and verify control returns on reachable ground.

### Taotie and rewards

The fixed override for script 6578 specifies enemy 43. The [boss audit](../research/maze/bosses.py) compares this reference to the ordinary enhanced row. A future private encounter needs **both action pages changed** in addition to the stats. Copying the first two bosses’ stat range alone would leave the old behavior.

| Field | Ordinary | Reference |
| --- | --- | --- |
| HP / spark | 8,150 / 35 | 8,600 / 24 |
| STR / DEX / speed / endurance | 20 / 24 / 22 / 25 | 11 / 20 / 22 / 38 |
| INT / will / charm | 22 / 27 / 23 | 10 / 22 / 14 |
| Weapon / spell / growth | 30 / 31 / 35 | 18 / 14 / 35 |
| Primary / secondary | 37 / 134 | 30 / 37 |
| Pattern / action rank / drop | 2 / 4 / 19 | 2 / 4 / 19 |

Reference page 30 maps to managed row 33 and slots 8, 8, 16, 8, 16, 16, 42, 42. Page 37 maps to row 41 and slots 229, 229, 229, 123, 38, 38, 142, 152. Both ordered lists exist in the SFC data. Action 8 lacks a matching English reference name. For Life Steal (142) the native parameter is 32 and a tentative one-based conversion of reference field 4 gives 31. Check its interpretation and actual drain before changing data. The matching packed coefficients and effect IDs alone do not settle this.

| Path | What is established | What 8H1b must prove |
| --- | --- | --- |
| Mage Ring F7 | Both event branches set `F701`, then call `getItem` and potentially `sendWareHouse`. The existing Enhanced accessory grants Magic +5 and halves fixed personal MP costs. | Win on both story branches. Test a free row, an existing stack, a full bag, 99 in storage and both destinations full. Decide how to handle the last case. The recommended adaptation follows F6’s pending claim to avoid a lost unique reward or an extra kill. Check equipment, display, actual spend and persistence. |
| Myst Ring D6 | Row 19 is FF / E8 / 74 / D6 with prize byte 3. Twig of Life and Morax Leather precede the rare item. Taotie Eye 8B is enemy armor. | Observe all three outcomes and a miss on the real encounter with controlled starting indices, then an ordinary fight. Verify bag limits, earlier column priority and independence from F7. No automatic rare award, repeat farming or award of 8B. |
| Taotie Pattern CC | The [native roster service](../src/code/battle_sparks.asm) consults FE:9EA2 for enemy 43. It sets F4DA bit 5. Recipe 39 takes no material. Delivery sets F4E0 bit 0 and the shop 36 price is 8,000. | Check before and after victory on the same campaign. Confirm eligibility, order, pending state, development time, delivery, reload, shop purchase and repeated entry. A loss or refusal must leave development unchanged. |

The isolated controls exercised the [accessory suite](../enhanced/tests/accessories.py) across ten loadouts, 42 menu prices and 20 payment cases. C2:C18B left the bit clear for enemy 42, set it for 43 and retained a previous unlock. C2:E0D8 starting directly at the fourth column returned success at RNG index 75 and failure at 126. Both attempts populated the item scratch, so check the return value. The [full native selector](../enhanced/tests/availability.py) succeeded at index 73 and missed at 0. The workshop replay covered order and delivery, insufficient funds at 7,999, cancel at 8,000 and purchase at 8,000. These checks used disposable copies and separate fixtures. Only an in-game path from the new battle through development can prove the entire sequence.

### Rare opportunities on the way

The audit resolves 18 fixed scripts and 46 distinct script/enemy pairs. All fourth-column selectors agree after resolving weapon indirection in the base profiles. The following are useful target cases. The selected group, surviving equipment, eligibility, competing enemies and earlier drops still determine the actual outcome.

| Floor | Script | Enemy | Fourth selector |
| --- | ---: | --- | --- |
| 7 | 6569 | Cryptkeeper 70 | Runic Staff 2D |
| 8 | 6572 | Icarus 74 | Titan Suit A4 |
| 9 | 6585 | Gel Matter 181 | Candy Ring D0 |
| 10 | 6587 | Golden Baum 185 | Troll Stone CE |

Exercise all 18 groups on moving contact and isolated starts. Preserve sparse roster order. For Cryptkeeper test a weapon steal, an unsuccessful steal, full hands, a normal drop and a miss. Check the existing Staff of Glory story source independently. No new drop table, duplicate reward or replacement story item is justified. Compare the [native roll model](phase8g2-review.md#8g2f--boss-comparisons) with multiple eligible enemies before deciding on any probability change.

## Gate boundary

**The reference blocks stored values 0 through 4 inclusive.** Method 9979 at 185–264 compares the flag to the first and second hexadecimal digits as inclusive lower and upper bounds. At 485–506 a failed test skips the next command. L19921 checks `fgate` with `04`, followed by a jump to the blocked path. Value **5** is the first value that falls through.

The leading native candidate is event flag 140 (8C). L39694–39696 and native event 6EB offsets 123, 125 and 128 increment, test for 1 and increment again in that case. The common chain includes an initial increment at L34781 and victory increments at L34883 and L34940. This supports a first closure reaching 2 from either early state, then 3, 4 and 5. The [native flag reader](../src/code/event_logic.asm) at C0:370D returned all 16 high-nibble values from 7E:F4B0 for ID 140 and the opposite low-nibble samples for 141. This proves the byte layout. A campaign trace still needs to prove the mapping across every closure order. Never write the gate flag to open the route.

| Condition | Reference behavior |
| --- | --- |
| Blocked | L19960–20054 sets `fnotabiss` to 1. It raises `fdfloor` to 2 if needed, permits return to the entrance, or moves the hero away from the seal. “Continue” here leaves the player on Floor 10. |
| Allowed | L19924–19941 preserves an existing value from 2 through 8, otherwise sets 2. Offer forward travel or return to the entrance. L27365–27366 marks a pending detour on return if `fboyrem3` is 0. |
| Forward | L19947–19954 uses the direct Floor 11 landing only when `fboyrem3` is 1. Otherwise it goes through `e01out` (16,22) and `boyadd01`. L24528, 24987 and 25017 branch on the Boy and Sarah. The sequence also visits `m18out2` and `m17out`. L25116 and 25243 land in `in12` (7,79). L25203–25204 and 25271–25272 clear `fnotabiss` and set `fboyrem3`. |
| Point 2 | L19795–19804 sends `fnotabiss == 0` to `in12` (7,79). Otherwise resume in `in11` (44,13). L19609–19684 uses relay values 0, 1, 2, 4 and 8. Treat these as milestones. Preserve earlier destinations. |

**Planned matrix.** Capture zero through four actual closures, both initial states, Gwayne first and later, and a fourth closure by a different route. Record the gate nibble, its neighbor, the four individual gate states and the checkpoint before and after each step. Include boundary values 4 and 5 in disposable fixtures. Test returning before the detour, staying, leaving the Maze, saving, cold Continue, unlocking outside the Maze and coming back. Test Sarah leading, the Boy present or absent, a full party, completed detour and a new NG+ child. Check all five relay values for downgrade or repeated unlocks.

**Decision before 8H1b.** Keep a safe return at the second relay until the Boy sequence and its destinations are available. Agree on the fully occupied F7 case, the local Sphinx title change and whether to adopt paged events. Review chapter-one encounters and the checkpoint first.
