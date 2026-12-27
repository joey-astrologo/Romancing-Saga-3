; Fifteen effects, party then enemy.
.BANK 3 SLOT 0
.ORG $F42E
.SECTION "ArmyEffectHandlers" FORCE
ArmyEffectHandlers:
    .DW EmptyArmyEffect, EmptyArmyEffect
    .DW AdjustPartyGroups, AdjustEnemyGroups
    .DW SetEnemyGauge, SkipEnemyGauge
    .DW UsePartyMarks, UseEnemyMarks
    .DW CheckArmyZone, CheckArmyZone
    .DW ConsumeMarkedParty, ConsumeMarkedEnemies
    .DW VisitMarkedParty, VisitMarkedEnemies
    .DW ComputeArmyScatter, SkipArmyScatter
    .DW SpendArmyScatter, SkipArmyScatterCost
    .DW AdjustFirstPartyGroup, AdjustFirstEnemyGroup
    .DW AdjustLastPartyGroup, AdjustLastEnemyGroup
    .DW MarkPartyInRegion, SkipPartyRegion
    .DW ReduceEnemyGauges, SkipEnemyReduction
    .DW MarkEnemiesOnRight, MarkPartyOnLeft
    .DW DrainBothArmies, DrainBothArmies
ArmyEffectHandlersEnd:
.ENDS

; Mark 08 party actions.
.BANK 3 SLOT 0
.ORG $F9B2
.SECTION "PartyMarkHandlers" FORCE
PartyMarkHandlers:
    .DW ApplyMarkedPartyType, VisitPartyUnit, SumMarkedPartyX
PartyMarkHandlersEnd:
.ENDS

; Mark 08 enemy actions.
.BANK 3 SLOT 0
.ORG $FA48
.SECTION "EnemyMarkHandlers" FORCE
EnemyMarkHandlers:
    .DW ApplyMarkedEnemyType, VisitEnemyUnit, IgnoreEnemyPosition
EnemyMarkHandlersEnd:
.ENDS

; Selected by the word at 3E.
.BANK 3 SLOT 0
.ORG $FA6D
.SECTION "TroopFieldHandlers" FORCE
TroopFieldHandlers:
    .DW IncreaseTroopField, ReduceTroopField, DrainTroopField
TroopFieldHandlersEnd:
.ENDS

; Mode zero or four, party then enemy.
.BANK 3 SLOT 0
.ORG $FBC4
.SECTION "ArmyAreaHandlers" FORCE
ArmyAreaHandlers:
    .DW ReduceAreaGauge, ReduceAreaGauge
    .DW RollAreaGauge, RollAreaGauge
ArmyAreaHandlersEnd:
.ENDS
