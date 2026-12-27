; Orders 03, 0B, 1F.
; Wait for the next group to finish its horizontal move.
; Clear temporary guard, rotate groups and restore the initial order.
.BANK 3 SLOT 0
.ORG $A151
.SECTION "MovePartyExchange" FORCE
MovePartyExchange:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    stz.b $33
MovePartyExchangeLoop0E:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
MovePartyExchangeLoop14:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq MovePartyExchangeAt8D
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
MovePartyExchangeLoop2A:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne MovePartyExchangeAt87
    dec.b $30
    bit.b #$71
    bne MovePartyExchangeAt87
    jsr.w TickPartyResolve
    inc.b $32
    cpx.b armyLeaderOffset
    beq MovePartyExchangeAt87
    lda.b $2F
    bne MovePartyExchangeAt63
    lda.w wArmyPartyGroups
    cmp.b #$02
    bcs MovePartyExchangeAt59
    lda.b #$01
    sta.w wArmyPartyStep
    bra MovePartyExchangeAt63
MovePartyExchangeAt59:
    lda.w wArmyPartyStep
    bne MovePartyExchangeAt63
    dec.b $32
    ply
    bra MovePartyExchangeAt8D
MovePartyExchangeAt63:
    jsr.w RollPartyExchangeStep
    sta.b $34
    stz.b $35
    jsr.w MovePartyHorizontal
    lda.w wArmyPartyStep
    bne MovePartyExchangeAt84
    lda.b $2F
    dec a
    bne MovePartyExchangeAt84
    lda.w wArmyPartyMoveX,x
    bne MovePartyExchangeAt84
    lda.w wArmyPartyBehavior,x
    ora.b #$01
    sta.w wArmyPartyBehavior,x
MovePartyExchangeAt84:
    jsr.w TestPartyBreakthrough
MovePartyExchangeAt87:
    ply
    iny
    lda.b $30
    bne MovePartyExchangeLoop2A
MovePartyExchangeAt8D:
    ply
    iny
    dec.b $2E
    beq MovePartyExchangeAt96
    jmp.w MovePartyExchangeLoop14
MovePartyExchangeAt96:
    lda.w wArmyPartyStep
    bne MovePartyExchangeAtD9
    lda.b $2F
    cmp.b #$01
    bne MovePartyExchangeAtD9
    lda.b $32
    cmp.b $33
    bne MovePartyExchangeAtD9
    inc.b $32
    lda.b #$01
    sta.w wArmyPartyStep
    lda.w wArmyPartyGroups
    sta.b $34
    dec a
    beq MovePartyExchangeAtD9
    lda.b #$01
    sta.b $36
    lda.b #$01
    sta.b $37
    ldy.w #$0000
    jsr.w RemovePartyBehavior
    ldx.w #$6CFA
    lda.w wArmyPartyOrder
    cmp.b #$03
    beq MovePartyExchangeAtD6
    cmp.b #$1F
    beq MovePartyExchangeAtD6
    lda.b #$02
    sta.b $34
MovePartyExchangeAtD6:
    jsr.w RotateArmyGroupsByte
MovePartyExchangeAtD9:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq MovePartyExchangeAtE6
    jmp.w MovePartyExchangeLoop0E
MovePartyExchangeAtE6:
    lda.w wArmyPartyStep
    beq MovePartyExchangeAtF9
    lda.b $33
    cmp.b $32
    bcc MovePartyExchangeAtF9
    lda.b #$01
    tsb.w wArmyPartyReady
    jsr.w RestoreFirstPartyOrder
MovePartyExchangeAtF9:
    rts
MovePartyExchangeEnd:
.ENDS

; Consume at most the remaining distance. Increment arrived
; count only on entry with zero remaining.
.BANK 3 SLOT 0
.ORG $A24B
.SECTION "MovePartyHorizontal" FORCE
MovePartyHorizontal:
    inc.b $33
    lda.w wArmyPartyMoveX,x
    beq MovePartyHorizontalAt40
    dec.b $33
    sec
    sbc.b $34
    bcs MovePartyHorizontalAt15
    lda.w wArmyPartyMoveX,x
    sta.b $34
    lda.b #$00
MovePartyHorizontalAt15:
    sta.w wArmyPartyMoveX,x
    lda.w wArmyPartyMoveLeft,x
    bne MovePartyHorizontalAt35
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.b $34
    sta.w wArmyPartyTroopX,x
    cmp.w wArmyPartyLimit
    bcc MovePartyHorizontalAt40
    lda.w wArmyPartyLimit
    sta.w wArmyPartyTroopX,x
    bra MovePartyHorizontalAt40
MovePartyHorizontalAt35:
    rep #$20
    lda.w wArmyPartyTroopX,x
    sec
    sbc.b $34
    sta.w wArmyPartyTroopX,x
MovePartyHorizontalAt40:
    sep #$20
    rts
MovePartyHorizontalEnd:
.ENDS

; Orders 03, 0B, 1F.
; Handle the opposing two-stage group rotation.
.BANK 3 SLOT 0
.ORG $A28E
.SECTION "MoveEnemyExchange" FORCE
MoveEnemyExchange:
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    stz.b $33
MoveEnemyExchangeLoop0E:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
MoveEnemyExchangeLoop14:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq MoveEnemyExchangeAt8D
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
MoveEnemyExchangeLoop2A:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne MoveEnemyExchangeAt87
    dec.b $30
    bit.b #$71
    bne MoveEnemyExchangeAt87
    jsr.w TickEnemyResolve
    inc.b $32
    cpx.b armyLeaderOffset
    beq MoveEnemyExchangeAt87
    lda.b $2F
    bne MoveEnemyExchangeAt63
    lda.w wArmyEnemyGroups
    cmp.b #$02
    bcs MoveEnemyExchangeAt59
    lda.b #$01
    sta.w wArmyEnemyStep
    bra MoveEnemyExchangeAt63
MoveEnemyExchangeAt59:
    lda.w wArmyEnemyStep
    bne MoveEnemyExchangeAt63
    dec.b $32
    ply
    bra MoveEnemyExchangeAt8D
MoveEnemyExchangeAt63:
    jsr.w RollEnemyExchangeStep
    sta.b $34
    stz.b $35
    jsr.w MoveEnemyHorizontal
    lda.w wArmyEnemyStep
    bne MoveEnemyExchangeAt84
    lda.b $2F
    dec a
    bne MoveEnemyExchangeAt84
    lda.w wArmyEnemyMoveX,x
    bne MoveEnemyExchangeAt84
    lda.w wArmyEnemyBehavior,x
    ora.b #$01
    sta.w wArmyEnemyBehavior,x
MoveEnemyExchangeAt84:
    jsr.w TestEnemyBreakthrough
MoveEnemyExchangeAt87:
    ply
    iny
    lda.b $30
    bne MoveEnemyExchangeLoop2A
MoveEnemyExchangeAt8D:
    ply
    iny
    dec.b $2E
    beq MoveEnemyExchangeAt96
    jmp.w MoveEnemyExchangeLoop14
MoveEnemyExchangeAt96:
    lda.w wArmyEnemyStep
    bne MoveEnemyExchangeAtD9
    lda.b $2F
    cmp.b #$01
    bne MoveEnemyExchangeAtD9
    lda.b $32
    cmp.b $33
    bne MoveEnemyExchangeAtD9
    inc.b $32
    lda.b #$01
    sta.w wArmyEnemyStep
    lda.w wArmyEnemyGroups
    sta.b $34
    dec a
    beq MoveEnemyExchangeAtD9
    lda.b #$01
    sta.b $36
    lda.b #$01
    sta.b $37
    ldy.w #$0000
    jsr.w RemoveEnemyBehavior
    ldx.w #$7C87
    lda.w wArmyEnemyOrder
    cmp.b #$03
    beq MoveEnemyExchangeAtD6
    cmp.b #$1F
    beq MoveEnemyExchangeAtD6
    lda.b #$02
    sta.b $34
MoveEnemyExchangeAtD6:
    jsr.w RotateArmyGroupsByte
MoveEnemyExchangeAtD9:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq MoveEnemyExchangeAtE6
    jmp.w MoveEnemyExchangeLoop0E
MoveEnemyExchangeAtE6:
    lda.w wArmyEnemyStep
    beq MoveEnemyExchangeAtF9
    lda.b $33
    cmp.b $32
    bcc MoveEnemyExchangeAtF9
    lda.b #$01
    tsb.w wArmyEnemyReady
    jsr.w RestoreFirstEnemyOrder
MoveEnemyExchangeAtF9:
    rts
MoveEnemyExchangeEnd:
.ENDS

; Move in the stored direction, clipping at the left limit.
.BANK 3 SLOT 0
.ORG $A388
.SECTION "MoveEnemyHorizontal" FORCE
MoveEnemyHorizontal:
    inc.b $33
    lda.w wArmyEnemyMoveX,x
    beq MoveEnemyHorizontalAt3D
    dec.b $33
    sec
    sbc.b $34
    bcs MoveEnemyHorizontalAt15
    lda.w wArmyEnemyMoveX,x
    sta.b $34
    lda.b #$00
MoveEnemyHorizontalAt15:
    sta.w wArmyEnemyMoveX,x
    lda.w wArmyEnemyMoveLeft,x
    bne MoveEnemyHorizontalAt2A
    rep #$20
    lda.w wArmyEnemyTroopX,x
    clc
    adc.b $34
    sta.w wArmyEnemyTroopX,x
    bra MoveEnemyHorizontalAt3D
MoveEnemyHorizontalAt2A:
    rep #$20
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b $34
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBoundary
    beq MoveEnemyHorizontalAt3D
    sta.w wArmyEnemyTroopX,x
MoveEnemyHorizontalAt3D:
    sep #$20
    rts
MoveEnemyHorizontalEnd:
.ENDS

; Orders 04.
; Subtract a variable fraction of strength down to one.
; Troops in contact pay the cost but do not advance.
.BANK 3 SLOT 0
.ORG $A3C8
.SECTION "DrainPartyCharge" FORCE
DrainPartyCharge:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
DrainPartyChargeLoop0A:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
DrainPartyChargeLoop10:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq DrainPartyChargeAt8C
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
DrainPartyChargeLoop26:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne DrainPartyChargeAt86
    dec.b $30
    bit.b #$70
    bne DrainPartyChargeAt86
    lda.w wArmyPartyStrength,x
    sta.b armyScale
    stz.b $64
    lda.l $EFC900
    phx
    jsr.w ScaleArmyPercent
    jsr.w StepArmyRandom
    plx
    lda.w wArmyPartyStrength,x
    sec
    sbc.b armyScale
    sep #$20
    sta.w wArmyPartyStrength,x
    beq DrainPartyChargeAt5C
    bcs DrainPartyChargeAt61
DrainPartyChargeAt5C:
    lda.b #$01
    sta.w wArmyPartyStrength,x
DrainPartyChargeAt61:
    lda.w wArmyPartyTroop,x
    bit.b #$01
    bne DrainPartyChargeAt86
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq DrainPartyChargeAt86
    jsr.w RollPartyStep
    sta.b $34
    stz.b $35
    rep #$20
    lda.w wArmyPartyTroopX,x
    sec
    sbc.b $34
    sta.w wArmyPartyTroopX,x
    jsr.w TestPartyBreakthrough
    sep #$20
DrainPartyChargeAt86:
    ply
    iny
    lda.b $30
    bne DrainPartyChargeLoop26
DrainPartyChargeAt8C:
    ply
    iny
    dec.b $2E
    beq DrainPartyChargeAt95
    jmp.w DrainPartyChargeLoop10
DrainPartyChargeAt95:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq DrainPartyChargeAtA2
    jmp.w DrainPartyChargeLoop0A
DrainPartyChargeAtA2:
    rts
DrainPartyChargeEnd:
.ENDS

; Orders 04.
; Apply the same strength floor while advancing right.
.BANK 3 SLOT 0
.ORG $A46B
.SECTION "DrainEnemyCharge" FORCE
DrainEnemyCharge:
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
DrainEnemyChargeLoop0A:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
DrainEnemyChargeLoop10:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq DrainEnemyChargeAt8C
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
DrainEnemyChargeLoop26:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne DrainEnemyChargeAt86
    dec.b $30
    bit.b #$70
    bne DrainEnemyChargeAt86
    lda.w wArmyEnemyStrength,x
    sta.b armyScale
    stz.b $64
    lda.l $EFC900
    phx
    jsr.w ScaleArmyPercent
    jsr.w StepArmyRandom
    plx
    lda.w wArmyEnemyStrength,x
    sec
    sbc.b armyScale
    sep #$20
    sta.w wArmyEnemyStrength,x
    beq DrainEnemyChargeAt5C
    bcs DrainEnemyChargeAt61
DrainEnemyChargeAt5C:
    lda.b #$01
    sta.w wArmyEnemyStrength,x
DrainEnemyChargeAt61:
    lda.w wArmyEnemyTroop,x
    bit.b #$01
    bne DrainEnemyChargeAt86
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq DrainEnemyChargeAt86
    jsr.w RollEnemyStep
    sta.b $34
    stz.b $35
    rep #$20
    lda.w wArmyEnemyTroopX,x
    clc
    adc.b $34
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBreakthrough
    sep #$20
DrainEnemyChargeAt86:
    ply
    iny
    lda.b $30
    bne DrainEnemyChargeLoop26
DrainEnemyChargeAt8C:
    ply
    iny
    dec.b $2E
    beq DrainEnemyChargeAt95
    jmp.w DrainEnemyChargeLoop10
DrainEnemyChargeAt95:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq DrainEnemyChargeAtA2
    jmp.w DrainEnemyChargeLoop0A
DrainEnemyChargeAtA2:
    rts
DrainEnemyChargeEnd:
.ENDS

; Orders 05.
; Mark ready once all eligible troops have reached the right edge.
.BANK 3 SLOT 0
.ORG $A50E
.SECTION "RetreatParty" FORCE
RetreatParty:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    stz.b $33
RetreatPartyLoop0E:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
RetreatPartyLoop14:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq RetreatPartyAt3C
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
RetreatPartyLoop2A:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    jsr.w StepPartyRetreat
    sep #$20
    ply
    iny
    lda.b $30
    bne RetreatPartyLoop2A
RetreatPartyAt3C:
    ply
    iny
    dec.b $2E
    bne RetreatPartyLoop14
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne RetreatPartyLoop0E
    lda.b $33
    cmp.b $32
    bcc RetreatPartyAt57
    lda.b #$01
    tsb.w wArmyPartyReady
RetreatPartyAt57:
    rts
RetreatPartyEnd:
.ENDS

; Move right. Hide the object and count a retreat at the limit.
.BANK 3 SLOT 0
.ORG $A566
.SECTION "StepPartyRetreat" FORCE
StepPartyRetreat:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne StepPartyRetreatAt3A
    dec.b $30
    bit.b #$70
    bne StepPartyRetreatAt3A
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq StepPartyRetreatAt3A
    inc.b $32
    jsr.w RollPartyStep
    sta.b $34
    stz.b $35
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.b $34
    sta.w wArmyPartyTroopX,x
    cmp.w wArmyPartyLimit
    bcc StepPartyRetreatAt3A
    sep #$20
    inc.b $33
    lda.w wArmyPartySprite,x
    jsr.w HideArmyObject
    jsr.w RecordPartyRetreat
StepPartyRetreatAt3A:
    sep #$20
    rts
StepPartyRetreatEnd:
.ENDS

; Orders 05.
; Test arrival on the opposing side.
.BANK 3 SLOT 0
.ORG $A5A3
.SECTION "RetreatEnemy" FORCE
RetreatEnemy:
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    stz.b $33
RetreatEnemyLoop0E:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
RetreatEnemyLoop14:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq RetreatEnemyAt3C
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
RetreatEnemyLoop2A:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    jsr.w StepEnemyRetreat
    sep #$20
    ply
    iny
    lda.b $30
    bne RetreatEnemyLoop2A
RetreatEnemyAt3C:
    ply
    iny
    dec.b $2E
    bne RetreatEnemyLoop14
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne RetreatEnemyLoop0E
    lda.b $33
    cmp.b $32
    bcc RetreatEnemyAt57
    lda.b #$01
    tsb.w wArmyEnemyReady
RetreatEnemyAt57:
    rts
RetreatEnemyEnd:
.ENDS

; Move left and retire the object upon crossing.
.BANK 3 SLOT 0
.ORG $A5FB
.SECTION "StepEnemyRetreat" FORCE
StepEnemyRetreat:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne StepEnemyRetreatAt3A
    dec.b $30
    bit.b #$70
    bne StepEnemyRetreatAt3A
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq StepEnemyRetreatAt3A
    inc.b $32
    jsr.w RollEnemyStep
    sta.b $34
    stz.b $35
    rep #$20
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b $34
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBoundary
    beq StepEnemyRetreatAt3A
    sep #$20
    inc.b $33
    lda.w wArmyEnemySprite,x
    jsr.w HideArmyObject
    jsr.w RecordEnemyRetreat
StepEnemyRetreatAt3A:
    sep #$20
    rts
StepEnemyRetreatEnd:
.ENDS

; Orders 06, 12, 19, 21.
; Move back using the signed group average. Restore facing and
; clamp at the stop without removing the troop.
.BANK 3 SLOT 0
.ORG $A638
.SECTION "PullPartyBack" FORCE
PullPartyBack:
    ldy.w #$0000
    sty.w $6CF5
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    stz.b $33
PullPartyBackLoop11:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
PullPartyBackLoop17:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    bne PullPartyBackAt28
    jmp.w PullPartyBackAtA2
PullPartyBackAt28:
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
PullPartyBackLoop30:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne PullPartyBackAt97
    dec.b $30
    bit.b #$70
    bne PullPartyBackAt97
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq PullPartyBackAt97
    jsr.w RollPartyStep
    sta.b $34
    stz.b $35
    inc.b $32
    lda.b $2F
    bne PullPartyBackAt6B
    rep #$20
    lda.w $6CF5
    sec
    sbc.b $34
    sta.w $6CF5
    lda.w wArmyPartyTroopX,x
    clc
    adc.b $34
    bra PullPartyBackAt74
PullPartyBackAt6B:
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.w $6CF5
PullPartyBackAt74:
    cmp.w wArmyPartyLimit
    bcc PullPartyBackAt94
    sep #$20
    inc.b $33
    lda.b #$00
    xba
    lda.w wArmyPartySprite,x
    rep #$20
    asl a
    asl a
    tay
    lda.w $3E27,y
    and.w #$BFFF
    sta.w $3E27,y
    lda.w wArmyPartyStop
PullPartyBackAt94:
    sta.w wArmyPartyTroopX,x
PullPartyBackAt97:
    sep #$20
    ply
    iny
    lda.b $30
    beq PullPartyBackAtA2
    jmp.w PullPartyBackLoop30
PullPartyBackAtA2:
    ply
    iny
    dec.b $2E
    beq PullPartyBackAtAB
    jmp.w PullPartyBackLoop17
PullPartyBackAtAB:
    lda.b $2F
    bne PullPartyBackAtB2
    jsr.w AveragePartyShift
PullPartyBackAtB2:
    sep #$20
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq PullPartyBackAtC1
    jmp.w PullPartyBackLoop11
PullPartyBackAtC1:
    lda.b $33
    cmp.b $32
    bcc PullPartyBackAtCC
    lda.b #$01
    tsb.w wArmyPartyReady
PullPartyBackAtCC:
    rts
PullPartyBackEnd:
.ENDS

; Orders 06, 12, 19, 21.
; Retreat with formation spacing, then face the field again.
.BANK 3 SLOT 0
.ORG $A705
.SECTION "PullEnemyBack" FORCE
PullEnemyBack:
    ldy.w #$0000
    sty.w $7C54
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    stz.b $33
PullEnemyBackLoop11:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
PullEnemyBackLoop17:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    bne PullEnemyBackAt28
    jmp.w PullEnemyBackAtA7
PullEnemyBackAt28:
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
PullEnemyBackLoop30:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne PullEnemyBackAt9C
    dec.b $30
    bit.b #$70
    bne PullEnemyBackAt9C
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq PullEnemyBackAt9C
    jsr.w RollEnemyStep
    sta.b $34
    stz.b $35
    inc.b $32
    lda.b $2F
    bne PullEnemyBackAt6B
    rep #$20
    lda.w $7C54
    sec
    sbc.b $34
    sta.w $7C54
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b $34
    bra PullEnemyBackAt74
PullEnemyBackAt6B:
    rep #$20
    lda.w wArmyEnemyTroopX,x
    clc
    adc.w $7C54
PullEnemyBackAt74:
    bit.w #$8000
    bne PullEnemyBackAt7E
    cmp.w wArmyEnemyLimit
    bcs PullEnemyBackAt99
PullEnemyBackAt7E:
    sep #$20
    inc.b $33
    lda.b #$00
    xba
    lda.w wArmyEnemySprite,x
    rep #$20
    asl a
    asl a
    tay
    lda.w $3E27,y
    ora.w #$4000
    sta.w $3E27,y
    lda.w wArmyEnemyStop
PullEnemyBackAt99:
    sta.w wArmyEnemyTroopX,x
PullEnemyBackAt9C:
    sep #$20
    ply
    iny
    lda.b $30
    beq PullEnemyBackAtA7
    jmp.w PullEnemyBackLoop30
PullEnemyBackAtA7:
    ply
    iny
    dec.b $2E
    beq PullEnemyBackAtB0
    jmp.w PullEnemyBackLoop17
PullEnemyBackAtB0:
    lda.b $2F
    bne PullEnemyBackAtB7
    jsr.w AverageEnemyShift
PullEnemyBackAtB7:
    sep #$20
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq PullEnemyBackAtC6
    jmp.w PullEnemyBackLoop11
PullEnemyBackAtC6:
    lda.b $33
    cmp.b $32
    bcc PullEnemyBackAtD1
    lda.b #$01
    tsb.w wArmyEnemyReady
PullEnemyBackAtD1:
    rts
PullEnemyBackEnd:
.ENDS

; Consume the smaller of step and remaining Y distance.
; Flag one adds to screen Y.
.BANK 3 SLOT 0
.ORG $A7D7
.SECTION "MovePartyVertical" FORCE
MovePartyVertical:
    lda.w wArmyPartyMoveY,x
    beq MovePartyVerticalAt2C
    dec.b $33
    sec
    sbc.b $34
    bcs MovePartyVerticalAt13
    lda.w wArmyPartyMoveY,x
    sta.b $34
    lda.b #$00
MovePartyVerticalAt13:
    sta.w wArmyPartyMoveY,x
    lda.w wArmyPartyMoveDown,x
    bne MovePartyVerticalAt23
    lda.w wArmyPartyTroopY,x
    sec
    sbc.b $34
    bra MovePartyVerticalAt29
MovePartyVerticalAt23:
    lda.w wArmyPartyTroopY,x
    clc
    adc.b $34
MovePartyVerticalAt29:
    sta.w wArmyPartyTroopY,x
MovePartyVerticalAt2C:
    rts
MovePartyVerticalEnd:
.ENDS

; Consume enemy Y distance and update arrival state.
.BANK 3 SLOT 0
.ORG $A804
.SECTION "MoveEnemyVertical" FORCE
MoveEnemyVertical:
    lda.w wArmyEnemyMoveY,x
    beq MoveEnemyVerticalAt2C
    dec.b $33
    sec
    sbc.b $34
    bcs MoveEnemyVerticalAt13
    lda.w wArmyEnemyMoveY,x
    sta.b $34
    lda.b #$00
MoveEnemyVerticalAt13:
    sta.w wArmyEnemyMoveY,x
    lda.w wArmyEnemyMoveDown,x
    bne MoveEnemyVerticalAt23
    lda.w wArmyEnemyTroopY,x
    sec
    sbc.b $34
    bra MoveEnemyVerticalAt29
MoveEnemyVerticalAt23:
    lda.w wArmyEnemyTroopY,x
    clc
    adc.b $34
MoveEnemyVerticalAt29:
    sta.w wArmyEnemyTroopY,x
MoveEnemyVerticalAt2C:
    rts
MoveEnemyVerticalEnd:
.ENDS

; Orders 09, 1E.
; Move toward both saved coordinates and restore facing.
; After all arrive, optionally reset penalty and refill resolve.
.BANK 3 SLOT 0
.ORG $A831
.SECTION "RegroupParty" FORCE
RegroupParty:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $3D
RegroupPartyLoop0C:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
RegroupPartyLoop12:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq RegroupPartyAt82
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
RegroupPartyLoop28:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne RegroupPartyAt7C
    dec.b $30
    inc.b $3D
    bit.b #$71
    bne RegroupPartyAt7C
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq RegroupPartyAt7C
    dec.b $3D
    lda.b #$01
    sta.b $33
    jsr.w RollPartyExchangeStep
    clc
    adc.w wArmyPartyStep
    sta.b $34
    stz.b $35
    jsr.w MovePartyVertical
    jsr.w MovePartyHorizontal
    lda.b $33
    cmp.b #$02
    bcc RegroupPartyAt79
    inc.b $3D
    lda.b #$00
    xba
    lda.w wArmyPartySprite,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    and.b #$BF
    sta.w $3E28,y
RegroupPartyAt79:
    jsr.w TestPartyBreakthrough
RegroupPartyAt7C:
    ply
    iny
    lda.b $30
    bne RegroupPartyLoop28
RegroupPartyAt82:
    ply
    iny
    dec.b $2E
    beq RegroupPartyAt8B
    jmp.w RegroupPartyLoop12
RegroupPartyAt8B:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq RegroupPartyAt98
    jmp.w RegroupPartyLoop0C
RegroupPartyAt98:
    lda.b $3D
    cmp.w wArmyPartyCount
    bcc RegroupPartyAtE3
    lda.b #$80
    bit.b armyMessageMode
    bne RegroupPartyAtDE
    jsr.w WaitStrategyFrame
    lda.b #$01
    trb.b armyMessageMode
    lda.b #$22
    jsr.w PlayPrimaryCaption
    jsr.w WaitStrategyFrame
    stz.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    trb.b armyOrderLock
    ldx.w #$0019
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    ldx.w #$0000
    stx.b armyPartyPenalty
    ldx.w #$001E
    stx.b $2C
    jsr.w RestorePartyAttribute
RegroupPartyAtDE:
    lda.b #$01
    tsb.w wArmyPartyReady
RegroupPartyAtE3:
    rts
RegroupPartyEnd:
.ENDS

; Orders 09, 1E.
; Apply opposing movement and refill after caption 22.
.BANK 3 SLOT 0
.ORG $A915
.SECTION "RegroupEnemy" FORCE
RegroupEnemy:
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $3D
RegroupEnemyLoop0C:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
RegroupEnemyLoop12:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq RegroupEnemyAt82
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
RegroupEnemyLoop28:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne RegroupEnemyAt7C
    dec.b $30
    inc.b $3D
    bit.b #$71
    bne RegroupEnemyAt7C
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq RegroupEnemyAt7C
    dec.b $3D
    lda.b #$01
    sta.b $33
    jsr.w RollEnemyExchangeStep
    clc
    adc.w wArmyEnemyStep
    sta.b $34
    stz.b $35
    jsr.w MoveEnemyVertical
    jsr.w MoveEnemyHorizontal
    lda.b $33
    cmp.b #$02
    bcc RegroupEnemyAt79
    inc.b $3D
    lda.b #$00
    xba
    lda.w wArmyEnemySprite,x
    rep #$20
    asl a
    asl a
    tay
    sep #$20
    lda.w $3E28,y
    ora.b #$40
    sta.w $3E28,y
RegroupEnemyAt79:
    jsr.w TestEnemyBreakthrough
RegroupEnemyAt7C:
    ply
    iny
    lda.b $30
    bne RegroupEnemyLoop28
RegroupEnemyAt82:
    ply
    iny
    dec.b $2E
    beq RegroupEnemyAt8B
    jmp.w RegroupEnemyLoop12
RegroupEnemyAt8B:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq RegroupEnemyAt98
    jmp.w RegroupEnemyLoop0C
RegroupEnemyAt98:
    lda.b $3D
    cmp.w wArmyEnemyCount
    bcc RegroupEnemyAtE3
    lda.b #$80
    bit.b armyMessageMode
    bne RegroupEnemyAtDE
    jsr.w WaitStrategyFrame
    lda.b #$01
    tsb.b armyMessageMode
    lda.b #$22
    jsr.w PlayPrimaryCaption
    jsr.w WaitStrategyFrame
    stz.w $0093
    lda.b #$30
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    tsb.b armyOrderLock
    ldx.w #$0019
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    ldx.w #$0000
    stx.b armyEnemyPenalty
    ldx.w #$001E
    stx.b $2C
    jsr.w RestoreEnemyAttribute
RegroupEnemyAtDE:
    lda.b #$01
    tsb.w wArmyEnemyReady
RegroupEnemyAtE3:
    rts
RegroupEnemyEnd:
.ENDS
