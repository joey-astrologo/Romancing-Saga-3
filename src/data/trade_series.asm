; Low even selector of the eight-byte product record. Zero returns immediately.
.BANK 4 SLOT 0
.ORG $16B9
.SECTION "TradeProductHandlers" FORCE
TradeProductHandlers:
    .DW EmptyC4Task
    .DW CombineTradeSeriesNine
    .DW CombineTradeSeriesEleven
    .DW SumTradeSeriesThirtySeven
    .DW ScaleTradeSeriesNineteen
TradeProductHandlersEnd:
.ENDS

; Endpoint presence. Merge, attach left, attach right or allocate.
.BANK 4 SLOT 0
.ORG $17D5
.SECTION "TradeClusterHandlers" FORCE
TradeClusterHandlers:
    .DW MergeTradeClusters, AttachLeftArea
    .DW AttachRightArea, PairTradeAreas
TradeClusterHandlersEnd:
.ENDS
