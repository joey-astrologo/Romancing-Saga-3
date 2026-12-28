; Set at least five slots and cap the visible band at five rows. Initialize
; the scroll ring, pointer and the first partner portrait.
.BANK 4 SLOT 0
.ORG $7DFA
.SECTION "OpenHoldingsReport" FORCE
OpenHoldingsReport:
    lda.b #$10
    tsb.w wTradeOamHigh
    lda.b #$50
    sta.b ledgerHeight
    lda.w wTradeOwnedCount
    cmp.b #$05
    bcs OpenHoldingsReportAt18
    asl a
    asl a
    asl a
    asl a
    sta.b ledgerHeight
    lda.b #$05
OpenHoldingsReportAt18:
    sta.b ledgerCapacity
    stz.b ledgerAfter
    stz.b ledgerRow
    stz.b ledgerRing
    stz.b ledgerAlternate
    stz.b tradeTextY
    stz.b $C2
    jsr.w NextHoldingsPage
    rep #$30
    lda.w #$0087
    ldx.w #ReportSprites
    ldy.w #$1830
    mvn $C4,$7E
    lda.w #$80F0
    sta.w $1820
    lda.w #$C0F0
    sta.w $1824
    lda.w #$44B8
    sta.w $1828
    lda.w #$32E8
    sta.w $182A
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
    lda.b ledgerHeight
    sta.w wTradePanelLines
    lda.b #$04
    tsb.b tradeHdma
    lda.b #$30
    sta.b tradeSpriteX
    lda.b #$80
    sta.b tradeSpriteY
    lda.b #$10
    trb.w wTradeOamHigh
    lda.b #$60
    tsb.b c4PendingTasks
OpenHoldingsReportEnd:
.ENDS

; Update arrows then consume input bits.
.BANK 4 SLOT 0
.ORG $7E8E
.SECTION "TickHoldingsReport" FORCE
TickHoldingsReport:
    jsr.w WaitTradeFrame
    jsr.w HoldingsArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickHoldingsReportLoop10:
    jsr.w NextC4Task
    beq TickHoldingsReport
    jsr (HoldingsButtons-10,x)
    bra TickHoldingsReportLoop10
TickHoldingsReportEnd:
.ENDS

; Show arrows for rows beyond the current page.
.BANK 4 SLOT 0
.ORG $7EC0
.SECTION "HoldingsArrows" FORCE
HoldingsArrows:
    lda.b #$02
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
HoldingsArrowsEnd:
.ENDS

; Swap the detail flag and invert a tile attribute at VRAM 3697.
.BANK 4 SLOT 0
.ORG $7EDE
.SECTION "ToggleHoldingDetails" FORCE
ToggleHoldingDetails:
    stz.b tradeRepeatTimer
    jsr.w TradeCue1810
    lda.b ledgerAlternate
    eor.b #$FF
    sta.b ledgerAlternate
    jsr.w FocusHolding
    wai
    rep #$30
    lda.w #$3697
    sta.l VMADDL
    lda.l RDVRAML
    eor.w #$2000
    tax
    lda.w #$3697
    sta.l VMADDL
    txa
    sta.l VMDATAL
    sep #$30
    rts
ToggleHoldingDetailsEnd:
.ENDS

; Set pointer Y, refresh portrait and details, then request both transfers.
.BANK 4 SLOT 0
.ORG $7F0D
.SECTION "FocusHolding" FORCE
FocusHolding:
    lda.b ledgerRow
    asl a
    asl a
    asl a
    asl a
    adc.b #$80
    sta.b tradeSpriteY
    rep #$30
    lda.b ledgerAfter
    and.w #$00FF
    sec
    sbc.w #$0005
    clc
    adc.b ledgerRow
    and.w #$00FF
    tax
    lda.w wTradeOwnedIDs,x
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$1,x
    pha
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4080
    jsr.w BuildTradePortrait
    jsr.w DrawHoldingDetails
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$80
    tsb.b c4PendingTasks
    lda.b #$03
    sta.b tradeTransfer
    jsr.w WaitTradeTransfer
    lda.b #$01
    sta.b tradeUpdate
    rts
FocusHoldingEnd:
.ENDS

; Decrement within the page or scroll backward one row. Held Y pages.
.BANK 4 SLOT 0
.ORG $7F76
.SECTION "PreviousHolding" FORCE
PreviousHolding:
    lda.b ledgerAfter
    sec
    sbc.b #$05
    bne PreviousHoldingAt14
    lda.b ledgerRow
    beq PreviousHoldingAt13
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusHolding
PreviousHoldingAt13:
    rts
PreviousHoldingAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousHoldingsPage
    lda.b ledgerRow
    beq PreviousHoldingAt27
    dec.b ledgerRow
    jsr.w FocusHolding
    rts
PreviousHoldingAt27:
    lda.b ledgerAfter
    sec
    sbc.b #$06
    sta.b ledgerAfter
    rep #$30
    jsr.w ClearHoldingRow
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b #$FE
    sta.b tradeScrollStep
    lda.b ledgerAfter
    clc
    adc.b #$04
    sta.b ledgerAfter
    jsr.w FocusHolding
    rep #$30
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
    bcs PreviousHoldingAt68
    adc.b #$06
PreviousHoldingAt68:
    sta.b ledgerRing
    jsr.w WaitTradeSecondTransfer
    rts
PreviousHoldingEnd:
.ENDS

; Rewind ten entries, redraw five and swap pending tasks.
.BANK 4 SLOT 0
.ORG $7FE4
.SECTION "PreviousHoldingsPage" FORCE
PreviousHoldingsPage:
    jsr.w WaitTradePlane
    lda.b #$01
    trb.b $BE
    lda.b #$02
    tsb.b $BE
    lda.b ledgerAfter
    sec
    sbc.b #$0A
    bcs PreviousHoldingsPageAt14
    lda.b #$00
PreviousHoldingsPageAt14:
    sta.b ledgerAfter
    rep #$30
    lda.w #$0005
PreviousHoldingsPageLoop1B:
    pha
    jsr.w ClearHoldingRow
    pla
    dec a
    bne PreviousHoldingsPageLoop1B
    sep #$30
    jsr.w FocusHolding
    jsr.w WaitTradeTransfer
    rep #$30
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
PreviousHoldingsPageEnd:
.ENDS

; Check the actual count before moving on the last page.
.BANK 4 SLOT 0
.ORG $802F
.SECTION "NextHolding" FORCE
NextHolding:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bne NextHoldingAt19
    sbc.b #$04
    clc
    adc.b ledgerRow
    cmp.w wTradeOwnedCount
    bcs NextHoldingAt18
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusHolding
NextHoldingAt18:
    rts
NextHoldingAt19:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextHoldingsPage
    lda.b ledgerRow
    inc a
    cmp.b #$05
    bcs NextHoldingAt2F
    sta.b ledgerRow
    jsr.w FocusHolding
    rts
NextHoldingAt2F:
    rep #$30
    jsr.w ClearHoldingRow
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b #$02
    sta.b tradeScrollStep
    jsr.w FocusHolding
    rep #$30
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradeSecondTransfer
    rts
NextHoldingEnd:
.ENDS

; Clamp to the final five rows and draw into the ring.
.BANK 4 SLOT 0
.ORG $808C
.SECTION "NextHoldingsPage" FORCE
NextHoldingsPage:
    jsr.w WaitTradePlane
    lda.b #$01
    trb.b $BE
    lda.b #$02
    tsb.b $BE
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$05
    bcs NextHoldingsPageAt1B
    lda.b ledgerCapacity
    sec
    sbc.b #$05
    sta.b ledgerAfter
NextHoldingsPageAt1B:
    rep #$30
    lda.w #$0005
NextHoldingsPageLoop20:
    pha
    jsr.w ClearHoldingRow
    pla
    dec a
    bne NextHoldingsPageLoop20
    sep #$30
    jsr.w FocusHolding
    jsr.w WaitTradeTransfer
    rep #$30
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
NextHoldingsPageEnd:
.ENDS

; Clear the interval from paired offsets. Skip blank positions.
.BANK 4 SLOT 0
.ORG $80DC
.SECTION "ClearHoldingRow" FORCE
ClearHoldingRow:
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    phx
    lda.l HoldingPlanes+2,x
    sec
    sbc.l HoldingPlanes,x
    dec a
    dec a
    pha
    lda.l HoldingPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    phx
    lda.l HoldingTextBases,x
    sta.b tradeTextX
    sep #$30
    ldy.b ledgerAfter
    cpy.w wTradeOwnedCount
    bcc DrawHoldingRow
    rep #$30
    brl DrawHoldingRowAt70
ClearHoldingRowEnd:
.ENDS

; Mark group memberships, draw firm name and two right-aligned amounts.
; The second is the signed value at C200 + firm * 6.
.BANK 4 SLOT 0
.ORG $811E
.SECTION "DrawHoldingRow" FORCE
DrawHoldingRow:
    lda.w wTradeOwnedIDs,y
    pha
    rep #$30
    pha
    jsr.w CountUnlockedMemberships
    sep #$30
    ldx.b marketWork
    ldy.b ledgerRing
    lda.l TradeHoldingMask,x
    sta.w $1A04,y
    rep #$30
    pla
    pha
    ldx.b tradeTextX
    phx
    jsr.w DrawTradeFirmName
    lda.w #$0302
    sta.b tradeTextStyle
    clc
    pla
    adc.w #$0100
    sta.b tradeTextX
    pla
    jsr.w ScaleFirmWeight
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    sep #$30
    lda.b #$06
    sta.l WRMPYA
    pla
    sta.l WRMPYB
    rep #$30
    clc
    lda.b tradeTextX
    and.w #$FF80
    adc.w #$0080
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
DrawHoldingRowAt70:
    lda.w #$0002
    sta.b tradeGlyphLayout
    plx
    lda.l HoldingPlanes,x
    sta.b tradePlaneOffset
    lda.l HoldingPlanes+2,x
    sta.b tradePlaneLimit
    sep #$30
    lda.b ledgerRing
    inc a
    cmp.b #$06
    bcc DrawHoldingRowAt8D
    lda.b #$00
DrawHoldingRowAt8D:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    rts
DrawHoldingRowEnd:
.ENDS

; Default view shows the area and estimated bid.
.BANK 4 SLOT 0
.ORG $81B2
.SECTION "DrawHoldingDetails" FORCE
DrawHoldingDetails:
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0200
    sta.b tradeTextX
    lda.b ledgerAfter
    and.w #$00FF
    sec
    sbc.w #$0005
    clc
    adc.b ledgerRow
    and.w #$00FF
    tax
    lda.w wTradeOwnedIDs,x
    and.w #$00FF
    pha
    lda.b ledgerAlternate
    and.w #$00FF
    bne DrawHoldingOutputs
    lda.w #$0131
    jsr.w DrawTradeCaption
    pla
    pha
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l romTradeAreas+$4,x
    jsr.w DrawTradeName10
    lda.w #$0300
    sta.b tradeTextX
    lda.w #$0132
    jsr.w DrawTradeCaption
    lda.w #$0302
    sta.b tradeTextStyle
    lda.w #$03F0
    sta.b tradeTextX
    pla
    jsr.w EstimateTradeBid
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    rts
DrawHoldingDetailsEnd:
.ENDS

; Show up to four nonzero product slots, their names and bit lengths.
.BANK 4 SLOT 0
.ORG $8226
.SECTION "DrawHoldingOutputs" FORCE
DrawHoldingOutputs:
    lda.w #$00FF
    trb.b marketPrintedProduct
    pla
    asl a
    asl a
    asl a
    tax
    ldy.w #$0004
DrawHoldingOutputsLoop0D:
    lda.w wTradeOutput,x
    beq DrawHoldingOutputsAt56
    phy
    phx
    lda.b marketPrintedProduct
    and.w #$00FF
    beq DrawHoldingOutputsAt26
    clc
    lda.b tradeTextX
    and.w #$FF80
    adc.w #$0080
    sta.b tradeTextX
DrawHoldingOutputsAt26:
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
DrawHoldingOutputsAt56:
    inx
    inx
    dey
    bne DrawHoldingOutputsLoop0D
    rts
DrawHoldingOutputsEnd:
.ENDS

; B first leaves alternate view. Otherwise pop the local return, restore
; the partner portrait and hide the six row markers.
.BANK 4 SLOT 0
.ORG $8282
.SECTION "CloseHoldingsReport" FORCE
CloseHoldingsReport:
    lda.b ledgerAlternate
    beq CloseHoldingsReportAt07
    brl ToggleHoldingDetails
CloseHoldingsReportAt07:
    rep #$30
    pla
    lda.w wTradePartner
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    lda.w #$0001
    ldx.w wTradePartner
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    lda.w #$0080
    tsb.b c4PendingTasks
    sep #$30
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    lda.b #$55
    sta.w $1A04
    sta.w $1A05
    sta.w $1A06
    sta.w $1A07
    sta.w $1A08
    sta.w $1A09
    lda.b #$03
    sta.b tradeTransfer
    jsr.w WaitTradeTransfer
    rts
CloseHoldingsReportEnd:
.ENDS
