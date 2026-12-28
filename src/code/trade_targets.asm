; Clamp pointer index, draw the detail panel and queue the target portrait.
.BANK 4 SLOT 0
.ORG $A153
.SECTION "FocusTradeTarget" FORCE
FocusTradeTarget:
    sec
    lda.b ledgerAfter
    sbc.b #$08
    clc
    adc.b ledgerRow
    cmp.w wTradeLocalCount
    bcc FocusTradeTargetAt17
    lda.w wTradeLocalCount
    sbc.b ledgerAfter
    clc
    adc.b #$08
    sta.b ledgerRow
FocusTradeTargetAt17:
    ldx.b ledgerRow
    lda.l TargetColumnX,x
    sta.b tradeSpriteX
    lda.l TargetRowY,x
    sta.b tradeSpriteY
    rep #$30
    jsr.w DescribeTradeTarget
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1100
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    lda.w wTradeFirm
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$1,x
    pha
    ldy.w #$000F
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4180
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    jsr.w WaitTradePlane
    jsr.w MarkTradeTarget
    lda.w #$0003
    tsb.b tradeTransfer
    lda.w #$0080
    tsb.b c4PendingTasks
    jsr.w WaitTradeTransfer
    sep #$30
    rts
FocusTradeTargetEnd:
.ENDS

; Step left, wrapping to the preceding row.
.BANK 4 SLOT 0
.ORG $A1D0
.SECTION "PreviousTradeTarget" FORCE
PreviousTradeTarget:
    lda.b ledgerAfter
    sec
    sbc.b #$09
    bne PreviousTradeTargetAt14
    lda.b ledgerRow
    beq PreviousTradeTargetAt13
PreviousTradeTargetLoop0B:
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeTarget
PreviousTradeTargetAt13:
    rts
PreviousTradeTargetAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne TradeTargetUp
    lda.b ledgerRow
    bne PreviousTradeTargetLoop0B
    inc.b ledgerRow
    inc.b ledgerRow
    stz.b tradeTextStyle
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollTradeTargetsUp
PreviousTradeTargetEnd:
.ENDS

; Move up three entries. Held Y pages when possible.
.BANK 4 SLOT 0
.ORG $A1FF
.SECTION "TradeTargetUp" FORCE
TradeTargetUp:
    lda.b ledgerAfter
    sec
    sbc.b #$09
    bne TradeTargetUpAt17
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc TradeTargetUpAt16
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeTarget
TradeTargetUpAt16:
    rts
TradeTargetUpAt17:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousTargetPage
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc ScrollTradeTargetsUp
    sta.b ledgerRow
    jsr.w FocusTradeTarget
    rts
TradeTargetUpEnd:
.ENDS

; Draw the previous three labels and restore the exclusive end.
.BANK 4 SLOT 0
.ORG $A22C
.SECTION "ScrollTradeTargetsUp" FORCE
ScrollTradeTargetsUp:
    lda.b ledgerAfter
    sec
    sbc.b #$0C
    sta.b ledgerAfter
    jsr.w WaitTradePlane
    rep #$30
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    lda.l TargetPlanes+6,x
    pha
    lda.l TargetPlanes,x
    pha
    lda.w #$0003
ScrollTradeTargetsUpLoop20:
    pha
    jsr.w DrawTradeTargetCell
    pla
    dec a
    bne ScrollTradeTargetsUpLoop20
    pla
    sta.b tradePlaneOffset
    pla
    sta.b tradePlaneLimit
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$FE
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    clc
    adc.b #$06
    sta.b ledgerAfter
    jsr.w FocusTradeTarget
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1100
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    lda.b ledgerRing
    sec
    sbc.b #$06
    bcs ScrollTradeTargetsUpAt63
    adc.b #$0C
ScrollTradeTargetsUpAt63:
    sta.b ledgerRing
    rts
ScrollTradeTargetsUpEnd:
.ENDS

; Back up eighteen positions and render nine.
.BANK 4 SLOT 0
.ORG $A292
.SECTION "PreviousTargetPage" FORCE
PreviousTargetPage:
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    sec
    sbc.b #$12
    bcs PreviousTargetPageAt0C
    lda.b #$00
PreviousTargetPageAt0C:
    sta.b ledgerAfter
    rep #$30
    lda.w #$0009
PreviousTargetPageLoop13:
    pha
    jsr.w DrawTradeTargetCell
    pla
    dec a
    bne PreviousTargetPageLoop13
    sep #$30
    jsr.w FocusTradeTarget
    stz.b tradeUpdate
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b #$30
    sta.b tradeScrollStep
    rts
PreviousTargetPageEnd:
.ENDS

; Step right within the real list, wrapping to the next row.
.BANK 4 SLOT 0
.ORG $A2D1
.SECTION "NextTradeTarget" FORCE
NextTradeTarget:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc NextTradeTargetAt1B
    lda.b ledgerAfter
    sbc.b #$08
    clc
    adc.b ledgerRow
    cmp.w wTradeLocalCount
    bcs NextTradeTargetAt1A
NextTradeTargetLoop12:
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeTarget
NextTradeTargetAt1A:
    rts
NextTradeTargetAt1B:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne TradeTargetDown
    lda.b ledgerRow
    cmp.b #$08
    bcc NextTradeTargetLoop12
    dec.b ledgerRow
    dec.b ledgerRow
    stz.b tradeTextStyle
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollTradeTargetsDown
NextTradeTargetEnd:
.ENDS

; Advance by three if a row remains.
.BANK 4 SLOT 0
.ORG $A309
.SECTION "TradeTargetDown" FORCE
TradeTargetDown:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc TradeTargetDownAt1F
    lda.b ledgerAfter
    sbc.b #$06
    clc
    adc.b ledgerRow
    cmp.w wTradeLocalCount
    bcs TradeTargetDownAt1E
    lda.b ledgerRow
    adc.b #$03
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeTarget
TradeTargetDownAt1E:
    rts
TradeTargetDownAt1F:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextTargetPage
    lda.b ledgerRow
    clc
    adc.b #$03
    cmp.b #$09
    bcs ScrollTradeTargetsDown
    sta.b ledgerRow
    jsr.w FocusTradeTarget
    rts
TradeTargetDownEnd:
.ENDS

; Cycle in a new row and schedule a two-pixel step.
.BANK 4 SLOT 0
.ORG $A340
.SECTION "ScrollTradeTargetsDown" FORCE
ScrollTradeTargetsDown:
    jsr.w WaitTradePlane
    rep #$30
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    lda.l TargetPlanes+6,x
    pha
    lda.l TargetPlanes,x
    pha
    lda.w #$0003
ScrollTradeTargetsDownLoop19:
    pha
    jsr.w DrawTradeTargetCell
    pla
    dec a
    bne ScrollTradeTargetsDownLoop19
    pla
    sta.b tradePlaneOffset
    pla
    sta.b tradePlaneLimit
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$02
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w FocusTradeTarget
    stz.b tradeUpdate
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1100
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
ScrollTradeTargetsDownEnd:
.ENDS

; Clamp the list end, render nine cells and refresh the selected target.
.BANK 4 SLOT 0
.ORG $A38F
.SECTION "NextTargetPage" FORCE
NextTargetPage:
    jsr.w WaitTradePlane
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$09
    bcs NextTargetPageAt13
    lda.b ledgerCapacity
    sec
    sbc.b #$09
    sta.b ledgerAfter
NextTargetPageAt13:
    rep #$30
    lda.w #$0009
NextTargetPageLoop18:
    pha
    jsr.w DrawTradeTargetCell
    pla
    dec a
    bne NextTargetPageLoop18
    sep #$30
    jsr.w FocusTradeTarget
    stz.b tradeUpdate
    rep #$30
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b #$30
    sta.b tradeScrollStep
    rts
NextTargetPageEnd:
.ENDS

; Clear a cell from the twelve-entry ring. Leave padding positions blank.
.BANK 4 SLOT 0
.ORG $A3D3
.SECTION "DrawTradeTargetCell" FORCE
DrawTradeTargetCell:
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    phx
    lda.l TargetPlanes+2,x
    sec
    sbc.l TargetPlanes,x
    dec a
    dec a
    pha
    lda.l TargetPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    lda.l TargetTextBases,x
    sta.b tradeTextX
    sep #$30
    ldx.b ledgerAfter
    cpx.w wTradeLocalCount
    bcs DrawTradeTargetCellAt40
    lda.b #$00
    sta.b tradeGlyphLayout
    lda.w wTradeLocalIDs,x
    rep #$31
    jsr.w DrawTradeFirmName
    sep #$30
DrawTradeTargetCellAt40:
    lda.b ledgerRing
    inc a
    cmp.b #$0C
    bcc DrawTradeTargetCellAt49
    lda.b #$00
DrawTradeTargetCellAt49:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    rts
DrawTradeTargetCellEnd:
.ENDS

; Store firm, owner and area. Use the full value for a reference firm and
; its individual weight otherwise.
.BANK 4 SLOT 0
.ORG $A423
.SECTION "DescribeTradeTarget" FORCE
DescribeTradeTarget:
    sep #$31
    lda.b ledgerAfter
    sbc.b #$09
    clc
    adc.b ledgerRow
    tax
    lda.w wTradeLocalIDs,x
    sta.w wTradeFirm
    tax
    lda.w wTradeOwners,x
    and.b #$7F
    sta.w wTradeRival
    rep #$30
    txa
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l romFirms+$2,x
    sta.w wTradeRivalArea
    rep #$30
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    sep #$20
    cmp.w wTradeFirm
    rep #$30
    beq DescribeTradeTargetAt42
    lda.w wTradeFirm
    jsr.w ScaleFirmWeight
    bra DisplayTradeTargetAmounts
DescribeTradeTargetAt42:
    jsr.w ComputeTradeValue
DescribeTradeTargetEnd:
.ENDS

; Convert target to binary and derive the packed unit from the leading bits.
; Show unit, value, signed income and each nonzero product.
.BANK 4 SLOT 0
.ORG $A468
.SECTION "DisplayTradeTargetAmounts" FORCE
DisplayTradeTargetAmounts:
    ldx.w #$0A00
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.b marketWork
    sta.w wTradeTargetValue
    lda.b marketWorkMid
    sta.w wTradeTargetMid
    lda.b marketWorkHigh
    sta.w wTradeTargetHigh
    lda.b marketWork
    ldx.b marketWorkMid
    ldy.b marketWorkHigh
    jsr.w FormatTradeAmount
    lda.w #$0A00
    ldx.w #$0008
    ldy.w #$0040
    jsr.w NormalizeTradeValue
    ldx.b $90
    lda.b $8F
    and.w #$00FF
    sta.b marketWork
    stz.b marketWorkMid
    stz.b marketWorkHigh
    stz.b marketWorkTop
    txa
    sec
    sbc.w #$0004
    and.w #$00FF
    xba
    ora.w #$0008
    ldx.w #$0A00
    ldy.w #$0B0C
    jsr.w ShiftTradeBytes
    lda.w #$08FE
    ldx.w #$2800
    ldy.w #$2801
    mvn $7E,$7E
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.w #$0302
    sta.b tradeTextStyle
    lda.w #$0480
    sta.b tradeTextX
    lda.w wTradeBidUnit
    sta.b marketWork
    lda.w wTradeBidUnitMid
    sta.b marketWorkMid
    lda.w wTradeBidUnitHigh
    sta.b marketWorkHigh
    lda.w wTradeBidUnitTop
    sta.b marketWorkTop
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0500
    sta.b tradeTextX
    lda.w wTradeTargetValue
    ldx.w wTradeTargetMid
    ldy.w wTradeTargetHigh
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    sep #$30
    lda.b #$06
    sta.l WRMPYA
    lda.w wTradeFirm
    sta.l WRMPYB
    rep #$30
    lda.w #$0580
    sta.b tradeTextX
    lda.l RDMPYL
    tay
    lda.w wTradeFirmValues,y
    sta.b marketWork
    lda.w wTradeFirmValuesMid,y
    sta.b marketWorkMid
    lda.w wTradeFirmValuesHigh,y
    sta.b marketWorkHigh
    ldx.w #DrawSavedTradeValueSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$013B
    jsr.w DrawTradeCaption
    lda.w #$00FF
    trb.b marketPrintedProduct
    lda.w wTradeFirm
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    ldy.w #$0004
DisplayTradeTargetAmountsLoopEF:
    lda.w wTradeOutput,x
    beq DisplayTradeTargetAmountsAt133
    phy
    phx
    lda.b marketPrintedProduct
    and.w #$00FF
    beq DisplayTradeTargetAmountsAt103
    lda.w #$0033
    jsr.w DrawTradeCaption
DisplayTradeTargetAmountsAt103:
    plx
    phx
    lda.l $EF3C80,x
    jsr.w ResolveProductID
    clc
    adc.w #$0182
    jsr.w DrawTradeCaption
    pla
    pha
    clc
    adc.w #$BA00
    ldx.w #$0001
    ldy.w #$0010
    jsr.w NormalizeTradeValue
    lda.b $90
    inc a
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$0001
    tsb.b marketPrintedProduct
    plx
    ply
DisplayTradeTargetAmountsAt133:
    inx
    inx
    dey
    bne DisplayTradeTargetAmountsLoopEF
    lda.w #$0700
    sta.b tradeTextX
    lda.w wTradeFirm
    jsr.w DrawTradeFirmName
    lda.w #$0880
    sta.b tradeTextX
    ldx.w #PrintMarketOwnerSlot
    jsr.w RightAlignTradeText
    rts
DisplayTradeTargetAmountsEnd:
.ENDS
