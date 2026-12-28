; C7 selects an address calculation.
.BANK 4 SLOT 0
.ORG $3857
.SECTION "TradePixelLayouts" FORCE
TradePixelLayouts:
    .DW TradeInterleavedOffset, TradeWideOffset
TradePixelLayoutsEnd:
.ENDS

; C9 selects a merger.
.BANK 4 SLOT 0
.ORG $3923
.SECTION "TradeRowModes" FORCE
TradeRowModes:
    .DW MergeTradeRow, MergeTradeWideRow
TradeRowModesEnd:
.ENDS

; Measure, render or underline.
.BANK 4 SLOT 0
.ORG $39EE
.SECTION "TradeGlyphModes" FORCE
TradeGlyphModes:
    .DW MeasureTradeGlyph, PaintTradeGlyph, PaintTradeRule
TradeGlyphModesEnd:
.ENDS
