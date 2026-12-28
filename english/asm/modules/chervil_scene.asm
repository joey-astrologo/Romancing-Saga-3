; 481 live names on the secondary 412 guard. A16 and X16 on entry.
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
.ORG $a930
    lda.w $d51b
    cmp.w #$0481
    bne Old
    lda.w $d520
    cmp.l $6aaa30
    bne Old
    phx
    phy
    ldx.w #0
Find:
    lda.w $d51d
    cmp.l $6aab00,x
    beq Found
    txa
    clc
    adc.w #10
    tax
    cmp.w #60
    bcc Find
Restore:
    ply
    plx
Old:
    jml $67e080
Found:
    lda.b $7b
    cmp.l $6aab04,x
    bne Restore
    lda.w $d56d
    cmp.l $6aab06,x
    bne Restore
    ldy.b $7b
    dey
    dey
    lda.w $0000,y
    cmp.l $6aab08,x
    bne Restore
    lda.b $78
    cmp.b $7b
    beq Draw
    bcs Restore
Draw:
    sec
    sbc.w #$d56e
    bcc Restore
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.l $6aab02,x
    tax
    pla
    pla
    ldy.w #0
Copy:
    lda.l $6a0000,x
    sta.w $d33f,y
    inx
    inx
    iny
    iny
    cpy.w #64
    bne Copy
    jml $fa5cac

.ORG $a9c0
    lda.w $d51b
    cmp.w #$0481
    bne Prior
    lda.w $d520
    cmp.l $6aaa30
    bne Prior
    lda.w $d51d
    cmp.l $6aaa32
    bne Prior
Period:
    lda.w #$0010
    jml $c6a287
Prior:
    jml $5d7ae0
