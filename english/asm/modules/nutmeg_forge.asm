; Local to a material requirement or an empty shop. Existing graphics
; are replaced before drawing the corresponding tile map.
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
    php
    rep #$20
    pha
    lda.w $3728
    and.w #255
    cmp.w #255
    bne Occupied
    phx
    phb
    ldy.w #$372c
    ldx.w #$e700
    lda.w #191
    .db $54,$7e,$5a
    plb
    plx
    lda.w #192
    sta.w $372a
    lda.w #$3310
    sta.w $3728
Occupied:
    pla
    plp
    ldy.w #$0262
    sty.b $0e
    rtl
.ORG $e640
    phx
    phy
    phb
    rep #$20
    ldy.w #$2b28
    ldx.w #$e800
    lda.w #575
    .db $54,$7e,$5a
    plb
    ply
    plx
    stz.b $12
    lda.w #576
    sta.b $06
    sep #$20
    lda.b #$58
    rtl
