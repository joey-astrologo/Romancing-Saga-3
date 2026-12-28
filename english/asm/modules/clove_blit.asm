; One kana at the front of every source. Draw the remaining glyphs
; natively. Fill each measured line in place after restoring the cursor.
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
.ORG $0000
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
    ldx.w #$aaaa
    ldy.w #$bbbb
    lda.w #$cccc
    .db $54,$7e,$5e
    ldy.w #$dddd
    lda.w #$cccc
    .db $54,$7e,$5e
    ldx.w #$eeee
Wait:
    dex
    bne Wait
    plb
    ply
    plx
    pla
    plp
    rtl
