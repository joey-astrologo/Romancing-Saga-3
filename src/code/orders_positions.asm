; Return the enemy limit for negative X or X at or below
; the limit. Return zero when still on the field.
.BANK 3 SLOT 0
.ORG $8820
.SECTION "TestEnemyBoundary" FORCE
TestEnemyBoundary:
    rep #$20
    lda.w wArmyEnemyTroopX,x
    bit.w #$8000
    bne TestEnemyBoundaryAt11
    cmp.w wArmyEnemyLimit
    bcc TestEnemyBoundaryAt11
    bne TestEnemyBoundaryAt16
TestEnemyBoundaryAt11:
    lda.w wArmyEnemyLimit
    bra TestEnemyBoundaryAt19
TestEnemyBoundaryAt16:
    lda.w #$0000
TestEnemyBoundaryAt19:
    rts
    sep #$20
TestEnemyBoundaryEnd:
.ENDS

; Compute signed horizontal distances to group zero.
; Store sign and magnitude separately.
.BANK 3 SLOT 0
.ORG $883C
.SECTION "RecordPartyGroupSpacing" FORCE
RecordPartyGroupSpacing:
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2D
    lda.b $2D
    jsr.w PartyGroupCenter
    ldx.b armyMeanX
    stx.b $2E
    stz.w wArmyPartyGroupDelta
    stz.w $6EE4
    ldx.w #$0002
RecordPartyGroupSpacingLoop19:
    phx
    inc.b $2D
    dec.b $2C
    beq RecordPartyGroupSpacingAt4A
    stz.w wArmyPartyGroupDelta,x
    lda.b $2D
    jsr.w PartyGroupCenter
    plx
    rep #$20
    lda.b armyMeanX
    sec
    sbc.b $2E
    sta.b $30
    bcs RecordPartyGroupSpacingAt3F
    lda.w #$0000
    sec
    sbc.b $30
    sta.b $30
    inc.w wArmyPartyGroupDelta,x
RecordPartyGroupSpacingAt3F:
    sep #$20
    lda.b $30
    sta.w $6EE4,x
    inx
    inx
    bra RecordPartyGroupSpacingLoop19
RecordPartyGroupSpacingAt4A:
    plx
    rts
RecordPartyGroupSpacingEnd:
.ENDS

; Prepare the equivalent opposing offsets.
.BANK 3 SLOT 0
.ORG $8888
.SECTION "RecordEnemyGroupSpacing" FORCE
RecordEnemyGroupSpacing:
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2D
    lda.b $2D
    jsr.w EnemyGroupCenter
    ldx.b armyMeanX
    stx.b $2E
    stz.w wArmyEnemyGroupDelta
    stz.w $7E71
    ldx.w #$0002
RecordEnemyGroupSpacingLoop19:
    phx
    inc.b $2D
    dec.b $2C
    beq RecordEnemyGroupSpacingAt4A
    stz.w wArmyEnemyGroupDelta,x
    lda.b $2D
    jsr.w EnemyGroupCenter
    plx
    rep #$20
    lda.b armyMeanX
    sec
    sbc.b $2E
    sta.b $30
    bcs RecordEnemyGroupSpacingAt3F
    lda.w #$0000
    sec
    sbc.b $30
    sta.b $30
    inc.w wArmyEnemyGroupDelta,x
RecordEnemyGroupSpacingAt3F:
    sep #$20
    lda.b $30
    sta.w $7E71,x
    inx
    inx
    bra RecordEnemyGroupSpacingLoop19
RecordEnemyGroupSpacingAt4A:
    plx
    rts
RecordEnemyGroupSpacingEnd:
.ENDS

; Record each active member's distance from its group mean.
.BANK 3 SLOT 0
.ORG $88D4
.SECTION "RecordPartyTroopSpacing" FORCE
RecordPartyTroopSpacing:
    stz.b $2F
    ldy.w #$0000
    lda.w wArmyPartyGroups
    sta.b $2C
RecordPartyTroopSpacingLoop0A:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
    lda.b $2F
    jsr.w PartyGroupCenter
RecordPartyTroopSpacingLoop15:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    bne RecordPartyTroopSpacingAt26
    jmp.w RecordPartyTroopSpacingAt69
RecordPartyTroopSpacingAt26:
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
RecordPartyTroopSpacingLoop2E:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne RecordPartyTroopSpacingAt60
    dec.b $30
    bit.b #$60
    bne RecordPartyTroopSpacingAt60
    rep #$20
    stz.b $32
    lda.w wArmyPartyTroopX,x
    sec
    sbc.b armyMeanX
    bcs RecordPartyTroopSpacingAt56
    inc.b $32
    lda.b armyMeanX
    sec
    sbc.w wArmyPartyTroopX,x
RecordPartyTroopSpacingAt56:
    sep #$20
    sta.w wArmyPartyXDistance,x
    lda.b $32
    sta.w wArmyPartyXSign,x
RecordPartyTroopSpacingAt60:
    ply
    iny
    lda.b $30
    beq RecordPartyTroopSpacingAt69
    jmp.w RecordPartyTroopSpacingLoop2E
RecordPartyTroopSpacingAt69:
    ply
    iny
    dec.b $2E
    beq RecordPartyTroopSpacingAt72
    jmp.w RecordPartyTroopSpacingLoop15
RecordPartyTroopSpacingAt72:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq RecordPartyTroopSpacingAt7F
    jmp.w RecordPartyTroopSpacingLoop0A
RecordPartyTroopSpacingAt7F:
    rts
RecordPartyTroopSpacingEnd:
.ENDS

; Save the opposing sign and magnitude at offsets 13..14.
.BANK 3 SLOT 0
.ORG $8954
.SECTION "RecordEnemyTroopSpacing" FORCE
RecordEnemyTroopSpacing:
    stz.b $2F
    ldy.w #$0000
    lda.w wArmyEnemyGroups
    sta.b $2C
RecordEnemyTroopSpacingLoop0A:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
    lda.b $2F
    jsr.w EnemyGroupCenter
RecordEnemyTroopSpacingLoop15:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    bne RecordEnemyTroopSpacingAt26
    jmp.w RecordEnemyTroopSpacingAt69
RecordEnemyTroopSpacingAt26:
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
RecordEnemyTroopSpacingLoop2E:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne RecordEnemyTroopSpacingAt60
    dec.b $30
    bit.b #$60
    bne RecordEnemyTroopSpacingAt60
    rep #$20
    stz.b $32
    lda.w wArmyEnemyTroopX,x
    sec
    sbc.b armyMeanX
    bcs RecordEnemyTroopSpacingAt56
    inc.b $32
    lda.b armyMeanX
    sec
    sbc.w wArmyEnemyTroopX,x
RecordEnemyTroopSpacingAt56:
    sep #$20
    sta.w wArmyEnemyXDistance,x
    lda.b $32
    sta.w wArmyEnemyXSign,x
RecordEnemyTroopSpacingAt60:
    ply
    iny
    lda.b $30
    beq RecordEnemyTroopSpacingAt69
    jmp.w RecordEnemyTroopSpacingLoop2E
RecordEnemyTroopSpacingAt69:
    ply
    iny
    dec.b $2E
    beq RecordEnemyTroopSpacingAt72
    jmp.w RecordEnemyTroopSpacingLoop15
RecordEnemyTroopSpacingAt72:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq RecordEnemyTroopSpacingAt7F
    jmp.w RecordEnemyTroopSpacingLoop0A
RecordEnemyTroopSpacingAt7F:
    rts
RecordEnemyTroopSpacingEnd:
.ENDS

; Clear field two for all 40 party slots.
.BANK 3 SLOT 0
.ORG $89D4
.SECTION "ClearPartyTroopMarks" FORCE
ClearPartyTroopMarks:
    phx
    ldx.w #$0000
ClearPartyTroopMarksLoop04:
    stz.w wArmyPartyMarks,x
    jsr.w NextArmyTroop
    sep #$20
    cpx.w #$0690
    bcc ClearPartyTroopMarksLoop04
    plx
    rts
ClearPartyTroopMarksEnd:
.ENDS

; Clear field two for all 40 enemy slots.
.BANK 3 SLOT 0
.ORG $89E7
.SECTION "ClearEnemyTroopMarks" FORCE
ClearEnemyTroopMarks:
    phx
    ldx.w #$0000
ClearEnemyTroopMarksLoop04:
    stz.w wArmyEnemyMarks,x
    jsr.w NextArmyTroop
    sep #$20
    cpx.w #$0690
    bcc ClearEnemyTroopMarksLoop04
    plx
    rts
ClearEnemyTroopMarksEnd:
.ENDS

; Keep only bit 04 of each party mark byte.
.BANK 3 SLOT 0
.ORG $89FA
.SECTION "KeepPartyMarkFour" FORCE
KeepPartyMarkFour:
    phx
    ldx.w #$0000
KeepPartyMarkFourLoop04:
    lda.w wArmyPartyMarks,x
    and.b #$04
    sta.w wArmyPartyMarks,x
    jsr.w NextArmyTroop
    sep #$20
    cpx.w #$0690
    bcc KeepPartyMarkFourLoop04
    plx
    rts
KeepPartyMarkFourEnd:
.ENDS

; Keep only bit 04 of each opposing mark byte.
.BANK 3 SLOT 0
.ORG $8A12
.SECTION "KeepEnemyMarkFour" FORCE
KeepEnemyMarkFour:
    phx
    ldx.w #$0000
KeepEnemyMarkFourLoop04:
    lda.w wArmyEnemyMarks,x
    and.b #$04
    sta.w wArmyEnemyMarks,x
    jsr.w NextArmyTroop
    sep #$20
    cpx.w #$0690
    bcc KeepEnemyMarkFourLoop04
    plx
    rts
KeepEnemyMarkFourEnd:
.ENDS
