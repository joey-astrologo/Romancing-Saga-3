; Low pairs 00..0F and 17..19 run the queue immediately. Remaining
; pairs defer processing and do not carry an actor offset in Y.
.BANK 0 SLOT 0
.ORG $1BDD
.SECTION "EventBelow20" FORCE
EventBelow20:
    rep #$20
    lda [dpEventCursor]
    sta.b dpEventArgument
    sep #$20
    cmp.b #$17
    beq QueueEventActorPair
    cmp.b #$18
    beq QueueEventActorPair
    cmp.b #$19
    beq QueueEventActorPair
    cmp.b #$10
    bcs DeferEventPair
QueueEventActorPair:
    rep #$20
    ldy.w #$FFFF
    lda.w wEventActor
    and.w #$00FF
    cmp.w #$00FF
    beq RunEventPair
    xba                         ; Y = actor number * $40 or $FFFF
    lsr a
    lsr a
    tay
RunEventPair:
    lda.b dpEventArgument
    jsr.w EnqueueFieldAction
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
    jsr.w ProcessFieldActions
    rts
DeferEventPair:
    rep #$20
    lda.b dpEventArgument
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
    rts
EventBelow20End:
.ENDS

; One-byte glyph. Request a slot if absent, then retry on another tick.
.BANK 0 SLOT 0
.ORG $1C29
.SECTION "EventAtLeast50" FORCE
EventAtLeast50:
    sta.b dpEventArgument
    stz.b dpEventArgument+$1
    ldy.w wTextSlotOffset
    lda.w wFieldSlots,y
    bne RenderShortEventGlyph
    lda.b #$01
    jsr.w OpenActorWindow
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    rts
RenderShortEventGlyph:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    jsl.l DrawEventGlyph
    rts
EventAtLeast50End:
.ENDS

; Shared 20..23. Swap the stream pair for the renderer.
.BANK 0 SLOT 0
.ORG $1C50
.SECTION "EventWideGlyph" FORCE
EventWideGlyph:
    ldy.w wTextSlotOffset
    lda.w wFieldSlots,y
    bne RenderWideEventGlyph
    lda.b #$01
    jsr.w OpenActorWindow
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    rts
RenderWideEventGlyph:
    rep #$20
    lda [dpEventCursor]
    xba
    sta.b dpEventArgument
    inc.b dpEventCursor
    inc.b dpEventCursor
    sep #$20
    jsl.l DrawEventGlyph
    rts
EventWideGlyphEnd:
.ENDS

; Advance in this bank. Fall through to the end check.
.BANK 0 SLOT 0
.ORG $1C7A
.SECTION "AdvanceEventByte" FORCE
AdvanceEventByte:
    rep #$20
    inc.b dpEventCursor         ; 16-bit cursor, no bank carry
AdvanceEventByteEnd:
.ENDS

; Only equality ends a range. This does not guard an overshoot.
.BANK 0 SLOT 0
.ORG $1C7E
.SECTION "CheckAdvancedEvent" FORCE
CheckAdvancedEvent:
    rep #$20
    lda.b dpEventCursor
    cmp.b dpEventEnd
    sep #$20
    bne LeaveEventBoundary
    jsr.w PopEventRange
LeaveEventBoundary:
    rts
CheckAdvancedEventEnd:
.ENDS

; Slot 46 or a reserved extended selector. Consume the current byte.
.BANK 0 SLOT 0
.ORG $1C8C
.SECTION "SkipEventSelector" FORCE
SkipEventSelector:
    jmp.w AdvanceEventByte
SkipEventSelectorEnd:
.ENDS

; Move to the selector. Leave the cursor there for the handler.
.BANK 0 SLOT 0
.ORG $1C8F
.SECTION "DispatchExtendedEvent" FORCE
DispatchExtendedEvent:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (ExtendedEventHandlers,x)
DispatchExtendedEventEnd:
.ENDS

; 2E returns even before reaching the directory boundary.
.BANK 0 SLOT 0
.ORG $2779
.SECTION "ReturnFromEvent" FORCE
ReturnFromEvent:
    jsr.w PopEventRange
    rts
ReturnFromEventEnd:
.ENDS

; 43 discards all suspended ranges before closing.
.BANK 0 SLOT 0
.ORG $277D
.SECTION "AbandonEventChain" FORCE
AbandonEventChain:
    stz.b dpEventDepth
    jmp.w FinishEventChain
AbandonEventChainEnd:
.ENDS

; Pop five-byte frames until a nonempty suffix is found. The frame
; restores the bank last. wCurrentEvent is not part of the frame.
.BANK 0 SLOT 0
.ORG $3756
.SECTION "PopEventRange" FORCE
PopEventRange:
    lda.b dpEventDepth
    beq FinishEventChain
    dec.b dpEventDepth
    lda.b dpEventDepth
    asl a
    asl a
    clc
    adc.b dpEventDepth
    rep #$20
    and.w #$00FF
    tax
    lda.w wEventStack+$3,x
    sta.b dpEventEnd
    lda.w wEventStack,x
    sta.b dpEventCursor         ; Restore the saved low word
    cmp.b dpEventEnd
    bne RestoreEventBank
    sep #$20
    bra PopEventRange
RestoreEventBank:
    sep #$20
    lda.w wEventStack+$2,x
    sta.b dpEventBank
    rts
PopEventRangeEnd:
.ENDS

; Close remaining text, clear script state and wait for display work.
; Apply a pending facing change to an eligible actor. Reset pad repeat.
.BANK 0 SLOT 0
.ORG $3783
.SECTION "FinishEventChain" FORCE
FinishEventChain:
    ldy.w wTextSlotOffset
    lda.w wFieldSlots,y
    beq ClearEventState
    jsr.w WaitForDialogue
WaitEventSlotClose:
    ldy.w wTextSlotOffset
    lda.w wFieldSlots,y
    beq ClearEventState
    jsr.w CloseCurrentSlot
    jsr.w RunSpriteFrame
    jsr.w RunLightFrame
    bra WaitEventSlotClose
ClearEventState:
    stz.w wTextPreset
    stz.b dpEventActive
    stz.w wEventCancelEnabled
    stz.w wTextMode
    lda.w wResetScrollAfterEvent
    beq SyncEventExit
    lda.w $D2D8
    and.b #$20
    bne RestoreEventScroll
    stz.w wBg3ScrollPending
RestoreEventScroll:
    stz.w wResetScrollAfterEvent
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    lda.b #$00
    sta.l BG3VOFS
    sta.l BG3VOFS
    lda.b #$00
    sta.l BG3HOFS
    sta.l BG3HOFS
SyncEventExit:
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jsr.w SetMapBgMode
    lda.w wEventFacing
    cmp.b #$FF
    beq ResetEventRepeat
    lda.w wEventActor
    cmp.b #$FF
    beq ResetEventRepeat
    rep #$20
    and.w #$00FF
    xba
    lsr a                       ; Actor index to byte offset
    lsr a
    tax
    sep #$20
    lda.w wFieldObjects+$18,x
    and.b #$08
    bne ResetEventRepeat
    lda.w wEventFacing
    and.b #$03
    sta.w wFieldObjects+$F,x
    lda.w wFieldObjects+$D,x
    ora.b #$80
    sta.w wFieldObjects+$D,x
    lda.b #$FF
    sta.w wEventFacing
ResetEventRepeat:
    lda.b #$1E
    sta.w wPadRepeatDelay
    rep #$20
    stz.w wPadRepeat
    sep #$20
    rts
FinishEventChainEnd:
.ENDS
