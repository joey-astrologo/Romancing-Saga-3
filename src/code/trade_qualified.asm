; Same panel layout as participants. Use CDDF for the count and a different marker.
.BANK 4 SLOT 0
.ORG $B39E
.SECTION "OpenQualifiedFirms" FORCE
OpenQualifiedFirms:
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
    lda.w wTradeQualifiedCount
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
    bcs OpenQualifiedFirmsAt62
    lda.b #$0F
OpenQualifiedFirmsAt62:
    sta.b ledgerCapacity
    stz.b tradeScrollStep
    jsr.w WaitTradeTransfer
    jsr.w DrawQualifiedHeader
    lda.b #$00
    sta.b tradeGlyphLayout
    jsr.w NextQualifiedPage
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
    lda.b #$10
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
OpenQualifiedFirmsEnd:
.ENDS

; Refresh arrow state and dispatch keys.
.BANK 4 SLOT 0
.ORG $B480
.SECTION "TickQualifiedFirms" FORCE
TickQualifiedFirms:
    jsr.w WaitTradeFrame
    jsr.w QualifiedArrows
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickQualifiedFirmsLoop10:
    jsr.w NextC4Task
    beq TickQualifiedFirms
    jsr (QualifiedButtons-10,x)
    bra TickQualifiedFirmsLoop10
TickQualifiedFirmsEnd:
.ENDS

; Pop the local return and reopen the first list if available.
.BANK 4 SLOT 0
.ORG $B4B2
.SECTION "SwitchToParticipants" FORCE
SwitchToParticipants:
    lda.w wTradeParticipants
    beq SwitchToParticipantsAt14
    jsr.w TradeCue1810
    stz.b tradeRepeatTimer
    pla
    pla
    lda.b #$10
    tsb.w $1A01
    brl OpenParticipants
SwitchToParticipantsAt14:
    rts
SwitchToParticipantsEnd:
.ENDS

; Draw boundary markers and indicate whether switching is possible.
.BANK 4 SLOT 0
.ORG $B4C7
.SECTION "QualifiedArrows" FORCE
QualifiedArrows:
    lda.b #$00
    ldx.w wTradeParticipants
    beq QualifiedArrowsAt09
    ora.b #$02
QualifiedArrowsAt09:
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
QualifiedArrowsEnd:
.ENDS

; Clamp to the actual count and load coordinates.
.BANK 4 SLOT 0
.ORG $B4EC
.SECTION "FocusQualifiedFirm" FORCE
FocusQualifiedFirm:
    sec
    lda.b ledgerAfter
    sbc.b #$0E
    clc
    adc.b ledgerRow
    cmp.w wTradeQualifiedCount
    bcc FocusQualifiedFirmAt17
    lda.w wTradeQualifiedCount
    sbc.b ledgerAfter
    clc
    adc.b #$0E
    sta.b ledgerRow
FocusQualifiedFirmAt17:
    ldx.b ledgerRow
    lda.l QualifiedColumnX,x
    sta.b tradeSpriteX
    lda.l QualifiedRowY,x
    sta.b tradeSpriteY
    rts
FocusQualifiedFirmEnd:
.ENDS

; Step left across row boundaries.
.BANK 4 SLOT 0
.ORG $B512
.SECTION "QualifiedLeft" FORCE
QualifiedLeft:
    lda.b ledgerAfter
    sec
    sbc.b #$0F
    bne QualifiedLeftAt14
    lda.b ledgerRow
    beq QualifiedLeftAt13
QualifiedLeftLoop0B:
    dec.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusQualifiedFirm
QualifiedLeftAt13:
    rts
QualifiedLeftAt14:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne QualifiedUp
    lda.b ledgerRow
    bne QualifiedLeftLoop0B
    inc.b ledgerRow
    inc.b ledgerRow
    stz.b tradeTextStyle
    jsr.w FocusQualifiedFirm
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollQualifiedUp
QualifiedLeftEnd:
.ENDS

; Subtract three or scroll one row.
.BANK 4 SLOT 0
.ORG $B544
.SECTION "QualifiedUp" FORCE
QualifiedUp:
    lda.b ledgerAfter
    sec
    sbc.b #$0F
    bne QualifiedUpAt17
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc QualifiedUpAt16
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusQualifiedFirm
QualifiedUpAt16:
    rts
QualifiedUpAt17:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne PreviousQualifiedPage
    lda.b ledgerRow
    sec
    sbc.b #$03
    bcc ScrollQualifiedUp
    sta.b ledgerRow
    jsr.w FocusQualifiedFirm
    rts
QualifiedUpEnd:
.ENDS

; Load the prior three labels and repair the ring position.
.BANK 4 SLOT 0
.ORG $B571
.SECTION "ScrollQualifiedUp" FORCE
ScrollQualifiedUp:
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
    lda.l QualifiedPlanes+6,x
    pha
    lda.l QualifiedPlanes,x
    pha
    lda.w #$0003
ScrollQualifiedUpLoop20:
    pha
    jsr.w DrawQualifiedCell
    pla
    dec a
    bne ScrollQualifiedUpLoop20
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
    bcs ScrollQualifiedUpAt4E
    adc.b #$12
ScrollQualifiedUpAt4E:
    sta.b ledgerRing
    rts
ScrollQualifiedUpEnd:
.ENDS

; Rewind thirty, redraw fifteen and scroll.
.BANK 4 SLOT 0
.ORG $B5C2
.SECTION "PreviousQualifiedPage" FORCE
PreviousQualifiedPage:
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b ledgerAfter
    sec
    sbc.b #$1E
    bcs PreviousQualifiedPageAt0F
    lda.b #$00
PreviousQualifiedPageAt0F:
    sta.b ledgerAfter
    rep #$30
    lda.w #$000F
PreviousQualifiedPageLoop16:
    pha
    jsr.w DrawQualifiedCell
    pla
    dec a
    bne PreviousQualifiedPageLoop16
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
PreviousQualifiedPageEnd:
.ENDS

; Advance to the next firm across rows.
.BANK 4 SLOT 0
.ORG $B5FB
.SECTION "QualifiedRight" FORCE
QualifiedRight:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc QualifiedRightAt19
    sbc.b #$0E
    clc
    adc.b ledgerRow
    cmp.w wTradeQualifiedCount
    bcs QualifiedRightAt18
QualifiedRightLoop10:
    inc.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusQualifiedFirm
QualifiedRightAt18:
    rts
QualifiedRightAt19:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne QualifiedDown
    lda.b ledgerRow
    cmp.b #$0E
    bcc QualifiedRightLoop10
    dec.b ledgerRow
    dec.b ledgerRow
    stz.b tradeTextStyle
    jsr.w FocusQualifiedFirm
    stz.b tradeUpdate
    lda.b #$02
    sta.b tradeTextStyle
    bra ScrollQualifiedDown
QualifiedRightEnd:
.ENDS

; Advance three or scroll the next row into view.
.BANK 4 SLOT 0
.ORG $B634
.SECTION "QualifiedDown" FORCE
QualifiedDown:
    lda.b ledgerAfter
    cmp.b ledgerCapacity
    bcc QualifiedDownAt1D
    sbc.b #$0C
    clc
    adc.b ledgerRow
    cmp.w wTradeQualifiedCount
    bcs QualifiedDownAt1C
    lda.b ledgerRow
    adc.b #$03
    sta.b ledgerRow
    jsr.w TradeCue1810
    jsr.w FocusQualifiedFirm
QualifiedDownAt1C:
    rts
QualifiedDownAt1D:
    jsr.w TradeCue1810
    lda.b $AD
    and.b #$40
    bne NextQualifiedPage
    lda.b ledgerRow
    clc
    adc.b #$03
    cmp.b #$0F
    bcs ScrollQualifiedDown
    sta.b ledgerRow
    jsr.w FocusQualifiedFirm
    rts
QualifiedDownEnd:
.ENDS

; Redraw three positions at the ring head.
.BANK 4 SLOT 0
.ORG $B669
.SECTION "ScrollQualifiedDown" FORCE
ScrollQualifiedDown:
    jsr.w WaitTradePlane
    rep #$30
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    lda.l QualifiedPlanes+6,x
    pha
    lda.l QualifiedPlanes,x
    pha
    lda.w #$0003
ScrollQualifiedDownLoop19:
    pha
    jsr.w DrawQualifiedCell
    pla
    dec a
    bne ScrollQualifiedDownLoop19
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
    jsr.w FocusQualifiedFirm
    stz.b tradeUpdate
    rts
ScrollQualifiedDownEnd:
.ENDS

; Clamp to the last page and draw fifteen positions.
.BANK 4 SLOT 0
.ORG $B6A6
.SECTION "NextQualifiedPage" FORCE
NextQualifiedPage:
    jsr.w WaitTradePlane
    jsr.w WaitTradeSecondTransfer
    lda.b ledgerCapacity
    sec
    sbc.b ledgerAfter
    cmp.b #$0F
    bcs NextQualifiedPageAt16
    lda.b ledgerCapacity
    sec
    sbc.b #$0F
    sta.b ledgerAfter
NextQualifiedPageAt16:
    rep #$30
    lda.w #$000F
NextQualifiedPageLoop1B:
    pha
    jsr.w DrawQualifiedCell
    pla
    dec a
    bne NextQualifiedPageLoop1B
    sep #$30
    jsr.w FocusQualifiedFirm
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
NextQualifiedPageEnd:
.ENDS

; Clear the ring interval and use 0B21 to select the firm name.
.BANK 4 SLOT 0
.ORG $B6EB
.SECTION "DrawQualifiedCell" FORCE
DrawQualifiedCell:
    lda.b ledgerRing
    and.w #$00FF
    asl a
    tax
    phx
    lda.l QualifiedPlanes+2,x
    sec
    sbc.l QualifiedPlanes,x
    dec a
    dec a
    pha
    lda.l QualifiedPlanes,x
    clc
    adc.b tradePlaneSource
    tax
    inc a
    tay
    pla
    mvn $7E,$7E
    plx
    lda.l QualifiedTextBases,x
    sta.b tradeTextX
    sep #$30
    ldx.b ledgerAfter
    cpx.w wTradeQualifiedCount
    bcs DrawQualifiedCellAt40
    lda.b #$00
    sta.b tradeGlyphLayout
    lda.w wTradeQualifiedIds,x
    rep #$31
    jsr.w DrawTradeFirmName
    sep #$30
DrawQualifiedCellAt40:
    lda.b ledgerRing
    inc a
    cmp.b #$12
    bcc DrawQualifiedCellAt49
    lda.b #$00
DrawQualifiedCellAt49:
    sta.b ledgerRing
    inc.b ledgerAfter
    rep #$30
    rts
DrawQualifiedCellEnd:
.ENDS

; Display the count and signed total from CDE2.
.BANK 4 SLOT 0
.ORG $B73B
.SECTION "DrawQualifiedHeader" FORCE
DrawQualifiedHeader:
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
    lda.w #$013E
    jsr.w DrawTradeCaption
    lda.w #$038E
    sta.b tradeTextX
    lda.w #$0129
    jsr.w DrawTradeCaption
    lda.w wTradeQualifiedCount
    and.w #$00FF
    ldx.w #$0000
    txy
    jsr.w DrawTradeSignedValue
    lda.w #$003A
    jsr.w DrawTradeCaption
    lda.w #$0302
    sta.b tradeTextStyle
    lda.w #$0380
    sta.b tradeTextX
    lda.w wTradeQualifiedAssets
    sta.b marketWork
    lda.w $CDE4
    sta.b marketWorkMid
    lda.w $CDE6
    sta.b marketWorkHigh
    ldx.w #$3DB5
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    sep #$30
    rts
DrawQualifiedHeaderEnd:
.ENDS

; Restore panel and hide the qualification marker.
.BANK 4 SLOT 0
.ORG $B7A0
.SECTION "CloseQualified" FORCE
CloseQualified:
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
    lda.b #$10
    tsb.w $1A01
    rts
CloseQualifiedEnd:
.ENDS
