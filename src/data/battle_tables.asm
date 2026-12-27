; Phase selectors 0..5, independent of execution order.
.BANK 2 SLOT 0
.ORG $0058
.SECTION "BattlePhaseHandlers" FORCE
BattlePhaseHandlers:
    .DW StartBattleRound
    .DW CollectBattleCommands
    .DW SelectEnemyCommands
    .DW PreparePartyTurn
    .DW RunBattleTurns
    .DW EndBattleRound
BattlePhaseHandlersEnd:
.ENDS

; Outcome low nibble. Selectors 5..15 share just the final call and RTS.
.BANK 2 SLOT 0
.ORG $0849
.SECTION "BattleResultHandlers" FORCE
BattleResultHandlers:
    .DW PresentVictory
    .DW PresentResultOne
    .DW PresentDefeat
    .DW PresentEscape
    .DW NormalizeModeResult
    .DW EndEscapePresentation, EndEscapePresentation, EndEscapePresentation
    .DW EndEscapePresentation, EndEscapePresentation, EndEscapePresentation
    .DW EndEscapePresentation, EndEscapePresentation, EndEscapePresentation
    .DW EndEscapePresentation, EndEscapePresentation
BattleResultHandlersEnd:
.ENDS
