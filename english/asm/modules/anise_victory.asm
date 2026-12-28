; A native first-depth name return in event 4E2 supplies the current name.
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
.ORG $4200
    lda.w $d51b
    cmp.w #$04e2
    bne Next
    lda.w $d520
    cmp.l $5e42e0
    bne Next
    ldx.w #0
Scan:
    lda.w $d51d
    cmp.l $5e42e2,x
    beq Match
    txa
    clc
    adc.w #10
    tax
    cpx.w #30
    bcc Scan
Next:
    jml $54212a
Match:
    lda.b $7b
    cmp.l $5e42e6,x
    bne Next
    lda.w $d56d
    cmp.l $5e42e8,x
    bne Next
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $5e42ea,x
    bne Next
    lda.b $78
    cmp.b $7b
    beq Current
    bcs Next
Current:
    sec
    sbc.w #$d56e
    bcc Next
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $5e42e4,x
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
