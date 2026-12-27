; Compare mapped unit byte 07 for an active leader.
.BANK 3 SLOT 0
.ORG $5B70
.SECTION "ArmyIfPartyLeaderCode" FORCE
ArmyIfPartyLeaderCode:
    sta.b armyTemp
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs SkipPartyCode
    ldx.w wArmyPartyUnit
    lda.w $0000,x
    bit.b #$E0
    bne SkipPartyCode
    phy
    lda.w $0007,x
    jsr.w FindPartyArmyGroup
    ply
    cmp.b armyTemp
    bne SkipPartyCode
    iny
    jmp.w ArmyJump
SkipPartyCode:
    iny
    iny
    iny
    rts
ArmyIfPartyLeaderCodeEnd:
.ENDS

; Enemy variant uses 84FF.
.BANK 3 SLOT 0
.ORG $5B97
.SECTION "ArmyIfEnemyLeaderCode" FORCE
ArmyIfEnemyLeaderCode:
    sta.b armyTemp
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs SkipEnemyCode
    ldx.w wArmyEnemyUnit
    lda.w $0000,x
    bit.b #$E0
    bne SkipEnemyCode
    phy
    lda.w $0007,x
    jsr.w FindEnemyArmyGroup
    ply
    cmp.b armyTemp
    bne SkipEnemyCode
    iny
    jmp.w ArmyJump
SkipEnemyCode:
    iny
    iny
    iny
    rts
ArmyIfEnemyLeaderCodeEnd:
.ENDS

; Select one of two target words by sign of unit byte 0F.
.BANK 3 SLOT 0
.ORG $5BBE
.SECTION "ArmyBranchPartyDirection" FORCE
ArmyBranchPartyDirection:
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs SkipPartyDirection
    ldx.w wArmyPartyUnit
    lda.w $0000,x
    bit.b #$E0
    bne SkipPartyDirection
    lda.w $000F,x
    cmp.b #$80
    bcc PartyDirectionLow
    jmp.w ArmyJump
PartyDirectionLow:
    iny
    iny
    jmp.w ArmyJump
SkipPartyDirection:
    iny
    iny
    iny
    iny
    rts
ArmyBranchPartyDirectionEnd:
.ENDS

; Inactive enemy leader skips both destinations.
.BANK 3 SLOT 0
.ORG $5BE3
.SECTION "ArmyBranchEnemyDirection" FORCE
ArmyBranchEnemyDirection:
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs SkipEnemyDirection
    ldx.w wArmyEnemyUnit
    lda.w $0000,x
    bit.b #$E0
    bne SkipEnemyDirection
    lda.w $000F,x
    cmp.b #$80
    bcc EnemyDirectionLow
    jmp.w ArmyJump
EnemyDirectionLow:
    iny
    iny
    jmp.w ArmyJump
SkipEnemyDirection:
    iny
    iny
    iny
    iny
    rts
ArmyBranchEnemyDirectionEnd:
.ENDS

; OR the next byte into an indexed script register.
.BANK 3 SLOT 0
.ORG $5C08
.SECTION "ArmySetRegisterBits" FORCE
ArmySetRegisterBits:
    tax
    iny
    lda.w wArmyRegisters,x
    ora [armyScript],y
    sta.w wArmyRegisters,x
    iny
    rts
ArmySetRegisterBitsEnd:
.ENDS

; Clear bits through a direct-page copy.
.BANK 3 SLOT 0
.ORG $5C14
.SECTION "ArmyClearRegisterBits" FORCE
ArmyClearRegisterBits:
    tax
    lda.w wArmyRegisters,x
    sta.b armyTemp
    iny
    lda [armyScript],y
    trb.b armyTemp
    lda.b armyTemp
    sta.w wArmyRegisters,x
    iny
    rts
ArmyClearRegisterBitsEnd:
.ENDS

; Register and immediate equality test.
.BANK 3 SLOT 0
.ORG $5C26
.SECTION "ArmyIfRegisterEquals" FORCE
ArmyIfRegisterEquals:
    tax
    iny
    lda.w wArmyRegisters,x
    cmp [armyScript],y
    bne SkipRegisterEquals
    iny
    jmp.w ArmyJump
SkipRegisterEquals:
    iny
    iny
    iny
    rts
ArmyIfRegisterEqualsEnd:
.ENDS

; All mask bits must be set.
.BANK 3 SLOT 0
.ORG $5C37
.SECTION "ArmyIfRegisterContains" FORCE
ArmyIfRegisterContains:
    tax
    iny
    lda.w wArmyRegisters,x
    and [armyScript],y
    cmp [armyScript],y
    bne SkipRegisterContains
    iny
    jmp.w ArmyJump
SkipRegisterContains:
    iny
    iny
    iny
    rts
ArmyIfRegisterContainsEnd:
.ENDS

; Range then exclusive threshold.
.BANK 3 SLOT 0
.ORG $5C4A
.SECTION "ArmyIfRollBelow" FORCE
ArmyIfRollBelow:
    sta.b armyScale
    stz.b $64
    jsr.w RollArmyScale
    iny
    lda.b armyScale
    cmp [armyScript],y
    bcs SkipArmyRoll
    iny
    jmp.w ArmyJump
SkipArmyRoll:
    iny
    iny
    iny
    rts
ArmyIfRollBelowEnd:
.ENDS

; Compare the active party order.
.BANK 3 SLOT 0
.ORG $5C60
.SECTION "ArmyIfPartyOrder" FORCE
ArmyIfPartyOrder:
    cmp.w wArmyPartyOrder
    bne SkipPartyOrder
    iny
    jmp.w ArmyJump
SkipPartyOrder:
    iny
    iny
    iny
    rts
ArmyIfPartyOrderEnd:
.ENDS

; Compare the active enemy order.
.BANK 3 SLOT 0
.ORG $5C6D
.SECTION "ArmyIfEnemyOrder" FORCE
ArmyIfEnemyOrder:
    cmp.w wArmyEnemyOrder
    bne SkipEnemyOrder
    iny
    jmp.w ArmyJump
SkipEnemyOrder:
    iny
    iny
    iny
    rts
ArmyIfEnemyOrderEnd:
.ENDS

; Test low bit of the party order status.
.BANK 3 SLOT 0
.ORG $5C7A
.SECTION "ArmyIfPartyOrderFlag" FORCE
ArmyIfPartyOrderFlag:
    lda.w $6CE2
    bit.b #$01
    beq SkipPartyOrderFlag
    jmp.w ArmyJump
SkipPartyOrderFlag:
    iny
    iny
    rts
ArmyIfPartyOrderFlagEnd:
.ENDS

; Test low bit of the enemy order status.
.BANK 3 SLOT 0
.ORG $5C87
.SECTION "ArmyIfEnemyOrderFlag" FORCE
ArmyIfEnemyOrderFlag:
    lda.w $6CE6
    bit.b #$01
    beq SkipEnemyOrderFlag
    jmp.w ArmyJump
SkipEnemyOrderFlag:
    iny
    iny
    rts
ArmyIfEnemyOrderFlagEnd:
.ENDS

; Search all eight order slots for a match.
.BANK 3 SLOT 0
.ORG $5C94
.SECTION "ArmyIfPartyHasOrder" FORCE
ArmyIfPartyHasOrder:
    sta.b armyTemp
    lda.b #$08
    sta.b armyCounter
    ldx.w #$0000
ScanPartyOrders:
    lda.w wArmyPartyOrders,x
    cmp.b armyTemp
    beq FoundPartyOrder
    inx
    dec.b armyCounter
    bne ScanPartyOrders
    bra MissedPartyOrder
FoundPartyOrder:
    iny
    jmp.w ArmyJump
MissedPartyOrder:
    iny
    iny
    iny
    rts
ArmyIfPartyHasOrderEnd:
.ENDS

; Search enemy order slots.
.BANK 3 SLOT 0
.ORG $5CB3
.SECTION "ArmyIfEnemyHasOrder" FORCE
ArmyIfEnemyHasOrder:
    sta.b armyTemp
    lda.b #$08
    sta.b armyCounter
    ldx.w #$0000
ScanEnemyOrders:
    lda.w wArmyEnemyOrders,x
    cmp.b armyTemp
    beq FoundEnemyOrder
    inx
    dec.b armyCounter
    bne ScanEnemyOrders
    bra MissedEnemyOrder
FoundEnemyOrder:
    iny
    jmp.w ArmyJump
MissedEnemyOrder:
    iny
    iny
    iny
    rts
ArmyIfEnemyHasOrderEnd:
.ENDS

; Register index followed by literal.
.BANK 3 SLOT 0
.ORG $5CD2
.SECTION "ArmyWriteRegister" FORCE
ArmyWriteRegister:
    tax
    iny
    lda [armyScript],y
    sta.w wArmyRegisters,x
    iny
    rts
ArmyWriteRegisterEnd:
.ENDS

; Compare after 6565 maps the order in leader context.
.BANK 3 SLOT 0
.ORG $5CDB
.SECTION "ArmyIfPartyMappedOrder" FORCE
ArmyIfPartyMappedOrder:
    sta.b armyTemp
    ldx.w #$6F03
    lda.w wArmyPartyOrder
    sta.b armyCounter
    jsr.w FindArmyOrder
    lda.b armyCounter
    cmp.b armyTemp
    bne SkipPartyMapped
    iny
    jmp.w ArmyJump
SkipPartyMapped:
    iny
    iny
    iny
    rts
ArmyIfPartyMappedOrderEnd:
.ENDS

; Enemy leader context for the same lookup.
.BANK 3 SLOT 0
.ORG $5CF6
.SECTION "ArmyIfEnemyMappedOrder" FORCE
ArmyIfEnemyMappedOrder:
    sta.b armyTemp
    ldx.w #$7C58
    lda.w wArmyEnemyOrder
    sta.b armyCounter
    jsr.w FindArmyOrder
    lda.b armyCounter
    cmp.b armyTemp
    bne SkipEnemyMapped
    iny
    jmp.w ArmyJump
SkipEnemyMapped:
    iny
    iny
    iny
    rts
ArmyIfEnemyMappedOrderEnd:
.ENDS

; Compare low byte of metric with immediate.
.BANK 3 SLOT 0
.ORG $5D11
.SECTION "ArmyIfMetricBelow" FORCE
ArmyIfMetricBelow:
    phy
    jsr.w EvaluateArmyMetric
    ply
    iny
    lda.b armyValue
    cmp [armyScript],y
    bcs SkipBelowMetric
    iny
    jmp.w ArmyJump
SkipBelowMetric:
    iny
    iny
    iny
    rts
ArmyIfMetricBelowEnd:
.ENDS

; Branch on carry after metric comparison.
.BANK 3 SLOT 0
.ORG $5D25
.SECTION "ArmyIfMetricAtLeast" FORCE
ArmyIfMetricAtLeast:
    phy
    jsr.w EvaluateArmyMetric
    ply
    iny
    lda.b armyValue
    cmp [armyScript],y
    bcc SkipMinimumMetric
    iny
    jmp.w ArmyJump
SkipMinimumMetric:
    iny
    iny
    iny
    rts
ArmyIfMetricAtLeastEnd:
.ENDS

; Exact low-byte comparison.
.BANK 3 SLOT 0
.ORG $5D39
.SECTION "ArmyIfMetricEqual" FORCE
ArmyIfMetricEqual:
    phy
    jsr.w EvaluateArmyMetric
    ply
    iny
    lda.b armyValue
    cmp [armyScript],y
    bne SkipEqualMetric
    iny
    jmp.w ArmyJump
SkipEqualMetric:
    iny
    iny
    iny
    rts
ArmyIfMetricEqualEnd:
.ENDS

; Selector chooses leader and field. FF uses unit pointer
; at +04 and reads its byte 16 instead.
.BANK 3 SLOT 0
.ORG $5D4D
.SECTION "ArmyReadLeaderField" FORCE
ArmyReadLeaderField:
    asl a
    tax
    lda.l ArmyLeaderFields+1,x
    sta.b armyTemp
    stz.b armyParam
    lda.l ArmyLeaderFields,x
    bne PickEnemyRecord
    ldx.w #$6F03
    bra TestLeaderOffset
PickEnemyRecord:
    ldx.w #$7C58
TestLeaderOffset:
    lda.b armyTemp
    cmp.b #$FF
    bcc ReadLeaderOffset
    rep #$20
    lda.w $0004,x
    tax
    sep #$20
    lda.w $0016,x
    bra StoreLeaderField
ReadLeaderOffset:
    rep #$20
    txa
    clc
    adc.b armyTemp
    tax
    sep #$20
    lda.w $0000,x
StoreLeaderField:
    pha
    iny
    lda.b #$00
    xba
    lda [armyScript],y
    tax
    pla
    sta.w wArmyRegisters,x
    iny
    rts
ArmyReadLeaderFieldEnd:
.ENDS

; Push Y and script word. Restore both after nested FF,
; then advance over the call operand.
.BANK 3 SLOT 0
.ORG $5DAA
.SECTION "ArmyCall" FORCE
ArmyCall:
    phy
    rep #$20
    lda.b armyScript
    pha
    lda [armyScript],y
    sta.b armyScript
    ldy.w #$0000
    sep #$20
    jsr.w InterpretArmyScript
    rep #$20
    pla
    sta.b armyScript
    sep #$20
    ply
    iny
    iny
    rts
ArmyCallEnd:
.ENDS

; Selector dispatch followed by destination register.
.BANK 3 SLOT 0
.ORG $5DC7
.SECTION "ArmyReadProperty" FORCE
ArmyReadProperty:
    asl a
    tax
    phy
    jsr (ArmyPropertyHandlers,x)
    ply
    iny
    lda.b #$00
    xba
    lda [armyScript],y
    tax
    lda.b armyTemp
    sta.w wArmyRegisters,x
    iny
    rts
ArmyReadPropertyEnd:
.ENDS

; Return party group count in 2C.
.BANK 3 SLOT 0
.ORG $5DE6
.SECTION "ArmyPartyGroupCount" FORCE
ArmyPartyGroupCount:
    lda.w wArmyPartyGroups
    sta.b armyTemp
    rts
ArmyPartyGroupCountEnd:
.ENDS

; Return enemy group count.
.BANK 3 SLOT 0
.ORG $5DEC
.SECTION "ArmyEnemyGroupCount" FORCE
ArmyEnemyGroupCount:
    lda.w wArmyEnemyGroups
    sta.b armyTemp
    rts
ArmyEnemyGroupCountEnd:
.ENDS

; Selector 1E for group one or zero when absent.
.BANK 3 SLOT 0
.ORG $5DF2
.SECTION "ArmySecondEnemyAverage" FORCE
ArmySecondEnemyAverage:
    stz.b armyTemp
    lda.w wArmyEnemyGroups
    cmp.b #$02
    bcc EndSecondEnemyAverage
    ldy.w #$0013
    lda.b #$01
    sta.b armyTemp
    lda.b #$1E
    sta.b armyMetric
    stz.b $33
    jsr.w SumEnemyTroopMetric
    ldx.b armyTotal
    stx.b $70
    lda.b armyValue
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    ldx.b $74
    stx.b armyTemp
EndSecondEnemyAverage:
    rts
ArmySecondEnemyAverageEnd:
.ENDS

; Read current party order.
.BANK 3 SLOT 0
.ORG $5E1B
.SECTION "ArmyCurrentPartyOrder" FORCE
ArmyCurrentPartyOrder:
    lda.w wArmyPartyOrder
    sta.b armyTemp
    rts
ArmyCurrentPartyOrderEnd:
.ENDS

; Read enemy leader field 01.
.BANK 3 SLOT 0
.ORG $5E21
.SECTION "ArmyEnemyLeaderByte" FORCE
ArmyEnemyLeaderByte:
    lda.w $7C59
    sta.b armyTemp
    rts
ArmyEnemyLeaderByteEnd:
.ENDS

; Write two bytes into the persistent script display pair.
.BANK 3 SLOT 0
.ORG $5E27
.SECTION "ArmySetMessagePair" FORCE
ArmySetMessagePair:
    sta.w $0080
    iny
    lda [armyScript],y
    sta.w $0081
    iny
    rts
ArmySetMessagePairEnd:
.ENDS

; Refresh and remember the displayed pair.
.BANK 3 SLOT 0
.ORG $5E32
.SECTION "ArmyRefreshMessage" FORCE
ArmyRefreshMessage:
    phy
    ldx.w #$B278
    jsr.w RunArmyPanel
    ldx.w $0080
    stx.w $0082
    ply
    rts
ArmyRefreshMessageEnd:
.ENDS

; Compare saved register against current party order.
.BANK 3 SLOT 0
.ORG $5E41
.SECTION "ArmyIfOrderChanged" FORCE
ArmyIfOrderChanged:
    tax
    lda.w wArmyRegisters,x
    cmp.w wArmyPartyOrder
    beq SkipOrderChanged
    iny
    jmp.w ArmyJump
SkipOrderChanged:
    iny
    iny
    iny
    rts
ArmyIfOrderChangedEnd:
.ENDS

; Require active unit and nonnegative byte 0E before byte 0D.
.BANK 3 SLOT 0
.ORG $5E52
.SECTION "ArmyIfPartyLeaderAtLeast" FORCE
ArmyIfPartyLeaderAtLeast:
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs SkipPartyLeaderMinimum
    ldx.w wArmyPartyUnit
    lda.w $0000,x
    bit.b #$E0
    bne SkipPartyLeaderMinimum
    lda.w $000E,x
    asl a
    bcs SkipPartyLeaderMinimum
    lda.w $000D,x
    cmp [armyScript],y
    bcc SkipPartyLeaderMinimum
    iny
    jmp.w ArmyJump
SkipPartyLeaderMinimum:
    iny
    iny
    iny
    rts
ArmyIfPartyLeaderAtLeastEnd:
.ENDS

; Same gate on enemy unit.
.BANK 3 SLOT 0
.ORG $5E78
.SECTION "ArmyIfEnemyLeaderAtLeast" FORCE
ArmyIfEnemyLeaderAtLeast:
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs SkipEnemyLeaderMinimum
    ldx.w wArmyEnemyUnit
    lda.w $0000,x
    bit.b #$E0
    bne SkipEnemyLeaderMinimum
    lda.w $000E,x
    asl a
    bcs SkipEnemyLeaderMinimum
    lda.w $000D,x
    cmp [armyScript],y
    bcc SkipEnemyLeaderMinimum
    iny
    jmp.w ArmyJump
SkipEnemyLeaderMinimum:
    iny
    iny
    iny
    rts
ArmyIfEnemyLeaderAtLeastEnd:
.ENDS

; FF sentinel in party leader record.
.BANK 3 SLOT 0
.ORG $5E9E
.SECTION "ArmyIfNoPartyLeader" FORCE
ArmyIfNoPartyLeader:
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcc PartyLeaderPresent
    jmp.w ArmyJump
PartyLeaderPresent:
    iny
    iny
    rts
ArmyIfNoPartyLeaderEnd:
.ENDS

; Check bit 40 through enemy unit pointer.
.BANK 3 SLOT 0
.ORG $5EAB
.SECTION "ArmyIfEnemyUnitFlag" FORCE
ArmyIfEnemyUnitFlag:
    ldx.w wArmyEnemyUnit
    lda.w $0000,x
    bit.b #$40
    beq SkipEnemyUnitFlag
    jmp.w ArmyJump
SkipEnemyUnitFlag:
    iny
    iny
    rts
ArmyIfEnemyUnitFlagEnd:
.ENDS
