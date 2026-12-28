; Install the cash template, mask horizontal inputs and select column one.
.BANK 4 SLOT 0
.ORG $59CF
.SECTION "InitCashGrid" FORCE
InitCashGrid:
    rep #$30
    lda.w #$013F
    ldx.w #$7E40
    ldy.w #$A873
    mvn $7E,$7E
    sep #$30
    lda.b #$03
    sta.b gridMask
    lda.w wTradeMultipleCapacity
    sta.b gridCapacity
    stz.b gridAfter
    lda.b #$01
    sta.b gridColumn
    stz.b gridRow
    rts
InitCashGridEnd:
.ENDS

; Draw the funds header and enable uploads for 0800..17FF.
.BANK 4 SLOT 0
.ORG $59F1
.SECTION "OpenCashGrid" FORCE
OpenCashGrid:
    jsr.w ShowCashLimit
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    sta.b gridUpload
    wai
    rts
OpenCashGridEnd:
.ENDS

; Advance three cells per entry. Blank each 512-byte strip and display
; the amount or the all-funds label, right aligned.
.BANK 4 SLOT 0
.ORG $5A0A
.SECTION "DrawCashGrid" FORCE
DrawCashGrid:
    ldx.b gridCell
    lda.l TradeCashCells+4,x
    sta.b tradePlaneOffset
    lda.l TradeCashCells+5,x
    sta.b $D1
    stz.b tradeUpdate
DrawCashGridLoop10:
    phy
    ldx.b gridCell
    rep #$30
    lda.b tradePlaneOffset
    sta.b gridFirstPlane
    lda.l TradeCashCells,x
    sta.b tradeTextX
    lda.l TradeCashCells+2,x
    sta.b tradeTextY
    lda.l TradeCashCells+4,x
    sta.b gridLastPlane
    tax
    ldy.w #$0200
DrawCashGridLoop2F:
    stz.w wTradePixels,x
    inx
    inx
    dey
    dey
    bne DrawCashGridLoop2F
    lda.b gridAfter
    and.w #$00FF
    tay
    lda.w wTradeBidMultiples,y
    and.w #$00FF
    beq DrawCashGridAt61
    pha
    jsr.w PriceCashChoice
    pla
    ldx.w #PrintAllCashSlot
    bit.w #$0080
    bne DrawCashGridAt56
    ldx.w #PrintCashChoiceSlot
DrawCashGridAt56:
    clc
    lda.w #$0100
    adc.b tradeTextX
    sta.b tradeTextX
    jsr.w RightAlignTradeText
DrawCashGridAt61:
    sep #$20
    clc
    lda.b #$18
    adc.b gridCell
    cmp.b #$60
    bcc DrawCashGridAt6E
    lda.b #$00
DrawCashGridAt6E:
    sta.b gridCell
    inc.b gridAfter
    inc.b gridAfter
    inc.b gridAfter
    rep #$20
    lda.b gridFirstPlane
    sta.b tradePlaneOffset
    clc
    lda.w #$0200
    adc.b gridLastPlane
    sta.b tradePlaneLimit
    sep #$30
    ply
    dey
    dey
    dey
    beq DrawCashGridAt8F
    brl DrawCashGridLoop10
DrawCashGridAt8F:
    lda.b gridUpload
    sta.b tradeUpdate
    rts
DrawCashGridEnd:
.ENDS

; Save all four words across the packed digit renderer.
.BANK 4 SLOT 0
.ORG $5AA0
.SECTION "PrintCashChoice" FORCE
PrintCashChoice:
    lda.b marketWork
    pha
    lda.b marketWorkMid
    pha
    lda.b marketWorkHigh
    pha
    lda.b marketWorkTop
    pha
    lda.w #$0008
    ldx.w #$0A00
    jsr.w DrawTradeAmount
    pla
    sta.b marketWorkTop
    pla
    sta.b marketWorkHigh
    pla
    sta.b marketWorkMid
    pla
    sta.b marketWork
    rts
PrintCashChoiceEnd:
.ENDS

; Print caption 42.
.BANK 4 SLOT 0
.ORG $5AC4
.SECTION "PrintAllCash" FORCE
PrintAllCash:
    lda.w #$0042
    jsr.w DrawTradeCaption
    rts
PrintAllCashEnd:
.ENDS

; Multiply the unit by repeated packed addition, or copy the limit for FF.
.BANK 4 SLOT 0
.ORG $5ACB
.SECTION "PriceCashChoice" FORCE
PriceCashChoice:
    bit.w #$0080
    bne PriceCashChoiceAt34
    stz.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    and.w #$00FF
    sed
    tax
PriceCashChoiceLoop12:
    clc
    lda.w wTradeBidUnit
    adc.b marketWork
    sta.b marketWork
    lda.w wTradeBidUnitMid
    adc.b marketWorkMid
    sta.b marketWorkMid
    lda.w wTradeBidUnitHigh
    adc.b marketWorkHigh
    sta.b marketWorkHigh
    lda.w wTradeBidUnitTop
    adc.b marketWorkTop
    sta.b marketWorkTop
    dex
    bne PriceCashChoiceLoop12
    cld
    rts
PriceCashChoiceAt34:
    lda.w wTradeBidLimit
    sta.b marketWork
    lda.w wTradeBidLimitMid
    sta.b marketWorkMid
    lda.w wTradeBidLimitHigh
    sta.b marketWorkHigh
    lda.w wTradeBidLimitTop
    sta.b marketWorkTop
    rts
PriceCashChoiceEnd:
.ENDS

; Only redisplay if enabled.
.BANK 4 SLOT 0
.ORG $5B14
.SECTION "UpdateCashGrid" FORCE
UpdateCashGrid:
    lda.b gridUpload
    bne ShowCashLimit
    rts
UpdateCashGridEnd:
.ENDS

; Resolve selection as end minus nine plus row times three and column.
; Wait for pending transfer, then draw caption 41 with the available amount.
.BANK 4 SLOT 0
.ORG $5B19
.SECTION "ShowCashLimit" FORCE
ShowCashLimit:
    lda.b tradeUpdate
    bne ShowCashLimit
    lda.b #$01
    sta.b glyphFirst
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
    ldx.w #$0400
ShowCashLimitLoop1C:
    dex
    dex
    stz.w $3400,x
    bne ShowCashLimitLoop1C
    ldx.w #$0002
    stx.b tradeGlyphLayout
    lda.w #$0078
    sta.b tradeTextX
    lda.w #$0050
    sta.b tradeTextY
    lda.w #$0041
    jsr.w DrawTradeCaption
    lda.w #$01AE
    sta.b tradeTextX
    ldx.w #DrawCashLimitSlot
    jsr.w RightAlignTradeText
    ldx.w #$0000
    stx.b tradeGlyphLayout
    lda.w #$1400
    sta.b tradePlaneOffset
    lda.w #$1800
    sta.b tradePlaneLimit
    sep #$30
    lda.b gridUpload
    sta.b tradeUpdate
    jsr.w TradeCue1810
    rts
ShowCashLimitEnd:
.ENDS

; Render the eight-byte amount followed by the unit caption.
.BANK 4 SLOT 0
.ORG $5B77
.SECTION "DrawCashLimit" FORCE
DrawCashLimit:
    lda.w #$0008
    ldx.w #$AABA
    jsr.w DrawTradeAmount
    lda.w #$0000
    jsr.w DrawTradeCaption
    rts
DrawCashLimitEnd:
.ENDS

; Reject zero.
.BANK 4 SLOT 0
.ORG $5B87
.SECTION "CommitCashChoice" FORCE
CommitCashChoice:
    rep #$30
    lda.b gridIndex
    and.w #$00FF
    tay
    lda.w wTradeBidMultiples,y
    and.w #$00FF
    bne PayTradeCash
    sep #$30
    rts
CommitCashChoiceEnd:
.ENDS

; Divide the chosen packed value by ten with a four-bit shift
; and force the last bit. Deduct from the available limit and queue the offer.
.BANK 4 SLOT 0
.ORG $5B9A
.SECTION "PayTradeCash" FORCE
PayTradeCash:
    jsr.w PriceCashChoice
    lda.b marketWork
    sta.w wTradeOfferTwo
    sta.w wTradeStepTwo
    lda.b marketWorkMid
    sta.w wTradeOfferTwoMid
    sta.w wTradeStepTwoMid
    lda.b marketWorkHigh
    sta.w wTradeOfferTwoHigh
    sta.w wTradeStepTwoHigh
    lda.b marketWorkTop
    sta.w wTradeOfferTwoTop
    sta.w wTradeStepTwoTop
    ldx.w #$0004
PayTradeCashLoop26:
    lsr.w wTradeStepTwoTop
    ror.w wTradeStepTwoHigh
    ror.w wTradeStepTwoMid
    ror.w wTradeStepTwo
    dex
    bne PayTradeCashLoop26
    lda.w #$000A
    sta.w wTradeStepCount
    sed
    sec
    lda.w wTradeBidLimit
    sbc.w wTradeOfferTwo
    sta.w wTradeBidLimit
    lda.w wTradeBidLimitMid
    sbc.w wTradeOfferTwoMid
    sta.w wTradeBidLimitMid
    lda.w wTradeBidLimitHigh
    sbc.w wTradeOfferTwoHigh
    sta.w wTradeBidLimitHigh
    lda.w wTradeBidLimitTop
    sbc.w wTradeOfferTwoTop
    sta.w wTradeBidLimitTop
    cld
    lda.w #$083C
    jsr.w EnqueueTradeNotice
    sep #$30
    lda.b #$01
    tsb.w wTradeStepTwo
    lda.b #$FF
    sta.b tradeDone
    rts
PayTradeCashEnd:
.ENDS

; Restore byte mode without retaining the cursor.
.BANK 4 SLOT 0
.ORG $5C0E
.SECTION "LeaveCashGrid" FORCE
LeaveCashGrid:
    rep #$30
    sep #$30
    rts
LeaveCashGridEnd:
.ENDS
