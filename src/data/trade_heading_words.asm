; Trade text callback words. Each points to the immediately following subroutine.
.BANK 4 SLOT 0
.ORG $7B34
.SECTION "DrawBidRivalNameSlot" FORCE
DrawBidRivalNameSlot:
    .DW DrawBidRivalName
DrawBidRivalNameSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $7B40
.SECTION "DrawBidPlayerNameSlot" FORCE
DrawBidPlayerNameSlot:
    .DW DrawBidPlayerName
DrawBidPlayerNameSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $7DA7
.SECTION "DrawDashboardRatingSlot" FORCE
DrawDashboardRatingSlot:
    .DW DrawDashboardRating
DrawDashboardRatingSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $7DDE
.SECTION "DrawDashboardPeriodSlot" FORCE
DrawDashboardPeriodSlot:
    .DW DrawDashboardPeriod
DrawDashboardPeriodSlotEnd:
.ENDS
