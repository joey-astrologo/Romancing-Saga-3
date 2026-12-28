; Arrive in A16 from Yew Loanne's bank 53 fallback, depth one.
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
.ORG $7000
    lda.w $d520
    cmp.w #Limit
    bne Old
    lda.w $d51b
    cmp.w #$0b4a
    bne Old
    ldx.w #0
Next:
    lda.w $d51d
    cmp.l $537100,x
    beq Found
    txa
    clc
    adc.w #12
    tax
    cpx.w #48
    bcc Next
Old:
    jml $54212a
Found:
    lda.b $7b
    cmp.l $537104,x
    bne Old
    lda.w $d56d
    cmp.l $537106,x
    bne Old
    lda.w $d56f
    cmp.l $537108,x
    bne Old
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $53710a,x
    bne Old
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
    adc.l $537102,x
    tax
    ldy.w #0
Copy:
    lda.l $530000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
