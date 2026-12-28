; Same isolated call site as item_help_skill. Read only the ten-cell weapon
; skill IDs present in the measured route, preserving all other native calls.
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
.ORG $0090
    sep #$20
    lda.b #$fd
    sta.b $77
    phx
    rep #$20
    lda.b $75
    and.w #$00ff
    tax
    lda.l $5a3dc0,x
    cmp.b $75
    bne Native
    lda.l $5a3ec0,x
    beq Native
    tax
    phy
    phb
    lda.b $0a
    clc
    adc.w #$2b28
    tay
    lda.w #639
    .db $54,$7e,$5a
    plb
    ply
    plx
    lda.b $0a
    clc
    adc.w #640
    sta.b $06
    sep #$20
    sec
    rtl
Native:
    plx
    sep #$20
    lda.b #$fd
    clc
    rtl
