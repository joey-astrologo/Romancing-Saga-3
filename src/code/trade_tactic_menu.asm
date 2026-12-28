; Restore tactic position and copy template.
.BANK 4 SLOT 0
.ORG $5EA0
.SECTION "InitTacticGrid" FORCE
InitTacticGrid:
    rep #$30
    lda.w #$013F
    ldx.w #$7D00
    ldy.w #$A873
    mvn $7E,$7E
    lda.w wTradeTacticCapacity
    sta.b gridCapacity
    lda.w wTradeTacticPosition
    sta.b gridColumn
    sep #$30
    stz.b gridMask
    rts
InitTacticGridEnd:
.ENDS

; Refresh detail and upload the full list before resuming.
.BANK 4 SLOT 0
.ORG $5EBD
.SECTION "OpenTacticGrid" FORCE
OpenTacticGrid:
    jsr.w PreviewTactic
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1C00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    sta.b gridUpload
    wai
    rts
OpenTacticGridEnd:
.ENDS

; Compare price against available funds in decimal mode. Color unavailable
; choices separately. Skip caption for empty entries.
.BANK 4 SLOT 0
.ORG $5ED6
.SECTION "DrawTacticGrid" FORCE
DrawTacticGrid:
    ldx.b gridCell
    lda.l TradeFirmCells+4,x
    sta.b tradePlaneOffset
    lda.l TradeFirmCells+5,x
    sta.b $D1
    stz.b tradeUpdate
DrawTacticGridLoop10:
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
DrawTacticGridLoop2F:
    stz.w wTradePixels,x
    inx
    inx
    dey
    dey
    bne DrawTacticGridLoop2F
    lda.b gridCell
    and.w #$00FF
    tax
    lda.l TradeFirmCells+6,x
    tax
    phx
    lda.b gridAfter
    and.w #$00FF
    tay
    asl a
    pha
    lda.w wTradeTacticIDs,y
    jsr.w FormatTacticPrice
    ldx.w #$0000
    sed
    sec
    lda.w wTradeBidLimit
    sbc.b marketWork
    lda.w wTradeBidLimitMid
    sbc.b marketWorkMid
    lda.w wTradeBidLimitHigh
    sbc.b marketWorkHigh
    lda.w wTradeBidLimitTop
    sbc.b marketWorkTop
    cld
    bcs DrawTacticGridAt6F
    dex
DrawTacticGridAt6F:
    txa
    sep #$20
    ply
    plx
    jsr.w ColorTradeCell
    lda.b #$00
    xba
    lda.b gridAfter
    tay
    lda.b #$01
    sta.b glyphFirst
    lda.w wTradeTacticIDs,y
    bmi DrawTacticGridAt93
    rep #$31
    and.w #$00FF
    adc.w #$0055
    jsr.w DrawTradeCaption
    sep #$20
DrawTacticGridAt93:
    clc
    lda.b #$08
    adc.b gridCell
    cmp.b #$60
    bcc DrawTacticGridAt9E
    lda.b #$00
DrawTacticGridAt9E:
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
    beq DrawTacticGridAtB9
    brl DrawTacticGridLoop10
DrawTacticGridAtB9:
    lda.b gridUpload
    sta.b tradeUpdate
    rts
DrawTacticGridEnd:
.ENDS

; Refresh only if enabled.
.BANK 4 SLOT 0
.ORG $5F94
.SECTION "UpdateTacticGrid" FORCE
UpdateTacticGrid:
    lda.b gridUpload
    bne PreviewTactic
    rts
UpdateTacticGridEnd:
.ENDS

; Show the normalized price and, for a valid ID, caption 6B plus ID.
.BANK 4 SLOT 0
.ORG $5F99
.SECTION "PreviewTactic" FORCE
PreviewTactic:
    lda.b tradeUpdate
    bne PreviewTactic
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
    and.w #$00FF
    tay
    lda.w wTradeTacticIDs,y
    jsr.w FormatTacticPrice
    jsr.w ShowTradeEstimate
    lda.w #$1B00
    sta.b tradePlaneOffset
    lda.w #$1C00
    sta.b tradePlaneLimit
    lda.b gridUpload
    tsb.b tradeUpdate
    wai
    ldx.w #$0400
PreviewTacticLoop38:
    dex
    dex
    stz.w $3400,x
    bne PreviewTacticLoop38
    ldx.w #$0020
    stx.b tradeTextX
    ldx.w #$0050
    stx.b tradeTextY
    lda.b gridIndex
    and.w #$00FF
    tax
    lda.w wTradeTacticIDs,x
    bit.w #$0080
    bne PreviewTacticAt6B
    ldx.w #$0002
    stx.b tradeGlyphLayout
    clc
    adc.w #$006B
    and.w #$00FF
    jsr.w DrawTradeCaption
    ldx.w #$0000
    stx.b tradeGlyphLayout
PreviewTacticAt6B:
    lda.w #$1400
    sta.b tradePlaneOffset
    lda.w #$1C00
    sta.b tradePlaneLimit
    sep #$30
    lda.b gridUpload
    sta.b tradeUpdate
    jsr.w TradeCue1810
    rts
PreviewTacticEnd:
.ENDS

; Reject empty and unaffordable entries.
.BANK 4 SLOT 0
.ORG $6018
.SECTION "BuyTradeTactic" FORCE
BuyTradeTactic:
    rep #$30
    lda.b gridIndex
    and.w #$00FF
    tax
    lda.w wTradeTacticIDs,x
    and.w #$0080
    beq PayTacticPrice
BuyTradeTacticLoop10:
    sep #$30
    rts
BuyTradeTacticEnd:
.ENDS

; Deduct from both balances,
; queue notice 12 and retain the selected tactic.
.BANK 4 SLOT 0
.ORG $602B
.SECTION "PayTacticPrice" FORCE
PayTacticPrice:
    txy
    lda.w wTradeTacticIDs,y
    jsr.w FormatTacticPrice
    sed
    sec
    lda.w wTradeBidLimit
    sbc.b marketWork
    lda.w wTradeBidLimitMid
    sbc.b marketWorkMid
    lda.w wTradeBidLimitHigh
    sbc.b marketWorkHigh
    lda.w wTradeBidLimitTop
    sbc.b marketWorkTop
    cld
    bcc BuyTradeTacticLoop10
    sed
    sec
    lda.w wTradeBidLimit
    sbc.b marketWork
    sta.w wTradeBidLimit
    lda.w wTradeBidLimitMid
    sbc.b marketWorkMid
    sta.w wTradeBidLimitMid
    lda.w wTradeBidLimitHigh
    sbc.b marketWorkHigh
    sta.w wTradeBidLimitHigh
    lda.w wTradeBidLimitTop
    sbc.b marketWorkTop
    sta.w wTradeBidLimitTop
    sec
    lda.w wTradeBalance
    sbc.b marketWork
    sta.w wTradeBalance
    lda.w wTradeBalanceMid
    sbc.b marketWorkMid
    sta.w wTradeBalanceMid
    lda.w wTradeBalanceHigh
    sbc.b marketWorkHigh
    sta.w wTradeBalanceHigh
    lda.w wTradeBalanceTop
    sbc.b marketWorkTop
    sta.w wTradeBalanceTop
    cld
    lda.w #$123C
    jsr.w EnqueueTradeNotice
    lda.b gridIndex
    and.w #$00FF
    tay
    lda.w wTradeTacticIDs,y
    sep #$30
    sta.w wTradeTacticTwo
    lda.b #$FF
    sta.b tradeDone
    rts
PayTacticPriceEnd:
.ENDS

; Retain list start and cursor.
.BANK 4 SLOT 0
.ORG $60A8
.SECTION "SaveTacticGrid" FORCE
SaveTacticGrid:
    rep #$30
    lda.b gridCapacity
    sta.w wTradeTacticCapacity
    lda.b gridColumn
    sta.w wTradeTacticPosition
    sep #$30
    rts
SaveTacticGridEnd:
.ENDS
