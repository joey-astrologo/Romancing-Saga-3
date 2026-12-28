; Load the shared three-column panel. Round the participant count to triples
; with fifteen visible slots and an extra row for scrolling.
.BANK 4 SLOT 0
.ORG $AF00
.SECTION "OpenParticipants" FORCE
OpenParticipants:
    wai
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    rep #$30
    lda.w #$7EED
    ldx.w #$46FC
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
    lda.b #$40
    sta.b $CF
    rep #$31
    lda.w wTradeParticipants
    and.w #$00FF
    adc.w #$0002
    sta.l WRDIVL
    sep #$30
    lda.b #$03
    sta.l WRDIVB
    stz.b ledgerAfter
    stz.b ledgerRow
    stz.b ledgerRing
    stz.b tradeTextY
    stz.b $C2
    lda.l $004214
    asl a
    adc.l $004214
    cmp.b #$0F
    bcs OpenParticipantsAt62
    lda.b #$0F
OpenParticipantsAt62:
    sta.b ledgerCapacity
    stz.b tradeScrollStep
    jsr.w WaitTradeTransfer
    jsr.w DrawParticipantHeader
    lda.b #$00
    sta.b tradeGlyphLayout
    jsr.w NextParticipantPage
    stz.b tradeUpdate
    rep #$30
    lda.w #$6878
    sta.w $1818
    sta.w $181C
    lda.w #$80F0
    sta.w $1820
    lda.w #$C0F0
    sta.w $1824
    lda.w #$44B8
    sta.w $1828
    lda.w #$32E8
    sta.w $182A
    stz.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    lda.w #$0100
    sta.b tradeScrollOrigin
    lda.w #$A100
    sta.b tradeScrollTable
    lda.w #$C7FB
    sta.l A1TL2
    sep #$30
    lda.b #$40
    trb.w $1A01
    lda.b #$01
    sta.b tradeUpdate
    lda.b #$60
    sta.b tradeScrollRange
    jsr.w InitTradeScroll
    jsr.w WaitTradePlane
    lda.b #$01
    sta.b $9D
    lda.b #$04
    tsb.b tradeHdma
    lda.b #$60
    tsb.b c4PendingTasks
    wai
    lda.b #$42
    sta.l BG12NBA
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$50
    sta.w wTradePanelLines
OpenParticipantsEnd:
.ENDS

; Refresh arrow state and dispatch input.
.BANK 4 SLOT 0
.ORG $AFE2
.SECTION "TickParticipants" FORCE
TickParticipants:
    jsr.w WaitTradeFrame
    jsr.w ParticipantArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickParticipantsLoop10:
    jsr.w NextC4Task
    beq TickParticipants
    jsr (ParticipantButtons-10,x)
    bra TickParticipantsLoop10
TickParticipantsEnd:
.ENDS

; When available, unwind the button call and open the second list.
.BANK 4 SLOT 0
.ORG $B014
.SECTION "SwitchToQualified" FORCE
SwitchToQualified:
    lda.w wTradeQualifiedCount
    beq SwitchToQualifiedAt14
    jsr.w TradeCue1810
    stz.b tradeRepeatTimer
    pla
    pla
    lda.b #$40
    tsb.w $1A01
    brl OpenQualifiedFirms
SwitchToQualifiedAt14:
    rts
SwitchToQualifiedEnd:
.ENDS

; Check page ends and enable the switch indicator for nonempty qualified list.
.BANK 4 SLOT 0
.ORG $B029
.SECTION "ParticipantArrows" FORCE
ParticipantArrows:
    lda.b #$00
    ldx.w wTradeQualifiedCount
    beq ParticipantArrowsAt09
    ora.b #$02
ParticipantArrowsAt09:
    ldx.b ledgerCapacity
    dex
    cpx.b ledgerAfter
    rol a
    rol a
    ldx.b ledgerAfter
    cpx.b #$12
    rol a
    sta.b $A3
    and.w $1A02
    sta.w $1A02
    lda.b $A3
    eor.b #$55
    tsb.w $1A02
    rts
ParticipantArrowsEnd:
.ENDS

; Clamp to the last participant and load cursor position.
.BANK 4 SLOT 0
.ORG $B04E
.SECTION "FocusParticipant" FORCE
FocusParticipant:
    sec
    lda.b ledgerAfter
    sbc.b #$0E
    clc
    adc.b ledgerRow
    cmp.w wTradeParticipants
    bcc FocusParticipantAt17
    lda.w wTradeParticipants
    sbc.b ledgerAfter
    clc
    adc.b #$0E
    sta.b ledgerRow
FocusParticipantAt17:
    ldx.b ledgerRow
    lda.l ParticipantColumnX,x
    sta.b tradeSpriteX
    lda.l ParticipantRowY,x
    sta.b tradeSpriteY
    rts
FocusParticipantEnd:
.ENDS

; Move one cell left with row wrap and paging modifier.
.BANK 4 SLOT 0
.ORG $B074
.SECTION "ParticipantLeft" FORCE
ParticipantLeft:
    lda.b ledgerAfter
    sec
    sbc.b #$0F
    bne ParticipantLeftAt14
    lda.b ledgerRow
    beq ParticipantLeftAt13
ParticipantLeftLoop0B:
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusParticipant
ParticipantLeftAt13:
    rts
ParticipantLeftAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne ParticipantUp
    lda.b ledgerRow
    bne ParticipantLeftLoop0B
    inc.b ledgerRow
    inc.b ledgerRow
    stz.b tradeTextStyle
    jsr.w FocusParticipant
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollParticipantsUp
ParticipantLeftEnd:
.ENDS

; Step back three positions or scroll a row.
.BANK 4 SLOT 0
.ORG $B0A6
.SECTION "ParticipantUp" FORCE
ParticipantUp:
    lda.b ledgerAfter
    sec
    sbc.b #$0F
    bne ParticipantUpAt17
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc ParticipantUpAt16
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusParticipant
ParticipantUpAt16:
    rts
ParticipantUpAt17:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousParticipantPage
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc ScrollParticipantsUp
    sta.b ledgerRow
    jsr.w FocusParticipant
    rts
ParticipantUpEnd:
.ENDS

; Render the previous row into the eighteen-cell ring.
.BANK 4 SLOT 0
.ORG $B0D3
.SECTION "ScrollParticipantsUp" FORCE
ScrollParticipantsUp:
    lda.b ledgerAfter
    sec
    sbc.b #$12
    sta.b ledgerAfter
    jsr.w WaitTradePlane
    rep #$30
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    lda.l ParticipantPlanes+6,x
    pha
    lda.l ParticipantPlanes,x
    pha
    lda.w #$0003
ScrollParticipantsUpLoop20:
    pha
    jsr.w DrawParticipantCell
    pla
    dec a
    bne ScrollParticipantsUpLoop20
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
    adc.b #$0C
    sta.b ledgerAfter
    lda.b ledgerRing
    sec
    sbc.b #$06
    bcs ScrollParticipantsUpAt4E
    adc.b #$12
ScrollParticipantsUpAt4E:
    sta.b ledgerRing
    rts
ScrollParticipantsUpEnd:
.ENDS

; Rewind thirty entries and draw fifteen.
.BANK 4 SLOT 0
.ORG $B124
.SECTION "PreviousParticipantPage" FORCE
PreviousParticipantPage:
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b ledgerAfter
    sec
    sbc.b #$1E
    bcs PreviousParticipantPageAt0F
    lda.b #$00
PreviousParticipantPageAt0F:
    sta.b ledgerAfter
    rep #$30
    lda.w #$000F
PreviousParticipantPageLoop16:
    pha
    jsr.w DrawParticipantCell
    pla
    dec a
    bne PreviousParticipantPageLoop16
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1F00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b #$50
    sta.b tradeScrollStep
    rts
PreviousParticipantPageEnd:
.ENDS

; Step one position or move down across a row boundary.
.BANK 4 SLOT 0
.ORG $B15D
.SECTION "ParticipantRight" FORCE
ParticipantRight:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc ParticipantRightAt19
    sbc.b #$0E
    clc
    adc.b ledgerRow
    cmp.w wTradeParticipants
    bcs ParticipantRightAt18
ParticipantRightLoop10:
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusParticipant
ParticipantRightAt18:
    rts
ParticipantRightAt19:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne ParticipantDown
    lda.b ledgerRow
    cmp.b #$0E
    bcc ParticipantRightLoop10
    dec.b ledgerRow
    dec.b ledgerRow
    stz.b tradeTextStyle
    jsr.w FocusParticipant
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollParticipantsDown
ParticipantRightEnd:
.ENDS

; Step forward three positions or scroll a row.
.BANK 4 SLOT 0
.ORG $B196
.SECTION "ParticipantDown" FORCE
ParticipantDown:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc ParticipantDownAt1D
    sbc.b #$0C
    clc
    adc.b ledgerRow
    cmp.w wTradeParticipants
    bcs ParticipantDownAt1C
    lda.b ledgerRow
    adc.b #$03
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusParticipant
ParticipantDownAt1C:
    rts
ParticipantDownAt1D:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextParticipantPage
    lda.b ledgerRow
    clc
    adc.b #$03
    cmp.b #$0F
    bcs ScrollParticipantsDown
    sta.b ledgerRow
    jsr.w FocusParticipant
    rts
ParticipantDownEnd:
.ENDS

; Replace the first cell row with three new names.
.BANK 4 SLOT 0
.ORG $B1CB
.SECTION "ScrollParticipantsDown" FORCE
ScrollParticipantsDown:
    jsr.w WaitTradePlane
    rep #$30
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    lda.l ParticipantPlanes+6,x
    pha
    lda.l ParticipantPlanes,x
    pha
    lda.w #$0003
ScrollParticipantsDownLoop19:
    pha
    jsr.w DrawParticipantCell
    pla
    dec a
    bne ScrollParticipantsDownLoop19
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
    jsr.w FocusParticipant
    stz.b tradeUpdate
    rts
ScrollParticipantsDownEnd:
.ENDS

; Clamp to the last full page and render fifteen positions.
.BANK 4 SLOT 0
.ORG $B208
.SECTION "NextParticipantPage" FORCE
NextParticipantPage:
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$0F
    bcs NextParticipantPageAt16
    lda.b ledgerCapacity
    sec
    sbc.b #$0F
    sta.b ledgerAfter
NextParticipantPageAt16:
    rep #$30
    lda.w #$000F
NextParticipantPageLoop1B:
    pha
    jsr.w DrawParticipantCell
    pla
    dec a
    bne NextParticipantPageLoop1B
    sep #$30
    jsr.w FocusParticipant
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
    lda.b #$50
    sta.b tradeScrollStep
    rts
NextParticipantPageEnd:
.ENDS

; Clear the interval then draw the firm name from 0C20 if present.
.BANK 4 SLOT 0
.ORG $B24D
.SECTION "DrawParticipantCell" FORCE
DrawParticipantCell:
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    phx
    lda.l ParticipantPlanes+2,x
    sec
    sbc.l ParticipantPlanes,x
    dec a
    dec a
    pha
    lda.l ParticipantPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    lda.l ParticipantTextBases,x
    sta.b tradeTextX
    sep #$30
    ldx.b ledgerAfter
    cpx.w wTradeParticipants
    bcs DrawParticipantCellAt40
    lda.b #$00
    sta.b tradeGlyphLayout
    lda.w wTradeParticipantIDs,x
    rep #$31
    jsr.w DrawTradeFirmName
    sep #$30
DrawParticipantCellAt40:
    lda.b ledgerRing
    inc a
    cmp.b #$12
    bcc DrawParticipantCellAt49
    lda.b #$00
DrawParticipantCellAt49:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    rts
DrawParticipantCellEnd:
.ENDS

; Show the count and packed asset total.
.BANK 4 SLOT 0
.ORG $B29D
.SECTION "DrawParticipantHeader" FORCE
DrawParticipantHeader:
    rep #$30
    lda.w #$06FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0002
    sta.b tradeGlyphLayout
    lda.w #$0200
    sta.b tradeTextX
    stz.b tradeTextY
    lda.w #$013F
    jsr.w DrawTradeCaption
    lda.w #$0380
    sta.b tradeTextX
    lda.w #$0140
    jsr.w DrawTradeCaption
    lda.w wTradeParticipants
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$003A
    jsr.w DrawTradeCaption
    lda.w #$0380
    sta.b tradeTextX
    lda.w wTradeParticipantAssets
    ldx.w $CDF0
    ldy.w $CDF2
    jsr.w FormatTradeAmount
    lda.w #$0302
    sta.b tradeTextStyle
    ldx.w #$3D8C
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    sep #$30
    rts
DrawParticipantHeaderEnd:
.ENDS

; Restore the dashboard layout, pop the dispatch return and hide marker.
.BANK 4 SLOT 0
.ORG $B2FF
.SECTION "CloseParticipants" FORCE
CloseParticipants:
    lda.b #$60
    trb.b c4PendingTasks
    lda.b #$69
    sta.w wTradeOamHigh
    stz.b $9D
    lda.b #$04
    trb.b tradeHdma
    wai
    lda.b #$02
    sta.l BG12NBA
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$50
    sta.w wTradePanelLines
    stz.b $99
    lda.b #$00
    sta.b $CF
    lda.b #$02
    sta.b tradeGlyphLayout
    pla
    pla
    jsr.w TradeCue1802
    lda.b #$40
    tsb.w $1A01
    rts
CloseParticipantsEnd:
.ENDS
