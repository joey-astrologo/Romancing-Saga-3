; Static alternate clear. Four frames of two 0800-byte commands, each
; using zeroes from 7E:BB25. Optional FF:C32B transfer restores the top.
.BANK 0 SLOT 0
.ORG $03FF
.SECTION "QueueClearVram6000" FORCE
QueueClearVram6000:
    rep #$20
    ldx.w #$0000
ZeroPairBuffer:
    stz.w wZeroTransferBuffer,x
    inx
    inx
    cpx.w #$0800
    bne ZeroPairBuffer
    lda.w #$6000
    sta.b dpClearDestination
    sep #$20
    lda.b #$04
EnqueueClearPair:
    pha
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x                 ; X is the queue address. Indexed operands are record offsets.
    sta.b $08,x
    stz.b $10,x                 ; Terminator follows two eight-byte records.
    rep #$20
    lda.w #wZeroTransferBuffer
    sta.b $03,x
    sta.b $0B,x
    lda.b dpClearDestination
    sta.b $01,x
    clc
    adc.w #$0400
    sta.b $09,x
    lda.w #$0800
    sta.b $06,x
    sta.b $0E,x                 ; The 0E offset here is in record two, not the cursor.
    sep #$20
    lda.b #$7E
    sta.b $05,x
    sta.b $0D,x
    rep #$20
    txa
    clc
    adc.w #$0010
    sta.b dpQueue0100Cursor
    lda.b dpClearDestination
    clc
    adc.w #$0800
    sta.b dpClearDestination
    sep #$20
    jsl.l WaitForVBlank
    pla
    dec a
    bne EnqueueClearPair
    lda.w wRestoreVramTop
    beq PairClearDone
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #$C32B
    sta.b $03,x
    lda.w #$7F00
    sta.b $01,x
    lda.w #$0200
    sta.b $06,x
    sep #$20
    lda.b #$FF
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
PairClearDone:
    rts
QueueClearVram6000End:
.ENDS

; Static alternate path. Four 0800-byte commands, then a 0040-byte
; clear inside the previous region at VRAM 3000. Reset BG3 scroll.
.BANK 0 SLOT 0
.ORG $04DF
.SECTION "QueueClearBg3" FORCE
QueueClearBg3:
    jsl.l RunTransferFrame
    rep #$20
    ldx.w #$0000
ZeroBg3Buffer:
    lda.w #$0000
    sta.w wZeroTransferBuffer,x
    inx
    inx
    cpx.w #$0800
    bne ZeroBg3Buffer
    lda.w #$2800                ; One command per frame, advancing 0400 VRAM words.
    sta.b dpClearDestination
    sep #$20
    lda.b #$04
EnqueueBg3Clear:
    pha
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #wZeroTransferBuffer
    sta.b $03,x
    lda.b dpClearDestination
    sta.b $01,x
    lda.w #$0800
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda.b dpClearDestination
    clc
    adc.w #$0400
    sta.b dpClearDestination
    sep #$20
    jsl.l RunTransferFrame
    pla
    dec a
    bne EnqueueBg3Clear
    rep #$20
    ldx.w #$0000
ZeroBg3Tail:
    stz.w wZeroTransferBuffer,x
    inx
    inx
    cpx.w #$0040
    bne ZeroBg3Tail
    sep #$20
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #wZeroTransferBuffer
    sta.b $03,x
    lda.w #$3000
    sta.b $01,x
    lda.w #$0040
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l RunTransferFrame
    lda.b #$00
    sta.l BG3HOFS
    sta.l BG3HOFS
    sta.l BG3VOFS
    sta.l BG3VOFS
    rts
QueueClearBg3End:
.ENDS

; Static alternate path. Preserve X while clearing 1000 bytes from VRAM
; 5800 and 0040 more at address zero. Wait between commands.
.BANK 0 SLOT 0
.ORG $05CA
.SECTION "QueueClearVram5800" FORCE
QueueClearVram5800:
    phx
    rep #$20
    ldx.w #$0000
ZeroTileBuffer:
    stz.w wZeroTransferBuffer,x
    inx
    inx
    cpx.w #$0800
    bne ZeroTileBuffer
    lda.w #$5800
    sta.b dpClearDestination
    sep #$20
    lda.b #$02
EnqueueTileClear:
    pha
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #wZeroTransferBuffer
    sta.b $03,x
    lda.b dpClearDestination
    sta.b $01,x
    lda.w #$0800
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda.b dpClearDestination
    clc
    adc.w #$0400
    sta.b dpClearDestination
    sep #$20
    jsl.l WaitForVBlank
    pla
    dec a
    bne EnqueueTileClear
    rep #$20
    ldx.w #$0000
ZeroTileTail:
    stz.w wZeroTransferBuffer,x
    inx
    inx
    cpx.w #$0040
    bne ZeroTileTail
    sep #$20
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    rep #$20
    lda.w #wZeroTransferBuffer
    sta.b $03,x
    lda.w #$0000
    sta.b $01,x
    lda.w #$0040
    sta.b $06,x
    sep #$20
    lda.b #$7E
    sta.b $05,x
    rep #$20
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    jsl.l WaitForVBlank
    plx
    rts
QueueClearVram5800End:
.ENDS

; Return immediately if idle. A cancel request paired with the B button
; can queue a replacement. Otherwise compare both cursor bytes to the
; exclusive end before falling into DispatchEventByte.
.BANK 0 SLOT 0
.ORG $1B93
.SECTION "TickEventVm" FORCE
TickEventVm:
    lda.b dpEventActive
    bne CheckEventCancel
    rts
CheckEventCancel:
    lda.w wEventCancelEnabled
    beq CheckEventBoundary
    lda.w wPadRepeat+1
    bit.b #$80
    beq CheckEventBoundary
    rep #$20
    lda.w wEventCancelAction
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    stz.b dpEventDepth
    jmp.w FinishEventChain
CheckEventBoundary:
    lda.b dpEventCursor
    cmp.b dpEventEnd
    bne DispatchEventByte
    lda.b dpEventCursor+1
    cmp.b dpEventEnd+1
    bne DispatchEventByte
    jsr.w PopEventRange
    rts
TickEventVmEnd:
.ENDS

; Initialize the two OAM cursors and walk at most 32 four-byte entries.
; Return immediately on an FF marker, otherwise call 7294 for each entry.
.BANK 0 SLOT 0
.ORG $7257
.SECTION "BuildSpriteShadow" FORCE
BuildSpriteShadow:
    rep #$20
    lda.w #wSpriteList
    sta.b dpSpriteEntry
    lda.w #wOamShadow
    sta.b dpOamCursor
    lda.w #wOamShadow+$200
    sta.b dpOamHighCursor
    sep #$20
    lda.b #$FC
    sta.b $BC
    lda.b #$01
    sta.b $BF
    stz.w $E2D6
    lda.b #$20
    sta.b dpSpriteEntriesLeft
TestSpriteMarker:
    lda (dpSpriteEntry)
    cmp.b #$FF
    bne BuildNextSprite
    rts
BuildNextSprite:
    jsr.w ComposeFieldSprite
    rep #$20
    inc.b dpSpriteEntry
    inc.b dpSpriteEntry
    inc.b dpSpriteEntry
    inc.b dpSpriteEntry
    sep #$20
    dec.b dpSpriteEntriesLeft
    bne TestSpriteMarker
    rts
BuildSpriteShadowEnd:
.ENDS

; Skip when the lead actor is flagged or an event is active. With input
; enabled, check brightness and actor state. Eligible input falls into 7DEF.
.BANK 0 SLOT 0
.ORG $7DA9
.SECTION "CheckFieldControls" FORCE
CheckFieldControls:
    lda.w wFieldObjects
    bit.b #$80
    bne ReturnFromFieldControls
    lda.b dpEventActive
    bne ReturnFromFieldControls
    lda.w $D6B6
    bne ReturnFromFieldControls
    lda.w wActionReady
    bne CheckInputBrightness
ReturnFromFieldControls:
    rts
CheckInputBrightness:
    lda.w $D8EB
    bne CheckActorInputMode
    lda.b dpDisplayControl
    cmp.b #$0F
    bne CheckActorInputMode
    jsr.w CheckFieldButtons
CheckActorInputMode:
    stz.w $D8F2
    lda.w wFieldObjects+$1E
    bne CheckSecondInputMode
    lda.w wFieldObjects+$1F
    beq CheckFieldControlsEnd
    cmp.b #$0B
    bne ReturnFromFieldControls
    lda.b dpPadHeld+1
    bit.b #$0F
    beq ReturnFromFieldControls
    bra CheckFieldControlsEnd
CheckSecondInputMode:
    lda.w wFieldObjects+$1F
    beq CheckFieldControlsEnd
    cmp.b #$02
    bne ReturnFromFieldControls
CheckFieldControlsEnd:
.ENDS

; Clear both step words. If enabled, rotate each 16-bit pattern right
; and add the corresponding step on a set bit. Continue at 872A.
.BANK 0 SLOT 0
.ORG $86F5
.SECTION "BeginScrollUpdate" FORCE
BeginScrollUpdate:
    rep #$20
    stz.b dpScrollStepX
    stz.b dpScrollStepY
    sep #$20
    lda.w wScrollCycle
    beq BeginScrollUpdateEnd
    rep #$20
    lsr.w wScrollPatternX
    bcc RotateScrollY
    lda.w #$8000
    tsb.w wScrollPatternX
    lda.b dpScrollStepX
    clc
    adc.w wScrollPatternX+$2
    sta.b dpScrollStepX
RotateScrollY:
    lsr.w wScrollPatternY
    bcc BeginScrollUpdateEnd
    lda.w #$8000
    tsb.w wScrollPatternY
    lda.b dpScrollStepY
    clc
    adc.w wScrollPatternY+$2
    sta.b dpScrollStepY
BeginScrollUpdateEnd:
.ENDS

; Skip inactive streams. Decrement a nonzero delay before fetching.
; FB and FC select modes, FD calls a long service, FE sets a delay and
; FF releases field input. Normal records use a swapped word argument.
.BANK 63 SLOT 0
.ORG $1ACC
.SECTION "StepTimedStream" FORCE
StepTimedStream:
    lda.b dpTimedMode
    bne TestStreamDelay
TimedStreamIdle:
    rts
TestStreamDelay:
    lda.b dpTimedDelay
    beq FetchTimedCommand
    dec.b dpTimedDelay
    bne TimedStreamIdle
FetchTimedCommand:
    lda [dpTimedCursor]
    cmp.b #$FF
    beq EndTimedStream
    cmp.b #$FE
    beq LoadTimedDelay
    cmp.b #$FD
    beq CallTimedService
    cmp.b #$FC
    beq TimedModeOne
    cmp.b #$FB
    beq TimedModeTwo
    pha
    rep #$20
    inc.b dpTimedCursor
    lda [dpTimedCursor]
    xba
    sta.b dpTimedArgument
    inc.b dpTimedCursor
    sep #$20
    pla
    jsr.w DrawTimedStamp
    bra AdvanceTimedCommand
TimedModeOne:
    lda.b #$01
    sta.b dpTimedMode
    bra AdvanceTimedCommand
TimedModeTwo:
    lda.b #$02
    sta.b dpTimedMode
    bra AdvanceTimedCommand
LoadTimedDelay:
    rep #$20
    inc.b dpTimedCursor         ; Increment the low word only. No carry into the bank.
    sep #$20
    lda [dpTimedCursor]
    sta.b dpTimedDelay
AdvanceTimedCommand:
    rep #$20
    inc.b dpTimedCursor
    sep #$20
    lda [dpTimedCursor]
    cmp.b #$FF
    beq EndTimedStream
    rts
EndTimedStream:
    stz.b dpTimedMode
    lda.b #$01
    sta.w wActionReady
    rts
CallTimedService:
    rep #$20
    inc.b dpTimedCursor
    sep #$20
    lda [dpTimedCursor]
    jsl.l SendFieldCueLong
    bra AdvanceTimedCommand
StepTimedStreamEnd:
.ENDS
