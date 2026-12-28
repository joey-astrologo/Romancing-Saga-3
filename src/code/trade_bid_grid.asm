; Back up grid, initialize active list, set three-column pointer and repeat.
; Low input byte is unmasked. High byte is filtered by 3C before dispatch.
.BANK 4 SLOT 0
.ORG $6506
.SECTION "EnterTradeGrid" FORCE
EnterTradeGrid:
    jsr.w WaitTradePlane
    lda.b #$0C
    trb.b c4PendingTasks
    stz.b gridStep
    stz.b gridCell
    stz.b gridUpload
    stz.b gridTask
    rep #$30
    jsr.w ClearTradeSupport
    stz.w wTradeOfferTwo
    stz.w wTradeOfferTwoMid
    stz.w wTradeOfferTwoHigh
    stz.w wTradeOfferTwoTop
    lda.w #$01BF
    ldx.w #$A873
    ldy.w #$7A00
    mvn $7E,$7E
    sep #$30
    lda.b #$00
    jsr.w DispatchTradeGrid
    jsr.w PageTradeGridDown
    rep #$30
    stz.b gridPhase
    stz.b gridFirstBytes
    stz.b gridSecondBytes
    lda.w #$FFFF
    sta.b gridFirstValue
    sta.b gridSecondValue
    sep #$30
    stz.b tradeRepeatTimer
    lda.b #$08
    jsr.w DispatchTradeGrid
    lda.b #$27
    tsb.b c4PendingTasks
    lda.b #$04
    sta.b gridTask
    lda.b #$56
    sta.w wTradeOamHigh
    lda.b #$5F
    sta.w $1A02
    ldx.b gridColumn
    lda.l TradeGridCursor,x
    sta.b tradeSpriteX
    ldx.b gridRow
    lda.l TradeGridCursor+3,x
    sta.b tradeSpriteY
    lda.b #$0A
    sta.b $B4
    lda.b #$04
    sta.b $B5
EnterTradeGridLoop78:
    jsr.w WaitTradeFrame
    jsr.w UpdateTradeArrows
    lda.b tradeButtons
    sta.b c4Tasks
    lda.b gridMask
    eor.b #$FF
    and.b $AD
    sta.b $A5
    rep #$30
    stz.b c4TaskBit
    sep #$30
EnterTradeGridLoop90:
    jsr.w NextC4Task
    beq EnterTradeGridLoop78
    jsr (TradeGridButtons-10,x)
    bra EnterTradeGridLoop90
EnterTradeGridEnd:
.ENDS

; Derive OAM high bits from end and capacity comparisons.
.BANK 4 SLOT 0
.ORG $65B8
.SECTION "UpdateTradeArrows" FORCE
UpdateTradeArrows:
    lda.b #$00
    ldx.b gridCapacity
    dex
    cpx.b gridAfter
    rol a
    rol a
    ldx.b gridAfter
    cpx.b #$0C
    rol a
    sta.b $A3
    and.w $1A02
    sta.w $1A02
    lda.b $A3
    eor.b #$FF
    tsb.w $1A02
    rts
UpdateTradeArrowsEnd:
.ENDS

; Wrap across a row boundary through the up handler. Held Y requests paging.
.BANK 4 SLOT 0
.ORG $65D6
.SECTION "TradeGridLeft" FORCE
TradeGridLeft:
    lda.b $AF
    and.b #$40
    bne TradeGridUp
    lda.b gridIndex
    beq SetTradeColumnAt08
    ldx.b gridColumn
    dex
    bpl RefreshTradeColumn
    lda.b #$08
    sta.b tradeRepeatTimer
    ldx.b #$02
    jsr.w SetTradeColumn
    bra TradeGridUp
TradeGridLeftEnd:
.ENDS

; Stop at the last entry or wrap to column zero and down.
.BANK 4 SLOT 0
.ORG $65F0
.SECTION "TradeGridRight" FORCE
TradeGridRight:
    lda.b $AF
    and.b #$40
    bne TradeGridDown
    lda.b gridIndex
    inc a
    cmp.b gridCapacity
    beq SetTradeColumnAt08
    ldx.b gridColumn
    inx
    cpx.b #$03
    bne RefreshTradeColumn
    lda.b #$08
    sta.b tradeRepeatTimer
    ldx.b #$00
    jsr.w SetTradeColumn
    bra TradeGridDown
TradeGridRightEnd:
.ENDS

; Apply column and preview selection.
.BANK 4 SLOT 0
.ORG $660F
.SECTION "RefreshTradeColumn" FORCE
RefreshTradeColumn:
    jsr.w SetTradeColumn
    jsr.w PreviewTradeGrid
    rts
RefreshTradeColumnEnd:
.ENDS

; Load pointer X from the three-entry position table.
.BANK 4 SLOT 0
.ORG $6616
.SECTION "SetTradeColumn" FORCE
SetTradeColumn:
    stx.b gridColumn
    lda.l TradeGridCursor,x
    sta.b tradeSpriteX
SetTradeColumnAt08:
    rts
SetTradeColumnEnd:
.ENDS

; Load pointer Y and refresh preview.
.BANK 4 SLOT 0
.ORG $661F
.SECTION "SetTradeRow" FORCE
SetTradeRow:
    stx.b gridRow
    lda.l TradeGridCursor+3,x
    sta.b tradeSpriteY
    jsr.w PreviewTradeGrid
    rts
SetTradeRowEnd:
.ENDS

; Ignore while moving. Crossing row zero starts a two-pixel scroll.
.BANK 4 SLOT 0
.ORG $662B
.SECTION "TradeGridUp" FORCE
TradeGridUp:
    lda.b gridStep
    bne TradeGridUpAt23
    lda.b $AF
    and.b #$40
    bne PageTradeGridUp
    ldx.b gridRow
    dex
    bpl SetTradeRow
    lda.b #$08
    sta.b tradeRepeatTimer
    sec
    lda.b gridAfter
    sbc.b #$0C
    bcc TradeGridUpAt23
    sta.b gridAfter
    lda.b #$02
    sta.b gridStep
    jsr.w ScrollTradeGridUp
TradeGridUpAt23:
    rts
TradeGridUpEnd:
.ENDS

; Scroll the next row into view if the list continues.
.BANK 4 SLOT 0
.ORG $664F
.SECTION "TradeGridDown" FORCE
TradeGridDown:
    lda.b gridStep
    bne TradeGridDownAt22
    lda.b $AF
    and.b #$40
    bne PageTradeGridDown
    ldx.b gridRow
    inx
    cpx.b #$03
    bne SetTradeRow
    lda.b #$08
    sta.b tradeRepeatTimer
    lda.b gridAfter
    cmp.b gridCapacity
    bcs TradeGridDownAt22
    lda.b #$FE
    sta.b gridStep
    jsr.w ScrollTradeGridDown
TradeGridDownAt22:
    rts
TradeGridDownEnd:
.ENDS

; Back up eighteen positions, then draw nine and retain the end cursor.
.BANK 4 SLOT 0
.ORG $6672
.SECTION "PageTradeGridUp" FORCE
PageTradeGridUp:
    lda.b gridAfter
    cmp.b #$09
    beq PageTradeGridUpAt43
    sec
    sbc.b #$12
    bcs PageTradeGridUpAt0D
    lda.b #$00
PageTradeGridUpAt0D:
    sta.b gridAfter
    lda.b gridUpload
    pha
    stz.b gridUpload
    lda.b gridTask
    trb.b c4PendingTasks
    lda.b #$0A
    sta.b tradeRepeatTimer
    ldy.b #$09
    jsr.w DrawTradeGridPage
    rep #$20
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1400
    sta.b tradePlaneLimit
    sep #$20
PageTradeGridUpLoop2F:
    lda.b gridStep
    bne PageTradeGridUpLoop2F
    lda.b #$D0
    sta.b gridStep
    lda.b gridTask
    tsb.b c4PendingTasks
    pla
    sta.b gridUpload
    sta.b tradeUpdate
    jsr.w PreviewTradeGrid
PageTradeGridUpAt43:
    rts
PageTradeGridUpEnd:
.ENDS

; Clamp the next nine-item page to list capacity.
.BANK 4 SLOT 0
.ORG $66B6
.SECTION "PageTradeGridDown" FORCE
PageTradeGridDown:
    lda.b gridAfter
    cmp.b gridCapacity
    bcs PageTradeGridDownAt4B
    beq PageTradeGridDownAt4B
    clc
    adc.b #$09
    bcs PageTradeGridDownAt11
    cmp.b gridCapacity
    bcc PageTradeGridDownAt17
PageTradeGridDownAt11:
    lda.b gridCapacity
    sbc.b #$09
    sta.b gridAfter
PageTradeGridDownAt17:
    lda.b gridUpload
    pha
    stz.b gridUpload
    lda.b gridTask
    trb.b c4PendingTasks
    lda.b #$0A
    sta.b tradeRepeatTimer
    ldy.b #$09
    jsr.w DrawTradeGridPage
    rep #$20
    lda.w #$0800
    sta.b tradePlaneOffset
    lda.w #$1400
    sta.b tradePlaneLimit
    sep #$20
PageTradeGridDownLoop37:
    lda.b gridStep
    bne PageTradeGridDownLoop37
    lda.b #$D0
    sta.b gridStep
    lda.b gridTask
    tsb.b c4PendingTasks
    pla
    sta.b gridUpload
    sta.b tradeUpdate
    jsr.w PreviewTradeGrid
PageTradeGridDownAt4B:
    rts
PageTradeGridDownEnd:
.ENDS

; Render one row with upload disabled and rewind the ring by half a turn.
.BANK 4 SLOT 0
.ORG $6702
.SECTION "ScrollTradeGridUp" FORCE
ScrollTradeGridUp:
    lda.b gridUpload
    pha
    stz.b gridUpload
    jsr.w ScrollTradeGridDown
    pla
    sta.b gridUpload
    sta.b tradeUpdate
    clc
    lda.b #$06
    adc.b gridAfter
    sta.b gridAfter
    clc
    lda.b #$30
    adc.b gridCell
    cmp.b #$60
    bcc ScrollTradeGridUpAt1F
    sbc.b #$60
ScrollTradeGridUpAt1F:
    sta.b gridCell
    jsr.w PreviewTradeGrid
    rts
ScrollTradeGridUpEnd:
.ENDS

; Wait for plane transfer then draw three items and preview.
.BANK 4 SLOT 0
.ORG $6727
.SECTION "ScrollTradeGridDown" FORCE
ScrollTradeGridDown:
    lda.b tradeUpdate
    bne ScrollTradeGridDown
    ldy.b #$03
    jsr.w DrawTradeGridPage
    jsr.w PreviewTradeGrid
    rts
ScrollTradeGridDownEnd:
.ENDS

; Select the per-menu draw slot.
.BANK 4 SLOT 0
.ORG $6734
.SECTION "DrawTradeGridPage" FORCE
DrawTradeGridPage:
    lda.b #$10
    jsr.w DispatchTradeGrid
    rts
DrawTradeGridPageEnd:
.ENDS

; Select the per-menu preview slot.
.BANK 4 SLOT 0
.ORG $673A
.SECTION "PreviewTradeGrid" FORCE
PreviewTradeGrid:
    lda.b #$1A
    jsr.w DispatchTradeGrid
    rts
PreviewTradeGridEnd:
.ENDS

; Save pointer and end across commit. Redraw and test dialog result.
; On success show losses if needed and branch to the wide exit.
.BANK 4 SLOT 0
.ORG $6740
.SECTION "ConfirmTradeGrid" FORCE
ConfirmTradeGrid:
    lda.b gridStep
    bne ConfirmTradeGrid
    lda.b tradeSpriteX
    pha
    lda.b tradeSpriteY
    pha
    lda.b gridAfter
    pha
    lda.b #$22
    jsr.w DispatchTradeGrid
    pla
    sec
    sbc.b #$09
    sta.b gridAfter
    jsr.w WaitTradePlane
    jsr.w WaitTradeTransfer
    jsr.w PageTradeGridDown
    pla
    sta.b tradeSpriteY
    pla
    sta.b tradeSpriteX
    lda.b tradeDone
    bpl ConfirmTradeGridAt6C
    jsr.w TradeCue1810
    lda.b #$04
    sta.w wTradeActionTwo
    rep #$30
    jsr.w ClearTradeSupport
    jsr.w ShowTradeLossMarkers
    lda.w wTradeCounter
    ora.w wTradeCounterMid
    ora.w wTradeCounterHigh
    ora.w wTradeCounterTop
    beq ConfirmTradeGridAt64
    jsr.w TradeCue1982
    lda.w #$000C
    jsr.w ShowTradeNotice
    stz.w wTradeCounter
    stz.w wTradeCounterMid
    stz.w wTradeCounterHigh
    stz.w wTradeCounterTop
    lda.w #$0014
    jsr.w WaitTradeFrames
ConfirmTradeGridAt64:
    lda.w #$0028
    jsr.w WaitTradeFrames
    bra ExitTradeGrid
ConfirmTradeGridAt6C:
    sep #$30
    bne ConfirmTradeGridAt73
    jsr.w TradeCue1801
ConfirmTradeGridAt73:
    stz.b tradeDone
    lda.b #$5F
    sta.w $1A02
    rts
ConfirmTradeGridEnd:
.ENDS

; Confirm enters wide. B dispatch enters narrow, reading the same six bytes as
; LDA.b #04, TRB.b BD, REP #30. Both paths arrive at PLA with a word accumulator.
.BANK 4 SLOT 0
.ORG $67BB
.SECTION "ExitTradeGrid" FORCE
ExitTradeGrid:
    lda.w #$1404
    lda.w $30C2,x
ExitTradeGridEnd:
.ENDS

; Discard the indexed JSR return word 659D. Restore grid and task mask.
; Tail of the routine saves the window state and returns to the outer caller.
.BANK 4 SLOT 0
.ORG $67C1
.SECTION "PopTradeGridCall" FORCE
PopTradeGridCall:
    pla
    lda.w #$01BF
    ldx.w #$7A00
    ldy.w #$A873
    mvn $7E,$7E
    jsr.w InitTradeLossMarkers
    sep #$30
    clc
    lda.b #$F7
    adc.b gridAfter
    sta.b gridAfter
    lda.b #$01
    trb.b c4PendingTasks
    lda.b #$0E
    tsb.b c4PendingTasks
    lda.b #$2A
    jsr.w DispatchTradeGrid
    rts
PopTradeGridCallEnd:
.ENDS
