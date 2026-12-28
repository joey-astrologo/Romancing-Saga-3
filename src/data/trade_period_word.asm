; Trade text callback words. Each points to the immediately following subroutine.
.BANK 4 SLOT 0
.ORG $99D6
.SECTION "DrawStandingPeriodSlot" FORCE
DrawStandingPeriodSlot:
    .DW DrawStandingPeriod
DrawStandingPeriodSlotEnd:
.ENDS
