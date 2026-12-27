; Grid format variants, lines, rectangles, and copies. Command index is the high six bits.
.BANK 63 SLOT 0
.ORG $0B7E
.SECTION "LayoutCommandJumps" FORCE
LayoutCommandJumps:
    .DW PlaceSpacedStamps, PlacePackedGrid, PlaceMixedGrid
    .DW PlaceStaggeredGrid, PlacePackedStagger, PlaceMixedStagger
    .DW ReadLayoutLine, ReadCompactLine, ReadReverseLine
    .DW ReadLayoutRectangle, ReadCompactRectangle, ReadCompactCopy
    .DW CopyLayoutRectangle
LayoutCommandJumpsEnd:
.ENDS

; Bits 2..3 of the escaped or ordinary command byte.
.BANK 63 SLOT 0
.ORG $0F01
.SECTION "BlockCommandJumps" FORCE
BlockCommandJumps:
    .DW SkipBlockPositions, RepeatBlockWord
    .DW SetBlockHigh, EscapeBlockLow
BlockCommandJumpsEnd:
.ENDS
