; Draw pre-settlement values, advance the period and wrap 20000 to 10000.
; Save old rank before the inactive simulation.
.BANK 4 SLOT 0
.ORG $C467
.SECTION "AdvanceTradeCalendar" FORCE
AdvanceTradeCalendar:
    jsr.w InitTradeDashboard
    rep #$30
    jsr.w DrawPeriodSummary
    stz.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    stz.b tradeLayer1X
    stz.b tradeLayer1Y
    stz.b tradeLayer2X
    stz.b tradeLayer2Y
    lda.w wTradePeriod
    inc a
    cmp.w #$4E20
    bcc AdvanceTradeCalendarAt2B
    lda.w #$2710
AdvanceTradeCalendarAt2B:
    sta.w wTradePeriod
    sep #$30
    lda.b #$81
    sta.l NMITIMEN
    jsr.w WaitTradeFrame
    lda.b #$10
    ldx.b #$51
    jsr.w SendTradeCommand
    jsr.w FadeTradeIn
    lda.w wTradeRank
    sta.w wTradeOldRank
AdvanceTradeCalendarEnd:
.ENDS

; Rebuild ownership, ratings, products, prices and firm values. Settle and
; refresh ratings again, then recompute all reports. Display the previous
; period number while staging the new totals.
.BANK 4 SLOT 0
.ORG $C4B0
.SECTION "RecalculateTradePeriod" FORCE
RecalculateTradePeriod:
    jsr.w RebuildTradeHoldings
    stz.w wTradeActive
    jsr.w PrepareTradeRatings
    jsr.w BuildTradeClusters
    jsr.w BuildTradePrices
    jsr.w BuildFirmValues
    jsr.w UpdateTradeEconomy
    jsr.w PrepareTradeRatings
    jsr.w BuildTradeAreaReport
    rep #$30
    jsr.w BuildTradeRanking
    jsr.w ListTradeParticipants
    jsr.w SumParticipantFunds
    jsr.w SumParticipantAssets
    jsr.w ListQualifiedFirms
    jsr.w SumQualifiedAssets
    dec.w wTradePeriod
    jsr.w DrawPeriodSummary
    inc.w wTradePeriod
    stz.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    lda.w #$40B8
    sta.w $1824
    sep #$30
    lda.b #$18
    ldx.b #$7B
    ldy.b #$80
    jsr.w SendTradeCommand
    lda.b #$81
    ldx.b #$00
    txy
    jsr.w SendTradeCommand
    lda.b #$04
    sta.b $A3
RecalculateTradePeriodEnd:
.ENDS

; Wait for A. No other button advances.
.BANK 4 SLOT 0
.ORG $C511
.SECTION "WaitTradePeriodAck" FORCE
WaitTradePeriodAck:
    jsr.w WaitTradeFrame
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
WaitTradePeriodAckLoop0D:
    jsr.w NextC4Task
    beq WaitTradePeriodAck
    jsr (TradePeriodButtons-10,x)
    bra WaitTradePeriodAckLoop0D
WaitTradePeriodAckEnd:
.ENDS

; Transfer the updated period into both text regions, unwind dispatch
; and wait for each command to leave the mailbox.
.BANK 4 SLOT 0
.ORG $C540
.SECTION "AcknowledgeTradePeriod" FORCE
AcknowledgeTradePeriod:
    rep #$30
    lda.w #$00FE
    ldx.w #$2300
    ldy.w #$2301
    mvn $7E,$7E
    lda.w #$0200
    sta.b tradeTextX
    ldx.w #PrintTradePeriodNumberSlot
    jsr.w RightAlignTradeText
    lda.w #$4000
    sta.b tradePlaneDest
    lda.w #$0300
    sta.b tradePlaneOffset
    lda.w #$0400
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    lda.w #$0000
    sta.b tradePlaneDest
    lda.w #$0300
    sta.b tradePlaneOffset
    lda.w #$0400
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    sep #$30
    pla
    pla
    lda.b #$10
    ldx.b #$00
    jsr.w SendTradeCommand
    jsr.w WaitTradeCommand
    lda.b #$81
    ldx.b #$00
    ldy.b #$FF
    jsr.w SendTradeCommand
    jsr.w WaitTradeCommand
    rts
AcknowledgeTradePeriodEnd:
.ENDS

; Two packed bytes and period suffix.
.BANK 4 SLOT 0
.ORG $C5A4
.SECTION "PrintTradePeriodNumber" FORCE
PrintTradePeriodNumber:
    lda.w wTradePeriod
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    lda.w #$0002
    ldx.w #$0A00
    jsr.w DrawTradeAmount
    lda.w #$0036
    jsr.w DrawTradeCaption
    rts
PrintTradePeriodNumberEnd:
.ENDS

; Draw the updated values, using ten placeholders for the active
; session and signed income when inactive.
.BANK 4 SLOT 0
.ORG $C5BE
.SECTION "DrawPeriodSummary" FORCE
DrawPeriodSummary:
    lda.w #$0FFE
    ldx.w #$2800
    ldy.w #$2801
    mvn $7E,$7E
    lda.w #$002D
    ldx.w #$0031
    jsr.w DrawTradeLabelRange
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.w #$047F
    sta.b tradeTextX
    stz.b tradeTextY
    ldx.w #DrawPeriodAreaSlot
    jsr.w RightAlignTradeText
    lda.w #$0480
    sta.b tradeTextX
    lda.w #$0129
    jsr.w DrawTradeCaption
    lda.w wTradeRank
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$0037
    jsr.w DrawTradeCaption
    lda.w #$0600
    sta.b tradeTextX
    lda.w wTradeNetValue
    sta.b marketWork
    lda.w $CDD4
    sta.b marketWorkMid
    lda.w $CDD6
    sta.b marketWorkHigh
    ldx.w #$3DB5
    jsr.w RightAlignTradeText
    lda.w #$0780
    sta.b tradeTextX
    lda.w wTradeCash
    sta.b marketWork
    lda.w wTradeCashMiddle
    sta.b marketWorkMid
    lda.w wTradeCashHigh
    sta.b marketWorkHigh
    ldx.w #$3DB5
    jsr.w RightAlignTradeText
    lda.w #$07C5
    sta.b tradeTextX
    lda.w wTradeParticipants
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$003A
    jsr.w DrawTradeCaption
    lda.w #$0900
    sta.b tradeTextX
    lda.w wTradeParticipantFunds
    ldx.w $CDF6
    ldy.w $CDF8
    jsr.w FormatTradeAmount
    ldx.w #$3D8C
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0A80
    sta.b tradeTextX
    lda.w wTradeActive
    and.w #$00FF
    beq DrawPeriodSummaryAtBF
    ldx.w #HideTradeIncomeSlot
    bra DrawPeriodSummaryAtD1
DrawPeriodSummaryAtBF:
    lda.w wTradeHeldValue
    sta.b marketWork
    lda.w wTradeHeldValueMid
    sta.b marketWorkMid
    lda.w wTradeHeldValueHigh
    sta.b marketWorkHigh
    ldx.w #$3DB5
DrawPeriodSummaryAtD1:
    jsr.w RightAlignTradeText
    jsr.w DrawPeriodAreaCount
    lda.w #$0B80
    sta.b tradeTextX
    lda.w #$012D
    jsr.w DrawTradeCaption
    lda.w wTradeOwnedCount
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$0C00
    sta.b tradeTextX
    jsr.w DrawPeriodPlayer
    rts
DrawPeriodSummaryEnd:
.ENDS

; Repeat caption 38 ten times.
.BANK 4 SLOT 0
.ORG $C6B8
.SECTION "HideTradeIncome" FORCE
HideTradeIncome:
    lda.w #$000A
HideTradeIncomeLoop03:
    pha
    lda.w #$0038
    jsr.w DrawTradeCaption
    pla
    dec a
    bne HideTradeIncomeLoop03
    rts
HideTradeIncomeEnd:
.ENDS

; Append the current title to the player name.
.BANK 4 SLOT 0
.ORG $C6C7
.SECTION "DrawPeriodPlayer" FORCE
DrawPeriodPlayer:
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    clc
    lda.w wTradeTitle
    and.w #$000F
    adc.w #$00AD
    jsr.w DrawTradeCaption
    rts
DrawPeriodPlayerEnd:
.ENDS

; Resolve the saved home name.
.BANK 4 SLOT 0
.ORG $C6E0
.SECTION "DrawPeriodArea" FORCE
DrawPeriodArea:
    lda.w #$0128
    jsr.w DrawTradeCaption
    lda.w wTradeHome
    and.w #$001F
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l romTradeAreas+$4,x
    and.w #$00FF
    jsr.w DrawTradeName10
    rts
DrawPeriodAreaEnd:
.ENDS

; Pad single-digit area counts before the suffix.
.BANK 4 SLOT 0
.ORG $C6FD
.SECTION "DrawPeriodAreaCount" FORCE
DrawPeriodAreaCount:
    lda.w #$012B
    jsr.w DrawTradeCaption
    lda.w wTradeAreaCount
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w wTradeAreaCount
    and.w #$00FF
    cmp.w #$000A
    bcs DrawPeriodAreaCountAt24
    lda.w #$0035
    jsr.w DrawTradeCaption
DrawPeriodAreaCountAt24:
    lda.w #$012C
    jsr.w DrawTradeCaption
    rts
DrawPeriodAreaCountEnd:
.ENDS
