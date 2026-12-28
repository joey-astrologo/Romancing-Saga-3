; Clear the 1024-byte summary strip.
.BANK 4 SLOT 0
.ORG $C278
.SECTION "ClearTradeSummary" FORCE
ClearTradeSummary:
    lda.w #$03FF
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    rts
ClearTradeSummaryEnd:
.ENDS

; Select one of three printers. Middle tab has no labels here.
.BANK 4 SLOT 0
.ORG $C285
.SECTION "ShowTradeTabLabels" FORCE
ShowTradeTabLabels:
    rep #$30
    jsr.w ClearTradeSummary
    lda.b tradeTab
    and.w #$00FF
    asl a
    tax
    jsr (TradeTabLabels,x)
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
ShowTradeTabLabelsEnd:
.ENDS

; Labels 13 through 18.
.BANK 4 SLOT 0
.ORG $C2AB
.SECTION "DrawFirstTradeTab" FORCE
DrawFirstTradeTab:
    lda.w #$0013
    ldx.w #$0019
    jsr.w DrawTradeLabelRange
    rts
DrawFirstTradeTabEnd:
.ENDS

; Labels 19 through 1C.
.BANK 4 SLOT 0
.ORG $C2B5
.SECTION "DrawLastTradeTab" FORCE
DrawLastTradeTab:
    lda.w #$0019
    ldx.w #$001D
    jsr.w DrawTradeLabelRange
    rts
DrawLastTradeTabEnd:
.ENDS

; Print player, caption 125 and the six category labels.
.BANK 4 SLOT 0
.ORG $C2BF
.SECTION "DrawTradeSummaryTitle" FORCE
DrawTradeSummaryTitle:
    jsr.w ClearTradeSummary
    stz.b tradeTextX
    lda.w #$0010
    sta.b tradeTextY
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    lda.w #$0125
    jsr.w DrawTradeCaption
    lda.w #$000D
    ldx.w #$0013
    jsr.w DrawTradeLabelRange
    rts
DrawTradeSummaryTitleEnd:
.ENDS

; Print home area, rank, net value, cash, participation, funds, held income,
; area count, firm count and player title.
.BANK 4 SLOT 0
.ORG $C2E2
.SECTION "DrawTradeSummary" FORCE
DrawTradeSummary:
    jsr.w DrawTradeSummaryTitle
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.w #$047F
    sta.b tradeTextX
    stz.b tradeTextY
    ldx.w #DrawTradeSummaryAreaSlot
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
    lda.w #$0202
    sta.b tradeTextStyle
    lda.w #$0A80
    sta.b tradeTextX
    lda.w wTradeHeldValue
    sta.b marketWork
    lda.w wTradeHeldValueMid
    sta.b marketWorkMid
    lda.w wTradeHeldValueHigh
    sta.b marketWorkHigh
    ldx.w #$3DB5
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0002
    sta.b tradeTextStyle
    jsr.w DrawTradeSummaryCount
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
    jsr.w DrawTradeSummaryPlayer
    rts
DrawTradeSummaryEnd:
.ENDS

; Player name and title suffix.
.BANK 4 SLOT 0
.ORG $C3C5
.SECTION "DrawTradeSummaryPlayer" FORCE
DrawTradeSummaryPlayer:
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    clc
    lda.w wTradeTitle
    and.w #$000F
    adc.w #$00AD
    jsr.w DrawTradeCaption
    rts
DrawTradeSummaryPlayerEnd:
.ENDS

; Area prefix and ten-byte name selected by FA95.
.BANK 4 SLOT 0
.ORG $C3DE
.SECTION "DrawTradeSummaryArea" FORCE
DrawTradeSummaryArea:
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
    jsr.w DrawTradeName10
    rts
DrawTradeSummaryAreaEnd:
.ENDS

; Include caption 35 for counts below ten.
.BANK 4 SLOT 0
.ORG $C3F8
.SECTION "DrawTradeSummaryCount" FORCE
DrawTradeSummaryCount:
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
    bcs DrawTradeSummaryCountAt24
    lda.w #$0035
    jsr.w DrawTradeCaption
DrawTradeSummaryCountAt24:
    lda.w #$012C
    jsr.w DrawTradeCaption
    rts
DrawTradeSummaryCountEnd:
.ENDS
