; Shared no-op.
.BANK 3 SLOT 0
.ORG $F46A
.SECTION "EmptyArmyEffect" FORCE
EmptyArmyEffect:
    rts
EmptyArmyEffectEnd:
.ENDS

; Apply field operation four on troop offset 1E in both armies.
.BANK 3 SLOT 0
.ORG $F46B
.SECTION "DrainBothArmies" FORCE
DrainBothArmies:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $3C
    ldx.w #$001E
    stx.b armyFieldOffset
    ldx.w #$0004
    stx.b $3E
    jsr.w UpdatePartyGroups
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $3C
    ldx.w #$0004
    stx.b $3E
    jsr.w UpdateEnemyGroups
    rts
DrainBothArmiesEnd:
.ENDS

; Check X against actor zero. Mark 08 and subtract
; parameter A from the gauge at +1E with saturation.
.BANK 3 SLOT 0
.ORG $F491
.SECTION "MarkEnemiesOnRight" FORCE
MarkEnemiesOnRight:
    lda.w wArmyEnemyCount
    sta.b armyEffectTargets
    beq MarkEnemiesOnRightAt3E
    ldx.w #$0000
MarkEnemiesOnRightLoop0A:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne MarkEnemiesOnRightAt35
    dec.b armyEffectTargets
    bit.b #$60
    bne MarkEnemiesOnRightAt35
    lda.w wArmyEnemyTroopX,x
    cmp.w wCaptionX
    bcc MarkEnemiesOnRightAt35
    lda.b #$08
    ora.w wArmyEnemyMarks,x
    sta.w wArmyEnemyMarks,x
    lda.w wArmyEnemyGaugeB,x
    sec
    sbc.b armyEffectA
    sta.w wArmyEnemyGaugeB,x
    bcs MarkEnemiesOnRightAt35
    stz.w wArmyEnemyGaugeB,x
MarkEnemiesOnRightAt35:
    jsr.w NextArmyTroop
    sep #$20
    lda.b armyEffectTargets
    bne MarkEnemiesOnRightLoop0A
MarkEnemiesOnRightAt3E:
    rts
MarkEnemiesOnRightEnd:
.ENDS

; Apply the corresponding test on the opposite side.
.BANK 3 SLOT 0
.ORG $F4D0
.SECTION "MarkPartyOnLeft" FORCE
MarkPartyOnLeft:
    lda.w wArmyPartyCount
    sta.b armyEffectTargets
    beq MarkPartyOnLeftAt3E
    ldx.w #$0000
MarkPartyOnLeftLoop0A:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne MarkPartyOnLeftAt35
    dec.b armyEffectTargets
    bit.b #$60
    bne MarkPartyOnLeftAt35
    lda.w wArmyPartyTroopX,x
    cmp.w wCaptionX
    bcs MarkPartyOnLeftAt35
    lda.b #$08
    ora.w wArmyPartyMarks,x
    sta.w wArmyPartyMarks,x
    lda.w wArmyPartyGaugeB,x
    sec
    sbc.b armyEffectA
    sta.w wArmyPartyGaugeB,x
    bcs MarkPartyOnLeftAt35
    stz.w wArmyPartyGaugeB,x
MarkPartyOnLeftAt35:
    jsr.w NextArmyTroop
    sep #$20
    lda.b armyEffectTargets
    bne MarkPartyOnLeftLoop0A
MarkPartyOnLeftAt3E:
    rts
MarkPartyOnLeftEnd:
.ENDS

; Use independent scaled rolls for offsets 16 and 1E.
.BANK 3 SLOT 0
.ORG $F50F
.SECTION "ReduceEnemyGauges" FORCE
ReduceEnemyGauges:
    lda.w wArmyEnemyCount
    sta.b armyEffectTargets
    beq ReduceEnemyGaugesAt4A
    ldx.w #$0000
ReduceEnemyGaugesLoop0A:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne ReduceEnemyGaugesAt41
    dec.b armyEffectTargets
    bit.b #$60
    bne ReduceEnemyGaugesAt41
    lda.b armyEffectA
    sta.b armyScale
    jsr.w RollArmyScale
    lda.w wArmyEnemyGauge,x
    sec
    sbc.b armyScale
    sta.w wArmyEnemyGauge,x
    bcs ReduceEnemyGaugesAt2C
    stz.w wArmyEnemyGauge,x
ReduceEnemyGaugesAt2C:
    lda.b armyEffectB
    sta.b armyScale
    jsr.w RollArmyScale
    lda.w wArmyEnemyGaugeB,x
    sec
    sbc.b armyScale
    sta.w wArmyEnemyGaugeB,x
    bcs ReduceEnemyGaugesAt41
    stz.w wArmyEnemyGaugeB,x
ReduceEnemyGaugesAt41:
    jsr.w NextArmyTroop
    sep #$20
    lda.b armyEffectTargets
    bne ReduceEnemyGaugesLoop0A
ReduceEnemyGaugesAt4A:
    rts
ReduceEnemyGaugesEnd:
.ENDS

; Alternate column leaves the gauges alone.
.BANK 3 SLOT 0
.ORG $F55A
.SECTION "SkipEnemyReduction" FORCE
SkipEnemyReduction:
    rts
SkipEnemyReductionEnd:
.ENDS

; EF:D76D rectangle. Mark 08 and reduce byte 16 using
; a scaled roll, with a conditional discount.
.BANK 3 SLOT 0
.ORG $F55B
.SECTION "MarkPartyInRegion" FORCE
MarkPartyInRegion:
    lda.w wArmyPartyCount
    sta.b armyEffectTargets
    beq MarkPartyInRegionAt6D
    ldx.w #$0000
MarkPartyInRegionLoop0A:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne MarkPartyInRegionAt64
    dec.b armyEffectTargets
    bit.b #$60
    bne MarkPartyInRegionAt64
    lda.w wArmyPartyTroopX,x
    cmp.l $EFD76D
    bcc MarkPartyInRegionAt64
    cmp.l $EFD76E
    bcs MarkPartyInRegionAt64
    lda.w wArmyPartyTroopY,x
    cmp.l $EFD76F
    bcc MarkPartyInRegionAt64
    cmp.l $EFD770
    bcs MarkPartyInRegionAt64
    lda.b #$08
    ora.w wArmyPartyMarks,x
    sta.w wArmyPartyMarks,x
    lda.b armyEffectB
    sta.b armyScale
    jsr.w RollArmyScale
    lda.w $6F35,x
    bit.b armyEffectA
    beq MarkPartyInRegionAt56
    lda.b armyScale
    sec
    sbc.b armyEffectC
    sta.b armyScale
    bcs MarkPartyInRegionAt56
    stz.b armyScale
MarkPartyInRegionAt56:
    lda.w wArmyPartyGauge,x
    sec
    sbc.b armyScale
    sta.w wArmyPartyGauge,x
    bcs MarkPartyInRegionAt64
    stz.w wArmyPartyGauge,x
MarkPartyInRegionAt64:
    jsr.w NextArmyTroop
    sep #$20
    lda.b armyEffectTargets
    bne MarkPartyInRegionLoop0A
MarkPartyInRegionAt6D:
    rts
MarkPartyInRegionEnd:
.ENDS

; Alternate column exit.
.BANK 3 SLOT 0
.ORG $F5C9
.SECTION "SkipPartyRegion" FORCE
SkipPartyRegion:
    rts
SkipPartyRegionEnd:
.ENDS

; Select the last group using a 19-byte stride.
.BANK 3 SLOT 0
.ORG $F5CA
.SECTION "AdjustLastPartyGroup" FORCE
AdjustLastPartyGroup:
    lda.w wArmyPartyGroups
    dec a
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    lda.b #$01
    sta.b $3C
    bra ApplyPartyGroupChange
AdjustLastPartyGroupEnd:
.ENDS

; Restrict the first pass to one group.
.BANK 3 SLOT 0
.ORG $F5DF
.SECTION "AdjustFirstPartyGroup" FORCE
AdjustFirstPartyGroup:
    ldy.w #$0000
    lda.b #$01
    sta.b $3C
    bra ApplyPartyGroupChange
AdjustFirstPartyGroupEnd:
.ENDS

; Increase toward the limit, then decrease the enemy field.
.BANK 3 SLOT 0
.ORG $F5E8
.SECTION "AdjustPartyGroups" FORCE
AdjustPartyGroups:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $3C
ApplyPartyGroupChange:
    ldx.w #$001E
    stx.b armyFieldOffset
    ldx.w #$0000
    stx.b $3E
    jsr.w UpdatePartyGroups
    ldx.w #$0002
    stx.b $3E
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $3C
    jsr.w UpdateEnemyGroups
    rts
AdjustPartyGroupsEnd:
.ENDS

; Select the last enemy group. The common body
; overwrites Y and 3C before walking the list.
.BANK 3 SLOT 0
.ORG $F60E
.SECTION "AdjustLastEnemyGroup" FORCE
AdjustLastEnemyGroup:
    lda.w wArmyEnemyGroups
    dec a
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    lda.b #$01
    sta.b $3C
    bra ApplyEnemyGroupChange
AdjustLastEnemyGroupEnd:
.ENDS

; The shared body also reloads the entire group count here.
.BANK 3 SLOT 0
.ORG $F623
.SECTION "AdjustFirstEnemyGroup" FORCE
AdjustFirstEnemyGroup:
    ldy.w #$0000
    lda.b #$01
    sta.b $3C
    bra ApplyEnemyGroupChange
AdjustFirstEnemyGroupEnd:
.ENDS

; Increase enemy values and decrease the party field.
.BANK 3 SLOT 0
.ORG $F62C
.SECTION "AdjustEnemyGroups" FORCE
AdjustEnemyGroups:
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $3C
ApplyEnemyGroupChange:
    ldx.w #$001E
    stx.b armyFieldOffset
    ldx.w #$0000
    stx.b $3E
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $3C
    jsr.w UpdateEnemyGroups
    ldx.w #$0002
    stx.b $3E
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $3C
    jsr.w UpdatePartyGroups
    rts
AdjustEnemyGroupsEnd:
.ENDS

; For each available troop set byte 16 to parameter B.
; Process mark 08 through 65D5.
.BANK 3 SLOT 0
.ORG $F65A
.SECTION "SetEnemyGauge" FORCE
SetEnemyGauge:
    jsr.w WaitStrategyFrame
    lda.w wArmyEnemyGroups
    sta.b armyEffectTargets
    ldy.w #$0000
SetEnemyGaugeLoop0B:
    phy
    lda.w $7C87,y
    sta.b $34
    bne SetEnemyGaugeAt16
    jmp.w SetEnemyGaugeAt6C
SetEnemyGaugeAt16:
    phy
    lda.w $7C8A,y
    jsr.w IndexArmySquad
    lda.w $7DBA,x
    sta.b $36
    bne SetEnemyGaugeAt27
    jmp.w SetEnemyGaugeAt63
SetEnemyGaugeAt27:
    rep #$20
    lda.w $7DB8,x
    tax
    sep #$20
SetEnemyGaugeLoop2F:
    phx
    lda.w $7E38,x
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne SetEnemyGaugeAt5D
    dec.b $36
    bit.b #$60
    bne SetEnemyGaugeAt5D
    lda.b armyEffectB
    sta.w wArmyEnemyGauge,x
    lda.w wArmyEnemyMarks,x
    bit.b #$08
    beq SetEnemyGaugeAt5D
    ldy.b armyEffectB
    phy
    lda.w wArmyEnemyTroop,x
    sta.b armyEffectB
    jsr.w RetireEnemyTroop
    ply
    sty.b armyEffectB
SetEnemyGaugeAt5D:
    plx
    inx
    lda.b $36
    bne SetEnemyGaugeLoop2F
SetEnemyGaugeAt63:
    ply
    iny
    dec.b $34
    beq SetEnemyGaugeAt6C
    jmp.w SetEnemyGaugeAt16
SetEnemyGaugeAt6C:
    ply
    jsr.w NextArmyGroup
    dec.b armyEffectTargets
    beq SetEnemyGaugeAt77
    jmp.w SetEnemyGaugeLoop0B
SetEnemyGaugeAt77:
    jsr.w WaitStrategyFrame
    rts
SetEnemyGaugeEnd:
.ENDS

; Exit in the other column.
.BANK 3 SLOT 0
.ORG $F6D5
.SECTION "SkipEnemyGauge" FORCE
SkipEnemyGauge:
    rts
SkipEnemyGaugeEnd:
.ENDS

; Clear mark 04 on active party troops. With a live region
; counter use the special rectangle, otherwise search the
; local area for enemies. Call 6598 with the source type.
.BANK 3 SLOT 0
.ORG $F6D6
.SECTION "UsePartyMarks" FORCE
UsePartyMarks:
    jsr.w WaitStrategyFrame
    lda.w wArmyPartyGroups
    sta.b armyEffectTargets
    ldy.w #$0000
UsePartyMarksLoop0B:
    phy
    lda.w $6CFA,y
    sta.b $34
    bne UsePartyMarksAt16
    jmp.w UsePartyMarksAtC5
UsePartyMarksAt16:
    phy
    lda.w $6CFD,y
    jsr.w IndexArmySquad
    lda.w $6E2D,x
    sta.b $36
    bne UsePartyMarksAt27
    jmp.w UsePartyMarksAtBC
UsePartyMarksAt27:
    rep #$20
    lda.w $6E2B,x
    tax
    sep #$20
CheckPartySource:
    phx
    lda.w $6EAB,x
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne UsePartyMarksAtB3
    dec.b $36
    bit.b #$60
    bne UsePartyMarksAtB3
    lda.w wArmyPartyMarks,x
    bit.b #$04
    beq UsePartyMarksAtB3
    and.b #$FB
    sta.w wArmyPartyMarks,x
    ldy.w $7F5C
    beq UsePartyMarksAt59
    jsr.w ApplyArmyRegionTest
    bra UsePartyMarksAtA3
UsePartyMarksAt59:
    lda.w wArmyPartyTroopY,x
    sta.b $3C
    stz.b $3D
    stz.b $2D
    rep #$20
    lda.w wArmyPartyTroopX,x
    sec
    sbc.b armyEffectA
    bcs UsePartyMarksAt6F
    lda.w #$0000
UsePartyMarksAt6F:
    sta.b $38
    lda.w wArmyPartyTroopX,x
    clc
    adc.b armyEffectA
    sta.b $3A
    sep #$20
    lda.w wArmyPartyTroopY,x
    sec
    sbc.b armyEffectA
    sta.b $3C
    stz.b $3D
    lda.w wArmyPartyTroopY,x
    clc
    adc.b armyEffectA
    sta.b $3E
    stz.b $3F
    lda.w wArmyEnemyCount
    sta.b armyAreaCount
    ldy.w #$0000
    sty.b armyAreaMode
    lda.b #$01
    sta.b $4E
    ldy.w #$75C1
    jsr.w ScanArmyArea
UsePartyMarksAtA3:
    sep #$20
    ldy.b armyEffectB
    phy
    lda.w wArmyPartyTroop,x
    sta.b armyEffectB
    jsr.w RetirePartyTroop
    ply
    sty.b armyEffectB
UsePartyMarksAtB3:
    plx
    inx
    lda.b $36
    beq UsePartyMarksAtBC
    jmp.w CheckPartySource
UsePartyMarksAtBC:
    ply
    iny
    dec.b $34
    beq UsePartyMarksAtC5
    jmp.w UsePartyMarksAt16
UsePartyMarksAtC5:
    ply
    jsr.w NextArmyGroup
    dec.b armyEffectTargets
    beq UsePartyMarksAtD0
    jmp.w UsePartyMarksLoop0B
UsePartyMarksAtD0:
    jsr.w WaitStrategyFrame
    rts
UsePartyMarksEnd:
.ENDS

; Require both axes inside EF:D769..6C. Set the hit bit,
; then subtract the configured amount from 7F5C with saturation.
.BANK 3 SLOT 0
.ORG $F7AA
.SECTION "ApplyArmyRegionTest" FORCE
ApplyArmyRegionTest:
    lda.w wArmyPartyTroopX,x
    cmp.l $EFD769
    bcc ApplyArmyRegionTestAt33
    cmp.l $EFD76A
    bcs ApplyArmyRegionTestAt33
    lda.w wArmyPartyTroopY,x
    cmp.l $EFD76B
    bcc ApplyArmyRegionTestAt33
    cmp.l $EFD76C
    bcs ApplyArmyRegionTestAt33
    lda.b #$01
    tsb.w $7F5B
    rep #$20
    tya
    sec
    sbc.l $EFD767
    sta.w $7F5C
    bcs ApplyArmyRegionTestAt33
    stz.w $7F5C
ApplyArmyRegionTestAt33:
    sep #$20
    rts
ApplyArmyRegionTestEnd:
.ENDS

; Consume enemy mark 04 and scan for matching party troops.
.BANK 3 SLOT 0
.ORG $F7E0
.SECTION "UseEnemyMarks" FORCE
UseEnemyMarks:
    jsr.w WaitStrategyFrame
    lda.w wArmyEnemyGroups
    sta.b armyEffectTargets
    ldy.w #$0000
UseEnemyMarksLoop0B:
    phy
    lda.w $7C87,y
    sta.b $34
    bne UseEnemyMarksAt16
    jmp.w UseEnemyMarksAtB6
UseEnemyMarksAt16:
    phy
    lda.w $7C8A,y
    jsr.w IndexArmySquad
    lda.w $7DBA,x
    sta.b $36
    bne UseEnemyMarksAt27
    jmp.w UseEnemyMarksAtAD
UseEnemyMarksAt27:
    rep #$20
    lda.w $7DB8,x
    tax
    sep #$20
CheckEnemySource:
    phx
    lda.w $7E38,x
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne UseEnemyMarksAtA7
    dec.b $36
    bit.b #$60
    bne UseEnemyMarksAtA7
    lda.w wArmyEnemyMarks,x
    bit.b #$04
    beq UseEnemyMarksAtA7
    and.b #$FB
    sta.w wArmyEnemyMarks,x
    lda.w wArmyEnemyTroopY,x
    sta.b $3C
    stz.b $3D
    stz.b $2D
    rep #$20
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b armyEffectA
    bcs UseEnemyMarksAt65
    lda.w #$0000
UseEnemyMarksAt65:
    sta.b $38
    lda.w wArmyEnemyTroopX,x
    clc
    adc.b armyEffectA
    sta.b $3A
    sep #$20
    lda.w wArmyEnemyTroopY,x
    sec
    sbc.b armyEffectA
    sta.b $3C
    stz.b $3D
    lda.w wArmyEnemyTroopY,x
    clc
    adc.b armyEffectA
    sta.b $3E
    stz.b $3F
    lda.w wArmyPartyCount
    sta.b armyAreaCount
    ldy.w #$0000
    sty.b armyAreaMode
    lda.b #$00
    sta.b $4E
    ldy.w #$6F31
    jsr.w ScanArmyArea
    ldy.b armyEffectB
    phy
    lda.w wArmyEnemyTroop,x
    sta.b armyEffectB
    jsr.w RetireEnemyTroop
    ply
    sty.b armyEffectB
UseEnemyMarksAtA7:
    plx
    inx
    lda.b $36
    bne CheckEnemySource
UseEnemyMarksAtAD:
    ply
    iny
    dec.b $34
    beq UseEnemyMarksAtB6
    jmp.w UseEnemyMarksAt16
UseEnemyMarksAtB6:
    ply
    jsr.w NextArmyGroup
    dec.b armyEffectTargets
    beq UseEnemyMarksAtC1
    jmp.w UseEnemyMarksLoop0B
UseEnemyMarksAtC1:
    jsr.w WaitStrategyFrame
    rts
UseEnemyMarksEnd:
.ENDS

; Use an EF:D75A X interval and Y from 48 to B7.
; Apply the second area operation to both armies.
.BANK 3 SLOT 0
.ORG $F8A5
.SECTION "CheckArmyZone" FORCE
CheckArmyZone:
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.b armyEffectA
    asl a
    tax
    lda.l $EFD75A,x
    sta.b $38
    stz.b $39
    lda.l $EFD75B,x
    sta.b $3A
    stz.b $3B
    lda.b #$48
    sta.b $3C
    stz.b $3D
    lda.b #$B8
    sta.b $3E
    stz.b $3F
    lda.w wArmyPartyCount
    sta.b armyAreaCount
    ldy.w #$0004
    sty.b armyAreaMode
    lda.b #$00
    sta.b $4E
    ldy.w #$6F31
    jsr.w ScanArmyArea
    lda.w wArmyEnemyCount
    sta.b armyAreaCount
    ldy.w #$0004
    sty.b armyAreaMode
    lda.b #$01
    sta.b $4E
    ldy.w #$75C1
    jsr.w ScanArmyArea
    jsr.w WaitStrategyFrame
    rts
CheckArmyZoneEnd:
.ENDS

; Classify the mean X of marked troops by EF:D760.
; Scale the count and cap the product by the remaining supply.
.BANK 3 SLOT 0
.ORG $F8F7
.SECTION "ComputeArmyScatter" FORCE
ComputeArmyScatter:
    lda.l $EFD766
    sta.b armyEffectA
    ldx.w #$0000
    stx.b $34
    stx.b $36
    ldx.w #$0004
    stx.b armyAreaMode
    jsr.w WalkMarkedParty
    ldx.b $34
    stx.b $70
    lda.b $36
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.w #$0000
    lda.b $74
ComputeArmyScatterLoop25:
    cmp.l $EFD760,x
    bcc ComputeArmyScatterAt2F
    inx
    inx
    bra ComputeArmyScatterLoop25
ComputeArmyScatterAt2F:
    lda.l $EFD761,x
    sta.b $37
    cpx.w #$0000
    bne ComputeArmyScatterAt3E
    lda.b #$01
    sta.b armyEffectA
ComputeArmyScatterAt3E:
    lda.b $36
    sta.b armyScale
    jsr.w RollArmyScale
    lda.b armyScale
    clc
    adc.b $36
    sta.b $70
    stz.b $71
    lda.b $37
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b $74
    sta.w $7F59
    sta.b armyFactor
    lda.b armyEffectA
    sta.w $7F5A
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.w $7F58
    cmp.b armyProduct
    bcs ComputeArmyScatterAt75
    sta.w $7F59
    lda.b #$01
    sta.w $7F5A
ComputeArmyScatterAt75:
    rts
ComputeArmyScatterEnd:
.ENDS

; Select the second operation for mark 08.
.BANK 3 SLOT 0
.ORG $F96D
.SECTION "VisitMarkedParty" FORCE
VisitMarkedParty:
    ldx.w #$0002
    stx.b armyAreaMode
    bra WalkMarkedParty
VisitMarkedPartyEnd:
.ENDS

; Clear bit three before visiting each available marked troop.
.BANK 3 SLOT 0
.ORG $F974
.SECTION "ConsumeMarkedParty" FORCE
ConsumeMarkedParty:
    ldx.w #$0000
    stx.b armyAreaMode
WalkMarkedParty:
    jsr.w WaitStrategyFrame
    lda.w wArmyPartyCount
    sta.b armyEffectTargets
    beq ConsumeMarkedPartyAt3D
    ldx.w #$0000
ConsumeMarkedPartyLoop12:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne ConsumeMarkedPartyAt34
    dec.b armyEffectTargets
    bit.b #$60
    bne ConsumeMarkedPartyAt34
    lda.w wArmyPartyMarks,x
    bit.b #$08
    beq ConsumeMarkedPartyAt34
    and.b #$F7
    sta.w wArmyPartyMarks,x
    stx.b $4E
    phx
    ldx.b armyAreaMode
    jsr (PartyMarkHandlers,x)
    plx
ConsumeMarkedPartyAt34:
    jsr.w NextArmyTroop
    sep #$20
    lda.b armyEffectTargets
    bne ConsumeMarkedPartyLoop12
ConsumeMarkedPartyAt3D:
    rts
ConsumeMarkedPartyEnd:
.ENDS

; Pass the troop type in 2E to 6598.
.BANK 3 SLOT 0
.ORG $F9B8
.SECTION "ApplyMarkedPartyType" FORCE
ApplyMarkedPartyType:
    ldx.b $4E
    ldy.b armyEffectB
    phy
    lda.w wArmyPartyTroop,x
    sta.b armyEffectB
    jsr.w RetirePartyTroop
    ply
    sty.b armyEffectB
    rts
ApplyMarkedPartyTypeEnd:
.ENDS

; Preserve the count around 9CDE.
.BANK 3 SLOT 0
.ORG $F9C9
.SECTION "VisitPartyUnit" FORCE
VisitPartyUnit:
    ldx.b armyEffectTargets
    phx
    ldx.b $4E
    jsr.w RecordPartyRetreat
    plx
    stx.b armyFieldOffset
    rts
VisitPartyUnitEnd:
.ENDS

; Sum X words and count contributing troops.
.BANK 3 SLOT 0
.ORG $F9D5
.SECTION "SumMarkedPartyX" FORCE
SumMarkedPartyX:
    ldx.b $4E
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.b $34
    sta.b $34
    sep #$20
    inc.b $36
    rts
SumMarkedPartyXEnd:
.ENDS

; Subtract the product at 7F59..5A, flooring at zero.
.BANK 3 SLOT 0
.ORG $F9E6
.SECTION "SpendArmyScatter" FORCE
SpendArmyScatter:
    lda.w $7F59
    sta.b armyFactor
    lda.w $7F5A
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    lda.w $7F58
    sec
    sbc.b armyProduct
    sta.w $7F58
    bcs SpendArmyScatterAt1B
    stz.w $7F58
SpendArmyScatterAt1B:
    rts
SpendArmyScatterEnd:
.ENDS

; No change on the enemy side.
.BANK 3 SLOT 0
.ORG $FA02
.SECTION "SkipArmyScatter" FORCE
SkipArmyScatter:
    rts
SkipArmyScatterEnd:
.ENDS

; Select operation two.
.BANK 3 SLOT 0
.ORG $FA03
.SECTION "VisitMarkedEnemies" FORCE
VisitMarkedEnemies:
    ldx.w #$0002
    stx.b armyAreaMode
    bra WalkMarkedEnemies
VisitMarkedEnemiesEnd:
.ENDS

; Mirror the mark 08 traversal on the other list.
.BANK 3 SLOT 0
.ORG $FA0A
.SECTION "ConsumeMarkedEnemies" FORCE
ConsumeMarkedEnemies:
    ldx.w #$0000
    stx.b armyAreaMode
WalkMarkedEnemies:
    jsr.w WaitStrategyFrame
    lda.w wArmyEnemyCount
    sta.b armyEffectTargets
    beq ConsumeMarkedEnemiesAt3D
    ldx.w #$0000
ConsumeMarkedEnemiesLoop12:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne ConsumeMarkedEnemiesAt34
    dec.b armyEffectTargets
    bit.b #$60
    bne ConsumeMarkedEnemiesAt34
    lda.w wArmyEnemyMarks,x
    bit.b #$08
    beq ConsumeMarkedEnemiesAt34
    and.b #$F7
    sta.w wArmyEnemyMarks,x
    stx.b $4E
    phx
    ldx.b armyAreaMode
    jsr (EnemyMarkHandlers,x)
    plx
ConsumeMarkedEnemiesAt34:
    jsr.w NextArmyTroop
    sep #$20
    lda.b armyEffectTargets
    bne ConsumeMarkedEnemiesLoop12
ConsumeMarkedEnemiesAt3D:
    rts
ConsumeMarkedEnemiesEnd:
.ENDS

; Send type to 65D5.
.BANK 3 SLOT 0
.ORG $FA4E
.SECTION "ApplyMarkedEnemyType" FORCE
ApplyMarkedEnemyType:
    ldx.b $4E
    ldy.b armyEffectB
    phy
    lda.w wArmyEnemyTroop,x
    sta.b armyEffectB
    jsr.w RetireEnemyTroop
    ply
    sty.b armyEffectB
    rts
ApplyMarkedEnemyTypeEnd:
.ENDS

; Preserve the count around 9EF7.
.BANK 3 SLOT 0
.ORG $FA5F
.SECTION "VisitEnemyUnit" FORCE
VisitEnemyUnit:
    ldx.b armyEffectTargets
    phx
    ldx.b $4E
    jsr.w RecordEnemyRetreat
    plx
    stx.b armyFieldOffset
    rts
VisitEnemyUnitEnd:
.ENDS

; Third mark operation has no effect on this side.
.BANK 3 SLOT 0
.ORG $FA6B
.SECTION "IgnoreEnemyPosition" FORCE
IgnoreEnemyPosition:
    rts
IgnoreEnemyPositionEnd:
.ENDS

; No enemy cost.
.BANK 3 SLOT 0
.ORG $FA6C
.SECTION "SkipArmyScatterCost" FORCE
SkipArmyScatterCost:
    rts
SkipArmyScatterCostEnd:
.ENDS
