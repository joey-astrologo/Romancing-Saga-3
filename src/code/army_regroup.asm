; Map the squad in A to its containing group index.
.BANK 3 SLOT 0
.ORG $8418
.SECTION "FindPartyArmyGroup" FORCE
FindPartyArmyGroup:
    sta.b $32
    stz.b $34
    lda.w wArmyPartyGroups
    sta.b $35
    ldy.w #$0000
    sty.b $36
FindPartyArmyGroupLoop0E:
    ldy.b $36
    lda.w wArmyPartyGroupSize,y
    sta.b $33
FindPartyArmyGroupLoop15:
    lda.w wArmyPartySquadIDs,y
    cmp.b $32
    beq FindPartyArmyGroupAt33
    iny
    dec.b $33
    bne FindPartyArmyGroupLoop15
    rep #$20
    lda.b $36
    clc
    adc.w #$0013
    sta.b $36
    sep #$20
    inc.b $34
    dec.b $35
    bne FindPartyArmyGroupLoop0E
FindPartyArmyGroupAt33:
    lda.b $34
    rts
FindPartyArmyGroupEnd:
.ENDS

; Remove empty squads and sum remaining membership.
; Drop depleted groups and report cause bits 01, 02 and 04 in 36.
.BANK 3 SLOT 0
.ORG $844E
.SECTION "CompactPartyArmyGroups" FORCE
CompactPartyArmyGroups:
    phx
    lda.w wArmyPartyGroups
    sta.b $2C
    stz.b $2D
    ldy.w #$0000
    sty.b $30
    sty.b $36
CompactPartyArmyGroupsLoop0F:
    ldy.b $30
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
    ldx.w #$0000
    stx.b $32
    stx.b $34
CompactPartyArmyGroupsLoop1D:
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    bne CompactPartyArmyGroupsAt2F
    ldx.b $30
    dec.w wArmyPartyGroupSize,x
    bra CompactPartyArmyGroupsAt45
CompactPartyArmyGroupsAt2F:
    clc
    adc.b $34
    sta.b $34
    rep #$20
    lda.b $30
    clc
    adc.b $32
    tax
    sep #$20
    lda.b armyFactor
    sta.w wArmyPartySquadIDs,x
    inc.b $32
CompactPartyArmyGroupsAt45:
    iny
    dec.b $2E
    bne CompactPartyArmyGroupsLoop1D
    lda.b $32
    beq CompactPartyArmyGroupsAt7D
    ldy.b $30
    lda.w $6CFB,y
    cmp.b $34
    bcs CompactPartyArmyGroupsAt81
    lda.w $6CFC,y
    cmp.b $34
    bcs CompactPartyArmyGroupsAt85
    lda.w $6CFB,y
    clc
    adc.w $6CFC,y
    cmp.b $34
    bcs CompactPartyArmyGroupsAt85
    rep #$20
    lda.b $30
    clc
    adc.w #$0013
    sta.b $30
    sep #$20
    inc.b $2D
CompactPartyArmyGroupsLoop77:
    dec.b $2C
    bne CompactPartyArmyGroupsLoop0F
    bra CompactPartyArmyGroupsAtAF
CompactPartyArmyGroupsAt7D:
    lda.b #$01
    bra CompactPartyArmyGroupsAt87
CompactPartyArmyGroupsAt81:
    lda.b #$02
    bra CompactPartyArmyGroupsAt87
CompactPartyArmyGroupsAt85:
    lda.b #$04
CompactPartyArmyGroupsAt87:
    tsb.b $36
    ldx.b $30
    dec.w wArmyPartyGroups
    lda.w wArmyPartyGroups
    cmp.b $2D
    beq CompactPartyArmyGroupsAtAF
    sec
    sbc.b $2D
    sta.b $2E
CompactPartyArmyGroupsLoop9A:
    lda.b #$13
    sta.b $32
CompactPartyArmyGroupsLoop9E:
    lda.w $6D0D,x
    sta.w wArmyPartyGroupSize,x
    inx
    dec.b $32
    bne CompactPartyArmyGroupsLoop9E
    dec.b $2E
    bne CompactPartyArmyGroupsLoop9A
    bra CompactPartyArmyGroupsLoop77
CompactPartyArmyGroupsAtAF:
    plx
    rts
CompactPartyArmyGroupsEnd:
.ENDS

; Search the opposing group list.
.BANK 3 SLOT 0
.ORG $84FF
.SECTION "FindEnemyArmyGroup" FORCE
FindEnemyArmyGroup:
    sta.b $32
    stz.b $34
    lda.w wArmyEnemyGroups
    sta.b $35
    ldy.w #$0000
    sty.b $36
FindEnemyArmyGroupLoop0E:
    ldy.b $36
    lda.w wArmyEnemyGroupSize,y
    sta.b $33
FindEnemyArmyGroupLoop15:
    lda.w wArmyEnemySquadIDs,y
    cmp.b $32
    beq FindEnemyArmyGroupAt33
    iny
    dec.b $33
    bne FindEnemyArmyGroupLoop15
    rep #$20
    lda.b $36
    clc
    adc.w #$0013
    sta.b $36
    sep #$20
    inc.b $34
    dec.b $35
    bne FindEnemyArmyGroupLoop0E
FindEnemyArmyGroupAt33:
    lda.b $34
    rts
FindEnemyArmyGroupEnd:
.ENDS

; Pack surviving enemy squad IDs in place and shift later
; 19-byte rows over a removed group.
.BANK 3 SLOT 0
.ORG $8535
.SECTION "CompactEnemyArmyGroups" FORCE
CompactEnemyArmyGroups:
    phx
    lda.w wArmyEnemyGroups
    sta.b $2C
    stz.b $2D
    ldy.w #$0000
    sty.b $30
    sty.b $36
CompactEnemyArmyGroupsLoop0F:
    ldy.b $30
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
    ldx.w #$0000
    stx.b $32
    stx.b $34
CompactEnemyArmyGroupsLoop1D:
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    bne CompactEnemyArmyGroupsAt2F
    ldx.b $30
    dec.w wArmyEnemyGroupSize,x
    bra CompactEnemyArmyGroupsAt45
CompactEnemyArmyGroupsAt2F:
    clc
    adc.b $34
    sta.b $34
    rep #$20
    lda.b $30
    clc
    adc.b $32
    tax
    sep #$20
    lda.b armyFactor
    sta.w wArmyEnemySquadIDs,x
    inc.b $32
CompactEnemyArmyGroupsAt45:
    iny
    dec.b $2E
    bne CompactEnemyArmyGroupsLoop1D
    lda.b $32
    beq CompactEnemyArmyGroupsAt7D
    ldy.b $30
    lda.w $7C88,y
    cmp.b $34
    bcs CompactEnemyArmyGroupsAt81
    lda.w $7C89,y
    cmp.b $34
    bcs CompactEnemyArmyGroupsAt85
    lda.w $7C88,y
    clc
    adc.w $7C89,y
    cmp.b $34
    bcs CompactEnemyArmyGroupsAt85
    rep #$20
    lda.b $30
    clc
    adc.w #$0013
    sta.b $30
    sep #$20
    inc.b $2D
CompactEnemyArmyGroupsLoop77:
    dec.b $2C
    bne CompactEnemyArmyGroupsLoop0F
    bra CompactEnemyArmyGroupsAtAF
CompactEnemyArmyGroupsAt7D:
    lda.b #$01
    bra CompactEnemyArmyGroupsAt87
CompactEnemyArmyGroupsAt81:
    lda.b #$02
    bra CompactEnemyArmyGroupsAt87
CompactEnemyArmyGroupsAt85:
    lda.b #$04
CompactEnemyArmyGroupsAt87:
    tsb.b $36
    ldx.b $30
    dec.w wArmyEnemyGroups
    lda.w wArmyEnemyGroups
    cmp.b $2D
    beq CompactEnemyArmyGroupsAtAF
    sec
    sbc.b $2D
    sta.b $2E
CompactEnemyArmyGroupsLoop9A:
    lda.b #$13
    sta.b $32
CompactEnemyArmyGroupsLoop9E:
    lda.w $7C9A,x
    sta.w wArmyEnemyGroupSize,x
    inx
    dec.b $32
    bne CompactEnemyArmyGroupsLoop9E
    dec.b $2E
    bne CompactEnemyArmyGroupsLoop9A
    bra CompactEnemyArmyGroupsLoop77
CompactEnemyArmyGroupsAtAF:
    plx
    rts
CompactEnemyArmyGroupsEnd:
.ENDS

; Traverse every group, recording the first subtotal at 34
; and 36. Count members only after filtering E0 flags.
.BANK 3 SLOT 0
.ORG $85E6
.SECTION "MeasurePartyResolve" FORCE
MeasurePartyResolve:
    ldy.w #$0000
    sty.b $34
    sty.b $36
    sty.b $38
    stz.b $2F
    lda.w wArmyPartyGroups
    sta.b $2C
    bne MeasurePartyResolveAt15
    jmp.w ShowPartyResolve
MeasurePartyResolveAt15:
    phy
    lda.w wArmyPartyGroupSize,y
    sta.b $2E
MeasurePartyResolveLoop1B:
    phy
    lda.w wArmyPartySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyPartyListCount,x
    sta.b $30
    beq MeasurePartyResolveAt5F
    rep #$20
    lda.w wArmyPartyListStart,x
    tay
    sep #$20
MeasurePartyResolveLoop31:
    phy
    lda.w wArmyPartyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyPartyTroop,x
    bit.b #$80
    bne MeasurePartyResolveAt59
    dec.b $30
    bit.b #$60
    bne MeasurePartyResolveAt59
    inc.b $35
    lda.b #$00
    xba
    lda.w wArmyPartyResolve,x
    jsr.w ModifyPartyResolve
    rep #$20
    clc
    adc.b $38
    sta.b $38
    sep #$20
MeasurePartyResolveAt59:
    ply
    iny
    lda.b $30
    bne MeasurePartyResolveLoop31
MeasurePartyResolveAt5F:
    ply
    iny
    dec.b $2E
    bne MeasurePartyResolveLoop1B
    lda.b $2F
    bne MeasurePartyResolveAt71
    lda.b $35
    sta.b $34
    ldx.b $38
    stx.b $36
MeasurePartyResolveAt71:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq ShowPartyResolve
    jmp.w MeasurePartyResolveAt15
MeasurePartyResolveEnd:
.ENDS

; Divide by the first group's eligible count and adjust.
; Position six indicators from the right, capped at F0.
.BANK 3 SLOT 0
.ORG $8664
.SECTION "ShowPartyResolve" FORCE
ShowPartyResolve:
    ldx.b $36
    stx.b armyDividend
    lda.b $34
    sta.w $6CD7
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    jsr.w AdjustPartyResolve
    sta.w $6CD5
    sta.b $71
    stz.b armyDividend
    lda.b #$80
    bit.b armyState
    bne ShowPartyResolveAt61
    ldx.w #$02A8
    stx.b armyDivisor
    jsr.w DivideArmyWords
    lda.b #$60
    sec
    sbc.b armyQuotient
    sta.b $2C
    lda.b #$F0
    sec
    sbc.b $2C
    sta.b $2C
    stz.b $2D
    ldx.w #$0004
    rep #$20
    lda.w #$0006
    sta.b $2E
ShowPartyResolveLoop42:
    lda.b $2C
    cmp.w #$00F0
    bcc ShowPartyResolveAt4C
    lda.w #$00F0
ShowPartyResolveAt4C:
    sep #$20
    sta.w wArmyOam,x
    rep #$20
    clc
    adc.w #$0010
    sta.b $2C
    inx
    inx
    inx
    inx
    dec.b $2E
    bne ShowPartyResolveLoop42
ShowPartyResolveAt61:
    sep #$20
    rts
ShowPartyResolveEnd:
.ENDS

; Enemy count adds squad size before testing individual
; flags. Only eligible troops contribute to the numerator.
.BANK 3 SLOT 0
.ORG $86C8
.SECTION "MeasureEnemyResolve" FORCE
MeasureEnemyResolve:
    ldy.w #$0000
    sty.b $34
    sty.b $36
    sty.b $38
    stz.b $2F
    lda.w wArmyEnemyGroups
    sta.b $2C
    bne MeasureEnemyResolveAt15
    jmp.w ShowEnemyResolve
MeasureEnemyResolveAt15:
    phy
    lda.w wArmyEnemyGroupSize,y
    sta.b $2E
MeasureEnemyResolveLoop1B:
    phy
    lda.w wArmyEnemySquadIDs,y
    jsr.w IndexArmySquad
    lda.w wArmyEnemyListCount,x
    sta.b $30
    beq MeasureEnemyResolveAt62
    clc
    adc.b $35
    sta.b $35
    rep #$20
    lda.w wArmyEnemyListStart,x
    tay
    sep #$20
MeasureEnemyResolveLoop36:
    phy
    lda.w wArmyEnemyRoster,y
    jsr.w IndexArmyTroop
    lda.w wArmyEnemyTroop,x
    bit.b #$80
    bne MeasureEnemyResolveAt5C
    dec.b $30
    bit.b #$60
    bne MeasureEnemyResolveAt5C
    lda.b #$00
    xba
    lda.w wArmyEnemyResolve,x
    jsr.w ModifyEnemyResolve
    rep #$20
    clc
    adc.b $38
    sta.b $38
    sep #$20
MeasureEnemyResolveAt5C:
    ply
    iny
    lda.b $30
    bne MeasureEnemyResolveLoop36
MeasureEnemyResolveAt62:
    ply
    iny
    dec.b $2E
    bne MeasureEnemyResolveLoop1B
    lda.b $2F
    bne MeasureEnemyResolveAt74
    lda.b $35
    sta.b $34
    ldx.b $38
    stx.b $36
MeasureEnemyResolveAt74:
    inc.b $2F
    ply
    jsr.w NextArmyGroup
    dec.b $2C
    beq ShowEnemyResolve
    jmp.w MeasureEnemyResolveAt15
MeasureEnemyResolveEnd:
.ENDS

; Scale and position six objects from the left, clipping at zero.
.BANK 3 SLOT 0
.ORG $8749
.SECTION "ShowEnemyResolve" FORCE
ShowEnemyResolve:
    ldx.b $36
    stx.b armyDividend
    lda.b $34
    sta.w $6CDB
    sta.b armyMultiplier
    jsr.w DivideArmyByte
    lda.b armyQuotient
    jsr.w AdjustEnemyResolve
    sta.w $6CD9
    sta.b $71
    stz.b armyDividend
    lda.b #$80
    bit.b armyState
    bne ShowEnemyResolveAt66
    ldx.w #$02A8
    stx.b armyDivisor
    jsr.w DivideArmyWords
    lda.b #$60
    sec
    sbc.b armyQuotient
    sta.b $2C
    lda.b #$00
    clc
    adc.b $2C
    sta.b $2C
    stz.b $2D
    ldx.w #$001C
    rep #$20
    lda.w #$0006
    sta.b $2E
ShowEnemyResolveLoop42:
    lda.b $2C
    bit.w #$8000
    bne ShowEnemyResolveAt4E
    cmp.w #$0000
    bcs ShowEnemyResolveAt51
ShowEnemyResolveAt4E:
    lda.w #$0000
ShowEnemyResolveAt51:
    sep #$20
    sta.w wArmyOam,x
    rep #$20
    sec
    sbc.w #$0010
    sta.b $2C
    inx
    inx
    inx
    inx
    dec.b $2E
    bne ShowEnemyResolveLoop42
ShowEnemyResolveAt66:
    sep #$20
    rts
ShowEnemyResolveEnd:
.ENDS
