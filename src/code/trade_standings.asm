; Show five to twenty positions. Start near the player if ranked.
; The period transition has a separate visibility and fade check.
.BANK 4 SLOT 0
.ORG $89F2
.SECTION "OpenTradeStandings" FORCE
OpenTradeStandings:
    lda.b #$50
    sta.b ledgerHeight
    lda.w wTradeRankCount
    cmp.b #$05
    bcs OpenTradeStandingsAt13
    asl a
    asl a
    asl a
    asl a
    sta.b ledgerHeight
    lda.b #$05
OpenTradeStandingsAt13:
    cmp.b #$14
    bcc OpenTradeStandingsAt1C
    lda.b #$14
    sta.w wTradeRankCount
OpenTradeStandingsAt1C:
    sta.b ledgerCapacity
    rep #$30
    lda.w #$6600
    sta.b tradeSource
    lda.w #$3700
    sta.b tradeDestination
    lda.w #$0200
    sta.b tradeLength
    lda.w #$FFFF
    jsr.w FindTradeRank
    txa
    lsr a
    lsr a
    lsr a
    sep #$30
    cmp.b ledgerCapacity
    bcc OpenTradeStandingsAt41
    lda.b #$00
OpenTradeStandingsAt41:
    ldx.b #$04
    sec
    sbc.b #$04
    bcs OpenTradeStandingsAt4D
    adc.b #$04
    tax
    lda.b #$00
OpenTradeStandingsAt4D:
    sta.b ledgerAfter
    stx.b ledgerRow
    stz.b ledgerRing
    stz.b tradeTextY
    stz.b $C2
    jsr.w NextStandingsPage
    rep #$30
    lda.w #$0087
    ldx.w #RankingSprites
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
    lda.b ledgerHeight
    sta.w wTradePanelLines
    lda.b #$04
    tsb.b tradeHdma
    lda.b #$10
    sta.b tradeSpriteX
    lda.b ledgerRow
    asl a
    asl a
    asl a
    asl a
    adc.b #$80
    sta.b tradeSpriteY
    lda.b #$E0
    tsb.b c4PendingTasks
    jsr.w WaitTradeFrame
    lda.b #$68
    sta.w wTradeOamHigh
    lda.w wTradeActive
    bne TickStandings
    sec
    lda.b ledgerAfter
    sbc.b #$04
    clc
    adc.b ledgerRow
    cmp.w wTradeRank
    beq OpenTradeStandingsAtD5
    rts
OpenTradeStandingsAtD5:
    jsr.w TradeCue1804
    lda.b #$B8
    sta.w $1828
    lda.b #$44
    sta.w $1829
    lda.b #$E8
    sta.w $182A
    lda.b #$32
    sta.w $182B
    jsr.w FadeTradeIn
OpenTradeStandingsEnd:
.ENDS

; Update arrow markers and process keys.
.BANK 4 SLOT 0
.ORG $8AE1
.SECTION "TickStandings" FORCE
TickStandings:
    jsr.w WaitTradeFrame
    jsr.w StandingsArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickStandingsLoop10:
    jsr.w NextC4Task
    beq TickStandings
    jsr (StandingsButtons-10,x)
    bra TickStandingsLoop10
TickStandingsEnd:
.ENDS

; Include the standalone mode bit when inactive.
.BANK 4 SLOT 0
.ORG $8B13
.SECTION "StandingsArrows" FORCE
StandingsArrows:
    lda.b #$00
    ldx.w wTradeActive
    bne StandingsArrowsAt09
    ora.b #$02
StandingsArrowsAt09:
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
StandingsArrowsEnd:
.ENDS

; Position the pointer and redraw details.
.BANK 4 SLOT 0
.ORG $8B38
.SECTION "FocusStanding" FORCE
FocusStanding:
    lda.b ledgerRow
    asl a
    asl a
    asl a
    asl a
    adc.b #$80
    sta.b tradeSpriteY
    rep #$30
    jsr.w DrawStandingDetails
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
FocusStandingEnd:
.ENDS

; Move up within the page or fetch one earlier row.
.BANK 4 SLOT 0
.ORG $8B58
.SECTION "PreviousStanding" FORCE
PreviousStanding:
    lda.b ledgerAfter
    sec
    sbc.b #$05
    bne PreviousStandingAt14
    lda.b ledgerRow
    beq PreviousStandingAt13
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusStanding
PreviousStandingAt13:
    rts
PreviousStandingAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousStandingsPage
    lda.b ledgerRow
    beq PreviousStandingAt27
    dec.b ledgerRow
    jsr.w FocusStanding
    rts
PreviousStandingAt27:
    lda.b ledgerAfter
    sec
    sbc.b #$06
    sta.b ledgerAfter
    rep #$30
    jsr.w PrepareStandingRow
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    clc
    adc.b #$04
    sta.b ledgerAfter
    rep #$30
    jsr.w DrawStandingDetails
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0A00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$FE
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$03
    sta.b tradeTransfer
    lda.b ledgerRing
    sec
    sbc.b #$02
    bcs PreviousStandingAt6C
    adc.b #$06
PreviousStandingAt6C:
    sta.b ledgerRing
    jsr.w WaitTradeSecondTransfer
    rts
PreviousStandingEnd:
.ENDS

; Rewind ten, draw five and request tilemap and text transfers.
.BANK 4 SLOT 0
.ORG $8BCA
.SECTION "PreviousStandingsPage" FORCE
PreviousStandingsPage:
    jsr.w WaitTradePlane
    lda.b ledgerAfter
    sec
    sbc.b #$0A
    bcs PreviousStandingsPageAt0C
    lda.b #$00
PreviousStandingsPageAt0C:
    sta.b ledgerAfter
    rep #$30
    lda.w #$0100
    trb.b c4PendingTasks
    lda.w #$0200
    tsb.b c4PendingTasks
    lda.w #$0005
PreviousStandingsPageLoop1D:
    pha
    jsr.w PrepareStandingRow
    pla
    dec a
    bne PreviousStandingsPageLoop1D
    jsr.w DrawStandingDetails
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1D00
    sta.b tradePlaneLimit
    lda.w #$0002
    trb.b $BE
    lda.w #$0001
    tsb.b $BE
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b #$03
    sta.b tradeTransfer
    lda.b #$50
    sta.b tradeScrollStep
    jsr.w WaitTradeTransfer
    rts
PreviousStandingsPageEnd:
.ENDS

; Move within the count or advance the scroll ring.
.BANK 4 SLOT 0
.ORG $8C1B
.SECTION "NextStanding" FORCE
NextStanding:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bne NextStandingAt19
    sbc.b #$04
    clc
    adc.b ledgerRow
    cmp.w wTradeRankCount
    bcs NextStandingAt18
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusStanding
NextStandingAt18:
    rts
NextStandingAt19:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextStandingsPage
    lda.b ledgerRow
    inc a
    cmp.b #$05
    bcs NextStandingAt2F
    sta.b ledgerRow
    jsr.w FocusStanding
    rts
NextStandingAt2F:
    rep #$30
    jsr.w PrepareStandingRow
    sep #$30
    jsr.w WaitTradeSecondTransfer
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    rep #$30
    jsr.w DrawStandingDetails
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0A00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$02
    sta.b tradeScrollStep
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$03
    sta.b tradeTransfer
    jsr.w WaitTradeSecondTransfer
    rts
NextStandingEnd:
.ENDS

; Limit to the last five, suppress scrolling while drawing and request both transfers.
.BANK 4 SLOT 0
.ORG $8C7C
.SECTION "NextStandingsPage" FORCE
NextStandingsPage:
    jsr.w WaitTradePlane
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$05
    bcs NextStandingsPageAt13
    lda.b ledgerCapacity
    sec
    sbc.b #$05
    sta.b ledgerAfter
NextStandingsPageAt13:
    rep #$30
    lda.w #$0100
    trb.b c4PendingTasks
    lda.w #$0200
    tsb.b c4PendingTasks
    lda.w #$0005
NextStandingsPageLoop22:
    pha
    jsr.w PrepareStandingRow
    pla
    dec a
    bne NextStandingsPageLoop22
    jsr.w DrawStandingDetails
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1D00
    sta.b tradePlaneLimit
    lda.w #$0200
    trb.b c4PendingTasks
    lda.w #$0100
    tsb.b c4PendingTasks
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    lda.b #$03
    sta.b tradeTransfer
    lda.b #$50
    sta.b tradeScrollStep
    jsr.w WaitTradeTransfer
    rts
NextStandingsPageEnd:
.ENDS

; Hide both markers and clear one strip. Skip out-of-range rows.
.BANK 4 SLOT 0
.ORG $8CD2
.SECTION "PrepareStandingRow" FORCE
PrepareStandingRow:
    lda.b ledgerRing
    and.w #$00FF
    asl a
    pha
    lda.w #$1A04
    sta.b tradeWriteBits
    pla
    pha
    asl a
    asl a
    tay
    phy
    jsr.w TradeSetBit16
    ply
    iny
    iny
    jsr.w TradeSetBit16
    plx
    phx
    lda.l RankingPlanes+2,x
    sec
    sbc.l RankingPlanes,x
    dec a
    dec a
    pha
    lda.l RankingPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    phx
    lda.l RankingTextBases,x
    sta.b tradeTextX
    sep #$30
    lda.b ledgerAfter
    cmp.w wTradeRankCount
    rep #$30
    bcc DrawRivalStanding
    brl DrawStandingValueAt2B
PrepareStandingRowEnd:
.ENDS

; Resolve the reference or independent name and check participant and
; qualification rules for separate marker bits. Copy eight name tiles.
.BANK 4 SLOT 0
.ORG $8D1F
.SECTION "DrawRivalStanding" FORCE
DrawRivalStanding:
    and.w #$00FF
    asl a
    asl a
    asl a
    tay
    lda.w #$0000
    sta.b tradeGlyphLayout
    phy
    lda.w wTradeRanking,y
    and.w #$00FF
    beq DrawPlayerStanding
    cmp.w #$0015
    bcs DrawRivalStandingAt26
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2900,x
    bra DrawRivalStandingAt29
DrawRivalStandingAt26:
    lda.w wTradeRankID,y
DrawRivalStandingAt29:
    jsr.w DrawTradeFirmName
    lda.w #$1A04
    sta.b tradeWriteBits
    ply
    pla
    pha
    phy
    asl a
    asl a
    pha
    lda.w wTradeRanking,y
    and.w #$00FF
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    ply
    phx
    phy
    lda.l $EF290B,x
    jsr.w EvaluateTradeCondition
    beq DrawRivalStandingAt55
    ply
    phy
    jsr.w TradeClearBit16
DrawRivalStandingAt55:
    ply
    plx
    phy
    lda.l $EF290C,x
    jsr.w EvaluateTradeCondition
    beq DrawRivalStandingAt68
    ply
    phy
    iny
    iny
    jsr.w TradeClearBit16
DrawRivalStandingAt68:
    ply
    ply
    plx
    phx
    phy
    lda.l RankingMapOffsets,x
    tay
    lda.l RankingTileWords,x
    ldx.w #$0008
DrawRivalStandingLoop79:
    sta.w $6400,y
    inc a
    inc a
    iny
    iny
    dex
    bne DrawRivalStandingLoop79
    lda.w #$2000
    ldx.w #$0003
DrawRivalStandingLoop89:
    sta.w $6400,y
    iny
    iny
    dex
    bne DrawRivalStandingLoop89
    bra DrawStandingValue
DrawRivalStandingEnd:
.ENDS

; Use the player name tile sequence and participation marker.
.BANK 4 SLOT 0
.ORG $8DB2
.SECTION "DrawPlayerStanding" FORCE
DrawPlayerStanding:
    lda.w wTradeParticipants
    and.w #$00FF
    beq DrawPlayerStandingAt17
    lda.w #$1A04
    sta.b tradeWriteBits
    plx
    pla
    pha
    phx
    asl a
    asl a
    tay
    jsr.w TradeClearBit16
DrawPlayerStandingAt17:
    ply
    plx
    phx
    phy
    lda.l RankingMapOffsets,x
    tay
    lda.w #$2128
    ldx.w #$0004
DrawPlayerStandingLoop26:
    sta.w $6400,y
    inc a
    inc a
    iny
    iny
    dex
    bne DrawPlayerStandingLoop26
    lda.w #$2140
    ldx.w #$0007
DrawPlayerStandingLoop36:
    sta.w $6400,y
    inc a
    inc a
    iny
    iny
    dex
    bne DrawPlayerStandingLoop36
DrawPlayerStandingEnd:
.ENDS

; Format the signed amount, draw rank and finish the six-slot ring update.
.BANK 4 SLOT 0
.ORG $8DF2
.SECTION "DrawStandingValue" FORCE
DrawStandingValue:
    ply
    lda.w wTradeRankValue,y
    sta.b marketWork
    lda.w wTradeRankMid,y
    sta.b marketWorkMid
    lda.w wTradeRankHigh,y
    sta.b marketWorkHigh
    plx
    phx
    lda.l RankingTextBases+2,x
    sta.b tradeTextX
    lda.w #$0402
    sta.b tradeTextStyle
    ldx.w #DrawSavedTradeValueSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    jsr.w DrawPlaceNumber
DrawStandingValueAt2B:
    plx
    lda.l RankingPlanes,x
    sta.b tradePlaneOffset
    lda.l RankingPlanes+2,x
    sta.b tradePlaneLimit
    sep #$30
    lda.b ledgerRing
    inc a
    cmp.b #$06
    bcc DrawStandingValueAt43
    lda.b #$00
DrawStandingValueAt43:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    lda.w #$0002
    sta.b tradeGlyphLayout
    rts
DrawStandingValueEnd:
.ENDS

; Clear two runs. Show the special marker for first or center a decimal number.
.BANK 4 SLOT 0
.ORG $8E41
.SECTION "DrawPlaceNumber" FORCE
DrawPlaceNumber:
    lda.b ledgerRing
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w #$040E
    sta.b tradeTextX
    and.w #$FFE0
    ldy.b tradeTextY
    jsr.w FindTradePixels
    clc
    tya
    adc.b tradePlaneSource
    pha
    tax
    inc a
    tay
    lda.w #$001E
    mvn $7E,$7E
    pla
    clc
    adc.w #$0080
    tax
    inc a
    tay
    lda.w #$001E
    stz.w $0000,x
    mvn $7E,$7E
    lda.w #$1A0A
    sta.b tradeWriteBits
    lda.b ledgerRing
    and.w #$00FF
    asl a
    pha
    tay
    jsr.w TradeSetBit16
    ply
    lda.b ledgerAfter
    and.w #$00FF
    bne DrawPlaceNumberAt52
    jsr.w TradeClearBit16
    rts
DrawPlaceNumberAt52:
    lda.b ledgerAfter
    and.w #$00FF
    inc a
    ldx.w #$0000
    txy
    jsr.w FormatTradeAmount
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w CenterTradeText
    rts
DrawPlaceNumberEnd:
.ENDS

; Select player, group or independent area and the corresponding firm count.
.BANK 4 SLOT 0
.ORG $8EA7
.SECTION "DrawStandingDetails" FORCE
DrawStandingDetails:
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
    tay
    phy
    clc
    lda.w wTradeRanking,y
    and.w #$00FF
    adc.w #$0163
    jsr.w DrawTradeCaption
    lda.w #$0300
    sta.b tradeTextX
    lda.w #$0128
    jsr.w DrawTradeCaption
    ply
    phy
    lda.w wTradeRanking,y
    and.w #$00FF
    beq DrawStandingDetailsAt6E
    cmp.w #$0015
    bcs DrawStandingDetailsAt5B
    dec a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l $EF2901,x
    and.w #$00FF
    bra DrawStandingDetailsAt81
DrawStandingDetailsAt5B:
    lda.w wTradeRankID,y
    and.w #$00FF
    asl a
    asl a
    asl a
    tax
    lda.l romFirms+$2,x
    and.w #$00FF
    bra DrawStandingDetailsAt74
DrawStandingDetailsAt6E:
    lda.w wTradeHome
    and.w #$001F
DrawStandingDetailsAt74:
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    lda.l romTradeAreas+$4,x
    and.w #$00FF
DrawStandingDetailsAt81:
    jsr.w DrawTradeName10
    lda.w #$03A0
    sta.b tradeTextX
    lda.w #$012D
    jsr.w DrawTradeCaption
    ply
    lda.w wTradeRanking,y
    and.w #$00FF
    cmp.w #$0015
    bcs DrawStandingDetailsAtA3
    lda.w wTradeRankID,y
    and.w #$00FF
    bra DrawStandingDetailsAtA6
DrawStandingDetailsAtA3:
    lda.w #$0001
DrawStandingDetailsAtA6:
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    rts
DrawStandingDetailsEnd:
.ENDS

; Ignore A during the active session. Otherwise fade out and close.
.BANK 4 SLOT 0
.ORG $8F55
.SECTION "AcceptStanding" FORCE
AcceptStanding:
    lda.w wTradeActive
    beq CloseStandingsAt05
    rts
AcceptStandingEnd:
.ENDS

; B exits either mode. Pop the local return and hide all row markers.
.BANK 4 SLOT 0
.ORG $8F5B
.SECTION "CloseStandings" FORCE
CloseStandings:
    lda.w wTradeActive
    bne CloseStandingsAt08
CloseStandingsAt05:
    jsr.w FadeTradeOut
CloseStandingsAt08:
    pla
    pla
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
    sta.w $1A0A
    sta.w $1A0B
    rts
CloseStandingsEnd:
.ENDS
