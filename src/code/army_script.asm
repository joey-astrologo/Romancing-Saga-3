; Multiply the word at 63 by A and divide by 100.
.BANK 3 SLOT 0
.ORG $22D9
.SECTION "ScaleArmyPercent" FORCE
ScaleArmyPercent:
    phx
    sta.b armyFactor
    ldx.b armyScale
    stx.b $72
    jsr.w MultiplyArmyWordByte
    ldx.b $74
    stx.b $70
    lda.b #$64
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b $74
    stx.b armyScale
    plx
    rts
ScaleArmyPercentEnd:
.ENDS

; Index wraps as a byte. Cache the new FAB4EF byte in 61.
.BANK 3 SLOT 0
.ORG $22F4
.SECTION "StepArmyRandom" FORCE
StepArmyRandom:
    phx
    inc.b $62
    lda.b #$00
    xba
    lda.b $62
    tax
    lda.l $FAB4EF,x
    sta.b $61
    plx
    rts
StepArmyRandomEnd:
.ENDS

; Range one uses ADC with incoming carry. Other ranges use
; the scaled previous random value capped to the range.
.BANK 3 SLOT 0
.ORG $2305
.SECTION "RollArmyScale" FORCE
RollArmyScale:
    phx
    stz.b $64
    ldx.b armyScale
    cpx.w #$0001
    bne ScaleArmyRoll
    adc.b $61
    and.b #$01
    sta.b armyScale
    stz.b $64
    bra AdvanceAfterArmyRoll
ScaleArmyRoll:
    phx
    lda.b $61
    jsr.w ScaleArmyPercent
    plx
    cpx.b armyScale
    bcs AdvanceAfterArmyRoll
    stx.b armyScale
AdvanceAfterArmyRoll:
    jsr.w StepArmyRandom
    plx
    rts
RollArmyScaleEnd:
.ENDS

; Y indexes an EF stream. Dispatch opcode times two with
; A holding the next byte. Each handler consumes its operands.
.BANK 3 SLOT 0
.ORG $5769
.SECTION "InterpretArmyScript" FORCE
InterpretArmyScript:
    lda.b #$00
    xba
    lda [armyScript],y
    cmp.b #$FF
    beq CloseArmyScript
    rep #$20
    asl a
    tax
    iny
    sep #$20
    lda.b #$00
    xba
    lda [armyScript],y
    jsr (ArmyScriptHandlers,x)
    bra InterpretArmyScript
InterpretArmyScriptEnd:
.ENDS

; FF ends this nesting level. Refresh if byte 80 changed.
.BANK 3 SLOT 0
.ORG $5783
.SECTION "CloseArmyScript" FORCE
CloseArmyScript:
    lda.w $0080
    cmp.w $0082
    beq ReturnArmyScript
    ldx.w #$B278
    jsr.w RunArmyPanel
ReturnArmyScript:
    rts
CloseArmyScriptEnd:
.ENDS

; Order slot to four-byte pair of handlers. AC bit 20 blocks it.
.BANK 3 SLOT 0
.ORG $5852
.SECTION "ArmyIssueEnemySlot" FORCE
ArmyIssueEnemySlot:
    phy
    tax
    lda.b armyOrderLock
    bit.b #$20
    bne FinishEnemySlot
    lda.w wArmyEnemyOrders,x
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    sta.w wArmyOrderOffset
    sep #$20
    jsr (ArmyOrderStarts+2,x)
FinishEnemySlot:
    ply
    iny
    rts
ArmyIssueEnemySlotEnd:
.ENDS

; Valid group, exact flag byte, then target word.
.BANK 3 SLOT 0
.ORG $5870
.SECTION "ArmyIfGroupEqual" FORCE
ArmyIfGroupEqual:
    phy
    jsr.w ReadArmyGroupFlags
    beq CompareGroupFlags
    ply
    iny
    bra SkipGroupBranch
CompareGroupFlags:
    ply
    iny
    lda.b armyTemp
    cmp [armyScript],y
    bne SkipGroupBranch
    iny
    bra ArmyJump
SkipGroupBranch:
    iny
    iny
    iny
    rts
ArmyIfGroupEqualEnd:
.ENDS

; Reset Y after replacing only the low word of the script pointer.
.BANK 3 SLOT 0
.ORG $5889
.SECTION "ArmyJump" FORCE
ArmyJump:
    rep #$20
    lda [armyScript],y
    sta.b armyScript
    sep #$20
    ldy.w #$0000
    rts
ArmyJumpEnd:
.ENDS

; Group 10 and above is enemy. Bit 1 reflects missing party
; leader, bit 0 comes from a scan of active units. FF on error.
.BANK 3 SLOT 0
.ORG $5895
.SECTION "ReadArmyGroupFlags" FORCE
ReadArmyGroupFlags:
    sta.b armyParam
    stz.b armyTemp
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcc SelectArmyGroup
    lda.b #$02
    tsb.b armyTemp
SelectArmyGroup:
    lda.b #$00
    xba
    lda.b armyParam
    cmp.b #$10
    bcs SelectEnemyGroup
    cmp.w wArmyPartyGroups
    bcs RejectArmyGroup
    asl a
    tax
    rep #$20
    lda.l ArmyGroupOffsets,x
    tay
    sep #$20
    jsr.w ScanArmyPartyGroup
    lda.b #$00
    bra ReturnArmyGroup
SelectEnemyGroup:
    sec
    sbc.b #$10
    cmp.w wArmyEnemyGroups
    bcs RejectArmyGroup
    asl a
    tax
    rep #$20
    lda.l ArmyGroupOffsets,x
    tay
    sep #$20
    jsr.w ScanArmyEnemyGroup
    lda.b #$00
    bra ReturnArmyGroup
RejectArmyGroup:
    lda.b #$FF
ReturnArmyGroup:
    rts
ReadArmyGroupFlagsEnd:
.ENDS

; Branch if all specified group bits are present.
.BANK 3 SLOT 0
.ORG $5901
.SECTION "ArmyIfGroupMask" FORCE
ArmyIfGroupMask:
    phy
    jsr.w ReadArmyGroupFlags
    beq CompareGroupMask
    ply
    iny
    bra SkipGroupMask
CompareGroupMask:
    ply
    iny
    lda.b armyTemp
    and [armyScript],y
    cmp [armyScript],y
    bne SkipGroupMask
    iny
    jmp.w ArmyJump
SkipGroupMask:
    iny
    iny
    iny
    rts
ArmyIfGroupMaskEnd:
.ENDS

; Compare two selector by coefficient products, unsigned.
.BANK 3 SLOT 0
.ORG $591D
.SECTION "ArmyIfProductBelow" FORCE
ArmyIfProductBelow:
    phy
    jsr.w EvaluateArmyMetric
    ply
    iny
    lda [armyScript],y
    sta.b armyFactor
    lda.b armyValue
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.b armyCompare
    iny
    lda.b #$00
    xba
    lda [armyScript],y
    phy
    jsr.w EvaluateArmyMetric
    ply
    iny
    lda [armyScript],y
    sta.b armyFactor
    lda.b armyValue
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyCompare
    cpx.b armyProduct
    bcs SkipArmyProduct
    iny
    jmp.w ArmyJump
SkipArmyProduct:
    iny
    iny
    iny
    rts
ArmyIfProductBelowEnd:
.ENDS

; Four-byte selector. Side, group or special source, metric
; and group count. Count zero expands to full side. 81 uses
; last group. The 80 path indexes 7F44 by 80 as encoded.
.BANK 3 SLOT 0
.ORG $59B7
.SECTION "EvaluateArmyMetric" FORCE
EvaluateArmyMetric:
    asl a
    asl a
    tax
    lda.l ArmyMetricInputs+1,x
    cmp.b #$80
    bcc LocateMetricGroup
    beq ReadSpecialArmyMetric
    lda.l ArmyMetricInputs,x
    bne LastEnemyGroup
    lda.w wArmyPartyGroups
    beq ZeroArmyMetric
    dec a
    bra LocateMetricGroup
LastEnemyGroup:
    lda.w wArmyEnemyGroups
    beq ZeroArmyMetric
    dec a
    bra LocateMetricGroup
ReadSpecialArmyMetric:
    lda.b #$00
    xba
    lda.l ArmyMetricInputs+1,x
    tax
    lda.w wArmyRegisters,x
    sta.b armyValue
    bra EndArmyMetric
LocateMetricGroup:
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    lda.l ArmyMetricInputs+2,x
    sta.b armyMetric
    stz.b $33
    lda.l ArmyMetricInputs,x
    bne SumMetricEnemy
    lda.l $C3595A,x
    bne CountMetricParty
    lda.w wArmyPartyGroups
CountMetricParty:
    sta.b armyTemp
    lda.w wArmyPartyGroups
    beq ZeroArmyMetric
    jsr.w SumPartyTroopMetric
    bra NormalizeArmyMetric
SumMetricEnemy:
    lda.l $C3595A,x
    bne CountMetricEnemy
    lda.w wArmyEnemyGroups
CountMetricEnemy:
    sta.b armyTemp
    lda.w wArmyEnemyGroups
    beq ZeroArmyMetric
    jsr.w SumEnemyTroopMetric
NormalizeArmyMetric:
    lda.b armyMetric
    beq EndArmyMetric
    ldx.b armyTotal
    stx.b $70
    lda.b armyValue
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b $74
    stx.b armyValue
EndArmyMetric:
    rts
ZeroArmyMetric:
    ldx.w #$0000
    stx.b armyValue
    rts
EvaluateArmyMetricEnd:
.ENDS

; Unconditional transfer to EF word.
.BANK 3 SLOT 0
.ORG $5A44
.SECTION "ArmyGoTo" FORCE
ArmyGoTo:
    jmp.w ArmyJump
ArmyGoToEnd:
.ENDS

; Compare two 16-bit weighted metrics for equality.
.BANK 3 SLOT 0
.ORG $5A47
.SECTION "ArmyIfProductsEqual" FORCE
ArmyIfProductsEqual:
    phy
    jsr.w EvaluateArmyMetric
    ply
    iny
    lda [armyScript],y
    sta.b armyFactor
    lda.b armyValue
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyProduct
    stx.b armyCompare
    iny
    lda.b #$00
    xba
    lda [armyScript],y
    phy
    jsr.w EvaluateArmyMetric
    ply
    iny
    lda [armyScript],y
    sta.b armyFactor
    lda.b armyValue
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldx.b armyCompare
    cpx.b armyProduct
    bne SkipEqualProducts
    iny
    jmp.w ArmyJump
SkipEqualProducts:
    iny
    iny
    iny
    rts
ArmyIfProductsEqualEnd:
.ENDS

; Set register bit zero and initialize timer only once.
.BANK 3 SLOT 0
.ORG $5A81
.SECTION "ArmyArmTimer" FORCE
ArmyArmTimer:
    sta.b armyTemp
    tax
    iny
    lda.w wArmyRegisters,x
    bit.b #$01
    bne SkipArmTimer
    ora.b #$01
    sta.w wArmyRegisters,x
    lda.b armyTemp
    asl a
    tax
    rep #$20
    lda [armyScript],y
    sta.w wArmyTimers,x
    sep #$20
SkipArmTimer:
    iny
    iny
    rts
ArmyArmTimerEnd:
.ENDS

; Zero timer and armed flag consume the flag and branch.
.BANK 3 SLOT 0
.ORG $5AA1
.SECTION "ArmyIfTimerElapsed" FORCE
ArmyIfTimerElapsed:
    sta.b armyTemp
    asl a
    tax
    rep #$20
    lda.w wArmyTimers,x
    bne SkipElapsedTimer
    sep #$20
    lda.b armyTemp
    tax
    lda.w wArmyRegisters,x
    sta.b armyParam
    bit.b #$01
    beq SkipElapsedTimer
    lda.b #$01
    trb.b armyParam
    lda.b armyParam
    sta.w wArmyRegisters,x
    iny
    jmp.w ArmyJump
SkipElapsedTimer:
    sep #$20
    iny
    iny
    iny
    rts
ArmyIfTimerElapsedEnd:
.ENDS

; Require valid group and low byte below threshold.
.BANK 3 SLOT 0
.ORG $5ACD
.SECTION "ArmyIfPartyAverageBelow" FORCE
ArmyIfPartyAverageBelow:
    cmp.w wArmyPartyGroups
    bcs SkipPartyAverage
    stz.b armyParam
    jsr.w ReadArmyGroupAverage
    iny
    lda.b armyValue
    cmp [armyScript],y
    bcs SkipPartyThreshold
    iny
    jmp.w ArmyJump
SkipPartyAverage:
    iny
SkipPartyThreshold:
    iny
    iny
    iny
    rts
ArmyIfPartyAverageBelowEnd:
.ENDS

; One group, selector 0D. Divide the accumulated word by
; the returned count and restore script cursor.
.BANK 3 SLOT 0
.ORG $5AE7
.SECTION "ReadArmyGroupAverage" FORCE
ReadArmyGroupAverage:
    phy
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    lda.b #$01
    sta.b armyTemp
    lda.b #$0D
    sta.b armyMetric
    stz.b $33
    lda.b armyParam
    bne ReadEnemyAverage
    jsr.w SumPartyTroopMetric
    bra DivideArmyAverage
ReadEnemyAverage:
    jsr.w SumEnemyTroopMetric
DivideArmyAverage:
    ldx.b armyTotal
    stx.b $70
    lda.b armyValue
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b $74
    stx.b armyValue
    ply
    rts
ReadArmyGroupAverageEnd:
.ENDS

; Inclusive lower bound on party group.
.BANK 3 SLOT 0
.ORG $5B1A
.SECTION "ArmyIfPartyAverageAtLeast" FORCE
ArmyIfPartyAverageAtLeast:
    cmp.w wArmyPartyGroups
    bcs SkipPartyMinimum
    stz.b armyParam
    jsr.w ReadArmyGroupAverage
    iny
    lda.b armyValue
    cmp [armyScript],y
    bcc SkipPartyLowerBound
    iny
    jmp.w ArmyJump
SkipPartyMinimum:
    iny
SkipPartyLowerBound:
    iny
    iny
    iny
    rts
ArmyIfPartyAverageAtLeastEnd:
.ENDS

; Strict upper bound on enemy group.
.BANK 3 SLOT 0
.ORG $5B34
.SECTION "ArmyIfEnemyAverageBelow" FORCE
ArmyIfEnemyAverageBelow:
    cmp.w wArmyEnemyGroups
    bcs SkipEnemyAverage
    pha
    lda.b #$01
    sta.b armyParam
    pla
    jsr.w ReadArmyGroupAverage
    iny
    lda.b armyValue
    cmp [armyScript],y
    bcs SkipEnemyThreshold
    iny
    jmp.w ArmyJump
SkipEnemyAverage:
    iny
SkipEnemyThreshold:
    iny
    iny
    iny
    rts
ArmyIfEnemyAverageBelowEnd:
.ENDS

; Inclusive lower bound on enemy group.
.BANK 3 SLOT 0
.ORG $5B52
.SECTION "ArmyIfEnemyAverageAtLeast" FORCE
ArmyIfEnemyAverageAtLeast:
    cmp.w wArmyEnemyGroups
    bcs SkipEnemyMinimum
    pha
    lda.b #$01
    sta.b armyParam
    pla
    jsr.w ReadArmyGroupAverage
    iny
    lda.b armyValue
    cmp [armyScript],y
    bcc SkipEnemyLowerBound
    iny
    jmp.w ArmyJump
SkipEnemyMinimum:
    iny
SkipEnemyLowerBound:
    iny
    iny
    iny
    rts
ArmyIfEnemyAverageAtLeastEnd:
.ENDS
