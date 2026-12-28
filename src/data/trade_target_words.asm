; Trade text callback words. Each points to the immediately following subroutine.
.BANK 4 SLOT 0
.ORG $A725
.SECTION "PrintMarketCashSlot" FORCE
PrintMarketCashSlot:
    .DW PrintMarketCash
PrintMarketCashSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $A73A
.SECTION "PrintMarketOwnerSlot" FORCE
PrintMarketOwnerSlot:
    .DW PrintMarketOwner
PrintMarketOwnerSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $A759
.SECTION "PrintMarketAreaSlot" FORCE
PrintMarketAreaSlot:
    .DW PrintMarketArea
PrintMarketAreaSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $AEA1
.SECTION "PrintChallengeCashSlot" FORCE
PrintChallengeCashSlot:
    .DW PrintChallengeCash
PrintChallengeCashSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $AEB6
.SECTION "PrintDefendingPlayerSlot" FORCE
PrintDefendingPlayerSlot:
    .DW PrintDefendingPlayer
PrintDefendingPlayerSlotEnd:
.ENDS

.BANK 4 SLOT 0
.ORG $AED5
.SECTION "PrintChallengerAreaSlot" FORCE
PrintChallengerAreaSlot:
    .DW PrintChallengerArea
PrintChallengerAreaSlotEnd:
.ENDS
