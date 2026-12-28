; Restore firm list position and copy the shared template.
.BANK 4 SLOT 0
.ORG $5C13
.SECTION "InitFirmGrid" FORCE
InitFirmGrid:
    rep #$30
    lda.w #$013F
    ldx.w #$7BC0
    ldy.w #$A873
    mvn $7E,$7E
    lda.w wTradeFirmCapacity
    sta.b gridCapacity
    lda.w wTradeFirmPosition
    sta.b gridColumn
    sep #$30
    stz.b gridMask
    rts
InitFirmGridEnd:
.ENDS

; Show the first estimate and schedule the full list.
.BANK 4 SLOT 0
.ORG $5C30
.SECTION "OpenFirmGrid" FORCE
OpenFirmGrid:
    jsr.w PreviewFirmBid
    rep #$30
    ldx.w #$0100
OpenFirmGridLoop08:
    dex
    dex
    stz.w $3A00,x
    bne OpenFirmGridLoop08
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1C00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    sta.b gridUpload
    rts
OpenFirmGridEnd:
.ENDS

; Clear each cell, color by the firm flag and draw its fixed name.
.BANK 4 SLOT 0
.ORG $5C52
.SECTION "DrawFirmGrid" FORCE
DrawFirmGrid:
    ldx.b gridCell
    lda.l TradeFirmCells+4,x
    sta.b tradePlaneOffset
    lda.l TradeFirmCells+5,x
    sta.b $D1
    stz.b tradeUpdate
DrawFirmGridLoop10:
    phy
    ldx.b gridCell
    rep #$30
    lda.b tradePlaneOffset
    sta.b gridFirstPlane
    lda.l TradeFirmCells,x
    sta.b tradeTextX
    lda.l TradeFirmCells+2,x
    sta.b tradeTextY
    lda.l TradeFirmCells+4,x
    sta.b gridLastPlane
    tax
    ldy.w #$0100
DrawFirmGridLoop2F:
    stz.w wTradePixels,x
    inx
    inx
    dey
    dey
    bne DrawFirmGridLoop2F
    lda.b gridCell
    and.w #$00FF
    tax
    lda.l TradeFirmCells+6,x
    tax
    lda.b gridAfter
    and.w #$00FF
    tay
    lda.w wTradeOwnedIDs,y
    and.w #$00FF
    tay
    sep #$20
    phy
    lda.w wTradeFirmFlags,y
    jsr.w ColorTradeCell
    lda.b #$01
    sta.b glyphFirst
    ply
    tya
    jsr.w DrawTradeFirmName
    clc
    lda.b #$08
    adc.b gridCell
    cmp.b #$60
    bcc DrawFirmGridAt6D
    lda.b #$00
DrawFirmGridAt6D:
    sta.b gridCell
    inc.b gridAfter
    rep #$20
    lda.b gridFirstPlane
    sta.b tradePlaneOffset
    clc
    lda.w #$0100
    adc.b gridLastPlane
    sta.b tradePlaneLimit
    sep #$30
    ply
    dey
    beq DrawFirmGridAt88
    brl DrawFirmGridLoop10
DrawFirmGridAt88:
    lda.b gridUpload
    sta.b tradeUpdate
    rts
DrawFirmGridEnd:
.ENDS

; Refresh only if enabled.
.BANK 4 SLOT 0
.ORG $5CDF
.SECTION "UpdateFirmGrid" FORCE
UpdateFirmGrid:
    lda.b gridUpload
    bne PreviewFirmBid
    rts
UpdateFirmGridEnd:
.ENDS

; Mark one firm, price with bit 10, draw estimate and clear the mask.
.BANK 4 SLOT 0
.ORG $5CE4
.SECTION "PreviewFirmBid" FORCE
PreviewFirmBid:
    lda.b tradeUpdate
    bne PreviewFirmBid
    lda.b gridRow
    asl a
    adc.b gridRow
    adc.b gridColumn
    clc
    adc.b gridAfter
    clc
    adc.b #$F7
    sta.b gridIndex
    rep #$30
    and.w #$00FF
    tay
    lda.w wTradeOwnedIDs,y
    and.w #$00FF
    tay
    lda.w wTradeSupportMask,y
    ora.w #$0020
    sta.w wTradeSupportMask,y
    tya
    ora.w #$0400
    jsr.w EstimateSupportAmount
    jsr.w ShowTradeEstimate
    lda.w #$1B00
    sta.b tradePlaneOffset
    lda.w #$1C00
    sta.b tradePlaneLimit
    sep #$30
    lda.b gridUpload
    sta.b tradeUpdate
    jsr.w TradeCue1810
    jsr.w ClearTradeSupport
    rts
PreviewFirmBidEnd:
.ENDS

; Reject the high flag. Position loss markers and check for a new group.
; For an unlock with risk below 128 skip the loss roll.
.BANK 4 SLOT 0
.ORG $5D2E
.SECTION "CommitFirmBid" FORCE
CommitFirmBid:
    rep #$30
    lda.b gridIndex
    and.w #$00FF
    tay
    lda.w wTradeOwnedIDs,y
    and.w #$00FF
    tay
    lda.w wTradeFirmFlags,y
    and.w #$0080
    beq CommitFirmBidAt1A
    sep #$30
    rts
CommitFirmBidAt1A:
    stz.w wTradeLossMask
    clc
    lda.b tradeSpriteX
    and.w #$00FF
    adc.w #$0008
    sta.b $8C
    lda.b tradeSpriteY
    and.w #$00FF
    xba
    ora.b $8C
    sta.w $1840
    clc
    adc.w #$0010
    sta.w $1844
    lda.w wTradeSupportMask,y
    ora.w #$0020
    sta.w wTradeSupportMask,y
    tya
    jsr.w TryTradeGroupUnlock
    lda.b $08
    bmi PriceSingleFirm
    pha
    sep #$30
    sta.w wTradeTacticTwo
    rep #$30
    lda.w #$103C
    jsr.w EnqueueTradeNotice
    pla
    pha
    ldy.w #$FFFF
    jsr.w SelectTradeSupport
    jsr.w EstimateSupportRisk
    cmp.w #$0080
    pla
    bcc CommitFirmBidAt79
    lda.b gridIndex
    and.w #$00FF
    tay
    lda.w wTradeOwnedIDs,y
    and.w #$00FF
    ora.w #$0400
CommitFirmBidAt79:
    jsr.w CommitSupportAmount
    jsr.w ClearTradeSupport
CommitFirmBidEnd:
.ENDS

; Reapply the selected mark after clearing the group.
.BANK 4 SLOT 0
.ORG $5DAD
.SECTION "RestoreFirmMark" FORCE
RestoreFirmMark:
    ldy.b gridIndex
    lda.w wTradeOwnedIDs,y
    tay
    lda.w wTradeSupportMask,y
    ora.b #$20
    sta.w wTradeSupportMask,y
    rts
RestoreFirmMarkEnd:
.ENDS

; Return to the original firm and request the individual valuation path.
.BANK 4 SLOT 0
.ORG $5DBC
.SECTION "PriceSingleFirm" FORCE
PriceSingleFirm:
    lda.b gridIndex
    and.w #$00FF
    tay
    lda.w wTradeOwnedIDs,y
    and.w #$00FF
    ora.w #$0400
PriceSingleFirmEnd:
.ENDS

; Resolve the marked firms and add packed proceeds to both balances.
.BANK 4 SLOT 0
.ORG $5DCB
.SECTION "ApplySupportLosses" FORCE
ApplySupportLosses:
    pha
    jsr.w ResolveTradeSupport
    sed
    clc
    lda.b tradeValue
    sta.w wTradeCounter
    adc.w wTradeBidLimit
    sta.w wTradeBidLimit
    lda.b tradeValueMid
    sta.w wTradeCounterMid
    adc.w wTradeBidLimitMid
    sta.w wTradeBidLimitMid
    lda.b tradeValueHigh
    sta.w wTradeCounterHigh
    adc.w wTradeBidLimitHigh
    sta.w wTradeBidLimitHigh
    lda.b marketValueTop
    sta.w wTradeCounterTop
    adc.w wTradeBidLimitTop
    sta.w wTradeBidLimitTop
    clc
    lda.w wTradeBalance
    adc.b tradeValue
    sta.w wTradeBalance
    lda.w wTradeBalanceMid
    adc.b tradeValueMid
    sta.w wTradeBalanceMid
    lda.w wTradeBalanceHigh
    adc.b tradeValueHigh
    sta.w wTradeBalanceHigh
    lda.w wTradeBalanceTop
    adc.b marketValueTop
    sta.w wTradeBalanceTop
    cld
    pla
ApplySupportLossesEnd:
.ENDS

; Price with variation, convert to a step size and count, and enqueue
; either the amount or a pass. Return FF in the dialog result.
.BANK 4 SLOT 0
.ORG $5E20
.SECTION "CommitSupportAmount" FORCE
CommitSupportAmount:
    ora.w #$0100
    jsr.w EstimateSupportAmount
    lda.b marketWork
    sta.w wTradeOfferTwo
    lda.b marketWorkMid
    sta.w wTradeOfferTwoMid
    lda.b marketWorkHigh
    sta.w wTradeOfferTwoHigh
    lda.b marketWorkTop
    sta.w wTradeOfferTwoTop
    ldx.w #$AAAA
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w DeriveBidUnit
    lda.b $08
    sta.w wTradeStepCount
    lda.b $0A
    ldx.b $0C
    ldy.b $0E
    jsr.w FormatTradeAmount
    lda.b marketWork
    sta.w wTradeStepTwo
    lda.b marketWorkMid
    sta.w wTradeStepTwoMid
    lda.b marketWorkHigh
    sta.w wTradeStepTwoHigh
    lda.b marketWorkTop
    sta.w wTradeStepTwoTop
    lda.w wTradeOfferTwo
    ora.w wTradeOfferTwoMid
    ora.w wTradeOfferTwoHigh
    ora.w wTradeOfferTwoTop
    beq CommitSupportAmountAt64
    lda.w #$083C
    jsr.w EnqueueTradeNotice
    bra CommitSupportAmountAt6A
CommitSupportAmountAt64:
    lda.w #$0E3C
    jsr.w EnqueueTradeNotice
CommitSupportAmountAt6A:
    sep #$30
    lda.b #$FF
    sta.b tradeDone
    rts
CommitSupportAmountEnd:
.ENDS

; Retain list start and cursor for next entry.
.BANK 4 SLOT 0
.ORG $5E91
.SECTION "SaveFirmGrid" FORCE
SaveFirmGrid:
    rep #$30
    lda.b gridCapacity
    sta.w wTradeFirmCapacity
    lda.b gridColumn
    sta.w wTradeFirmPosition
    sep #$30
    rts
SaveFirmGridEnd:
.ENDS
