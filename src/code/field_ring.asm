; Shared early exit immediately before the east entry.
.BANK 0 SLOT 0
.ORG $8993
.SECTION "ReturnUnchangedFieldX" FORCE
ReturnUnchangedFieldX:
    rts
ReturnUnchangedFieldXEnd:
.ENDS

; Compare the low five tile bits with the ring. Move three
; anchors, toggle screen bit 0400 at each wrap, then copy
; the new right edge unless sprite mode inhibits writes.
.BANK 0 SLOT 0
.ORG $8994
.SECTION "ShiftPrimaryEast" FORCE
ShiftPrimaryEast:
    lda.w wScrollPositions
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft
    beq ReturnUnchangedFieldX
    lda.w wLayerNW
    inc a
    bit.b #$1F
    bne ShiftPrimaryEastAt20
    lda.w wLayerNWHi
    eor.b #$04
    sta.w wLayerNWHi
    lda.w wLayerNW
    and.b #$E0
ShiftPrimaryEastAt20:
    sta.w wLayerNW
    lda.w wLayerRingLeft
    inc a
    and.b #$1F
    sta.w wLayerRingLeft
    lda.w wLayerNE
    inc a
    bit.b #$1F
    bne ShiftPrimaryEastAt41
    lda.w wLayerNEHi
    eor.b #$04
    sta.w wLayerNEHi
    lda.w wLayerNE
    and.b #$E0
ShiftPrimaryEastAt41:
    sta.w wLayerNE
    lda.w wLayerRingRight
    inc a
    and.b #$1F
    sta.w wLayerRingRight
    lda.w wLayerSW
    inc a
    bit.b #$1F
    bne ShiftPrimaryEastAt62
    lda.w wLayerSWHi
    eor.b #$04
    sta.w wLayerSWHi
    lda.w wLayerSW
    and.b #$E0
ShiftPrimaryEastAt62:
    sta.w wLayerSW
    lda.w wLayerRingLowerX
    inc a
    and.b #$1F
    sta.w wLayerRingLowerX
    inc.w wLayerLeft
    inc.w wLayerRight
    inc.w wLayerLowerColumn
    lda.w wLayerLeft
    cmp.w wMapWidth
    bcc ShiftPrimaryEastAt82
    stz.w wLayerLeft
ShiftPrimaryEastAt82:
    lda.w wLayerRight
    cmp.w wMapWidth
    bcc ShiftPrimaryEastAt8D
    stz.w wLayerRight
ShiftPrimaryEastAt8D:
    lda.w wLayerLowerColumn
    cmp.w wMapWidth
    bcc ShiftPrimaryEastAt98
    stz.w wLayerLowerColumn
ShiftPrimaryEastAt98:
    lda.w wReservedSpriteMode
    bne ShiftPrimaryEastAtA0
    jsr.w CopyPrimaryRight
ShiftPrimaryEastAtA0:
    rts
ShiftPrimaryEastLoopA1:
    rts
ShiftPrimaryEastEnd:
.ENDS

; Borrow into the page bit at column zero. The three source
; columns wrap independently by map width.
.BANK 0 SLOT 0
.ORG $8A36
.SECTION "ShiftPrimaryWest" FORCE
ShiftPrimaryWest:
    lda.w wScrollPositions
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft
    beq ShiftPrimaryEastLoopA1
    lda.w wLayerRingLeft
    dec a
    and.b #$1F
    sta.w wLayerRingLeft
    cmp.b #$1F
    bne ShiftPrimaryWestAt2C
    lda.w wLayerNWHi
    eor.b #$04
    sta.w wLayerNWHi
    lda.w wLayerNW
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNW
    bra ShiftPrimaryWestAt2F
ShiftPrimaryWestAt2C:
    dec.w wLayerNW
ShiftPrimaryWestAt2F:
    lda.w wLayerRingRight
    dec a
    and.b #$1F
    sta.w wLayerRingRight
    cmp.b #$1F
    bne ShiftPrimaryWestAt50
    lda.w wLayerNEHi
    eor.b #$04
    sta.w wLayerNEHi
    lda.w wLayerNE
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNE
    bra ShiftPrimaryWestAt53
ShiftPrimaryWestAt50:
    dec.w wLayerNE
ShiftPrimaryWestAt53:
    lda.w wLayerRingLowerX
    dec a
    and.b #$1F
    sta.w wLayerRingLowerX
    cmp.b #$1F
    bne ShiftPrimaryWestAt74
    lda.w wLayerSWHi
    eor.b #$04
    sta.w wLayerSWHi
    lda.w wLayerSW
    and.b #$E0
    ora.b #$1F
    sta.w wLayerSW
    bra ShiftPrimaryWestAt77
ShiftPrimaryWestAt74:
    dec.w wLayerSW
ShiftPrimaryWestAt77:
    dec.w wLayerLeft
    dec.w wLayerRight
    dec.w wLayerLowerColumn
    lda.w wLayerLeft
    cmp.b #$FF
    bne ShiftPrimaryWestAt8E
    lda.w wMapWidth
    dec a
    sta.w wLayerLeft
ShiftPrimaryWestAt8E:
    lda.w wLayerRight
    cmp.b #$FF
    bne ShiftPrimaryWestAt9C
    lda.w wMapWidth
    dec a
    sta.w wLayerRight
ShiftPrimaryWestAt9C:
    lda.w wLayerLowerColumn
    cmp.b #$FF
    bne ShiftPrimaryWestAtAA
    lda.w wMapWidth
    dec a
    sta.w wLayerLowerColumn
ShiftPrimaryWestAtAA:
    lda.w wReservedSpriteMode
    bne ShiftPrimaryWestAtB2
    jsr.w CopyPrimaryLeft
ShiftPrimaryWestAtB2:
    rts
ShiftPrimaryWestLoopB3:
    rts
ShiftPrimaryWestEnd:
.ENDS

; Subtract 0020 within each 03E0 row field. Wrap the map
; rows separately and redraw at the new NW.
.BANK 0 SLOT 0
.ORG $8AEA
.SECTION "ShiftPrimaryNorth" FORCE
ShiftPrimaryNorth:
    lda.w wScrollPrimaryY
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingTop
    beq ShiftPrimaryWestLoopB3
    lda.w wLayerRingTop
    dec a
    and.b #$1F
    sta.w wLayerRingTop
    cmp.b #$1F
    bne ShiftPrimaryNorthAt2A
    rep #$20
    lda.w wLayerNW
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerNW
    sep #$20
    bra ShiftPrimaryNorthAt38
ShiftPrimaryNorthAt2A:
    rep #$20
    lda.w wLayerNW
    sec
    sbc.w #$0020
    sta.w wLayerNW
    sep #$20
ShiftPrimaryNorthAt38:
    lda.w wLayerRingRightY
    dec a
    and.b #$1F
    sta.w wLayerRingRightY
    cmp.b #$1F
    bne ShiftPrimaryNorthAt57
    rep #$20
    lda.w wLayerNE
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerNE
    sep #$20
    bra ShiftPrimaryNorthAt65
ShiftPrimaryNorthAt57:
    rep #$20
    lda.w wLayerNE
    sec
    sbc.w #$0020
    sta.w wLayerNE
    sep #$20
ShiftPrimaryNorthAt65:
    lda.w wLayerRingBottom
    dec a
    and.b #$1F
    sta.w wLayerRingBottom
    cmp.b #$1F
    bne ShiftPrimaryNorthAt84
    rep #$20
    lda.w wLayerSW
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerSW
    sep #$20
    bra ShiftPrimaryNorthAt92
ShiftPrimaryNorthAt84:
    rep #$20
    lda.w wLayerSW
    sec
    sbc.w #$0020
    sta.w wLayerSW
    sep #$20
ShiftPrimaryNorthAt92:
    dec.w wLayerTop
    dec.w wLayerRightRow
    dec.w wLayerBottom
    lda.w wLayerTop
    cmp.b #$FF
    bne ShiftPrimaryNorthAtA9
    lda.w wMapHeight
    dec a
    sta.w wLayerTop
ShiftPrimaryNorthAtA9:
    lda.w wLayerRightRow
    cmp.b #$FF
    bne ShiftPrimaryNorthAtB7
    lda.w wMapHeight
    dec a
    sta.w wLayerRightRow
ShiftPrimaryNorthAtB7:
    lda.w wLayerBottom
    cmp.b #$FF
    bne ShiftPrimaryNorthAtC5
    lda.w wMapHeight
    dec a
    sta.w wLayerBottom
ShiftPrimaryNorthAtC5:
    lda.w wReservedSpriteMode
    bne ShiftPrimaryNorthAtCD
    jsr.w CopyPrimaryTop
ShiftPrimaryNorthAtCD:
    rts
ShiftPrimaryNorthLoopCE:
    rts
ShiftPrimaryNorthEnd:
.ENDS

; Advance NW, NE and SW. Only the bottom strip is dirty.
.BANK 0 SLOT 0
.ORG $8BB9
.SECTION "ShiftPrimarySouth" FORCE
ShiftPrimarySouth:
    lda.w wScrollPrimaryY
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingTop
    beq ShiftPrimaryNorthLoopCE
    lda.w wLayerRingTop
    inc a
    and.b #$1F
    sta.w wLayerRingTop
    bne ShiftPrimarySouthAt25
    rep #$20
    lda.w wLayerNW
    and.w #$FC1F
    sta.w wLayerNW
    sep #$20
    bra ShiftPrimarySouthAt33
ShiftPrimarySouthAt25:
    rep #$20
    lda.w wLayerNW
    clc
    adc.w #$0020
    sta.w wLayerNW
    sep #$20
ShiftPrimarySouthAt33:
    lda.w wLayerRingRightY
    inc a
    and.b #$1F
    sta.w wLayerRingRightY
    bne ShiftPrimarySouthAt4D
    rep #$20
    lda.w wLayerNE
    and.w #$FC1F
    sta.w wLayerNE
    sep #$20
    bra ShiftPrimarySouthAt5B
ShiftPrimarySouthAt4D:
    rep #$20
    lda.w wLayerNE
    clc
    adc.w #$0020
    sta.w wLayerNE
    sep #$20
ShiftPrimarySouthAt5B:
    lda.w wLayerRingBottom
    inc a
    and.b #$1F
    sta.w wLayerRingBottom
    bne ShiftPrimarySouthAt75
    rep #$20
    lda.w wLayerSW
    and.w #$FC1F
    sta.w wLayerSW
    sep #$20
    bra ShiftPrimarySouthAt83
ShiftPrimarySouthAt75:
    rep #$20
    lda.w wLayerSW
    clc
    adc.w #$0020
    sta.w wLayerSW
    sep #$20
ShiftPrimarySouthAt83:
    inc.w wLayerTop
    inc.w wLayerRightRow
    inc.w wLayerBottom
    lda.w wLayerTop
    cmp.w wMapHeight
    bcc ShiftPrimarySouthAt97
    stz.w wLayerTop
ShiftPrimarySouthAt97:
    lda.w wLayerRightRow
    cmp.w wMapHeight
    bcc ShiftPrimarySouthAtA2
    stz.w wLayerRightRow
ShiftPrimarySouthAtA2:
    lda.w wLayerBottom
    cmp.w wMapHeight
    bcc ShiftPrimarySouthAtAD
    stz.w wLayerBottom
ShiftPrimarySouthAtAD:
    lda.w wReservedSpriteMode
    bne ShiftPrimarySouthAtB5
    jsr.w CopyPrimaryBottom
ShiftPrimarySouthAtB5:
    rts
ShiftPrimarySouthLoopB6:
    rts
ShiftPrimarySouthEnd:
.ENDS

; Split at the configured row if set. Mode 20 constrains
; the source columns and mode 60 can reset the scroll phase
; when the layer origins coincide.
.BANK 0 SLOT 0
.ORG $8C70
.SECTION "ShiftSecondaryEast" FORCE
ShiftSecondaryEast:
    lda.b dpScrollSplitRow
    beq ShiftSecondaryEastAt07
    jmp.w ShiftUpperEast
ShiftSecondaryEastAt07:
    lda.w wScrollLowerX
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft2
    beq ShiftPrimarySouthLoopB6
    lda.w wLayerNW2
    inc a
    bit.b #$1F
    bne ShiftSecondaryEastAt27
    lda.w wLayerNW2Hi
    eor.b #$04
    sta.w wLayerNW2Hi
    lda.w wLayerNW2
    and.b #$E0
ShiftSecondaryEastAt27:
    sta.w wLayerNW2
    lda.w wLayerRingLeft2
    inc a
    and.b #$1F
    sta.w wLayerRingLeft2
    lda.w wLayerNE2
    inc a
    bit.b #$1F
    bne ShiftSecondaryEastAt48
    lda.w wLayerNE2Hi
    eor.b #$04
    sta.w wLayerNE2Hi
    lda.w wLayerNE2
    and.b #$E0
ShiftSecondaryEastAt48:
    sta.w wLayerNE2
    lda.w wLayerRingRight2
    inc a
    and.b #$1F
    sta.w wLayerRingRight2
    lda.w wLayerSW2
    inc a
    bit.b #$1F
    bne ShiftSecondaryEastAt69
    lda.w wLayerSW2Hi
    eor.b #$04
    sta.w wLayerSW2Hi
    lda.w wLayerSW2
    and.b #$E0
ShiftSecondaryEastAt69:
    sta.w wLayerSW2
    lda.w wLayerRingLowerX2
    inc a
    and.b #$1F
    sta.w wLayerRingLowerX2
    inc.w wLayerLeft2
    inc.w wLayerRight2
    inc.w wLayerLowerColumn2
    lda.w wLayerLeft2
    cmp.w wMapPlaneWidth
    bcc ShiftSecondaryEastAt89
    stz.w wLayerLeft2
ShiftSecondaryEastAt89:
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$20
    bne ShiftSecondaryEastAt9E
    lda.w wLayerLeft2
    cmp.b #$60
    bcc ShiftSecondaryEastAt9E
    lda.b #$5E
    sta.w wLayerLeft2
ShiftSecondaryEastAt9E:
    lda.w wLayerRight2
    cmp.w wMapPlaneWidth
    bcc ShiftSecondaryEastAtA9
    stz.w wLayerRight2
ShiftSecondaryEastAtA9:
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$20
    bne ShiftSecondaryEastAtBE
    lda.w wLayerRight2
    cmp.b #$60
    bcc ShiftSecondaryEastAtBE
    lda.b #$5E
    sta.w wLayerRight2
ShiftSecondaryEastAtBE:
    lda.w wLayerLowerColumn2
    cmp.w wMapPlaneWidth
    bcc ShiftSecondaryEastAtC9
    stz.w wLayerLowerColumn2
ShiftSecondaryEastAtC9:
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$20
    bne ShiftSecondaryEastAtDE
    lda.w wLayerLowerColumn2
    cmp.b #$60
    bcc ShiftSecondaryEastAtDE
    lda.b #$5E
    sta.w wLayerLowerColumn2
ShiftSecondaryEastAtDE:
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$60
    bne ShiftSecondaryEastAtFC
    lda.w wLayerLeft
    cmp.w wLayerLeft2
    bne ShiftSecondaryEastAtFC
    stz.w $D8DD
    rep #$20
    stz.w wScrollSecondaryX
    stz.w $D982
    sep #$20
ShiftSecondaryEastAtFC:
    lda.w wReservedSpriteMode
    bne ShiftSecondaryEastAt104
    jsr.w CopySecondaryRight
ShiftSecondaryEastAt104:
    rts
ShiftSecondaryEastLoop105:
    jmp.w ShiftLowerEast
ShiftSecondaryEastEnd:
.ENDS

; Compare D945 with the upper ring. Even if unchanged,
; check the lower portion through the jump at 8D75.
.BANK 0 SLOT 0
.ORG $8D78
.SECTION "ShiftUpperEast" FORCE
ShiftUpperEast:
    lda.w wScrollUpperX
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft2
    beq ShiftSecondaryEastLoop105
    lda.w wLayerNW2
    inc a
    bit.b #$1F
    bne ShiftUpperEastAt20
    lda.w wLayerNW2Hi
    eor.b #$04
    sta.w wLayerNW2Hi
    lda.w wLayerNW2
    and.b #$E0
ShiftUpperEastAt20:
    sta.w wLayerNW2
    lda.w wLayerRingLeft2
    inc a
    and.b #$1F
    sta.w wLayerRingLeft2
    lda.w wLayerNE2
    inc a
    bit.b #$1F
    bne ShiftUpperEastAt41
    lda.w wLayerNE2Hi
    eor.b #$04
    sta.w wLayerNE2Hi
    lda.w wLayerNE2
    and.b #$E0
ShiftUpperEastAt41:
    sta.w wLayerNE2
    lda.w wLayerRingRight2
    inc a
    and.b #$1F
    sta.w wLayerRingRight2
    inc.w wLayerLeft2
    inc.w wLayerRight2
    lda.w wLayerLeft2
    cmp.w wMapPlaneWidth
    bcc ShiftUpperEastAt5E
    stz.w wLayerLeft2
ShiftUpperEastAt5E:
    lda.w wLayerRight2
    cmp.w wMapPlaneWidth
    bcc ShiftUpperEastAt69
    stz.w wLayerRight2
ShiftUpperEastAt69:
    lda.w wReservedSpriteMode
    bne ShiftUpperEastAt71
    jsr.w CopyUpperRightEdge
ShiftUpperEastAt71:
    bra ShiftLowerEast
ShiftUpperEastLoop73:
    rts
ShiftUpperEastEnd:
.ENDS

; Advance the SW corner and both split anchors under D943.
.BANK 0 SLOT 0
.ORG $8DEC
.SECTION "ShiftLowerEast" FORCE
ShiftLowerEast:
    lda.w wScrollLowerX
    lsr a
    lsr a
    lsr a
    cmp.w wSplitRingLeft
    beq ShiftUpperEastLoop73
    lda.w wLayerSW2
    inc a
    bit.b #$1F
    bne ShiftLowerEastAt20
    lda.w wLayerSW2Hi
    eor.b #$04
    sta.w wLayerSW2Hi
    lda.w wLayerSW2
    and.b #$E0
ShiftLowerEastAt20:
    sta.w wLayerSW2
    lda.w wLayerRingLowerX2
    inc a
    and.b #$1F
    sta.w wLayerRingLowerX2
    lda.w wSplitNW
    inc a
    bit.b #$1F
    bne ShiftLowerEastAt41
    lda.w wSplitNWHi
    eor.b #$04
    sta.w wSplitNWHi
    lda.w wSplitNW
    and.b #$E0
ShiftLowerEastAt41:
    sta.w wSplitNW
    lda.w wSplitRingLeft
    inc a
    and.b #$1F
    sta.w wSplitRingLeft
    lda.w wSplitNE
    inc a
    bit.b #$1F
    bne ShiftLowerEastAt62
    lda.w wSplitNEHi
    eor.b #$04
    sta.w wSplitNEHi
    lda.w wSplitNE
    and.b #$E0
ShiftLowerEastAt62:
    sta.w wSplitNE
    lda.w wSplitRingRight
    inc a
    and.b #$1F
    sta.w wSplitRingRight
    inc.w wLayerLowerColumn2
    inc.w wSplitLeft
    inc.w wSplitRight
    lda.w wLayerLowerColumn2
    cmp.w wMapPlaneWidth
    bcc ShiftLowerEastAt82
    stz.w wLayerLowerColumn2
ShiftLowerEastAt82:
    lda.w wSplitLeft
    cmp.w wMapPlaneWidth
    bcc ShiftLowerEastAt8D
    stz.w wSplitLeft
ShiftLowerEastAt8D:
    lda.w wSplitRight
    cmp.w wMapPlaneWidth
    bcc ShiftLowerEastAt98
    stz.w wSplitRight
ShiftLowerEastAt98:
    lda.w wReservedSpriteMode
    bne ShiftLowerEastAtA0
    jsr.w CopyLowerRightEdge
ShiftLowerEastAtA0:
    rts
ShiftLowerEastLoopA1:
    rts
ShiftLowerEastEnd:
.ENDS

; Mode 20 wraps to column one. Process the two halves
; independently when a split is active.
.BANK 0 SLOT 0
.ORG $8E8E
.SECTION "ShiftSecondaryWest" FORCE
ShiftSecondaryWest:
    lda.b dpScrollSplitRow
    beq ShiftSecondaryWestAt07
    jmp.w ShiftUpperWest
ShiftSecondaryWestAt07:
    lda.w wScrollLowerX
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft2
    beq ShiftLowerEastLoopA1
    lda.w wLayerRingLeft2
    dec a
    and.b #$1F
    sta.w wLayerRingLeft2
    cmp.b #$1F
    bne ShiftSecondaryWestAt33
    lda.w wLayerNW2Hi
    eor.b #$04
    sta.w wLayerNW2Hi
    lda.w wLayerNW2
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNW2
    bra ShiftSecondaryWestAt36
ShiftSecondaryWestAt33:
    dec.w wLayerNW2
ShiftSecondaryWestAt36:
    lda.w wLayerRingRight2
    dec a
    and.b #$1F
    sta.w wLayerRingRight2
    cmp.b #$1F
    bne ShiftSecondaryWestAt57
    lda.w wLayerNE2Hi
    eor.b #$04
    sta.w wLayerNE2Hi
    lda.w wLayerNE2
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNE2
    bra ShiftSecondaryWestAt5A
ShiftSecondaryWestAt57:
    dec.w wLayerNE2
ShiftSecondaryWestAt5A:
    lda.w wLayerRingLowerX2
    dec a
    and.b #$1F
    sta.w wLayerRingLowerX2
    cmp.b #$1F
    bne ShiftSecondaryWestAt7B
    lda.w wLayerSW2Hi
    eor.b #$04
    sta.w wLayerSW2Hi
    lda.w wLayerSW2
    and.b #$E0
    ora.b #$1F
    sta.w wLayerSW2
    bra ShiftSecondaryWestAt7E
ShiftSecondaryWestAt7B:
    dec.w wLayerSW2
ShiftSecondaryWestAt7E:
    dec.w wLayerLeft2
    dec.w wLayerRight2
    dec.w wLayerLowerColumn2
    lda.w wLayerLeft2
    cmp.b #$FF
    bne ShiftSecondaryWestAtA5
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$20
    bne ShiftSecondaryWestAt9E
    lda.b #$01
    sta.w wLayerLeft2
    bra ShiftSecondaryWestAtA5
ShiftSecondaryWestAt9E:
    lda.w wMapPlaneWidth
    dec a
    sta.w wLayerLeft2
ShiftSecondaryWestAtA5:
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$60
    bne ShiftSecondaryWestAtC3
    lda.w wLayerLeft
    cmp.w wLayerLeft2
    bne ShiftSecondaryWestAtC3
    stz.w $D8DD
    rep #$20
    stz.w wScrollSecondaryX
    stz.w $D982
    sep #$20
ShiftSecondaryWestAtC3:
    lda.w wLayerRight2
    cmp.b #$FF
    bne ShiftSecondaryWestAtE1
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$20
    bne ShiftSecondaryWestAtDA
    lda.b #$01
    sta.w wLayerRight2
    bra ShiftSecondaryWestAtE1
ShiftSecondaryWestAtDA:
    lda.w wMapPlaneWidth
    dec a
    sta.w wLayerRight2
ShiftSecondaryWestAtE1:
    lda.w wLayerLowerColumn2
    cmp.b #$FF
    bne ShiftSecondaryWestAtFF
    lda.w wMapScrollMode
    and.b #$60
    cmp.b #$20
    bne ShiftSecondaryWestAtF8
    lda.b #$01
    sta.w wLayerLowerColumn2
    bra ShiftSecondaryWestAtFF
ShiftSecondaryWestAtF8:
    lda.w wMapPlaneWidth
    dec a
    sta.w wLayerLowerColumn2
ShiftSecondaryWestAtFF:
    lda.w wReservedSpriteMode
    bne ShiftSecondaryWestAt107
    jsr.w CopySecondaryLeft
ShiftSecondaryWestAt107:
    rts
ShiftSecondaryWestLoop108:
    jmp.w ShiftLowerWest
ShiftSecondaryWestEnd:
.ENDS

; Retreat the NW and NE anchors before checking the lower X.
.BANK 0 SLOT 0
.ORG $8F99
.SECTION "ShiftUpperWest" FORCE
ShiftUpperWest:
    lda.w wScrollUpperX
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft2
    beq ShiftSecondaryWestLoop108
    lda.w wLayerRingLeft2
    dec a
    and.b #$1F
    sta.w wLayerRingLeft2
    cmp.b #$1F
    bne ShiftUpperWestAt2C
    lda.w wLayerNW2Hi
    eor.b #$04
    sta.w wLayerNW2Hi
    lda.w wLayerNW2
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNW2
    bra ShiftUpperWestAt2F
ShiftUpperWestAt2C:
    dec.w wLayerNW2
ShiftUpperWestAt2F:
    lda.w wLayerRingRight2
    dec a
    and.b #$1F
    sta.w wLayerRingRight2
    cmp.b #$1F
    bne ShiftUpperWestAt50
    lda.w wLayerNE2Hi
    eor.b #$04
    sta.w wLayerNE2Hi
    lda.w wLayerNE2
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNE2
    bra ShiftUpperWestAt53
ShiftUpperWestAt50:
    dec.w wLayerNE2
ShiftUpperWestAt53:
    dec.w wLayerLeft2
    dec.w wLayerRight2
    lda.w wLayerLeft2
    cmp.b #$FF
    bne ShiftUpperWestAt67
    lda.w wMapPlaneWidth
    dec a
    sta.w wLayerLeft2
ShiftUpperWestAt67:
    lda.w wLayerRight2
    cmp.b #$FF
    bne ShiftUpperWestAt75
    lda.w wMapPlaneWidth
    dec a
    sta.w wLayerRight2
ShiftUpperWestAt75:
    lda.w wReservedSpriteMode
    bne ShiftUpperWestAt7D
    jsr.w CopyUpperLeftEdge
ShiftUpperWestAt7D:
    bra ShiftLowerWest
ShiftUpperWestLoop7F:
    rts
ShiftUpperWestEnd:
.ENDS

; Retreat the SW and both split anchors. Copy the visible
; part of the lower left edge.
.BANK 0 SLOT 0
.ORG $9019
.SECTION "ShiftLowerWest" FORCE
ShiftLowerWest:
    lda.w wScrollLowerX
    lsr a
    lsr a
    lsr a
    cmp.w wSplitRingLeft
    beq ShiftUpperWestLoop7F
    lda.w wSplitRingLeft
    dec a
    and.b #$1F
    sta.w wSplitRingLeft
    cmp.b #$1F
    bne ShiftLowerWestAt2C
    lda.w wSplitNWHi
    eor.b #$04
    sta.w wSplitNWHi
    lda.w wSplitNW
    and.b #$E0
    ora.b #$1F
    sta.w wSplitNW
    bra ShiftLowerWestAt2F
ShiftLowerWestAt2C:
    dec.w wSplitNW
ShiftLowerWestAt2F:
    lda.w wSplitRingRight
    dec a
    and.b #$1F
    sta.w wSplitRingRight
    cmp.b #$1F
    bne ShiftLowerWestAt50
    lda.w wSplitNEHi
    eor.b #$04
    sta.w wSplitNEHi
    lda.w wSplitNE
    and.b #$E0
    ora.b #$1F
    sta.w wSplitNE
    bra ShiftLowerWestAt53
ShiftLowerWestAt50:
    dec.w wSplitNE
ShiftLowerWestAt53:
    lda.w wLayerRingLowerX2
    dec a
    and.b #$1F
    sta.w wLayerRingLowerX2
    cmp.b #$1F
    bne ShiftLowerWestAt74
    lda.w wLayerSW2Hi
    eor.b #$04
    sta.w wLayerSW2Hi
    lda.w wLayerSW2
    and.b #$E0
    ora.b #$1F
    sta.w wLayerSW2
    bra ShiftLowerWestAt77
ShiftLowerWestAt74:
    dec.w wLayerSW2
ShiftLowerWestAt77:
    dec.w wLayerLowerColumn2
    dec.w wSplitLeft
    dec.w wSplitRight
    lda.w wLayerLowerColumn2
    cmp.b #$FF
    bne ShiftLowerWestAt8E
    lda.w wMapPlaneWidth
    dec a
    sta.w wLayerLowerColumn2
ShiftLowerWestAt8E:
    lda.w wSplitLeft
    cmp.b #$FF
    bne ShiftLowerWestAt9C
    lda.w wMapPlaneWidth
    dec a
    sta.w wSplitLeft
ShiftLowerWestAt9C:
    lda.w wSplitRight
    cmp.b #$FF
    bne ShiftLowerWestAtAA
    lda.w wMapPlaneWidth
    dec a
    sta.w wSplitRight
ShiftLowerWestAtAA:
    lda.w wReservedSpriteMode
    bne ShiftLowerWestAtB2
    jsr.w CopyLowerLeftEdge
ShiftLowerWestAtB2:
    rts
ShiftLowerWestLoopB3:
    rts
ShiftLowerWestEnd:
.ENDS

; Decrement row fields within the page and wrap by plane height.
.BANK 0 SLOT 0
.ORG $90CD
.SECTION "ShiftSecondaryNorth" FORCE
ShiftSecondaryNorth:
    lda.w wScrollPlaneY
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingTop2
    beq ShiftLowerWestLoopB3
    lda.w wLayerRingTop2
    dec a
    and.b #$1F
    sta.w wLayerRingTop2
    cmp.b #$1F
    bne ShiftSecondaryNorthAt2A
    rep #$20
    lda.w wLayerNW2
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerNW2
    sep #$20
    bra ShiftSecondaryNorthAt38
ShiftSecondaryNorthAt2A:
    rep #$20
    lda.w wLayerNW2
    sec
    sbc.w #$0020
    sta.w wLayerNW2
    sep #$20
ShiftSecondaryNorthAt38:
    lda.w wLayerRingRightY2
    dec a
    and.b #$1F
    sta.w wLayerRingRightY2
    cmp.b #$1F
    bne ShiftSecondaryNorthAt57
    rep #$20
    lda.w wLayerNE2
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerNE2
    sep #$20
    bra ShiftSecondaryNorthAt65
ShiftSecondaryNorthAt57:
    rep #$20
    lda.w wLayerNE2
    sec
    sbc.w #$0020
    sta.w wLayerNE2
    sep #$20
ShiftSecondaryNorthAt65:
    lda.w wLayerRingBottom2
    dec a
    and.b #$1F
    sta.w wLayerRingBottom2
    cmp.b #$1F
    bne ShiftSecondaryNorthAt84
    rep #$20
    lda.w wLayerSW2
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerSW2
    sep #$20
    bra ShiftSecondaryNorthAt92
ShiftSecondaryNorthAt84:
    rep #$20
    lda.w wLayerSW2
    sec
    sbc.w #$0020
    sta.w wLayerSW2
    sep #$20
ShiftSecondaryNorthAt92:
    dec.w wLayerTop2
    dec.w wLayerRightRow2
    dec.w wLayerBottom2
    lda.w wLayerTop2
    cmp.b #$FF
    bne ShiftSecondaryNorthAtA9
    lda.w wMapPlaneHeight
    dec a
    sta.w wLayerTop2
ShiftSecondaryNorthAtA9:
    lda.w wLayerRightRow2
    cmp.b #$FF
    bne ShiftSecondaryNorthAtB7
    lda.w wMapPlaneHeight
    dec a
    sta.w wLayerRightRow2
ShiftSecondaryNorthAtB7:
    lda.w wLayerBottom2
    cmp.b #$FF
    bne ShiftSecondaryNorthAtC5
    lda.w wMapPlaneHeight
    dec a
    sta.w wLayerBottom2
ShiftSecondaryNorthAtC5:
    lda.w wReservedSpriteMode
    bne ShiftSecondaryNorthAtCD
    jsr.w CopySecondaryTop
ShiftSecondaryNorthAtCD:
    rts
ShiftSecondaryNorthLoopCE:
    rts
ShiftSecondaryNorthEnd:
.ENDS

; Increment row fields and refresh the lower edge of BG2.
.BANK 0 SLOT 0
.ORG $919C
.SECTION "ShiftSecondarySouth" FORCE
ShiftSecondarySouth:
    lda.w wScrollPlaneY
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingTop2
    beq ShiftSecondaryNorthLoopCE
    lda.w wLayerRingTop2
    inc a
    and.b #$1F
    sta.w wLayerRingTop2
    bne ShiftSecondarySouthAt25
    rep #$20
    lda.w wLayerNW2
    and.w #$FC1F
    sta.w wLayerNW2
    sep #$20
    bra ShiftSecondarySouthAt33
ShiftSecondarySouthAt25:
    rep #$20
    lda.w wLayerNW2
    clc
    adc.w #$0020
    sta.w wLayerNW2
    sep #$20
ShiftSecondarySouthAt33:
    lda.w wLayerRingRightY2
    inc a
    and.b #$1F
    sta.w wLayerRingRightY2
    bne ShiftSecondarySouthAt4D
    rep #$20
    lda.w wLayerNE2
    and.w #$FC1F
    sta.w wLayerNE2
    sep #$20
    bra ShiftSecondarySouthAt5B
ShiftSecondarySouthAt4D:
    rep #$20
    lda.w wLayerNE2
    clc
    adc.w #$0020
    sta.w wLayerNE2
    sep #$20
ShiftSecondarySouthAt5B:
    lda.w wLayerRingBottom2
    inc a
    and.b #$1F
    sta.w wLayerRingBottom2
    bne ShiftSecondarySouthAt75
    rep #$20
    lda.w wLayerSW2
    and.w #$FC1F
    sta.w wLayerSW2
    sep #$20
    bra ShiftSecondarySouthAt83
ShiftSecondarySouthAt75:
    rep #$20
    lda.w wLayerSW2
    clc
    adc.w #$0020
    sta.w wLayerSW2
    sep #$20
ShiftSecondarySouthAt83:
    inc.w wLayerTop2
    inc.w wLayerRightRow2
    inc.w wLayerBottom2
    lda.w wLayerTop2
    cmp.w wMapPlaneHeight
    bcc ShiftSecondarySouthAt97
    stz.w wLayerTop2
ShiftSecondarySouthAt97:
    lda.w wLayerRightRow2
    cmp.w wMapPlaneHeight
    bcc ShiftSecondarySouthAtA2
    stz.w wLayerRightRow2
ShiftSecondarySouthAtA2:
    lda.w wLayerBottom2
    cmp.w wMapPlaneHeight
    bcc ShiftSecondarySouthAtAD
    stz.w wLayerBottom2
ShiftSecondarySouthAtAD:
    lda.w wReservedSpriteMode
    bne ShiftSecondarySouthAtB5
    jsr.w CopySecondaryBottom
ShiftSecondarySouthAtB5:
    rts
ShiftSecondarySouthLoopB6:
    rts
ShiftSecondarySouthEnd:
.ENDS

; Advance the BG3 ring by one tile and wrap by its own width.
.BANK 0 SLOT 0
.ORG $9253
.SECTION "ShiftThirdEast" FORCE
ShiftThirdEast:
    lda.w wScrollThirdX
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft3
    beq ShiftSecondarySouthLoopB6
    lda.w wLayerNW3
    inc a
    bit.b #$1F
    bne ShiftThirdEastAt20
    lda.w wLayerNW3Hi
    eor.b #$04
    sta.w wLayerNW3Hi
    lda.w wLayerNW3
    and.b #$E0
ShiftThirdEastAt20:
    sta.w wLayerNW3
    lda.w wLayerRingLeft3
    inc a
    and.b #$1F
    sta.w wLayerRingLeft3
    lda.w wLayerNE3
    inc a
    bit.b #$1F
    bne ShiftThirdEastAt41
    lda.w wLayerNE3Hi
    eor.b #$04
    sta.w wLayerNE3Hi
    lda.w wLayerNE3
    and.b #$E0
ShiftThirdEastAt41:
    sta.w wLayerNE3
    lda.w wLayerRingRight3
    inc a
    and.b #$1F
    sta.w wLayerRingRight3
    lda.w wLayerSW3
    inc a
    bit.b #$1F
    bne ShiftThirdEastAt62
    lda.w wLayerSW3Hi
    eor.b #$04
    sta.w wLayerSW3Hi
    lda.w wLayerSW3
    and.b #$E0
ShiftThirdEastAt62:
    sta.w wLayerSW3
    lda.w wLayerRingLowerX3
    inc a
    and.b #$1F
    sta.w wLayerRingLowerX3
    inc.w wLayerLeft3
    inc.w wLayerRight3
    inc.w wLayerLowerColumn3
    lda.w wLayerLeft3
    cmp.w wMapThirdWidth
    bcc ShiftThirdEastAt82
    stz.w wLayerLeft3
ShiftThirdEastAt82:
    lda.w wLayerRight3
    cmp.w wMapThirdWidth
    bcc ShiftThirdEastAt8D
    stz.w wLayerRight3
ShiftThirdEastAt8D:
    lda.w wLayerLowerColumn3
    cmp.w wMapThirdWidth
    bcc ShiftThirdEastAt98
    stz.w wLayerLowerColumn3
ShiftThirdEastAt98:
    lda.w wReservedSpriteMode
    bne ShiftThirdEastAtA0
    jsr.w CopyThirdRight
ShiftThirdEastAtA0:
    rts
ShiftThirdEastLoopA1:
    rts
ShiftThirdEastEnd:
.ENDS

; Move the three BG3 column counters back, toggling pages
; on borrow from bit zero of the screen column.
.BANK 0 SLOT 0
.ORG $92F5
.SECTION "ShiftThirdWest" FORCE
ShiftThirdWest:
    lda.w wScrollThirdX
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingLeft3
    beq ShiftThirdEastLoopA1
    lda.w wLayerRingLeft3
    dec a
    and.b #$1F
    sta.w wLayerRingLeft3
    cmp.b #$1F
    bne ShiftThirdWestAt2C
    lda.w wLayerNW3Hi
    eor.b #$04
    sta.w wLayerNW3Hi
    lda.w wLayerNW3
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNW3
    bra ShiftThirdWestAt2F
ShiftThirdWestAt2C:
    dec.w wLayerNW3
ShiftThirdWestAt2F:
    lda.w wLayerRingRight3
    dec a
    and.b #$1F
    sta.w wLayerRingRight3
    cmp.b #$1F
    bne ShiftThirdWestAt50
    lda.w wLayerNE3Hi
    eor.b #$04
    sta.w wLayerNE3Hi
    lda.w wLayerNE3
    and.b #$E0
    ora.b #$1F
    sta.w wLayerNE3
    bra ShiftThirdWestAt53
ShiftThirdWestAt50:
    dec.w wLayerNE3
ShiftThirdWestAt53:
    lda.w wLayerRingLowerX3
    dec a
    and.b #$1F
    sta.w wLayerRingLowerX3
    cmp.b #$1F
    bne ShiftThirdWestAt74
    lda.w wLayerSW3Hi
    eor.b #$04
    sta.w wLayerSW3Hi
    lda.w wLayerSW3
    and.b #$E0
    ora.b #$1F
    sta.w wLayerSW3
    bra ShiftThirdWestAt77
ShiftThirdWestAt74:
    dec.w wLayerSW3
ShiftThirdWestAt77:
    dec.w wLayerLeft3
    dec.w wLayerRight3
    dec.w wLayerLowerColumn3
    lda.w wLayerLeft3
    cmp.b #$FF
    bne ShiftThirdWestAt8E
    lda.w wMapThirdWidth
    dec a
    sta.w wLayerLeft3
ShiftThirdWestAt8E:
    lda.w wLayerRight3
    cmp.b #$FF
    bne ShiftThirdWestAt9C
    lda.w wMapThirdWidth
    dec a
    sta.w wLayerRight3
ShiftThirdWestAt9C:
    lda.w wLayerLowerColumn3
    cmp.b #$FF
    bne ShiftThirdWestAtAA
    lda.w wMapThirdWidth
    dec a
    sta.w wLayerLowerColumn3
ShiftThirdWestAtAA:
    lda.w wReservedSpriteMode
    bne ShiftThirdWestAtB2
    jsr.w CopyThirdLeft
ShiftThirdWestAtB2:
    rts
ShiftThirdWestLoopB3:
    rts
ShiftThirdWestEnd:
.ENDS

; Use the third plane height for source wrap at the top.
.BANK 0 SLOT 0
.ORG $93A9
.SECTION "ShiftThirdNorth" FORCE
ShiftThirdNorth:
    lda.w wScrollThirdY
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingTop3
    beq ShiftThirdWestLoopB3
    lda.w wLayerRingTop3
    dec a
    and.b #$1F
    sta.w wLayerRingTop3
    cmp.b #$1F
    bne ShiftThirdNorthAt2A
    rep #$20
    lda.w wLayerNW3
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerNW3
    sep #$20
    bra ShiftThirdNorthAt38
ShiftThirdNorthAt2A:
    rep #$20
    lda.w wLayerNW3
    sec
    sbc.w #$0020
    sta.w wLayerNW3
    sep #$20
ShiftThirdNorthAt38:
    lda.w wLayerRingRightY3
    dec a
    and.b #$1F
    sta.w wLayerRingRightY3
    cmp.b #$1F
    bne ShiftThirdNorthAt57
    rep #$20
    lda.w wLayerNE3
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerNE3
    sep #$20
    bra ShiftThirdNorthAt65
ShiftThirdNorthAt57:
    rep #$20
    lda.w wLayerNE3
    sec
    sbc.w #$0020
    sta.w wLayerNE3
    sep #$20
ShiftThirdNorthAt65:
    lda.w wLayerRingBottom3
    dec a
    and.b #$1F
    sta.w wLayerRingBottom3
    cmp.b #$1F
    bne ShiftThirdNorthAt84
    rep #$20
    lda.w wLayerSW3
    and.w #$FC1F
    ora.w #$03E0
    sta.w wLayerSW3
    sep #$20
    bra ShiftThirdNorthAt92
ShiftThirdNorthAt84:
    rep #$20
    lda.w wLayerSW3
    sec
    sbc.w #$0020
    sta.w wLayerSW3
    sep #$20
ShiftThirdNorthAt92:
    dec.w wLayerTop3
    dec.w wLayerRightRow3
    dec.w wLayerBottom3
    lda.w wLayerTop3
    cmp.b #$FF
    bne ShiftThirdNorthAtA9
    lda.w wMapThirdHeight
    dec a
    sta.w wLayerTop3
ShiftThirdNorthAtA9:
    lda.w wLayerRightRow3
    cmp.b #$FF
    bne ShiftThirdNorthAtB7
    lda.w wMapThirdHeight
    dec a
    sta.w wLayerRightRow3
ShiftThirdNorthAtB7:
    lda.w wLayerBottom3
    cmp.b #$FF
    bne ShiftThirdNorthAtC5
    lda.w wMapThirdHeight
    dec a
    sta.w wLayerBottom3
ShiftThirdNorthAtC5:
    lda.w wReservedSpriteMode
    bne ShiftThirdNorthAtCD
    jsr.w CopyThirdTop
ShiftThirdNorthAtCD:
    rts
ShiftThirdNorthLoopCE:
    rts
ShiftThirdNorthEnd:
.ENDS

; Scroll down by one BG3 tile and queue the newly exposed row.
.BANK 0 SLOT 0
.ORG $9478
.SECTION "ShiftThirdSouth" FORCE
ShiftThirdSouth:
    lda.w wScrollThirdY
    lsr a
    lsr a
    lsr a
    cmp.w wLayerRingTop3
    beq ShiftThirdNorthLoopCE
    lda.w wLayerRingTop3
    inc a
    and.b #$1F
    sta.w wLayerRingTop3
    bne ShiftThirdSouthAt25
    rep #$20
    lda.w wLayerNW3
    and.w #$FC1F
    sta.w wLayerNW3
    sep #$20
    bra ShiftThirdSouthAt33
ShiftThirdSouthAt25:
    rep #$20
    lda.w wLayerNW3
    clc
    adc.w #$0020
    sta.w wLayerNW3
    sep #$20
ShiftThirdSouthAt33:
    lda.w wLayerRingRightY3
    inc a
    and.b #$1F
    sta.w wLayerRingRightY3
    bne ShiftThirdSouthAt4D
    rep #$20
    lda.w wLayerNE3
    and.w #$FC1F
    sta.w wLayerNE3
    sep #$20
    bra ShiftThirdSouthAt5B
ShiftThirdSouthAt4D:
    rep #$20
    lda.w wLayerNE3
    clc
    adc.w #$0020
    sta.w wLayerNE3
    sep #$20
ShiftThirdSouthAt5B:
    lda.w wLayerRingBottom3
    inc a
    and.b #$1F
    sta.w wLayerRingBottom3
    bne ShiftThirdSouthAt75
    rep #$20
    lda.w wLayerSW3
    and.w #$FC1F
    sta.w wLayerSW3
    sep #$20
    bra ShiftThirdSouthAt83
ShiftThirdSouthAt75:
    rep #$20
    lda.w wLayerSW3
    clc
    adc.w #$0020
    sta.w wLayerSW3
    sep #$20
ShiftThirdSouthAt83:
    inc.w wLayerTop3
    inc.w wLayerRightRow3
    inc.w wLayerBottom3
    lda.w wLayerTop3
    cmp.w wMapThirdHeight
    bcc ShiftThirdSouthAt97
    stz.w wLayerTop3
ShiftThirdSouthAt97:
    lda.w wLayerRightRow3
    cmp.w wMapThirdHeight
    bcc ShiftThirdSouthAtA2
    stz.w wLayerRightRow3
ShiftThirdSouthAtA2:
    lda.w wLayerBottom3
    cmp.w wMapThirdHeight
    bcc ShiftThirdSouthAtAD
    stz.w wLayerBottom3
ShiftThirdSouthAtAD:
    lda.w wReservedSpriteMode
    bne ShiftThirdSouthAtB5
    jsr.w CopyThirdBottom
ShiftThirdSouthAtB5:
    rts
ShiftThirdSouthEnd:
.ENDS
