; Enter after Tatyana's first-depth alias and second-depth friends checks.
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
.ORG $c000
    ldx.w #0
    bra Find
.ORG $c010
    lda.b $77
    cmp.b #2
    beq Second
    jml $fa5b90
Second:
    rep #$20
    ldx.w #5
Find:
    txy
    ldx.w #0
Next:
    lda.w $d51d,y
    cmp.l $5dc100,x
    beq Found
    txa
    clc
    adc.w #14
    tax
    cpx.w #84
    bcc Next
Old:
    cpy.w #0
    beq First
    sep #$20
    jml $fa5b90
First:
    jml $54212a
Found:
    lda.w $d520,y
    cmp.l $5dc102,x
    bne Old
    lda.w $d51f,y
    and.w #255
    cmp.w #$53
    bne Old
    lda.b $7b
    cmp.l $5dc104,x
    bne Old
    lda.w $d56d
    cmp.l $5dc106,x
    bne Old
    lda.w $d56e
    cmp.l $5dc108,x
    bne Old
    lda.b $7b
    cmp.w #$d570
    beq Bound
    lda.w $d570
    cmp.l $5dc10a,x
    bne Old
Bound:
    lda.b $78
    cmp.b $7b
    beq Index
    bcs Old
Index:
    sec
    sbc.w #$d56e
    bcc Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5dc10c,x
    tax
    ldy.w #0
Copy:
    lda.l $5d0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
