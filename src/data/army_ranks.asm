; Party squad sort field.
.BANK 3 SLOT 0
.ORG $79E0
.SECTION "ArmyPartyRanks" FORCE
ArmyPartyRanks:
    .DW RankPartyAttack, RankPartyDefense, RankPartySpeed, RankPartyResolve
ArmyPartyRanksEnd:
.ENDS

; Leader placement within either roster.
.BANK 3 SLOT 0
.ORG $79E8
.SECTION "ArmyLeaderPlacements" FORCE
ArmyLeaderPlacements:
    .DW InsertLeaderMiddle, InsertLeaderFirst, InsertLeaderLast
ArmyLeaderPlacementsEnd:
.ENDS

; Opposing squad sort field.
.BANK 3 SLOT 0
.ORG $7DDC
.SECTION "ArmyEnemyRanks" FORCE
ArmyEnemyRanks:
    .DW RankEnemyAttack, RankEnemyDefense, RankEnemySpeed, RankEnemyResolve
ArmyEnemyRanksEnd:
.ENDS
