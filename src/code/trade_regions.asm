; Save the current location for the duration of the report. Sort owned areas
; by income and show five positions.
.BANK 4 SLOT 0
.ORG $8FBE
.SECTION "OpenTradeAreas" FORCE
OpenTradeAreas:
    lda.b #$10
    tsb.w wTradeOamHigh
    lda.w wTradeLocation
    pha
    jsr.w BuildTradeAreaReport
    lda.b #$50
    sta.b ledgerHeight
    lda.w wTradeAreaCount
    cmp.b #$05
    bcs OpenTradeAreasAt1F
    asl a
    asl a
    asl a
    asl a
    sta.b ledgerHeight
    lda.b #$05
OpenTradeAreasAt1F:
    sta.b ledgerCapacity
    stz.b ledgerAfter
    stz.b ledgerRow
    stz.b ledgerRing
    stz.b tradeTextY
    stz.b $C2
    jsr.w NextAreaPage
    rep #$30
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
    lda.b ledgerHeight
    sta.w wTradePanelLines
    lda.b #$04
    tsb.b tradeHdma
    lda.b #$14
    sta.b tradeSpriteX
    lda.b #$80
    sta.b tradeSpriteY
    lda.b #$10
    trb.w wTradeOamHigh
    lda.b #$60
    tsb.b c4PendingTasks
OpenTradeAreasEnd:
.ENDS

; Refresh arrows and process the input bits.
.BANK 4 SLOT 0
.ORG $903F
.SECTION "TickTradeAreas" FORCE
TickTradeAreas:
    jsr.w WaitTradeFrame
    jsr.w TradeAreaArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickTradeAreasLoop10:
    jsr.w NextC4Task
    beq TickTradeAreas
    jsr (TradeAreaButtons-10,x)
    bra TickTradeAreasLoop10
TickTradeAreasEnd:
.ENDS

; Update boundary markers.
.BANK 4 SLOT 0
.ORG $9071
.SECTION "TradeAreaArrows" FORCE
TradeAreaArrows:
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
TradeAreaArrowsEnd:
.ENDS

; Select the portrait with EF:23A6, rebuild detail and upload.
.BANK 4 SLOT 0
.ORG $908F
.SECTION "FocusTradeArea" FORCE
FocusTradeArea:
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
    asl a
    asl a
    asl a
    tax
    lda.w wTradeAreaReport,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF23A6,x
    and.w #$00FF
    pha
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    jsr.w DrawTradeAreaDetails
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
FocusTradeAreaEnd:
.ENDS

; Move up within page or scroll back one row.
.BANK 4 SLOT 0
.ORG $9100
.SECTION "PreviousTradeArea" FORCE
PreviousTradeArea:
    lda.b ledgerAfter
    sec
    sbc.b #$05
    bne PreviousTradeAreaAt14
    lda.b ledgerRow
    beq PreviousTradeAreaAt13
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeArea
PreviousTradeAreaAt13:
    rts
PreviousTradeAreaAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousAreaPage
    lda.b ledgerRow
    beq PreviousTradeAreaAt27
    dec.b ledgerRow
    jsr.w FocusTradeArea
    rts
PreviousTradeAreaAt27:
    lda.b ledgerAfter
    sec
    sbc.b #$06
    sta.b ledgerAfter
    rep #$30
    jsr.w PrepareTradeAreaRow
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
    jsr.w FocusTradeArea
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
    bcs PreviousTradeAreaAt68
    adc.b #$06
PreviousTradeAreaAt68:
    sta.b ledgerRing
    rts
PreviousTradeAreaEnd:
.ENDS

; Rewind ten and redraw five, clamping to zero.
.BANK 4 SLOT 0
.ORG $916B
.SECTION "PreviousAreaPage" FORCE
PreviousAreaPage:
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    sec
    sbc.b #$0A
    bcs PreviousAreaPageAt0C
    lda.b #$00
PreviousAreaPageAt0C:
    sta.b ledgerAfter
    rep #$30
    lda.w #$0005
PreviousAreaPageLoop13:
    pha
    jsr.w PrepareTradeAreaRow
    pla
    dec a
    bne PreviousAreaPageLoop13
    sep #$30
    jsr.w FocusTradeArea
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
    rts
PreviousAreaPageEnd:
.ENDS

; Stop at actual count, scroll or advance a page.
.BANK 4 SLOT 0
.ORG $91A6
.SECTION "NextTradeArea" FORCE
NextTradeArea:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bne NextTradeAreaAt19
    sbc.b #$04
    clc
    adc.b ledgerRow
    cmp.w wTradeAreaCount
    bcs NextTradeAreaAt18
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusTradeArea
NextTradeAreaAt18:
    rts
NextTradeAreaAt19:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextAreaPage
    lda.b ledgerRow
    inc a
    cmp.b #$05
    bcs NextTradeAreaAt2F
    sta.b ledgerRow
    jsr.w FocusTradeArea
    rts
NextTradeAreaAt2F:
    rep #$30
    jsr.w PrepareTradeAreaRow
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$02
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w FocusTradeArea
    rep #$30
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
NextTradeAreaEnd:
.ENDS

; Render five rows after clamping and refresh the portrait.
.BANK 4 SLOT 0
.ORG $9200
.SECTION "NextAreaPage" FORCE
NextAreaPage:
    jsr.w WaitTradePlane
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$05
    bcs NextAreaPageAt13
    lda.b ledgerCapacity
    sec
    sbc.b #$05
    sta.b ledgerAfter
NextAreaPageAt13:
    rep #$30
    lda.w #$0005
NextAreaPageLoop18:
    pha
    jsr.w PrepareTradeAreaRow
    pla
    dec a
    bne NextAreaPageLoop18
    sep #$30
    jsr.w FocusTradeArea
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
    rts
NextAreaPageEnd:
.ENDS

; Clear the row and leave it blank if past the actual count.
.BANK 4 SLOT 0
.ORG $9240
.SECTION "PrepareTradeAreaRow" FORCE
PrepareTradeAreaRow:
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    phx
    lda.l AreaPlanes+2,x
    sec
    sbc.l AreaPlanes,x
    dec a
    dec a
    pha
    lda.l AreaPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    phx
    lda.l AreaTextBases,x
    sta.b tradeTextX
    sep #$30
    lda.b ledgerAfter
    cmp.w wTradeAreaCount
    rep #$30
    bcc DrawTradeAreaRow
    brl DrawTradeAreaRowAtE1
PrepareTradeAreaRowEnd:
.ENDS

; Temporarily replace the location, count eligible firms and show area name,
; level, held count, rating scaled by 101/256 and signed income.
.BANK 4 SLOT 0
.ORG $927D
.SECTION "DrawTradeAreaRow" FORCE
DrawTradeAreaRow:
    and.w #$00FF
    asl a
    asl a
    asl a
    tay
    lda.w wTradeAreaReport,y
    and.w #$00FF
    pha
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    phx
    lda.l $EF23A7,x
    sep #$30
    sta.w wTradeLocation
    jsr.w ListLocalFirms
    rep #$30
    clc
    lda.b tradeTextX
    adc.w #$0020
    sta.b tradeTextX
    lda.w wTradeLocalCount
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    plx
    lda.l romTradeAreas+$4,x
    jsr.w DrawTradeName10
    clc
    lda.b tradeTextX
    and.w #$FF80
    adc.w #$00A0
    sta.b tradeTextX
    ply
    phy
    lda.w wTradeAreaLevels,y
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    clc
    lda.b tradeTextX
    adc.w #$0030
    sta.b tradeTextX
    lda.b ledgerAfter
    and.w #$00FF
    asl a
    asl a
    asl a
    tay
    lda.w wTradeAreaFirms,y
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    clc
    lda.b tradeTextX
    adc.w #$0030
    sta.b tradeTextX
    ply
    lda.w wTradeRatings,y
    and.w #$00FF
    ldx.w #$0000
    ldy.w #$0065
    jsr.w MultiplyTradeAmount
    lda.b $01
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0302
    sta.b tradeTextStyle
    clc
    lda.b tradeTextX
    adc.w #$0080
    sta.b tradeTextX
    lda.b ledgerAfter
    and.w #$00FF
    asl a
    asl a
    asl a
    tay
    lda.w wTradeAreaIncome,y
    sta.b marketWork
    lda.w wTradeAreaIncomeMid,y
    sta.b marketWorkMid
    lda.w wTradeAreaIncomeHigh,y
    sta.b marketWorkHigh
    ldx.w #DrawSavedTradeValueSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
DrawTradeAreaRowAtE1:
    lda.w #$0002
    sta.b tradeGlyphLayout
    plx
    lda.l AreaPlanes,x
    sta.b tradePlaneOffset
    lda.l AreaPlanes+2,x
    sta.b tradePlaneLimit
    sep #$30
    lda.b ledgerRing
    inc a
    cmp.b #$06
    bcc DrawTradeAreaRowAtFE
    lda.b #$00
DrawTradeAreaRowAtFE:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    rts
DrawTradeAreaRowEnd:
.ENDS

; Select the caption at 1FE plus area.
.BANK 4 SLOT 0
.ORG $9382
.SECTION "DrawTradeAreaDetails" FORCE
DrawTradeAreaDetails:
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
    asl a
    asl a
    asl a
    tax
    clc
    lda.w wTradeAreaReport,x
    and.w #$00FF
    adc.w #$01FE
    jsr.w DrawTradeCaption
    rts
DrawTradeAreaDetailsEnd:
.ENDS

; Drop the indexed return, restore partner and pop the saved location byte.
; Recompute eligible firms before leaving.
.BANK 4 SLOT 0
.ORG $93B4
.SECTION "CloseTradeAreas" FORCE
CloseTradeAreas:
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
    lda.b #$03
    sta.b tradeTransfer
    pla
    sta.w wTradeLocation
    jsr.w ListLocalFirms
    jsr.w WaitTradeTransfer
    rts
CloseTradeAreasEnd:
.ENDS
