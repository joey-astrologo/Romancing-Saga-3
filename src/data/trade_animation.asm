; Only one active button, calling the panel dimmer.
.BANK 4 SLOT 0
.ORG $7AD9
.SECTION "TradeAnimationButtons" FORCE
TradeAnimationButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, EmptyC4Task
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, EmptyC4Task
    .DW DimTradePanel, EmptyC4Task, EmptyC4Task, EmptyC4Task
TradeAnimationButtonsEnd:
.ENDS
