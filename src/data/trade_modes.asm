; EF:1CD3 effect byte, independent of availability and the use mask.
.BANK 4 SLOT 0
.ORG $3179
.SECTION "TradeTacticEffects" FORCE
TradeTacticEffects:
    .DW SetFirstTradeDelay, KeepTradeMessage
    .DW RaiseTradeGauge, LowerTradeGauge
    .DW BoostTradePowerTwo, CutTradePowerTwo
    .DW BoostTradePowerOne, CutTradePowerOne
    .DW DoubleTradeTimerTwo, HalveTradeTimerTwo
    .DW DoubleTradeTimerOne, HalveTradeTimerOne
    .DW RollTradeGaugeFirst, RollTradeGaugeSecond
    .DW RestoreTradeTimerTwo, RestoreTradeTimerOne
    .DW DoubleTradeTarget, HalveTradeTarget
    .DW RaiseTradeVelocity, LowerTradeVelocity
    .DW RaiseHeldFirmFlags, HalveHeldFirmFlags
    .DW RaiseRivalFirmFlags, HalveRivalFirmFlags
TradeTacticEffectsEnd:
.ENDS

; Descriptor byte seven selects immediate execution or reservation.
.BANK 4 SLOT 0
.ORG $3206
.SECTION "TradeTacticModes" FORCE
TradeTacticModes:
    .DW ExecuteTradeTactic, ReserveTradeTactic
    .DW ExecuteTradeTactic, ReserveTradeTactic
TradeTacticModesEnd:
.ENDS

; Write or read, each with reserved, low, high and combined entries.
.BANK 4 SLOT 0
.ORG $3470
.SECTION "TradeDmaModes" FORCE
TradeDmaModes:
    .DW EmptyC4Task, TradeWriteVramLow, TradeWriteVramHigh, TradeWriteVramPair
    .DW EmptyC4Task, TradeReadVramLow, TradeReadVramHigh, TradeReadVramPair
TradeDmaModesEnd:
.ENDS
