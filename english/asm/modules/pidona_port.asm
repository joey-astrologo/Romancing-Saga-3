; The previous first-level 53 readers have checked every other caller.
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
.ORG $d000
    lda.w $d51b
    cmp.w #$04f6
    bne Old
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $5dd100,x
    beq Found
    txa
    clc
    adc.w #16
    tax
    cpx.w #128
    bcc Next
Old:
    jml $54212a
Found:
    lda.w $d520
    cmp.l $5dd102,x
    bne Old
    lda.b $7b
    cmp.l $5dd104,x
    bne Old
    lda.w $d56d
    cmp.l $5dd106,x
    bne Old
    lda.w $d56f
    cmp.l $5dd108,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $5dd10c,x
    bne Old
    lda.b $7b
    cmp.w #$d574
    bne Bound
    lda.w $d571
    cmp.l $5dd10a,x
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
    adc.l $5dd10e,x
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
    sep #$20
    jml $ff2066
