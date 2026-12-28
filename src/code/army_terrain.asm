; Update the saturated class statistic and invoke the setup
; handler. Skip the palette sequence for silent applications.
.BANK 3 SLOT 0
.ORG $6670
.SECTION "IssuePartyOrder" FORCE
IssuePartyOrder:
    lda.b armyOrderLock
    bit.b #$04
    beq IssuePartyOrderAt07
    rts
IssuePartyOrderAt07:
    jsr.w WaitStrategyFrame
    phx
    rep #$20
    txa
    lsr a
    lsr a
    tax
    sep #$20
    lda.l $EFD789,x
    asl a
    bcc IssuePartyOrderAt31
    tax
    tay
    rep #$20
    lda.l $EFD7BB,x
    clc
    adc.w wArmyClassTicks,y
    sta.w wArmyClassTicks,y
    bcc IssuePartyOrderAt31
    lda.w #$FFFF
    sta.w wArmyClassTicks,y
IssuePartyOrderAt31:
    sep #$20
    plx
    jsr (ArmyOrderStarts,x)
    jsr.w PlayPartyOrderEffect
    lda.b armyMessageMode
    bit.b #$20
    beq FlashArmyOrder
    rts
IssuePartyOrderEnd:
.ENDS

; Save two palette rows and animate the replacement colors.
.BANK 3 SLOT 0
.ORG $66B1
.SECTION "FlashArmyOrder" FORCE
FlashArmyOrder:
    jsr.w ColorPartyOrder
    rep #$20
    ldy.w #$01C0
    ldx.w #$0000
    lda.w #$0020
    sta.b $2C
FlashArmyOrderLoop10:
    lda.w wCaptionPalette,y
    sta.w wCaptionSavedColors,y
    lda.l $D96A40,x
    sta.w wCaptionPalette,y
    inx
    inx
    iny
    iny
    dec.b $2C
    bne FlashArmyOrderLoop10
    sep #$20
    inc.b captionPaletteDirty
    jsr.w WaitStrategyFrame
    stz.b $2D
FlashArmyOrderLoop2E:
    lda.b $2D
    bne FlashArmyOrderAt57
    rep #$20
    inc.w $37BF
    inc.w $37CD
    lda.w $37DF
    clc
    adc.w #$0400
    sta.w $37DF
    sta.w $37ED
    lda.w $37BF
    cmp.w #$000E
    bcc FlashArmyOrderAt71
    sep #$20
    inc.b $2D
    rep #$20
    bra FlashArmyOrderAt71
FlashArmyOrderAt57:
    rep #$20
    dec.w $37BF
    dec.w $37CD
    lda.w $37DF
    sec
    sbc.w #$0400
    sta.w $37DF
    sta.w $37ED
    lda.w $37BF
    beq RestoreArmyOrderColors
FlashArmyOrderAt71:
    lda.b captionPaletteDirty
    asl a
    bcc FlashArmyOrderAt9C
    ldx.w #$0000
    lda.w $37C1,x
    pha
    lda.w $37E1,x
    pha
FlashArmyOrderLoop81:
    lda.w $37C3,x
    sta.w $37C1,x
    lda.w $37E3,x
    sta.w $37E1,x
    inx
    inx
    cpx.w #$001A
    bcc FlashArmyOrderLoop81
    pla
    sta.w $37E1,x
    pla
    sta.w $37C1,x
FlashArmyOrderAt9C:
    sep #$20
    inc.b captionPaletteDirty
    lda.w $37D1
    pha
    lda.w $37D2
    pha
    stz.w $37D1
    stz.w $37D2
    lda.b $2D
    pha
    jsr.w TickSecondaryCaption
    pla
    sta.b $2D
    jsr.w WaitStrategyFrame
    pla
    sta.w $37D2
    pla
    sta.w $37D1
    jmp.w FlashArmyOrderLoop2E
FlashArmyOrderEnd:
.ENDS

; Restore active sprite palettes and both original rows.
.BANK 3 SLOT 0
.ORG $6776
.SECTION "RestoreArmyOrderColors" FORCE
RestoreArmyOrderColors:
    sep #$20
    lda.w wArmyPartyCount
    sta.b $2C
    ldx.w #$0000
RestoreArmyOrderColorsLoop0A:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne RestoreArmyOrderColorsAt2F
    dec.b $2C
    bit.b #$60
    bne RestoreArmyOrderColorsAt2F
    lda.b #$00
    xba
    lda.w wArmyPartySprite,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    and.b #$F1
    ora.w wArmyPartyColors,x
    sta.w $3E28,y
RestoreArmyOrderColorsAt2F:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2C
    bne RestoreArmyOrderColorsLoop0A
    rep #$20
    ldx.w #$01C0
    lda.w #$0020
    sta.b $2C
RestoreArmyOrderColorsLoop42:
    lda.w wCaptionSavedColors,x
    sta.w wCaptionPalette,x
    inx
    inx
    dec.b $2C
    bne RestoreArmyOrderColorsLoop42
    sep #$20
    inc.b captionPaletteDirty
    stz.b $67
    jsr.w WaitStrategyFrame
    rts
RestoreArmyOrderColorsEnd:
.ENDS

; Index a 16-column grid from troop coordinates, cap Y at B8.
; Check side and phase against the EF:D3D1 eight-byte record.
.BANK 3 SLOT 0
.ORG $67CE
.SECTION "ApplyArmyTerrain" FORCE
ApplyArmyTerrain:
    lda.b armyOptions
    and.b #$03
    sta.b $2E
    stz.b $2F
    lda.b armyOptions
    and.b #$04
    sta.b $2F
ApplyArmyTerrainLoop0E:
    lda.w $0000,y
    bit.b #$80
    bne ApplyArmyTerrainAt79
    dec.b $2C
    lda.w $0000,y
    bit.b #$60
    bne ApplyArmyTerrainAt79
    lda.b #$00
    xba
    lda.w $000F,y
    clc
    adc.b #$08
    sta.b $30
    lda.w $000A,y
    beq ApplyArmyTerrainAt35
    lda.b $30
    clc
    adc.b #$10
    sta.b $30
ApplyArmyTerrainAt35:
    lda.b $30
    cmp.b #$B8
    bcc ApplyArmyTerrainAt3D
    lda.b #$B8
ApplyArmyTerrainAt3D:
    sec
    sbc.b #$48
    lsr a
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    asl a
    asl a
    sta.b $30
    lda.w $000D,y
    lsr a
    lsr a
    lsr a
    lsr a
    clc
    adc.b $30
    tax
    stx.b armyCellIndex
    lda.w wArmyTerrain,x
    asl a
    asl a
    asl a
    tax
    stx.b armyTerrainRow
    lda.l romGroundEffects,x
    bit.b $2E
    beq ApplyArmyTerrainAt79
    and.b #$04
    cmp.b $2F
    bne ApplyArmyTerrainAt79
    lda.l romGroundEffects+$2,x
    asl a
    tax
    phy
    jsr (ArmyTerrainEffects,x)
    ply
ApplyArmyTerrainAt79:
    rep #$20
    tya
    clc
    adc.w #$002A
    tay
    sep #$20
    lda.b $2C
    bne ApplyArmyTerrainLoop0E
    rts
ApplyArmyTerrainEnd:
.ENDS

; No effect.
.BANK 3 SLOT 0
.ORG $686C
.SECTION "SkipArmyTerrain" FORCE
SkipArmyTerrain:
    rts
SkipArmyTerrainEnd:
.ENDS

; Deduct speed, attack, defense, resolve and strength from
; affected troop classes. Each amount saturates at zero.
.BANK 3 SLOT 0
.ORG $686D
.SECTION "ReduceTroopAttributes" FORCE
ReduceTroopAttributes:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq ReduceTroopAttributesAt37
    jsr.w SetArmyTerrainFlag
    lda.l romGroundEffects+$3,x
    sta.b $30
    jsr.w ReduceArmySpeed
    lda.l romGroundEffects+$4,x
    sta.b $30
    jsr.w ReduceArmyAttack
    lda.l romGroundEffects+$5,x
    sta.b $30
    jsr.w ReduceArmyDefense
    lda.l romGroundEffects+$6,x
    sta.b $30
    jsr.w ReduceArmyResolve
    lda.l romGroundEffects+$7,x
    sta.b $30
    jsr.w ReduceArmyStrength
ReduceTroopAttributesAt37:
    rts
ReduceTroopAttributesEnd:
.ENDS

; Shift Y and reduce both combat values.
.BANK 3 SLOT 0
.ORG $68A5
.SECTION "ShiftTroopTerrainY" FORCE
ShiftTroopTerrainY:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq ShiftTroopTerrainYAt25
    jsr.w SetArmyTerrainFlag
    lda.l romGroundEffects+$3,x
    sta.b $30
    jsr.w ShiftArmyVertical
    lda.l romGroundEffects+$4,x
    sta.b $30
    jsr.w ReduceArmyAttack
    lda.l romGroundEffects+$5,x
    sta.b $30
    jsr.w ReduceArmyDefense
ShiftTroopTerrainYAt25:
    rts
ShiftTroopTerrainYEnd:
.ENDS

; Apply a signed horizontal delta and both penalties.
.BANK 3 SLOT 0
.ORG $68CB
.SECTION "ShiftTroopTerrainX" FORCE
ShiftTroopTerrainX:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq ShiftTroopTerrainXAt25
    jsr.w SetArmyTerrainFlag
    lda.l romGroundEffects+$3,x
    sta.b $30
    jsr.w ShiftArmyHorizontal
    lda.l romGroundEffects+$4,x
    sta.b $30
    jsr.w ReduceArmyAttack
    lda.l romGroundEffects+$5,x
    sta.b $30
    jsr.w ReduceArmyDefense
ShiftTroopTerrainXAt25:
    rts
ShiftTroopTerrainXEnd:
.ENDS

; Subtract durability. A depleted cell triggers the caption,
; otherwise apply the opposing step and reduce resolve.
.BANK 3 SLOT 0
.ORG $68F1
.SECTION "TestArmyBarrier" FORCE
TestArmyBarrier:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq TestArmyBarrierAt32
    jsr.w SetArmyTerrainFlag
    lda.l romGroundEffects+$3,x
    sta.b $30
    jsr.w WearArmyBarrier
    bne TestArmyBarrierAt20
    lda.l romGroundEffects+$4,x
    sta.b $30
    jsr.w PlayArmyTerrainCaption
    bra TestArmyBarrierAt32
TestArmyBarrierAt20:
    lda.l romGroundEffects+$5,x
    sta.b $30
    jsr.w ShiftArmyBySide
    lda.l romGroundEffects+$6,x
    sta.b $30
    jsr.w ReduceArmyResolve
TestArmyBarrierAt32:
    rts
TestArmyBarrierEnd:
.ENDS

; Copy the adjacent base values into attack, defense and speed.
.BANK 3 SLOT 0
.ORG $6924
.SECTION "RestoreTroopAttributes" FORCE
RestoreTroopAttributes:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq RestoreTroopAttributesAt1C
    jsr.w SetArmyTerrainFlag
    lda.w $0019,y
    sta.w $0018,y
    lda.w $001B,y
    sta.w $001A,y
    lda.w $001D,y
    sta.w $001C,y
RestoreTroopAttributesAt1C:
    rts
RestoreTroopAttributesEnd:
.ENDS

; Halve base speed rounded up. Apply status bits and three
; penalties. Set the obstacle change flag.
.BANK 3 SLOT 0
.ORG $6941
.SECTION "SlowTroopTerrain" FORCE
SlowTroopTerrain:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq SlowTroopTerrainAt3E
    jsr.w SetArmyTerrainFlag
    lda.w $001D,y
    lsr a
    bcc SlowTroopTerrainAt11
    inc a
SlowTroopTerrainAt11:
    sta.w $001C,y
    lda.l romGroundEffects+$4,x
    ora.w $0000,y
    sta.w $0000,y
    lda.l romGroundEffects+$5,x
    sta.b $30
    jsr.w ReduceArmyDefense
    lda.l romGroundEffects+$6,x
    sta.b $30
    jsr.w ReduceArmyResolve
    lda.l romGroundEffects+$7,x
    sta.b $30
    jsr.w ReduceArmyStrength
    lda.b #$01
    tsb.w wArmyObstacle
SlowTroopTerrainAt3E:
    rts
SlowTroopTerrainEnd:
.ENDS

; Restore base speed and remove flag 08.
.BANK 3 SLOT 0
.ORG $6980
.SECTION "ClearTroopSlow" FORCE
ClearTroopSlow:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq ClearTroopSlowAt18
    jsr.w SetArmyTerrainFlag
    lda.w $001D,y
    sta.w $001C,y
    lda.w $0000,y
    and.b #$F7
    sta.w $0000,y
ClearTroopSlowAt18:
    rts
ClearTroopSlowEnd:
.ENDS

; Reject spent obstacles and busy troops. Spend party resolve,
; displace the troop and subtract scaled resolve from the object.
.BANK 3 SLOT 0
.ORG $6999
.SECTION "DamageArmyObstacle" FORCE
DamageArmyObstacle:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq DamageArmyObstacleAt74
    jsr.w SetArmyTerrainFlag
    lda.w wArmyObstacle
    bit.b #$80
    bne DamageArmyObstacleAt74
    lda.w $0001,y
    bit.b #$07
    bne DamageArmyObstacleAt74
    lda.l romGroundEffects+$7,x
    sta.b $30
    phx
    phy
    rep #$20
    tya
    sec
    sbc.w #$6F31
    tax
    sep #$20
    lda.b $30
    jsr.w SpendPartyResolve
    ply
    plx
    lda.l romGroundEffects+$6,x
    sta.b $30
    jsr.w ShiftArmyBySide
    lda.w $001E,y
    jsr.w AdjustPartyResolve
    sta.b armyFactor
    lda.l romGroundEffects+$3,x
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    rep #$20
    lda.b armyProduct
    sep #$20
    beq DamageArmyObstacleAt74
    rep #$20
    lda.w wArmyObstacleValue
    sec
    sbc.b armyProduct
    sta.w wArmyObstacleValue
    sep #$20
    lda.w $7F5D
    beq DamageArmyObstacleAt67
    bcs DamageArmyObstacleAt6F
DamageArmyObstacleAt67:
    stz.w $7F5D
    lda.b #$80
    tsb.w wArmyObstacle
DamageArmyObstacleAt6F:
    lda.b #$01
    tsb.w wArmyObstacle
DamageArmyObstacleAt74:
    rts
DamageArmyObstacleEnd:
.ENDS

; Zero speed, set flags and apply three penalties.
.BANK 3 SLOT 0
.ORG $6A0E
.SECTION "StopTroopTerrain" FORCE
StopTroopTerrain:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq StopTroopTerrainAt34
    jsr.w SetArmyTerrainFlag
    lda.b #$00
    sta.w $001C,y
    lda.l romGroundEffects+$4,x
    ora.w $0000,y
    sta.w $0000,y
    lda.l romGroundEffects+$5,x
    sta.b $30
    jsr.w ReduceArmyDefense
    lda.l romGroundEffects+$6,x
    sta.b $30
    jsr.w ReduceArmyResolve
    lda.l romGroundEffects+$7,x
    sta.b $30
    jsr.w ReduceArmyStrength
StopTroopTerrainAt34:
    rts
StopTroopTerrainEnd:
.ENDS

; Spend enemy resolve, displace, then announce underflow on
; the durability subtraction and increment the obstacle counter.
.BANK 3 SLOT 0
.ORG $6A43
.SECTION "TestEnemyBarrier" FORCE
TestEnemyBarrier:
    ldx.b armyTerrainRow
    jsr.w MatchArmyTerrain
    beq TestEnemyBarrierAt43
    jsr.w SetArmyTerrainFlag
    lda.l romGroundEffects+$7,x
    sta.b $30
    phx
    phy
    rep #$20
    tya
    sec
    sbc.w #$75C1
    tax
    sep #$20
    lda.b $30
    jsr.w SpendEnemyResolve
    ply
    plx
    lda.l romGroundEffects+$6,x
    sta.b $30
    jsr.w ShiftArmyBySide
    lda.l romGroundEffects+$3,x
    sta.b $30
    jsr.w WearArmyBarrier
    bcs TestEnemyBarrierAt43
    lda.l romGroundEffects+$4,x
    sta.b $30
    jsr.w PlayArmyTerrainCaption
    inc.w wArmyObstacleValue
TestEnemyBarrierAt43:
    rts
TestEnemyBarrierEnd:
.ENDS

; Check the troop type mask against the terrain record.
.BANK 3 SLOT 0
.ORG $6A87
.SECTION "MatchArmyTerrain" FORCE
MatchArmyTerrain:
    lda.l romGroundEffects+$1,x
    and.w $0004,y
    rts
MatchArmyTerrainEnd:
.ENDS

; Copy record bit seven into troop flag 10 when present.
.BANK 3 SLOT 0
.ORG $6A8F
.SECTION "SetArmyTerrainFlag" FORCE
SetArmyTerrainFlag:
    lda.l romGroundEffects,x
    and.b #$80
    beq SetArmyTerrainFlagAt10
    lda.b #$10
    ora.w $0000,y
    sta.w $0000,y
SetArmyTerrainFlagAt10:
    rts
SetArmyTerrainFlagEnd:
.ENDS

; Subtract 30 from speed with a zero floor.
.BANK 3 SLOT 0
.ORG $6AA0
.SECTION "ReduceArmySpeed" FORCE
ReduceArmySpeed:
    lda.w $001C,y
    sec
    sbc.b $30
    bcs ReduceArmySpeedAt0A
    lda.b #$00
ReduceArmySpeedAt0A:
    sta.w $001C,y
    rts
ReduceArmySpeedEnd:
.ENDS

; Subtract 30 from attack with a zero floor.
.BANK 3 SLOT 0
.ORG $6AAE
.SECTION "ReduceArmyAttack" FORCE
ReduceArmyAttack:
    lda.w $0018,y
    sec
    sbc.b $30
    bcs ReduceArmyAttackAt0A
    lda.b #$00
ReduceArmyAttackAt0A:
    sta.w $0018,y
    rts
ReduceArmyAttackEnd:
.ENDS

; Subtract 30 from defense with a zero floor.
.BANK 3 SLOT 0
.ORG $6ABC
.SECTION "ReduceArmyDefense" FORCE
ReduceArmyDefense:
    lda.w $001A,y
    sec
    sbc.b $30
    bcs ReduceArmyDefenseAt0A
    lda.b #$00
ReduceArmyDefenseAt0A:
    sta.w $001A,y
    rts
ReduceArmyDefenseEnd:
.ENDS

; Subtract 30 from resolve with a zero floor.
.BANK 3 SLOT 0
.ORG $6ACA
.SECTION "ReduceArmyResolve" FORCE
ReduceArmyResolve:
    lda.w $001E,y
    sec
    sbc.b $30
    bcs ReduceArmyResolveAt0A
    lda.b #$00
ReduceArmyResolveAt0A:
    sta.w $001E,y
    rts
ReduceArmyResolveEnd:
.ENDS

; Subtract 30 from strength with a zero floor.
.BANK 3 SLOT 0
.ORG $6AD8
.SECTION "ReduceArmyStrength" FORCE
ReduceArmyStrength:
    lda.w $0016,y
    sec
    sbc.b $30
    bcs ReduceArmyStrengthAt0A
    lda.b #$00
ReduceArmyStrengthAt0A:
    sta.w $0016,y
    rts
ReduceArmyStrengthEnd:
.ENDS

; Add the byte delta to troop Y.
.BANK 3 SLOT 0
.ORG $6AE6
.SECTION "ShiftArmyVertical" FORCE
ShiftArmyVertical:
    lda.w $000F,y
    clc
    adc.b $30
    sta.w $000F,y
    rts
ShiftArmyVerticalEnd:
.ENDS

; Sign extend the byte delta and add to troop X.
.BANK 3 SLOT 0
.ORG $6AF0
.SECTION "ShiftArmyHorizontal" FORCE
ShiftArmyHorizontal:
    stz.b $31
    lda.b $30
    asl a
    bcc ShiftArmyHorizontalAt0B
    lda.b #$FF
    sta.b $31
ShiftArmyHorizontalAt0B:
    rep #$20
    lda.w $000D,y
    clc
    adc.b $30
    sta.w $000D,y
    sep #$20
    rts
ShiftArmyHorizontalEnd:
.ENDS

; Negate the horizontal delta on the enemy side.
.BANK 3 SLOT 0
.ORG $6B09
.SECTION "ShiftArmyBySide" FORCE
ShiftArmyBySide:
    stz.b $31
    lda.b $30
    asl a
    bcc ShiftArmyBySideAt0B
    lda.b #$FF
    sta.b $31
ShiftArmyBySideAt0B:
    lda.b $2E
    bit.b #$01
    rep #$20
    bne ShiftArmyBySideAt1B
    lda.w #$0000
    sec
    sbc.b $30
    sta.b $30
ShiftArmyBySideAt1B:
    lda.w $000D,y
    clc
    adc.b $30
    sta.w $000D,y
    sep #$20
    rts
ShiftArmyBySideEnd:
.ENDS

; On underflow clear terrain and durability. Exact zero keeps
; the cell and returns carry set.
.BANK 3 SLOT 0
.ORG $6B30
.SECTION "WearArmyBarrier" FORCE
WearArmyBarrier:
    phx
    ldx.b armyCellIndex
    lda.w wArmyDurability,x
    sec
    sbc.b $30
    bcs WearArmyBarrierAt10
    lda.b #$00
    sta.w wArmyTerrain,x
WearArmyBarrierAt10:
    sta.w wArmyDurability,x
    sta.b $30
    plx
    lda.b $30
    rts
WearArmyBarrierEnd:
.ENDS

; Preserve traversal scratch and select caption side from 2E.
.BANK 3 SLOT 0
.ORG $6B49
.SECTION "PlayArmyTerrainCaption" FORCE
PlayArmyTerrainCaption:
    jsr.w WaitStrategyFrame
    phx
    phy
    ldx.b $2C
    phx
    ldx.b $2E
    phx
    lda.b armyMessageMode
    pha
    stz.b armyMessageMode
    lda.b $2E
    bit.b #$01
    bne PlayArmyTerrainCaptionAt1A
    lda.b #$01
    tsb.b armyMessageMode
PlayArmyTerrainCaptionAt1A:
    lda.b $30
    jsr.w PlayPrimaryCaption
    pla
    sta.b armyMessageMode
    plx
    stx.b $2E
    plx
    stx.b $2C
    ply
    plx
    jsr.w WaitStrategyFrame
    rts
PlayArmyTerrainCaptionEnd:
.ENDS
