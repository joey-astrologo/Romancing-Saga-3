; The previous bank 53 first-depth reader has already checked the inn offer.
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
    lda.w $d51b
    cmp.w #$0531
    bne Old
    lda.w $d520
    cmp.w #DoorLimit
    bne Old
    lda.w $d51d
    cmp.w #DoorName
    bne Old
    ldx.w #0
Next:
    lda.b $7b
    cmp.l $5ec200,x
    bne Advance
    lda.w $d56d
    cmp.l $5ec202,x
    bne Advance
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $5ec204,x
    beq Found
Advance:
    txa
    clc
    adc.w #8
    tax
    cpx.w #64
    bcc Next
Old:
    jml $54212a
Found:
    lda.b $78
    cmp.b $7b
    bcc Draw
    bne Old
    ; Sarah needs a third cell for the period. Draw it in place of the skip.
    cpx.w #16
    bne Draw
    ldy.w #DoorName+2
    sty.w $d51d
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
    adc.l $5ec206,x
    tax
    ldy.w #0
Copy:
    lda.l $5e0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac

; The live keyboard reader already verified the name and the bank.
.ORG $c100
    lda.w $d520
    cmp.w #DoorLimit
    bne Other
    lda.w $d51b
    cmp.w #$0531
    bne Other
    lda.w $d51d
    cmp.w #DoorName
    bne Other
    lda.w #$0010
    jml $c6a287
Other:
    jml $ef87c0
