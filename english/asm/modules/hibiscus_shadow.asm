; The two bedroom doors enter A8 X16 after the government gate.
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
.ORG $0a30
    lda.b $7a
    cmp.b #$fb
    bne Stock
    lda.b $77
    bne Stock
    rep #$20
    lda.b $78
    cmp.w #$1ee1
    beq Rest
    cmp.w #$1f59
    bne Miss
    lda.b $7b
    cmp.w #$1f7b
    bne Miss
    lda.w $d51b
    cmp.w #$453
    bne Miss
    lda.w #$bbb1
    ldx.w #$bbb2
    bra Speaker
Rest:
    lda.b $7b
    cmp.w #$1f3b
    bne Miss
    lda.w $d51b
    cmp.w #$452
    bne Miss
    lda.w #$aaa1
    ldx.w #$aaa2
Speaker:
    sta.b $78
    stx.b $7b
    ldx.w #$0056
    sep #$20
    lda.b #$4d
    sta.b $7a
    jml $c02095
Miss:
    sep #$20
Stock:
    jml $c01c8c
