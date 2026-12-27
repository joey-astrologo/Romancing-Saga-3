; C0:161F indexes with (orientation - 1) * 2. Each handler pulls X
; before drawing and returns via the address pushed at DispatchWindowTail.
.BANK 0 SLOT 0
.ORG $18CE
.SECTION "WindowTailHandlers" FORCE
WindowTailHandlers:
    .DW DrawBottomTailFlipped, DrawTopTailFlipped
    .DW DrawLeftTail, DrawRightTail
    .DW DrawBottomTail, DrawTopTail
WindowTailHandlersEnd:
.ENDS
