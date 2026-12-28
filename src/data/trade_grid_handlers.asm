; Four menus by operation. Offset 18 is a special member list followed by preview, commit and save quartets.
.BANK 4 SLOT 0
.ORG $599D
.SECTION "TradeGridHandlers" FORCE
TradeGridHandlers:
    .DW InitFirmGrid, InitGroupGrid, InitTacticGrid, InitCashGrid
    .DW OpenFirmGrid, OpenGroupGrid, OpenTacticGrid, OpenCashGrid
    .DW DrawFirmGrid, DrawGroupGrid, DrawTacticGrid, DrawCashGrid
    .DW DrawSupportMembers, UpdateFirmGrid, UpdateGroupGrid, UpdateTacticGrid
    .DW UpdateCashGrid, CommitFirmBid, CommitGroupBid, BuyTradeTactic
    .DW CommitCashChoice, SaveFirmGrid, SaveGroupGrid, SaveTacticGrid
    .DW LeaveCashGrid
TradeGridHandlersEnd:
.ENDS

; Biased selector. A confirms, B exits using the byte-mode view at 67BB.
.BANK 4 SLOT 0
.ORG $65A0
.SECTION "TradeGridButtons" FORCE
TradeGridButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, ConfirmTradeGrid
    .DW TradeGridRight, TradeGridLeft, TradeGridDown, TradeGridUp
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, ExitTradeGrid
TradeGridButtonsEnd:
.ENDS
