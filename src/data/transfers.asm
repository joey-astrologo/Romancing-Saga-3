; C4:40A9 uses JSR (C4TaskWords-2,X) with twice the one-based
; position of a pending bit. The BRA before the words is executable.
; The twelfth entry shares the RTS at the end of NextC4Task.
.BANK 4 SLOT 0
.ORG $40AE
.SECTION "C4TaskWords" FORCE
C4TaskWords:
    .DW RollTradeBands,ToggleTradeBands,UploadTradeGrid,UpdateBidGauge
    .DW RotateTradeColors,AnimateTradePointer,StepTradeScroll,SendTradePalette
    .DW SendTradeOam,SendTradeShortOam,SendTradeScroll,EmptyC4Task
C4TaskWordsEnd:
.ENDS

; C5:1E58 and C5:1E60 read the same doubled index. VMAIN=00 and
; DMAP0=00 send one byte per VRAM word via the low port.
.BANK 5 SLOT 0
.ORG $1D71
.SECTION "PacketRowDestinations" FORCE
PacketRowDestinations:
    .DW $7400,$74C0,$7580,$7640,$7700
PacketRowDestinationsEnd:
.ENDS

.ORG $1D7B
.SECTION "PacketRowSources" FORCE
PacketRowSources:
    .DW $2740,$2800,$28C0,$2980,$2A40
PacketRowSourcesEnd:
.ENDS
