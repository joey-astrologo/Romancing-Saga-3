; Field status screen selects average power or the actor badge.
.BANK 2 SLOT 0
.ORG $00A7
.SECTION "PanelOperations" FORCE
PanelOperations:
    .DW AveragePanelPower, ReadPanelBadge
PanelOperationsEnd:
.ENDS

; The saved effect index selects both calls in order.
.BANK 2 SLOT 0
.ORG $01E5
.SECTION "PanelStatHandlers" FORCE
PanelStatHandlers:
    .DW UseStrengthDexterity, UseStrength, UseDexterityStrength, UseStrengthSpeed
PanelStatHandlersEnd:
.ENDS

; The first three effects share the strike formula.
.BANK 2 SLOT 0
.ORG $01ED
.SECTION "PanelPowerHandlers" FORCE
PanelPowerHandlers:
    .DW ComputeStrikePower, ComputeStrikePower, ComputeStrikePower, ComputeStrikePowerD
PanelPowerHandlersEnd:
.ENDS

; FE supplies only selectors zero, one and two.
.BANK 2 SLOT 0
.ORG $0953
.SECTION "BattleSubstitutions" FORCE
BattleSubstitutions:
    .DW SubstituteBattleCommand, SubstituteBattleActor, SubstituteFirstEnemy
BattleSubstitutionsEnd:
.ENDS

; Header continuation by mode, before the party is assembled.
.BANK 2 SLOT 0
.ORG $0A6C
.SECTION "EncounterParameterHandlers" FORCE
EncounterParameterHandlers:
    .DW ReadEncounterPair, ReadEncounterPair, ReadEncounterTriple
    .DW ReadEncounterPair, SkipEncounterParameters, SkipEncounterParameters
    .DW SkipEncounterParameters, ReadEncounterScript, ReadEncounterScriptAndCut
    .DW ReadEncounterCondition, RollEncounterLayout, SkipEncounterParameters
    .DW SkipEncounterParameters, ReadEncounterDuelParameter, ReadEncounterWaveFields
    .DW ReadEncounterListTail, ReadEncounterModePair, ReadEncounterListScript
    .DW SkipEncounterParameters, ReadEncounterListTail, ReadEncounterPriority
EncounterParameterHandlersEnd:
.ENDS

; The same mode indexes the spawn path after party setup.
.BANK 2 SLOT 0
.ORG $13C0
.SECTION "EnemyGroupHandlers" FORCE
EnemyGroupHandlers:
    .DW SpawnLeadOnly, SpawnRandomGroup, SpawnRandomGroup
    .DW SpawnFixedLead, SpawnSingleEnemy, SpawnScriptedEnemy
    .DW SpawnParameterizedEnemy, SpawnCountedEnemies, SpawnCountedEnemies
    .DW SpawnSingleEnemy, SpawnCountedEnemies, SpawnScriptedEnemy
    .DW SpawnCountedEnemies, SpawnDuelOpponent, SpawnWaveEnemies
    .DW SpawnEnemiesWithLayout, SpawnScriptedEnemy, SpawnEnemiesWithLayout
    .DW SpawnScriptedEnemy, SpawnEnemiesWithLayout, SpawnEnemiesWithLayout
EnemyGroupHandlersEnd:
.ENDS
