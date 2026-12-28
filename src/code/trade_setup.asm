; Set palette three for the five tiles of the current third-tab choice.
.BANK 4 SLOT 0
.ORG $BB04
.SECTION "HighlightTradeService" FORCE
HighlightTradeService:
    rep #$30
    jsr.w ResetTradeServices
    lda.b ventureMenu
    and.w #$00FF
    asl a
    tax
    lda.l VentureTabPositions,x
    asl a
    tay
    ldx.w #$0005
HighlightTradeServiceLoop15:
    lda.w #$0C00
    ora.w wTradePile,y
    sta.w wTradePile,y
    iny
    iny
    dex
    bne HighlightTradeServiceLoop15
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
HighlightTradeServiceEnd:
.ENDS

; Clear palette bits on six tile groups.
.BANK 4 SLOT 0
.ORG $BB3D
.SECTION "ResetTradeServices" FORCE
ResetTradeServices:
    ldx.w #$000C
ResetTradeServicesLoop03:
    dex
    dex
    phx
    lda.l VentureTabPositions,x
    asl a
    tay
    ldx.w #$0005
ResetTradeServicesLoop0F:
    lda.w #$E3FF
    and.w wTradePile,y
    sta.w wTradePile,y
    iny
    iny
    dex
    bne ResetTradeServicesLoop0F
    plx
    bne ResetTradeServicesLoop03
    rts
ResetTradeServicesEnd:
.ENDS

; Move left modulo three.
.BANK 4 SLOT 0
.ORG $BB5E
.SECTION "PreviousTradeService" FORCE
PreviousTradeService:
    jsr.w TradeCue1810
    lda.b ventureMenu
    dec a
    bpl PreviousTradeServiceAt0B
    clc
    adc.b #$03
PreviousTradeServiceAt0B:
    sta.b ventureMenu
    jsr.w HighlightTradeService
    rts
PreviousTradeServiceEnd:
.ENDS

; Move right modulo three.
.BANK 4 SLOT 0
.ORG $BB6F
.SECTION "NextTradeService" FORCE
NextTradeService:
    jsr.w TradeCue1810
    lda.b ventureMenu
    inc a
    cmp.b #$03
    bcc NextTradeServiceAt0C
    sbc.b #$03
NextTradeServiceAt0C:
    sta.b ventureMenu
    jsr.w HighlightTradeService
    rts
NextTradeServiceEnd:
.ENDS

; Index zero requires at least one firm in either list.
; Restore markers and refresh the highlight after a nested screen closes.
.BANK 4 SLOT 0
.ORG $BB81
.SECTION "ConfirmTradeService" FORCE
ConfirmTradeService:
    stz.b tradeRepeatTimer
    stz.b c4Tasks
    stz.b $A5
    lda.b ventureMenu
    ora.w wTradeParticipants
    ora.w wTradeQualifiedCount
    bne ConfirmTradeServiceAt14
    jsr.w TradeCue1801
    rts
ConfirmTradeServiceAt14:
    jsr.w TradeCue1810
    lda.b ventureMenu
    asl a
    tax
    jsr (TradeServices,x)
    stz.b $A3
    lda.b #$55
    sta.w $1A02
    jsr.w HighlightTradeService
    stz.b tradeRepeatTimer
    rts
ConfirmTradeServiceEnd:
.ENDS

; Prefer the qualified list when available.
.BANK 4 SLOT 0
.ORG $BBB2
.SECTION "OpenTradeAssociates" FORCE
OpenTradeAssociates:
    lda.w wTradeQualifiedCount
    beq OpenTradeAssociatesAt09
    jsr.w OpenQualifiedFirms
    rts
OpenTradeAssociatesAt09:
    jsr.w OpenParticipants
    rts
OpenTradeAssociatesEnd:
.ENDS

; Discard the dispatch return before leaving the tab.
.BANK 4 SLOT 0
.ORG $BBCA
.SECTION "ReturnFromTradeServices" FORCE
ReturnFromTradeServices:
    pla
    pla
    rts
ReturnFromTradeServicesEnd:
.ENDS

; Request 1 loads 128 bytes from EF:2FC0. The copy starts at the
; holdings bits and extends beyond the last named trade field.
; Other requests take the normal setup path.
.BANK 4 SLOT 0
.ORG $BBD9
.SECTION "InitTradeVenture" FORCE
InitTradeVenture:
    sep #$30
    lda.w wTradeRequest
    cmp.b #$01
    bne PrepareTradeVenture
    rep #$30
    lda.w #$007F
    ldx.w #$2FC0
    ldy.w #wTradeHoldings
    mvn $EF,$7E
    brl StartTradeCalendar
InitTradeVentureEnd:
.ENDS

; Install the dashboard and load the player and location portraits.
; Resolve the area, partner range and opening question.
.BANK 4 SLOT 0
.ORG $BBF3
.SECTION "PrepareTradeVenture" FORCE
PrepareTradeVenture:
    jsr.w InitTradeDashboard
    lda.b #$0F
    sta.w wTradePanelBand
    lda.b #$40
    sta.w wTradePanelLines
    rep #$30
    jsr.w InitVentureChoice
    lda.w #$0400
    ldx.w #$6000
    ldy.w #$3400
    jsr.w CopyTradeVram
    lda.w $F001
    ldy.w #$000C
    jsr.w CopyTradePortraitPalette
    lda.w #$0001
    ldx.w $F001
    ldy.w #$4000
    jsr.w BuildTradePortrait
    lda.w wTradeLocation
    and.w #$00FF
    asl a
    asl a
    tax
    phx
    lda.l $EF0882,x
    and.w #$00FF
    pha
    ldy.w #$000D
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4080
    jsr.w BuildTradePortrait
    lda.w #$1C00
    ldx.w #$4000
    ldy.w #$6000
    jsr.w CopyTradeVram
    lda.w #$2000
    sta.b tradePlaneSource
    lda.w #$0000
    sta.b tradePlaneDest
    lda.w #$0002
    sta.b tradePixelLayout
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0002
    sta.b tradeTextStyle
    lda.w #$0200
    sta.b tradeTextX
    stz.b tradeTextY
    plx
    lda.l $EF0883,x
    and.w #$00FF
    sta.b ventureArea
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l romTradeAreas+$4,x
    jsr.w DrawTradeName10
    lda.w #$0141
    jsr.w DrawTradeCaption
    lda.w #$0360
    sta.b tradeTextX
    lda.w #$0137
    jsr.w DrawTradeCaption
    lda.w #$0390
    sta.b tradeTextX
    lda.w #$0138
    jsr.w DrawTradeCaption
    stz.b tradePlaneOffset
    lda.w #$2000
    sta.b tradePlaneLimit
    lda.w #$0580
    sta.b c4PendingTasks
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w DrainTradePlanes
    ldx.b ventureArea
    lda.l $EF28E0,x
    sta.b ventureStart
    sec
    lda.l $EF28E1,x
    sbc.l $EF28E0,x
    sta.b ventureCount
    stz.b $25
    stz.b $27
    stz.b ventureMenu
    stz.b $29
    lda.b #$1C
    sta.w $1804
    lda.b #$30
    sta.w $1805
    lda.b #$00
    sta.w $1806
    lda.b #$28
    sta.w $1807
    lda.b #$CC
    sta.w $1808
    lda.b #$30
    sta.w $1809
    lda.b #$04
    sta.w $180A
    lda.b #$2A
    sta.w $180B
    lda.b #$9C
    sta.w $180C
    lda.b #$30
    sta.w $180D
    lda.b #$08
    sta.w $180E
    lda.b #$2C
    sta.w $180F
    lda.b #$69
    sta.w wTradeOamHigh
    lda.b #$81
    sta.l NMITIMEN
    jsr.w WaitTradeFrame
    jsr.w FadeTradeIn
    rep #$30
PrepareTradeVentureEnd:
.ENDS

; A tests the highlighted response, B leaves without starting the period.
; Horizontal input toggles both choices.
.BANK 4 SLOT 0
.ORG $BD26
.SECTION "ConfirmTradeVenture" FORCE
ConfirmTradeVenture:
    lda.w #$8380
    jsr.w WaitTradeButtons
    bit.w #$0080
    bne SetTradeHome
    bit.w #$8000
    bne ConfirmTradeVentureAt1B
    jsr.w TradeCue1810
    jsr.w ToggleVentureChoice
    jsr.w WaitTradeTransfer
    bra ConfirmTradeVenture
ConfirmTradeVentureAt1B:
    jsr.w TradeCue1805
    brl ReturnTradeVenture
ConfirmTradeVentureEnd:
.ENDS

; Check the tile palette and store the low five bits of FA95.
.BANK 4 SLOT 0
.ORG $BD47
.SECTION "SetTradeHome" FORCE
SetTradeHome:
    lda.w $611C
    and.w #$1C00
    beq ConfirmTradeVentureAt1B
    jsr.w TradeCue1804
    jsr.w InitVentureChoice
    lda.w wTradeHome
    and.w #$FFE0
    ora.b ventureArea
    sta.w wTradeHome
    jsr.w WaitTradeTransfer
SetTradeHomeEnd:
.ENDS

; Start at title one and partner zero. Cycle through fourteen suffixes
; and overlay the second rendering at the same X.
.BANK 4 SLOT 0
.ORG $BD63
.SECTION "SelectTradeTitle" FORCE
SelectTradeTitle:
    lda.w #$0001
    sta.b ventureTitle
    stz.b ventureMenu
    lda.w #$4048
    sta.w $1828
    lda.w #$40A0
    sta.w $182C
    lda.b $A3
    and.w #$FF00
    ora.w #$0050
    sta.b $A3
SelectTradeTitleLoop1D:
    jsr.w ClearVentureCaption
    lda.w #$0200
    sta.b tradeTextX
    lda.w #$0144
    jsr.w DrawTradeCaption
    lda.w #$0320
    sta.b tradeTextX
    lda.w #$F300
    ldx.w #$087E
    jsr.w DrawTradeString
    lda.b tradeTextX
    pha
    clc
    lda.b ventureTitle
    adc.w #$00AD
    jsr.w DrawTradeCaption
    pla
    sta.b tradeTextX
    lda.w #$0004
    sta.b tradeTextStyle
    clc
    lda.b ventureTitle
    adc.w #$00AD
    jsr.w DrawTradeCaption
    lda.w #$0002
    sta.b tradeTextStyle
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    lda.w #$8380
    jsr.w WaitTradeButtons
    bit.w #$0080
    bne SelectInitialPartner
    bit.w #$8000
    bne SelectTradeTitleAtA5
    bit.w #$0100
    bne SelectTradeTitleAt92
    lda.b ventureTitle
    bne SelectTradeTitleAt89
    lda.w #$000E
SelectTradeTitleAt89:
    dec a
    sta.b ventureTitle
    jsr.w TradeCue1810
    brl SelectTradeTitleLoop1D
SelectTradeTitleAt92:
    lda.b ventureTitle
    inc a
    cmp.w #$000E
    bcc SelectTradeTitleAt9D
    lda.w #$0000
SelectTradeTitleAt9D:
    sta.b ventureTitle
    jsr.w TradeCue1810
    brl SelectTradeTitleLoop1D
SelectTradeTitleAtA5:
    jsr.w TradeCue1805
    brl ReturnTradeVenture
SelectTradeTitleEnd:
.ENDS

; Save title in FA94 low nibble. Preview each available partner.
; B returns to the title selector.
.BANK 4 SLOT 0
.ORG $BE0E
.SECTION "SelectInitialPartner" FORCE
SelectInitialPartner:
    jsr.w TradeCue1804
    lda.w wTradeTitle
    and.w #$FFF0
    ora.b ventureTitle
    sta.w wTradeTitle
    jsr.w ClearVentureCaption
    lda.w #$0200
    sta.b tradeTextX
    lda.w #$0143
    jsr.w DrawTradeCaption
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b ventureCount
    cmp.w #$0002
    bcs SelectInitialPartnerAt40
    lda.w #$00FF
    trb.b $A3
    lda.w #$AA55
    sta.w $1A02
SelectInitialPartnerAt40:
    lda.w #$3C90
    sta.w $1828
    lda.w #$3CB0
    sta.w $182C
SelectInitialPartnerLoop4C:
    clc
    lda.b ventureStart
    adc.b ventureMenu
    tax
    lda.l $EF27E0,x
    pha
    ldy.w #$000E
    jsr.w CopyTradePortraitPalette
    plx
    lda.w #$0001
    ldy.w #$4100
    jsr.w BuildTradePortrait
    lda.w #$4000
    sta.b tradeSource
    lda.w #$6000
    sta.b tradeDestination
    lda.w #$0800
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    lda.w #$0080
    tsb.b c4PendingTasks
    jsr.w WaitTradeFrame
    lda.w #$55A9
    sta.w wTradeOamHigh
    lda.w #$8380
    jsr.w WaitTradeButtons
    bit.w #$0080
    bne AcceptInitialPartner
    bit.w #$8000
    bne SelectInitialPartnerAtBD
    bit.w #$0100
    bne SelectInitialPartnerAtAC
    lda.b ventureMenu
    bne SelectInitialPartnerAtA4
    lda.b ventureCount
SelectInitialPartnerAtA4:
    dec a
    sta.b ventureMenu
    jsr.w TradeCue1810
    bra SelectInitialPartnerLoop4C
SelectInitialPartnerAtAC:
    lda.b ventureMenu
    inc a
    cmp.b ventureCount
    bcc SelectInitialPartnerAtB6
    lda.w #$0000
SelectInitialPartnerAtB6:
    sta.b ventureMenu
    jsr.w TradeCue1810
    bra SelectInitialPartnerLoop4C
SelectInitialPartnerAtBD:
    jsr.w TradeCue1805
    lda.w #$0069
    sta.w wTradeOamHigh
    brl SelectTradeTitle
SelectInitialPartnerEnd:
.ENDS

; Store partner in FA96, fade out and disable NMI and HDMA.
.BANK 4 SLOT 0
.ORG $BED7
.SECTION "AcceptInitialPartner" FORCE
AcceptInitialPartner:
    jsr.w TradeCue1804
    lda.w #$00FF
    trb.w wTradePartner
    clc
    lda.b ventureStart
    adc.b ventureMenu
    tax
    lda.l $EF27E0,x
    and.w #$00FF
    tsb.w wTradePartner
    jsr.w FadeTradeOut
    sep #$30
    lda.b #$00
    sta.l NMITIMEN
    sta.l HDMAEN
AcceptInitialPartnerEnd:
.ENDS

; Set the period word to one.
.BANK 4 SLOT 0
.ORG $BEFF
.SECTION "StartTradeCalendar" FORCE
StartTradeCalendar:
    rep #$30
    lda.w #$0001
    sta.w wTradePeriod
StartTradeCalendarEnd:
.ENDS

; Return with word registers.
.BANK 4 SLOT 0
.ORG $BF07
.SECTION "ReturnTradeVenture" FORCE
ReturnTradeVenture:
    rts
ReturnTradeVentureEnd:
.ENDS

; Prepare the next 1024-byte caption strip.
.BANK 4 SLOT 0
.ORG $BF08
.SECTION "ClearVentureCaption" FORCE
ClearVentureCaption:
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    rts
ClearVentureCaptionEnd:
.ENDS

; Clear title row and invert three tile attributes.
.BANK 4 SLOT 0
.ORG $BF15
.SECTION "InitVentureChoice" FORCE
InitVentureChoice:
    ldx.w #$0040
InitVentureChoiceLoop03:
    dex
    dex
    stz.w wTradePileMid,x
    bne InitVentureChoiceLoop03
    ldx.w #$0003
    bra ToggleVentureChoiceAt03
InitVentureChoiceEnd:
.ENDS

; Toggle both three-word options before uploading the highlight region.
.BANK 4 SLOT 0
.ORG $BF24
.SECTION "ToggleVentureChoice" FORCE
ToggleVentureChoice:
    ldx.w #$0006
ToggleVentureChoiceAt03:
    ldy.w #$011C
ToggleVentureChoiceLoop06:
    lda.w wTradePile,y
    eor.w #$0C00
    sta.w wTradePile,y
    iny
    iny
    dex
    bne ToggleVentureChoiceLoop06
    lda.w #$60D0
    sta.b tradeSource
    lda.w #$3468
    sta.b tradeDestination
    lda.w #$0080
    sta.b tradeLength
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
    rep #$30
    rts
ToggleVentureChoiceEnd:
.ENDS
