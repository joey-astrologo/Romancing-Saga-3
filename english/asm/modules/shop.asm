; Shop-specific entry points for two fixed lists of glyphs at C5:A644.
; The caller supplies an 8-bit A, 16-bit X/Y and the source in [$75].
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
.ORG $F960
Headings:
    php
    phx
    ldx.w #0
    bra Start
Actions:
    php
    phx
    ldx.w #16
Start:
    phy
    rep #$20
    ldy.w #0
    lda.b $06
    and.w #$00ff
    sta.b $12
    lda.b $0a
    sta.b $06
Cell:
    lda.l $d6a400,x
    bne Replace
    ; Delegate icons, punctuation and untranslated cells to the original reader.
    lda [$75],y
    jsr $de62
    bra Next
Replace:
    sta.b $78
    lda [$75],y
    and.w #$00ff
    cmp.w #$50
    iny
    bcs Single
    iny
Single:
    phy
    phx
    ldx.b $06
    ldy.w #0
    sep #$20
    lda.b #$d6
    sta.b $7a
    ; Four consecutive 8 x 8 tiles. Preserve the game's palette and plane 1.
    jsr $df0e
    jsr $df0e
    jsr $df0e
    jsr $df0e
    plx
    ply
Next:
    rep #$20
    inx
    inx
    lda.b $06
    clc
    adc.w #$40
    sta.b $06
    dec.b $12
    bne Cell
    ply
    plx
    plp
    rts
