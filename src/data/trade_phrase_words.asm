; Trade text callback words. Each points to the immediately following subroutine.
.BANK 4 SLOT 0
.ORG $47D2
.SECTION "DrawRoundFirmSlot" FORCE
DrawRoundFirmSlot:
    .DW DrawRoundFirm
DrawRoundFirmSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $47E2
.SECTION "DrawTradePauseSlot" FORCE
DrawTradePauseSlot:
    .DW DrawTradePause
DrawTradePauseSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $481E
.SECTION "TradeDecision4DSlot" FORCE
TradeDecision4DSlot:
    .DW TradeDecision4D
TradeDecision4DSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4827
.SECTION "TradeDecision4ESlot" FORCE
TradeDecision4ESlot:
    .DW TradeDecision4E
TradeDecision4ESlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4830
.SECTION "TradeDecision50Slot" FORCE
TradeDecision50Slot:
    .DW TradeDecision50
TradeDecision50SlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4839
.SECTION "TradeDecision51Slot" FORCE
TradeDecision51Slot:
    .DW TradeDecision51
TradeDecision51SlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4842
.SECTION "TradeDecisionLockedSlot" FORCE
TradeDecisionLockedSlot:
    .DW TradeDecisionLocked
TradeDecisionLockedSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4863
.SECTION "DrawSecondTradeOfferSlot" FORCE
DrawSecondTradeOfferSlot:
    .DW DrawSecondTradeOffer
DrawSecondTradeOfferSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4881
.SECTION "DrawTradeCounterSlot" FORCE
DrawTradeCounterSlot:
    .DW DrawTradeCounter
DrawTradeCounterSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $48AB
.SECTION "DrawTradePassSlot" FORCE
DrawTradePassSlot:
    .DW DrawTradePass
DrawTradePassSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $48C0
.SECTION "DrawSecondTradeTacticSlot" FORCE
DrawSecondTradeTacticSlot:
    .DW DrawSecondTradeTactic
DrawSecondTradeTacticSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $48EE
.SECTION "DrawSecondTacticCueSlot" FORCE
DrawSecondTacticCueSlot:
    .DW DrawSecondTacticCue
DrawSecondTacticCueSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4998
.SECTION "DrawTradeFollowUpSlot" FORCE
DrawTradeFollowUpSlot:
    .DW DrawTradeFollowUp
DrawTradeFollowUpSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4B8E
.SECTION "TradePhraseOnlySlot" FORCE
TradePhraseOnlySlot:
    .DW TradePhraseOnly
TradePhraseOnlySlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4B94
.SECTION "TradePhrasePlayerSlot" FORCE
TradePhrasePlayerSlot:
    .DW TradePhrasePlayer
TradePhrasePlayerSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BA0
.SECTION "TradePhraseRivalSlot" FORCE
TradePhraseRivalSlot:
    .DW TradePhraseRival
TradePhraseRivalSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BAC
.SECTION "TradePhraseFirmSlot" FORCE
TradePhraseFirmSlot:
    .DW TradePhraseFirm
TradePhraseFirmSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BB8
.SECTION "TradePhrasePlayerTitleSlot" FORCE
TradePhrasePlayerTitleSlot:
    .DW TradePhrasePlayerTitle
TradePhrasePlayerTitleSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BC4
.SECTION "TradePhraseReferenceSlot" FORCE
TradePhraseReferenceSlot:
    .DW TradePhraseReference
TradePhraseReferenceSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BCD
.SECTION "TradePhrasePlayerFirmSlot" FORCE
TradePhrasePlayerFirmSlot:
    .DW TradePhrasePlayerFirm
TradePhrasePlayerFirmSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BDC
.SECTION "TradePhraseRivalFirmSlot" FORCE
TradePhraseRivalFirmSlot:
    .DW TradePhraseRivalFirm
TradePhraseRivalFirmSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BEB
.SECTION "TradePhraseFirmPlayerSlot" FORCE
TradePhraseFirmPlayerSlot:
    .DW TradePhraseFirmPlayer
TradePhraseFirmPlayerSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4BFA
.SECTION "TradePhraseFirmRivalSlot" FORCE
TradePhraseFirmRivalSlot:
    .DW TradePhraseFirmRival
TradePhraseFirmRivalSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4C09
.SECTION "TradePhraseFirstOfferSlot" FORCE
TradePhraseFirstOfferSlot:
    .DW TradePhraseFirstOffer
TradePhraseFirstOfferSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4C3C
.SECTION "TradePhraseFirmTacticSlot" FORCE
TradePhraseFirmTacticSlot:
    .DW TradePhraseFirmTactic
TradePhraseFirmTacticSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4C4B
.SECTION "TradePhraseRivalTacticSlot" FORCE
TradePhraseRivalTacticSlot:
    .DW TradePhraseRivalTactic
TradePhraseRivalTacticSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $4C5A
.SECTION "TradePhraseEndSlot" FORCE
TradePhraseEndSlot:
    .DW TradePhraseEnd
TradePhraseEndSlotEnd:
.ENDS

; Each word addresses another word, consumed by JSR ($0000,X).
.BANK 4 SLOT 0
.ORG $4B72
.SECTION "TradePhraseList" FORCE
TradePhraseList:
    .DW TradePhraseOnlySlot
    .DW TradePhrasePlayerSlot
    .DW TradePhraseRivalSlot
    .DW TradePhraseFirmSlot
    .DW TradePhrasePlayerTitleSlot
    .DW TradePhraseReferenceSlot
    .DW TradePhrasePlayerFirmSlot
    .DW TradePhraseRivalFirmSlot
    .DW TradePhraseFirmPlayerSlot
    .DW TradePhraseFirmRivalSlot
    .DW TradePhraseFirstOfferSlot
    .DW TradePhraseFirmTacticSlot
    .DW TradePhraseRivalTacticSlot
    .DW TradePhraseEndSlot
TradePhraseListEnd:
.ENDS
