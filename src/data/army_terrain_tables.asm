; Party fields 18, 1A, 1C, 1E and position 0D through an alternate base.
.BANK 3 SLOT 0
.ORG $63B0
.SECTION "ArmyPartyMetrics" FORCE
ArmyPartyMetrics:
    .DW PartyAttackMetric, PartyDefenseMetric, PartySpeedMetric, PartyResolveMetric, PartyPositionMetric
ArmyPartyMetricsEnd:
.ENDS

; Opposing field readers in the same order.
.BANK 3 SLOT 0
.ORG $64C4
.SECTION "ArmyEnemyMetrics" FORCE
ArmyEnemyMetrics:
    .DW EnemyAttackMetric, EnemyDefenseMetric, EnemySpeedMetric, EnemyResolveMetric, EnemyPositionMetric
ArmyEnemyMetricsEnd:
.ENDS

; Effect ID from byte two of an EF:D3D1 terrain definition.
.BANK 3 SLOT 0
.ORG $6856
.SECTION "ArmyTerrainEffects" FORCE
ArmyTerrainEffects:
    .DW SkipArmyTerrain, ReduceTroopAttributes, ShiftTroopTerrainY, ShiftTroopTerrainX
    .DW TestArmyBarrier, RestoreTroopAttributes, SlowTroopTerrain, ClearTroopSlow
    .DW DamageArmyObstacle, StopTroopTerrain, TestEnemyBarrier
ArmyTerrainEffectsEnd:
.ENDS

; Side, group selector, property, group count. Count zero means all.
; 80 is a register read, 81 selects the last group.
.BANK 3 SLOT 0
.ORG $5957
.SECTION "ArmyMetricInputs" FORCE
ArmyMetricInputs:
    .DB $00, $00, $18, $01
    .DB $00, $00, $1A, $01
    .DB $00, $00, $1C, $01
    .DB $00, $00, $1E, $01
    .DB $00, $00, $00, $01
    .DB $00, $00, $18, $00
    .DB $00, $00, $1A, $00
    .DB $00, $00, $1C, $00
    .DB $00, $00, $1E, $00
    .DB $00, $00, $00, $00
    .DB $01, $00, $18, $01
    .DB $01, $00, $1A, $01
    .DB $01, $00, $1C, $01
    .DB $01, $00, $1E, $01
    .DB $01, $00, $00, $01
    .DB $01, $00, $18, $00
    .DB $01, $00, $1A, $00
    .DB $01, $00, $1C, $00
    .DB $01, $00, $1E, $00
    .DB $01, $00, $00, $00
    .DB $00, $80, $02, $00
    .DB $00, $80, $03, $00
    .DB $00, $81, $00, $01
    .DB $01, $81, $00, $01
ArmyMetricInputsEnd:
.ENDS
