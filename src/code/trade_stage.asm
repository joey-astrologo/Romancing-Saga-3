; Reset PPU and sprites. Address BG registers through D=2100 and
; configure HDMA channels 0..5 through D=4300. Initially enable 0..4.
.BANK 4 SLOT 0
.ORG $77A1
.SECTION "InitNegotiationDisplay" FORCE
InitNegotiationDisplay:
    jsr.w ResetTradeDisplay
    jsr.w HideTradeSprites
    rep #$20
    phd
    lda.w #$2100
    tcd
    ldx.b #$0A
    stx.b $01
    ldx.b #$64
    stx.b $09
    ldx.b #$02
    stx.b $0B
    lda.w #$4300
    tcd
    ldx.b #$04
    stx.b $00
    ldx.b #$05
    stx.b $01
    lda.w #$A841
    sta.b $02
    ldx.b #$7E
    stx.b $04
    ldx.b #$42
    stx.b $10
    ldx.b #$0E
    stx.b $11
    lda.w #$C7E0
    sta.b $12
    ldx.b #$C4
    stx.b $14
    ldx.b #$7E
    stx.b $17
    ldx.b #$42
    stx.b $20
    ldx.b #$10
    stx.b $21
    lda.w #$C7E7
    sta.b $22
    ldx.b #$C4
    stx.b $24
    ldx.b #$7E
    stx.b $27
    ldx.b #$02
    stx.b $30
    ldx.b #$0F
    stx.b $31
    lda.w #$A860
    sta.b $32
    ldx.b #$7E
    stx.b $34
    ldx.b #$01
    stx.b $40
    ldx.b #$2C
    stx.b $41
    lda.w #$C815
    sta.b $42
    ldx.b #$C4
    stx.b $44
    ldx.b #$00
    stx.b $50
    ldx.b #$32
    stx.b $51
    lda.w #$C815
    sta.b $52
    ldx.b #$C4
    stx.b $54
    pld
    ldx.b #$1F
    stx.b tradeHdma
InitNegotiationDisplayEnd:
.ENDS

; Install the line schedule, fill VRAM and unpack ED:0000 to 7E:2000.
; Split tiles and maps between VRAM, palette, grid and pile buffers.
.BANK 4 SLOT 0
.ORG $7831
.SECTION "LoadNegotiationTiles" FORCE
LoadNegotiationTiles:
    rep #$30
    lda.w #$0031
    ldx.w #$C7AE
    ldy.w #$A841
    mvn $C4,$7E
    lda.w #$0000
    ldx.w #$C738
    tay
    jsr.w FillTradeVram
    lda.w #$7EED
    ldx.w #$0000
    ldy.w #$2000
    jsr.w UnpackSharedStream
    lda.w #$2000
    ldx.w #$2000
    ldy.w #$4000
    jsr.w CopyTradeVram
    lda.w #$2000
    ldx.w #$4000
    ldy.w #$2000
    jsr.w CopyTradeVram
    lda.w #$1000
    ldx.w #$6000
    ldy.w #$7000
    jsr.w CopyTradeVram
    lda.w #$0800
    ldx.w #$7000
    ldy.w #$6800
    jsr.w CopyTradeVram
    lda.w #$0200
    ldx.w #$7800
    ldy.w #$7800
    jsr.w CopyTradeVram
    lda.w #$01C0
    ldx.w #$7A00
    ldy.w #$7C00
    jsr.w CopyTradeVram
    lda.w #$01BF
    ldx.w #$7A00
    ldy.w #$A873
    mvn $7E,$7E
    lda.w #$01FF
    ldx.w #$7F80
    ldy.w #$1400
    mvn $7E,$7E
    lda.w #$07FF
    ldx.w #$7000
    ldy.w #$6000
    mvn $7E,$7E
    stz.b tradeLayer1X
    stz.b tradeLayer2X
    stz.b tradeLayer3X
    stz.b tradeLayer3Y
    lda.w #$059C
    sta.b c4PendingTasks
    jsr.w PrepareTradeBands
LoadNegotiationTilesEnd:
.ENDS

; Upload text and masks separately, then names and labels in the second layout.
.BANK 4 SLOT 0
.ORG $78D1
.SECTION "DrawNegotiationLayers" FORCE
DrawNegotiationLayers:
    lda.w #$2000
    ldx.w #$C738
    ldy.w #$2000
    jsr.w FillTradeRam
    lda.w #$2000
    sta.b tradePlaneSource
    lda.w #$3000
    sta.b tradePlaneDest
    lda.w #$0000
    sta.b tradePixelLayout
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0002
    sta.b tradeTextStyle
    lda.w #$0007
    ldx.w #$000D
    jsr.w DrawTradeLabelRange
    stz.b tradePlaneOffset
    lda.w #$1000
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    lda.w #$FFFF
    sta.w wTradePixelsNext
    sta.w $200A
    sta.w $200C
    sta.w $200E
    lda.w #$0FEF
    ldx.w #$2000
    ldy.w #$2010
    mvn $7E,$7E
    stz.b tradePlaneOffset
    lda.w #$1000
    sta.b tradePlaneLimit
    lda.w #$0002
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    lda.w #$2000
    ldx.w #$C738
    ldy.w #$2000
    jsr.w FillTradeRam
    lda.w #$2000
    sta.b tradePlaneSource
    lda.w #$0000
    sta.b tradePlaneDest
    lda.w #$0002
    sta.b tradePixelLayout
    jsr.w DrawBidNames
    jsr.w DrainTradePlanes
    stz.b tradeElapsed
    lda.b tradeIntensity
    and.w #$FF00
    ora.w #$0001
    sta.b tradeIntensity
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.w #$0000
    ldx.w #$0007
    jsr.w DrawTradeLabelRange
    lda.w #$AA43
    sta.b tradeSide
    jsr.w InitTradeCoins
    lda.w #$0002
    sta.b tradeTextStyle
    jsr.w TradeFirstBid
    lda.w #$00FF
    trb.b tradeUpdate
    jsr.w TradeSecondBid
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
    plb
    plb
DrawNegotiationLayersEnd:
.ENDS

; Start the gauge at half. Load two independent blocking masks selected
; by firm and owner records. Clear the one-use bitmap.
.BANK 4 SLOT 0
.ORG $79BA
.SECTION "InitNegotiationState" FORCE
InitNegotiationState:
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$8000
    sta.b tradeGauge
    lda.w #$A0F0
    sta.w $1820
    lda.w #$B02E
    sta.w $1822
    lda.w #$C0F0
    sta.w $1824
    lda.w #$302E
    sta.w $1826
    stz.w wTradeOnce
    stz.w $A112
    stz.w $A114
    stz.w $A116
    lda.w wTradeFirm
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF0A8D,x
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l $EF1FE0,x
    sta.w wTradeBlocked
    lda.l $EF1FE2,x
    sta.w $A102
    lda.l $EF1FE4,x
    sta.w $A104
    lda.l $EF1FE6,x
    sta.w $A106
    lda.w wTradeRival
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2AEA,x
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l $EF1FE0,x
    sta.w wTradeDelayed
    lda.l $EF1FE2,x
    sta.w $A10A
    lda.l $EF1FE4,x
    sta.w $A10C
    lda.l $EF1FE6,x
    sta.w $A10E
    jsr.w InitTradeLossMarkers
InitNegotiationStateEnd:
.ENDS

; Initialize the pointer, delays and sound service. Schedule the opening
; notice, animate coins and fade in.
.BANK 4 SLOT 0
.ORG $7A50
.SECTION "StartBidAnimation" FORCE
StartBidAnimation:
    sep #$30
    stz.w wTradeLocked
    jsr.w ClearTradeSupport
    stz.w wTradeEffects
    stz.b tradeNudge
    stz.b tradeSpriteTime
    stz.b tradeSpriteIndex
    lda.b #$40
    sta.b tradeSpritePtr
    lda.b #$C7
    sta.b $D7
    lda.b #$C4
    sta.b tradeSpriteBank
    stz.b gridAfter
    stz.b gridColumn
    stz.b gridRow
    ldx.b #$0B
StartBidAnimationLoop25:
    dex
    stz.w $AA34,x
    bne StartBidAnimationLoop25
    lda.b #$0A
    sta.b tradeInitialDelay
    lda.b #$04
    sta.b tradeNextDelay
    lda.b #$81
    sta.l NMITIMEN
    jsr.w WaitTradeCommand
    lda.b #$F0
    jsr.w SendTradeCommand
    jsr.w WaitTradeCommand
    lda.b #$81
    ldx.b #$00
    ldy.b #$FF
    jsr.w SendTradeCommand
    jsr.w WaitTradeCommand
    lda.b #$10
    ldx.b #$42
    jsr.w SendTradeCommand
    lda.b #$02
    jsr.w ShowTradeNotice
    jsr.w TickTradeCoins
    jsr.w FadeTradeIn
StartBidAnimationEnd:
.ENDS

; Update actions and timers. Process button bits until none remain.
.BANK 4 SLOT 0
.ORG $7AB2
.SECTION "TickBidAnimation" FORCE
TickBidAnimation:
    jsr.w TryFirstBid
    jsr.w TrySecondBid
    jsr.w UpdateBidTimers
    jsr.w WaitTradeFrame
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
    lda.b tradeResult
    beq TickBidAnimationAt1D
    jsr.w FinishBidAnimation
TickBidAnimationAt1D:
    jsr.w NextC4Task
    beq TickBidAnimation
    jsr (TradeAnimationButtons-10,x)
    bra TickBidAnimationAt1D
TickBidAnimationEnd:
.ENDS

; Center rival and player in styles 44 and 42 using the same callbacks.
.BANK 4 SLOT 0
.ORG $7AF1
.SECTION "DrawBidNames" FORCE
DrawBidNames:
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0044
    sta.b tradeTextStyle
    lda.w #$0080
    sta.b tradeTextX
    stz.b tradeTextY
    ldx.w #DrawBidRivalNameSlot
    jsr.w CenterTradeText
    lda.w #$0180
    sta.b tradeTextX
    ldx.w #DrawBidPlayerNameSlot
    jsr.w CenterTradeText
    lda.w #$0042
    sta.b tradeTextStyle
    lda.w #$0080
    sta.b tradeTextX
    ldx.w #DrawBidRivalNameSlot
    jsr.w CenterTradeText
    lda.w #$0180
    sta.b tradeTextX
    ldx.w #DrawBidPlayerNameSlot
    jsr.w CenterTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    rts
DrawBidNamesEnd:
.ENDS

; Draw the reference firm for the rival.
.BANK 4 SLOT 0
.ORG $7B36
.SECTION "DrawBidRivalName" FORCE
DrawBidRivalName:
    lda.w wTradeFirm
    jsr.w TradeRivalReference
    jsr.w DrawTradeFirmName
    rts
DrawBidRivalNameEnd:
.ENDS

; Draw player name and the title chosen by FA94.
.BANK 4 SLOT 0
.ORG $7B42
.SECTION "DrawBidPlayerName" FORCE
DrawBidPlayerName:
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    lda.w wTradeTitle
    and.w #$000F
    clc
    adc.w #$00AD
    jsr.w DrawTradeCaption
    rts
DrawBidPlayerNameEnd:
.ENDS

; Settle, remove the two-byte local return with two byte pulls, then
; fade out and disable interrupts and DMA before returning to the caller.
.BANK 4 SLOT 0
.ORG $7B59
.SECTION "FinishBidAnimation" FORCE
FinishBidAnimation:
    jsr.w SettleTradeBid
    pla
    pla
    jsr.w FadeTradeOut
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    rts
FinishBidAnimationEnd:
.ENDS
