; Refresh holdings and choose a rival. Skip when target is FF.
.BANK 4 SLOT 0
.ORG $A836
.SECTION "CheckTradeChallenge" FORCE
CheckTradeChallenge:
    jsr.w RebuildTradeHoldings
    jsr.w SelectTradeRival
    lda.w wTradeFirm
    cmp.b #$FF
    bne OpenTradeChallenge
    brl ReturnTradeChallenge
CheckTradeChallengeEnd:
.ENDS

; Blank and load the attacker's panel. Prepare four portraits and
; show participation markers before enabling the pointer.
.BANK 4 SLOT 0
.ORG $A846
.SECTION "OpenTradeChallenge" FORCE
OpenTradeChallenge:
    jsr.w FadeTradeOut
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    lda.b #$81
    sta.l NMITIMEN
    wai
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    rep #$30
    lda.w #$7EED
    ldx.w #$54B7
    ldy.w #$6400
    jsr.w UnpackSharedStream
    lda.w #$6400
    sta.b tradeSource
    lda.w #$3600
    sta.b tradeDestination
    lda.w #$0400
    sta.b tradeLength
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
    lda.b #$40
    sta.b $CF
    stz.b tradeScrollStep
    jsr.w WaitTradeTransfer
    jsr.w LoadChallengePortraits
    lda.b #$00
    sta.b tradeGlyphLayout
    stz.b tradeUpdate
    rep #$30
    stz.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$0108
    sta.b tradeScrollOrigin
    lda.w #$A0A0
    sta.b tradeScrollTable
    lda.w #$C7EE
    sta.l A1TL2
    lda.w #$56A9
    sta.w wTradeOamHigh
    lda.w #$A6EA
    sta.w $1818
    sta.w $181C
    lda.w #$4090
    sta.w $1824
    jsr.w MarkTradeTarget
    sep #$30
    lda.b #$50
    tsb.w $1A01
    lda.w wTradeParticipants
    beq OpenTradeChallengeAt9A
    lda.b #$40
    trb.w $1A01
OpenTradeChallengeAt9A:
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$01
    sta.b $99
    lda.b #$40
    sta.b tradeScrollRange
    jsr.w InitTradeScroll
    stz.w wTradeCoinFraction
    lda.b #$50
    sta.w wTradeCoinEnd
    lda.b #$08
    sta.w $A004
    lda.b #$04
    tsb.b tradeHdma
    jsr.w WaitTradePlane
    lda.b #$01
    sta.b $9D
    lda.b #$40
    tsb.b c4PendingTasks
    wai
    lda.b #$42
    sta.l BG12NBA
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$58
    sta.w wTradePanelLines
    lda.b #$10
    ldx.b #$47
    jsr.w SendTradeCommand
    lda.b #$04
    sta.b $A3
    jsr.w FadeTradeIn
    stz.b tradeRepeatTimer
    stz.b tradeUpdate
OpenTradeChallengeEnd:
.ENDS

; Wait for A and clear both negotiation records. Use zero for negative cash.
.BANK 4 SLOT 0
.ORG $A92E
.SECTION "AcceptTradeChallenge" FORCE
AcceptTradeChallenge:
    rep #$30
    lda.w #$0080
    jsr.w WaitTradeButtons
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
    bmi AcceptTradeChallengeAt39
    lda.w wTradeCash
    ldx.w wTradeCashMiddle
    jsr.w FormatTradeAmount
    bra SetChallengeBalance
AcceptTradeChallengeAt39:
    stz.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
AcceptTradeChallengeEnd:
.ENDS

; Copy the full amount into both player balances.
.BANK 4 SLOT 0
.ORG $A96F
.SECTION "SetChallengeBalance" FORCE
SetChallengeBalance:
    lda.b marketWork
    sta.w wTradeBidLimit
    sta.w wTradeBalance
    lda.b marketWorkMid
    sta.w wTradeBidLimitMid
    sta.w wTradeBalanceMid
    lda.b marketWorkHigh
    sta.w wTradeBidLimitHigh
    sta.w wTradeBalanceHigh
    lda.b marketWorkTop
    sta.w wTradeBidLimitTop
    sta.w wTradeBalanceTop
SetChallengeBalanceEnd:
.ENDS

; Vary the target plus weighted firm value. Cap the commitment at the
; rival cash amount and keep the remainder.
.BANK 4 SLOT 0
.ORG $A98F
.SECTION "FundChallenger" FORCE
FundChallenger:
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
    beq FundChallengerAt5B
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
FundChallengerLoop46:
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
    bne FundChallengerLoop46
FundChallengerAt5B:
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
    bcs FundChallengerAt11D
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
FundChallengerAt11D:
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
FundChallengerEnd:
.ENDS

; Compute the opening amount from target, rating and the conditional record.
.BANK 4 SLOT 0
.ORG $AACE
.SECTION "SetOpeningChallenge" FORCE
SetOpeningChallenge:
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
SetOpeningChallengeLoop3A:
    cmp.l $EF21E0,x
    beq SetOpeningChallengeAt4D
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    cpx.w #$00F8
    bne SetOpeningChallengeLoop3A
SetOpeningChallengeAt4D:
    stx.w wTradeOfferRecord
    rep #$30
    lda.l $EF21E1,x
    jsr.w EvaluateTradeCondition
    bne PrepareChallengeBid
    ldx.w #$00F8
    stx.w wTradeOfferRecord
SetOpeningChallengeEnd:
.ENDS

; Apply coefficient and format a ten-step offer in the second side.
.BANK 4 SLOT 0
.ORG $AB2F
.SECTION "PrepareChallengeBid" FORCE
PrepareChallengeBid:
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
    sta.w wTradeOfferTwo
    lda.b marketWorkMid
    sta.w wTradeOfferTwoMid
    lda.b marketWorkHigh
    sta.w wTradeOfferTwoHigh
    lda.b marketWorkTop
    sta.w wTradeOfferTwoTop
    lda.w #$FC08
    ldx.w #$AAAA
    ldy.w #$AAB2
    jsr.w ShiftTradeBytes
    lda.w #$0001
    tsb.w wTradeStepTwo
    lda.w #$000A
    sta.w wTradeStepCount
PrepareChallengeBidEnd:
.ENDS

; Clear the target holding, set defense mode, rebuild owned IDs and
; temporarily clear the firm owner before returning FF.
.BANK 4 SLOT 0
.ORG $AB8E
.SECTION "StartTradeDefense" FORCE
StartTradeDefense:
    lda.w #wTradeHoldings
    sta.b tradeWriteBits
    lda.w wTradeFirm
    and.w #$00FF
    tay
    jsr.w TradeClearBit16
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
    lda.b #$01
    sta.w wTradeDefending
    stz.w wTradeDelayTwo
    lda.b #$02
    sta.w wTradeActionTwo
    lda.b #$64
    sta.w wTradeSideTwo
    lda.w wTradeSideOne
    sta.w wTradeDelayOne
    jsr.w RebuildTradeHoldings
    ldx.w wTradeFirm
    stz.w wTradeOwners,x
    jsr.w FadeTradeOut
    lda.b #$00
    sta.l NMITIMEN
    sta.l HDMAEN
    lda.b #$FF
    sta.b tradeDone
    brl ReturnTradeChallenge
StartTradeDefenseEnd:
.ENDS
