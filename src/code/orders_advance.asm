; Orders 00, 07, 08, 0A, 11, 16, 17, 18, 1B, 1C, 22, 23, 24, 25, 26, 28, 29, 2D, 2F, 30.
; Update resolve for troops free of contact and terrain flags.
.BANK 3 SLOT 0
.ORG $9B8C
.SECTION "HoldPartyLine" FORCE
HoldPartyLine:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
HoldPartyLineLoop08:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
HoldPartyLineLoop0E:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq HoldPartyLineAt41
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
HoldPartyLineLoop24:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne HoldPartyLineAt3B
    dec.b $30
    bit.b #$71
    bne HoldPartyLineAt3B
    jsr.w TickPartyResolve
HoldPartyLineAt3B:
    ply
    iny
    lda.b $30
    bne HoldPartyLineLoop24
HoldPartyLineAt41:
    ply
    iny
    dec.b $2E
    bne HoldPartyLineLoop0E
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne HoldPartyLineLoop08
    rts
HoldPartyLineEnd:
.ENDS

; Orders 00, 07, 08, 0A, 11, 16, 17, 18, 1B, 1C, 22, 23, 24, 25, 26, 27, 28, 29, 2D, 2F, 30.
; Apply the opposite side's per-order resolve costs.
.BANK 3 SLOT 0
.ORG $9BDC
.SECTION "HoldEnemyLine" FORCE
HoldEnemyLine:
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
HoldEnemyLineLoop08:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
HoldEnemyLineLoop0E:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq HoldEnemyLineAt41
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
HoldEnemyLineLoop24:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne HoldEnemyLineAt3B
    dec.b $30
    bit.b #$71
    bne HoldEnemyLineAt3B
    jsr.w TickEnemyResolve
HoldEnemyLineAt3B:
    ply
    iny
    lda.b $30
    bne HoldEnemyLineLoop24
HoldEnemyLineAt41:
    ply
    iny
    dec.b $2E
    bne HoldEnemyLineLoop0E
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne HoldEnemyLineLoop08
    rts
HoldEnemyLineEnd:
.ENDS

; Orders 0C, 14, 20, 27.
; Advance group zero and average its displacement before
; moving later groups. Order 0C permits both directions.
.BANK 3 SLOT 0
.ORG $9C2C
.SECTION "AdvancePartyLine" FORCE
AdvancePartyLine:
    ldy.w #$0000
    sty.w $6CF5
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
AdvancePartyLineLoop0F:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
AdvancePartyLineLoop15:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq AdvancePartyLineAt3B
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
AdvancePartyLineLoop2B:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    jsr.w StepPartyLineTroop
    ply
    iny
    lda.b $30
    bne AdvancePartyLineLoop2B
AdvancePartyLineAt3B:
    ply
    iny
    dec.b $2E
    bne AdvancePartyLineLoop15
    lda.b $2F
    bne AdvancePartyLineAt54
    lda.w wArmyPartyOrder
    cmp.b #$0C
    bne AdvancePartyLineAt51
    jsr.w AveragePartyShift
    bra AdvancePartyLineAt54
AdvancePartyLineAt51:
    jsr.w AveragePartyAdvance
AdvancePartyLineAt54:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne AdvancePartyLineLoop0F
    rts
AdvancePartyLineEnd:
.ENDS

; Skip the separately controlled leader. Subtract the front
; step or add the computed group step, clipping at the right stop.
.BANK 3 SLOT 0
.ORG $9C8B
.SECTION "StepPartyLineTroop" FORCE
StepPartyLineTroop:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne StepPartyLineTroopAt52
    dec.b $30
    bit.b #$71
    bne StepPartyLineTroopAt52
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq StepPartyLineTroopAt52
    jsr.w RollPartyStep
    sta.b $34
    stz.b $35
    lda.b $2F
    bne StepPartyLineTroopAt34
    inc.b $32
    rep #$20
    lda.w $6CF5
    clc
    adc.b $34
    sta.w $6CF5
    lda.w wArmyPartyTroopX,x
    sec
    sbc.b $34
    bra StepPartyLineTroopAt4A
StepPartyLineTroopAt34:
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.w $6CF5
    bit.w #$8000
    bne StepPartyLineTroopAt4A
    cmp.w wArmyPartyLimit
    bcc StepPartyLineTroopAt4A
    lda.w wArmyPartyStop
StepPartyLineTroopAt4A:
    sta.w wArmyPartyTroopX,x
    jsr.w TestPartyBreakthrough
    sep #$20
StepPartyLineTroopAt52:
    rts
StepPartyLineTroopEnd:
.ENDS

; Flag 20. Clear pending damage and push, increment the
; containing group's retreat count and the party subtotal.
.BANK 3 SLOT 0
.ORG $9CDE
.SECTION "RecordPartyRetreat" FORCE
RecordPartyRetreat:
    lda.b $32
    pha
    lda.b $33
    pha
    rep #$20
    stz.w wArmyPartyPush,x
    stz.w wArmyPartyDamage,x
    sep #$20
    lda.b #$20
    ora.w wArmyPartyTroop,x
    sta.w wArmyPartyTroop,x
    phx
    lda.w wArmyPartySquad,x
    jsr.w FindPartyArmyGroup
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    inc.w $6CFC,x
    inc.w wArmyPartyExcluded
    plx
    pla
    sta.b $33
    pla
    sta.b $32
    rts
RecordPartyRetreatEnd:
.ENDS

; Flag 40 at the opposing line unless the gate at 7F5F
; forces a rebound. Update both resolve terms and start the effect.
.BANK 3 SLOT 0
.ORG $9D16
.SECTION "TestPartyBreakthrough" FORCE
TestPartyBreakthrough:
    rep #$20
    lda.w wArmyPartyTroopX,x
    bit.w #$8000
    bne TestPartyBreakthroughAt11
    cmp.w $6CC9
    beq TestPartyBreakthroughAt11
    bcs TestPartyBreakthroughAt88
TestPartyBreakthroughAt11:
    sep #$20
    lda.w $7F5F
    beq TestPartyBreakthroughAt26
    rep #$20
    lda.w $6CC9
    clc
    adc.w #$0010
    sta.w wArmyPartyTroopX,x
    bra TestPartyBreakthroughAt88
TestPartyBreakthroughAt26:
    rep #$20
    lda.w $6CC9
    sta.w wArmyPartyTroopX,x
    stz.w wArmyPartyPush,x
    stz.w wArmyPartyDamage,x
    sep #$20
    lda.b #$40
    ora.w wArmyPartyTroop,x
    sta.w wArmyPartyTroop,x
    jsr.w BoostPartyResolve
    jsr.w PenalizeEnemyResolve
    phx
    txy
    ldx.b $2C
    phx
    ldx.b $2E
    phx
    ldx.b $30
    phx
    ldx.b $32
    phx
    ldx.b $34
    phx
    rep #$20
    tya
    clc
    adc.w #$6F31
    sta.b $2E
    sep #$20
    stz.b $30
    jsr.w QueueArmyMotion
    plx
    stx.b $34
    plx
    stx.b $32
    plx
    stx.b $30
    plx
    stx.b $2E
    plx
    stx.b $2C
    lda.b $2F
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    inc.w $6CFB,x
    inc.w $6CEA
    plx
TestPartyBreakthroughAt88:
    sep #$20
    rts
TestPartyBreakthroughEnd:
.ENDS

; Subtract aggregate forward steps from the push total.
; Use zero if the remainder is nonnegative.
.BANK 3 SLOT 0
.ORG $9DA1
.SECTION "AveragePartyAdvance" FORCE
AveragePartyAdvance:
    rep #$20
    stz.b $34
    lda.w $6CF3
    sec
    sbc.w $6CF5
    sta.b armyDividend
    bit.w #$8000
    bne AveragePartyAdvanceAt1A
    stz.w $6CF5
    stz.w $6CF6
    bra AveragePartyAdvanceAt52
AveragePartyAdvanceAt1A:
    inc.b $34
    lda.w #$0000
    sec
    sbc.b armyDividend
    sta.b armyDividend
    sep #$20
    lda.w $6CF2
    clc
    adc.b $32
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lsr.b armyMultiplier
    lda.b armyRemainder
    cmp.b armyMultiplier
    beq AveragePartyAdvanceAt3D
    bcc AveragePartyAdvanceAt3D
    inc.b armyQuotient
AveragePartyAdvanceAt3D:
    rep #$20
    lda.b armyQuotient
    sta.w $6CF5
    lda.b $34
    beq AveragePartyAdvanceAt52
    lda.w #$0000
    sec
    sbc.w $6CF5
    sta.w $6CF5
AveragePartyAdvanceAt52:
    sep #$20
    rts
AveragePartyAdvanceEnd:
.ENDS

; Keep either sign. Round upward only above half the divisor.
.BANK 3 SLOT 0
.ORG $9DF6
.SECTION "AveragePartyShift" FORCE
AveragePartyShift:
    rep #$20
    stz.b $34
    lda.w $6CF3
    sec
    sbc.w $6CF5
    sta.b armyDividend
    bit.w #$8000
    beq AveragePartyShiftAt1C
    inc.b $34
    lda.w #$0000
    sec
    sbc.b armyDividend
    sta.b armyDividend
AveragePartyShiftAt1C:
    sep #$20
    lda.w $6CF2
    clc
    adc.b $32
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lsr.b armyMultiplier
    lda.b armyRemainder
    cmp.b armyMultiplier
    beq AveragePartyShiftAt35
    bcc AveragePartyShiftAt35
    inc.b armyQuotient
AveragePartyShiftAt35:
    rep #$20
    lda.b armyQuotient
    sta.w $6CF5
    lda.b $34
    beq AveragePartyShiftAt4A
    lda.w #$0000
    sec
    sbc.w $6CF5
    sta.w $6CF5
AveragePartyShiftAt4A:
    sep #$20
    rts
AveragePartyShiftEnd:
.ENDS

; Orders 0C, 14, 20.
; Step each group and share the front displacement with later
; groups. Choose the signed calculation for 0C.
.BANK 3 SLOT 0
.ORG $9E43
.SECTION "AdvanceEnemyLine" FORCE
AdvanceEnemyLine:
    ldy.w #$0000
    sty.w $7C54
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
AdvanceEnemyLineLoop0F:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
AdvanceEnemyLineLoop15:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq AdvanceEnemyLineAt3B
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
AdvanceEnemyLineLoop2B:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    jsr.w StepEnemyLineTroop
    ply
    iny
    lda.b $30
    bne AdvanceEnemyLineLoop2B
AdvanceEnemyLineAt3B:
    ply
    iny
    dec.b $2E
    bne AdvanceEnemyLineLoop15
    lda.b $2F
    bne AdvanceEnemyLineAt54
    lda.w wArmyEnemyOrder
    cmp.b #$0C
    bne AdvanceEnemyLineAt51
    jsr.w AverageEnemyShift
    bra AdvanceEnemyLineAt54
AdvanceEnemyLineAt51:
    jsr.w AverageEnemyAdvance
AdvanceEnemyLineAt54:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne AdvanceEnemyLineLoop0F
    rts
AdvanceEnemyLineEnd:
.ENDS

; Move the front right. Clamp rear troops at the left stop.
.BANK 3 SLOT 0
.ORG $9EA2
.SECTION "StepEnemyLineTroop" FORCE
StepEnemyLineTroop:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne StepEnemyLineTroopAt54
    dec.b $30
    bit.b #$71
    bne StepEnemyLineTroopAt54
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq StepEnemyLineTroopAt54
    jsr.w RollEnemyStep
    sta.b $34
    stz.b $35
    lda.b $2F
    bne StepEnemyLineTroopAt34
    inc.b $32
    rep #$20
    lda.w $7C54
    clc
    adc.b $34
    sta.w $7C54
    lda.w wArmyEnemyTroopX,x
    clc
    adc.b $34
    bra StepEnemyLineTroopAt4C
StepEnemyLineTroopAt34:
    rep #$20
    lda.w wArmyEnemyTroopX,x
    clc
    adc.w $7C54
    bit.w #$8000
    bne StepEnemyLineTroopAt49
    cmp.w wArmyEnemyLimit
    bcc StepEnemyLineTroopAt49
    bne StepEnemyLineTroopAt4C
StepEnemyLineTroopAt49:
    lda.w wArmyEnemyStop
StepEnemyLineTroopAt4C:
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBreakthrough
    sep #$20
StepEnemyLineTroopAt54:
    rts
StepEnemyLineTroopEnd:
.ENDS

; Flag 20 and update the opposing subgroup counters.
.BANK 3 SLOT 0
.ORG $9EF7
.SECTION "RecordEnemyRetreat" FORCE
RecordEnemyRetreat:
    lda.b $32
    pha
    lda.b $33
    pha
    rep #$20
    stz.w wArmyEnemyPush,x
    stz.w wArmyEnemyDamage,x
    sep #$20
    lda.b #$20
    ora.w wArmyEnemyTroop,x
    sta.w wArmyEnemyTroop,x
    phx
    lda.w wArmyEnemySquad,x
    jsr.w FindEnemyArmyGroup
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    inc.w $7C89,x
    inc.w wArmyEnemyExcluded
    plx
    pla
    sta.b $33
    pla
    sta.b $32
    rts
RecordEnemyRetreatEnd:
.ENDS

; Flag 40 at the party line. Start the enemy-side effect
; and count the breakthrough in this group.
.BANK 3 SLOT 0
.ORG $9F2F
.SECTION "TestEnemyBreakthrough" FORCE
TestEnemyBreakthrough:
    rep #$20
    lda.w wArmyEnemyTroopX,x
    bit.w #$8000
    bne TestEnemyBreakthroughAt73
    cmp.w $6CCF
    bcc TestEnemyBreakthroughAt73
    rep #$20
    lda.w $6CCF
    sta.w wArmyEnemyTroopX,x
    stz.w wArmyEnemyPush,x
    stz.w wArmyEnemyDamage,x
    sep #$20
    lda.b #$40
    ora.w wArmyEnemyTroop,x
    sta.w wArmyEnemyTroop,x
    jsr.w BoostEnemyResolve
    jsr.w PenalizePartyResolve
    phx
    txy
    ldx.b $2C
    phx
    ldx.b $2E
    phx
    ldx.b $30
    phx
    ldx.b $32
    phx
    ldx.b $34
    phx
    rep #$20
    tya
    clc
    adc.w #$75C1
    sta.b $2E
    sep #$20
    lda.b #$80
    sta.b $30
    jsr.w QueueArmyMotion
    plx
    stx.b $34
    plx
    stx.b $32
    plx
    stx.b $30
    plx
    stx.b $2E
    plx
    stx.b $2C
    lda.b $2F
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    inc.w $7C88,x
    inc.w $6CED
    plx
TestEnemyBreakthroughAt73:
    sep #$20
    rts
TestEnemyBreakthroughEnd:
.ENDS

; Use only the positive excess of advance over push.
.BANK 3 SLOT 0
.ORG $9FA5
.SECTION "AverageEnemyAdvance" FORCE
AverageEnemyAdvance:
    rep #$20
    stz.b $34
    lda.w $7C54
    sec
    sbc.w $7C52
    sta.b armyDividend
    bit.w #$8000
    beq AverageEnemyAdvanceAt1A
    stz.w $7C54
    stz.w $7C55
    bra AverageEnemyAdvanceAt48
AverageEnemyAdvanceAt1A:
    sep #$20
    lda.w $7C51
    clc
    adc.b $32
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lsr.b armyMultiplier
    lda.b armyRemainder
    cmp.b armyMultiplier
    beq AverageEnemyAdvanceAt33
    bcc AverageEnemyAdvanceAt33
    inc.b armyQuotient
AverageEnemyAdvanceAt33:
    rep #$20
    lda.b armyQuotient
    sta.w $7C54
    lda.b $34
    beq AverageEnemyAdvanceAt48
    lda.w #$0000
    sec
    sbc.w $7C54
    sta.w $7C54
AverageEnemyAdvanceAt48:
    sep #$20
    rts
AverageEnemyAdvanceEnd:
.ENDS

; Keep either sign and use the same strict rounding test.
.BANK 3 SLOT 0
.ORG $9FF0
.SECTION "AverageEnemyShift" FORCE
AverageEnemyShift:
    rep #$20
    stz.b $34
    lda.w $7C54
    sec
    sbc.w $7C52
    sta.b armyDividend
    bit.w #$8000
    beq AverageEnemyShiftAt1C
    inc.b $34
    lda.w #$0000
    sec
    sbc.b armyDividend
    sta.b armyDividend
AverageEnemyShiftAt1C:
    sep #$20
    lda.w $7C51
    clc
    adc.b $32
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lsr.b armyMultiplier
    lda.b armyRemainder
    cmp.b armyMultiplier
    beq AverageEnemyShiftAt35
    bcc AverageEnemyShiftAt35
    inc.b armyQuotient
AverageEnemyShiftAt35:
    rep #$20
    lda.b armyQuotient
    sta.w $7C54
    lda.b $34
    beq AverageEnemyShiftAt4A
    lda.w #$0000
    sec
    sbc.w $7C54
    sta.w $7C54
AverageEnemyShiftAt4A:
    sep #$20
    rts
AverageEnemyShiftEnd:
.ENDS

; Orders 01, 02, 15, 1A.
; Resolve per-order costs and apply the front displacement
; only behind the first group.
.BANK 3 SLOT 0
.ORG $A03D
.SECTION "GuardPartyLine" FORCE
GuardPartyLine:
    ldy.w #$0000
    sty.w $6CF5
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
GuardPartyLineLoop0F:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
GuardPartyLineLoop15:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq GuardPartyLineAt6E
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
GuardPartyLineLoop2B:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne GuardPartyLineAt68
    dec.b $30
    bit.b #$71
    bne GuardPartyLineAt68
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq GuardPartyLineAt68
    lda.b $2F
    beq GuardPartyLineAt68
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.w $6CF5
    bit.w #$8000
    bne GuardPartyLineAt60
    cmp.w wArmyPartyLimit
    bcc GuardPartyLineAt60
    lda.w wArmyPartyStop
GuardPartyLineAt60:
    sta.w wArmyPartyTroopX,x
    jsr.w TestPartyBreakthrough
    sep #$20
GuardPartyLineAt68:
    ply
    iny
    lda.b $30
    bne GuardPartyLineLoop2B
GuardPartyLineAt6E:
    ply
    iny
    dec.b $2E
    bne GuardPartyLineLoop15
    lda.b $2F
    bne GuardPartyLineAt7B
    jsr.w AveragePartyAdvance
GuardPartyLineAt7B:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq GuardPartyLineAt88
    jmp.w GuardPartyLineLoop0F
GuardPartyLineAt88:
    rts
GuardPartyLineEnd:
.ENDS

; Orders 01, 02, 15, 1A.
; Resolve costs and clip opposing rear positions at 6CCD.
.BANK 3 SLOT 0
.ORG $A0C6
.SECTION "GuardEnemyLine" FORCE
GuardEnemyLine:
    ldy.w #$0000
    sty.w $7C54
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
GuardEnemyLineLoop0F:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
GuardEnemyLineLoop15:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq GuardEnemyLineAt70
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
GuardEnemyLineLoop2B:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne GuardEnemyLineAt6A
    dec.b $30
    bit.b #$71
    bne GuardEnemyLineAt6A
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq GuardEnemyLineAt6A
    lda.b $2F
    beq GuardEnemyLineAt6A
    rep #$20
    lda.w wArmyEnemyTroopX,x
    clc
    adc.w $7C54
    bit.w #$8000
    bne GuardEnemyLineAt5F
    cmp.w wArmyEnemyLimit
    bcc GuardEnemyLineAt5F
    bne GuardEnemyLineAt62
GuardEnemyLineAt5F:
    lda.w wArmyEnemyStop
GuardEnemyLineAt62:
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBreakthrough
    sep #$20
GuardEnemyLineAt6A:
    ply
    iny
    lda.b $30
    bne GuardEnemyLineLoop2B
GuardEnemyLineAt70:
    ply
    iny
    dec.b $2E
    bne GuardEnemyLineLoop15
    lda.b $2F
    bne GuardEnemyLineAt7D
    jsr.w AverageEnemyAdvance
GuardEnemyLineAt7D:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq GuardEnemyLineAt8A
    jmp.w GuardEnemyLineLoop0F
GuardEnemyLineAt8A:
    rts
GuardEnemyLineEnd:
.ENDS
