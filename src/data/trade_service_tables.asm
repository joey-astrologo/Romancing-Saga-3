; A switches lists, B closes.
.BANK 4 SLOT 0
.ORG $AFFC
.SECTION "ParticipantButtons" FORCE
ParticipantButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, SwitchToQualified
    .DW ParticipantRight, ParticipantLeft, ParticipantDown, ParticipantUp
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseParticipants
ParticipantButtonsEnd:
.ENDS

; A returns to participants when possible.
.BANK 4 SLOT 0
.ORG $B49A
.SECTION "QualifiedButtons" FORCE
QualifiedButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, SwitchToParticipants
    .DW QualifiedRight, QualifiedLeft, QualifiedDown, QualifiedUp
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, CloseQualified
QualifiedButtonsEnd:
.ENDS

; Associates, partner and session exit.
.BANK 4 SLOT 0
.ORG $BBAC
.SECTION "TradeServices" FORCE
TradeServices:
    .DW OpenTradeAssociates, SelectTradePartner, AskTradeExit
TradeServicesEnd:
.ENDS

; First and last tabs have captions.
.BANK 4 SLOT 0
.ORG $C2A5
.SECTION "TradeTabLabels" FORCE
TradeTabLabels:
    .DW DrawFirstTradeTab, EmptyC4Task, DrawLastTradeTab
TradeTabLabelsEnd:
.ENDS

; Only A acknowledges settlement.
.BANK 4 SLOT 0
.ORG $C528
.SECTION "TradePeriodButtons" FORCE
TradePeriodButtons:
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, AcknowledgeTradePeriod
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, EmptyC4Task
    .DW EmptyC4Task, EmptyC4Task, EmptyC4Task, EmptyC4Task
TradePeriodButtonsEnd:
.ENDS
