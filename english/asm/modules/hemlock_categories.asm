; Only Skills entry queues a fresh atlas before the actor name.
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
.ORG $a200
    lda.w $3728
    cmp.b #$ff
    bne Resume
    rep #$20
    lda.w #$06c0
    sta.w $372a
    lda.w #$3bb0
    sta.w $3728
    sep #$20
Resume:
    lda.b #3
    sta.w $3d7f
    rtl

.ORG $a240
    lda.w $3d7f
    and.w #255
    cmp.w #3
    beq Transfer
    jml $5dfcb0
Transfer:
    lda.w #$1801
    sta.l $004300
    lda.w #$3400
    sta.l $002116
    lda.w #$f600
    sta.l $004302
    lda.w #$06c0
    sta.l $004305
    sep #$20
    lda.b #$d7
    sta.l $004304
    lda.b #1
    sta.l $00420b
    jml $5dfd33
