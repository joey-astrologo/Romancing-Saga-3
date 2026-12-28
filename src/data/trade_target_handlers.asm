; A tests the opening price. Directional movement uses three columns.
.BANK 4 SLOT 0
.ORG $9BA2
.SECTION "TradeTargetButtons" FORCE
TradeTargetButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CheckAcquisitionCash
    .DW NextTradeTarget, PreviousTradeTarget, TradeTargetDown, TradeTargetUp
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, RestoreTradeDashboard
TradeTargetButtonsEnd:
.ENDS
