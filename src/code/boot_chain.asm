; Foreground after sound setup. Save S for the non-local restart.
; The controller-only route takes the branch at 0095. Fallthrough is static.
.BANK 0 SLOT 0
.ORG $0079
.SECTION "EnterOpening" FORCE
EnterOpening:
    jsr.w InitializeFieldServices
    stz.w $D9D4
    lda.b #$00
    sta.l TM
    tsx                         ; S=1F7F in the cold opening.
    stx.b dpOpeningStack
RunOpeningPresentation:
    stz.w wOpeningAdvance
    jsr.w InitializeFieldDisplay
    jsl.l BeginPresentation
    lda.w wOpeningAdvance
    bne SelectOpeningPath
    jsr.w InitializeFieldServices
    lda.b #$01
    sta.w wAlternateOpening
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    lda.b #$FF
    sta.w wSuppressFades
    sta.w wFadeRequest
    inc.w wSkipFadeOut
    rep #$20
    lda.w #$0908                ; Store 08 09 in queue order.
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    jmp.w RunFieldLoop
EnterOpeningEnd:
.ENDS

; Discard the current stack and force blank before re-entering the opening.
; D=0, DBR=7E. Reached by a non-returning jump, never a normal RTS.
.BANK 0 SLOT 0
.ORG $00C4
.SECTION "RestartFromOpening" FORCE
RestartFromOpening:
    stz.w wAlternateOpening
    stz.b $09
    ldx.b dpOpeningStack
    txs                         ; Resume on the saved stack.
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
RestartFromOpeningEnd:
.ENDS

; Reinitialize field services and process the opening selection. On Julian’s route the
; result at 0600 is zero and the code queues the 0008 word at 0156.
.BANK 0 SLOT 0
.ORG $00DA
.SECTION "SelectOpeningPath" FORCE
SelectOpeningPath:
    jsr.w InitializeFieldServices
    jsl.l SelectTitleOption
    lda.b #$00
    sta.w $F546
    lda.b #$FF
    sta.w $D8D3
    lda.w wOpeningAdvance
    beq RunOpeningPresentation
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w ShowBlackBackdrop
    jsr.w InitializeFieldServices
    jsr.w EnableNmiAndWait
    lda.b #$FF
    sta.w wSuppressFades
    sta.w wFadeRequest
    inc.w wSkipFadeOut
    lda.w $D58E
    bne QueueAlternateAction
    lda.b #$05                  ; Pass service selector 05 to the C5 entry.
    sta.l $7E0600
    jsr.w InitializeDisplayAndQueues
    jsl.l CallMenuService
    sep #$20                    ; Reestablish bank and direct page after C5.
    rep #$10
    lda.b #$7E
    pha
    plb
    ldx.w #$0000
    phx
    pld
    jsr.w InitializeDisplayAndQueues
    jsr.w InitializeFieldDisplay
    lda.w $0600                 ; A nonzero result restarts the selection.
    beq BeginNewField
    lda.b #$01
    sta.w wOpeningAdvance
    jmp.w RestartFromOpening
BeginNewField:
    jsl.l InitializeByteScanlines
    lda.b #$00
    sta.b dpDisplayControl
    jsr.w ShowBlackBackdrop
    jsr.w EnableNmiAndWait
    stz.w wPlayHours
    stz.w wPlayMinutes
    stz.w wPlaySeconds
    stz.w wPlayFrames
    rep #$20
    lda.w #$0008                ; Store 08 00 in queue order. Event 800 follows.
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    jsr.w ProcessFieldActions
    jsr.w TickEventVm
    bra RunFieldLoop
QueueAlternateAction:
    rep #$20
    lda.w #$1317                ; Store 17 13 in queue order.
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
SelectOpeningPathEnd:
.ENDS

; Repeated JSR with native A8, X16, DBR=7E, D=0. No local exit.
.BANK 0 SLOT 0
.ORG $0176
.SECTION "RunFieldLoop" FORCE
RunFieldLoop:
    jsr.w RunFieldFrame
    jmp.w RunFieldLoop
RunFieldLoopEnd:
.ENDS

; Reset system and display state, then initialize the field work areas.
; Short and long calls use distinct return frames. Returns through RTS.
.BANK 0 SLOT 0
.ORG $017C
.SECTION "InitializeFieldServices" FORCE
InitializeFieldServices:
    jsr.w ResetFieldState       ; Reset software queues before touching display registers.
    jsr.w InitializeFieldDisplay
    jsl.l InitializeByteScanlines
    jsr.w ResetFieldBufferAndSlots
    jsl.l ClearB000PageLong
    jsr.w InvalidateSpriteList
    jsr.w InitializeFieldObjects
    jsr.w InitializeWordScanlines
    jsr.w ResetSpriteSlots
    rts
InitializeFieldServicesEnd:
.ENDS

; A8, X16, D=0. Signal an outstanding frame and wait for FF:02F3 to clear it.
; Update pad repeat state. Any input during the alternate opening can restart.
.BANK 0 SLOT 0
.ORG $065E
.SECTION "WaitForVBlank" FORCE
WaitForVBlank:
    lda.b #$01
    sta.b dpAwaitingVBlank
    lda.b $83                   ; Optional brightness markers around the wait.
    beq AwaitFrameAcknowledgment
    lda.b #$08
    sta.b dpDisplayControl
    sta.l INIDISP
AwaitFrameAcknowledgment:
    lda.b dpAwaitingVBlank
    bne AwaitFrameAcknowledgment
    lda.b $83
    beq ProcessFramePad
    lda.b #$0F
    sta.b dpDisplayControl
    sta.l INIDISP
ProcessFramePad:
    jsr.w UpdatePadRepeat
    lda.w wAlternateOpening
    bne TestOpeningInput
ReturnFromVBlankWait:
    rtl
TestOpeningInput:
    lda.b dpPadHeld
    ora.b dpPadHeld+1
    beq ReturnFromVBlankWait
    lda.b #$01
    sta.w wOpeningAdvance
    jmp.w RestartFromOpening    ; No RTL on this path.
WaitForVBlankEnd:
.ENDS

; Dispatch pending field work, step the event interpreter and build the sprite
; shadow before the frame handshake. Continue after VBlank.
.BANK 0 SLOT 0
.ORG $06AA
.SECTION "RunFieldFrame" FORCE
RunFieldFrame:
    jsr.w ProcessFieldActions                 ; Pending action queue.
    jsr.w UpdateFieldObjects
RunFieldFrameAfterQueues:       ; Also entered directly from C0:0A37.
    jsr.w CheckFieldControls
    jsr.w TickEventVm                 ; Event VM gate.
    jsr.w HideAllSprites
    jsr.w BuildSpriteShadow                 ; Rebuild sprite shadow.
    jsl.l StepSmallSlotsLong
    jsl.l StepTimedStreamLong
    jsl.l StepTimedSlots
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    jsr.w BeginScrollUpdate
    rts
RunFieldFrameEnd:
.ENDS

; Clear transfer queues, field, event and action state. Seed sentinel entries.
; A8, X16, D=0, DBR=7E on entry and exit. A, X and flags change.
.BANK 0 SLOT 0
.ORG $0778
.SECTION "ResetFieldState" FORCE
ResetFieldState:
    lda.b #$0D
    sta.w $F313
    sta.w $F314
    lda.b #$60
    sta.w $F317
    sta.w $F318
    rep #$20
    lda.w #$C1F0
    sta.w $F315
    sep #$20
    stz.b $7D
    lda.b #$00
    sta.w wQueue0100
    sta.w wQueue1400
    rep #$20
    stz.w $D8F3
    lda.w #$0000
    sta.w wQueue1900
    sep #$20
    ldx.w #wQueue0100
    stx.b dpQueue0100Cursor
    ldx.w #wQueue1900
    stx.b dpQueue1900Cursor
    ldx.w #wQueue1400
    stx.b dpQueue1400Cursor
    stz.w $E45A
    stz.w $D8D6
    stz.w $D8DE
    stz.w wActionBusy
    stz.w $D8EB
    stz.w $D2F3
    stz.w $D6EA
    rep #$20                    ; Eight word clears. Preserve original write order.
    stz.w $D6EB
    stz.w $D6ED
    stz.w $D6F3
    stz.w $D6F5
    stz.w $D6F7
    stz.w $D6F9
    stz.w $D6EF
    stz.w $D6F1
    sep #$20
    stz.w $D5A7
    stz.w $D5E7
    stz.w $D627
    stz.w $D667
    stz.w $D599
    stz.w $D8F5
    stz.w $D592
    stz.w $D991
    stz.w $D6B8
    stz.b $83
    stz.w wRestoreVramTop
    stz.w $D0A3
    stz.w $D0A4
    stz.w wFading
    stz.w $D000
    stz.b $35
    stz.w $D008
    lda.b #$FF
    sta.w wSuppressFades
    sta.w wFadeRequest
    stz.w wSkipFadeOut
    stz.w wSkipFadeIn
    stz.w $D8D8
    stz.w $D3C0
    stz.w wMenuRows
    stz.w wAlternateOpening
    lda.b #$00
    sta.w $D59D
    stz.b dpEventActive
    stz.b $77
    stz.w $D516
    stz.w $D590
    lda.b #$17                  ; Default main and sub layer masks.
    sta.w wMainLayers
    sta.w wSubLayers
    stz.w $D58D
    lda.b #$01
    sta.w $D8ED
    lda.b #$FF
    sta.w wActionQueue
    stz.w $D6E1
    ldx.w #$0000                ; Eight one-byte entries.
    lda.b #$FF
ResetActionSlots:
    sta.w $D6E2,x
    inx
    cpx.w #$0008
    bne ResetActionSlots
    jsl.l ResetSmallSlotsLong
    rep #$20
    stz.w wActionQueueOffset
    lda.w #$2400
    sta.w $D5B8
    lda.w #$0000                ; Sixteen words, offsets 00 through 1E.
    ldx.w #$0000
ClearFieldWorkWord:
    sta.w $E2B6,x
    inx
    inx
    cpx.w #$0020
    bne ClearFieldWorkWord
    sep #$20
    rts
ResetFieldStateEnd:
.ENDS

; Compare both controller bytes together. On a held word suppress repeat until
; the delay expires. Changed input with bit 7 held in both low bytes exits early.
.BANK 0 SLOT 0
.ORG $088B
.SECTION "UpdatePadRepeat" FORCE
UpdatePadRepeat:
    rep #$20
    lda.b dpPadHeld
    cmp.w wPadPrevious
    sep #$20
    bne CheckPadTransition
    dec.w wPadRepeatDelay
    beq ReloadPadRepeat
    rep #$20
    stz.w wPadRepeat
    sep #$20
    rts
ReloadPadRepeat:
    lda.b #$0F                  ; Repeat interval, fifteen calls.
    sta.w wPadRepeatDelay
    bra PublishPadRepeat
CheckPadTransition:
    lda.b #$1E                  ; Initial delay, thirty calls.
    sta.w wPadRepeatDelay
    lda.b dpPadHeld
    and.w wPadPrevious
    bit.b #$80
    beq PublishPadRepeat
    rts
PublishPadRepeat:
    rep #$20
    lda.b dpPadHeld
    sta.w wPadRepeat
    sta.w wPadPrevious
    sep #$20
    rts
UpdatePadRepeatEnd:
.ENDS

; Static path selected by STAT78 bit 4. Set up a fixed BG3 screen with
; interrupts off. Display the result indefinitely. No NTSC run exercises it.
.BANK 0 SLOT 0
.ORG $0A83
.SECTION "ShowPalScreen" FORCE
ShowPalScreen:
    jsr.w InitializeFieldDisplay
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l NMITIMEN
    lda.b #$01
    sta.l BGMODE
    lda.b #$00
    sta.l W12SEL
    sta.l W34SEL
    sta.l TMW
    lda.b #$04                  ; Only BG3 on the main screen.
    sta.l TM
    lda.b #$00
    sta.l CGADD
    ldx.w #$0000                ; Four colors, eight CGRAM writes.
CopyPalPalette:
    lda.l $FFE00B,x
    sta.l CGDATA
    inx
    cpx.w #$0008
    bne CopyPalPalette
    lda.b #$80
    sta.l VMAIN
    rep #$20
    lda.w #$3000                ; Upload 0600 bytes starting at VRAM word 3000.
    sta.l VMADDL
    ldx.w #$0000
UploadPalPatterns:
    lda.l $FFD90B,x
    sta.l VMDATAL
    inx
    inx
    cpx.w #$0600
    bne UploadPalPatterns
    lda.w #$2800
    sta.l VMADDL
    ldx.w #$0000                ; Fill 32 by 32 entries with tile 30.
    lda.w #$0030
FillPalTilemap:
    sta.l VMDATAL
    inx
    cpx.w #$0400
    bne FillPalTilemap
    lda.w #$2929                ; Draw six rows of sixteen consecutive tile IDs.
    sta.b dpPalRowAddress
    ldy.w #$0006
    lda.w #$0000
StartPalTileRow:
    pha
    lda.b dpPalRowAddress
    sta.l VMADDL
    pla
    ldx.w #$0010
WritePalTile:
    sta.l VMDATAL
    inc a
    dex
    bne WritePalTile
    pha
    lda.b dpPalRowAddress
    clc
    adc.w #$0020                ; Next tilemap row.
    sta.b dpPalRowAddress
    pla
    dey
    bne StartPalTileRow
    sep #$20
    lda.b #$0F
    sta.l INIDISP
    sta.b dpDisplayControl
HoldPalScreen:
    jmp.w HoldPalScreen
ShowPalScreenEnd:
.ENDS
