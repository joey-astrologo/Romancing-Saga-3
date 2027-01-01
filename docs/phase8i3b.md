# 8I3b · Formation skills

**Current playtest.** Use the [single combined build](phase8i5b.md). The earlier review below remains available for comparison.

**Private Enhanced 2.0 prototype, ready for player review.** The [investigation](phase8i3-review.md) describes the original Rev 1 behavior and the evidence from the supplied remaster. Both public builds remain unchanged.

## Play one round per launcher

Open `build/phase8/battle-playtest/index.html` for the folder, captures and checks. Double-click a launcher, choose **Continue → slot 1**, then wait for the battle to start automatically from Muse’s room. Press **Down** once in Formation Skill and confirm with **A**. Confirm the target if prompted. At the HP summary, press **A** once to see the next menu. Close Mesen without saving.

| Launcher | What to watch |
| --- | --- |
| `01-Wormhole.command` | Each Shadow Bolt should trigger one reply. The caster is first, followed by the other enemy. Watch both animations and check that the party takes no spell damage. |
| `02-No-spell.command` | Choose Wormhole again. Two physical attacks should pass through without a reply. The two other allies act, then the three casters take their ordinary turns. |
| `03-Reverse-Delta.command` | Three active allies in Open Delta can use the learned combination. Check its name, selection and attack animation. |

The shared cost display uses the SFC **WP** label. Wormhole costs two formation points up front. With or without a hit, the next menu should show one point after normal recovery. One round is enough. The [practice overlay](../research/battles/drill.asm) switches the commander to reserve, arranges the formation, supplies the skills and sets 2 FP, 10,000 enemy HP and the opening AI draw. The physical version also replaces both first-round spell IDs with basic attacks. These settings are for isolated practice. Keep the test saves with their own cartridges.

## What changed

- [Open Delta](../research/battles/prototype.py) now uses bit 3 for variant 43 at `FE:3F76`. The learning and menu readers share this entry. Existing learned flags are preserved. An older save with only bit 9 still knows Flying Crescent and will have to learn Reverse Delta.
- [Wormhole](../research/battles/wormhole.asm) uses the existing formation record at `FE:7319`, with price 2 and group targeting. The normal Commander selection and participant requirements still apply. Activation calls the existing cost routine, preserving its basic and newly sparked exceptions. Only the regular learned order is charged.
- The interception check preserves earlier SFC immunity, evasion and counter checks. For an armed order, it checks the attack direction and verifies that the data pointer matches the ordinary enemy record. Attribute mask `0F` accepts heat, cold, thunder or magic. Native routine `16` hex corresponds to managed routine 23. Excluding it produces the same 106 IDs as the remaster filter including counter exclusions. These are potential triggers. Other battle rules can prevent a hit from reaching the check.
- Each eligible target result is invalidated. **One reply per incoming cast** is a review choice. A five-target spell gets one reply, two separate casts get two. The managed investigation established the target list and a reaction count but could not confirm the number of visible replies. The interrupt uses native formation magic, damage, defense and animation. Exact damage and timing parity with the remaster remain unverified.
- A pending caster uses the waiting side command’s final byte at `$1596`. The response checks removal flags before attacking that enemy and then visits the other targetable enemies in slot order. If the caster disappears, it starts with the first remaining target. With none left it skips the animation. The delayed execution bit prevents re-entry and any repeat cost. The native round reset clears the command record. No extra persistent data is needed.
- The sorted queue keeps the party’s existing personal orders. Only the three participants move to the end, in their previous relative order. After a response those three actions are skipped. Otherwise the ordinary status and target checks still apply. This implements the remaster’s unused-turn recovery with SFC actions. Evasion learning remains a separate decision.

## Verification

Run `make test-phase8i3b` for offline checks. For `make phase8i3b`, use the existing private 8I2 build inputs, WLA-DX, Mesen and a generated start 15 from `make phase8i2`. The [runner](../research/battles/playtest.py) rebuilds the quest image including Twin Spike and checks its digest before linking. It uses 350 bytes of verified padding at `54:1210` beyond the party-name code, the 57-byte original special counter region, four redirects and three table bytes. The guarded Maze pool and event IDs are unchanged. The diagnostic and practice code occupy separate test images. No public patch is generated.

The [39 Mesen runs](../research/battles/trials.py) use disposable copies of the validated seed. The [assertions](../research/battles/verify.py) check the following.

| Group | Evidence |
| --- | --- |
| Diagnostic cartridge | All 25 learn and lookup pairs across three Reverse Delta and two Flying Crescent variants. All 256 enemy rows reached the linked gate directly. Six additional cases cover wrong direction, recursion, wrong bank, wrong order and invalid waiting state. |
| 22 candidate cases | Real menu admission with the correct and incorrect learned bits, 0–2 FP and too few casters. Four spell types, inactive and excluded actions, repeated casts, both enemy positions, removed targets, normal and unused turns, and the two cost exceptions. |
| 13 controls | Evasion boundary, blocking, escape, weapon restoration, Light Wall and delayed personal magic. The supplied test party wears Mage Rings. The delayed spell costs 3 JP on both Enhanced images and 7 JP on the new image without rings. Neither execution charges twice. |
| Three playable images | The [input-only observer](../research/battles/drill.lua) checks each exact practice image from a cold load through the next menu. Each profile receives just the saved SNES port mappings when available. |

The [controlled routes](../research/battles/round.lua) stage orders and rolls in temporary RAM. The [extra observations](../research/battles/observe.lua) capture all five HP and personal point balances. Tests for disappearing enemies and charge exceptions deliberately set those conditions. The [matrix](../research/battles/matrix.asm) directly invokes the engine routines on a disposable copy. These are checks of specific paths, not 256 natural fights. Screenshots, traces, image checksums and the latest launcher folder are in the local review directory. Keep all generated media private.
