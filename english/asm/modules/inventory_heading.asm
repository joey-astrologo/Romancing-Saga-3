; C5:33D9 after the native 57-cell load. The first atlas is shared
; with character creation. Use the same field-mode test as C5:3411.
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
.ORG $6000
    sep #$20
    lda.b $00
    bne Original
    phb
    phx
    phy
    rep #$20
    ldx.w #$6100
    ldy.w #$30a8
    lda.w #191
    .db $54,$7e,$5a
    ldy.w #$35a8
    lda.w #63
    .db $54,$7e,$5a
    ply
    plx
    plb
    sep #$20
Original:
    lda.b #1
    rtl
