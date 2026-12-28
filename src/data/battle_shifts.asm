; Right shift count. Only even indices have matching code.
.BANK 62 SLOT 0
.ORG $B4BE
.SECTION "BattleInkShifts" FORCE
BattleInkShifts:
    .DW MergeBattleInk, $FFFF, ShiftBattleInkTwo, $FFFF, ShiftBattleInkFour, $FFFF, ShiftBattleInkSix
BattleInkShiftsEnd:
.ENDS

; Left shift count for the neighboring tile.
.BANK 62 SLOT 0
.ORG $B4CC
.SECTION "BattleSpillShifts" FORCE
BattleSpillShifts:
    .DW MergeBattleSpill, $FFFF, ShiftBattleSpillTwo, $FFFF, ShiftBattleSpillFour, $FFFF, ShiftBattleSpillSix
BattleSpillShiftsEnd:
.ENDS

; Controls 24 through 29. Delay consumes one more byte.
.BANK 62 SLOT 0
.ORG $B796
.SECTION "BattleTextControls" FORCE
BattleTextControls:
    .DW BattleLineBreak, BattleTextDelay, InsertBattleNameZero
    .DW InsertBattleNameOne, InsertBattlePartyName, InsertBattleNameTwo
BattleTextControlsEnd:
.ENDS
