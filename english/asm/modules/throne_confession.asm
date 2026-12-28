; The stock nested reader and the B69 and B66 tests have already missed.
; A holds the event, in 16-bit mode. X selects one of two saved callers.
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
.ORG $5f40
    cmp.w #$0b63
    bne Other
    ldx.w #0
    lda.b $77
    and.w #255
    cmp.w #2
    beq Check
    cmp.w #3
    bne Other
    ldx.w #5
Check:
    lda.w $d524,x
    and.w #255
    cmp.w #$55
    bne Other
    lda.w $d525,x
    cmp.w #Limit
    bne Other
    lda.w $d522,x
    cmp.w #Resume
    bne Other
    lda.b $7b
    cmp.w #$d573
    bne Other
    lda.w $d56d
    cmp.w #$8ea0
    bne Other
    lda.w $d56f
    cmp.w #$ab87
    bne Other
    lda.w $d571
    cmp.w #$d983
    bne Other
    lda.b $78
    sec
    sbc.w #$d56e
    cmp.w #6
    bcc Valid
Other:
    clc
    rts
Valid:
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    cmp.w #128
    bcc First
    clc
    adc.w #$7e80
    bra Ready
First:
    clc
    adc.w #$7680
Ready:
    tax
    pla
    ldy.w #0
Copy:
    lda.l $550000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac
