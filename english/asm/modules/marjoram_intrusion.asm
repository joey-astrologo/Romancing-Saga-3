; 40D live names after the bedroom fallback. A16 and X16 on entry.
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
.ORG $cb20
    lda.w $d51b
    cmp.w #$040d
    bne Old
    lda.w $d520
    cmp.l $67a506
    bne Old
    ldx.w #0
Find:
    lda.w $d51d
    cmp.l $67cbb0,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cmp.w #50
    bcc Find
Old:
    jml $54212a
Found:
    lda.b $7b
    cmp.l $67cbb4,x
    bne Old
    lda.w $d56d
    cmp.l $67cbb6,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $67cbb8,x
    bne Old
    lda.b $78
    cmp.b $7b
    beq Draw
    bcs Old
Draw:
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
    adc.l $67cbb2,x
    tax
    ldy.w #0
Copy:
    lda.l $670000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
