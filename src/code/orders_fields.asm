; Walk 2C groups from Y. X is the even operation selector.
; Store the active member offset in 5E.
.BANK 3 SLOT 0
.ORG $B334
.SECTION "ApplyPartyOperation" FORCE
ApplyPartyOperation:
    stx.b armyOrderEffect
ApplyPartyOperationLoop02:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
    beq ApplyPartyOperationAt47
ApplyPartyOperationLoop0A:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq ApplyPartyOperationAt41
    rep #$20
    lda.w wArmyPartyListStart,x
    tax
    sep #$20
ApplyPartyOperationLoop20:
    phx
    lda.w wArmyPartyRoster,x
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne ApplyPartyOperationAt3B
    dec.b $30
    bit.b #$60
    bne ApplyPartyOperationAt3B
    stx.b armyOrderTroop
    ldx.b armyOrderEffect
    jsr (PartyOrderOperations,x)
ApplyPartyOperationAt3B:
    plx
    inx
    lda.b $30
    bne ApplyPartyOperationLoop20
ApplyPartyOperationAt41:
    ply
    iny
    dec.b $2E
    bne ApplyPartyOperationLoop0A
ApplyPartyOperationAt47:
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne ApplyPartyOperationLoop02
    rts
ApplyPartyOperationEnd:
.ENDS

; Iterate opposing groups, squads, then active members.
.BANK 3 SLOT 0
.ORG $B384
.SECTION "ApplyEnemyOperation" FORCE
ApplyEnemyOperation:
    stx.b armyOrderEffect
ApplyEnemyOperationLoop02:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
    beq ApplyEnemyOperationAt47
ApplyEnemyOperationLoop0A:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq ApplyEnemyOperationAt41
    rep #$20
    lda.w wArmyEnemyListStart,x
    tax
    sep #$20
ApplyEnemyOperationLoop20:
    phx
    lda.w wArmyEnemyRoster,x
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne ApplyEnemyOperationAt3B
    dec.b $30
    bit.b #$60
    bne ApplyEnemyOperationAt3B
    stx.b armyOrderTroop
    ldx.b armyOrderEffect
    jsr (EnemyOrderOperations,x)
ApplyEnemyOperationAt3B:
    plx
    inx
    lda.b $30
    bne ApplyEnemyOperationLoop20
ApplyEnemyOperationAt41:
    ply
    iny
    dec.b $2E
    bne ApplyEnemyOperationLoop0A
ApplyEnemyOperationAt47:
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne ApplyEnemyOperationLoop02
    rts
ApplyEnemyOperationEnd:
.ENDS

; Subtract 32 from the selected troop's attack with a floor at zero.
.BANK 3 SLOT 0
.ORG $B3F0
.SECTION "LowerPartyAttack" FORCE
LowerPartyAttack:
    ldx.b armyOrderTroop
    lda.w wArmyPartyAttack,x
    sec
    sbc.b $32
    bcs LowerPartyAttackAt0C
    lda.b #$00
LowerPartyAttackAt0C:
    sta.w wArmyPartyAttack,x
    rts
LowerPartyAttackEnd:
.ENDS

; Apply the opposing attack penalty.
.BANK 3 SLOT 0
.ORG $B400
.SECTION "LowerEnemyAttack" FORCE
LowerEnemyAttack:
    ldx.b armyOrderTroop
    lda.w wArmyEnemyAttack,x
    sec
    sbc.b $32
    bcs LowerEnemyAttackAt0C
    lda.b #$00
LowerEnemyAttackAt0C:
    sta.w wArmyEnemyAttack,x
    rts
LowerEnemyAttackEnd:
.ENDS

; Set the full behavior byte from 2D.
.BANK 3 SLOT 0
.ORG $B410
.SECTION "SetPartyBehavior" FORCE
SetPartyBehavior:
    ldx.b armyOrderTroop
    lda.b $2D
    sta.w wArmyPartyBehavior,x
    rts
SetPartyBehaviorEnd:
.ENDS

; Set the enemy behavior byte.
.BANK 3 SLOT 0
.ORG $B418
.SECTION "SetEnemyBehavior" FORCE
SetEnemyBehavior:
    ldx.b armyOrderTroop
    lda.b $2D
    sta.w wArmyEnemyBehavior,x
    rts
SetEnemyBehaviorEnd:
.ENDS

; Clear the mask at 37 in the selected party behavior.
.BANK 3 SLOT 0
.ORG $B420
.SECTION "ClearPartyBehavior" FORCE
ClearPartyBehavior:
    ldx.b armyOrderTroop
    lda.w wArmyPartyBehavior,x
    sta.b $39
    lda.b $37
    trb.b $39
    lda.b $39
    sta.w wArmyPartyBehavior,x
    rts
ClearPartyBehaviorEnd:
.ENDS

; Clear the corresponding enemy mask.
.BANK 3 SLOT 0
.ORG $B431
.SECTION "ClearEnemyBehavior" FORCE
ClearEnemyBehavior:
    ldx.b armyOrderTroop
    lda.w wArmyEnemyBehavior,x
    sta.b $39
    lda.b $37
    trb.b $39
    lda.b $39
    sta.w wArmyEnemyBehavior,x
    rts
ClearEnemyBehaviorEnd:
.ENDS

; Count all visited troops and the subset of type 00 or 0F.
.BANK 3 SLOT 0
.ORG $B442
.SECTION "CountPartySpecialTypes" FORCE
CountPartySpecialTypes:
    ldx.b armyOrderTroop
    inc.b $32
    lda.w $6F37,x
    cmp.b #$00
    beq CountPartySpecialTypesAt0F
    cmp.b #$0F
    bne CountPartySpecialTypesAt11
CountPartySpecialTypesAt0F:
    inc.b $33
CountPartySpecialTypesAt11:
    rts
CountPartySpecialTypesEnd:
.ENDS

; Use opposing type IDs 0C or 12.
.BANK 3 SLOT 0
.ORG $B454
.SECTION "CountEnemySpecialTypes" FORCE
CountEnemySpecialTypes:
    ldx.b armyOrderTroop
    inc.b $32
    lda.w $75C7,x
    cmp.b #$0C
    beq CountEnemySpecialTypesAt0F
    cmp.b #$12
    bne CountEnemySpecialTypesAt11
CountEnemySpecialTypesAt0F:
    inc.b $33
CountEnemySpecialTypesAt11:
    rts
CountEnemySpecialTypesEnd:
.ENDS

; Set Y magnitude and direction in fields 27 and 26.
.BANK 3 SLOT 0
.ORG $B466
.SECTION "SetPartyVerticalStep" FORCE
SetPartyVerticalStep:
    ldx.b armyOrderTroop
    lda.b $32
    sta.w wArmyPartyMoveY,x
    lda.b $33
    sta.w wArmyPartyMoveDown,x
    rts
SetPartyVerticalStepEnd:
.ENDS

; Set opposing Y movement from 32 and 33.
.BANK 3 SLOT 0
.ORG $B473
.SECTION "SetEnemyVerticalStep" FORCE
SetEnemyVerticalStep:
    ldx.b armyOrderTroop
    lda.b $32
    sta.w wArmyEnemyMoveY,x
    lda.b $33
    sta.w wArmyEnemyMoveDown,x
    rts
SetEnemyVerticalStepEnd:
.ENDS

; Add nonnegative X to 98. Count negative values as zero.
.BANK 3 SLOT 0
.ORG $B480
.SECTION "SumPartyPosition" FORCE
SumPartyPosition:
    ldx.b armyOrderTroop
    inc.b armyPositionCount
    rep #$20
    lda.w wArmyPartyTroopX,x
    bit.w #$8000
    beq SumPartyPositionAt11
    lda.w #$0000
SumPartyPositionAt11:
    clc
    adc.b armyMeanX
    sta.b armyMeanX
    sep #$20
    rts
SumPartyPositionEnd:
.ENDS

; Accumulate the opposing positions.
.BANK 3 SLOT 0
.ORG $B499
.SECTION "SumEnemyPosition" FORCE
SumEnemyPosition:
    ldx.b armyOrderTroop
    inc.b armyPositionCount
    rep #$20
    lda.w wArmyEnemyTroopX,x
    bit.w #$8000
    beq SumEnemyPositionAt11
    lda.w #$0000
SumEnemyPositionAt11:
    clc
    adc.b armyMeanX
    sta.b armyMeanX
    sep #$20
    rts
SumEnemyPositionEnd:
.ENDS

; Restore base attack. Add resolve and use the adjacent
; maximum only on byte carry.
.BANK 3 SLOT 0
.ORG $B4B2
.SECTION "RecoverPartyOrder" FORCE
RecoverPartyOrder:
    ldx.b armyOrderTroop
    lda.w wArmyPartyBaseAttack,x
    sta.w wArmyPartyAttack,x
    lda.w wArmyPartyResolve,x
    clc
    adc.b $32
    sta.w wArmyPartyResolve,x
    bcc RecoverPartyOrderAt19
    lda.w wArmyPartyMaxResolve,x
    sta.w wArmyPartyResolve,x
RecoverPartyOrderAt19:
    rts
RecoverPartyOrderEnd:
.ENDS

; Restore enemy attack and resolve with the same carry test.
.BANK 3 SLOT 0
.ORG $B4CC
.SECTION "RecoverEnemyOrder" FORCE
RecoverEnemyOrder:
    ldx.b armyOrderTroop
    lda.w wArmyEnemyBaseAttack,x
    sta.w wArmyEnemyAttack,x
    lda.w wArmyEnemyResolve,x
    clc
    adc.b $32
    sta.w wArmyEnemyResolve,x
    bcc RecoverEnemyOrderAt19
    lda.w wArmyEnemyMaxResolve,x
    sta.w wArmyEnemyResolve,x
RecoverEnemyOrderAt19:
    rts
RecoverEnemyOrderEnd:
.ENDS

; Select operation zero.
.BANK 3 SLOT 0
.ORG $B4E6
.SECTION "AssignPartyBehavior" FORCE
AssignPartyBehavior:
    ldx.w #$0000
    jsr.w ApplyPartyOperation
    rts
AssignPartyBehaviorEnd:
.ENDS

; Select opposing operation zero.
.BANK 3 SLOT 0
.ORG $B4ED
.SECTION "AssignEnemyBehavior" FORCE
AssignEnemyBehavior:
    ldx.w #$0000
    jsr.w ApplyEnemyOperation
    rts
AssignEnemyBehaviorEnd:
.ENDS

; Save counters around operation two.
.BANK 3 SLOT 0
.ORG $B4F4
.SECTION "RemovePartyBehavior" FORCE
RemovePartyBehavior:
    ldx.b $2C
    phx
    ldx.b $2E
    phx
    ldx.b $30
    phx
    ldx.b $36
    stx.b $2C
    ldx.w #$0002
    jsr.w ApplyPartyOperation
    plx
    stx.b $30
    plx
    stx.b $2E
    plx
    stx.b $2C
    rts
RemovePartyBehaviorEnd:
.ENDS

; Clear opposing behavior bits without altering counters.
.BANK 3 SLOT 0
.ORG $B511
.SECTION "RemoveEnemyBehavior" FORCE
RemoveEnemyBehavior:
    ldx.b $2C
    phx
    ldx.b $2E
    phx
    ldx.b $30
    phx
    ldx.b $36
    stx.b $2C
    ldx.w #$0002
    jsr.w ApplyEnemyOperation
    plx
    stx.b $30
    plx
    stx.b $2E
    plx
    stx.b $2C
    rts
RemoveEnemyBehaviorEnd:
.ENDS

; Count matching party types, then scale the fraction.
.BANK 3 SLOT 0
.ORG $B52E
.SECTION "PartySpecialRatio" FORCE
PartySpecialRatio:
    stz.b $32
    stz.b $33
    ldx.w #$0004
    jsr.w ApplyPartyOperation
    bra EnemySpecialRatioAt0A
PartySpecialRatioEnd:
.ENDS

; Compute the enemy fraction using operation four.
.BANK 3 SLOT 0
.ORG $B53A
.SECTION "EnemySpecialRatio" FORCE
EnemySpecialRatio:
    stz.b $32
    stz.b $33
    ldx.w #$0004
    jsr.w ApplyEnemyOperation
EnemySpecialRatioAt0A:
    lda.b $33
    sta.b armyScale
    lda.b $32
    jsr.w ScaleArmyQuotient
    sta.b $2E
    rts
EnemySpecialRatioEnd:
.ENDS

; Use operation six for one group.
.BANK 3 SLOT 0
.ORG $B550
.SECTION "SetPartyGroupY" FORCE
SetPartyGroupY:
    ldx.b $2C
    phx
    lda.b #$01
    sta.b $2C
    ldx.w #$0006
    jsr.w ApplyPartyOperation
    plx
    stx.b $2C
    rts
SetPartyGroupYEnd:
.ENDS

; Use opposing operation six.
.BANK 3 SLOT 0
.ORG $B561
.SECTION "SetEnemyGroupY" FORCE
SetEnemyGroupY:
    ldx.b $2C
    phx
    lda.b #$01
    sta.b $2C
    ldx.w #$0006
    jsr.w ApplyEnemyOperation
    plx
    stx.b $2C
    rts
SetEnemyGroupYEnd:
.ENDS

; Accumulate X via operation eight, then divide by eligible count.
; An out-of-range quotient negates the sum.
.BANK 3 SLOT 0
.ORG $B572
.SECTION "PartyGroupCenter" FORCE
PartyGroupCenter:
    phy
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    stz.b armyPositionCount
    ldx.w #$0000
    stx.b armyMeanX
    ldx.b $2C
    phx
    ldx.b $2E
    phx
    lda.b #$01
    sta.b $2C
    ldx.w #$0008
    jsr.w ApplyPartyOperation
    plx
    stx.b $2E
    plx
    stx.b $2C
PartyGroupCenterLoop29:
    ldx.b armyMeanX
    stx.b armyDividend
    lda.b armyPositionCount
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    rep #$20
    lda.b armyQuotient
    bit.w #$FE00
    beq PartyGroupCenterAt43
    lda.w #$0000
    sec
    sbc.b armyMeanX
PartyGroupCenterAt43:
    sta.b armyMeanX
    sep #$20
    ply
    rts
PartyGroupCenterEnd:
.ENDS

; Use the same division after summing enemy positions.
.BANK 3 SLOT 0
.ORG $B5BB
.SECTION "EnemyGroupCenter" FORCE
EnemyGroupCenter:
    phy
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
    stz.b armyPositionCount
    ldx.w #$0000
    stx.b armyMeanX
    ldx.b $2C
    phx
    ldx.b $2E
    phx
    lda.b #$01
    sta.b $2C
    ldx.w #$0008
    jsr.w ApplyEnemyOperation
    plx
    stx.b $2E
    plx
    stx.b $2C
    bra PartyGroupCenterLoop29
EnemyGroupCenterEnd:
.ENDS

; Copy the next byte to the active field at offset 2C for
; each eligible party member.
.BANK 3 SLOT 0
.ORG $B5E6
.SECTION "RestorePartyAttribute" FORCE
RestorePartyAttribute:
    ldx.w #$0000
    lda.w wArmyPartyCount
    sta.b $2E
RestorePartyAttributeLoop08:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne RestorePartyAttributeAt26
    dec.b $2E
    bit.b #$60
    bne RestorePartyAttributeAt26
    phx
    rep #$20
    txa
    clc
    adc.b $2C
    tax
    sep #$20
    lda.w wArmyPartyBehavior,x
    sta.w wArmyPartyTroop,x
    plx
RestorePartyAttributeAt26:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2E
    bne RestorePartyAttributeLoop08
    rts
RestorePartyAttributeEnd:
.ENDS

; Restore the opposing field from its adjacent base.
.BANK 3 SLOT 0
.ORG $B616
.SECTION "RestoreEnemyAttribute" FORCE
RestoreEnemyAttribute:
    ldx.w #$0000
    lda.w wArmyEnemyCount
    sta.b $2E
RestoreEnemyAttributeLoop08:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne RestoreEnemyAttributeAt26
    dec.b $2E
    bit.b #$60
    bne RestoreEnemyAttributeAt26
    phx
    rep #$20
    txa
    clc
    adc.b $2C
    tax
    sep #$20
    lda.w wArmyEnemyBehavior,x
    sta.w wArmyEnemyTroop,x
    plx
RestoreEnemyAttributeAt26:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $2E
    bne RestoreEnemyAttributeLoop08
    rts
RestoreEnemyAttributeEnd:
.ENDS

; Issue the first active party order after a frame boundary.
.BANK 3 SLOT 0
.ORG $B646
.SECTION "RestoreFirstPartyOrder" FORCE
RestoreFirstPartyOrder:
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.w wArmyPartyOrders
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    stx.w wArmyOrderOffset
    sep #$20
    jsr.w IssuePartyOrder
    rts
RestoreFirstPartyOrderEnd:
.ENDS

; Apply the first enemy order through its setup vector.
.BANK 3 SLOT 0
.ORG $B660
.SECTION "RestoreFirstEnemyOrder" FORCE
RestoreFirstEnemyOrder:
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.w wArmyEnemyOrders
    sta.w wArmyOrder
    rep #$20
    asl a
    asl a
    tax
    stx.w wArmyOrderOffset
    sep #$20
    jsr (ArmyOrderStarts+2,x)
    rts
RestoreFirstEnemyOrderEnd:
.ENDS
