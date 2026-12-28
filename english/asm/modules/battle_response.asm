; Enter only on the old untranslated path at FA:5E47.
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
.ORG $6200
Entry:
    php
    cpx.w #$3792
    beq Draw
    cpx.w #$3864
    beq Draw
    cpx.w #$2cde
    beq Draw
    plp
    jml $feaada
Draw:
    plp
    jsl $feaada
    php
    rep #$30
    pha
    phx
    phy
    phb
    lda.b $7e
    cmp.w #$0105
    bne Original
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Original
    ldy.b $80
    lda.b $9e
    cpx.w #$3792
    bne Other
    cmp.w #$1597
    bne Original
    cpy.w #6
    bne Original
    ldx.w #$6300
    ldy.w #$8430
    lda.w #239
    .db $54,$7e,$5e
    ldy.w #$8630
    lda.w #239
    .db $54,$7e,$5e
    ; Reuse Birch's corner tiles. Two additional 8-pixel cells.
    ldx.w #$2f90
    ldy.w #$82f0
    lda.w #47
    .db $54,$7e,$ef
    ldx.w #$4850
    ldy.w #$88f0
    lda.w #47
    .db $54,$7e,$ef
Original:
    plb
    ply
    plx
    pla
    plp
    rtl
Other:
    cpx.w #$3864
    bne Volley
    cmp.w #$15a6
    bne Original
    cpy.w #7
    bne Original
    ldx.w #$64e0
    ldy.w #$8430
    lda.w #223
    .db $54,$7e,$5e
    ldy.w #$8630
    lda.w #223
    .db $54,$7e,$5e
    bra Original
Volley:
    cmp.w #$156a
    bne Original
    cpy.w #5
    bne Original
    ldx.w #$66a0
    ldy.w #$8430
    lda.w #175
    .db $54,$7e,$5e
    ldy.w #$8630
    lda.w #175
    .db $54,$7e,$5e
    bra Original
