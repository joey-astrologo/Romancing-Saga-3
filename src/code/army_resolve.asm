; Subtract pending damage. Push survivors right by at most 16
; and count qualifying displacements. Clear both pending words.
.BANK 3 SLOT 0
.ORG $5221
.SECTION "ApplyPartyDamage" FORCE
ApplyPartyDamage:
    ldx.w #$0000
    lda.w wArmyPartyCount
    sta.b $2C
ApplyPartyDamageLoop08:
    lda.w wArmyPartyTroop,x
    sta.b $2E
    bit.b #$80
    bne ApplyPartyDamageAt75
    dec.b $2C
    bit.b #$60
    bne ApplyPartyDamageAt75
    lda.b #$00
    xba
    lda.w wArmyPartyStrength,x
    rep #$20
    sta.b $30
    sec
    sbc.w wArmyPartyDamage,x
    sep #$20
    beq ApplyPartyDamageAt2B
    bcs ApplyPartyDamageAt32
ApplyPartyDamageAt2B:
    sep #$20
    jsr.w DefeatPartyTroop
    bra ApplyPartyDamageAt75
ApplyPartyDamageAt32:
    sta.w wArmyPartyStrength,x
    rep #$20
    lda.w wArmyPartyPush,x
    beq ApplyPartyDamageAt75
    clc
    adc.w #$0002
    cmp.w #$0010
    bcc ApplyPartyDamageAt48
    lda.w #$0010
ApplyPartyDamageAt48:
    sta.b $30
    lda.w wArmyPartyTroopX,x
    clc
    adc.b $30
    sta.w wArmyPartyTroopX,x
    bit.w #$8000
    bne ApplyPartyDamageAt5D
    cmp.w wArmyPartyLimit
    bcs ApplyPartyDamageAt2B
ApplyPartyDamageAt5D:
    sep #$20
    lda.w wArmyPartySquad,x
    jsr.w FindPartyArmyGroup
    bne ApplyPartyDamageAt75
    inc.w $6CF2
    rep #$20
    lda.w $6CF3
    clc
    adc.b $30
    sta.w $6CF3
ApplyPartyDamageAt75:
    rep #$20
    stz.w wArmyPartyPush,x
    stz.w wArmyPartyDamage,x
    txa
    clc
    adc.w #$002A
    tax
    sep #$20
    lda.b $2C
    beq ApplyPartyDamageAt8C
    jmp.w ApplyPartyDamageLoop08
ApplyPartyDamageAt8C:
    rts
ApplyPartyDamageEnd:
.ENDS

; Push left. Crossing the enemy boundary also retires a troop.
.BANK 3 SLOT 0
.ORG $52AE
.SECTION "ApplyEnemyDamage" FORCE
ApplyEnemyDamage:
    ldx.w #$0000
    lda.w wArmyEnemyCount
    sta.b $2C
ApplyEnemyDamageLoop08:
    lda.w wArmyEnemyTroop,x
    sta.b $2E
    bit.b #$80
    bne ApplyEnemyDamageAt70
    dec.b $2C
    bit.b #$60
    bne ApplyEnemyDamageAt70
    lda.b #$00
    xba
    lda.w wArmyEnemyStrength,x
    rep #$20
    sta.b $30
    sec
    sbc.w wArmyEnemyDamage,x
    sep #$20
    beq ApplyEnemyDamageAt2B
    bcs ApplyEnemyDamageAt32
ApplyEnemyDamageAt2B:
    sep #$20
    jsr.w DefeatEnemyTroop
    bra ApplyEnemyDamageAt70
ApplyEnemyDamageAt32:
    sta.w wArmyEnemyStrength,x
    rep #$20
    lda.w wArmyEnemyPush,x
    beq ApplyEnemyDamageAt70
    clc
    adc.w #$0002
    cmp.w #$0010
    bcc ApplyEnemyDamageAt48
    lda.w #$0010
ApplyEnemyDamageAt48:
    sta.b $30
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b $30
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBoundary
    bne ApplyEnemyDamageAt2B
    sep #$20
    lda.w wArmyEnemySquad,x
    jsr.w FindEnemyArmyGroup
    bne ApplyEnemyDamageAt70
    inc.w $7C51
    rep #$20
    lda.w $7C52
    clc
    adc.b $30
    sta.w $7C52
ApplyEnemyDamageAt70:
    rep #$20
    stz.w wArmyEnemyPush,x
    stz.w wArmyEnemyDamage,x
    txa
    clc
    adc.w #$002A
    tax
    sep #$20
    lda.b $2C
    bne ApplyEnemyDamageLoop08
    rts
ApplyEnemyDamageEnd:
.ENDS

; Apply damage then call the current movement handler unless
; ready. Track the leader separately for 2C or the high readiness bit.
.BANK 3 SLOT 0
.ORG $5333
.SECTION "AdvancePartyOrder" FORCE
AdvancePartyOrder:
    jsr.w ApplyPartyDamage
    ldx.w #$FFFF
    stx.b armyLeaderOffset
    lda.w wArmyPartyReady
    bit.b #$01
    bne AdvancePartyOrderAt44
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs AdvancePartyOrderAt31
    lda.w wArmyPartyOrder
    cmp.b #$2C
    beq AdvancePartyOrderAt24
    lda.w wArmyPartyReady
    bit.b #$80
    beq AdvancePartyOrderAt31
AdvancePartyOrderAt24:
    rep #$20
    lda.w wArmyPartyUnit
    sec
    sbc.w #$6F31
    sta.b armyLeaderOffset
    sep #$20
AdvancePartyOrderAt31:
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.w wArmyPartyOrder
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    jsr (ArmyOrderSteps,x)
AdvancePartyOrderAt44:
    ldx.b armyLeaderOffset
    cpx.w #$FFFF
    beq AdvancePartyOrderAt4E
    jsr.w AdvancePartyLeader
AdvancePartyOrderAt4E:
    rts
AdvancePartyOrderEnd:
.ENDS

; Use the party step helper. On crossing the right boundary
; update OAM and invoke the leader exit path.
.BANK 3 SLOT 0
.ORG $5382
.SECTION "AdvancePartyLeader" FORCE
AdvancePartyLeader:
    lda.w wArmyPartyTroop,x
    bit.b #$F0
    bne AdvancePartyLeaderAt2B
    jsr.w RollPartyStep
    sta.b $2E
    stz.b $2F
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.b $2E
    sta.w wArmyPartyTroopX,x
    cmp.w wArmyPartyLimit
    bcc AdvancePartyLeaderAt2B
    sep #$20
    inc.b $32
    lda.w wArmyPartySprite,x
    jsr.w HideArmyObject
    jsr.w RecordPartyRetreat
AdvancePartyLeaderAt2B:
    sep #$20
    rts
AdvancePartyLeaderEnd:
.ENDS

; Resolve opposing movement and isolate the enemy leader.
.BANK 3 SLOT 0
.ORG $53B0
.SECTION "AdvanceEnemyOrder" FORCE
AdvanceEnemyOrder:
    jsr.w ApplyEnemyDamage
    ldx.w #$FFFF
    stx.b armyLeaderOffset
    lda.w wArmyEnemyReady
    bit.b #$01
    bne AdvanceEnemyOrderAt44
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs AdvanceEnemyOrderAt31
    lda.w wArmyEnemyOrder
    cmp.b #$2C
    beq AdvanceEnemyOrderAt24
    lda.w wArmyEnemyReady
    bit.b #$80
    beq AdvanceEnemyOrderAt31
AdvanceEnemyOrderAt24:
    rep #$20
    lda.w wArmyEnemyUnit
    sec
    sbc.w #$75C1
    sta.b armyLeaderOffset
    sep #$20
AdvanceEnemyOrderAt31:
    jsr.w WaitStrategyFrame
    lda.b #$00
    xba
    lda.w wArmyEnemyOrder
    rep #$20
    asl a
    asl a
    tax
    sep #$20
    jsr (ArmyOrderSteps+2,x)
AdvanceEnemyOrderAt44:
    ldx.b armyLeaderOffset
    cpx.w #$FFFF
    beq AdvanceEnemyOrderAt4E
    jsr.w AdvanceEnemyLeader
AdvanceEnemyOrderAt4E:
    rts
AdvanceEnemyOrderEnd:
.ENDS

; Use the opposing step helper and test the left limit.
.BANK 3 SLOT 0
.ORG $53FF
.SECTION "AdvanceEnemyLeader" FORCE
AdvanceEnemyLeader:
    lda.w wArmyEnemyTroop,x
    bit.b #$F0
    bne AdvanceEnemyLeaderAt2B
    jsr.w RollEnemyStep
    sta.b $2E
    stz.b $2F
    rep #$20
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b $2E
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBoundary
    beq AdvanceEnemyLeaderAt2B
    sep #$20
    inc.b $32
    lda.w wArmyEnemySprite,x
    jsr.w HideArmyObject
    jsr.w RecordEnemyRetreat
AdvanceEnemyLeaderAt2B:
    sep #$20
    rts
AdvanceEnemyLeaderEnd:
.ENDS

; Handle a lost leader, group transition or no remaining groups.
; Reload the order and suppress replay of the announcement.
.BANK 3 SLOT 0
.ORG $542D
.SECTION "CheckPartyRegroup" FORCE
CheckPartyRegroup:
    lda.w wArmyPartyGroups
    bne CheckPartyRegroupAt08
    jmp.w CheckPartyRegroupAtF5
CheckPartyRegroupAt08:
    lda.b #$01
    trb.b armyOrderLock
    lda.b #$03
    sta.w $0092
    lda.b #$01
    sta.w $0093
    lda.w wArmyPartyLeader
    cmp.b #$FF
    bcs CheckPartyRegroupAt91
    ldx.w wArmyPartyUnit
    lda.w $0000,x
    bit.b #$A0
    beq CheckPartyRegroupAt91
    bit.b #$20
    beq CheckPartyRegroupAt3E
    lda.b armyOrderLock
    bit.b #$04
    beq CheckPartyRegroupAt36
    lda.b #$00
    jmp.w CheckPartyRegroupAtF5
CheckPartyRegroupAt36:
    ldx.w #$0001
    stx.w $0080
    bra CheckPartyRegroupAt58
CheckPartyRegroupAt3E:
    jsr.w WaitStrategyFrame
    ldx.w $6F12
    stx.w $0080
    lda.b #$9F
    sta.w $0028
    ldx.w #$B273
    jsr.w RunArmyPanel
    ldx.w #$0000
    stx.w $0080
CheckPartyRegroupAt58:
    lda.b #$00
    sta.w $0093
    lda.b #$9F
    sta.w $0028
    ldx.w #$B273
    jsr.w RunArmyPanel
    lda.b #$FF
    sta.w wArmyPartyLeader
    ldx.w #$0000
    jsr.w LoadPartyArmyLeader
    lda.b armyOrderLock
    bit.b #$04
    bne CheckPartyRegroupAtD5
    lda.b #$00
    xba
    lda.w wArmyPartyOrders
    sta.w wArmyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    jsr.w IssuePartyOrder
    bra CheckPartyRegroupAtF3
CheckPartyRegroupAt91:
    lda.b $36
    beq CheckPartyRegroupAtF5
    bit.b #$01
    bne CheckPartyRegroupAtA5
    bit.b #$02
    bne CheckPartyRegroupAtAD
    ldx.w #$0003
    stx.w $0080
    bra CheckPartyRegroupAtB3
CheckPartyRegroupAtA5:
    ldx.w #$0003
    stx.w $0080
    bra CheckPartyRegroupAtB3
CheckPartyRegroupAtAD:
    ldx.w #$0002
    stx.w $0080
CheckPartyRegroupAtB3:
    jsr.w WaitStrategyFrame
    lda.b #$03
    sta.w $0092
    lda.b #$00
    sta.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$01
    trb.b armyOrderLock
    lda.b armyOrderLock
    bit.b #$04
    bne CheckPartyRegroupAtD5
    ldx.w #$B273
    jsr.w RunArmyPanel
CheckPartyRegroupAtD5:
    lda.b #$00
    xba
    lda.w wArmyPartyOrder
    sta.w wArmyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    lda.b #$80
    tsb.b armyMessageMode
    jsr.w IssuePartyOrder
    lda.b #$80
    trb.b armyMessageMode
CheckPartyRegroupAtF3:
    lda.b #$01
CheckPartyRegroupAtF5:
    rts
CheckPartyRegroupEnd:
.ENDS

; Clear an absent enemy leader, restart the script or reapply
; the current order with the silent flag.
.BANK 3 SLOT 0
.ORG $5523
.SECTION "CheckEnemyRegroup" FORCE
CheckEnemyRegroup:
    lda.w wArmyEnemyGroups
    bne CheckEnemyRegroupAt08
    jmp.w CheckEnemyRegroupAt9F
CheckEnemyRegroupAt08:
    lda.b #$01
    tsb.b armyOrderLock
    lda.b #$03
    sta.w $0092
    lda.b #$02
    sta.w $0093
    lda.w wArmyEnemyLeader
    cmp.b #$FF
    bcs CheckEnemyRegroupAt78
    ldx.w wArmyEnemyUnit
    lda.w $0000,x
    bit.b #$A0
    beq CheckEnemyRegroupAt78
    bit.b #$20
    beq CheckEnemyRegroupAt33
    ldx.w #$0001
    stx.w $0080
    bra CheckEnemyRegroupAt4D
CheckEnemyRegroupAt33:
    jsr.w WaitStrategyFrame
    ldx.w $7C67
    stx.w $0080
    lda.b #$30
    sta.w $0028
    ldx.w #$B273
    jsr.w RunArmyPanel
    ldx.w #$0000
    stx.w $0080
CheckEnemyRegroupAt4D:
    lda.b #$00
    sta.w $0093
    lda.b #$30
    sta.w $0028
    ldx.w #$B273
    jsr.w RunArmyPanel
    lda.b #$FF
    sta.w wArmyEnemyLeader
    ldx.w #$0000
    jsr.w LoadEnemyArmyLeader
    lda.b armyOrderLock
    bit.b #$08
    bne CheckEnemyRegroupAt7C
    jsr.w WaitStrategyFrame
    jsr.w StartArmyScript
    lda.b #$00
    bra CheckEnemyRegroupAt9F
CheckEnemyRegroupAt78:
    lda.b $36
    beq CheckEnemyRegroupAt9F
CheckEnemyRegroupAt7C:
    lda.b #$00
    xba
    lda.w wArmyEnemyOrder
    sta.w wArmyOrder
    rep #$20
    stz.w wArmyOrderOffset
    asl a
    asl a
    tax
    sep #$20
    lda.b #$80
    tsb.b armyMessageMode
    jsr (ArmyOrderStarts+2,x)
    lda.b #$80
    trb.b armyMessageMode
    jsr.w WaitStrategyFrame
    lda.b #$01
CheckEnemyRegroupAt9F:
    rts
CheckEnemyRegroupEnd:
.ENDS

; Saturating subtraction of A from field 1E at troop offset X.
.BANK 3 SLOT 0
.ORG $55C3
.SECTION "SpendPartyResolve" FORCE
SpendPartyResolve:
    sta.b $3E
    lda.b $3E
    beq SpendPartyResolveAt12
SpendPartyResolveLoop06:
    lda.w wArmyPartyResolve,x
    beq SpendPartyResolveAt12
    dec.w wArmyPartyResolve,x
    dec.b $3E
    bne SpendPartyResolveLoop06
SpendPartyResolveAt12:
    lda.w wArmyPartyResolve,x
    rts
SpendPartyResolveEnd:
.ENDS

; Increase field 1E up to its adjacent maximum.
.BANK 3 SLOT 0
.ORG $55D9
.SECTION "RecoverPartyResolve" FORCE
RecoverPartyResolve:
    sta.b $3E
    lda.b $3E
    beq RecoverPartyResolveAt15
RecoverPartyResolveLoop06:
    lda.w wArmyPartyResolve,x
    cmp.w wArmyPartyMaxResolve,x
    bcs RecoverPartyResolveAt15
    inc.w wArmyPartyResolve,x
    dec.b $3E
    bne RecoverPartyResolveLoop06
RecoverPartyResolveAt15:
    rts
RecoverPartyResolveEnd:
.ENDS

; Saturating subtraction from enemy field 1E.
.BANK 3 SLOT 0
.ORG $55EF
.SECTION "SpendEnemyResolve" FORCE
SpendEnemyResolve:
    sta.b $3E
    lda.b $3E
    beq SpendEnemyResolveAt12
SpendEnemyResolveLoop06:
    lda.w wArmyEnemyResolve,x
    beq SpendEnemyResolveAt12
    dec.w wArmyEnemyResolve,x
    dec.b $3E
    bne SpendEnemyResolveLoop06
SpendEnemyResolveAt12:
    lda.w wArmyEnemyResolve,x
    rts
SpendEnemyResolveEnd:
.ENDS

; Restore enemy field 1E up to the maximum.
.BANK 3 SLOT 0
.ORG $5605
.SECTION "RecoverEnemyResolve" FORCE
RecoverEnemyResolve:
    sta.b $3E
    lda.b $3E
    beq RecoverEnemyResolveAt15
RecoverEnemyResolveLoop06:
    lda.w wArmyEnemyResolve,x
    cmp.w wArmyEnemyMaxResolve,x
    bcs RecoverEnemyResolveAt15
    inc.w wArmyEnemyResolve,x
    dec.b $3E
    bne RecoverEnemyResolveLoop06
RecoverEnemyResolveAt15:
    rts
RecoverEnemyResolveEnd:
.ENDS

; Add the opposing leader byte to the word at B1.
.BANK 3 SLOT 0
.ORG $561B
.SECTION "PenalizePartyResolve" FORCE
PenalizePartyResolve:
    lda.b #$00
    xba
    lda.w $7C61
    rep #$20
    clc
    adc.b armyPartyPenalty
    sta.b armyPartyPenalty
    sep #$20
    rts
PenalizePartyResolveEnd:
.ENDS

; Accumulate the party leader byte at B3.
.BANK 3 SLOT 0
.ORG $562B
.SECTION "BoostPartyResolve" FORCE
BoostPartyResolve:
    lda.b #$00
    xba
    lda.w $6F0C
    rep #$20
    clc
    adc.b armyPartyBonus
    sta.b armyPartyBonus
    sep #$20
    rts
BoostPartyResolveEnd:
.ENDS

; Accumulate the party leader byte at B5.
.BANK 3 SLOT 0
.ORG $563B
.SECTION "PenalizeEnemyResolve" FORCE
PenalizeEnemyResolve:
    lda.b #$00
    xba
    lda.w $6F0C
    rep #$20
    clc
    adc.b armyEnemyPenalty
    sta.b armyEnemyPenalty
    sep #$20
    rts
PenalizeEnemyResolveEnd:
.ENDS

; Accumulate the opposing leader byte at B7.
.BANK 3 SLOT 0
.ORG $564B
.SECTION "BoostEnemyResolve" FORCE
BoostEnemyResolve:
    lda.b #$00
    xba
    lda.w $7C61
    rep #$20
    clc
    adc.b armyEnemyBonus
    sta.b armyEnemyBonus
    sep #$20
    rts
BoostEnemyResolveEnd:
.ENDS

; Apply the signed modifier plus B3 minus B1. Clamp to 0..255.
.BANK 3 SLOT 0
.ORG $565B
.SECTION "AdjustPartyResolve" FORCE
AdjustPartyResolve:
    jsr.w ModifyPartyResolve
    xba
    lda.b #$00
    xba
    rep #$20
    clc
    adc.b armyPartyBonus
    sec
    sbc.b armyPartyPenalty
    bcc AdjustPartyResolveAt1B
    cmp.w #$00FF
    bcc AdjustPartyResolveAt1E
    lda.w #$00FF
    bra AdjustPartyResolveAt1E
AdjustPartyResolveAt1B:
    lda.w #$0000
AdjustPartyResolveAt1E:
    sep #$20
    rts
AdjustPartyResolveEnd:
.ENDS

; Apply the signed modifier plus B7 minus B5. Clamp to 0..255.
.BANK 3 SLOT 0
.ORG $567C
.SECTION "AdjustEnemyResolve" FORCE
AdjustEnemyResolve:
    jsr.w ModifyEnemyResolve
    xba
    lda.b #$00
    xba
    rep #$20
    clc
    adc.b armyEnemyBonus
    sec
    sbc.b armyEnemyPenalty
    bcc AdjustEnemyResolveAt1B
    cmp.w #$00FF
    bcc AdjustEnemyResolveAt1E
    lda.w #$00FF
    bra AdjustEnemyResolveAt1E
AdjustEnemyResolveAt1B:
    lda.w #$0000
AdjustEnemyResolveAt1E:
    sep #$20
    rts
AdjustEnemyResolveEnd:
.ENDS

; Increase pending push by EF:C8FE unless the defending troop
; and right stop forbid the move. Return width depends on branch.
.BANK 3 SLOT 0
.ORG $569D
.SECTION "QueuePartyPush" FORCE
QueuePartyPush:
    sep #$20
    lda.w $0001,y
    bit.b #$01
    beq QueuePartyPushAt1C
    rep #$20
    lda.l $EFC8FE
    clc
    adc.w wArmyPartyPush,x
    clc
    adc.w wArmyPartyTroopX,x
    cmp.w wArmyPartyStop
    bcs QueuePartyPushAt2D
QueuePartyPushAt1C:
    rep #$20
    lda.l $EFC8FE
    sta.b $3E
    beq QueuePartyPushAt2D
QueuePartyPushLoop26:
    inc.w wArmyPartyPush,x
    dec.b $3E
    bne QueuePartyPushLoop26
QueuePartyPushAt2D:
    rts
QueuePartyPushEnd:
.ENDS

; Symmetric check with signed underflow and the left stop.
.BANK 3 SLOT 0
.ORG $56CB
.SECTION "QueueEnemyPush" FORCE
QueueEnemyPush:
    sep #$20
    lda.w $0001,y
    bit.b #$01
    beq QueueEnemyPushAt21
    rep #$20
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.w wArmyEnemyPush,x
    sec
    sbc.l $EFC8FE
    bit.w #$8000
    bne QueueEnemyPushAt32
    cmp.w wArmyEnemyStop
    bcc QueueEnemyPushAt32
QueueEnemyPushAt21:
    rep #$20
    lda.l $EFC8FE
    sta.b $3E
    beq QueueEnemyPushAt32
QueueEnemyPushLoop2B:
    inc.w wArmyEnemyPush,x
    dec.b $3E
    bne QueueEnemyPushLoop2B
QueueEnemyPushAt32:
    rts
QueueEnemyPushEnd:
.ENDS

; Pause while an input panel is active. Decrement 29 nonzero words.
.BANK 3 SLOT 0
.ORG $5726
.SECTION "TickArmyTimers" FORCE
TickArmyTimers:
    ldx.b armyOrderListMode
    cpx.w #$0001
    bcs TickArmyTimersAt22
    ldx.w #$0000
    rep #$20
    lda.w #$001D
    sta.b $2C
TickArmyTimersLoop11:
    lda.w wArmyTimers,x
    beq TickArmyTimersAt1A
    dec a
    sta.w wArmyTimers,x
TickArmyTimersAt1A:
    inx
    inx
    dec.b $2C
    bne TickArmyTimersLoop11
    sep #$20
TickArmyTimersAt22:
    rts
TickArmyTimersEnd:
.ENDS
