; Pre-scaled notice byte. Zero is the empty RTS.
.BANK 4 SLOT 0
.ORG $477C
.SECTION "TradeNoticeHandlers" FORCE
TradeNoticeHandlers:
    .DW EmptyC4Task, ShowTradeRound
    .DW ShowTradePause, ShowTradeDecision
    .DW ShowSecondTradeOffer, ShowSecondTradeTactic
    .DW ShowTradeCounter, ShowSecondTradePass
    .DW ShowSecondTacticCue, IntroduceSecondTactic
    .DW ExecuteSecondTactic, ShowTradeFollowUp
    .DW ShowFirstTradeOffer, ShowFirstTradeTactic
    .DW ShowFirstTradePass, IntroduceFirstTactic
    .DW ExecuteFirstTactic, ProcessReservedTactics
TradeNoticeHandlersEnd:
.ENDS
