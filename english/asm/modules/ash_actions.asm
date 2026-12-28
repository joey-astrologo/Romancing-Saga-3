; Thomas, first row only. Entries from 5B:5389 and 5B:508B with 16-bit A.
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
.ORG $5800
Panel:
    cmp.w #$2f40
    bne More
    lda.b $9e
    cmp.w #$1579
    bne Prior
    jmp $5390
Prior:
    jmp $5000
More:
    cmp.w #$2f36
    beq Prior
    lda.b $9e
    cmp.w #$1579
    bne Prior
    lda.w $1672
    cmp.w #$1b15
    bne Prior
    lda.b $7e
    cmp.w #$0404
    bne Prior
    lda.b $aa
    cmp.w #$2f4a
    beq Short
    cmp.w #$2e64
    beq Wide
    cmp.w #$2eaa
    bne Prior
Wide:
    lda.b $80
    cmp.w #7
    bne Prior
    lda.b $aa
    phx
    ldx.w #222
    cmp.w #$2e64
    bne Air
WindLoop:
    lda.l $5b5a00,x
    sta.l $7e8a30,x
    lda.l $5b5ae0,x
    sta.l $7e8c30,x
    dex
    dex
    bpl WindLoop
    bra Done
Air:
    lda.l $5b5bc0,x
    sta.l $7e8a30,x
    lda.l $5b5ca0,x
    sta.l $7e8c30,x
    dex
    dex
    bpl Air
    bra Done
Short:
    lda.b $80
    cmp.w #4
    bne Prior
    phx
    ldx.w #126
WaterLoop:
    lda.l $5b5d80,x
    sta.l $7e8a30,x
    lda.l $5b5e00,x
    sta.l $7e8c30,x
    dex
    dex
    bpl WaterLoop
Done:
    plx
    jml $ffe63d

.ORG $5900
Speech:
    cmp.w #$2f36
    bne NewName
    lda.b $7e
    cmp.w #$1315
    bne Original
    jmp $5092
Original:
    jmp $50d4
NewName:
    lda.b $9e
    cmp.w #$1579
    bne Original
    lda.w $1672
    cmp.w #$1b15
    bne Original
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Original
    rep #$20
    lda.b $aa
    cmp.w #$2f4a
    beq Libation
    cmp.w #$2e64
    beq LongName
    cmp.w #$2eaa
    bne Original
LongName:
    lda.b $7e
    cmp.w #$1312
    bne Original
    lda.b $80
    cmp.w #9
    bne Original
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #190
    lda.b $aa
    cmp.w #$2e64
    bne AirName
WindName:
    lda.l $5b5e80,x
    sta.l $7ea900,x
    lda.l $5b5f40,x
    sta.l $7eab00,x
    dex
    dex
    bpl WindName
    bra Adjust
AirName:
    lda.l $5b6000,x
    sta.l $7ea900,x
    lda.l $5b60c0,x
    sta.l $7eab00,x
    dex
    dex
    bpl AirName
Adjust:
    dec.b $7e
    dec.b $7e
    bra Return
Skip:
    jmp $50d4
Libation:
    lda.b $7e
    cmp.w #$1315
    bne Skip
    lda.b $80
    cmp.w #6
    bne Skip
    pla
    plp
    jsl $feaada
    php
    rep #$20
    pha
    phx
    ldx.w #142
WaterName:
    lda.l $5b6180,x
    sta.l $7ea910,x
    lda.l $5b6210,x
    sta.l $7eab10,x
    dex
    dex
    bpl WaterName
Return:
    plx
    pla
    plp
    rtl
