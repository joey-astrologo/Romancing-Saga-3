; Orders 0E, 2B.
; Select the front group for movement.
.BANK 3 SLOT 0
.ORG $A9F9
.SECTION "AdvanceFirstPartyGroup" FORCE
AdvanceFirstPartyGroup:
    ldy.w #$0000
    stz.b $2F
    bra MoveOnePartyGroup
AdvanceFirstPartyGroupEnd:
.ENDS

; Orders 0D, 2A.
; Compare first and last centers. Rotate the roster once
; the trailing party group has passed the front.
.BANK 3 SLOT 0
.ORG $AA00
.SECTION "AdvanceLastPartyGroup" FORCE
AdvanceLastPartyGroup:
    lda.w wArmyPartyStep
    bne AdvanceFirstPartyGroup
    lda.b #$00
    jsr.w PartyGroupCenter
    ldx.b armyMeanX
    stx.b $36
    lda.w wArmyPartyGroups
    dec a
    beq AdvanceFirstPartyGroup
    jsr.w PartyGroupCenter
    rep #$20
    lda.b $36
    cmp.b armyMeanX
    bcc AdvanceLastPartyGroupAt3B
    sep #$20
    lda.w wArmyPartyGroups
    dec a
    sta.b $2C
AdvanceLastPartyGroupLoop27:
    lda.w wArmyPartyGroups
    sta.b $34
    ldx.w #$6CFA
    jsr.w RotateArmyGroupsByte
    dec.b $2C
    bne AdvanceLastPartyGroupLoop27
    inc.w wArmyPartyStep
    bra AdvanceFirstPartyGroup
AdvanceLastPartyGroupAt3B:
    sep #$20
    lda.w wArmyPartyGroups
    dec a
    sta.b armyFactor
    sta.b $2F
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
AdvanceLastPartyGroupEnd:
.ENDS

; Advance the selected group, excluding the independent leader.
.BANK 3 SLOT 0
.ORG $AA4E
.SECTION "MoveOnePartyGroup" FORCE
MoveOnePartyGroup:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
MoveOnePartyGroupLoop06:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq MoveOnePartyGroupAt54
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
MoveOnePartyGroupLoop1C:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne MoveOnePartyGroupAt4E
    dec.b $30
    bit.b #$71
    bne MoveOnePartyGroupAt4E
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq MoveOnePartyGroupAt4E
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
MoveOnePartyGroupAt4E:
    ply
    iny
    lda.b $30
    bne MoveOnePartyGroupLoop1C
MoveOnePartyGroupAt54:
    ply
    iny
    dec.b $2E
    bne MoveOnePartyGroupLoop06
    ply
    rts
MoveOnePartyGroupEnd:
.ENDS

; Orders 0E, 2B.
; Use opposing group zero.
.BANK 3 SLOT 0
.ORG $AAAA
.SECTION "AdvanceFirstEnemyGroup" FORCE
AdvanceFirstEnemyGroup:
    ldy.w #$0000
    bra MoveOneEnemyGroup
AdvanceFirstEnemyGroupEnd:
.ENDS

; Orders 0D, 2A.
; Compare the opposing centers and rotate if needed.
.BANK 3 SLOT 0
.ORG $AAAF
.SECTION "AdvanceLastEnemyGroup" FORCE
AdvanceLastEnemyGroup:
    lda.w wArmyEnemyStep
    bne AdvanceFirstEnemyGroup
    lda.b #$00
    jsr.w EnemyGroupCenter
    ldx.b armyMeanX
    stx.b $36
    lda.w wArmyEnemyGroups
    dec a
    beq AdvanceFirstEnemyGroup
    jsr.w EnemyGroupCenter
    rep #$20
    lda.b $36
    cmp.b armyMeanX
    bcc AdvanceLastEnemyGroupAt3E
    sep #$20
    lda.w wArmyEnemyGroups
    dec a
    sta.b $2C
AdvanceLastEnemyGroupLoop27:
    lda.w wArmyEnemyGroups
    sta.b $34
    ldx.w #$7C87
    jsr.w RotateArmyGroupsByte
    dec.b $2C
    bne AdvanceLastEnemyGroupLoop27
    inc.w wArmyEnemyStep
    ldy.w #$0000
    bra MoveOneEnemyGroup
AdvanceLastEnemyGroupAt3E:
    sep #$20
    lda.w wArmyEnemyGroups
    dec a
    sta.b armyFactor
    lda.b #$13
    sta.b armyMultiplier
    jsr.w MultiplyArmyFactors
    ldy.b armyProduct
AdvanceLastEnemyGroupEnd:
.ENDS

; Only advance the selected enemy group.
.BANK 3 SLOT 0
.ORG $AAFE
.SECTION "MoveOneEnemyGroup" FORCE
MoveOneEnemyGroup:
    phy
    stz.b $2F
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
MoveOneEnemyGroupLoop08:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq MoveOneEnemyGroupAt56
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
MoveOneEnemyGroupLoop1E:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne MoveOneEnemyGroupAt50
    dec.b $30
    bit.b #$71
    bne MoveOneEnemyGroupAt50
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq MoveOneEnemyGroupAt50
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
MoveOneEnemyGroupAt50:
    ply
    iny
    lda.b $30
    bne MoveOneEnemyGroupLoop1E
MoveOneEnemyGroupAt56:
    ply
    iny
    dec.b $2E
    bne MoveOneEnemyGroupLoop08
    ply
    rts
MoveOneEnemyGroupEnd:
.ENDS

; Orders 0F, 10.
; Advance the front troops whose guard bit is clear.
.BANK 3 SLOT 0
.ORG $AB5C
.SECTION "AdvancePartyWing" FORCE
AdvancePartyWing:
    ldy.w #$0000
    stz.b $2F
    stz.b $32
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
AdvancePartyWingLoop0D:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq AdvancePartyWingAt62
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
AdvancePartyWingLoop23:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne AdvancePartyWingAt5C
    dec.b $30
    bit.b #$71
    bne AdvancePartyWingAt5C
    jsr.w TickPartyResolve
    lda.w wArmyPartyBehavior,x
    bit.b #$01
    bne AdvancePartyWingAt5C
    cpx.b armyLeaderOffset
    beq AdvancePartyWingAt5C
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
AdvancePartyWingAt5C:
    ply
    iny
    lda.b $30
    bne AdvancePartyWingLoop23
AdvancePartyWingAt62:
    ply
    iny
    dec.b $2E
    bne AdvancePartyWingLoop0D
    ply
    rts
AdvancePartyWingEnd:
.ENDS

; Orders 0F, 10.
; Skip guarding members of the enemy front.
.BANK 3 SLOT 0
.ORG $ABC6
.SECTION "AdvanceEnemyWing" FORCE
AdvanceEnemyWing:
    ldy.w #$0000
    stz.b $2F
    stz.b $32
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
AdvanceEnemyWingLoop0D:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq AdvanceEnemyWingAt62
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
AdvanceEnemyWingLoop23:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne AdvanceEnemyWingAt5C
    dec.b $30
    bit.b #$71
    bne AdvanceEnemyWingAt5C
    jsr.w TickEnemyResolve
    lda.w wArmyEnemyBehavior,x
    bit.b #$01
    bne AdvanceEnemyWingAt5C
    cpx.b armyLeaderOffset
    beq AdvanceEnemyWingAt5C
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
AdvanceEnemyWingAt5C:
    ply
    iny
    lda.b $30
    bne AdvanceEnemyWingLoop23
AdvanceEnemyWingAt62:
    ply
    iny
    dec.b $2E
    bne AdvanceEnemyWingLoop0D
    ply
    rts
AdvanceEnemyWingEnd:
.ENDS

; Orders 13.
; Subtract parameter one from strength down to zero before
; testing contact or excluding the leader.
.BANK 3 SLOT 0
.ORG $AC30
.SECTION "FixedPartyCharge" FORCE
FixedPartyCharge:
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    jsr.w PartyOrderParameterOne
    sta.b $36
FixedPartyChargeLoop0F:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
FixedPartyChargeLoop15:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq FixedPartyChargeAt7C
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
FixedPartyChargeLoop2B:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne FixedPartyChargeAt76
    dec.b $30
    bit.b #$70
    bne FixedPartyChargeAt76
    lda.w wArmyPartyStrength,x
    sec
    sbc.b $36
    sta.w wArmyPartyStrength,x
    beq FixedPartyChargeAt4C
    bcs FixedPartyChargeAt51
FixedPartyChargeAt4C:
    lda.b #$00
    sta.w wArmyPartyStrength,x
FixedPartyChargeAt51:
    lda.w wArmyPartyTroop,x
    bit.b #$01
    bne FixedPartyChargeAt76
    jsr.w TickPartyResolve
    cpx.b armyLeaderOffset
    beq FixedPartyChargeAt76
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
FixedPartyChargeAt76:
    ply
    iny
    lda.b $30
    bne FixedPartyChargeLoop2B
FixedPartyChargeAt7C:
    ply
    iny
    dec.b $2E
    beq FixedPartyChargeAt85
    jmp.w FixedPartyChargeLoop15
FixedPartyChargeAt85:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq FixedPartyChargeAt92
    jmp.w FixedPartyChargeLoop0F
FixedPartyChargeAt92:
    rts
FixedPartyChargeEnd:
.ENDS

; Orders 13.
; Same fixed cost with movement to the right.
.BANK 3 SLOT 0
.ORG $ACC3
.SECTION "FixedEnemyCharge" FORCE
FixedEnemyCharge:
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    jsr.w EnemyOrderParameterOne
    sta.b $36
FixedEnemyChargeLoop0F:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
FixedEnemyChargeLoop15:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq FixedEnemyChargeAt7C
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
FixedEnemyChargeLoop2B:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne FixedEnemyChargeAt76
    dec.b $30
    bit.b #$70
    bne FixedEnemyChargeAt76
    lda.w wArmyEnemyStrength,x
    sec
    sbc.b $36
    sta.w wArmyEnemyStrength,x
    beq FixedEnemyChargeAt4C
    bcs FixedEnemyChargeAt51
FixedEnemyChargeAt4C:
    lda.b #$00
    sta.w wArmyEnemyStrength,x
FixedEnemyChargeAt51:
    lda.w wArmyEnemyTroop,x
    bit.b #$01
    bne FixedEnemyChargeAt76
    jsr.w TickEnemyResolve
    cpx.b armyLeaderOffset
    beq FixedEnemyChargeAt76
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
FixedEnemyChargeAt76:
    ply
    iny
    lda.b $30
    bne FixedEnemyChargeLoop2B
FixedEnemyChargeAt7C:
    ply
    iny
    dec.b $2E
    beq FixedEnemyChargeAt85
    jmp.w FixedEnemyChargeLoop15
FixedEnemyChargeAt85:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq FixedEnemyChargeAt92
    jmp.w FixedEnemyChargeLoop0F
FixedEnemyChargeAt92:
    rts
FixedEnemyChargeEnd:
.ENDS

; Orders 1D.
; Charge the first group and move the others using the
; one-direction displacement rule.
.BANK 3 SLOT 0
.ORG $AD56
.SECTION "DrainPartyFront" FORCE
DrainPartyFront:
    ldy.w #$0000
    sty.w $6CF5
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    jsr.w PartyOrderParameterOne
    sta.b $36
DrainPartyFrontLoop14:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
DrainPartyFrontLoop1A:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq DrainPartyFrontAt90
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
DrainPartyFrontLoop30:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne DrainPartyFrontAt8A
    dec.b $30
    bit.b #$70
    bne DrainPartyFrontAt8A
    jsr.w TickPartyResolve
    lda.b $2F
    bne DrainPartyFrontAt6C
    lda.w wArmyPartyStrength,x
    sec
    sbc.b $36
    sta.w wArmyPartyStrength,x
    beq DrainPartyFrontAt58
    bcs DrainPartyFrontAt5D
DrainPartyFrontAt58:
    lda.b #$00
    sta.w wArmyPartyStrength,x
DrainPartyFrontAt5D:
    lda.w wArmyPartyTroop,x
    bit.b #$01
    bne DrainPartyFrontAt8A
    cpx.b armyLeaderOffset
    beq DrainPartyFrontAt8A
    lda.b $2F
    beq DrainPartyFrontAt8A
DrainPartyFrontAt6C:
    rep #$20
    lda.w wArmyPartyTroopX,x
    clc
    adc.w $6CF5
    bit.w #$8000
    bne DrainPartyFrontAt82
    cmp.w wArmyPartyLimit
    bcc DrainPartyFrontAt82
    lda.w wArmyPartyStop
DrainPartyFrontAt82:
    sta.w wArmyPartyTroopX,x
    jsr.w TestPartyBreakthrough
    sep #$20
DrainPartyFrontAt8A:
    ply
    iny
    lda.b $30
    bne DrainPartyFrontLoop30
DrainPartyFrontAt90:
    ply
    iny
    dec.b $2E
    bne DrainPartyFrontLoop1A
    lda.b $2F
    bne DrainPartyFrontAt9D
    jsr.w AveragePartyAdvance
DrainPartyFrontAt9D:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq DrainPartyFrontAtAA
    jmp.w DrainPartyFrontLoop14
DrainPartyFrontAtAA:
    rts
DrainPartyFrontEnd:
.ENDS

; Orders 1D.
; Charge the enemy front while other groups follow.
.BANK 3 SLOT 0
.ORG $AE01
.SECTION "DrainEnemyFront" FORCE
DrainEnemyFront:
    ldy.w #$0000
    sty.w $7C54
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
    jsr.w EnemyOrderParameterOne
    sta.b $36
DrainEnemyFrontLoop14:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
DrainEnemyFrontLoop1A:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq DrainEnemyFrontAt92
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
DrainEnemyFrontLoop30:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne DrainEnemyFrontAt8C
    dec.b $30
    bit.b #$70
    bne DrainEnemyFrontAt8C
    jsr.w TickEnemyResolve
    lda.b $2F
    bne DrainEnemyFrontAt6C
    lda.w wArmyEnemyStrength,x
    sec
    sbc.b $36
    sta.w wArmyEnemyStrength,x
    beq DrainEnemyFrontAt58
    bcs DrainEnemyFrontAt5D
DrainEnemyFrontAt58:
    lda.b #$00
    sta.w wArmyEnemyStrength,x
DrainEnemyFrontAt5D:
    lda.w wArmyEnemyTroop,x
    bit.b #$01
    bne DrainEnemyFrontAt8C
    cpx.b armyLeaderOffset
    beq DrainEnemyFrontAt8C
    lda.b $2F
    beq DrainEnemyFrontAt8C
DrainEnemyFrontAt6C:
    rep #$20
    lda.w wArmyEnemyTroopX,x
    clc
    adc.w $7C54
    bit.w #$8000
    bne DrainEnemyFrontAt81
    cmp.w wArmyEnemyLimit
    bcc DrainEnemyFrontAt81
    bne DrainEnemyFrontAt84
DrainEnemyFrontAt81:
    lda.w wArmyEnemyStop
DrainEnemyFrontAt84:
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBreakthrough
    sep #$20
DrainEnemyFrontAt8C:
    ply
    iny
    lda.b $30
    bne DrainEnemyFrontLoop30
DrainEnemyFrontAt92:
    ply
    iny
    dec.b $2E
    bne DrainEnemyFrontLoop1A
    lda.b $2F
    bne DrainEnemyFrontAt9F
    jsr.w AverageEnemyAdvance
DrainEnemyFrontAt9F:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq DrainEnemyFrontAtAC
    jmp.w DrainEnemyFrontLoop14
DrainEnemyFrontAtAC:
    rts
DrainEnemyFrontEnd:
.ENDS

; Orders 2C.
; Apply resolve costs throughout but advance only slot zero.
; On breakthrough speak message 6A and restore order zero in the list.
.BANK 3 SLOT 0
.ORG $AEAE
.SECTION "SendPartyLeader" FORCE
SendPartyLeader:
    lda.w wArmyPartyCount
    sta.b $30
    ldx.w #$0000
SendPartyLeaderLoop08:
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne SendPartyLeaderAt6C
    pha
    jsr.w TickPartyResolve
    pla
    dec.b $30
    bit.b #$71
    bne SendPartyLeaderAt6C
    cpx.w #$0000
    bne SendPartyLeaderAt6C
    lda.w wArmyPartySquad,x
    jsr.w FindPartyArmyGroup
    sta.b $2F
    jsr.w RollPartyStep
    sta.b $34
    stz.b $35
    lda.w $6CEA
    pha
    rep #$20
    lda.w wArmyPartyTroopX,x
    sec
    sbc.b $34
    sta.w wArmyPartyTroopX,x
    jsr.w TestPartyBreakthrough
    sep #$20
    pla
    cmp.w $6CEA
    beq SendPartyLeaderAt6C
    lda.b #$01
    sta.w $0093
    lda.b #$9F
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    trb.b armyOrderLock
    ldx.w #$006A
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    jsr.w RestoreFirstPartyOrder
    bra SendPartyLeaderAt75
SendPartyLeaderAt6C:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $30
    bne SendPartyLeaderLoop08
SendPartyLeaderAt75:
    ldx.w #$FFFF
    stx.b armyLeaderOffset
    rts
SendPartyLeaderEnd:
.ENDS

; Orders 2C.
; Advance opposing slot zero and watch the enemy subtotal.
.BANK 3 SLOT 0
.ORG $AF29
.SECTION "SendEnemyLeader" FORCE
SendEnemyLeader:
    lda.w wArmyEnemyCount
    sta.b $30
    ldx.w #$0000
SendEnemyLeaderLoop08:
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne SendEnemyLeaderAt6C
    pha
    jsr.w TickEnemyResolve
    pla
    dec.b $30
    bit.b #$71
    bne SendEnemyLeaderAt6C
    cpx.w #$0000
    bne SendEnemyLeaderAt6C
    lda.w wArmyEnemySquad,x
    jsr.w FindEnemyArmyGroup
    sta.b $2F
    jsr.w RollEnemyStep
    sta.b $34
    stz.b $35
    lda.w $6CED
    pha
    rep #$20
    lda.w wArmyEnemyTroopX,x
    clc
    adc.b $34
    sta.w wArmyEnemyTroopX,x
    jsr.w TestEnemyBreakthrough
    sep #$20
    pla
    cmp.w $6CED
    beq SendEnemyLeaderAt6C
    lda.b #$02
    sta.w $0093
    lda.b #$30
    sta.w $0028
    lda.b #$03
    sta.w $0092
    lda.b #$01
    tsb.b armyOrderLock
    ldx.w #$006A
    stx.w $0080
    ldx.w #$B273
    jsr.w RunArmyPanel
    jsr.w RestoreFirstEnemyOrder
    bra SendEnemyLeaderAt75
SendEnemyLeaderAt6C:
    jsr.w NextArmyTroop
    sep #$20
    lda.b $30
    bne SendEnemyLeaderLoop08
SendEnemyLeaderAt75:
    ldx.w #$FFFF
    stx.b armyLeaderOffset
    rts
SendEnemyLeaderEnd:
.ENDS

; Orders 2E.
; Send behavior 04 members toward the retreat boundary.
; Other troops use the ordinary advance and signed average.
.BANK 3 SLOT 0
.ORG $AFA4
.SECTION "SplitPartyAdvance" FORCE
SplitPartyAdvance:
    ldy.w #$0000
    sty.w $6CF5
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
SplitPartyAdvanceLoop0F:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
SplitPartyAdvanceLoop15:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq SplitPartyAdvanceAt47
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
SplitPartyAdvanceLoop2B:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyBehavior,x
    bit.b #$04
    beq SplitPartyAdvanceAt3E
    jsr.w StepPartyRetreat
    bra SplitPartyAdvanceAt41
SplitPartyAdvanceAt3E:
    jsr.w StepPartyLineTroop
SplitPartyAdvanceAt41:
    ply
    iny
    lda.b $30
    bne SplitPartyAdvanceLoop2B
SplitPartyAdvanceAt47:
    ply
    iny
    dec.b $2E
    bne SplitPartyAdvanceLoop15
    lda.b $2F
    bne SplitPartyAdvanceAt54
    jsr.w AveragePartyShift
SplitPartyAdvanceAt54:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne SplitPartyAdvanceLoop0F
    rts
SplitPartyAdvanceEnd:
.ENDS

; Orders 2E.
; Split opposing movement according to behavior 04.
.BANK 3 SLOT 0
.ORG $B003
.SECTION "SplitEnemyAdvance" FORCE
SplitEnemyAdvance:
    ldy.w #$0000
    sty.w $7C54
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2F
    stz.b $32
SplitEnemyAdvanceLoop0F:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
SplitEnemyAdvanceLoop15:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq SplitEnemyAdvanceAt47
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
SplitEnemyAdvanceLoop2B:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyBehavior,x
    bit.b #$04
    beq SplitEnemyAdvanceAt3E
    jsr.w StepEnemyRetreat
    bra SplitEnemyAdvanceAt41
SplitEnemyAdvanceAt3E:
    jsr.w StepEnemyLineTroop
SplitEnemyAdvanceAt41:
    ply
    iny
    lda.b $30
    bne SplitEnemyAdvanceLoop2B
SplitEnemyAdvanceAt47:
    ply
    iny
    dec.b $2E
    bne SplitEnemyAdvanceLoop15
    lda.b $2F
    bne SplitEnemyAdvanceAt54
    jsr.w AverageEnemyShift
SplitEnemyAdvanceAt54:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    bne SplitEnemyAdvanceLoop0F
    rts
SplitEnemyAdvanceEnd:
.ENDS
