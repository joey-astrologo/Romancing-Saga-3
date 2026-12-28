; Seven scenario 19 mode tests. Last four share the same check.
.BANK 62 SLOT 0
.ORG $DDF3
.SECTION "ScriptedBattleEnds" FORCE
ScriptedBattleEnds:
    .DW EndPairedEnemyBattle, EndBattleOnAllyLoss, ResolveProtectedActor, EndOnFirstEnemy, EndOnFirstEnemy, EndOnFirstEnemy, EndOnFirstEnemy
ScriptedBattleEndsEnd:
.ENDS

; Property word or school byte.
.BANK 62 SLOT 0
.ORG $E136
.SECTION "BattlePropertyChecks" FORCE
BattlePropertyChecks:
    .DW TestBattleEquipmentWord, TestBattleEquipmentByte
BattlePropertyChecksEnd:
.ENDS

; Low group at E9A1, high group at E9A7. Indices are one-based before dispatch.
.BANK 62 SLOT 0
.ORG $E9A1
.SECTION "BattleEnvironmentChanges" FORCE
BattleEnvironmentChanges:
    .DW SetBattleEnvironmentOne, SetBattleEnvironmentTwo, SetBattleEnvironmentThree
    .DW SetBattleEnvironmentEight, SetBattleEnvironmentSixteen, SetBattleEnvironmentTwentyFour
    .DW SetBattleEnvironmentThirtyTwo
BattleEnvironmentChangesEnd:
.ENDS
