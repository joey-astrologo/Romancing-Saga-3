; At the end of the existing 4F 5C chain. A8, X16, DB=7E.
; Only skip the comparisons in the six fixed bank 46 helper bodies.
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
.ORG $ce00
    php
    pha
    lda.b $7a
    cmp.b #$46
    bne Stock
    phx
    rep #$20
    ldx.w #20
Find:
    lda.b $78
    cmp.l $6bcf00,x
    beq Limit
    dex
    dex
    dex
    dex
    bpl Find
Miss:
    plx
    sep #$20
Stock:
    pla
    plp
    jml $c01c8c
Limit:
    lda.b $7b
    cmp.l $6bcf02,x
    bne Miss
    phy
    ldy.w #$0000
    cpx.w #8
    bcc Start
    ldy.w #$0020
Start:
    inc.b $78
    ldx.b $78
    cpx.b $7b
    bcs End
    sep #$20
    lda.l $460002,x
    cmp.w $ef00,y
    beq Hit
    rep #$20
    lda.l $460006,x
    and.w #$00ff
    clc
    adc.w #6
    adc.b $78
    sta.b $78
    bra Start
Hit:
    rep #$20
    txa
    clc
    adc.w #7
    sta.b $78
End:
    dec.b $78
    ply
    plx
    sep #$20
    pla
    plp
    jml $c01c7a
