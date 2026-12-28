; Trade text callback words. Each points to the immediately following subroutine.
.BANK 4 SLOT 0
.ORG $5A9E
.SECTION "PrintCashChoiceSlot" FORCE
PrintCashChoiceSlot:
    .DW PrintCashChoice
PrintCashChoiceSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $5AC2
.SECTION "PrintAllCashSlot" FORCE
PrintAllCashSlot:
    .DW PrintAllCash
PrintAllCashSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $5B75
.SECTION "DrawCashLimitSlot" FORCE
DrawCashLimitSlot:
    .DW DrawCashLimit
DrawCashLimitSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $6422
.SECTION "DrawTradeEstimateSlot" FORCE
DrawTradeEstimateSlot:
    .DW DrawTradeEstimate
DrawTradeEstimateSlotEnd:
.ENDS
