; C2:CC78. The game has drawn and positioned the action frame already.
; Use only the blank interior of the top-left panel for confirmed records.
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
.ORG $9f15
    php
    rep #$30
    pha
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Native
    lda.b $7e
    cmp.w #$0105
    bne Native
    lda.b $9e
    cmp.w #$1597
    bne Native
    lda.b $aa
    cmp.w #$3788
    beq Gaze
    cmp.w #$363e
    beq Windup
    cmp.w #$380a
    beq Venom
Native:
    pla
    plp
    jml $feaada
Gaze:
    lda.b $80
    cmp.w #2
    bne Native
    phx
    phy
    phb
    ldx.w #$5e68
    ldy.w #$8440
    lda.w #63
    .db $54,$7e,$e1
    ldy.w #$8640
    lda.w #63
    .db $54,$7e,$e1
    bra Done
Windup:
    lda.b $80
    cmp.w #4
    bne Native
    phx
    phy
    phb
    ldx.w #$33fd
    ldy.w #$8440
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #$3bee
    ldy.w #$8640
    lda.w #79
    .db $54,$7e,$ef
    ldx.w #5500
WaitWind:
    dex
    bne WaitWind
    bra Done
Venom:
    lda.b $80
    cmp.w #8
    bne Native
    phx
    phy
    phb
    ldx.w #$3a00
    ldy.w #$8440
    lda.w #127
    .db $54,$7e,$ee
    ldx.w #$3c00
    ldy.w #$8640
    lda.w #127
    .db $54,$7e,$ee
    ldx.w #11000
WaitVenom:
    dex
    bne WaitVenom
Done:
    plb
    ply
    plx
    pla
    plp
    rtl
