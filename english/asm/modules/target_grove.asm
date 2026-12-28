; Keep native target measurement, command choice and frame creation.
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
.ORG $4B50
    jsl $feaada
    php
    rep #$20
    pha
    lda.b $ac
    and.w #$00ff
    cmp.w #$00fd
    bne Done
    lda.b $7e
    cmp.w #$0105
    bne Done
    lda.b $aa
    cmp.w #$0b80
    bne Fairy
    lda.b $80
    cmp.w #2
    bne Done
    phx
    ldx.w #78
WolfCopy:
    lda.l $ea4c00,x
    sta.l $7e8430,x
    lda.l $ea4c50,x
    sta.l $7e8630,x
    dex
    dex
    bpl WolfCopy
    plx
    bra Done
Fairy:
    cmp.w #$1200
    bne Done
    lda.b $80
    cmp.w #3
    bne Done
    phx
    ldx.w #110
FairyCopy:
    lda.l $ea4ca0,x
    sta.l $7e8430,x
    lda.l $ea4d10,x
    sta.l $7e8630,x
    dex
    dex
    bpl FairyCopy
    plx
Done:
    pla
    plp
    rtl
