; Clear the condition result.
.BANK 4 SLOT 0
.ORG $05C5
.SECTION "TradeAlwaysFalse" FORCE
TradeAlwaysFalse:
    stz.b predicateValue
    rts
TradeAlwaysFalseEnd:
.ENDS

; Set all result bits.
.BANK 4 SLOT 0
.ORG $05C8
.SECTION "TradeAlwaysTrue" FORCE
TradeAlwaysTrue:
    lda.w #$FFFF
    sta.b predicateValue
    rts
TradeAlwaysTrueEnd:
.ENDS

; Save the accumulator byte, long PC and end word around recursive evaluation.
.BANK 4 SLOT 0
.ORG $05CE
.SECTION "TradeNestedCondition" FORCE
TradeNestedCondition:
    lda.b predicateTotal
    pha
    lda.b $02
    pha
    lda.b predicateLimit
    pha
    lda [predicatePC]
    jsr.w EvaluateTradeCondition
    sta.b predicateValue
    pla
    sta.b predicateLimit
    pla
    sta.b $02
    pla
    sta.b predicateTotal
    inc.b predicatePC
    rts
TradeNestedConditionEnd:
.ENDS

; Advance the seed. Use carry from adding the operand to the low result byte.
.BANK 4 SLOT 0
.ORG $05EA
.SECTION "TradeChanceCondition" FORCE
TradeChanceCondition:
    jsr.w AdvanceTradeSeed
    sep #$30
    clc
    adc [predicatePC]
    bcc TradeChanceConditionAt0E
    lda.b #$FF
    bra TradeChanceConditionAt10
TradeChanceConditionAt0E:
    lda.b #$00
TradeChanceConditionAt10:
    sta.b predicateValue
    rep #$30
    inc.b predicatePC
    rts
TradeChanceConditionEnd:
.ENDS

; Test a bit relative to F000 using the next word.
.BANK 4 SLOT 0
.ORG $0601
.SECTION "TradeFlagCondition" FORCE
TradeFlagCondition:
    lda.w #$F000
    sta.b tradeReadBits
    lda [predicatePC]
    tay
    jsr.w TradeTestBit16
    beq TradeFlagConditionAt12
    lda.w #$FFFF
    bra TradeFlagConditionAt15
TradeFlagConditionAt12:
    lda.w #$0000
TradeFlagConditionAt15:
    sta.b predicateValue
    inc.b predicatePC
    inc.b predicatePC
    rts
TradeFlagConditionEnd:
.ENDS

; Compare the byte at a supplied WRAM offset with a literal.
.BANK 4 SLOT 0
.ORG $061D
.SECTION "TradeByteEquals" FORCE
TradeByteEquals:
    lda [predicatePC]
    inc.b predicatePC
    inc.b predicatePC
    tay
    sep #$20
    lda.w $0000,y
    cmp [predicatePC]
    rep #$30
    bne TradeByteEqualsAt17
    lda.w #$FFFF
    bra TradeByteEqualsAt1A
TradeByteEqualsAt17:
    lda.w #$0000
TradeByteEqualsAt1A:
    sta.b predicateValue
    inc.b predicatePC
    rts
TradeByteEqualsEnd:
.ENDS

; Unsigned byte threshold at a supplied offset.
.BANK 4 SLOT 0
.ORG $063C
.SECTION "TradeByteAtLeast" FORCE
TradeByteAtLeast:
    lda [predicatePC]
    inc.b predicatePC
    inc.b predicatePC
    tay
    sep #$20
    lda.w $0000,y
    cmp [predicatePC]
    rep #$30
    bcc TradeByteAtLeastAt17
    lda.w #$FFFF
    bra TradeByteAtLeastAt1A
TradeByteAtLeastAt17:
    lda.w #$0000
TradeByteAtLeastAt1A:
    sta.b predicateValue
    inc.b predicatePC
    rts
TradeByteAtLeastEnd:
.ENDS

; Unsigned word threshold.
.BANK 4 SLOT 0
.ORG $065B
.SECTION "TradeWordAtLeast" FORCE
TradeWordAtLeast:
    lda [predicatePC]
    inc.b predicatePC
    inc.b predicatePC
    tay
    lda.w $0000,y
    cmp [predicatePC]
    bcc TradeWordAtLeastAt13
    lda.w #$FFFF
    bra TradeWordAtLeastAt16
TradeWordAtLeastAt13:
    lda.w #$0000
TradeWordAtLeastAt16:
    sta.b predicateValue
    inc.b predicatePC
    inc.b predicatePC
    rts
TradeWordAtLeastEnd:
.ENDS

; Compare three words with borrow and reject a negative top word.
.BANK 4 SLOT 0
.ORG $0678
.SECTION "TradeAmountAtLeast" FORCE
TradeAmountAtLeast:
    lda [predicatePC]
    inc.b predicatePC
    inc.b predicatePC
    tay
    sec
    lda.w $0000,y
    sbc [predicatePC]
    inc.b predicatePC
    inc.b predicatePC
    lda.w $0002,y
    sbc [predicatePC]
    inc.b predicatePC
    inc.b predicatePC
    lda.w $0004,y
    sbc [predicatePC]
    inc.b predicatePC
    inc.b predicatePC
    bcc TradeAmountAtLeastAt2F
    lda.w $0004,y
    bmi TradeAmountAtLeastAt2F
    lda.w #$FFFF
    bra TradeAmountAtLeastAt32
TradeAmountAtLeastAt2F:
    lda.w #$0000
TradeAmountAtLeastAt32:
    sta.b predicateValue
    rts
TradeAmountAtLeastEnd:
.ENDS

; Test firm 08 against the current FA49 bitmap.
.BANK 4 SLOT 0
.ORG $06AD
.SECTION "TradeOwnedCondition" FORCE
TradeOwnedCondition:
    lda.w #wTradeHoldings
    sta.b tradeReadBits
    lda.b predicateFirm
    and.w #$00FF
    tay
    jsr.w TradeTestBit16
    beq TradeOwnedConditionAt15
    lda.w #$FFFF
    bra TradeOwnedConditionAt18
TradeOwnedConditionAt15:
    lda.w #$0000
TradeOwnedConditionAt18:
    sta.b predicateValue
    rts
TradeOwnedConditionEnd:
.ENDS

; Compare the full owner byte, including its high possession bit.
.BANK 4 SLOT 0
.ORG $06C8
.SECTION "TradeOwnerEquals" FORCE
TradeOwnerEquals:
    sep #$30
    ldx.b predicateFirm
    lda.w wTradeOwners,x
    cmp [predicatePC]
    bne TradeOwnerEqualsAt0F
    lda.b #$FF
    bra TradeOwnerEqualsAt11
TradeOwnerEqualsAt0F:
    lda.b #$00
TradeOwnerEqualsAt11:
    sta.b predicateValue
    rep #$30
    inc.b predicatePC
    rts
TradeOwnerEqualsEnd:
.ENDS

; A low selects two successive EF:5300 offsets. Each opcode calls a local
; reader. The trailing byte negates with bit 7 and folds by AND for bit 0, OR otherwise.
; Termination uses equality after a record. Empty ranges are not safe entry points.
.BANK 4 SLOT 0
.ORG $06E0
.SECTION "EvaluateTradeCondition" FORCE
EvaluateTradeCondition:
    and.w #$00FF
    asl a
    tax
    lda.l MarketRuleOffsets,x
    sta.b predicatePC
    lda.l MarketRuleOffsets+2,x
    sta.b predicateLimit
    sep #$30
    lda.b #$EF
    sta.b predicateBank
    stz.b predicateTotal
    rep #$30
EvaluateTradeConditionLoop1B:
    lda [predicatePC]
    inc.b predicatePC
    and.w #$00FF
    asl a
    tax
    jsr (TradeConditions,x)
    sep #$30
    lda [predicatePC]
    asl a
    bcc EvaluateTradeConditionAt34
    lda.b predicateValue
    eor.b #$FF
    sta.b predicateValue
EvaluateTradeConditionAt34:
    lda [predicatePC]
    lsr a
    bcc EvaluateTradeConditionAt41
    lda.b predicateTotal
    and.b predicateValue
    sta.b predicateTotal
    bra EvaluateTradeConditionAt47
EvaluateTradeConditionAt41:
    lda.b predicateTotal
    ora.b predicateValue
    sta.b predicateTotal
EvaluateTradeConditionAt47:
    rep #$30
    lda.b predicatePC
    inc a
    sta.b predicatePC
    cmp.b predicateLimit
    bne EvaluateTradeConditionLoop1B
    lda.b predicateTotal
    and.w #$00FF
    rts
EvaluateTradeConditionEnd:
.ENDS
