; Clear old palettes then set palette three on five tiles. Upload 128 bytes.
.BANK 4 SLOT 0
.ORG $97A0
.SECTION "HighlightTradeReport" FORCE
HighlightTradeReport:
    rep #$30
    jsr.w ResetReportPalettes
    lda.b ledgerReport
    and.w #$00FF
    asl a
    tax
    lda.l ReportTabPositions,x
    asl a
    tay
    ldx.w #$0005
HighlightTradeReportLoop15:
    lda.w #$0C00
    ora.w wTradePile,y
    sta.w wTradePile,y
    iny
    iny
    dex
    bne HighlightTradeReportLoop15
    lda.w #$60D0
    sta.b tradeSource
    lda.w #$3468
    sta.b tradeDestination
    lda.w #$0080
    sta.b tradeLength
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
    rts
HighlightTradeReportEnd:
.ENDS

; Clear palette bits on the six groups of five tiles.
.BANK 4 SLOT 0
.ORG $97D9
.SECTION "ResetReportPalettes" FORCE
ResetReportPalettes:
    ldx.w #$000C
ResetReportPalettesLoop03:
    dex
    dex
    phx
    lda.l ReportTabPositions,x
    asl a
    tay
    ldx.w #$0005
ResetReportPalettesLoop0F:
    lda.w #$E3FF
    and.w wTradePile,y
    sta.w wTradePile,y
    iny
    iny
    dex
    bne ResetReportPalettesLoop0F
    plx
    bne ResetReportPalettesLoop03
    rts
ResetReportPalettesEnd:
.ENDS

; Move to the other row by subtracting three with wrap.
.BANK 4 SLOT 0
.ORG $97FA
.SECTION "ReportCursorUp" FORCE
ReportCursorUp:
    jsr.w TradeCue1810
    lda.b ledgerReport
    sec
    sbc.b #$03
    bcs ReportCursorUpAt0C
    adc.b #$06
ReportCursorUpAt0C:
    sta.b ledgerReport
    jsr.w HighlightTradeReport
    rts
ReportCursorUpEnd:
.ENDS

; Add three with wrap.
.BANK 4 SLOT 0
.ORG $980C
.SECTION "ReportCursorDown" FORCE
ReportCursorDown:
    jsr.w TradeCue1810
    lda.b ledgerReport
    clc
    adc.b #$03
    cmp.b #$06
    bcc ReportCursorDownAt0E
    sbc.b #$06
ReportCursorDownAt0E:
    sta.b ledgerReport
    jsr.w HighlightTradeReport
    rts
ReportCursorDownEnd:
.ENDS

; Subtract one modulo six.
.BANK 4 SLOT 0
.ORG $9820
.SECTION "ReportCursorLeft" FORCE
ReportCursorLeft:
    jsr.w TradeCue1810
    lda.b ledgerReport
    dec a
    bpl ReportCursorLeftAt0B
    clc
    adc.b #$06
ReportCursorLeftAt0B:
    sta.b ledgerReport
    jsr.w HighlightTradeReport
    rts
ReportCursorLeftEnd:
.ENDS

; Add one modulo six.
.BANK 4 SLOT 0
.ORG $9831
.SECTION "ReportCursorRight" FORCE
ReportCursorRight:
    jsr.w TradeCue1810
    lda.b ledgerReport
    inc a
    cmp.b #$06
    bcc ReportCursorRightAt0C
    sbc.b #$06
ReportCursorRightAt0C:
    sta.b ledgerReport
    jsr.w HighlightTradeReport
    rts
ReportCursorRightEnd:
.ENDS

; Gate inactive choices by count in active sessions. Switch tile bases
; and upload the header and body. Restore dashboard settings on return.
.BANK 4 SLOT 0
.ORG $9843
.SECTION "EnterTradeReport" FORCE
EnterTradeReport:
    stz.b tradeRepeatTimer
    lda.w wTradeActive
    beq EnterTradeReportAt17
    jsr.w CheckTradeReportCount
    bne EnterTradeReportAt14
    jsr.w TradeCue1801
    stz.b c4Tasks
    stz.b $A5
    rts
EnterTradeReportAt14:
    jsr.w TradeCue1810
EnterTradeReportAt17:
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeGlyphLayout
    jsr.w ClearTradeReportText
    lda.b #$40
    sta.b $CF
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w UnpackTradeReportMap
    jsr.w DrawReportHeader
    wai
    lda.b #$01
    sta.b $9D
    lda.b #$42
    sta.l BG12NBA
    lda.b ledgerReport
    asl a
    tax
    jsr (TradeReportScreens,x)
    stz.b $A3
    lda.b #$55
    sta.w $1A02
    lda.w wTradeActive
    bne EnterTradeReportAt5C
    brl ReturnFromReport
EnterTradeReportAt5C:
    stz.b tradeRepeatTimer
    jsr.w TradeCue1802
    stz.b tradeUpdate
    jsr.w ClearTradeReportText
    lda.b #$60
    trb.b c4PendingTasks
    lda.b #$69
    sta.w wTradeOamHigh
    stz.b $9D
    lda.b #$04
    trb.b tradeHdma
    lda.b #$02
    sta.l BG12NBA
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$50
    sta.w wTradePanelLines
    lda.b #$00
    sta.b $CF
    rts
EnterTradeReportEnd:
.ENDS

; Fetch the byte at the report's availability offset.
.BANK 4 SLOT 0
.ORG $98E0
.SECTION "CheckTradeReportCount" FORCE
CheckTradeReportCount:
    rep #$30
    lda.b ledgerReport
    and.w #$00FF
    asl a
    tax
    lda.l ReportCounts,x
    tax
    sep #$20
    lda.w $0000,x
    sep #$30
    rts
CheckTradeReportCountEnd:
.ENDS

; Select stream and bank pair, unpack to 6400 and upload to VRAM 3600.
.BANK 4 SLOT 0
.ORG $9902
.SECTION "UnpackTradeReportMap" FORCE
UnpackTradeReportMap:
    rep #$30
    lda.b ledgerReport
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l ReportMaps,x
    tay
    lda.l ReportMaps+2,x
    tyx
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
    rts
UnpackTradeReportMapEnd:
.ENDS

; Clear the display buffer and reset the update interval.
.BANK 4 SLOT 0
.ORG $994A
.SECTION "ClearTradeReportText" FORCE
ClearTradeReportText:
    rep #$30
    stz.w $2400
    lda.w #$1AFE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    sep #$30
    rts
ClearTradeReportTextEnd:
.ENDS

; Call the matching header routine and stage the text range.
.BANK 4 SLOT 0
.ORG $9968
.SECTION "DrawReportHeader" FORCE
DrawReportHeader:
    rep #$30
    lda.b ledgerReport
    and.w #$00FF
    asl a
    tax
    jsr (TradeReportHeaders,x)
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    sep #$30
    rts
DrawReportHeaderEnd:
.ENDS

; Draw labels 1D through 20.
.BANK 4 SLOT 0
.ORG $998D
.SECTION "DrawHoldingsHeader" FORCE
DrawHoldingsHeader:
    lda.w #$001D
    ldx.w #$0021
    jsr.w DrawTradeLabelRange
    rts
DrawHoldingsHeaderEnd:
.ENDS

; Draw caption 6 at a fixed position.
.BANK 4 SLOT 0
.ORG $9997
.SECTION "DrawTacticHeader" FORCE
DrawTacticHeader:
    lda.w #$01E4
    sta.b tradeTextX
    lda.w #$0010
    sta.b tradeTextY
    lda.w #$0006
    jsr.w DrawTradeCaption
    rts
DrawTacticHeaderEnd:
.ENDS

; Draw the player title and center the period number.
.BANK 4 SLOT 0
.ORG $99A8
.SECTION "DrawStandingsHeader" FORCE
DrawStandingsHeader:
    lda.w #$04C0
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    lda.w wTradeTitle
    and.w #$000F
    clc
    adc.w #$00AD
    jsr.w DrawTradeCaption
    lda.w #$0100
    sta.b tradeTextX
    lda.w #$0070
    sta.b tradeTextY
    ldx.w #DrawStandingPeriodSlot
    jsr.w CenterTradeText
    rts
DrawStandingsHeaderEnd:
.ENDS

; Format the saved period and suffix.
.BANK 4 SLOT 0
.ORG $99D8
.SECTION "DrawStandingPeriod" FORCE
DrawStandingPeriod:
    lda.w wTradePeriod
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    lda.w #$0002
    ldx.w #$0A00
    jsr.w DrawTradeAmount
    inc.b tradeTextX
    lda.w #$0126
    jsr.w DrawTradeCaption
    rts
DrawStandingPeriodEnd:
.ENDS

; Draw six report labels beginning at 23.
.BANK 4 SLOT 0
.ORG $99F4
.SECTION "DrawTradeAreaHeader" FORCE
DrawTradeAreaHeader:
    lda.w #$0023
    ldx.w #$0029
    jsr.w DrawTradeLabelRange
    rts
DrawTradeAreaHeaderEnd:
.ENDS

; Draw four report labels beginning at 29.
.BANK 4 SLOT 0
.ORG $99FE
.SECTION "DrawProductHeader" FORCE
DrawProductHeader:
    lda.w #$0029
    ldx.w #$002D
    jsr.w DrawTradeLabelRange
    rts
DrawProductHeaderEnd:
.ENDS

; Pop two byte values to exit the nested input loop.
.BANK 4 SLOT 0
.ORG $9A08
.SECTION "ReturnFromReport" FORCE
ReturnFromReport:
    pla
    pla
    rts
ReturnFromReportEnd:
.ENDS
