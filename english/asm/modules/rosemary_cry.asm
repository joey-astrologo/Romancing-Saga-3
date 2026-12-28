; An unclaimed speaker command after the Loanne gate tests.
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
.ORG $ca00
    lda.b $7a
    cmp.b #$fc
    bne Stock
    lda.b $77
    cmp.b #1
    bne Stock
    rep #$20
    lda.b $78
    cmp.w #$55b5
    bne Other
    lda.b $7b
    cmp.w #$5628
    bne Other
    lda.w $d51b
    cmp.w #$08f9
    bne Other
    lda.w #$ca61
    sta.b $78
    ldx.w #$eeee
    stx.b $7b
    ldx.w #$0048
    sep #$20
    lda.b #$53
    sta.b $7a
    lda.b #$48
    jml $c02285
Other:
    sep #$20
Stock:
    jml $c01c8c
