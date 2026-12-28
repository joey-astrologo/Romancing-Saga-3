; Build product totals with leadership bits. Set up a five-row viewport.
.BANK 4 SLOT 0
.ORG $9417
.SECTION "OpenProductReport" FORCE
OpenProductReport:
    jsr.w BuildTradeProductReport
    lda.w wTradeProductCount
    cmp.b #$05
    bcs OpenProductReportAt0C
    lda.b #$05
OpenProductReportAt0C:
    sta.b ledgerCapacity
    stz.b ledgerAfter
    stz.b ledgerRow
    stz.b ledgerRing
    stz.b tradeTextY
    stz.b $C2
    jsr.w NextProductPage
    rep #$30
    lda.w #$0087
    ldx.w #ReportSprites
    ldy.w #$1830
    mvn $C4,$7E
    lda.w #$80F0
    sta.w $1820
    lda.w #$C0F0
    sta.w $1824
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$0100
    sta.b tradeScrollOrigin
    lda.w #$A100
    sta.b tradeScrollTable
    lda.w #$C7FB
    sta.l A1TL2
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$60
    sta.b tradeScrollRange
    jsr.w InitTradeScroll
    jsr.w WaitTradePlane
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$50
    sta.w wTradePanelLines
    lda.b #$04
    tsb.b tradeHdma
    lda.b #$20
    sta.b tradeSpriteX
    lda.b #$80
    sta.b tradeSpriteY
    lda.b #$60
    tsb.b c4PendingTasks
OpenProductReportEnd:
.ENDS

; Refresh markers and dispatch inputs.
.BANK 4 SLOT 0
.ORG $948C
.SECTION "TickProductReport" FORCE
TickProductReport:
    jsr.w WaitTradeFrame
    jsr.w ProductArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickProductReportLoop10:
    jsr.w NextC4Task
    beq TickProductReport
    jsr (ProductButtons-10,x)
    bra TickProductReportLoop10
TickProductReportEnd:
.ENDS

; Test both list boundaries.
.BANK 4 SLOT 0
.ORG $94BE
.SECTION "ProductArrows" FORCE
ProductArrows:
    lda.b #$00
    ldx.b ledgerCapacity
    dex
    cpx.b ledgerAfter
    rol a
    rol a
    ldx.b ledgerAfter
    cpx.b #$06
    rol a
    sta.b $A3
    and.w $1A02
    sta.w $1A02
    lda.b $A3
    eor.b #$55
    tsb.w $1A02
    rts
ProductArrowsEnd:
.ENDS

; Move the pointer by sixteen pixels per visible row.
.BANK 4 SLOT 0
.ORG $94DC
.SECTION "FocusTradeProduct" FORCE
FocusTradeProduct:
    lda.b ledgerRow
    asl a
    asl a
    asl a
    asl a
    adc.b #$80
    sta.b tradeSpriteY
    rts
FocusTradeProductEnd:
.ENDS

; Move back one product, reusing the sixth row for scrolling.
.BANK 4 SLOT 0
.ORG $94E7
.SECTION "PreviousTradeProduct" FORCE
PreviousTradeProduct:
    lda.b ledgerAfter
    sec
    sbc.b #$05
    bne PreviousTradeProductAt14
    lda.b ledgerRow
    beq PreviousTradeProductAt13
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeProduct
PreviousTradeProductAt13:
    rts
PreviousTradeProductAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousProductPage
    lda.b ledgerRow
    beq PreviousTradeProductAt27
    dec.b ledgerRow
    jsr.w FocusTradeProduct
    rts
PreviousTradeProductAt27:
    lda.b ledgerAfter
    sec
    sbc.b #$06
    sta.b ledgerAfter
    rep #$30
    jsr.w PrepareProductRow
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$FE
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    clc
    adc.b #$04
    sta.b ledgerAfter
    rep #$30
    jsr.w ShowProductCount
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    lda.b ledgerRing
    sec
    sbc.b #$02
    bcs PreviousTradeProductAt68
    adc.b #$06
PreviousTradeProductAt68:
    sta.b ledgerRing
    rts
PreviousTradeProductEnd:
.ENDS

; Rewind ten and redraw five while the scroll task is suspended.
.BANK 4 SLOT 0
.ORG $9552
.SECTION "PreviousProductPage" FORCE
PreviousProductPage:
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    sec
    sbc.b #$0A
    bcs PreviousProductPageAt0C
    lda.b #$00
PreviousProductPageAt0C:
    sta.b ledgerAfter
    rep #$30
    lda.w #$0100
    trb.b c4PendingTasks
    lda.w #$0200
    tsb.b c4PendingTasks
    lda.w #$0005
PreviousProductPageLoop1D:
    pha
    jsr.w PrepareProductRow
    pla
    dec a
    bne PreviousProductPageLoop1D
    jsr.w ShowProductCount
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1A00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    wai
    lda.b #$50
    sta.b tradeScrollStep
    lda.b #$02
    trb.b $BE
    lda.b #$01
    tsb.b $BE
    rts
PreviousProductPageEnd:
.ENDS

; Check the count before advancing or scrolling.
.BANK 4 SLOT 0
.ORG $9598
.SECTION "NextTradeProduct" FORCE
NextTradeProduct:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bne NextTradeProductAt19
    sbc.b #$04
    clc
    adc.b ledgerRow
    cmp.w wTradeProductCount
    bcs NextTradeProductAt18
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeProduct
NextTradeProductAt18:
    rts
NextTradeProductAt19:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextProductPage
    lda.b ledgerRow
    inc a
    cmp.b #$05
    bcs NextTradeProductAt2F
    sta.b ledgerRow
    jsr.w FocusTradeProduct
    rts
NextTradeProductAt2F:
    rep #$30
    jsr.w PrepareProductRow
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$02
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    rep #$30
    jsr.w ShowProductCount
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
NextTradeProductEnd:
.ENDS

; Clamp to the last five, then refresh the list and count.
.BANK 4 SLOT 0
.ORG $95F2
.SECTION "NextProductPage" FORCE
NextProductPage:
    jsr.w WaitTradePlane
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$05
    bcs NextProductPageAt13
    lda.b ledgerCapacity
    sec
    sbc.b #$05
    sta.b ledgerAfter
NextProductPageAt13:
    rep #$30
    lda.w #$0100
    trb.b c4PendingTasks
    lda.w #$0200
    tsb.b c4PendingTasks
    lda.w #$0005
NextProductPageLoop22:
    pha
    jsr.w PrepareProductRow
    pla
    dec a
    bne NextProductPageLoop22
    jsr.w ShowProductCount
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1A00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    wai
    lda.b #$50
    sta.b tradeScrollStep
    lda.b #$02
    trb.b $BE
    lda.b #$01
    tsb.b $BE
    rts
NextProductPageEnd:
.ENDS

; Clear one plane, skip missing entries.
.BANK 4 SLOT 0
.ORG $963D
.SECTION "PrepareProductRow" FORCE
PrepareProductRow:
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    phx
    lda.l ProductPlanes+2,x
    sec
    sbc.l ProductPlanes,x
    dec a
    dec a
    pha
    lda.l ProductPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    phx
    lda.l ProductTextBases,x
    sta.b tradeTextX
    sep #$30
    lda.b ledgerAfter
    cmp.w wTradeProductCount
    rep #$30
    bcc DrawProductRow
    brl DrawProductRowAt70
PrepareProductRowEnd:
.ENDS

; Show a marker for an outright lead. Draw name, bit length of output
; and a caption at 1C0 plus product ID.
.BANK 4 SLOT 0
.ORG $9675
.SECTION "DrawProductRow" FORCE
DrawProductRow:
    and.w #$00FF
    asl a
    asl a
    tax
    phx
    lda.w #$1A0A
    sta.b tradeWriteBits
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tay
    phy
    jsr.w TradeSetBit16
    ply
    plx
    phx
    lda.w wTradeProductFirms,x
    bit.w #$0080
    beq DrawProductRowAt25
    jsr.w TradeClearBit16
DrawProductRowAt25:
    lda.w #$0000
    sta.b tradeGlyphLayout
    plx
    lda.w wTradeProductReport,x
    and.w #$00FF
    pha
    phx
    clc
    adc.w #$0182
    jsr.w DrawTradeCaption
    clc
    lda.b tradeTextX
    and.w #$FF80
    adc.w #$0080
    sta.b tradeTextX
    pla
    clc
    adc.w #$CECC
    ldx.w #$0001
    ldy.w #$0010
    jsr.w NormalizeTradeValue
    lda.b $90
    inc a
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeGlyphLayout
    pla
    clc
    adc.w #$01C0
    jsr.w DrawTradeCaption
DrawProductRowAt70:
    plx
    lda.l ProductPlanes,x
    sta.b tradePlaneOffset
    lda.l ProductPlanes+2,x
    sta.b tradePlaneLimit
    sep #$30
    lda.b ledgerRing
    inc a
    cmp.b #$06
    bcc DrawProductRowAt88
    lda.b #$00
DrawProductRowAt88:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    rts
DrawProductRowEnd:
.ENDS

; Format the product count between captions 39 and 123.
.BANK 4 SLOT 0
.ORG $9704
.SECTION "ShowProductCount" FORCE
ShowProductCount:
    lda.w #$0300
    sta.b tradeTextX
    lda.w #$0039
    jsr.w DrawTradeCaption
    lda.w wTradeProductCount
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$0123
    jsr.w DrawTradeCaption
    rts
ShowProductCountEnd:
.ENDS

; Unwind the indexed call and hide the lead markers.
.BANK 4 SLOT 0
.ORG $9723
.SECTION "CloseProductReport" FORCE
CloseProductReport:
    pla
    pla
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    lda.b #$55
    sta.w $1A0A
    sta.w $1A0B
    rts
CloseProductReportEnd:
.ENDS
