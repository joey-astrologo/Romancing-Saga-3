; Clear 40 slots on both sides. Reserve object 55 upward for
; party troops, include the leader unless FF and index squads.
.BANK 3 SLOT 0
.ORG $6D46
.SECTION "BuildArmyParty" FORCE
BuildArmyParty:
    lda.b $2C
    sta.b $4A
    stz.b $4B
    ldx.w #$0000
BuildArmyPartyLoop09:
    lda.b #$80
    sta.w wArmyPartyTroop,x
    sta.w wArmyEnemyTroop,x
    stz.w wArmyPartyBehavior,x
    stz.w wArmyEnemyBehavior,x
    stz.w wArmyPartyMarks,x
    stz.w wArmyEnemyMarks,x
    lda.b #$FF
    sta.w $6F34,x
    sta.w $75C4,x
    lda.b #$FF
    sta.w wArmyPartySquad,x
    sta.w wArmyEnemySquad,x
    rep #$20
    stz.w wArmyPartyPush,x
    stz.w wArmyEnemyPush,x
    stz.w wArmyPartyDamage,x
    stz.w wArmyEnemyDamage,x
    stz.w $6F55,x
    stz.w $75E5,x
    stz.w $6F57,x
    stz.w $75E7,x
    stz.w wArmyPartyInflicted,x
    stz.w wArmyEnemyInflicted,x
    jsr.w NextArmyTroop
    sep #$20
    cpx.w #$0690
    bcc BuildArmyPartyLoop09
    ldx.b armyScenario
    lda.b #$55
    sta.b armyOamIndex
    lda.l $EFC06F,x
    sta.b $2E
    lda.l $EFC070,x
    sta.b $30
    sta.b $50
    ldy.w #$81EB
    sty.b captionSource
    ldy.w #$6F31
    jsr.w PopulateArmyRoster
    lda.w wArmyPartyLeader
    sta.w $6F34
    cmp.b #$FF
    bcs BuildArmyPartyAt88
    lda.b $2E
    ldy.w #$6F31
    jsr.w SetArmyLeaderStats
BuildArmyPartyAt88:
    lda.b $2C
    sta.w wArmyPartyCount
    sta.w wArmyPartyStart
    lda.b $31
    sta.w $7E90
    stz.w $6F06
    ldx.w #$6F31
    stx.w wArmyPartyUnit
    ldx.b $4A
    stx.b $2C
    stz.b $2D
    jsr.w BuildPartyArmyGroups
    ldy.w #$81EB
    sty.b captionSource
    jsr.w PreparePartyArmyGraphics
    jsr.w CompactPartyArmyGroups
    jsr.w RecordPartyGroupSpacing
    jsr.w RecordPartyTroopSpacing
    rts
BuildArmyPartyEnd:
.ENDS

; Upload EE:8000 to VRAM 4000.
.BANK 3 SLOT 0
.ORG $6DFF
.SECTION "LoadArmyObjectTiles" FORCE
LoadArmyObjectTiles:
    rep #$20
    lda.w #$8000
    sta.l A1TL0
    lda.w #$2000
    sta.l DASL0
    lda.w #$4000
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$EE
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
LoadArmyObjectTilesEnd:
.ENDS

; Upload EE:0000 and D9:6000 to VRAM 0000 and 6000.
.BANK 3 SLOT 0
.ORG $6E31
.SECTION "LoadArmyBackgroundTiles" FORCE
LoadArmyBackgroundTiles:
    rep #$20
    lda.w #$0000
    sta.l A1TL0
    lda.w #$8000
    sta.l DASL0
    lda.w #$0000
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$EE
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    lda.w #$6000
    sta.l A1TL0
    lda.w #$0A00
    sta.l DASL0
    lda.w #$6000
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$D9
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rts
LoadArmyBackgroundTilesEnd:
.ENDS

; Reset orders, statistics, 29 timer words and script registers.
.BANK 3 SLOT 0
.ORG $6E94
.SECTION "InitializeArmyScenario" FORCE
InitializeArmyScenario:
    lda.b #$00
    sta.w wArmyExtraCount
    sta.w wArmyMotionCount
    sta.b armyTextGrid
    ldx.w #$0000
    stx.w wArmyPartyCount
    stx.w wArmyEnemyCount
    stx.b armyPartyBonus
    stx.b armyEnemyBonus
    stx.w $81F9
    stx.w $81FB
    ldx.w #$0000
    stx.b armyPartyPenalty
    stx.b armyEnemyPenalty
    stz.w wArmyPartyOrder
    stz.w wArmyPartyReady
    stz.w wArmyPartyStep
    stz.w $6CE4
    stz.w wArmyEnemyOrder
    stz.w wArmyEnemyReady
    stz.w wArmyEnemyStep
    stz.w $6CE8
    stz.w $6CE9
    stz.w $6CEA
    stz.w wArmyPartyExcluded
    stz.w $6CEC
    stz.w $6CED
    stz.w wArmyEnemyExcluded
    stz.w $6CF2
    stz.w $7C51
    ldx.w #$0000
    stx.w $6CF3
    stx.w $6CF5
    stx.w $7C52
    stx.w $7C54
    stx.w $6CF7
    stx.w $7C56
    stx.w $7F63
    stx.w wArmyOrderTicks
    stx.w $8207
    stx.w $8209
    stx.w $81F5
    stx.w $81F7
    ldx.w #$0000
InitializeArmyScenarioLoop7E:
    stz.w wArmyClassTicks,x
    stz.w $820C,x
    inx
    inx
    cpx.w #$000E
    bcc InitializeArmyScenarioLoop7E
    ldy.w #$0000
    tyx
    lda.b #$00
InitializeArmyScenarioLoop91:
    sta.w wArmyRegisters,x
    sta.w wArmyTimers,y
    sta.w $7F0B,y
    inx
    iny
    iny
    cpx.w #$001D
    bcc InitializeArmyScenarioLoop91
InitializeArmyScenarioEnd:
.ENDS

; Load graphics, clear the two map buffers and seed colors.
.BANK 3 SLOT 0
.ORG $6F36
.SECTION "InitializeArmyLayers" FORCE
InitializeArmyLayers:
    jsr.w LoadArmyObjectTiles
    jsr.w LoadArmyBackgroundTiles
    ldx.w #$0000
    rep #$20
    lda.w #$7400
    sta.l VMADDL
    sep #$20
InitializeArmyLayersLoop14:
    stz.w wArmyPanelMap,x
    stz.w $4266,x
    lda.b #$00
    sta.l VMDATAL
    sta.l VMDATAH
    inx
    inx
    cpx.w #$0800
    bcc InitializeArmyLayersLoop14
    ldx.w #$0000
    rep #$20
    lda.w #$7C00
    sta.l VMADDL
    sep #$20
InitializeArmyLayersLoop39:
    stz.w wArmyTextMap,x
    stz.w $5266,x
    lda.b #$00
    sta.l VMDATAL
    sta.l VMDATAH
    inx
    inx
    cpx.w #$0800
    bcc InitializeArmyLayersLoop39
    ldx.w #$0000
InitializeArmyLayersLoop53:
    lda.l $D96A00,x
    sta.w wCaptionPalette,x
    inx
    lda.l $D96A00,x
    sta.w wCaptionPalette,x
    inx
    cpx.w #$0040
    bne InitializeArmyLayersLoop53
    ldx.w #$0000
    ldy.w #$01C0
InitializeArmyLayersLoop6E:
    lda.l $D96A80,x
    sta.w wCaptionPalette,y
    inx
    iny
    lda.l $D96A80,x
    sta.w wCaptionPalette,y
    inx
    iny
    cpx.w #$0020
    bne InitializeArmyLayersLoop6E
InitializeArmyLayersEnd:
.ENDS

; Index EF:C756 with A6. Use the relative record to set
; battlefield bounds, palettes, map and terrain.
.BANK 3 SLOT 0
.ORG $6FBB
.SECTION "ReadArmyScenario" FORCE
ReadArmyScenario:
    lda.b #$00
    xba
    lda.b armyOrigin
    rep #$20
    asl a
    tax
    lda.l $EFC756,x
    tax
    sta.b armyScenario
    sep #$20
    lda.l $EFC06D,x
    bit.b #$40
    beq ReadArmyScenarioAt1E
    lda.b #$80
    tsb.b armyState
ReadArmyScenarioAt1E:
    lda.l $EFC063,x
    sta.w wArmyEnemyLimit
    stz.w $6CCC
    clc
    adc.b #$04
    sta.w wArmyEnemyStop
    stz.w $6CCE
    lda.l $EFC064,x
    sta.w wArmyPartyLimit
    stz.w $6CC6
    sec
    sbc.b #$08
    sta.w wArmyPartyStop
    stz.w $6CC8
    lda.l $EFC065,x
    sta.w $6CCF
    stz.w $6CD0
    lda.l $EFC066,x
    sta.w $6CC9
    stz.w $6CCA
    phx
    lda.l $EFC060,x
    jsr.w LoadArmyMapColors
    plx
    ldy.w #$0100
    lda.l $EFC06B,x
    jsr.w LoadArmyTroopColors
    lda.l $EFC06C,x
    jsr.w LoadArmyTroopColors
    stz.w $3611
    stz.w $3612
    ldy.w #$4210
    sty.w $3613
    lda.b #$00
    sta.w wCaptionPalette
    sta.w $35FE
    sta.l CGADD
    ldy.w #$0000
ReadArmyScenarioLoop8D:
    lda.w wCaptionPalette,y
    sta.l CGDATA
    lda.w $35FE,y
    sta.l CGDATA
    iny
    iny
    cpy.w #$0200
    bcc ReadArmyScenarioLoop8D
    inc.b captionPaletteDirty
    lda.b #$00
    xba
    lda.l $EFC05F,x
    jsr.w LoadArmyMap
    rep #$20
    lda.w #$4A65
    sta.l A1TL0
    lda.w #$0800
    sta.l DASL0
    lda.w #$7800
    sta.l VMADDL
    sep #$20
    lda.b #$01
    sta.l DMAP0
    lda.b #$18
    sta.l BBAD0
    lda.b #$7F
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    ldx.b armyScenario
    lda.b #$00
    xba
    lda.l $EFC062,x
    jsr.w LoadArmyTerrain
ReadArmyScenarioEnd:
.ENDS

; Build both party variants and save each full snapshot.
.BANK 3 SLOT 0
.ORG $70A6
.SECTION "PreviewArmyFormations" FORCE
PreviewArmyFormations:
    lda.b #$00
    xba
    lda.l wStrategyEvent
    tax
    lda.l $7EFAC9,x
    sta.w wArmyPartyLeader
    sta.w wArmyPartyLeaderID
    stz.b $2C
    jsr.w BuildArmyParty
    jsr.w ScaleArmyParty
    lda.w wArmyPartyFormation
    sta.b $4E
    ldx.w #$0000
PreviewArmyFormationsLoop22:
    lda.w wArmyPartyGroups,x
    sta.w wArmyFormationOne,x
    inx
    cpx.w #$08C8
    bcc PreviewArmyFormationsLoop22
    lda.b #$01
    sta.b $2C
    jsr.w BuildArmyParty
    jsr.w ScaleArmyParty
    lda.w wArmyPartyFormation
    sta.b $4F
    ldx.w #$0000
PreviewArmyFormationsLoop40:
    lda.w wArmyPartyGroups,x
    sta.w wArmyFormationTwo,x
    inx
    cpx.w #$08C8
    bcc PreviewArmyFormationsLoop40
PreviewArmyFormationsEnd:
.ENDS

; Encode signed X and Y distances between corresponding
; troops as separate direction and magnitude fields.
.BANK 3 SLOT 0
.ORG $70F2
.SECTION "CompareArmyFormations" FORCE
CompareArmyFormations:
    lda.w wArmyPartyCount
    sta.b $2C
    ldx.w #$0000
CompareArmyFormationsLoop08:
    lda.b #$01
    sta.w $9BB5,x
    stz.w $ABB5,x
    rep #$20
    lda.w $9B9E,x
    sec
    sbc.w $AB9E,x
    bcs CompareArmyFormationsAt2E
    sep #$20
    stz.w $9BB5,x
    lda.b #$01
    sta.w $ABB5,x
    rep #$20
    lda.w $AB9E,x
    sec
    sbc.w $9B9E,x
CompareArmyFormationsAt2E:
    sta.w $9BB6,x
    sta.w $ABB6,x
    sep #$20
    lda.b #$01
    sta.w $9BB7,x
    stz.w $ABB7,x
    lda.w $ABA6,x
    sec
    sbc.w $9BA6,x
    bcs CompareArmyFormationsAt56
    stz.w $9BB7,x
    lda.b #$01
    sta.w $ABB7,x
    lda.w $9BA6,x
    sec
    sbc.w $ABA6,x
CompareArmyFormationsAt56:
    sta.w $9BB8,x
    sta.w $ABB8,x
    jsr.w NextArmyTroop
    sep #$20
    dec.b $2C
    bne CompareArmyFormationsLoop08
CompareArmyFormationsEnd:
.ENDS

; Restore the first snapshot and publish its sprites.
.BANK 3 SLOT 0
.ORG $7157
.SECTION "ActivateArmyFormation" FORCE
ActivateArmyFormation:
    ldx.w #$0000
ActivateArmyFormationLoop03:
    lda.w wArmyFormationOne,x
    sta.w wArmyPartyGroups,x
    inx
    cpx.w #$08C8
    bcc ActivateArmyFormationLoop03
    lda.w wArmyPartyCount
    sta.b $2C
    ldx.w #$6F31
    jsr.w UpdateArmyObjects
ActivateArmyFormationEnd:
.ENDS

; Read the enemy leader after the variable party list.
; Reserve OAM from slot 2D, then group and position opponents.
.BANK 3 SLOT 0
.ORG $7171
.SECTION "BuildArmyEnemy" FORCE
BuildArmyEnemy:
    lda.b #$00
    xba
    lda.b $50
    asl a
    rep #$20
    clc
    adc.b armyScenario
    tax
    dex
    sep #$20
    lda.l $EFC072,x
    sta.w wArmyEnemyLeader
    sta.w wArmyEnemyLeaderID
    sta.w $75C4
    inx
    lda.b #$2D
    sta.b armyOamIndex
    lda.l $EFC072,x
    sta.b $2E
    inx
    lda.l $EFC072,x
    sta.b $30
    inx
    inx
    stx.b $56
    ldy.w #$81F0
    sty.b captionSource
    ldy.w #$75C1
    jsr.w PopulateArmyRoster
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs BuildArmyEnemyAt4C
    lda.b $2E
    ldy.w #$75C1
    jsr.w SetArmyLeaderStats
BuildArmyEnemyAt4C:
    lda.b $2C
    sta.w wArmyEnemyCount
    sta.w wArmyEnemyStart
    lda.b $31
    sta.w $7ECD
    stz.w $7C5B
    ldx.w #$75C1
    stx.w wArmyEnemyUnit
    jsr.w BuildEnemyArmyGroups
    ldy.w #$81F0
    sty.b captionSource
    jsr.w PrepareEnemyArmyGraphics
    jsr.w CompactEnemyArmyGroups
    jsr.w RecordEnemyGroupSpacing
    jsr.w RecordEnemyTroopSpacing
    jsr.w ScaleArmyEnemy
    jsr.w ScatterArmyEnemy
    lda.w wArmyEnemyCount
    sta.b $2C
    ldx.w #$75C1
    jsr.w UpdateArmyObjects
BuildArmyEnemyEnd:
.ENDS

; Prepare the first six party and next six enemy objects.
; Clear both extra indicators after writing E001.
.BANK 3 SLOT 0
.ORG $71F8
.SECTION "SetArmyIndicators" FORCE
SetArmyIndicators:
    jsr.w MeasurePartyResolve
    lda.w $6CD5
    sta.w $6CD6
    lda.b #$06
    sta.b $2C
    lda.b #$01
    sta.b armyOamIndex
    ldx.w #$0000
    ldy.w #$0004
SetArmyIndicatorsLoop17:
    lda.l $FAAEB5,x
    clc
    adc.b #$F0
    sta.w wArmyOam,y
    lda.l $FAAEB6,x
    sta.w $3E26,y
    rep #$20
    lda.w #$6C08
    sta.w $3E27,y
    sep #$20
    lda.b #$00
    sta.b armyOamBits
    jsr.w SetArmyObjectBits
    inx
    inx
    iny
    iny
    iny
    iny
    inc.b armyOamIndex
    dec.b $2C
    bne SetArmyIndicatorsLoop17
    jsr.w MeasureEnemyResolve
    lda.w $6CD9
    sta.w $6CDA
    lda.b #$06
    sta.b $2C
    lda.b #$07
    sta.b armyOamIndex
    ldx.w #$0000
    ldy.w #$001C
SetArmyIndicatorsLoop5C:
    lda.b #$00
    sec
    sbc.l $FAAEB5,x
    clc
    adc.b #$00
    sta.w wArmyOam,y
    lda.l $FAAEB6,x
    sta.w $3E26,y
    rep #$20
    lda.w #$2C08
    sta.w $3E27,y
    sep #$20
    lda.b #$00
    sta.b armyOamBits
    jsr.w SetArmyObjectBits
    inx
    inx
    iny
    iny
    iny
    iny
    inc.b armyOamIndex
    dec.b $2C
    bne SetArmyIndicatorsLoop5C
    rep #$20
    ldx.w #$0034
    lda.w #$E001
    sta.w $3E27,x
    lda.w #$0000
    sta.w $3E27,x
    ldx.w #$0038
    lda.w #$E001
    sta.w $3E27,x
    lda.w #$0000
    sta.w $3E27,x
    sep #$20
    lda.b #$00
    sta.b armyOamBits
    lda.b #$0D
    sta.b armyOamIndex
    jsr.w SetArmyObjectBits
    lda.b #$0E
    sta.b armyOamIndex
    jsr.w SetArmyObjectBits
    rts
SetArmyIndicatorsEnd:
.ENDS

; Expand the F9 battlefield and override the status rows
; according to scenario flag 80.
.BANK 3 SLOT 0
.ORG $72BA
.SECTION "LoadArmyMap" FORCE
LoadArmyMap:
    rep #$20
    asl a
    tax
    lda.l $F9B000,x
    clc
    adc.w #$B018
    sta.b captionSource
    sep #$20
    lda.b #$F9
    sta.b captionSourceBank
    ldx.w #$4A65
    jsr.w DecodeArmyTwoPlanes
    stz.b $2E
    stz.b $2F
    lda.b #$80
    bit.b armyState
    beq LoadArmyMapAt26
    inc.b $2E
LoadArmyMapAt26:
    rep #$20
    lda.w #$0040
    sta.b $2C
    ldy.w #$0640
    ldx.w #$0000
LoadArmyMapLoop33:
    lda.b $2E
    bne LoadArmyMapAt40
    lda.l $FAAEC1,x
    sta.w $4A65,y
    bra LoadArmyMapAt46
LoadArmyMapAt40:
    lda.w #$2BFF
    sta.w $4A65,y
LoadArmyMapAt46:
    lda.w #$2BFF
    sta.w $4AE5,y
    lda.w $4A65,x
    ora.w #$2000
    sta.w $4A65,x
    inx
    inx
    iny
    iny
    dec.b $2C
    bne LoadArmyMapLoop33
    sep #$20
    rts
LoadArmyMapEnd:
.ENDS

; Copy 192 selected bytes and replace the first palette
; with a fixed 32-byte row.
.BANK 3 SLOT 0
.ORG $731A
.SECTION "LoadArmyMapColors" FORCE
LoadArmyMapColors:
    sta.b armyFactor
    lda.b #$C0
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    ldy.w #$0040
LoadArmyMapColorsLoop0E:
    lda.l $F9D800,x
    sta.w wCaptionPalette,y
    inx
    iny
    lda.l $F9D800,x
    sta.w wCaptionPalette,y
    inx
    iny
    cpy.w #$0100
    bne LoadArmyMapColorsLoop0E
    ldx.w #$0000
    ldy.w #$0040
LoadArmyMapColorsLoop2B:
    lda.l $F9D800,x
    sta.w wCaptionPalette,y
    inx
    iny
    lda.l $F9D800,x
    sta.w wCaptionPalette,y
    inx
    iny
    cpx.w #$0020
    bne LoadArmyMapColorsLoop2B
    rts
LoadArmyMapColorsEnd:
.ENDS

; Copy 128 cells and set all durability bytes to FF.
.BANK 3 SLOT 0
.ORG $735D
.SECTION "LoadArmyTerrain" FORCE
LoadArmyTerrain:
    phy
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    ldy.w #$0000
LoadArmyTerrainLoop10:
    lda.l $EFCC51,x
    sta.w wArmyTerrain,y
    lda.b #$FF
    sta.w wArmyDurability,y
    inx
    iny
    cpy.w #$0080
    bcc LoadArmyTerrainLoop10
    ply
    rts
LoadArmyTerrainEnd:
.ENDS

; Scenario bit 01 enables scaling.
; Filter by type and set both current and maximum values.
.BANK 3 SLOT 0
.ORG $7382
.SECTION "ScaleArmyParty" FORCE
ScaleArmyParty:
    ldx.b armyScenario
    lda.l $EFC056,x
    bit.b #$01
    bne ScaleArmyPartyAt0D
    jmp.w ScaleArmyPartyAt94
ScaleArmyPartyAt0D:
    lda.l $EFC057,x
    sta.b $2E
    lda.w wArmyPartyStart
    sta.b $2C
    ldy.w #$0000
ScaleArmyPartyLoop1B:
    lda.w wArmyPartyTypeMask,y
    bit.b $2E
    beq ScaleArmyPartyAt86
    lda.w wArmyPartyMaxStrength,y
    sta.b armyScale
    lda.l $EFC058,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyPartyMaxStrength,y
    sta.w wArmyPartyStrength,y
    lda.w wArmyPartyBaseAttack,y
    sta.b armyScale
    lda.l $EFC059,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyPartyBaseAttack,y
    sta.w wArmyPartyAttack,y
    lda.w wArmyPartyBaseDefense,y
    sta.b armyScale
    lda.l $EFC05A,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyPartyBaseDefense,y
    sta.w wArmyPartyDefense,y
    lda.w wArmyPartyBaseSpeed,y
    sta.b armyScale
    lda.l $EFC05B,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyPartyBaseSpeed,y
    sta.w wArmyPartySpeed,y
    lda.w wArmyPartyMaxResolve,y
    sta.b armyScale
    lda.l $EFC05C,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyPartyMaxResolve,y
    sta.w wArmyPartyResolve,y
ScaleArmyPartyAt86:
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    sep #$20
    dec.b $2C
    bne ScaleArmyPartyLoop1B
ScaleArmyPartyAt94:
    rts
ScaleArmyPartyEnd:
.ENDS

; Bit 02 enables the same five adjustments for the enemy.
.BANK 3 SLOT 0
.ORG $7417
.SECTION "ScaleArmyEnemy" FORCE
ScaleArmyEnemy:
    ldx.b armyScenario
    lda.l $EFC056,x
    bit.b #$02
    bne ScaleArmyEnemyAt0D
    jmp.w ScaleArmyEnemyAt94
ScaleArmyEnemyAt0D:
    lda.l $EFC057,x
    sta.b $2E
    lda.w wArmyEnemyStart
    sta.b $2C
    ldy.w #$0000
ScaleArmyEnemyLoop1B:
    lda.w wArmyEnemyTypeMask,y
    bit.b $2E
    beq ScaleArmyEnemyAt86
    lda.w wArmyEnemyMaxStrength,y
    sta.b armyScale
    lda.l $EFC058,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyEnemyMaxStrength,y
    sta.w wArmyEnemyStrength,y
    lda.w wArmyEnemyBaseAttack,y
    sta.b armyScale
    lda.l $EFC059,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyEnemyBaseAttack,y
    sta.w wArmyEnemyAttack,y
    lda.w wArmyEnemyBaseDefense,y
    sta.b armyScale
    lda.l $EFC05A,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyEnemyBaseDefense,y
    sta.w wArmyEnemyDefense,y
    lda.w wArmyEnemyBaseSpeed,y
    sta.b armyScale
    lda.l $EFC05B,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyEnemyBaseSpeed,y
    sta.w wArmyEnemySpeed,y
    lda.w wArmyEnemyMaxResolve,y
    sta.b armyScale
    lda.l $EFC05C,x
    jsr.w ScaleArmyPercent
    lda.b armyScale
    sta.w wArmyEnemyMaxResolve,y
    sta.w wArmyEnemyResolve,y
ScaleArmyEnemyAt86:
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    sep #$20
    dec.b $2C
    bne ScaleArmyEnemyLoop1B
ScaleArmyEnemyAt94:
    rts
ScaleArmyEnemyEnd:
.ENDS

; Select three 16-color palettes by the EF:CB81 triple.
.BANK 3 SLOT 0
.ORG $74AC
.SECTION "LoadArmyTroopColors" FORCE
LoadArmyTroopColors:
    phx
    sta.b armyFactor
    lda.b #$03
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    lda.b #$03
    sta.b $2C
LoadArmyTroopColorsLoop10:
    phx
    lda.b #$00
    xba
    lda.l $EFCB81,x
    rep #$20
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.w #$0010
    sta.b $2E
LoadArmyTroopColorsLoop25:
    lda.l $F9E100,x
    sta.w wCaptionPalette,y
    inx
    inx
    iny
    iny
    dec.b $2E
    bne LoadArmyTroopColorsLoop25
    sep #$20
    plx
    inx
    dec.b $2C
    bne LoadArmyTroopColorsLoop10
    plx
    rts
LoadArmyTroopColorsEnd:
.ENDS

; Walk every group and squad. Start X at the left limit
; plus a random value bounded by 0D, then place Y.
.BANK 3 SLOT 0
.ORG $74EA
.SECTION "ScatterArmyEnemy" FORCE
ScatterArmyEnemy:
    lda.w wArmyEnemyGroups
    sta.b $2C
    lda.b #$00
    jsr.w EnemyGroupCenter
    stz.b $2F
    ldy.w #$0000
ScatterArmyEnemyLoop0F:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
ScatterArmyEnemyLoop15:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w $7DBA,x
    sta.b $30
    beq ScatterArmyEnemyAt4F
    rep #$20
    lda.w $7DB8,x
    tay
    sep #$20
ScatterArmyEnemyLoop2B:
    phy
    lda.w $7E38,y
    jsr.w IndexArmyTroop
    lda.b #$0D
    sta.b armyScale
    jsr.w RollArmyScale
    rep #$20
    lda.w wArmyEnemyLimit
    clc
    adc.b armyScale
    sta.w wArmyEnemyTroopX,x
    sep #$20
    jsr.w SetEnemyReturnDelta
    ply
    iny
    dec.b $30
    bne ScatterArmyEnemyLoop2B
ScatterArmyEnemyAt4F:
    ply
    iny
    dec.b $2E
    bne ScatterArmyEnemyLoop15
    ply
    jsr.w NextArmyGroup
    inc.b $2F
    dec.b $2C
    bne ScatterArmyEnemyLoop0F
    rts
ScatterArmyEnemyEnd:
.ENDS
