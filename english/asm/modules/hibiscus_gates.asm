; Last fallback of the existing 4F 5C chain. A8 X16.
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
.ORG $0900
    lda.b $7a
    cmp.b #$fc
    bne Stock
    phx
    rep #$20
    ldx.w #72
Seek:
    lda.b $78
    cmp.l $6b0980,x
    beq Found
    txa
    sec
    sbc.w #12
    tax
    bpl Seek
    bra Miss
Found:
    lda.b $7b
    cmp.l $6b0982,x
    bne Miss
    lda.w $d51b
    cmp.l $6b0984,x
    bne Miss
    sep #$20
    lda.b $77
    cmp.l $6b098a,x
    beq Move
    cmp.l $6b098b,x
    bne WrongDepth
Move:
    rep #$20
    lda.l $6b0986,x
    sta.b $78
    lda.l $6b0988,x
    sta.b $7b
    sep #$20
    lda.b #$4d
    sta.b $7a
    cpx.w #24
    plx
    bcs Advice
    ldx.w #$0056
    jml $c02095
Advice:
    jml $c01bdd
Miss:
    sep #$20
WrongDepth:
    plx
Stock:
    jml $c01c8c
