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
.ORG $0ee0
; C2:380F. Intercept only the measured seven-cell window and the two
; known source positions. The existing C2:3813 hook still runs afterwards.
Panel:
    php
    rep #$20
    pha
    lda.b $80
    cmp.w #7
    bne Native
    sep #$20
    lda.b $ac
    cmp.b #$fd
    bne Native
    rep #$20
    lda.b $aa
    cmp.w #$0308
    beq Blade
    cmp.w #$28ce
    bne Native
    lda.b $7e
    cmp.w #$0604
    bne Native
    phx
    ldx.w #222
; The full-width replacement includes the left edge and the checkerboard
; right up to the independently drawn right rail. No native underlay needed.
SkillCopy:
    lda.l $d9fd00,x
    sta.l $7e8e30,x
    lda.l $d9fde0,x
    sta.l $7e9030,x
    dex
    dex
    bpl SkillCopy
    bra Done
Blade:
    lda.b $7e
    cmp.w #$0404
    bne Native
    ; Skip the first full two-byte glyph in temporary staging. Keeping
    ; the other three in the draw path preserves the first turn timing.
    inc.b $aa
    inc.b $aa
    sep #$20
    jsl $ffe140
    rep #$20
    dec.b $aa
    dec.b $aa
    phx
    ldx.w #222
BladeCopy:
    lda.l $d9fb40,x
    sta.l $7e8a30,x
    lda.l $d9fc20,x
    sta.l $7e8c30,x
    dex
    dex
    bpl BladeCopy
Done:
    plx
    pla
    plp
    rtl
Native:
    rep #$20
    pla
    plp
    jml $ffe140

.ORG $faa2
; C2:384B. The fixed blade record measures four glyphs. Preserve the
; native scratch count, returning seven to the caller for the wider list.
; Skipping the repeated measurement keeps later turns on the same frame.
Width:
    pha
    lda.b $ac
    cmp.b #$fd
    bne Stock
    lda.b $2a
    bne Stock
    lda.b $4b
    cmp.b #8
    bne Stock
    rep #$20
    lda.b $aa
    cmp.w #$0308
    sep #$20
    bne Stock
    pla
    lda.b #4
    sta.b $64
    lda.b #7
    rtl
Stock:
    pla
    jml $ffe100

