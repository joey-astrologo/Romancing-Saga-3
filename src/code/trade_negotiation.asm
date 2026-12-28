; Dim until button 1000 then restore brightness and flags.
.BANK 4 SLOT 0
.ORG $4203
.SECTION "DimTradePanel" FORCE
DimTradePanel:
    php
    sep #$20
    lda.b #$0A
    sta.l INIDISP
    lda.b #$08
    trb.b $BD
    lda.b #$08
    tsb.b $BE
    jsr.w TradeCue1806
    rep #$20
    lda.w #$1000
    jsr.w WaitTradeButtons
    sep #$20
    stz.b $B6
    lda.b #$08
    trb.b $BE
    lda.b #$08
    tsb.b $BD
    lda.b #$0F
    sta.l INIDISP
    jsr.w TradeCue1806
    plp
    rts
DimTradePanelEnd:
.ENDS

; Initial choice in X. Prepare the negotiation panel.
.BANK 4 SLOT 0
.ORG $68A0
.SECTION "StartNegotiation" FORCE
StartNegotiation:
    stx.b tradeCursor
    jsr.w ResumeBidInput
    jsr.w TradeCue1810
StartNegotiationEnd:
.ENDS

; Run action timers, wait for frame, exit on either result.
.BANK 4 SLOT 0
.ORG $68A8
.SECTION "TickNegotiation" FORCE
TickNegotiation:
    jsr.w TryFirstBid
    jsr.w UpdateBidTimers
    jsr.w WaitTradeFrame
    rep #$30
    lda.b tradeButtons
    sta.b c4Tasks
    stz.b c4TaskBit
    sep #$30
    lda.b tradeResult
    beq DispatchBidInput
    jsr.w EndNegotiation
TickNegotiationEnd:
.ENDS

; Drain one input mask before the next update.
.BANK 4 SLOT 0
.ORG $68C2
.SECTION "DispatchBidInput" FORCE
DispatchBidInput:
    jsr.w NextC4Task
    beq TickNegotiation
    jsr (TradeBidButtons-10,x)
    bra DispatchBidInput
DispatchBidInputEnd:
.ENDS

; Wrap back to the last enabled option.
.BANK 4 SLOT 0
.ORG $68E4
.SECTION "PreviousBidOption" FORCE
PreviousBidOption:
    lda.b tradeCursor
    bmi EndBidHighlight
    bne StepPreviousBid
    lda.w wTradeOptionCount
StepPreviousBid:
    dec a
    bra HighlightBidOption
PreviousBidOptionEnd:
.ENDS

; Advance with wrap. Negative cursor inhibits movement.
.BANK 4 SLOT 0
.ORG $68F0
.SECTION "NextBidOption" FORCE
NextBidOption:
    lda.b tradeCursor
    bmi EndBidHighlight
    inc a
    cmp.w wTradeOptionCount
    bcc HighlightBidOption
    lda.b #$00
NextBidOptionEnd:
.ENDS

; Redraw and highlight two rows of twelve tile words.
.BANK 4 SLOT 0
.ORG $68FC
.SECTION "HighlightBidOption" FORCE
HighlightBidOption:
    cmp.b tradeCursor
    beq PaintBidSelection
    sta.b tradeCursor
    jsr.w TradeCue1810
PaintBidSelection:
    rep #$30
    jsr.w RenderBidOptions
    lda.b tradeCursor
    and.w #$00FF
    xba
    lsr a
    adc.w #$01E2
    tax
    ldy.w #$000C
PaintBidHighlight:
    lda.w #$E3FF
    and.w $6000,x
    ora.w #$0400
    sta.w $6000,x
    lda.w #$E3FF
    and.w $6040,x
    ora.w #$0400
    sta.w $6040,x
    inx
    inx
    dey
    bne PaintBidHighlight
    lda.w #$61A0
    sta.b tradeSource
    lda.w #$68D0
    sta.b tradeDestination
    lda.w #$0300
    sta.b tradeLength
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
EndBidHighlight:
    rts
HighlightBidOptionEnd:
.ENDS

; Restore cursor when a prompt is open.
.BANK 4 SLOT 0
.ORG $694B
.SECTION "CancelBidPrompt" FORCE
CancelBidPrompt:
    lda.b tradeCursor
    bpl EndBidCancel
    jsr.w TradeCue1802
    lda.b tradeSavedCursor
    sta.b tradeCursor
    bra PaintBidSelection
EndBidCancel:
    rts
CancelBidPromptEnd:
.ENDS

; No options means no change. Negative cursor denotes
; the alternate panel.
.BANK 4 SLOT 0
.ORG $6959
.SECTION "ToggleBidPrompt" FORCE
ToggleBidPrompt:
    lda.w wTradeOptionCount
    beq EndBidPrompt
    jsr.w TradeCue1810
    stz.b $B6
    lda.b tradeCursor
    bpl OpenBidPrompt
    lda.b tradeSavedCursor
    sta.b tradeCursor
    bra PaintBidSelection
OpenBidPrompt:
    lda.b tradeCursor
    sta.b tradeSavedCursor
    lda.b #$FF
    sta.b tradeCursor
    rep #$30
    jsr.w RestoreBidRows
    jsr.w DrawBidPrompt
    lda.w #$61A0
    sta.b tradeSource
    lda.w #$68D0
    sta.b tradeDestination
    lda.w #$0300
    sta.b tradeLength
    sep #$30
    lda.b #$03
    sta.b tradeTransfer
EndBidPrompt:
    rts
ToggleBidPromptEnd:
.ENDS

; Pack twelve half-rows into scratch.
.BANK 4 SLOT 0
.ORG $6993
.SECTION "SaveBidRows" FORCE
SaveBidRows:
    ldx.w #$61A0
    ldy.w #$A141
PackBidRow:
    lda.w #$001F
    mvn $7E,$7E
    clc
    txa
    adc.w #$0020
    tax
    cpy.w #$A2C1
    bne PackBidRow
    rts
SaveBidRowsEnd:
.ENDS

; ED templates. Select an option every second row and
; substitute the last template after the final choice.
.BANK 4 SLOT 0
.ORG $69AB
.SECTION "RenderBidOptions" FORCE
RenderBidOptions:
    lda.w wTradeOptionCount
    and.w #$00FF
    beq DrawBidPrompt
    stz.b $8C
    stz.b $8E
    ldx.w #$5801
    ldy.w #$61A0
CopyOptionRow:
    lda.w #$001F
    mvn $ED,$7E
    cpx.w #$5981
    beq EndBidRows
    clc
    tya
    adc.w #$0020
    tay
    lda.b $8E
    bit.w #$0001
    bne NextBidRow
    sep #$20
    lda.b $8C
    cmp.w wTradeOptionCount
    rep #$30
    bne PickBidRow
    ldx.w #$5961
    bra NextBidRow
PickBidRow:
    tax
    lda.w wTradeOptions,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    adc.w #$5821
    tax
    inc.b $8C
NextBidRow:
    inc.b $8E
    bra CopyOptionRow
EndBidRows:
    rts
RenderBidOptionsEnd:
.ENDS

; Inverse of the packed half-row copy.
.BANK 4 SLOT 0
.ORG $69FD
.SECTION "RestoreBidRows" FORCE
RestoreBidRows:
    ldx.w #$A141
    ldy.w #$61A0
UnpackBidRow:
    lda.w #$001F
    mvn $7E,$7E
    clc
    tya
    adc.w #$0020
    tay
    cpx.w #$A2C1
    bne UnpackBidRow
    rts
RestoreBidRowsEnd:
.ENDS

; Copy four rows and clear the low byte of B6.
.BANK 4 SLOT 0
.ORG $6A15
.SECTION "DrawBidPrompt" FORCE
DrawBidPrompt:
    ldx.w #$5981
    ldy.w #$61A0
CopyPromptRow:
    lda.w #$001F
    mvn $ED,$7E
    clc
    tya
    adc.w #$0020
    tay
    cpx.w #$5A01
    bne CopyPromptRow
    lda.w #$00FF
    trb.b $B6
    rts
DrawBidPromptEnd:
.ENDS

; Convert the CDF4 total and update relations for
; participating companies. Select action four.
.BANK 4 SLOT 0
.ORG $6A32
.SECTION "ApplyBidOptionFour" FORCE
ApplyBidOptionFour:
    jsr.w TradeCue1810
    rep #$30
    lda.w #$163C
    jsr.w EnqueueTradeNotice
    lda.w $CDF4
    ldx.w $CDF6
    ldy.w $CDF8
    jsr.w FormatTradeAmount
    lda.b $00
    sta.w $AAAA
    lda.b $02
    sta.w $AAAC
    lda.b $04
    sta.w $AAAE
    lda.b $06
    sta.w $AAB0
    lda.w $CDF4
    ldx.w $CDF6
    ldy.w $CDF8
    jsr.w DeriveBidUnit
    lda.b $08
    sta.w $AAEE
    lda.b $0A
    ldx.b $0C
    ldy.b $0E
    jsr.w FormatTradeAmount
    lda.b $00
    sta.w $AAB2
    lda.b $02
    sta.w $AAB4
    lda.b $04
    sta.w $AAB6
    lda.b $06
    sta.w $AAB8
    lda.w $CDDE
    and.w #$00FF
    tay
    lda.w #$2000
    ldx.w #$0000
    jsr.w DivideTradeAmount
    sep #$30
    ldy.b #$00
UpdateTradeParticipant:
    lda.w wTradeParticipantIDs,y
    tax
    rep #$30
    lda.w wTradeOwners,x
    and.w #$007F
    cmp.w #$0015
    bcs NextTradeParticipant
    tax
    lda.w wTradeRelations,x
    and.w #$00FF
    cmp.b $00
    bcc NextTradeParticipant
    dec.w wTradeRelations,x
NextTradeParticipant:
    sep #$30
    iny
    cpy.w wTradeParticipants
    bne UpdateTradeParticipant
    lda.b #$04
    sta.w wTradeActionTwo
    lda.b #$FF
    sta.b tradeDone
    bra ResumeBidInput
ApplyBidOptionFourEnd:
.ENDS

; Long relative transfer from the adjacent confirm handler.
.BANK 4 SLOT 0
.ORG $6AD1
.SECTION "JumpToBidOptionFour" FORCE
JumpToBidOptionFour:
    brl ApplyBidOptionFour
JumpToBidOptionFourEnd:
.ENDS

; Save low three selection bits. Four uses a separate flow.
.BANK 4 SLOT 0
.ORG $6AD4
.SECTION "ConfirmBidOption" FORCE
ConfirmBidOption:
    stz.b $B6
    lda.b tradeCursor
    bmi CloseBidInput
    lda.b #$07
    trb.w wTradeSelection
    ldx.b tradeCursor
    lda.w wTradeOptions,x
    tsb.w wTradeSelection
    cmp.b #$04
    beq JumpToBidOptionFour
    asl a
    sta.b $3A
    rep #$30
    lda.w #$AA9E
    sta.b tradeOther
    sep #$30
    jsr.w EnterTradeGrid
ConfirmBidOptionEnd:
.ENDS

; Refresh cursor and delay counters. Done exits the loop.
.BANK 4 SLOT 0
.ORG $6AFA
.SECTION "ResumeBidInput" FORCE
ResumeBidInput:
    lda.b #$20
    trb.b $BD
    stz.b $A3
    lda.b #$55
    sta.w $1A00
    sta.w $1A02
    jsr.w PaintBidSelection
    lda.b #$0A
    sta.b $B4
    lda.b #$04
    sta.b $B5
    lda.b tradeDone
    stz.b tradeDone
    bne EndNegotiation
    rts
ResumeBidInputEnd:
.ENDS

; Freeze both sides and compare four packed decimal words.
; Clear velocity on borrow.
.BANK 4 SLOT 0
.ORG $6B1A
.SECTION "CloseBidInput" FORCE
CloseBidInput:
    jsr.w TradeCue1810
    lda.b #$FF
    sta.w wTradeDelayOne
    sta.w wTradeDelayTwo
    sta.w wTradeLocked
    lda.b #$80
    sta.b tradeDrive
    rep #$30
    sed
    sec
    lda.w wTradeBidOne
    sbc.w wTradeBidTwo
    lda.w $AA49
    sbc.w $AAA4
    lda.w $AA4B
    sbc.w $AAA6
    lda.w $AA4D
    sbc.w $AAA8
    cld
    bcs EndNegotiation
    stz.b tradeFraction
    stz.b tradeVelocity
CloseBidInputEnd:
.ENDS

; Drop the inner return and restore the panel.
.BANK 4 SLOT 0
.ORG $6B4F
.SECTION "EndNegotiation" FORCE
EndNegotiation:
    rep #$30
    pla
    jsr.w WaitTradeTransfer
    jsr.w RestoreBidRows
    lda.w #$61A0
    sta.b tradeSource
    lda.w #$68D0
    sta.b tradeDestination
    lda.w #$0300
    sta.b tradeLength
    lda.w #$0003
    tsb.b tradeTransfer
    ldx.w #$AA9E
    jsr.w SetTradeCoinGoal
    sep #$30
    jsr.w WaitTradeTransfer
    rts
EndNegotiationEnd:
.ENDS

; Empty action on first side.
.BANK 4 SLOT 0
.ORG $703A
.SECTION "TradeFirstIdle" FORCE
TradeFirstIdle:
    rts
TradeFirstIdleEnd:
.ENDS

; Pass AA43 record to the shared action routine.
.BANK 4 SLOT 0
.ORG $703B
.SECTION "TradeFirstBid" FORCE
TradeFirstBid:
    ldx.w #$AA43
    jsr.w StepTradeOffer
    rts
TradeFirstBidEnd:
.ENDS

; Empty action on second side.
.BANK 4 SLOT 0
.ORG $7042
.SECTION "TradeSecondIdle" FORCE
TradeSecondIdle:
    rts
TradeSecondIdleEnd:
.ENDS

; Pass AA9E record to the shared action routine.
.BANK 4 SLOT 0
.ORG $7043
.SECTION "TradeSecondBid" FORCE
TradeSecondBid:
    ldx.w #$AA9E
    jsr.w StepTradeOffer
    rts
TradeSecondBidEnd:
.ENDS

; With no current action or delay install action 04.
.BANK 4 SLOT 0
.ORG $704A
.SECTION "TryFirstBid" FORCE
TryFirstBid:
    lda.w wTradeActionOne
    bne EndFirstBid
    lda.w wTradeDelayOne
    bne EndFirstBid
    lda.b #$04
    sta.w wTradeActionOne
    jsr.w ChooseRivalBid
EndFirstBid:
    rts
TryFirstBidEnd:
.ENDS

; Check both fields before calling 6847.
.BANK 4 SLOT 0
.ORG $705D
.SECTION "TrySecondBid" FORCE
TrySecondBid:
    lda.w wTradeActionTwo
    bne EndSecondBid
    lda.w wTradeDelayTwo
    bne EndSecondBid
    jsr.w CheckBidLock
EndSecondBid:
    rts
TrySecondBidEnd:
.ENDS

; Skip frozen and decided negotiations. Compare four words
; and normalize the two sides using division and multiplication.
.BANK 4 SLOT 0
.ORG $706B
.SECTION "CalculateBidDrive" FORCE
CalculateBidDrive:
    lda.w wTradeLocked
    and.w #$00FF
    bne SkipBidDrive
    lda.b tradeResult
    and.w #$00FF
    beq CompareTradeBids
SkipBidDrive:
    rts
CompareTradeBids:
    ldx.w #$AA9E
    ldy.w #$AA43
    sec
    lda.w wTradeBidTwo
    sbc.w wTradeBidOne
    lda.w $AAA4
    sbc.w $AA49
    lda.w $AAA6
    sbc.w $AA4B
    lda.w $AAA8
    sbc.w $AA4D
    bcs ConvertLeadingBid
    ldx.w #$AA43
    ldy.w #$AA9E
ConvertLeadingBid:
    stx.b $16
    sty.b $18
    clc
    lda.b $16
    adc.w #$0004
    tax
    ldy.w #$0004
    jsr.w ParseTradeAmount
    lda.w #$0A00
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    lda.b $90
    pha
    lda.b $8E
    and.w #$FF00
    sta.l WRDIVL
    lda.w #$0B06
    ldx.w #$0008
    ldy.w #$0030
    jsr.w NormalizeTradeValue
    sep #$30
    lda.b $8F
    sta.l WRDIVB
    rep #$30
    sec
    pla
    sbc.b $90
    sec
    sbc.w #$0002
    and.w #$00FF
    xba
    ora.w #$0006
    pha
    lda.l $004214
    sta.b $00
    stz.b $02
    stz.b $04
    pla
    ldx.w #$0A00
    txy
CalculateBidDriveEnd:
.ENDS

; Clamp intermediate to 0FFF and scaled value to 7FFF.
; A direction reversal resets accumulated velocity.
.BANK 4 SLOT 0
.ORG $7100
.SECTION "ScaleBidDrive" FORCE
ScaleBidDrive:
    jsr.w ShiftTradeBytes
    sep #$20
    ldx.b $16
    lda.w $0003,x
    sta.l WRMPYA
    lda.b tradeIntensity
    sta.l WRMPYB
    rep #$30
    lda.b $00
    and.w #$F000
    ora.b $02
    ora.b $04
    beq MultiplyBidDrive
    lda.w #$0FFF
    sta.b $00
MultiplyBidDrive:
    lda.l RDMPYL
    ldx.w #$0000
    ldy.b $00
    jsr.w MultiplyTradeAmount
    lsr.b $02
    ror.b $00
    lsr.b $02
    ror.b $00
    sep #$20
    lda.b $00
    asl a
    lda.b $01
    adc.b #$00
    sta.b $01
    lda.b $02
    adc.b #$00
    sta.b $02
    lda.b $03
    adc.b #$00
    sta.b $03
    rep #$30
    lda.b $00
    and.w #$8000
    ora.b $02
    beq ApplyDriveDirection
    lda.w #$7FFF
    sta.b $00
ApplyDriveDirection:
    lda.b $01
    and.w #$00FF
    ldy.w #$0000
    ldx.b $16
    cpx.w #$AA9E
    beq StoreDriveDirection
    ldy.w #$0080
    eor.w #$FFFF
    inc a
StoreDriveDirection:
    sep #$30
    sta.b tradeDrive
    tya
    eor.b tradeVelocitySign
    bpl EndBidDrive
    stz.b tradeFraction
    stz.b tradeVelocity
    stz.b tradeVelocitySign
EndBidDrive:
    rep #$30
    rts
ScaleBidDriveEnd:
.ENDS

; Update video and consume discrete nudges before motion.
.BANK 4 SLOT 0
.ORG $7189
.SECTION "UpdateBidGauge" FORCE
UpdateBidGauge:
    rep #$30
    lda.w #$641F
    sta.w $2116
    lda.l $7EAA9B
    jsr.w FillBidBar
    lda.l $7EAAF6
    jsr.w FillBidBar
    sep #$30
    lda.b tradeNudge
    beq AccelerateBidGauge
    bmi NegativeBidNudge
    inc.b tradeGaugeHigh
    dec.b tradeNudge
    rts
NegativeBidNudge:
    dec.b tradeGaugeHigh
    inc.b tradeNudge
    rts
UpdateBidGaugeEnd:
.ENDS

; Accumulate twice the signed drive in 24 bits.
.BANK 4 SLOT 0
.ORG $71B1
.SECTION "AccelerateBidGauge" FORCE
AccelerateBidGauge:
    ldx.b #$00
    lda.b tradeDrive
    sta.b $70
    bpl ExtendBidDrive
    ldx.b #$FF
ExtendBidDrive:
    stx.b $71
    stx.b $72
    asl.b $70
    rol.b $71
    clc
    lda.b $70
    adc.b tradeFraction
    sta.b tradeFraction
    lda.b $71
    adc.b tradeVelocity
    sta.b tradeVelocity
    lda.b $72
    adc.b tradeVelocitySign
    sta.b tradeVelocitySign
AccelerateBidGaugeEnd:
.ENDS

; REP clears carry. Negative steps lose on borrow, positive
; steps win on carry. Saturate and publish the high byte.
.BANK 4 SLOT 0
.ORG $71D6
.SECTION "MoveBidGauge" FORCE
MoveBidGauge:
    rep #$31
    lda.b tradeVelocity
    bpl PositiveBidStep
    adc.b tradeGauge
    bcs WriteNegativeStep
    dec.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$0000
WriteNegativeStep:
    bra PublishBidGauge
PositiveBidStep:
    adc.b tradeGauge
    bcc PublishBidGauge
    inc.b tradeResult
    stz.b tradeDrive
    stz.b tradeVelocity
    lda.w #$FFFF
PublishBidGauge:
    sta.b tradeGauge
    sep #$30
    xba
    sta.l $7EA861
    sta.l $7EA867
    sta.l $7EA86A
    sta.l $7EA870
    rts
MoveBidGaugeEnd:
.ENDS

; While the timer gate is open, increase intensity every
; 600 ticks up to 100.
.BANK 4 SLOT 0
.ORG $73F3
.SECTION "UpdateBidTimers" FORCE
UpdateBidTimers:
    lda.w wTradeActionOne
    cmp.b #$02
    beq RunBidActions
    lda.w wTradeActionTwo
    cmp.b #$02
    beq RunBidActions
    jsr.w TickTradeNotice
    lda.w $AB09
    cmp.w $AB0A
    bne RunBidActions
    rep #$30
    lda.b tradeElapsed
    inc a
    cmp.w #$0258
    bcc StoreBidTime
    sep #$30
    lda.b tradeIntensity
    cmp.b #$64
    bcs NotifyBidTimer
    inc.b tradeIntensity
NotifyBidTimer:
    rep #$30
    lda.w #$043C
    jsr.w EnqueueTradeNotice
    stz.b $52
    lda.w #$223C
    jsr.w EnqueueTradeNotice
    lda.w #$0000
StoreBidTime:
    sta.b tradeElapsed
UpdateBidTimersEnd:
.ENDS

; Action is already a word offset. First side takes priority.
; Decrement nonzero cooldowns after dispatch.
.BANK 4 SLOT 0
.ORG $7435
.SECTION "RunBidActions" FORCE
RunBidActions:
    rep #$30
    lda.w wTradeActionTwo
    and.w #$00FF
    cmp.w #$0002
    beq TrySecondAction
    lda.w wTradeDelayOne
    and.w #$00FF
    bne TrySecondAction
    lda.w wTradeActionOne
    and.w #$00FF
    beq TrySecondAction
    tax
    lda.w #$AA43
    sta.b tradeSide
    lda.w #$AA9E
    sta.b tradeOther
    jsr (TradeFirstActions,x)
    bra DecreaseBidDelays
TrySecondAction:
    lda.w wTradeDelayTwo
    and.w #$00FF
    bne DecreaseBidDelays
    lda.w wTradeActionTwo
    and.w #$00FF
    tax
    lda.w #$AA9E
    sta.b tradeSide
    lda.w #$AA43
    sta.b tradeOther
    jsr (TradeSecondActions,x)
DecreaseBidDelays:
    sep #$30
    lda.w wTradeDelayOne
    beq DecreaseSecondDelay
    dec.w wTradeDelayOne
DecreaseSecondDelay:
    lda.w wTradeDelayTwo
    beq EndBidActions
    dec.w wTradeDelayTwo
EndBidActions:
    jsr.w TickTradeCoins
    rts
RunBidActionsEnd:
.ENDS
