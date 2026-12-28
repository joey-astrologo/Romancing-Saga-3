; Show three markers independently for participant, qualification
; including rule 8, and shared membership.
.BANK 4 SLOT 0
.ORG $9A17
.SECTION "MarkTradeTarget" FORCE
MarkTradeTarget:
    lda.w #$0054
    tsb.w $1A01
    lda.w wTradeRival
    and.w #$007F
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    lda.l $EF290B,x
    jsr.w EvaluateTradeCondition
    beq MarkTradeTargetAt22
    lda.w #$0040
    trb.w $1A01
MarkTradeTargetAt22:
    plx
    lda.l $EF290C,x
    jsr.w EvaluateTradeCondition
    beq MarkTradeTargetAt3A
    lda.w #$0008
    jsr.w EvaluateTradeCondition
    beq MarkTradeTargetAt3A
    lda.w #$0010
    trb.w $1A01
MarkTradeTargetAt3A:
    lda.w wTradeFirm
    jsr.w CountSharedTradeGroups
    lda.b marketWork
    beq MarkTradeTargetAt4A
    lda.w #$0004
    trb.w $1A01
MarkTradeTargetAt4A:
    rts
MarkTradeTargetEnd:
.ENDS

; Rebuild the local list. Empty selections display caption 124 before
; unwinding through A7E8.
.BANK 4 SLOT 0
.ORG $9A62
.SECTION "OpenLocalMarket" FORCE
OpenLocalMarket:
    jsr.w ListLocalFirms
    lda.w wTradeLocalCount
    bne LoadTradeTargetList
    jsr.w WaitTradePlane
    rep #$30
    lda.w #$0200
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$0124
    jsr.w DrawTradeCaption
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$3C
    jsr.w WaitTradeFrames
    jsr.w LeaveTargetMenu
OpenLocalMarketEnd:
.ENDS

; Load the market panel, round count to triples with minimum nine,
; prepare the first page and start scroll updates.
.BANK 4 SLOT 0
.ORG $9A94
.SECTION "LoadTradeTargetList" FORCE
LoadTradeTargetList:
    lda.b #$10
    tsb.w wTradeOamHigh
    wai
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    rep #$30
    lda.w #$7EED
    ldx.w #$506F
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
    rep #$31
    lda.w #$A6EA
    sta.w $1818
    sta.w $181C
    lda.w #$68F0
    sta.w $1820
    lda.w #$88F0
    sta.w $1824
    lda.w wTradeLocalCount
    and.w #$00FF
    adc.w #$0002
    sta.l WRDIVL
    sep #$30
    lda.b #$03
    sta.l WRDIVB
    stz.b ledgerAfter
    stz.b ledgerRow
    stz.b ledgerRing
    stz.b tradeTextY
    stz.b $C2
    lda.l $004214
    asl a
    adc.l $004214
    cmp.b #$09
    bcs LoadTradeTargetListAt7C
    lda.b #$09
LoadTradeTargetListAt7C:
    sta.b ledgerCapacity
    stz.b tradeScrollStep
    jsr.w WaitTradeTransfer
    jsr.w DrawTradeMarketHeader
    lda.b #$00
    sta.b tradeGlyphLayout
    jsr.w WaitTradeTransfer
    lda.b #$56
    sta.w $1A01
    jsr.w NextTargetPage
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
    sep #$30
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
    jsr.w WaitTradePlane
    lda.b #$01
    sta.b $9D
    lda.b #$04
    tsb.b tradeHdma
    lda.b #$60
    tsb.b c4PendingTasks
    wai
    lda.b #$42
    sta.l BG12NBA
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$58
    sta.w wTradePanelLines
    lda.b #$10
    trb.w wTradeOamHigh
LoadTradeTargetListEnd:
.ENDS

; Update arrows and dispatch keys.
.BANK 4 SLOT 0
.ORG $9B88
.SECTION "TickLocalMarket" FORCE
TickLocalMarket:
    jsr.w WaitTradeFrame
    jsr.w TradeTargetArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickLocalMarketLoop10:
    jsr.w NextC4Task
    beq TickLocalMarket
    jsr (TradeTargetButtons-10,x)
    bra TickLocalMarketLoop10
TickLocalMarketEnd:
.ENDS

; Test capacity against the list end and the preceding page.
.BANK 4 SLOT 0
.ORG $9BBA
.SECTION "TradeTargetArrows" FORCE
TradeTargetArrows:
    lda.b #$00
    ldx.b ledgerCapacity
    dex
    cpx.b ledgerAfter
    rol a
    rol a
    ldx.b ledgerAfter
    cpx.b #$0C
    rol a
    sta.b $A3
    and.w $1A02
    sta.w $1A02
    lda.b $A3
    eor.b #$55
    tsb.w $1A02
    rts
TradeTargetArrowsEnd:
.ENDS

; Reject negative or insufficient cash unless the packed bid unit is zero.
.BANK 4 SLOT 0
.ORG $9BD8
.SECTION "CheckAcquisitionCash" FORCE
CheckAcquisitionCash:
    stz.b tradeRepeatTimer
    stz.b $A3
    lda.b #$55
    sta.w $1A02
    rep #$30
    stz.b c4Tasks
    lda.w wTradeCashHigh
    bmi CheckAcquisitionCashAt2D
    ldx.w #$0B0C
    ldy.w #$0004
    jsr.w ParseTradeAmount
    sec
    lda.w wTradeCash
    sbc.b marketWork
    lda.w wTradeCashMiddle
    sbc.b marketWorkMid
    lda.w wTradeCashHigh
    sbc.b marketWorkHigh
    bcs ShowAcquisitionTerms
CheckAcquisitionCashAt2D:
    rep #$30
    lda.w wTradeBidUnit
    ora.w wTradeBidUnitMid
    ora.w wTradeBidUnitHigh
    ora.w wTradeBidUnitTop
    beq ShowAcquisitionTerms
    jsr.w TradeCue1801
    stz.b c4Tasks
    sep #$30
    rts
CheckAcquisitionCashEnd:
.ENDS

; If the rival qualifies for participation show a warning before replacing
; the grid with the comparison panel.
.BANK 4 SLOT 0
.ORG $9C1D
.SECTION "ShowAcquisitionTerms" FORCE
ShowAcquisitionTerms:
    sep #$30
    jsr.w TradeCue1810
    jsr.w WaitTradePlane
    rep #$30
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
    beq ShowAcquisitionTermsAt52
    lda.w #$01FE
    ldx.w #$3100
    ldy.w #$3101
    mvn $7E,$7E
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0880
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$013D
    jsr.w DrawTradeCaption
    lda.w #$1100
    sta.b tradePlaneOffset
    lda.w #$1300
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    lda.w #$003C
    jsr.w WaitTradeFrames
ShowAcquisitionTermsAt52:
    sep #$30
    lda.b #$20
    trb.b c4PendingTasks
    lda.b #$69
    sta.w wTradeOamHigh
    lda.b tradeScrollY
    sta.b marketSavedScroll
    rep #$30
    lda.w #$0DFE
    ldx.w #$3100
    ldy.w #$3101
    mvn $7E,$7E
    lda.w #$1300
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    lda.w #$7EED
    ldx.w #$52B6
    ldy.w #$6400
    jsr.w UnpackSharedStream
    lda.w #$6400
    sta.b tradeSource
    lda.w #$3600
    sta.b tradeDestination
    lda.w #$0400
    sta.b tradeLength
    sep #$30
    jsr.w WaitTradePlane
    lda.b tradeScrollY
    eor.b #$FF
    inc a
    sta.b tradeScrollStep
    rep #$30
    jsr.w DrawRivalTerms
    lda.w #$1100
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$03
    sta.b tradeTransfer
    jsr.w WaitTradePlane
    sec
    lda.b ledgerAfter
    sbc.b #$09
    sta.b ledgerAfter
    rep #$30
    lda.w wTradeFirm
    jsr.w TradeOwnerAttribute
    pha
    ldy.w #$000E
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4100
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    lda.w #$0080
    tsb.b c4PendingTasks
    jsr.w WaitTradeTransfer
    lda.w wTradeOamHigh
    and.w #$FC00
    ora.w #$02A9
    sta.w wTradeOamHigh
ShowAcquisitionTermsEnd:
.ENDS

; A accepts when tile palette bits are set. B cancels. Left or right
; inverts palette bits across six words, then resubmits the strip.
.BANK 4 SLOT 0
.ORG $9D26
.SECTION "ConfirmAcquisition" FORCE
ConfirmAcquisition:
    lda.w #$8380
    jsr.w WaitTradeButtons
    bit.w #$0080
    beq ConfirmAcquisitionAt16
    lda.w wTradeConfirmTiles
    and.w #$1C00
    beq CancelAcquisition
    brl FundAcquisition
ConfirmAcquisitionAt16:
    bit.w #$8000
    bne CancelAcquisition
    jsr.w TradeCue1810
    ldx.w #$0006
    ldy.w #$000C
ConfirmAcquisitionLoop24:
    dey
    dey
    lda.w wTradeConfirmTiles,y
    eor.w #$0C00
    sta.w wTradeConfirmTiles,y
    dex
    bne ConfirmAcquisitionLoop24
    lda.w #$64E0
    sta.b tradeSource
    lda.w #$3670
    sta.b tradeDestination
    lda.w #$000C
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    jsr.w WaitTradeTransfer
    bra ConfirmAcquisition
ConfirmAcquisitionEnd:
.ENDS

; Recreate the firm grid, pointer and selection preview using saved scroll.
.BANK 4 SLOT 0
.ORG $9D71
.SECTION "CancelAcquisition" FORCE
CancelAcquisition:
    jsr.w TradeCue1802
    sep #$30
    stz.b tradeRepeatTimer
    stz.b tradeUpdate
    stz.b tradeTransfer
    lda.b #$69
    sta.w wTradeOamHigh
    rep #$30
    stz.w $6580
    lda.w #$00FE
    ldx.w #$6580
    ldy.w #$6581
    mvn $7E,$7E
    lda.w #$6400
    sta.b tradeSource
    lda.w #$3600
    sta.b tradeDestination
    lda.w #$0400
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    lda.w #$0DFE
    ldx.w #$3100
    ldy.w #$3101
    mvn $7E,$7E
    lda.w #$1300
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    jsr.w WaitTradeTransfer
    lda.w #$0001
    tsb.b tradeUpdate
    lda.w #$7EED
    ldx.w #$506F
    ldy.w #$6400
    jsr.w UnpackSharedStream
    sep #$30
    jsr.w WaitTradePlane
    lda.b marketSavedScroll
    sta.b tradeScrollY
    lda.b #$00
    sta.b tradeGlyphLayout
    jsr.w NextTargetPage
    stz.b tradeUpdate
    rep #$30
    jsr.w DrawTradeMarketHint
    lda.w #$1100
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$6400
    sta.b tradeSource
    lda.w #$3600
    sta.b tradeDestination
    lda.w #$0400
    sta.b tradeLength
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b #$03
    sta.b tradeTransfer
    jsr.w WaitTradeTransfer
    lda.b #$20
    tsb.b c4PendingTasks
    lda.b #$68
    sta.w wTradeOamHigh
    rts
CancelAcquisitionEnd:
.ENDS
