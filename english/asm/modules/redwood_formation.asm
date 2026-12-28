; After drawing into the formation window, replace only the two-member
; interior. Preserve the Japanese draw's flags, registers and direct page.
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
.ORG $a280
    ; Only the exact two-member layouts use English. Begin with
    ; native glyph two at its ordinary location. The copy covers
    ; the entire strip including the first Japanese glyph.
    pha
    phx
    lda.b $ac
    cmp.b #$fd
    bne Original
    lda.b $4b
    cmp.b #10
    bne Original
    ldx.b $aa
    cpx.w #$0122
    beq Matched
    cpx.w #$012c
    bne Original
Matched:
    ldx.b $7e
    lda.b $80
    cmp.b #7
    bne Wide
    cpx.w #$0105
    beq Fit
    cpx.w #$0404
    beq Fit
    cpx.w #$0604
    beq Fit
    bra Original
Wide:
    cmp.b #12
    bne Original
    cpx.w #$010f
    bne Original
    lda.l $7e09d8
    cmp.b #2
    beq Fit
Original:
    plx
    pla
    jml $feaada
Fit:
    plx
    pla
    inc.b $aa
    inc.b $7e
    inc.b $7e
    jsl $feaada
    php
    dec.b $aa
    dec.b $7e
    dec.b $7e
    inc.b $64
    dex
    rep #$30
    pha
    phx
    phy
    phb
    lda.b $ac
    and.w #255
    cmp.w #$fd
    bne Done
    lda.b $aa
    cmp.w #$0122
    beq Valid
    cmp.w #$012c
    bne Done
Valid:
    lda.b $80
    and.w #255
    cmp.w #7
    bne Full
    lda.b $7e
    ldy.w #$8440
    cmp.w #$0105
    beq Small
    ldy.w #$8a40
    cmp.w #$0404
    beq Small
    ldy.w #$8e40
    cmp.w #$0604
    bne Done
Small:
    ldx.w #$a400
    lda.b $aa
    cmp.w #$0122
    beq Ready
    ldx.w #$a5a0
Ready:
    lda.w #207
    .db $54,$7e,$5d
    tya
    clc
    adc.w #304
    tay
    lda.w #207
    .db $54,$7e,$5d
    ; Match the time of the omitted leading glyph, accounting
    ; for the actual number of bytes in each of the three copies.
    lda.b $7e
    ldx.w #1472
    cmp.w #$0105
    beq Balance
    ldx.w #1468
    cmp.w #$0404
    beq Balance
    ldx.w #1462
Balance:
    dex
    bne Balance
Done:
    plb
    ply
    plx
    pla
    plp
    rtl
Full:
    cmp.w #12
    bne Done
    lda.b $7e
    cmp.w #$010f
    bne Done
    lda.l $7e09d8
    cmp.w #2
    bne Done
    ldx.w #$a740
    lda.b $aa
    cmp.w #$0122
    beq Heading
    ldx.w #$aa00
Heading:
    ldy.w #$8440
    lda.w #351
    .db $54,$7e,$5d
    ldy.w #$8640
    lda.w #351
    .db $54,$7e,$5d
    ldx.w #1052
    bra Balance
