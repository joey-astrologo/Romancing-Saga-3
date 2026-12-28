; Replace low byte of the field notice then OR record word.
.BANK 4 SLOT 0
.ORG $21D0
.SECTION "TradeSetPeriodMessage" FORCE
TradeSetPeriodMessage:
    lda.b $08
    asl a
    asl a
    tax
    lda.w #$00FF
    trb.w $1316
    lda.l $EF0902,x
    tsb.w $1316
    rts
TradeSetPeriodMessageEnd:
.ENDS

; Set a bit relative to F000 using a word index.
.BANK 4 SLOT 0
.ORG $21E3
.SECTION "TradeSetPartyBit" FORCE
TradeSetPartyBit:
    lda.w #$F000
    sta.b tradeWriteBits
    lda.b $08
    asl a
    asl a
    tax
    lda.l $EF0902,x
    tay
    jsr.w TradeSetBit16
    rts
TradeSetPartyBitEnd:
.ENDS

; Clear a bit relative to F000.
.BANK 4 SLOT 0
.ORG $21F6
.SECTION "TradeClearPartyBit" FORCE
TradeClearPartyBit:
    lda.w #$F000
    sta.b tradeWriteBits
    lda.b $08
    asl a
    asl a
    tax
    lda.l $EF0902,x
    tay
    jsr.w TradeClearBit16
    rts
TradeClearPartyBitEnd:
.ENDS

; Snapshot PPU vertical position and frame difference under
; DBR=00, then wait for interrupt. Restore caller registers.
.BANK 4 SLOT 0
.ORG $4187
.SECTION "WaitTradeFrame" FORCE
WaitTradeFrame:
    php
    phb
    phd
    rep #$30
    pha
    phx
    phy
    lda.w #$0A00
    tcd
    sec
    lda.b $84
    sbc.b $82
    dec a
    xba
    sta.b $80
    lda.b $84
    inc a
    sta.b $82
    sep #$30
    lda.b #$00
    pha
    plb
    lda.w $2137
    lda.w $213F
    lda.w $213D
    sta.b $80
    lda.w $213D
    and.b #$01
    clc
    adc.b $81
    sta.b $81
    lda.b $94
    beq SleepUntilTradeFrame
    lda.b #$80
    sta.w $2100
    lda.b #$40
DelayTradeBrightness:
    dec a
    bne DelayTradeBrightness
    lda.b #$0F
    sta.w $2100
SleepUntilTradeFrame:
    wai
    rep #$30
    ply
    plx
    pla
    pld
    plb
    plp
    rts
WaitTradeFrameEnd:
.ENDS

; Increment the alternate counter before WAI.
.BANK 4 SLOT 0
.ORG $41D9
.SECTION "WaitTradeCountedFrame" FORCE
WaitTradeCountedFrame:
    php
    phb
    phd
    rep #$30
    pha
    phx
    phy
    lda.w #$0A00
    tcd
    inc.b $86
    wai
    rep #$30
    ply
    plx
    pla
    pld
    plb
    plp
    rts
WaitTradeCountedFrameEnd:
.ENDS

; Use initial subpage three for inactive sessions, then
; rebuild lists and reset subpage to zero.
.BANK 4 SLOT 0
.ORG $9754
.SECTION "OpenTradeReportTab" FORCE
OpenTradeReportTab:
    lda.w wTradeActive
    bne PrepareTradeReports
    lda.b #$03
    sta.b $2A
    jsr.w EnterTradeReport
PrepareTradeReports:
    jsr.w BuildTradeGroups
    jsr.w BuildTradeTactics
    jsr.w BuildTradeAreaReport
    jsr.w BuildTradeProductReport
    stz.b $2A
    jsr.w HighlightTradeReport
OpenTradeReportTabEnd:
.ENDS

; Wait and consume the report tab input bits.
.BANK 4 SLOT 0
.ORG $9771
.SECTION "PollTradeReportTab" FORCE
PollTradeReportTab:
    jsr.w WaitTradeFrame
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
DispatchTradeReport:
    jsr.w NextC4Task
    beq PollTradeReportTab
    jsr (TradeReportButtons-10,x)
    bra DispatchTradeReport
PollTradeReportTabEnd:
.ENDS

; Initialize a separate selector at 28.
.BANK 4 SLOT 0
.ORG $BACC
.SECTION "OpenTradeThirdTab" FORCE
OpenTradeThirdTab:
    rep #$30
    sep #$30
    stz.b $28
    jsr.w HighlightTradeService
OpenTradeThirdTabEnd:
.ENDS

; Read input through the same one-based bit dispatcher.
.BANK 4 SLOT 0
.ORG $BAD5
.SECTION "PollTradeThirdTab" FORCE
PollTradeThirdTab:
    jsr.w WaitTradeFrame
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
DispatchTradeThirdTab:
    jsr.w NextC4Task
    beq PollTradeThirdTab
    jsr (TradeThirdButtons-10,x)
    bra DispatchTradeThirdTab
PollTradeThirdTabEnd:
.ENDS

; Field session. Near call owns the saved context.
.BANK 4 SLOT 0
.ORG $0000
.SECTION "EnterTradeEngine" FORCE
EnterTradeEngine:
    jsr.w SaveAndInstallC4Handlers
TradeReturnLong:
    rtl
EnterTradeEngineEnd:
.ENDS

; External long-call stub to 77A1.
.BANK 4 SLOT 0
.ORG $0004
.SECTION "TradeServiceOne" FORCE
TradeServiceOne:
    jsr.w InitNegotiationDisplay
    rtl
TradeServiceOneEnd:
.ENDS

; External long-call stub to 0527.
.BANK 4 SLOT 0
.ORG $0008
.SECTION "TradeServiceTwo" FORCE
TradeServiceTwo:
    jsr.w UnpackSharedStream
    rtl
TradeServiceTwoEnd:
.ENDS

; Wide Y bit index. Address in A8, little-endian bit order.
.BANK 4 SLOT 0
.ORG $0022
.SECTION "TradeTestBit16" FORCE
TradeTestBit16:
    tya
    and.w #$0007
    tax
    tya
    lsr a
    lsr a
    lsr a
    tay
    lda.l TradeBitMasks,x
    and.w #$00FF
    and (tradeReadBits),y
    rts
TradeTestBit16End:
.ENDS

; Update low byte through AA and preserve the adjacent byte.
.BANK 4 SLOT 0
.ORG $0036
.SECTION "TradeSetBit16" FORCE
TradeSetBit16:
    tya
    and.w #$0007
    tax
    tya
    lsr a
    lsr a
    lsr a
    tay
    lda.l TradeBitMasks,x
    and.w #$00FF
    ora (tradeWriteBits),y
    sta (tradeWriteBits),y
    rts
TradeSetBit16End:
.ENDS

; Clear bit in word using complement of the byte mask.
.BANK 4 SLOT 0
.ORG $004C
.SECTION "TradeClearBit16" FORCE
TradeClearBit16:
    tya
    and.w #$0007
    tax
    tya
    lsr a
    lsr a
    lsr a
    tay
    lda.l TradeBitMasks,x
    and.w #$00FF
    eor.w #$FFFF
    and (tradeWriteBits),y
    sta (tradeWriteBits),y
    rts
TradeClearBit16End:
.ENDS

; Byte-width variant. X and Y are scratch.
.BANK 4 SLOT 0
.ORG $0065
.SECTION "TradeTestBit8" FORCE
TradeTestBit8:
    tya
    and.b #$07
    tax
    tya
    lsr a
    lsr a
    lsr a
    tay
    lda.l TradeBitMasks,x
    and (tradeReadBits),y
    rts
TradeTestBit8End:
.ENDS

; Set bit indexed by Y through AA.
.BANK 4 SLOT 0
.ORG $0075
.SECTION "TradeSetBit8" FORCE
TradeSetBit8:
    tya
    and.b #$07
    tax
    tya
    lsr a
    lsr a
    lsr a
    tay
    lda.l TradeBitMasks,x
    ora (tradeWriteBits),y
    sta (tradeWriteBits),y
    rts
TradeSetBit8End:
.ENDS

; Clear bit indexed by Y through AA.
.BANK 4 SLOT 0
.ORG $0087
.SECTION "TradeClearBit8" FORCE
TradeClearBit8:
    tya
    and.b #$07
    tax
    tya
    lsr a
    lsr a
    lsr a
    tay
    lda.l TradeBitMasks,x
    eor.b #$FF
    and (tradeWriteBits),y
    sta (tradeWriteBits),y
    rts
TradeClearBit8End:
.ENDS

; Visit all 256 firms. Combine owner ID with possession in
; bit 7 and append held IDs. Copy flags from 16-byte records.
.BANK 4 SLOT 0
.ORG $0C7F
.SECTION "RebuildTradeHoldings" FORCE
RebuildTradeHoldings:
    rep #$30
    lda.w #$FFFF
    sta.w wTradeOwnedIDs
    lda.w #$00FE
    ldx.w #$0E20
    ldy.w #$0E21
    mvn $7E,$7E
    stz.w $1020
    lda.w #$00FE
    ldx.w #$1020
    ldy.w #$1021
    mvn $7E,$7E
    sep #$30
    lda.b #$00
    tax
ReadTradeOwner:
    phx
    pha
    rep #$30
    jsr.w FindTradeOwner
    sep #$30
    ply
    phy
    sta.w wTradeOwners,y
    rep #$30
    lda.w #wTradeHoldings
    sta.b tradeReadBits
    jsr.w TradeTestBit16
    sep #$30
    beq ReadTradeFirmFlags
    ply
    plx
    lda.w wTradeOwners,y
    ora.b #$80
    sta.w wTradeOwners,y
    tya
    sta.w wTradeOwnedIDs,x
    inx
    phx
    phy
ReadTradeFirmFlags:
    pla
    pha
    rep #$30
    and.w #$00FF
    tay
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.l $EF0A86,x
    sta.w wTradeFirmFlags,y
    sep #$30
    pla
    plx
    inc a
    bne ReadTradeOwner
RebuildTradeHoldingsEnd:
.ENDS

; Store count and round up to complete rows of three with
; at least nine cells.
.BANK 4 SLOT 0
.ORG $0CF1
.SECTION "SizeOwnedFirmList" FORCE
SizeOwnedFirmList:
    rep #$31
    txa
    adc.w #$0002
    sta.l WRDIVL
    sep #$30
    lda.b #$03
    sta.l WRDIVB
    stx.w wTradeOwnedCount
    jsr.w EmptyC4Task
    lda.l RDDIVL
    asl a
    adc.l RDDIVL
    cmp.b #$09
    bcs StoreTradeListSize
    lda.b #$09
StoreTradeListSize:
    sta.w $AA33
    rts
SizeOwnedFirmListEnd:
.ENDS

; Clear the previous result after the C4 vectors are installed.
.BANK 4 SLOT 0
.ORG $BF8A
.SECTION "BeginTradeSession" FORCE
BeginTradeSession:
    jsr.w WaitTradeCommand
    lda.b #$70
    ldx.w #$0002
    jsr.w SendTradeCommand
    stz.w wTradeResult
BeginTradeSessionEnd:
.ENDS

; Initial session uses BBD9. Zero afterward exits immediately.
.BANK 4 SLOT 0
.ORG $BF98
.SECTION "CheckTradePeriod" FORCE
CheckTradePeriod:
    rep #$30
    lda.w wTradePeriod
    bne RefreshTradeSession
    jsr.w InitTradeVenture
    lda.w wTradePeriod
    bne RefreshTradeSession
    sep #$30
    jsr.w ExitTradeSession
CheckTradePeriodEnd:
.ENDS

; Rebuild firm lists. Inactive path calls the RTL at 0003.
.BANK 4 SLOT 0
.ORG $BFAC
.SECTION "RefreshTradeSession" FORCE
RefreshTradeSession:
    sep #$30
    lda.b #$01
    sta.w wTradeActive
    lda.b #$01
    sta.b $2C
    jsr.w RebuildTradeHoldings
    jsr.w PrepareTradeRatings
    jsr.w BuildTradeClusters
    jsr.w BuildTradePrices
    jsr.w BuildFirmValues
    lda.w wTradeActive
    bne PaintTradeSession
    jsr.w UpdateTradeEconomy
    jsr.w PrepareTradeRatings
    jsl.l TradeReturnLong
RefreshTradeSessionEnd:
.ENDS

; Prepare transfer requests. Restore tab from selection bits
; 3 and 4 and re-enable NMI.
.BANK 4 SLOT 0
.ORG $BFD5
.SECTION "PaintTradeSession" FORCE
PaintTradeSession:
    jsr.w BuildTradeAreaReport
    jsr.w InitTradeDashboard
    rep #$30
    jsr.w BuildTradeRanking
    jsr.w ListTradeParticipants
    jsr.w SumParticipantFunds
    jsr.w SumParticipantAssets
    jsr.w ListQualifiedFirms
    jsr.w SumQualifiedAssets
    lda.w #$2000
    sta.b $CC
    lda.w #$4000
    sta.b $CE
    lda.w #$0002
    sta.b $C7
    lda.w #$0002
    sta.b $C9
    lda.w #$0002
    sta.b $C3
    jsr.w DrawTradeSummary
    stz.b $D0
    lda.w #$1F00
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    lda.w #$0000
    sta.b $CE
    stz.b $D0
    lda.w #$1F00
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    stz.b $96
    stz.b $98
    stz.b $9A
    stz.b $9C
    sep #$30
    lda.w wTradeSelection
    and.b #$18
    lsr a
    lsr a
    lsr a
    sta.b tradeTab
    jsr.w HighlightTradeTab
    lda.b #$81
    sta.l NMITIMEN
    jsr.w WaitTradeFrame
PaintTradeSessionEnd:
.ENDS

; Skip introduction on return from a negotiation.
.BANK 4 SLOT 0
.ORG $C04E
.SECTION "ShowTradeIntroduction" FORCE
ShowTradeIntroduction:
    lda.w wTradeResult
    bne EndTradeIntro
    rep #$30
    lda.w #$0002
    sta.b $C9
    jsr.w ClearTradeSummary
    lda.w #$0200
    sta.b tradeTextX
    stz.b tradeTextY
    clc
    lda.w $1316
    and.w #$00FF
    adc.w #$011B
    jsr.w DrawTradeCaption
    lda.w #$0400
    sta.b $D0
    lda.w #$0800
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w WaitTradeFrame
    jsr.w FadeTradeIn
    lda.w #$003C
    jsr.w WaitTradeFrames
    jsr.w DrawTradeSummaryTitle
    lda.w #$0400
    sta.b $D0
    lda.w #$0800
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    sep #$30
    bra PollTradeSession
EndTradeIntro:
    jsr.w FadeTradeIn
ShowTradeIntroductionEnd:
.ENDS

; Latch a new button mask and reset bit index.
.BANK 4 SLOT 0
.ORG $C0A5
.SECTION "PollTradeSession" FORCE
PollTradeSession:
    jsr.w WaitTradeFrame
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
PollTradeSessionEnd:
.ENDS

; NextC4Task returns two times a one-based bit number.
; Table begins ten bytes after this entry.
.BANK 4 SLOT 0
.ORG $C0B2
.SECTION "DispatchTradeButton" FORCE
DispatchTradeButton:
    jsr.w NextC4Task
    beq PollTradeSession
    jsr (TradeSessionButtons-10,x)
    bra DispatchTradeButton
DispatchTradeButtonEnd:
.ENDS

; Apply palette bits to five tilemap words.
.BANK 4 SLOT 0
.ORG $C0D4
.SECTION "HighlightTradeTab" FORCE
HighlightTradeTab:
    rep #$30
    jsr.w ResetTradeTabColors
    lda.b tradeTab
    and.w #$00FF
    asl a
    tax
    lda.l TradeTabPositions,x
    asl a
    tay
    ldx.w #$0005
PaintTradeTabWord:
    lda.w #$0C00
    ora.w $6000,y
    sta.w $6000,y
    iny
    iny
    dex
    bne PaintTradeTabWord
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
HighlightTradeTabEnd:
.ENDS

; Strip palette bits from all six five-word runs.
.BANK 4 SLOT 0
.ORG $C10D
.SECTION "ResetTradeTabColors" FORCE
ResetTradeTabColors:
    ldx.w #$000C
NextTradeTabRun:
    dex
    dex
    phx
    lda.l TradeTabPositions,x
    asl a
    tay
    ldx.w #$0005
ResetTradeTabWord:
    lda.w #$E3FF
    and.w $6000,y
    sta.w $6000,y
    iny
    iny
    dex
    bne ResetTradeTabWord
    plx
    bne NextTradeTabRun
    rts
ResetTradeTabColorsEnd:
.ENDS

; Cycle through three tabs with wraparound.
.BANK 4 SLOT 0
.ORG $C12E
.SECTION "PreviousTradeTab" FORCE
PreviousTradeTab:
    jsr.w TradeCue1810
    lda.b tradeTab
    dec a
    bpl StorePreviousTab
    clc
    adc.b #$03
StorePreviousTab:
    sta.b tradeTab
    jsr.w HighlightTradeTab
    rts
PreviousTradeTabEnd:
.ENDS

; Wrap index three to zero.
.BANK 4 SLOT 0
.ORG $C13F
.SECTION "NextTradeTab" FORCE
NextTradeTab:
    jsr.w TradeCue1810
    lda.b tradeTab
    inc a
    cmp.b #$03
    bcc StoreNextTab
    sbc.b #$03
StoreNextTab:
    sta.b tradeTab
    jsr.w HighlightTradeTab
    rts
NextTradeTabEnd:
.ENDS

; Save selection for an active session. Dispatch by tab.
.BANK 4 SLOT 0
.ORG $C151
.SECTION "ConfirmTradeTab" FORCE
ConfirmTradeTab:
    lda.w wTradeActive
    beq RunTradeTab
    jsr.w TradeCue1810
    lda.b #$18
    trb.w wTradeSelection
    lda.b tradeTab
    asl a
    asl a
    asl a
    tsb.w wTradeSelection
RunTradeTab:
    stz.b tradeUpdate
    jsr.w ShowTradeTabLabels
    stz.b $B6
    lda.b tradeTab
    asl a
    tax
    jsr (TradeTabHandlers,x)
    lda.w wTradeActive
    bne RedrawTradeTab
    rts
ConfirmTradeTabEnd:
.ENDS

; Restore the selected tab and clear selection latches.
.BANK 4 SLOT 0
.ORG $C17A
.SECTION "RedrawTradeTab" FORCE
RedrawTradeTab:
    lda.b tradeDone
    rep #$30
    beq RefreshTradeTabRegion
    jsr.w DrawTradeSummary
    jsr.w DrawTradeSummaryTitle
    lda.w #$0400
    sta.b $D0
    lda.w #$1F00
    sta.b $D2
    bra RestoreTabHighlight
RefreshTradeTabRegion:
    jsr.w DrawTradeSummaryTitle
    lda.w #$0400
    sta.b $D0
    lda.w #$0800
    sta.b $D2
RestoreTabHighlight:
    sep #$30
    jsr.w HighlightTradeTab
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$20
    trb.b $BD
    stz.b $9D
    stz.b $B6
    stz.b tradeDone
    jsr.w TradeCue1802
    rts
RedrawTradeTabEnd:
.ENDS

; No transition if selection was dismissed.
.BANK 4 SLOT 0
.ORG $C1BC
.SECTION "TryTradeNegotiation" FORCE
TryTradeNegotiation:
    jsr.w OpenLocalMarket
    lda.b tradeDone
    bne AdvanceTradeSession
    rts
TryTradeNegotiationEnd:
.ENDS

; Drop the two inner return addresses. Skip the firm
; summary on the FF sentinel.
.BANK 4 SLOT 0
.ORG $C1C4
.SECTION "AdvanceTradeSession" FORCE
AdvanceTradeSession:
    pla
    pla
    pla
    pla
    jsr.w SnapshotTradeNotices
    jsr.w InitNegotiationDisplay
    jsr.w AdvanceTradeCalendar
    jsr.w CheckTradeChallenge
    lda.w wTradeFirm
    cmp.b #$FF
    beq FinishTradePeriod
    jsr.w InitNegotiationDisplay
    jsr.w PrepareTradeRatings
    jsr.w InitTradeDashboard
    rep #$30
    jsr.w BuildTradeRanking
    jsr.w ListTradeParticipants
    jsr.w ListQualifiedFirms
    jsr.w DrawPeriodSummary
    lda.w #$03FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0002
    sta.b $C9
    lda.w #$0200
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$0145
    jsr.w DrawTradeCaption
    stz.b $D0
    lda.w #$1F00
    sta.b $D2
    lda.w #$0001
    tsb.b tradeUpdate
    jsr.w DrainTradePlanes
    lda.w #$40B8
    sta.w $1824
    sep #$30
    lda.b #$04
    sta.b $A3
    lda.b #$81
    sta.l NMITIMEN
    jsr.w WaitTradeFrame
    jsr.w FadeTradeIn
    jsr.w TradeCue1804
    lda.b #$00
    xba
    lda.b #$80
    jsr.w WaitTradeButtons
AdvanceTradeSessionEnd:
.ENDS

; Evaluate period events, show notices, reopen tab zero
; and restart at the period check.
.BANK 4 SLOT 0
.ORG $C242
.SECTION "FinishTradePeriod" FORCE
FinishTradePeriod:
    jsr.w ProcessTradePeriodEvents
    jsr.w ShowTradeParticipantChanges
    jsr.w ShowNewTradeNotices
    lda.b #$81
    sta.l NMITIMEN
    stz.b tradeTab
    jsr.w ConfirmTradeTab
    lda.w $F546
    cmp.b #$13
    bne ResumeTradeAudio
    clc
    adc.w $F000
ResumeTradeAudio:
    tax
    lda.b #$10
    jsr.w SendTradeCommand
    lda.b #$00
    sta.l NMITIMEN
    sta.l MDMAEN
    sta.l HDMAEN
    brl CheckTradePeriod
FinishTradePeriodEnd:
.ENDS

; Discard dispatch return address in byte mode before
; restoring NMI, IRQ and caller state.
.BANK 4 SLOT 0
.ORG $C42F
.SECTION "ExitTradeSession" FORCE
ExitTradeSession:
    pla
    pla
FadeAndRestoreTrade:
    jsr.w FadeTradeOut
    jsr.w WaitTradeCommand
    lda.b #$70
    ldx.b #$00
    jsr.w SendTradeCommand
ExitTradeSessionEnd:
.ENDS
