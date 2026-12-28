; The existing port fallback has already selected depth one and bank 53.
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
.ORG $e600
    lda.w $d51b
    cmp.w #$086c
    bne Old
    lda.w $d520
    cmp.w #RoomLimit
    bne Old
    lda.b $7b
    cmp.w #$d56f
    bcc Old
    cmp.w #$d574
    bcs Old
    ldx.w #$e680
    lda.w $d51d
    cmp.w #PriceReturn
    beq Price
    cmp.w #CountReturn
    bne Old
    ldx.w #$e900
Price:
    lda.b $78
    cmp.w #$d56f
    beq Read
    bcc Old
    cmp.b $7b
    bcc Extra
    bne Old
Extra:
    ldx.w #$eb80
Read:
    txy
    tax
    dex
    dex
    lda.w $0000,x
    xba
    sec
    sbc.w #$2300
    cmp.w #10
    bcs Old
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    phy
    clc
    adc.b $01,s
    ply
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
Old:
    jml $54212a
