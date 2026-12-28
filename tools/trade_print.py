"""Trade text dispatch through a pointer to a local word, sometimes via a directory."""
from .cartridge import require

DIRECTORY = 0x44B72
# Name, word, first immediate or directory reader, permitted entry shape.
SLOTS = (
    ("DrawRoundFirmSlot", 0x447D2, 0x447CB, "center"),
    ("DrawTradePauseSlot", 0x447E2, 0x447DB, "center"),
    ("TradeDecision4DSlot", 0x4481E, 0x447FE, "center"),
    ("TradeDecision4ESlot", 0x44827, 0x44808, "center"),
    ("TradeDecision50Slot", 0x44830, 0x4480D, "center"),
    ("TradeDecision51Slot", 0x44839, 0x44817, "center"),
    ("TradeDecisionLockedSlot", 0x44842, 0x447EB, "center"),
    ("DrawSecondTradeOfferSlot", 0x44863, 0x44850, "right"),
    ("DrawTradeCounterSlot", 0x44881, 0x4487A, "right"),
    ("DrawTradePassSlot", 0x448AB, 0x44898, "right"),
    ("DrawSecondTradeTacticSlot", 0x448C0, 0x448B9, "right"),
    ("DrawSecondTacticCueSlot", 0x448EE, 0x448DB, "right"),
    ("DrawTradeFollowUpSlot", 0x44998, 0x4498B, "right"),
    ("TradePhraseOnlySlot", 0x44B8E, 0x4492A, "phrase"),
    ("TradePhrasePlayerSlot", 0x44B94, 0x4492A, "phrase"),
    ("TradePhraseRivalSlot", 0x44BA0, 0x4492A, "phrase"),
    ("TradePhraseFirmSlot", 0x44BAC, 0x4492A, "phrase"),
    ("TradePhrasePlayerTitleSlot", 0x44BB8, 0x4492A, "phrase"),
    ("TradePhraseReferenceSlot", 0x44BC4, 0x4492A, "phrase"),
    ("TradePhrasePlayerFirmSlot", 0x44BCD, 0x4492A, "phrase"),
    ("TradePhraseRivalFirmSlot", 0x44BDC, 0x4492A, "phrase"),
    ("TradePhraseFirmPlayerSlot", 0x44BEB, 0x4492A, "phrase"),
    ("TradePhraseFirmRivalSlot", 0x44BFA, 0x4492A, "phrase"),
    ("TradePhraseFirstOfferSlot", 0x44C09, 0x4492A, "phrase"),
    ("TradePhraseFirmTacticSlot", 0x44C3C, 0x4492A, "phrase"),
    ("TradePhraseRivalTacticSlot", 0x44C4B, 0x4492A, "phrase"),
    ("TradePhraseEndSlot", 0x44C5A, 0x4492A, "phrase"),
    ("PrintCashChoiceSlot", 0x45A9E, 0x45A5D, "right"),
    ("PrintAllCashSlot", 0x45AC2, 0x45A55, "right"),
    ("DrawCashLimitSlot", 0x45B75, 0x45B56, "right"),
    ("DrawTradeEstimateSlot", 0x46422, 0x4641B, "right"),
    ("DrawBidRivalNameSlot", 0x47B34, 0x47B02, "center"),
    ("DrawBidPlayerNameSlot", 0x47B40, 0x47B0D, "center"),
    ("DrawDashboardRatingSlot", 0x47DA7, 0x47CB3, "right"),
    ("DrawDashboardPeriodSlot", 0x47DDE, 0x47CBE, "right"),
    ("DrawSavedTradeAmountSlot", 0x43D8C, 0x4814F, "both"),
    ("DrawSavedTradeValueSlot", 0x43DB5, 0x48183, "right"),
    ("DrawStandingPeriodSlot", 0x499D6, 0x499CF, "center"),
    ("PrintMarketCashSlot", 0x4A725, 0x4A60C, "right"),
    ("PrintMarketOwnerSlot", 0x4A73A, 0x4A5B0, "right"),
    ("PrintMarketAreaSlot", 0x4A759, 0x4A6AC, "right"),
    ("PrintChallengeCashSlot", 0x4AEA1, 0x4ADB1, "right"),
    ("PrintDefendingPlayerSlot", 0x4AEB6, 0x4AD12, "right"),
    ("PrintChallengerAreaSlot", 0x4AED5, 0x4AE26, "right"),
    ("DrawTradeSummaryAreaSlot", 0x4C3DC, 0x4C2F1, "right"),
    ("PrintTradePeriodNumberSlot", 0x4C5A2, 0x4C553, "right"),
    ("HideTradeIncomeSlot", 0x4C6B6, 0x4C678, "right"),
    ("DrawPeriodAreaSlot", 0x4C6DE, 0x4C5DF, "right"),
)
PHRASES = tuple(p for _, p, _, kind in SLOTS if kind == "phrase")
LAYOUTS = {
    "TradePhraseList": (DIRECTORY, 14, 0x4492A, 0xBF, 0, "trade phrase pointers"),
    **{name: (p, 1, reader, 0xBF if p in PHRASES else 0xA2,
              DIRECTORY-p if p in PHRASES else 0, "bank-local calls")
       for name, p, reader, kind in SLOTS},
}


def allowed(*modes):
    return tuple(name for name, _, _, kind in SLOTS if kind in modes)


def inspect(name, image, instructions, words):
    if name == "TradePhraseList":
        require(words == [p & 65535 for p in PHRASES], "Trade phrase directory mismatch")
        for pc in (0x4492A, 0x4497D, 0x44A01, 0x44A5E, 0x44B3D, 0x44B69):
            require(instructions.get(pc) == 4 and image[pc:pc+4] == bytes.fromhex("bf724bc4"),
                    "Trade phrase load")
        return dict(directory=allowed("phrase"))
    p = LAYOUTS[name][0]
    require(words == [(p+2) & 65535] and p+2 in instructions, "Expected adjacent printer")
    return dict(targets=[dict(address=f"C4:{words[0]:04X}", reviewed=True)])
