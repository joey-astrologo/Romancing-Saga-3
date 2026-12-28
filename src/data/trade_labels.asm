; Text X in fixed point and baseline Y. DrawTradeLabelRange uses an exclusive bound.
.BANK 4 SLOT 0
.ORG $3AF3
.SECTION "TradeLabelPositions" FORCE
TradeLabelPositions:
    .DW $0181, 112  ; 00
    .DW $01A1, 112  ; 01
    .DW $01B1, 112  ; 02
    .DW $01C1, 112  ; 03
    .DW $010B, 112  ; 04
    .DW $01D0, 112  ; 05
    .DW $0140, 112  ; 06
    .DW $0204, 0  ; 07
    .DW $0004, 0  ; 08
    .DW $0084, 0  ; 09
    .DW $0104, 0  ; 0A
    .DW $0184, 0  ; 0B
    .DW $0284, 0  ; 0C
    .DW $0110, 16  ; 0D
    .DW $0160, 16  ; 0E
    .DW $01B0, 16  ; 0F
    .DW $0000, 48  ; 10
    .DW $0180, 48  ; 11
    .DW $0100, 64  ; 12
    .DW $0010, 16  ; 13
    .DW $0060, 16  ; 14
    .DW $00B0, 16  ; 15
    .DW $0110, 16  ; 16
    .DW $0160, 16  ; 17
    .DW $01B0, 16  ; 18
    .DW $0000, 16  ; 19
    .DW $0110, 16  ; 1A
    .DW $0160, 16  ; 1B
    .DW $01BC, 16  ; 1C
    .DW $0088, 112  ; 1D
    .DW $00C0, 112  ; 1E
    .DW $0100, 112  ; 1F
    .DW $0140, 112  ; 20
    .DW $0228, 0  ; 21
    .DW $0328, 0  ; 22
    .DW $0000, 112  ; 23
    .DW $004E, 112  ; 24
    .DW $0086, 112  ; 25
    .DW $00A8, 112  ; 26
    .DW $00E4, 112  ; 27
    .DW $0110, 112  ; 28
    .DW $0000, 16  ; 29
    .DW $0100, 112  ; 2A
    .DW $0130, 112  ; 2B
    .DW $0160, 112  ; 2C
    .DW $0000, 16  ; 2D
    .DW $0000, 48  ; 2E
    .DW $0180, 48  ; 2F
    .DW $0100, 64  ; 30
TradeLabelPositionsEnd:
.ENDS

; Only the low byte of the indexed word selects the portrait pose.
.BANK 4 SLOT 0
.ORG $4076
.SECTION "TradePortraitPoses" FORCE
TradePortraitPoses:
    .DB 0, 1, 2, 1
TradePortraitPosesEnd:
.ENDS
