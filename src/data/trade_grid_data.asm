; X, Y, plane byte offset and attribute byte offset. Cash mode skips two blank records.
; Trade grid cells
.BANK 4 SLOT 0
.ORG $6446
.SECTION "TradeFirmCells" FORCE
TradeFirmCells:
    .DW 0, 32, $0800, $00
    .DW 128, 32, $0900, $14
    .DW 256, 32, $0A00, $28
    .DW 384, 32, $0B00, $40
    .DW 0, 48, $0C00, $54
    .DW 128, 48, $0D00, $68
    .DW 256, 48, $0E00, $80
    .DW 384, 48, $0F00, $94
    .DW 0, 64, $1000, $A8
    .DW 128, 64, $1100, $C0
    .DW 256, 64, $1200, $D4
    .DW 384, 64, $1300, $E8
TradeFirmCellsEnd:
.ENDS

; X, Y, plane byte offset and attribute byte offset. Cash mode skips two blank records.
; Trade cash rows
.BANK 4 SLOT 0
.ORG $64A6
.SECTION "TradeCashCells" FORCE
TradeCashCells:
    .DW 0, 32, $0800, $00
    .DW 0, 0, 0, 0, 0, 0, 0, 0
    .DW 256, 32, $0A00, $28
    .DW 0, 0, 0, 0, 0, 0, 0, 0
    .DW 0, 48, $0C00, $54
    .DW 0, 0, 0, 0, 0, 0, 0, 0
    .DW 256, 48, $0E00, $80
    .DW 0, 0, 0, 0, 0, 0, 0, 0
TradeCashCellsEnd:
.ENDS

; Trade cursor
.BANK 4 SLOT 0
.ORG $67E8
.SECTION "TradeGridCursor" FORCE
TradeGridCursor:
    .DB 24, 104, 184
    .DB 160, 176, 192
TradeGridCursorEnd:
.ENDS

; Trade option counts
.BANK 4 SLOT 0
.ORG $683D
.SECTION "TradeOptionCounts" FORCE
TradeOptionCounts:
    .DW wTradeOwnedCount
    .DW wTradeGroupCount
    .DW wTradeTacticCount
    .DW wTradeMultipleCount
    .DW $0A00  ; participant count filtered by available funds
TradeOptionCountsEnd:
.ENDS
