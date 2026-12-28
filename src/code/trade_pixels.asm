; Split horizontal coordinate A into bit shift X and tile offset.
; Fold Y low three bits into the row byte and expand vertical groups into blocks.
.BANK 4 SLOT 0
.ORG $37D1
.SECTION "TradeTileOffset" FORCE
TradeTileOffset:
    tax
    and.w #$0078
    sta.b glyphOffset
    txa
    and.w #$7F80
    asl a
    adc.b glyphOffset
    sta.b glyphOffset
    txa
    and.w #$0007
    tax
    tya
    and.w #$0007
    adc.b glyphOffset
    sta.b glyphOffset
    tya
    and.w #$07F8
    asl a
    asl a
    asl a
    asl a
    tay
    and.w #$0080
    adc.b glyphOffset
    sta.b glyphOffset
    tya
    and.w #$FF00
    asl a
    adc.b glyphOffset
    tay
    rts
TradeTileOffsetEnd:
.ENDS

; Double the tile portion and select the upper eight bytes.
.BANK 4 SLOT 0
.ORG $3806
.SECTION "TradeInterleavedOffset" FORCE
TradeInterleavedOffset:
    jsr.w TradeTileOffset
    tya
    and.w #$0007
    sta.b glyphOffset
    tya
    and.w #$7FF8
    asl a
    ora.b glyphOffset
    adc.w #$0008
    tay
    rts
TradeInterleavedOffsetEnd:
.ENDS

; Double the vertical block stride for the second layout.
.BANK 4 SLOT 0
.ORG $381B
.SECTION "TradeWideOffset" FORCE
TradeWideOffset:
    tax
    and.w #$0078
    sta.b glyphOffset
    txa
    and.w #$7F80
    asl a
    adc.b glyphOffset
    sta.b glyphOffset
    txa
    and.w #$0007
    tax
    tya
    and.w #$0007
    adc.b glyphOffset
    sta.b glyphOffset
    tya
    and.w #$07F8
    asl a
    asl a
    asl a
    asl a
    tay
    and.w #$0080
    adc.b glyphOffset
    sta.b glyphOffset
    tya
    and.w #$FF00
    asl a
    asl a
    adc.b glyphOffset
    tay
    rts
TradeWideOffsetEnd:
.ENDS

; Byte offset C7 chooses the tile layout.
.BANK 4 SLOT 0
.ORG $3851
.SECTION "FindTradePixels" FORCE
FindTradePixels:
    ldx.b tradePixelLayout
    jsr (TradePixelLayouts,x)
    rts
FindTradePixelsEnd:
.ENDS

; Use cached shift and row address after the first line. Shift the two-word
; mask into three bytes and OR into consecutive tile rows eight bytes apart.
.BANK 4 SLOT 0
.ORG $385B
.SECTION "MergeTradeRow" FORCE
MergeTradeRow:
    sep #$20
    ldy.b glyphRow
    iny
    sty.b glyphRow
    lda.b glyphStart
    beq MergeTradeRowAt24
    stz.b glyphStart
    rep #$20
    lda.b glyphLeft
    ldy.b glyphY
    jsr.w FindTradePixels
    stx.b glyphShift
    sty.b glyphRow
    sep #$20
    lda.b glyphFirst
    beq MergeTradeRowAt24
    sty.b tradePlaneOffset
    stz.b glyphFirst
MergeTradeRowAt24:
    rep #$20
    lda.b glyphShift
    beq MergeTradeRowAt31
MergeTradeRowLoop2A:
    lsr.b glyphBitsHigh
    ror.b glyphBits
    dec a
    bne MergeTradeRowLoop2A
MergeTradeRowAt31:
    sep #$20
    lda.b glyphPixels
    ora.w wTradePixels,y
    sta.w wTradePixels,y
    lda.b glyphBitsHigh
    ora.w wTradePixelsNext,y
    sta.w wTradePixelsNext,y
    lda.b $15
    ora.w wTradePixelsLast,y
    sta.w wTradePixelsLast,y
    rep #$20
    inc.b glyphY
    clc
    tya
    adc.w #$0017
    tay
MergeTradeRowEnd:
.ENDS

; Subtract the signed fixed-point step from the horizontal position.
.BANK 4 SLOT 0
.ORG $38B0
.SECTION "StepTradeSlant" FORCE
StepTradeSlant:
    sec
    lda.b glyphFraction
    sbc.b glyphDelta
    sta.b glyphFraction
    lda.b glyphFractionHigh
    sbc.b glyphDeltaHigh
    sta.b glyphFractionHigh
    rts
StepTradeSlantEnd:
.ENDS

; Recompute three offsets per row at X, X+8 and X+16. Apply slant for next row.
.BANK 4 SLOT 0
.ORG $38BE
.SECTION "MergeTradeWideRow" FORCE
MergeTradeWideRow:
    lda.b glyphLeft
    ldy.b glyphY
    jsr.w FindTradePixels
    sep #$20
    lda.b glyphFirst
    beq MergeTradeWideRowAt11
    sty.b tradePlaneOffset
    stz.b glyphFirst
MergeTradeWideRowAt11:
    rep #$20
    txa
    beq MergeTradeWideRowAt1D
MergeTradeWideRowLoop16:
    lsr.b glyphBitsHigh
    ror.b glyphBits
    dec a
    bne MergeTradeWideRowLoop16
MergeTradeWideRowAt1D:
    sep #$20
    lda.b glyphPixels
    ora.w wTradePixels,y
    sta.w wTradePixels,y
    rep #$20
    clc
    lda.w #$0008
    adc.b glyphLeft
    ldy.b glyphY
    jsr.w FindTradePixels
    sep #$20
    lda.b glyphBitsHigh
    ora.w wTradePixels,y
    sta.w wTradePixels,y
    rep #$20
    clc
    lda.w #$0010
    adc.b glyphLeft
    ldy.b glyphY
    jsr.w FindTradePixels
    sep #$20
    lda.b $15
    ora.w wTradePixels,y
    sta.w wTradePixels,y
    rep #$20
    inc.b glyphY
    jsr.w StepTradeSlant
    rts
MergeTradeWideRowEnd:
.ENDS

; Preserve source X across the selected merger.
.BANK 4 SLOT 0
.ORG $391B
.SECTION "PaintTradeRow" FORCE
PaintTradeRow:
    phx
    ldx.b tradeGlyphLayout
    jsr (TradeRowModes,x)
    plx
    rts
PaintTradeRowEnd:
.ENDS

; Read two six-line halves starting two pixels down. Each pair of row
; bytes comes from EC at X and X+8. Record exclusive transfer limit.
.BANK 4 SLOT 0
.ORG $3927
.SECTION "PaintTradeGlyph" FORCE
PaintTradeGlyph:
    inc a
    inc a
    tax
    jsr.w StepTradeSlant
    jsr.w StepTradeSlant
    lda.b glyphStart
    ora.w #$00FF
    sta.b glyphStart
    clc
    txa
    adc.w #$0006
    sta.b glyphLimit
    lda.b tradeTextY
    inc a
    inc a
    sta.b glyphY
    jsr.w PaintTradeHalf
    lda.b glyphStart
    ora.w #$00FF
    sta.b glyphStart
    clc
    txa
    adc.w #$0078
    tax
    adc.w #$0006
    sta.b glyphLimit
    lda.b tradeTextY
    adc.w #$0008
    sta.b glyphY
    jsr.w PaintTradeHalf
    iny
    sty.b tradePlaneLimit
    rts
PaintTradeGlyphEnd:
.ENDS

; Load shifted input with zero spill bits and advance until the half limit.
.BANK 4 SLOT 0
.ORG $3967
.SECTION "PaintTradeHalf" FORCE
PaintTradeHalf:
    sep #$20
    lda.l romJapaneseFont,x
    sta.b glyphPixels
    lda.l $EC0008,x
    sta.b glyphBitsHigh
    rep #$20
    stz.b glyphBits
    jsr.w PaintTradeRow
    inx
    cpx.b glyphLimit
    bne PaintTradeHalf
    rts
PaintTradeHalfEnd:
.ENDS

; Draw one row with both outside bits clear, fifteen pixels below the origin.
.BANK 4 SLOT 0
.ORG $3982
.SECTION "PaintTradeRule" FORCE
PaintTradeRule:
    lda.b glyphStart
    ora.w #$00FF
    sta.b glyphStart
    lda.b tradeTextX
    sta.b glyphLeft
    clc
    lda.w #$000F
    adc.b tradeTextY
    sta.b glyphY
    lda.w #$7FFE
    sta.b glyphBitsHigh
    stz.b glyphBits
    jsr.w PaintTradeRow
    iny
    sty.b tradePlaneLimit
    rts
PaintTradeRuleEnd:
.ENDS

; Unprefixed codes start at 50. Prefixed codes use ten bits.
; Compute font offset and shear origin. Dispatch on style bits 1..3.
.BANK 4 SLOT 0
.ORG $39A3
.SECTION "SelectTradeGlyph" FORCE
SelectTradeGlyph:
    ldx.b glyphPrefix
    rep #$30
    bne SelectTradeGlyphAt0C
    sec
    sbc.w #$0050
    bra SelectTradeGlyphAt0F
SelectTradeGlyphAt0C:
    and.w #$03FF
SelectTradeGlyphAt0F:
    asl a
    asl a
    asl a
    asl a
    tay
    and.w #$0070
    sta.b glyphLimit
    lda.b glyphDelta
    sta.b glyphFraction
    lda.b glyphDeltaHigh
    sta.b glyphFractionHigh
    asl.b glyphFraction
    rol.b glyphFractionHigh
    asl.b glyphFraction
    rol.b glyphFractionHigh
    asl.b glyphFraction
    rol.b glyphFractionHigh
    asl.b glyphFraction
    rol.b glyphFractionHigh
    clc
    lda.b tradeTextX
    adc.b glyphLeft
    sta.b glyphLeft
    lda.b glyphStyle
    and.w #$000E
    tax
    tya
    and.w #$7F80
    asl a
    adc.b glyphLimit
    jsr (TradeGlyphModes,x)
    sep #$30
    rts
SelectTradeGlyphEnd:
.ENDS

; No pixel writes. Clear first marker for the width pass.
.BANK 4 SLOT 0
.ORG $39F4
.SECTION "MeasureTradeGlyph" FORCE
MeasureTradeGlyph:
    sep #$20
    stz.b glyphFirst
    rep #$20
    rts
MeasureTradeGlyphEnd:
.ENDS
