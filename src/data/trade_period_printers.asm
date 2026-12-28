; Trade text callback words. Each points to the immediately following subroutine.
.BANK 4 SLOT 0
.ORG $C3DC
.SECTION "DrawTradeSummaryAreaSlot" FORCE
DrawTradeSummaryAreaSlot:
    .DW DrawTradeSummaryArea
DrawTradeSummaryAreaSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $C5A2
.SECTION "PrintTradePeriodNumberSlot" FORCE
PrintTradePeriodNumberSlot:
    .DW PrintTradePeriodNumber
PrintTradePeriodNumberSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $C6B6
.SECTION "HideTradeIncomeSlot" FORCE
HideTradeIncomeSlot:
    .DW HideTradeIncome
HideTradeIncomeSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $C6DE
.SECTION "DrawPeriodAreaSlot" FORCE
DrawPeriodAreaSlot:
    .DW DrawPeriodArea
DrawPeriodAreaSlotEnd:
.ENDS
