; Skip frames with the producer lock. Six channel-zero transfers
; per queued glyph. Each descriptor occupies nine bytes.
.BANK 3 SLOT 0
.ORG $0EC5
.SECTION "DrainArmyGlyphs" FORCE
DrainArmyGlyphs:
    lda.w wArmyTextCount
    beq DrainArmyGlyphsAt5F
    lda.b #$80
    bit.b armyTextStyle
    bne DrainArmyGlyphsAt5F
    lda.b #$80
    sta.l VMAIN
    ldx.w #$0000
DrainArmyGlyphsLoop14:
    lda.b #$06
    sta.b $40
DrainArmyGlyphsLoop18:
    rep #$20
    lda.w wArmyTextAddress,x
    sta.l VMADDL
    lda.w wArmyTextSource,x
    sta.l A1TL0
    lda.w wArmyTextLength,x
    sta.l DASL0
    sep #$20
    lda.w wArmyTextMode,x
    sta.l DMAP0
    lda.w wArmyTextPort,x
    sta.l BBAD0
    lda.w wArmyTextBank,x
    sta.l A1B0
    lda.b #$01
    sta.l MDMAEN
    rep #$20
    txa
    clc
    adc.w #$0009
    tax
    sep #$20
    dec.b $40
    bne DrainArmyGlyphsLoop18
    dec.w wArmyTextCount
    bne DrainArmyGlyphsLoop14
DrainArmyGlyphsAt5F:
    rts
DrainArmyGlyphsEnd:
.ENDS
