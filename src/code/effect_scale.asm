; D4. Clear both copies of the Mode 7 matrices, then install 224 reciprocal scale rows
; with divisors increasing by nine.
.BANK 1 SLOT 0
.ORG $B255
.SECTION "FxBuildScaleRows" FORCE
FxBuildScaleRows:
    phy
    rep #$20
    ldx.w #$0000
FxBuildScaleRowsLoop06:
    lda.w #$0000
    sta.w $8200,x
    sta.w $8A00,x
    sta.w $8202,x
    sta.w $8A02,x
    sta.w wC1WindowRowsA,x
    sta.w wC1WindowRowsB,x
    lda.w #$0100
    sta.w $8602,x
    sta.w $8E02,x
    inx
    inx
    inx
    inx
    cpx.w #$0400
    bne FxBuildScaleRowsLoop06
    lda.w #$0009
    sta.w $0D64
    lda.w #$0009
    sta.w $0D66
    sep #$20
    ldy.w #$0000
FxBuildScaleRowsLoop3E:
    rep #$20
    lda.w #$FFFF
    sta.w wC1MathLeft
    lda.w $0D66
    sta.w wC1MathRight
    clc
    adc.w $0D64
    sta.w $0D66
    sep #$20
    jsr.w DividePresentationWords
    rep #$20
    lda.w wC1MathResult
    sta.w $8200,y
    sta.w $8A00,y
    sta.w $8602,y
    sta.w $8E02,y
    sep #$20
    iny
    iny
    iny
    iny
    cpy.w #$0380
    bne FxBuildScaleRowsLoop3E
    ply
    rts
FxBuildScaleRowsEnd:
.ENDS
