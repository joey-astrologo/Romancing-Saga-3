; Bank 4F substitution from the first-depth reader. A8, XY16.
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
.ORG $0b80
    lda.b $77
    cmp.b #1
    bne Exit
    lda.b $7a
    cmp.b #$7e
    bne Exit
    rep #$20
    lda.w $d51b
    cmp.w #$047b
    bne Miss
    lda.w $d520
    cmp.w #$aaaa
    bne Miss
    lda.w $d51d
    cmp.w #$bbbb
    bne Miss
    lda.b $7b
    cmp.w #$d570
    bne Miss
    lda.w $d56d
    cmp.w #$9a8d
    bne Miss
    lda.w $d56e
    cmp.w #$ae9a
    bne Miss
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #3
    bcs Miss
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #0
Next:
    lda.l $6b0c00,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Next
    jml $fa5cac
Miss:
    sep #$20
Exit:
    lda.w $d51f
    jml $fa5b90
