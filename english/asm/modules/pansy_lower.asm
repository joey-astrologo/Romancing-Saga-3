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
.ORG $5400
    cpx.w #$0b08
    bne Native
    ldy.b $80
    cpy.w #6
    bne Native
    ldy.b $7e
    cpy.w #$1105
    bne Native
    ldy.b $9e
    cpy.w #$1597
    bne Native
    rep #$20
    lda.l $7ed51b
    cmp.w #$0b3c
    sep #$20
    bne Restore
    lda.b #$fd
    bra Draw
Restore:
    lda.b #$fd
Native:
    jml $5eb3c5
Draw:
    ldy.w #$eeee
Lead:
    dey
    bne Lead
    inx
    stx.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    dex
    stx.b $aa
    dec.b $7e
    dec.b $7e
    inc.b $64
    rep #$30
    pha
    phx
    phy
    phb
    ldx.w #$5500
    ldy.w #$a430
    lda.w #159
    .db $54,$7e,$6d
    ldy.w #$a630
    lda.w #159
    .db $54,$7e,$6d
    bra +
+   bra ++
++  ldx.w #$dddd
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
