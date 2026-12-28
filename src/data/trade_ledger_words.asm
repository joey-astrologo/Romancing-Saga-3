; Trade text callback words. Each points to the immediately following subroutine.
.BANK 4 SLOT 0
.ORG $3D8C
.SECTION "DrawSavedTradeAmountSlot" FORCE
DrawSavedTradeAmountSlot:
    .DW DrawSavedTradeAmount
DrawSavedTradeAmountSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $3DB5
.SECTION "DrawSavedTradeValueSlot" FORCE
DrawSavedTradeValueSlot:
    .DW DrawSavedTradeValue
DrawSavedTradeValueSlotEnd:
.ENDS
