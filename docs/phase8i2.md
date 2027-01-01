# Quest continuity · 8I2 investigation

**Original investigation on the Enhanced base.** See the [separate 8I2 candidate](phase8i2-review.md) for corrections, controls and follow-up evidence. The [reproduction suite](../research/maze/quest_review.py) runs on the unchanged Enhanced base, with command comparisons against the pinned Japanese Rev 1 and the supplied remaster event database and map records. It uses disposable RAM setups for room transfers, actor conditions and timer boundaries. Each case checks the input battery is unchanged. `make phase8i1` records the evidence under `quests` in `build/phase8/story-review/report.json`. Map IDs and coordinates are decimal. Event IDs, addresses and flag values are hexadecimal.

| Candidate | Finding | Recommendation after review |
| --- | --- | --- |
| Yang Fan | Battle returns timing bits, field reads the other nibble | Highest confidence. Limit a proposed fix to the post-battle event and verify the optional guards. |
| Fire Fortress | The circus ticket and jungle route share a temporary flag | Test the entire journey from the ticket booth through Fairy Village. Check the ordinary three-choice path before deciding where to reset it. |
| Muse | Both the bedside and Charl start Charl’s branches | Check the remaster interaction filter and the correct bedside response before changing the talk target. |
| Galatea | The cleared flag already hides the actors and stops prayer | Retain the existing behavior. Verify escape and return separately if an issue is reported. |
| Vanguard | All three payouts and the captain’s next move work | Preserve the murder scene. Review the additional response separately from progression. |

## Yang Fan’s diversion

The [Japanese version comparison](https://www.kitcc.org/~pyansu/romasaga3.html) describes optional treasure guards disappearing at 10 and 20 hours in the remaster, with required fights preserved. The supplied event at L31411–31422 tests three masks after the battle. The SFC has a similar sequence, but the result is lost before the room conditions use it.

Enter A10 on a disposable start. Choose the default orders. The original army program uses timer 15, with intervals of 800 ticks, and increments register 13. It selects return bits at EF:9E20–9E5D. The probe shortens the remaining countdown to one tick once per requested interval. The unaccelerated control finishes before the first interval. The probe never writes the elapsed count, result or guard flag.

| Elapsed intervals | Returned F4A3 | Elapsed mask in low bits | A6 at A11 |
| ---: | ---: | ---: | ---: |
| 0 | 08 | 0 | 0 |
| 1 | 08 | 0 | 0 |
| 2 | 81 | 1 | 0 |
| 3 | 82 | 2 | 0 |
| 4 | 0C | 4 | 0 |

[ArmyReturnBits](../src/code/army_results.asm) ORs the result into F4A3. The A10 tail tests flag 72 with masks 1, 2 and 4. [ReadEventFlag](../src/code/event_logic.asm) reads the upper nibble for even flag IDs. The elapsed bits are in the lower nibble. All five trials reached A11 with A6 zero. A11 still contains the mandatory battle command 19 40. This establishes a concrete mismatch in the SFC path. The accelerated checks isolate the thresholds without timing an entire battle by the in-game clock.

Independently loading rooms at every A6 level confirms the downstream tests. Picture 89 in 448 appears only at 0, picture 75 in 458 at 0–1 and picture 88 in 460 at 0–2. Picture 86 in 458 stays for all four. The remaster’s d34f3a and d34f3b retain the latter two ranges. Its d34f2a uses a separate condition 304 for picture 89. Do not assume every SFC optional guard should change. Confirm which chests are affected and preserve required encounters before approving a correction.

## Fire Fortress

The [reported route](https://snow-covered.com/saga/post-1247/) involves paying for the Great Fake Show, leaving, then entering the jungle from Fairy Village. The SFC ticket event 8F0 deducts 10 aurum and sets temporary flag AD to F. The remaster L18300–18323 also uses this value.

1. Enter 499 at (32,51), face the attendant and pay. The wallet fell from 100 to 90. The unpaid control kept 100. AD was F and 0 respectively. Direct map transfers to 554 and 333 retained those values.
2. Supply each observed value to a separate 333 exit test. With no color selected or reveal set, 6B9 calls 6B5. AD in 0–2 uses the ordinary jungle path. F passed the progress threshold, reached map 345 and set the fortress reveal bit. The unpaid control stayed in 333.
3. The ordinary 6C0 entrance from 334 to 331 clears AD even starting at F. In four probes the unlocked route chose a color and the locked, fixed and already revealed routes skipped the random choice. Compare L42213–42224. The fairy’s own 6AB can fix a color independently.

These probes isolate the shared state. The world-map journey could reset it between the two locations. The tests skip that travel and do not establish a complete player route. Check the actual exits, a valid streak and a failed choice before changing any reset point.

## Muse and Anna

The [reported bedside issue](https://www.kitcc.org/~pyansu/romasaga3.html) reproduces in map 769. Set the room variant to 3 and Pidona stage B7 to 9 or A. Face down from (11,12) at the head of Muse's bed and press A. Repeat from (22,23) facing up toward Charl. At stage 9 both start 55E. At A both start 55F. The shared dispatcher 55D matches the checks at L67035–67040. Both supplied remaster actor records still point at 55D, so the table alone cannot explain a reported change in interaction. Verify any engine or scene-side filtering before selecting a replacement.

The original Anna answer 989 remained accessible before and after the dream prerequisite. The additional topic uses the source test at L68778–68780, B7 in D–F. The unchanged base showed six topics in both cases. The story link showed six before and seven after. Selecting the ordinary answer left Maze progress empty. No extra mandatory prerequisite surfaced.

## Galatea and Vanguard

- **Galatea.** Enter map 74 at (26,30) and walk north. At B5 zero the prayer action 032 runs. With bit 08 set the same action returns immediately and its actors are absent. Event 036 sets that bit before battle 19 1D. The remaster has an explicit post-victory flag at L73436 and a return check at L12402. This pair of tests compares the two entry states. A playthrough from prayer through a failed or abandoned fight remains untested.
- **Vanguard.** In map 241 at (14,16), stage 3, accept immediately, accept the first offer or insist on more. The starting 100 became 100, 3,100 or 5,100. All three advanced to 4. On a fresh load at 4, 5E0 moved the state to 5 without a second payment. At 5 and 8 the captain was reachable from (22,17). The remaster uses an extra flag at L76756 and L76863 for a response after negotiation. The captain’s four placement conditions match. Three interior variants exist on the remaster side, including rooms 925 and 964 beyond the original 240. No dead end was reproduced in these exchanges. Full ship activation and all possible interior routes remain untested. Keep the original murder sequence intact.
