; Only consider a participating protagonist with F4A3 bit seven.
; Sort two adjacent pairs once to bring the longest duration last.
; On a tie the earlier class advances.
.BANK 3 SLOT 0
.ORG $4518
.SECTION "AwardArmyOrder" FORCE
AwardArmyOrder:
    lda.l wStrategyResult
    bit.b #$80
    bne AwardArmyOrderAt0B
    jmp.w ApplyArmyBonusesAt21
AwardArmyOrderAt0B:
    ldx.w #$0000
    lda.l $7EF000,x
    cmp.w $6F04
    beq AwardArmyOrderAt1A
    jmp.w ApplyArmyBonusesAt21
AwardArmyOrderAt1A:
    ldx.w #$002B
    stx.w $0080
    rep #$20
    stz.b $2C
    lda.w #$0001
    sta.b $2E
    lda.w #$0002
    sta.b $30
    lda.w #$0002
    sta.b $32
    ldx.w #$0000
AwardArmyOrderLoop36:
    lda.w wArmyOrderTicks,x
    cmp.w $8207,x
    bcc AwardArmyOrderAt53
    pha
    lda.w $8207,x
    sta.w wArmyOrderTicks,x
    pla
    sta.w $8207,x
    lda.b $2C,x
    pha
    lda.b $2E,x
    sta.b $2C,x
    pla
    sta.b $2E,x
AwardArmyOrderAt53:
    inx
    inx
    dec.b $32
    bne AwardArmyOrderLoop36
    lda.b $30
    sta.b $32
    asl a
    asl a
    asl a
    asl a
    sta.b $30
    sep #$20
    lda.b $32
    cmp.b #$01
    bcc TestArmyOrderPool
    beq AwardArmyOrderAt75
    ldx.w #$002F
    stx.w $0080
    bra TestArmyOrderPool
AwardArmyOrderAt75:
    ldx.w #$002D
    stx.w $0080
AwardArmyOrderEnd:
.ENDS

; Try the class prefix, then the remainder of its sixteen entries.
; Continue with the scenario tests even after a successful award.
.BANK 3 SLOT 0
.ORG $4593
.SECTION "TestArmyOrderPool" FORCE
TestArmyOrderPool:
    lda.l wStrategyResult
    bit.b #$80
    bne TestArmyOrderPoolAt0B
    jmp.w ApplyArmyBonusesAt21
TestArmyOrderPoolAt0B:
    ldx.b $32
    lda.l $EFD539,x
    sta.b $35
    beq ApplyArmyBonuses
    jsr.w LearnArmyOrder
    lda.b $34
    bne ApplyArmyBonuses
    ldx.b $32
    lda.b #$10
    sec
    sbc.l $EFD539,x
    sta.b $35
    lda.l $EFD539,x
    clc
    adc.b $30
    sta.b $30
    ldx.w $0080
    inx
    stx.w $0080
    jsr.w LearnArmyOrder
TestArmyOrderPoolEnd:
.ENDS

; Enumerate count-prefixed test pointers for the winning class.
; Stop after the first award or at the end of the list.
.BANK 3 SLOT 0
.ORG $45CD
.SECTION "ApplyArmyBonuses" FORCE
ApplyArmyBonuses:
    rep #$20
    lda.b $32
    asl a
    tax
    lda.l ArmyBonusOffsets,x
    tax
    sep #$20
    lda.l ArmyBonusChecks,x
    sta.b $32
    inx
ApplyArmyBonusesLoop14:
    jsr (ArmyBonusChecks,x)
    lda.b $34
    bne ApplyArmyBonusesAt21
    inx
    inx
    dec.b $32
    bne ApplyArmyBonusesLoop14
ApplyArmyBonusesAt21:
    ldx.w $0080
    stx.w $0082
    rts
ApplyArmyBonusesEnd:
.ENDS

; Gather unknown EF:D53C IDs into the 9959 buffer. Pick one
; from the filtered list and set the corresponding bit at 7E:FADE.
.BANK 3 SLOT 0
.ORG $4608
.SECTION "LearnArmyOrder" FORCE
LearnArmyOrder:
    stz.b $34
    ldx.b $30
    ldy.w #$0000
LearnArmyOrderLoop07:
    phx
    lda.l $EFD53C,x
    sta.b $36
    jsr.w FindArmyByteBit
    ldx.b $2E
    lda.l wArmyKnownOrders,x
    bit.b $2C
    bne LearnArmyOrderAt23
    lda.b $36
    sta.w $9959,y
    iny
    inc.b $34
LearnArmyOrderAt23:
    plx
    inx
    dec.b $35
    bne LearnArmyOrderLoop07
    lda.b $34
    beq LearnArmyOrderAt58
    ldx.b $32
    phx
    lda.b $34
    pha
    dec a
    sta.b armyScale
    jsr.w RollArmyScale
    ldy.b armyScale
    lda.w $9959,y
    sta.b armyPanelOption
    jsr.w FindArmyByteBit
    ldx.b $2E
    lda.l wArmyKnownOrders,x
    ora.b $2C
    sta.l wArmyKnownOrders,x
    jsr.w AnnounceArmyOrder
    pla
    sta.b $34
    plx
    stx.b $32
LearnArmyOrderAt58:
    rts
LearnArmyOrderEnd:
.ENDS

; Display the selected message with option 4A.
.BANK 3 SLOT 0
.ORG $4661
.SECTION "AnnounceArmyOrder" FORCE
AnnounceArmyOrder:
    stz.w $0093
    lda.b #$DF
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    trb.b armyOrderLock
    lda.b #$06
    jsr.w PlayArmyEffect19
    ldx.w #$B273
    jsr.w RunArmyPanel
    ldx.w $0080
    stx.w $0082
    rts
AnnounceArmyOrderEnd:
.ENDS

; Consume bit seven at 7F63. Map the low seven bits via
; EF:D55C and ignore an already learned order.
.BANK 3 SLOT 0
.ORG $4684
.SECTION "LearnMarkedOrder" FORCE
LearnMarkedOrder:
    jsr.w WaitStrategyFrame
    stz.b $34
    lda.b #$80
    trb.w $7F63
    beq LearnMarkedOrderAt37
    lda.b #$00
    xba
    lda.w $7F63
    tax
    lda.l $EFD55C,x
    sta.b armyPanelOption
    jsr.w FindArmyByteBit
    ldx.b $2E
    lda.l wArmyKnownOrders,x
    bit.b $2C
    bne LearnMarkedOrderAt37
    ora.b $2C
    sta.l wArmyKnownOrders,x
    ldx.w #$0030
    stx.w $0080
    jsr.w AnnounceArmyOrder
    inc.b $34
LearnMarkedOrderAt37:
    rts
LearnMarkedOrderEnd:
.ENDS

; Compare party survivors to the scaled starting count.
; Use the second pool suffix when at or above threshold.
.BANK 3 SLOT 0
.ORG $46BC
.SECTION "TestPartyThreshold" FORCE
TestPartyThreshold:
    lda.w wArmyPartyStart
    sta.b armyScale
    stz.b $64
    ldx.b armyScenario
    lda.l $EFC05E,x
    jsr.w ScaleArmyPercent
    stz.b $34
    lda.w wArmyPartyCount
    cmp.b armyScale
    bcc TestPartyThresholdAt36
    lda.b #$10
    sec
    sbc.l $EFD53A
    sta.b $35
    lda.l $EFD53A
    clc
    adc.b #$10
    sta.b $30
    stz.b $31
    ldx.w #$002E
    stx.w $0080
    jsr.w LearnArmyOrder
TestPartyThresholdAt36:
    rts
TestPartyThresholdEnd:
.ENDS

; Compare enemy survivors to the scaled starting count.
; Use the first pool suffix only when below threshold.
.BANK 3 SLOT 0
.ORG $46F3
.SECTION "TestEnemyThreshold" FORCE
TestEnemyThreshold:
    lda.w wArmyEnemyStart
    sta.b armyScale
    stz.b $64
    ldx.b armyScenario
    lda.l $EFC05D,x
    jsr.w ScaleArmyPercent
    stz.b $34
    lda.w wArmyEnemyCount
    cmp.b armyScale
    beq TestEnemyThresholdAt1B
    bcs TestEnemyThresholdAt35
TestEnemyThresholdAt1B:
    lda.b #$10
    sec
    sbc.l $EFD539
    sta.b $35
    lda.l $EFD539
    sta.b $30
    stz.b $31
    ldx.w #$002C
    stx.w $0080
    jsr.w LearnArmyOrder
TestEnemyThresholdAt35:
    rts
TestEnemyThresholdEnd:
.ENDS
