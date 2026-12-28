; A toggles details, B backs out. Up and down scroll.
.BANK 4 SLOT 0
.ORG $7EA8
.SECTION "HoldingsButtons" FORCE
HoldingsButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, ToggleHoldingDetails
    .DW EmptyC4Task, EmptyC4Task, NextHolding, PreviousHolding
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseHoldingsReport
HoldingsButtonsEnd:
.ENDS

; Three-column group selection.
.BANK 4 SLOT 0
.ORG $83B6
.SECTION "GroupReportButtons" FORCE
GroupReportButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, ToggleGroupDetails
    .DW NextTradeGroup, PreviousTradeGroup, TradeGroupDown, TradeGroupUp
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseGroupReport
GroupReportButtonsEnd:
.ENDS

; Fixed three-column tactic grid.
.BANK 4 SLOT 0
.ORG $889B
.SECTION "TacticIndexButtons" FORCE
TacticIndexButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, EmptyC4Task
    .DW TacticIndexRight, TacticIndexLeft, TacticIndexDown, TacticIndexUp
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseTacticIndex
TacticIndexButtonsEnd:
.ENDS

; A and B differ during the active session.
.BANK 4 SLOT 0
.ORG $8AFB
.SECTION "StandingsButtons" FORCE
StandingsButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, AcceptStanding
    .DW EmptyC4Task, EmptyC4Task, NextStanding, PreviousStanding
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseStandings
StandingsButtonsEnd:
.ENDS

; Five visible area rows.
.BANK 4 SLOT 0
.ORG $9059
.SECTION "TradeAreaButtons" FORCE
TradeAreaButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, EmptyC4Task
    .DW EmptyC4Task, EmptyC4Task, NextTradeArea, PreviousTradeArea
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseTradeAreas
TradeAreaButtonsEnd:
.ENDS

; Five visible product rows.
.BANK 4 SLOT 0
.ORG $94A6
.SECTION "ProductButtons" FORCE
ProductButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, EmptyC4Task
    .DW EmptyC4Task, EmptyC4Task, NextTradeProduct, PreviousTradeProduct
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseProductReport
ProductButtonsEnd:
.ENDS

; Six panel entry points.
.BANK 4 SLOT 0
.ORG $98D4
.SECTION "TradeReportScreens" FORCE
TradeReportScreens:
    .DW OpenHoldingsReport, OpenTradeGroupReport, OpenTacticIndex
    .DW OpenTradeStandings, OpenTradeAreas, OpenProductReport
TradeReportScreensEnd:
.ENDS

; Group report uses no separate header.
.BANK 4 SLOT 0
.ORG $9981
.SECTION "TradeReportHeaders" FORCE
TradeReportHeaders:
    .DW DrawHoldingsHeader, EmptyC4Task, DrawTacticHeader
    .DW DrawStandingsHeader, DrawTradeAreaHeader, DrawProductHeader
TradeReportHeadersEnd:
.ENDS
