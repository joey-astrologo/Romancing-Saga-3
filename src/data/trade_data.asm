.BANK 4 SLOT 0
.ORG $9788
.SECTION "TradeReportButtons" FORCE
TradeReportButtons:
    .DW EmptyC4Task                  ; R
    .DW EmptyC4Task                  ; L
    .DW EmptyC4Task                  ; X
    .DW $9843                        ; A
    .DW $9831                        ; Right
    .DW $9820                        ; Left
    .DW $980C                        ; Down
    .DW $97FA                        ; Up
    .DW EmptyC4Task                  ; Start
    .DW EmptyC4Task                  ; Select
    .DW EmptyC4Task                  ; Y
    .DW $9A08                        ; B
TradeReportButtonsEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $BAEC
.SECTION "TradeThirdButtons" FORCE
TradeThirdButtons:
    .DW EmptyC4Task                  ; R
    .DW EmptyC4Task                  ; L
    .DW EmptyC4Task                  ; X
    .DW $BB81                        ; A
    .DW $BB6F                        ; Right
    .DW $BB5E                        ; Left
    .DW EmptyC4Task                  ; Down
    .DW EmptyC4Task                  ; Up
    .DW EmptyC4Task                  ; Start
    .DW EmptyC4Task                  ; Select
    .DW EmptyC4Task                  ; Y
    .DW $BBCA                        ; B
TradeThirdButtonsEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $2245
.SECTION "TradePeriodHandlers" FORCE
TradePeriodHandlers:
    .DW TradeSetPeriodMessage        ; index 00
    .DW TradeSetPartyBit             ; index 01
    .DW TradeClearPartyBit           ; index 02
TradePeriodHandlersEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $68CC
.SECTION "TradeBidButtons" FORCE
TradeBidButtons:
    .DW ToggleBidPrompt              ; R
    .DW EmptyC4Task                  ; L
    .DW EmptyC4Task                  ; X
    .DW ConfirmBidOption             ; A
    .DW EmptyC4Task                  ; Right
    .DW EmptyC4Task                  ; Left
    .DW NextBidOption                ; Down
    .DW PreviousBidOption            ; Up
    .DW DimTradePanel                ; Start
    .DW EmptyC4Task                  ; Select
    .DW EmptyC4Task                  ; Y
    .DW CancelBidPrompt              ; B
TradeBidButtonsEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $7494
.SECTION "TradeFirstActions" FORCE
TradeFirstActions:
    .DW TradeFirstIdle               ; index 00
    .DW TradeFirstBid                ; index 01
    .DW EmptyC4Task                  ; index 02
TradeFirstActionsEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $749A
.SECTION "TradeSecondActions" FORCE
TradeSecondActions:
    .DW TradeSecondIdle              ; index 00
    .DW TradeSecondBid               ; index 01
    .DW EmptyC4Task                  ; index 02
TradeSecondActionsEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $C0BC
.SECTION "TradeSessionButtons" FORCE
TradeSessionButtons:
    .DW EmptyC4Task                  ; R
    .DW EmptyC4Task                  ; L
    .DW EmptyC4Task                  ; X
    .DW ConfirmTradeTab              ; A
    .DW NextTradeTab                 ; Right
    .DW PreviousTradeTab             ; Left
    .DW EmptyC4Task                  ; Down
    .DW EmptyC4Task                  ; Up
    .DW EmptyC4Task                  ; Start
    .DW EmptyC4Task                  ; Select
    .DW EmptyC4Task                  ; Y
    .DW ExitTradeSession             ; B
TradeSessionButtonsEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $C1B6
.SECTION "TradeTabHandlers" FORCE
TradeTabHandlers:
    .DW OpenTradeReportTab           ; index 00
    .DW TryTradeNegotiation          ; index 01
    .DW OpenTradeThirdTab            ; index 02
TradeTabHandlersEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $C423
.SECTION "TradeTabPositions" FORCE
TradeTabPositions:
    .DW $0089                        ; index 00
    .DW $008E                        ; index 01
    .DW $0093                        ; index 02
    .DW $0069                        ; index 03
    .DW $006E                        ; index 04
    .DW $0073                        ; index 05
TradeTabPositionsEnd:
.ENDS
