; Clear both side records. Format nonnegative cash or substitute the minimum.
.BANK 4 SLOT 0
.ORG $9E1D
.SECTION "FundAcquisition" FORCE
FundAcquisition:
    jsr.w TradeCue1804
    jsr.w WaitTradeCommand
    lda.w #$0081
    ldx.w #$0010
    ldy.w #$0000
    jsr.w SendTradeCommand
    stz.w wTradeSideOne
    lda.w #$00B4
    ldx.w #$AA43
    ldy.w #$AA44
    mvn $7E,$7E
    ldy.w wTradeCashHigh
    bmi FundAcquisitionAt31
    lda.w wTradeCash
    ldx.w wTradeCashMiddle
    jsr.w FormatTradeAmount
    bra ReserveAcquisitionUnit
FundAcquisitionAt31:
    lda.w wTradeBidUnit
    sta.b marketWork
    lda.w wTradeBidUnitMid
    sta.b marketWorkMid
    lda.w wTradeBidUnitHigh
    sta.b marketWorkHigh
    lda.w wTradeBidUnitTop
    sta.b marketWorkTop
FundAcquisitionEnd:
.ENDS

; Deduct the packed unit from both player balances. For an eligible
; rival, clear notice flag 61 and refresh participants.
.BANK 4 SLOT 0
.ORG $9E62
.SECTION "ReserveAcquisitionUnit" FORCE
ReserveAcquisitionUnit:
    sed
    sec
    lda.b marketWork
    sbc.w wTradeBidUnit
    sta.w wTradeBidLimit
    sta.w wTradeBalance
    lda.b marketWorkMid
    sbc.w wTradeBidUnitMid
    sta.w wTradeBidLimitMid
    sta.w wTradeBalanceMid
    lda.b marketWorkHigh
    sbc.w wTradeBidUnitHigh
    sta.w wTradeBidLimitHigh
    sta.w wTradeBalanceHigh
    lda.b marketWorkTop
    sbc.w wTradeBidUnitTop
    sta.w wTradeBidLimitTop
    sta.w wTradeBalanceTop
    cld
    lda.w wTradeRival
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290B,x
    jsr.w EvaluateTradeCondition
    beq FundRivalDefense
    lda.w #$01FE
    ldx.w #$3100
    ldy.w #$3101
    mvn $7E,$7E
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0880
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$014C
    jsr.w DrawTradeCaption
    lda.w #$1100
    sta.b tradePlaneOffset
    lda.w #$1300
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    lda.w #$003C
    jsr.w WaitTradeFrames
    lda.w #$FAA0
    sta.b tradeWriteBits
    ldy.w #$0061
    jsr.w TradeClearBit16
    jsr.w ListTradeParticipants
ReserveAcquisitionUnitEnd:
.ENDS

; Add the plan-weighted signed firm value to the target. Normalize, vary
; and format the rival budget. Limit to available group cash, using all
; of it if the target is the group's reference.
.BANK 4 SLOT 0
.ORG $9EE7
.SECTION "FundRivalDefense" FORCE
FundRivalDefense:
    stz.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    lda.w wTradeRival
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2AE0,x
    and.w #$00FF
    beq FundRivalDefenseAt5B
    tax
    sep #$20
    lda.b #$06
    sta.l WRMPYA
    lda.w wTradeFirm
    sta.l WRMPYB
    rep #$30
    nop
    nop
    nop
    lda.l RDMPYL
    tay
    lda.w wTradeFirmValues,y
    sta.b $8C
    lda.w wTradeFirmValuesMid,y
    sta.b $8E
    lda.w wTradeFirmValuesHigh,y
    sta.b $90
    clc
FundRivalDefenseLoop46:
    lda.b marketWork
    adc.b $8C
    sta.b marketWork
    lda.b marketWorkMid
    adc.b $8E
    sta.b marketWorkMid
    lda.b marketWorkHigh
    adc.b $90
    sta.b marketWorkHigh
    dex
    bne FundRivalDefenseLoop46
FundRivalDefenseAt5B:
    clc
    lda.b marketWork
    adc.w wTradeTargetValue
    sta.b marketWork
    lda.b marketWorkMid
    adc.w wTradeTargetMid
    sta.b marketWorkMid
    lda.b marketWorkHigh
    adc.w wTradeTargetHigh
    sta.b marketWorkHigh
    lda.w #$0A00
    ldx.w #$0010
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b $90
    pha
    lda.w wTradeRival
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF2AE3,x
    sta.w wTradeSideOne
    rep #$30
    lda.l $EF2AE1,x
    and.w #$00FF
    tay
    ldx.b $8E
    jsr.w VaryTradeAmount
    stz.b marketWorkHigh
    pla
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w FormatTradeAmount
    lda.b marketWork
    sta.w wTradeFundsOne
    sta.w wTradeReserveOne
    lda.b marketWorkMid
    sta.w wTradeFundsOneMid
    sta.w wTradeReserveOneMid
    lda.b marketWorkHigh
    sta.w wTradeFundsOneHigh
    sta.w wTradeReserveOneHigh
    lda.b marketWorkTop
    sta.w wTradeFundsOneTop
    sta.w wTradeReserveOneTop
    lda.w wTradeFirm
    jsr.w CalculateTradeCash
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    sep #$20
    cmp.w wTradeFirm
    rep #$30
    beq FundRivalDefenseAt10C
    sed
    sec
    lda.b marketWork
    sbc.w wTradeFundsOne
    lda.b marketWorkMid
    sbc.w wTradeFundsOneMid
    lda.b marketWorkHigh
    sbc.w wTradeFundsOneHigh
    lda.b marketWorkTop
    sbc.w wTradeFundsOneTop
    bcs StoreRivalRemainder
FundRivalDefenseAt10C:
    lda.b marketWork
    sta.w wTradeFundsOne
    sta.w wTradeReserveOne
    lda.b marketWorkMid
    sta.w wTradeFundsOneMid
    sta.w wTradeReserveOneMid
    lda.b marketWorkHigh
    sta.w wTradeFundsOneHigh
    sta.w wTradeReserveOneHigh
    lda.b marketWorkTop
    sta.w wTradeFundsOneTop
    sta.w wTradeReserveOneTop
FundRivalDefenseEnd:
.ENDS

; Record group cash minus committed funds in four words.
.BANK 4 SLOT 0
.ORG $A013
.SECTION "StoreRivalRemainder" FORCE
StoreRivalRemainder:
    sec
    lda.b marketWork
    sbc.w wTradeFundsOne
    sta.w wTradeUncommitted
    lda.b marketWorkMid
    sbc.w wTradeFundsOneMid
    sta.w wTradeUncommittedMid
    lda.b marketWorkHigh
    sbc.w wTradeFundsOneHigh
    sta.w wTradeUncommittedHigh
    lda.b marketWorkTop
    sbc.w wTradeFundsOneTop
    sta.w wTradeUncommittedTop
    cld
StoreRivalRemainderEnd:
.ENDS

; Scale the normalized target by the rival area rating and a conditional
; firm coefficient. Use EF:22D8 in the default record at offset F8.
.BANK 4 SLOT 0
.ORG $A035
.SECTION "SetOpeningDefense" FORCE
SetOpeningDefense:
    lda.w #$0B06
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b $90
    pha
    lda.w wTradeRival
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    sta.b $8C
    lda.w wTradeRivalArea
    and.w #$00FF
    ora.b $8C
    tax
    sep #$20
    lda.b $8F
    sta.l WRMPYA
    lda.w wTradeRatings,x
    sta.l WRMPYB
    lda.w wTradeFirm
    ldx.w #$0000
SetOpeningDefenseLoop3A:
    cmp.l $EF21E0,x
    beq SetOpeningDefenseAt4D
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$00F8
    bne SetOpeningDefenseLoop3A
SetOpeningDefenseAt4D:
    stx.w wTradeOfferRecord
    rep #$30
    lda.l $EF21E1,x
    jsr.w EvaluateTradeCondition
    bne PrepareDefensiveOffer
    ldx.w #$00F8
    stx.w wTradeOfferRecord
SetOpeningDefenseEnd:
.ENDS

; Apply the selected coefficient and exponent. Format a ten-step bid
; and force the low digit of the step odd.
.BANK 4 SLOT 0
.ORG $A096
.SECTION "PrepareDefensiveOffer" FORCE
PrepareDefensiveOffer:
    ldx.w wTradeOfferRecord
    lda.l $EF21E2,x
    tay
    lda.l RDMPYL
    ldx.w #$0000
    jsr.w MultiplyTradeAmount
    stz.b marketWorkHigh
    pla
    and.w #$00FF
    sec
    sbc.w #$0007
    and.w #$00FF
    xba
    ora.w #$0006
    ldx.w #$0A00
    txy
    jsr.w ShiftTradeBytes
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w FormatTradeAmount
    lda.b marketWork
    sta.w wTradeOfferOne
    lda.b marketWorkMid
    sta.w wTradeOfferOneMid
    lda.b marketWorkHigh
    sta.w wTradeOfferOneHigh
    lda.b marketWorkTop
    sta.w wTradeOfferOneTop
    lda.w #$FC08
    ldx.w #$AA4F
    ldy.w #$AA57
    jsr.w ShiftTradeBytes
    lda.w #$0001
    tsb.w wTradeStepOne
    lda.w #$000A
    sta.w wTradeStepCountOne
PrepareDefensiveOfferEnd:
.ENDS

; Set the rival bit, initialize both powers from the firm descriptor
; and hand off to negotiation with the first side already bidding.
.BANK 4 SLOT 0
.ORG $A0F5
.SECTION "BeginAcquisition" FORCE
BeginAcquisition:
    lda.w #$FAA0
    sta.b tradeWriteBits
    lda.w wTradeRival
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF290F,x
    and.w #$00FF
    tay
    jsr.w TradeSetBit16
    lda.w wTradeFirm
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF0A8F,x
    sta.w wTradePowerOne
    sta.w wTradePowerTwo
    sep #$30
    stz.b tradeResult
    stz.w wTradeDefending
    stz.w wTradeDelayOne
    lda.b #$02
    sta.w wTradeActionOne
    lda.b #$64
    sta.w wTradeSideTwo
    sta.w wTradeDelayTwo
    jsr.w FadeTradeOut
    lda.b #$00
    sta.l NMITIMEN
    sta.l HDMAEN
    lda.b #$FF
    sta.b tradeDone
    brl LeaveTargetMenu
BeginAcquisitionEnd:
.ENDS
