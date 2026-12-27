; FF:1FE4 dispatches on (phase & $0E). Each word selects the
; compositor for an even pixel alignment in a 16-pixel group.
.BANK 63 SLOT 0
.ORG $1FE7
.SECTION "GlyphPhaseHandlers" FORCE
GlyphPhaseHandlers:
    .DW ComposeAtZero, ComposeAtTwo, ComposeAtFour, ComposeAtSix
    .DW ComposeAtEight, ComposeAtTen, ComposeAtTwelve, ComposeAtFourteen
GlyphPhaseHandlersEnd:
.ENDS
