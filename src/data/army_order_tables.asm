; Setup per order, party then enemy.
.BANK 3 SLOT 0
.ORG $8A2E
.SECTION "ArmyOrderStarts" FORCE
ArmyOrderStarts:
    .DW InitializePartyOrder, InitializeEnemyOrder
    .DW SplitPartyBehavior, SplitEnemyBehavior
    .DW GuardParty, GuardEnemy
    .DW ExchangePartyGroups, ExchangeEnemyGroups
    .DW HoldPartyPosition, HoldEnemyPosition
    .DW LockPartyRetreat, LockEnemyRetreat
    .DW TurnPartyAway, TurnEnemyAway
    .DW InitializePartyOrder, InitializeEnemyOrder
    .DW InitializePartyOrder, InitializeEnemyOrder
    .DW RestorePartySpacing, RestoreEnemySpacing
    .DW ReleasePartyLeader, ReleaseEnemyLeader
    .DW SwapFirstPartyGroups, SwapFirstEnemyGroups
    .DW SetPartyRear, SetEnemyRear
    .DW GuardPartyExceptLast, GuardEnemyExceptLast
    .DW GuardPartyExceptFirst, GuardEnemyExceptFirst
    .DW GuardPartyHalf, GuardEnemyHalf
    .DW GuardPartyHalf, GuardEnemyHalf
    .DW AnnounceTemporaryPartyOrder, AnnounceTemporaryEnemyOrder
    .DW ModifyPartyOnly, ModifyEnemyOnly
    .DW SetPartyBehaviorTwo, SetEnemyBehaviorTwo
    .DW ModifyPartyRear, ModifyEnemyRear
    .DW FlagPartyGuard, GuardEnemy
    .DW SetPartyRear, SetEnemyRear
    .DW AnnounceTemporaryPartyOrder, InitializeEnemyOrder
    .DW AnnounceTemporaryPartyOrder, AnnounceTemporaryEnemyOrder
    .DW ModifyAndGuardParty, ModifyAndGuardEnemy
    .DW ModifyAndGuardParty, ModifyAndGuardEnemy
    .DW RefreshPartyStrength, RefreshEnemyStrength
    .DW RefreshPartyStrength, RefreshEnemyStrength
    .DW SplitPartyDefense, SplitEnemyDefense
    .DW RestorePartySpacing, RestoreEnemySpacing
    .DW ModifyPartyExchange, ModifyEnemyExchange
    .DW ModifyPartyRear, ModifyEnemyRear
    .DW ModifyPartyRetreat, ModifyEnemyRetreat
    .DW ForceEnemyOrderTwelve, TryPartyOverride
    .DW ForceEnemyGuard, InitializeEnemyOrder
    .DW ForceEnemyRetreat, ForcePartyRetreat
    .DW MarkAndLockEnemy, MarkAndLockParty
    .DW ForceEnemyOrderNineteen, InitializeEnemyOrder
    .DW ForceEnemyOrderTwentyFive, InitializeEnemyOrder
    .DW ForceEnemyOrderFour, InitializeEnemyOrder
    .DW ReduceEnemyAttack, ReducePartyAttack
    .DW GuardPartyExceptLast, GuardEnemyExceptLast
    .DW GuardPartyExceptFirst, GuardEnemyExceptFirst
    .DW ProtectPartyLeader, ProtectEnemyLeader
    .DW GuardPartyWithoutModifiers, InitializeEnemyOrder
    .DW TurnPartyType, TurnEnemyType
    .DW SetPartyRear, SetEnemyRear
    .DW AnnounceTemporaryPartyOrder, AnnounceTemporaryEnemyOrder
ArmyOrderStartsEnd:
.ENDS

; Update per order, party then enemy.
.BANK 3 SLOT 0
.ORG $8AF2
.SECTION "ArmyOrderSteps" FORCE
ArmyOrderSteps:
    .DW HoldPartyLine, HoldEnemyLine
    .DW GuardPartyLine, GuardEnemyLine
    .DW GuardPartyLine, GuardEnemyLine
    .DW MovePartyExchange, MoveEnemyExchange
    .DW DrainPartyCharge, DrainEnemyCharge
    .DW RetreatParty, RetreatEnemy
    .DW PullPartyBack, PullEnemyBack
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW RegroupParty, RegroupEnemy
    .DW HoldPartyLine, HoldEnemyLine
    .DW MovePartyExchange, MoveEnemyExchange
    .DW AdvancePartyLine, AdvanceEnemyLine
    .DW AdvanceLastPartyGroup, AdvanceLastEnemyGroup
    .DW AdvanceFirstPartyGroup, AdvanceFirstEnemyGroup
    .DW AdvancePartyWing, AdvanceEnemyWing
    .DW AdvancePartyWing, AdvanceEnemyWing
    .DW HoldPartyLine, HoldEnemyLine
    .DW PullPartyBack, PullEnemyBack
    .DW FixedPartyCharge, FixedEnemyCharge
    .DW AdvancePartyLine, AdvanceEnemyLine
    .DW GuardPartyLine, GuardEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW PullPartyBack, PullEnemyBack
    .DW GuardPartyLine, GuardEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW DrainPartyFront, DrainEnemyFront
    .DW RegroupParty, RegroupEnemy
    .DW MovePartyExchange, MoveEnemyExchange
    .DW AdvancePartyLine, AdvanceEnemyLine
    .DW PullPartyBack, PullEnemyBack
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW AdvancePartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
    .DW AdvanceLastPartyGroup, AdvanceLastEnemyGroup
    .DW AdvanceFirstPartyGroup, AdvanceFirstEnemyGroup
    .DW SendPartyLeader, SendEnemyLeader
    .DW HoldPartyLine, HoldEnemyLine
    .DW SplitPartyAdvance, SplitEnemyAdvance
    .DW HoldPartyLine, HoldEnemyLine
    .DW HoldPartyLine, HoldEnemyLine
ArmyOrderStepsEnd:
.ENDS

; Per-troop party effects, even byte offsets.
.BANK 3 SLOT 0
.ORG $B3D4
.SECTION "PartyOrderOperations" FORCE
PartyOrderOperations:
    .DW SetPartyBehavior, ClearPartyBehavior
    .DW CountPartySpecialTypes, SetPartyVerticalStep
    .DW SumPartyPosition, RecoverPartyOrder
    .DW LowerPartyAttack
PartyOrderOperationsEnd:
.ENDS

; Opposing effects in the same order.
.BANK 3 SLOT 0
.ORG $B3E2
.SECTION "EnemyOrderOperations" FORCE
EnemyOrderOperations:
    .DW SetEnemyBehavior, ClearEnemyBehavior
    .DW CountEnemySpecialTypes, SetEnemyVerticalStep
    .DW SumEnemyPosition, RecoverEnemyOrder
    .DW LowerEnemyAttack
EnemyOrderOperationsEnd:
.ENDS

; Order 22 through 29. Failure, success, expiry, reserved.
.BANK 3 SLOT 0
.ORG $9784
.SECTION "ArmyLockMessages" FORCE
ArmyLockMessages:
    .DW $18, $17, $15, 0
    .DW $18, $20, $15, 0
    .DW $18, $21, $15, 0
    .DW $18, $22, $15, 0
    .DW $18, $23, $15, 0
    .DW $FFFF, $FFFF, $FFFF, 0
    .DW $1D, $1C, $1B, 0
    .DW $1F, $1E, $FFFF, 0
ArmyLockMessagesEnd:
.ENDS
