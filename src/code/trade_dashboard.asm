; Configure Mode 5 and layer screens. Set two HDMA channels and restore D=0A00.
.BANK 4 SLOT 0
.ORG $7B70
.SECTION "InitTradeDashboard" FORCE
InitTradeDashboard:
    jsr.w ResetTradeDisplay
    jsr.w HideTradeSprites
    rep #$20
    ; D selects the hardware page. DBR still sees the trade state in
    ; WRAM. The direct stores below deliberately bypass that bank.
    lda.w #INIDISP
    tcd
    ldx.b #$63
    stx.b OBSEL-INIDISP
    ldx.b #$25
    stx.b BGMODE-INIDISP
    ldx.b #$3A
    stx.b BG1SC-INIDISP
    ldx.b #$34
    stx.b BG2SC-INIDISP
    ldx.b #$02
    stx.b BG12NBA-INIDISP
    ldx.b #$13
    stx.b TM-INIDISP
    stx.b TS-INIDISP
    lda.w #DMAP0
    tcd
    ldx.b #$01
    stx.b DMAP0-DMAP0
    ldx.b #$2C
    stx.b BBAD0-DMAP0
    lda.w #$A1C0
    sta.b A1TL0-DMAP0
    ldx.b #$7E
    stx.b A1B0-DMAP0
    ldx.b #$42
    stx.b DMAP2-DMAP0
    ldx.b #$10
    stx.b BBAD2-DMAP0
    lda.w #$C7FB
    sta.b A1TL2-DMAP0
    ldx.b #$C4
    stx.b A1B2-DMAP0
    ldx.b #$7E
    stx.b DASB2-DMAP0
    lda.w #$0A00
    tcd
    ldx.b #$01
    stx.b tradeHdma
InitTradeDashboardEnd:
.ENDS

; Clear VRAM. Unpack ED:2CAC for palette and tiles, ED:403C for the map.
; Copy the two actor palettes and paired portrait images.
.BANK 4 SLOT 0
.ORG $7BC8
.SECTION "LoadTradeDashboard" FORCE
LoadTradeDashboard:
    rep #$30
    lda.w #$000C
    ldx.w #$C808
    ldy.w #$A1C0
    mvn $C4,$7E
    lda.w #$0000
    ldx.w #$C738
    tay
    jsr.w FillTradeVram
    lda.w #$7EED
    ldx.w #$2CAC
    ldy.w #$2000
    jsr.w UnpackSharedStream
    lda.w #$2000
    ldx.w #$2200
    ldy.w #$2000
    jsr.w CopyTradeVram
    lda.w #$2000
    ldx.w #$2200
    ldy.w #$6000
    jsr.w CopyTradeVram
    lda.w #$1000
    ldx.w #$4200
    ldy.w #$3800
    jsr.w CopyTradeVram
    lda.w #$01FF
    ldx.w #$2000
    ldy.w #$1400
    mvn $7E,$7E
    lda.w #$7EED
    ldx.w #$403C
    ldy.w #$6000
    jsr.w UnpackSharedStream
    lda.w #$0400
    ldx.w #$6000
    ldy.w #$3400
    jsr.w CopyTradeVram
    lda.w #$4000
    ldx.w #$C738
    ldy.w #$2000
    jsr.w FillTradeRam
    lda.w $F001
    ldy.w #$000C
    jsr.w CopyTradePortraitPalette
    lda.w #$0001
    ldx.w $F001
    ldy.w #$4000
    jsr.w BuildTradePortrait
    lda.w wTradePartner
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    lda.w #$0001
    ldx.w wTradePartner
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w #$0800
    ldx.w #$4000
    ldy.w #$6000
    jsr.w CopyTradeVram
LoadTradeDashboardEnd:
.ENDS

; Measure the name then render with the saved style. Refresh the effective
; rating and right align the two numeric fields. Upload to both tile regions.
.BANK 4 SLOT 0
.ORG $7C76
.SECTION "DrawTradeHeading" FORCE
DrawTradeHeading:
    lda.w #$2000
    sta.b tradePlaneSource
    lda.w #$0002
    sta.b tradePixelLayout
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0002
    sta.b tradeTextStyle
    lda.b tradeTextStyle
    pha
    stz.b tradeTextStyle
    stz.b tradeTextX
    stz.b tradeTextY
    jsr.w DrawDashboardName
    pla
    sta.b tradeTextStyle
    lda.b tradeTextX
    lsr a
    lsr a
    lsr a
    sta.b tradeTextX
    lda.w #$0028
    sec
    sbc.b tradeTextX
    sta.b tradeTextX
    jsr.w DrawDashboardName
    jsr.w RateTradeHoldings
    lda.w #$1000
    sta.b tradeTextX
    ldx.w #DrawDashboardRatingSlot
    jsr.w RightAlignTradeText
    lda.w #$0200
    sta.b tradeTextX
    ldx.w #DrawDashboardPeriodSlot
    jsr.w RightAlignTradeText
    lda.w #$4000
    sta.b tradePlaneDest
    stz.b tradePlaneOffset
    lda.w #$2000
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    lda.w #$0000
    sta.b tradePlaneDest
    stz.b tradePlaneOffset
    lda.w #$2000
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    phb
    lda.w #$00ED
    pha
    plb
    lda.w #$0040
    ldx.w #$5B09
    ldy.w #$1F00
    jsr.w CopyTradeVram
    lda.w #$0040
    ldx.w #$5B49
    ldy.w #$1F80
    jsr.w CopyTradeVram
    lda.w #$0040
    ldx.w #$5B09
    ldy.w #$5F00
    jsr.w CopyTradeVram
    lda.w #$0040
    ldx.w #$5B49
    ldy.w #$5F80
    jsr.w CopyTradeVram
    plb
    plb
    lda.w #$002B
    ldx.w #DashboardSprites
    ldy.w #$1804
    mvn $C4,$7E
    lda.w #$0087
    ldx.w #ReportSprites
    ldy.w #$1830
    mvn $C4,$7E
    lda.w #$0580
    sta.b c4PendingTasks
DrawTradeHeadingEnd:
.ENDS

; Install the pointer sequence at C4:C73A and repeat timers.
.BANK 4 SLOT 0
.ORG $7D41
.SECTION "ResetTradePointer" FORCE
ResetTradePointer:
    sep #$30
    lda.b #$AA
    sta.w $1A03
    stz.b tradeSpriteTime
    stz.b tradeSpriteIndex
    lda.b #$3A
    sta.b tradeSpritePtr
    lda.b #$C7
    sta.b $D7
    lda.b #$C4
    sta.b tradeSpriteBank
    lda.b #$69
    sta.w wTradeOamHigh
    lda.b #$08
    sta.b tradeInitialDelay
    sta.b tradeNextDelay
    rts
ResetTradePointerEnd:
.ENDS

; Draw the eight-byte name and title suffix.
.BANK 4 SLOT 0
.ORG $7D90
.SECTION "DrawDashboardName" FORCE
DrawDashboardName:
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    clc
    lda.w wTradeTitle
    and.w #$000F
    adc.w #$00AD
    jsr.w DrawTradeCaption
    rts
DrawDashboardNameEnd:
.ENDS

; Scale effective rating by 135, subtract 21C0 and pass the shifted value
; to the signed formatter.
.BANK 4 SLOT 0
.ORG $7DA9
.SECTION "DrawDashboardRating" FORCE
DrawDashboardRating:
    lda.w #$0127
    jsr.w DrawTradeCaption
    clc
    lda.b tradeTextX
    adc.w #$000A
    sta.b tradeTextX
    lda.w wTradeEffectiveRating
    and.w #$00FF
    ldx.w #$0000
    ldy.w #$0087
    jsr.w MultiplyTradeAmount
    sec
    lda.b marketWork
    sbc.w #$21C0
    sta.b marketWork
    lda.b marketWorkMid
    sbc.w #$0000
    sta.b marketWorkMid
    lda.b $01
    ldx.b marketWorkMid
    txy
    jsr.w DrawTradeSignedValue
    rts
DrawDashboardRatingEnd:
.ENDS

; Print the saved period as two packed bytes and append caption 36.
.BANK 4 SLOT 0
.ORG $7DE0
.SECTION "DrawDashboardPeriod" FORCE
DrawDashboardPeriod:
    lda.w wTradePeriod
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    lda.w #$0002
    ldx.w #$0A00
    jsr.w DrawTradeAmount
    lda.w #$0036
    jsr.w DrawTradeCaption
    rts
DrawDashboardPeriodEnd:
.ENDS
