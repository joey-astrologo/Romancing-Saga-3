; A8, X16. Step pending actions and rebuild the object list. Surround
; the VBlank wait with display services. No event interpretation.
.BANK 0 SLOT 0
.ORG $0695
.SECTION "RunInitialFrame" FORCE
RunInitialFrame:
    jsr.w ProcessFieldActions
    jsr.w UpdateFieldObjects
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    rts
RunInitialFrameEnd:
.ENDS

; Static long-call adapter for RunFieldFrame.
.BANK 0 SLOT 0
.ORG $06A6
.SECTION "RunFieldFrameLong" FORCE
RunFieldFrameLong:
    jsr.w RunFieldFrame
    rtl
RunFieldFrameLongEnd:
.ENDS

; Second copy of the short frame sequence used during events.
.BANK 0 SLOT 0
.ORG $06D6
.SECTION "RunLightFrame" FORCE
RunLightFrame:
    jsr.w ProcessFieldActions
    jsr.w UpdateFieldObjects
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    rts
RunLightFrameEnd:
.ENDS

; Static long-call adapter for the event-safe frame sequence.
.BANK 0 SLOT 0
.ORG $06E7
.SECTION "RunFrameWithoutVmLong" FORCE
RunFrameWithoutVmLong:
    jsr.w RunFrameWithoutVm
    rtl
RunFrameWithoutVmLongEnd:
.ENDS

; Advance field work during event waits without recursively entering
; the VM. Interior JSR entries at 06F1 and 06F4 skip earlier stages.
.BANK 0 SLOT 0
.ORG $06EB
.SECTION "RunFrameWithoutVm" FORCE
RunFrameWithoutVm:
    jsr.w ProcessFieldActions
    jsr.w UpdateFieldObjects
RunFrameAfterObjects:
    jsr.w CheckFieldControls
RunSpriteFrame:
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow
    jsl.l StepSmallSlotsLong
    jsl.l StepTimedStreamLong
    jsl.l StepTimedSlots
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jsr.w BeginScrollUpdate
    rts
RunFrameWithoutVmEnd:
.ENDS

; Temporarily increment 8B across a transfer frame, then clear it.
; The scroll update tests the word at 8B, including its high byte.
.BANK 0 SLOT 0
.ORG $0714
.SECTION "RunTransferFrame" FORCE
RunTransferFrame:
    inc.b dpFrameFreeze
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jsr.w BeginScrollUpdate
    stz.b dpFrameFreeze
    rtl
RunTransferFrameEnd:
.ENDS

; Static long adapter. Save X and D and use D=0. Requires 16-bit X.
.BANK 0 SLOT 0
.ORG $0726
.SECTION "RandomRangeLong" FORCE
RandomRangeLong:
    phx
    phd
    ldx.w #$0000
    phx
    pld
    jsr.w RandomRange
    pld
    plx
    rtl
RandomRangeLongEnd:
.ENDS

; A8. Advance the byte state by 3*state + phase. Phase cycles 0..14.
; Replace the inclusive upper bound with the range length modulo 256.
; Return state on wrap, otherwise lower bound plus division remainder.
.BANK 0 SLOT 0
.ORG $0733
.SECTION "RandomRange" FORCE
RandomRange:
    lda.b dpRngState
    asl a
    clc
    adc.b dpRngState
    clc
    adc.b dpRngPhase
    sta.b dpRngState
    inc.b dpRngPhase
    lda.b dpRngPhase
    cmp.b #$0F
    bcc SetRandomDivisor
    stz.b dpRngPhase
SetRandomDivisor:
    lda.b dpRangeHigh
    sec
    sbc.b dpRangeLow
    inc a
    sta.b dpRangeHigh
    beq ReturnFullRange         ; A zero divisor selects the full byte range.
    lda.b dpRngState
    sta.l WRDIVL
    lda.b #$00
    sta.l WRDIVH
    lda.b dpRangeHigh
    sta.l WRDIVB
    nop                         ; Nine NOPs before reading the hardware remainder.
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    lda.l RDMPYL
    clc
    adc.b dpRangeLow
    rts
ReturnFullRange:
    lda.b dpRngState
    rts
RandomRangeEnd:
.ENDS

; A zero brightness or skip request takes a short path. Otherwise
; step frames without the VM down to black, force blank and disable NMI.
.BANK 0 SLOT 0
.ORG $08C6
.SECTION "FadeOutAndBlank" FORCE
FadeOutAndBlank:
    lda.b dpDisplayControl
    and.b #$0F
    beq ConsumeFadeOutSkip
    lda.w wSkipFadeOut
    bne ConsumeFadeOutSkip
    lda.w wSuppressFades
    bne WaitForBlank
    lda.b #$10
    sta.w wFading
NextFadeOutStep:
    cmp.b #$00
    beq BlankAfterFade
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    sta.b dpDisplayControl
    beq BlankAfterFade
    sta.l INIDISP
    bra NextFadeOutStep
ConsumeFadeOutSkip:
    stz.w wSkipFadeOut
WaitForBlank:
    jsl.l WaitForVBlank
BlankAfterFade:
    jsr.w ShowBlackBackdrop
    stz.w wFading
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    rts
FadeOutAndBlankEnd:
.ENDS

; Fade out one step per VBlank. Apply inverse brightness to all four
; mosaic layers. Leave display blanked and interrupts disabled.
.BANK 0 SLOT 0
.ORG $090B
.SECTION "FadeOutMosaic" FORCE
FadeOutMosaic:
    lda.b #$10
    sta.w wFading
NextMosaicStep:
    cmp.b #$00
    beq BlankAfterMosaic
    pha
    jsl.l WaitForVBlank
    pla
    dec a
    sta.b dpDisplayControl
    beq BlankAfterMosaic
    sta.l INIDISP
    pha
    sta.b $8D
    lda.b #$10
    sec
    sbc.b $8D
    asl a
    asl a
    asl a
    asl a
    ora.b #$0F
    sta.l MOSAIC
    pla
    bra NextMosaicStep
BlankAfterMosaic:
    jsr.w ShowBlackBackdrop
    stz.w wFading
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    rts
FadeOutMosaicEnd:
.ENDS

; Gate the 31 fixed-color steps. Select the alternate transfer path at exit.
.BANK 0 SLOT 0
.ORG $094D
.SECTION "BeginFixedColorFade" FORCE
BeginFixedColorFade:
    jsl.l WaitForVBlank
    lda.w wFadeRequest
    bne SetupFixedColor
    lda.w wSuppressFades
    bne EnterAlternateTransferMode
SetupFixedColor:
    lda.b #$00
    sta.l CGWSEL
    sta.l COLDATA
    lda.b #$2F
    sta.l CGADSUB
    jsl.l SplitObjectPalettes
    lda.b #$00
IncreaseFixedColor:
    inc a
    cmp.b #$20
    beq EnterAlternateTransferMode
    pha
    jsl.l WaitForVBlank
    pla
    pha
    ora.b #$E0
    sta.l COLDATA
    jsl.l RaiseObjectPalettes
    pla
    bra IncreaseFixedColor
EnterAlternateTransferMode:
    stz.w wFadeRequest
    lda.b #$01
    sta.b dpAlternateVramClear
    rts
BeginFixedColorFadeEnd:
.ENDS

; Two cancellation entries precede the alternate fade-in at 0999.
; Restore the layer and color shadows before leaving alternate mode.
.BANK 0 SLOT 0
.ORG $0992
.SECTION "CancelOrFinishColorFade" FORCE
CancelOrFinishColorFade:
    stz.w wSkipFadeIn
EndFadeOnly:
    stz.w wFading
    rts
FadeInFixedColor:
    lda.w wSkipFadeIn
    bne CancelOrFinishColorFade
    lda.w wFadeRequest
    bne PrepareColorFadeIn
    lda.w wSuppressFades
    bne EndFadeOnly
PrepareColorFadeIn:
    jsl.l SplitObjectPalettes
    jsl.l BiasObjectPalettes
    jsl.l WaitForVBlank
    jsr.w RestoreLayersAndBackdrop
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    lda.b #$00
    sta.l CGWSEL
    lda.b #$FF
    sta.l COLDATA
    lda.b #$2F
    sta.l CGADSUB
    lda.b #$20
DecreaseFixedColor:
    dec a
    cmp.b #$FF
    beq RestoreColorShadows
    pha
    jsl.l WaitForVBlank
    pla
    pha
    ora.b #$E0
    sta.l COLDATA
    jsl.l LowerObjectPalettes
    pla
    bra DecreaseFixedColor
RestoreColorShadows:
    lda.w wMainLayers
    sta.l TM
    lda.w wSubLayers
    sta.l TS
    lda.w wColorWindow
    sta.l CGWSEL
    lda.w wColorMath
    sta.l CGADSUB
    lda.w wFixedColor
    sta.l COLDATA
    stz.w wSkipFadeIn
    stz.w wFading
    stz.w wFadeRequest
    stz.b dpAlternateVramClear
    rts
CancelOrFinishColorFadeEnd:
.ENDS

; Enter at 0A22. The backward branch uses a short trampoline at 0A1F.
; Start the frame loop, then optionally increase brightness to 15.
.BANK 0 SLOT 0
.ORG $0A1F
.SECTION "JumpToColorFade" FORCE
JumpToColorFade:
    jmp.w FadeInFixedColor
StartFieldFrames:
    lda.b dpAlternateVramClear
    bne JumpToColorFade
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    lda.b #$00
    sta.b dpDisplayControl
    jsl.l WaitForVBlank
    jsr.w RunInitialFrame
    jsr.w RunFieldFrameAfterQueues ; Interior entry skips actions and objects handled just above.
    jsl.l WaitForVBlank
    lda.w wSkipFadeIn
    bne ConsumeFadeInSkip
    lda.w wFadeRequest
    bne BeginBrightnessSteps
    lda.w wSuppressFades
    bne EndBrightnessFade
BeginBrightnessSteps:
    jsl.l WaitForVBlank
    jsr.w RestoreLayersAndBackdrop
    lda.b #$01
    sta.w wFading
    lda.b #$01
NextBrightnessStep:
    cmp.b #$0F
    beq FinishBrightnessSteps
    pha
    jsr.w RunFrameWithoutVm
    pla
    inc a
    sta.l INIDISP
    sta.b dpDisplayControl
    bra NextBrightnessStep
FinishBrightnessSteps:
    stz.w wFading
    lda.b #$0F
    sta.l INIDISP
    sta.b dpDisplayControl
    stz.w wFadeRequest
    rts
ConsumeFadeInSkip:
    stz.w wSkipFadeIn
EndBrightnessFade:
    stz.w wFading
    rts
JumpToColorFadeEnd:
.ENDS

; Restore main and sub screen enables and color zero. Preserve X.
; The alternate path waits for a frame before register writes.
.BANK 0 SLOT 0
.ORG $0B35
.SECTION "RestoreLayersAndBackdrop" FORCE
RestoreLayersAndBackdrop:
    phx
    lda.b dpAlternateVramClear
    beq ApplyLayerShadows
    jsl.l WaitForVBlank
ApplyLayerShadows:
    lda.w wMainLayers
    sta.l TM
    lda.w wSubLayers
    sta.l TS
    lda.b #$00
    sta.l CGADD
    lda.w $0033
    sta.l CGDATA
    lda.w $0034
    sta.l CGDATA
    plx
    rts
RestoreLayersAndBackdropEnd:
.ENDS

; Long-call adapter for RestoreLayersAndBackdrop.
.BANK 0 SLOT 0
.ORG $0B62
.SECTION "RestoreLayersLong" FORCE
RestoreLayersLong:
    jsr.w RestoreLayersAndBackdrop
    rtl
RestoreLayersLongEnd:
.ENDS

; Long-call adapter for ShowBlackBackdrop.
.BANK 0 SLOT 0
.ORG $0B66
.SECTION "BlackBackdropLong" FORCE
BlackBackdropLong:
    jsr.w ShowBlackBackdrop
    rtl
BlackBackdropLongEnd:
.ENDS

; An active VM saves the cursor, bank and end word at depth * 5 mod 256.
; An idle VM clears the B000 page. Both paths continue to SelectEventRange.
.BANK 0 SLOT 0
.ORG $1B22
.SECTION "PushOrStartEvent" FORCE
PushOrStartEvent:
    lda.b dpEventActive
    beq ClearIdleEventPage
    lda.b dpEventDepth
    asl a
    asl a
    clc
    adc.b dpEventDepth
    rep #$20
    and.w #$00FF
    tax
    lda.b dpEventCursor
    sta.w wEventStack,x
    lda.b dpEventEnd
    sta.w wEventStack+$3,x
    sep #$20
    lda.b dpEventBank
    sta.w wEventStack+$2,x
    inc.b dpEventDepth
    bra SelectEventRange
ClearIdleEventPage:
    jsl.l ClearB000PageLong
PushOrStartEventEnd:
.ENDS

; Walk 32 objects at stride 40 after invalidating the sprite list.
; Use +12 as a word key. Certain non-lead actors adjust it from FF:67A2
; while the VM is active. Special and ordinary paths converge on 5210.
.BANK 0 SLOT 0
.ORG $5188
.SECTION "UpdateFieldObjects" FORCE
UpdateFieldObjects:
    jsr.w InvalidateSpriteList
    stz.b dpLoopIndex
    ldy.w #$0000
CheckFieldObject:
    lda.w wFieldObjects,y
    beq AdvanceObject
    lda.w wFieldObjects+$3A,y
    cmp.b #$79
    beq RunObjectServices
    lda.w wFieldObjects,y
    bit.b #$80
    bne RunObjectServices
    lda.b dpEventActive
    beq RunObjectServices
    cpy.w #$0000
    beq RunObjectServices
    lda.w wFieldObjects+$1F,y
    cmp.b #$0F
    bcc UseObjectKey
    beq AdjustObjectKey
    cmp.b #$11
    beq AdjustObjectKey
    cmp.b #$12
    beq AdjustObjectKey
    cmp.b #$1D
    beq AdjustObjectKey
    cmp.b #$1E
    bne UseObjectKey
AdjustObjectKey:
    lda.w wFieldObjects+$2A,y
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.w wFieldObjects+$12,y
    clc
    adc.l ArcHeight+2,x
    sta.b dpObjectKey
    sep #$20
    jsr.w CullActor
    bra AdvanceObject
UseObjectKey:
    rep #$20
    lda.w wFieldObjects+$12,y
    sta.b dpObjectKey
    sep #$20
    jsr.w CullActor
    bra AdvanceObject
RunObjectServices:
    rep #$20
    lda.w wFieldObjects+$12,y
    sta.b dpObjectKey
    sep #$20
    jsr.w UpdateActorTask
    jsr.w CullActor
AdvanceObject:
    rep #$20
    tya
    clc
    adc.w #$0040
    tay
    sep #$20
    inc.b dpLoopIndex
    lda.b dpLoopIndex
    cmp.b #$20
    bne CheckFieldObject
    rts
UpdateFieldObjectsEnd:
.ENDS

; A16 holds command in the low byte and parameter in the high byte.
; Y=FFFF means no actor. Otherwise metadata is (Y >> 6) & FF plus tag.
; Preserve X, return A16. Eight words fit before metadata, but only seven
; leave room for the FF terminator. An eighth append overwrites actor zero
; in the metadata array. Removal shifts words including that byte pair.
.BANK 0 SLOT 0
.ORG $AF91
.SECTION "EnqueueFieldAction" FORCE
EnqueueFieldAction:
    phx
    ldx.w wActionQueueOffset
    sta.w wActionQueue,x
    and.w #$00FF
    cmp.w #$0017
    bne TestActionTen
    lda.w wActionQueue+$1,x
    and.w #$00FF
    cmp.w #$0010
    bcs SetActionMetadata
    bra CheckDuplicateAction
TestActionTen:
    cmp.w #$0010
    bne SetActionMetadata
CheckDuplicateAction:
    sep #$20
    cpx.w #$0000
    beq ResetActionActor
    lda.w wActionQueue
    cmp.b #$10                  ; Suppress only if the first action is 10.
    bne ResetActionActor
    lda.b #$FF
    sta.w wActionQueue,x
    bra SetActionOffset
ResetActionActor:
    stz.w wActionReady
    lda.w wFieldObjects
    and.b #$7F
    sta.w wFieldObjects
    rep #$20
SetActionMetadata:
    cpy.w #$FFFF
    bne QueueActorIndex
    lda.w #$00FF                ; FF index and zero tag.
    sta.w wActionMetadata,x
    sep #$20
    bra TerminateActionQueue
QueueActorIndex:
    sep #$20
    lda.b dpEventActive
    bne StoreActionActor
    rep #$20
    tya
    asl a
    asl a
    xba
    sep #$20
    sta.w wActionActor
StoreActionActor:
    rep #$20
    tya
    asl a
    asl a
    xba
    sep #$20
    sta.w wActionMetadata,x
    lda.w wActionTag
    sta.w wActionMetadata+$1,x
TerminateActionQueue:
    inx
    inx
    lda.b #$FF
    sta.w wActionQueue,x
SetActionOffset:
    rep #$20
    stx.w wActionQueueOffset
    plx
    rts
EnqueueFieldActionEnd:
.ENDS

; Skip while busy. Scan pairs at 0,2,4,6,8 until FF. A command below
; 20 tail-jumps via a bank-local table with Y saved on the stack.
; Handlers may return through RemoveFieldAction to compact the queue.
.BANK 0 SLOT 0
.ORG $B013
.SECTION "ProcessFieldActions" FORCE
ProcessFieldActions:
    lda.w wActionBusy
    bne ActionQueueDone
    ldy.w #$0000
ReadQueuedCommand:
    lda.w wActionQueue,y
    cmp.b #$FF
    bne DispatchFieldAction
EmptyActionQueue:
    lda.b #$FF
    sta.w wActionQueue
    rep #$20
    stz.w wActionQueueOffset
    sep #$20
ActionQueueDone:
    rts
RemoveFieldAction:
    ply
RemoveActionAtY:
    iny
    iny
    ldx.w #$0000
ShiftActionWord:
    rep #$20                    ; Only the command words move in this loop.
    lda.w wActionQueue,y
    sta.w wActionQueue,x
    sep #$20
    cmp.b #$FF
    beq FinishActionShift
    inx
    inx
    iny
    iny
    bra ShiftActionWord
FinishActionShift:
    stx.w wActionQueueOffset
    rts
DispatchFieldAction:
    stz.b $18
    phy
    cmp.b #$20
    bcs SkipInvalidAction
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    jmp (FieldActionHandlers,x)               ; X = 2 * opcode. Return address belongs to the caller.
SkipInvalidAction:
    ply
    iny
    iny
    cpy.w #$000A
    beq EmptyActionQueue
    jmp.w ReadQueuedCommand
ProcessFieldActionsEnd:
.ENDS

; Action slots 00..0B share this handler. Swap bytes so 08 00 selects
; event 0800. Transfer the actor byte and start or nest the event.
.BANK 0 SLOT 0
.ORG $B847
.SECTION "DispatchQueuedEvent" FORCE
DispatchQueuedEvent:
    lda.w wActionMetadata,y
    sta.w wEventActor
    rep #$20
    lda.w wActionQueue,y
    xba
    sta.b dpEventArgument
    sep #$20
    jsr.w PushOrStartEvent
    jmp.w RemoveFieldAction
DispatchQueuedEventEnd:
.ENDS

; Collect eight services before each foreground VBlank handshake.
.BANK 0 SLOT 0
.ORG $DB4C
.SECTION "PrepareFieldVBlank" FORCE
PrepareFieldVBlank:
    jsr.w AdvanceMapScroll
    jsl.l SkipRasterMeter
    jsr.w ShowFieldCoordinates
    jsr.w RandomizeFieldScroll
    jsr.w TickTimedMapAction
    jsr.w TickThirdBrighten
    jsr.w FollowDialogueActor
    jsl.l TickMapGroups
    rts
PrepareFieldVBlankEnd:
.ENDS

; Run the three shared services after VBlank acknowledgement.
.BANK 0 SLOT 0
.ORG $DB67
.SECTION "FinishFieldFrame" FORCE
FinishFieldFrame:
    jsr.w TickFieldLines
    jsr.w UpdateColorBands
    jsl.l TestFieldWindow
    rts
FinishFieldFrameEnd:
.ENDS

; Preserve X and Y. For mode 0D rotate the low bit of D980 into bit 15
; and increment the BG2 X word when that bit was set.
.BANK 0 SLOT 0
.ORG $DB72
.SECTION "TickConditionalScroll" FORCE
TickConditionalScroll:
    phx
    phy
    jsr.w TickFieldLines
    lda.w $D77B
    cmp.b #$0D
    bne ReturnFromScrollTick
    rep #$20
    lsr.w $D980
    bcc EndConditionalRotation
    lda.w #$8000
    tsb.w $D980
    inc.w wScrollPositions+$4
EndConditionalRotation:
    sep #$20
ReturnFromScrollTick:
    ply
    plx
    rtl
TickConditionalScrollEnd:
.ENDS

; Long-call adapter used after rebuilding the sprite shadow.
.BANK 63 SLOT 0
.ORG $067C
.SECTION "StepSmallSlotsLong" FORCE
StepSmallSlotsLong:
    jsr.w StepSmallSlots
    rtl
StepSmallSlotsLongEnd:
.ENDS

; Long-call adapter. The called stream tests direct-page 7D before reading.
.BANK 63 SLOT 0
.ORG $0680
.SECTION "StepTimedStreamLong" FORCE
StepTimedStreamLong:
    jsr.w StepTimedStream
    rtl
StepTimedStreamLongEnd:
.ENDS

; Update each active slot among the 22 records reset at FF:17B6.
.BANK 63 SLOT 0
.ORG $1695
.SECTION "StepSmallSlots" FORCE
StepSmallSlots:
    lda.b #$16
    sta.b dpObjectCount
    ldx.w #$0000
NextSmallSlot:
    lda.w wSmallSlots,x
    cmp.b #$FF
    beq AdvanceSmallSlot
    jsr.w TickSmallSlot
AdvanceSmallSlot:
    rep #$20
    txa
    clc
    adc.w #$0010
    tax
    sep #$20
    dec.b dpObjectCount
    bne NextSmallSlot
    rts
StepSmallSlotsEnd:
.ENDS

; Skip an empty list. For every ten-byte record with a nonzero flag,
; decrement the byte timer and call 9D01 only when it reaches zero.
.BANK 63 SLOT 0
.ORG $9CDB
.SECTION "StepTimedSlots" FORCE
StepTimedSlots:
    lda.w wTimedSlotCount
    beq TimedSlotsDone
    sta.b dpLoopIndex
    ldx.w #$0000
TestTimedSlot:
    lda.w wTimedSlotFlags,x
    beq AdvanceTimedSlot
    dec.w wTimedSlotDelay,x
    bne AdvanceTimedSlot
    jsr.w DispatchTimedJob
AdvanceTimedSlot:
    rep #$20
    txa
    clc
    adc.w #$000A
    tax
    sep #$20
    dec.b dpLoopIndex
    bne TestTimedSlot
TimedSlotsDone:
    rtl
StepTimedSlotsEnd:
.ENDS
