; Expand owned tactics. Build all labels once and place the pointer.
.BANK 4 SLOT 0
.ORG $885D
.SECTION "OpenTacticIndex" FORCE
OpenTacticIndex:
    jsr.w BuildTradeTactics
    stz.b ledgerCapacity
    stz.b ledgerAfter
    stz.b tradeTextY
    stz.b $C2
    jsr.w DrawTacticIndex
    jsr.w WaitTradePlane
    lda.b #$7F
    sta.w wTradePanelBand
    lda.b #$50
    sta.w wTradePanelLines
    lda.b #$18
    sta.b tradeSpriteX
    lda.b #$70
    sta.b tradeSpriteY
    lda.b #$20
    tsb.b c4PendingTasks
OpenTacticIndexEnd:
.ENDS

; Dispatch keys in a fixed three-column grid.
.BANK 4 SLOT 0
.ORG $8884
.SECTION "TickTacticIndex" FORCE
TickTacticIndex:
    jsr.w WaitTradeFrame
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
TickTacticIndexLoop0D:
    jsr.w NextC4Task
    beq TickTacticIndex
    jsr (TacticIndexButtons-10,x)
    bra TickTacticIndexLoop0D
TickTacticIndexEnd:
.ENDS

; Update description and pointer coordinates.
.BANK 4 SLOT 0
.ORG $88B3
.SECTION "FocusTactic" FORCE
FocusTactic:
    rep #$30
    jsr.w DrawTacticDescription
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$0800
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    ldx.b ledgerAfter
    lda.l TacticColumnX,x
    sta.b tradeSpriteX
    lda.l TacticRowY,x
    sta.b tradeSpriteY
    rts
FocusTacticEnd:
.ENDS

; Subtract three if in range.
.BANK 4 SLOT 0
.ORG $88D7
.SECTION "TacticIndexUp" FORCE
TacticIndexUp:
    lda.b ledgerAfter
    sec
    sbc.b #$03
    bcc TacticIndexUpAt0F
    sta.b ledgerAfter
    jsr.w TradeCue1810
    jsr.w FocusTactic
TacticIndexUpAt0F:
    rts
TacticIndexUpEnd:
.ENDS

; Add three if in range.
.BANK 4 SLOT 0
.ORG $88E7
.SECTION "TacticIndexDown" FORCE
TacticIndexDown:
    lda.b ledgerAfter
    clc
    adc.b #$03
    cmp.w wTradeTacticCount
    bcs TacticIndexDownAt12
    sta.b ledgerAfter
    jsr.w TradeCue1810
    jsr.w FocusTactic
TacticIndexDownAt12:
    rts
TacticIndexDownEnd:
.ENDS

; Step back across rows.
.BANK 4 SLOT 0
.ORG $88FA
.SECTION "TacticIndexLeft" FORCE
TacticIndexLeft:
    lda.b ledgerAfter
    beq TacticIndexLeftAt0D
    dec a
    sta.b ledgerAfter
    jsr.w TradeCue1810
    jsr.w FocusTactic
TacticIndexLeftAt0D:
    rts
TacticIndexLeftEnd:
.ENDS

; Stop at the actual count.
.BANK 4 SLOT 0
.ORG $8908
.SECTION "TacticIndexRight" FORCE
TacticIndexRight:
    lda.b ledgerAfter
    inc a
    cmp.w wTradeTacticCount
    beq TacticIndexRightAt10
    sta.b ledgerAfter
    jsr.w TradeCue1810
    jsr.w FocusTactic
TacticIndexRightAt10:
    rts
TacticIndexRightEnd:
.ENDS

; Draw every caption then upload the visible detail and list.
.BANK 4 SLOT 0
.ORG $8919
.SECTION "DrawTacticIndex" FORCE
DrawTacticIndex:
    jsr.w WaitTradePlane
    rep #$30
    lda.w wTradeTacticCount
    and.w #$00FF
DrawTacticIndexLoop0B:
    pha
    jsr.w DrawTacticEntry
    pla
    dec a
    bne DrawTacticIndexLoop0B
    jsr.w DrawTacticDescription
    lda.w #$0400
    sta.b tradePlaneOffset
    lda.w #$1A00
    sta.b tradePlaneLimit
    sep #$30
    lda.b #$01
    sta.b tradeUpdate
    rts
DrawTacticIndexEnd:
.ENDS

; Calculate the next text position from the running index.
.BANK 4 SLOT 0
.ORG $8940
.SECTION "DrawTacticEntry" FORCE
DrawTacticEntry:
    lda.w #$0000
    sta.b tradeGlyphLayout
    lda.b ledgerCapacity
    and.w #$00FF
    clc
    adc.w #$0008
    xba
    lsr a
    sta.b tradeTextX
    stz.b tradeTextY
    lda.b ledgerCapacity
    and.w #$00FF
    tax
    lda.w wTradeTacticIDs,x
    and.w #$00FF
    clc
    adc.w #$0055
    jsr.w DrawTradeCaption
    lda.w #$0002
    sta.b tradeGlyphLayout
    inc.b ledgerCapacity
    rts
DrawTacticEntryEnd:
.ENDS

; Draw the explanation and price from the shifted magnitude fields.
.BANK 4 SLOT 0
.ORG $896F
.SECTION "DrawTacticDescription" FORCE
DrawTacticDescription:
    lda.w #$02FE
    ldx.w #$2400
    ldy.w #$2401
    mvn $7E,$7E
    lda.w #$0200
    sta.b tradeTextX
    lda.b ledgerAfter
    and.w #$00FF
    tax
    lda.w wTradeTacticIDs,x
    and.w #$00FF
    pha
    clc
    adc.w #$006B
    jsr.w DrawTradeCaption
    lda.w #$0380
    sta.b tradeTextX
    pla
    asl a
    asl a
    asl a
    tax
    lda.l romTradeTactics+$2,x
    tay
    lda.l romTradeTactics+$1,x
    and.w #$00FF
    ldx.w #$0000
    jsr.w FormatShiftedTradeAmount
    lda.w #$0102
    sta.b tradeTextStyle
    ldx.w #DrawSavedTradeAmountSlot
    jsr.w RightAlignTradeText
    lda.w #$0002
    sta.b tradeTextStyle
    rts
DrawTacticDescriptionEnd:
.ENDS

; Discard the indexed call return and restore header band.
.BANK 4 SLOT 0
.ORG $89C1
.SECTION "CloseTacticIndex" FORCE
CloseTacticIndex:
    pla
    pla
    lda.b #$1F
    sta.w wTradePanelBand
    lda.b #$10
    sta.w wTradePanelLines
    rts
CloseTacticIndexEnd:
.ENDS
