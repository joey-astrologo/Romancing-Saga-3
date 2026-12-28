; Render only the selected phrase.
.BANK 4 SLOT 0
.ORG $4B90
.SECTION "TradePhraseOnly" FORCE
TradePhraseOnly:
    jsr.w DrawTradePhrase
    rts
TradePhraseOnlyEnd:
.ENDS

; Prefix the player name and separator.
.BANK 4 SLOT 0
.ORG $4B96
.SECTION "TradePhrasePlayer" FORCE
TradePhrasePlayer:
    jsr.w DrawTradePlayer
    jsr.w DrawTradeSeparator
    jsr.w DrawTradePhrase
    rts
TradePhrasePlayerEnd:
.ENDS

; Prefix the rival and separator.
.BANK 4 SLOT 0
.ORG $4BA2
.SECTION "TradePhraseRival" FORCE
TradePhraseRival:
    jsr.w DrawTradeRival
    jsr.w DrawTradeSeparator
    jsr.w DrawTradePhrase
    rts
TradePhraseRivalEnd:
.ENDS

; Prefix the firm and separator.
.BANK 4 SLOT 0
.ORG $4BAE
.SECTION "TradePhraseFirm" FORCE
TradePhraseFirm:
    jsr.w DrawTradeTarget
    jsr.w DrawTradeSeparator
    jsr.w DrawTradePhrase
    rts
TradePhraseFirmEnd:
.ENDS

; Include the FA94 title after the player name.
.BANK 4 SLOT 0
.ORG $4BBA
.SECTION "TradePhrasePlayerTitle" FORCE
TradePhrasePlayerTitle:
    jsr.w DrawTradePlayer
    jsr.w DrawTradePlayerTitle
    jsr.w DrawTradePhrase
    rts
TradePhrasePlayerTitleEnd:
.ENDS

; Use the rival reference name directly.
.BANK 4 SLOT 0
.ORG $4BC6
.SECTION "TradePhraseReference" FORCE
TradePhraseReference:
    jsr.w DrawTradeReference
    jsr.w DrawTradePhrase
    rts
TradePhraseReferenceEnd:
.ENDS

; Player, separator, firm, phrase.
.BANK 4 SLOT 0
.ORG $4BCF
.SECTION "TradePhrasePlayerFirm" FORCE
TradePhrasePlayerFirm:
    jsr.w DrawTradePlayer
    jsr.w DrawTradeSeparator
    jsr.w DrawTradeTarget
    jsr.w DrawTradePhrase
    rts
TradePhrasePlayerFirmEnd:
.ENDS

; Rival, separator, firm, phrase.
.BANK 4 SLOT 0
.ORG $4BDE
.SECTION "TradePhraseRivalFirm" FORCE
TradePhraseRivalFirm:
    jsr.w DrawTradeRival
    jsr.w DrawTradeSeparator
    jsr.w DrawTradeTarget
    jsr.w DrawTradePhrase
    rts
TradePhraseRivalFirmEnd:
.ENDS

; Firm, separator, player, phrase.
.BANK 4 SLOT 0
.ORG $4BED
.SECTION "TradePhraseFirmPlayer" FORCE
TradePhraseFirmPlayer:
    jsr.w DrawTradeTarget
    jsr.w DrawTradeSeparator
    jsr.w DrawTradePlayer
    jsr.w DrawTradePhrase
    rts
TradePhraseFirmPlayerEnd:
.ENDS

; Firm, separator, rival, phrase.
.BANK 4 SLOT 0
.ORG $4BFC
.SECTION "TradePhraseFirmRival" FORCE
TradePhraseFirmRival:
    jsr.w DrawTradeTarget
    jsr.w DrawTradeSeparator
    jsr.w DrawTradeRival
    jsr.w DrawTradePhrase
    rts
TradePhraseFirmRivalEnd:
.ENDS

; Set action 2 and display the first offer or pass when zero.
.BANK 4 SLOT 0
.ORG $4C0B
.SECTION "TradePhraseFirstOffer" FORCE
TradePhraseFirstOffer:
    sep #$30
    stz.w wTradeDelayOne
    lda.b #$02
    sta.w wTradeActionOne
    rep #$30
    lda.w wTradeOfferOne
    ora.w $AA51
    ora.w $AA53
    ora.w $AA55
    beq TradePhraseFirstOfferAt2A
    lda.w #$0008
    ldx.w #$AA4F
    jsr.w DrawTradeAmount
    lda.w #$0045
    jsr.w DrawTradeCaption
    rts
TradePhraseFirstOfferAt2A:
    lda.w #$004B
    jsr.w DrawTradeCaption
    rts
TradePhraseFirstOfferEnd:
.ENDS

; Print the firm with its tactic.
.BANK 4 SLOT 0
.ORG $4C3E
.SECTION "TradePhraseFirmTactic" FORCE
TradePhraseFirmTactic:
    jsr.w DrawTradeTarget
    jsr.w DrawTradeJoin
    jsr.w DrawTacticLabel
    jsr.w DrawTradeSuffix
    rts
TradePhraseFirmTacticEnd:
.ENDS

; Print the reference firm with its tactic.
.BANK 4 SLOT 0
.ORG $4C4D
.SECTION "TradePhraseRivalTactic" FORCE
TradePhraseRivalTactic:
    jsr.w DrawTradeReference
    jsr.w DrawTradeJoin
    jsr.w DrawTacticLabel
    jsr.w DrawTradeSuffix
    rts
TradePhraseRivalTacticEnd:
.ENDS

; Use caption 49 alone.
.BANK 4 SLOT 0
.ORG $4C5C
.SECTION "TradePhraseEnd" FORCE
TradePhraseEnd:
    jsr.w DrawTradeEndPhrase
    rts
TradePhraseEndEnd:
.ENDS

; Draw up to eight bytes at 7E:F300.
.BANK 4 SLOT 0
.ORG $4C60
.SECTION "DrawTradePlayer" FORCE
DrawTradePlayer:
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    rts
DrawTradePlayerEnd:
.ENDS

; Low nibble of FA94 selects the caption starting at AD.
.BANK 4 SLOT 0
.ORG $4C6A
.SECTION "DrawTradePlayerTitle" FORCE
DrawTradePlayerTitle:
    clc
    lda.w $FA94
    and.w #$000F
    adc.w #$00AD
    jsr.w DrawTradeCaption
    rts
DrawTradePlayerTitleEnd:
.ENDS

; Substitute caption 43 if reference and target are identical.
.BANK 4 SLOT 0
.ORG $4C78
.SECTION "DrawTradeRival" FORCE
DrawTradeRival:
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    sep #$20
    cmp.w wTradeFirm
    rep #$30
    bne DrawTradeReference
    lda.w #$0043
    jsr.w DrawTradeCaption
    rts
DrawTradeRivalEnd:
.ENDS

; Resolve the reference firm and draw its name.
.BANK 4 SLOT 0
.ORG $4C8E
.SECTION "DrawTradeReference" FORCE
DrawTradeReference:
    lda.w wTradeRival
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    jsr.w DrawTradeFirmName
    rts
DrawTradeReferenceEnd:
.ENDS

; Display the current firm.
.BANK 4 SLOT 0
.ORG $4C9B
.SECTION "DrawTradeTarget" FORCE
DrawTradeTarget:
    lda.w wTradeFirm
    jsr.w DrawTradeFirmName
    rts
DrawTradeTargetEnd:
.ENDS

; Offset the phrase by 7D.
.BANK 4 SLOT 0
.ORG $4CA2
.SECTION "DrawTradePhrase" FORCE
DrawTradePhrase:
    clc
    lda.b tacticPhrase
    and.w #$00FF
    adc.w #$007D
    jsr.w DrawTradeCaption
    rts
DrawTradePhraseEnd:
.ENDS

; Offset the tactic by 55.
.BANK 4 SLOT 0
.ORG $4CAF
.SECTION "DrawTacticLabel" FORCE
DrawTacticLabel:
    clc
    lda.b tacticLabel
    and.w #$00FF
    adc.w #$0055
    jsr.w DrawTradeCaption
    rts
DrawTacticLabelEnd:
.ENDS

; Print captions 3B and 33 together.
.BANK 4 SLOT 0
.ORG $4CBC
.SECTION "DrawTradeSeparator" FORCE
DrawTradeSeparator:
    lda.w #$003B
    jsr.w DrawTradeCaption
    lda.w #$0033
    jsr.w DrawTradeCaption
    rts
DrawTradeSeparatorEnd:
.ENDS

; Caption 3C.
.BANK 4 SLOT 0
.ORG $4CC9
.SECTION "DrawTradeJoin" FORCE
DrawTradeJoin:
    lda.w #$003C
    jsr.w DrawTradeCaption
    rts
DrawTradeJoinEnd:
.ENDS

; Caption 48.
.BANK 4 SLOT 0
.ORG $4CD0
.SECTION "DrawTradeSuffix" FORCE
DrawTradeSuffix:
    lda.w #$0048
    jsr.w DrawTradeCaption
    rts
DrawTradeSuffixEnd:
.ENDS

; Caption 49.
.BANK 4 SLOT 0
.ORG $4CD7
.SECTION "DrawTradeEndPhrase" FORCE
DrawTradeEndPhrase:
    lda.w #$0049
    jsr.w DrawTradeCaption
    rts
DrawTradeEndPhraseEnd:
.ENDS
