; The field list clears three 14-cell rows, then re-writes their left
; edges with Panacea's English help. Send each final map cell once.
.MEMORYMAP
    DEFAULTSLOT 0
    SLOTSIZE $10000
    SLOT 0 $0000
.ENDME
.ROMBANKMAP
    BANKSTOTAL 1
    BANKSIZE $10000
    BANKS 1
.ENDRO
.BANK 0 SLOT 0
.ORG $5000
    ply
    plb
    rep #$20
    lda.b $75
    cmp.w #$4204
    bne Finish
    lda.b $10
    cmp.w #$012a
    bne Finish
    lda.w $3fde
    cmp.w #$5ab1
    bne Finish
    cmp.w $408f
    bne Finish
    lda.w $4019
    cmp.w $40aa
    bne Finish
    lda.w $4054
    cmp.w $40d5
    bne Finish
    phy
    ldx.w #$4092
    ldy.w #$3fe1
    lda.w #23
    .db $54,$7e,$7e
    ldx.w #$40ad
    ldy.w #$401c
    lda.w #39
    .db $54,$7e,$7e
    ldx.w #$40d8
    ldy.w #$4057
    lda.w #47
    .db $54,$7e,$7e
    ply
    lda.w #$00ff
    sta.w $408f
    lda.w #$00b1
    sta.b $10
Finish:
    plx
    lda.b $4a
    rtl
