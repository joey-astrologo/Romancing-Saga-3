; 4F35 set fixed color and shadow, then step a light frame.
.BANK 0 SLOT 0
.ORG $22A8
.SECTION "SetEventFixedColor" FORCE
SetEventFixedColor:
    jsr.w RunSpriteFrame
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.l COLDATA
    sta.w wFixedColor
    jsr.w RunLightFrame
    jmp.w AdvanceEventByte
SetEventFixedColorEnd:
.ENDS

; 4F41 update main-screen enables after display work.
.BANK 0 SLOT 0
.ORG $22C0
.SECTION "SetEventLayers" FORCE
SetEventLayers:
    jsr.w RunSpriteFrame
    jsr.w RunLightFrame
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.l TM
    sta.w wMainLayers
    jmp.w AdvanceEventByte
SetEventLayersEnd:
.ENDS

; 4F4D preserve the operand across two services, then write CGRAM 0.
.BANK 0 SLOT 0
.ORG $22D8
.SECTION "SetEventBackdrop" FORCE
SetEventBackdrop:
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wEventColorWord
    inc.b dpEventCursor
    sep #$20
    jsr.w RunSpriteFrame
    jsr.w RunLightFrame
    lda.b #$00
    sta.l CGADD
    lda.w wEventColorWord
    sta.l CGDATA
    lda.w wEventColorWord+1
    sta.l CGDATA
    jmp.w AdvanceEventByte
SetEventBackdropEnd:
.ENDS

; 4F47 transfer one byte to CGWSEL and its shadow.
.BANK 0 SLOT 0
.ORG $2302
.SECTION "SetEventColorWindow" FORCE
SetEventColorWindow:
    jsr.w RunSpriteFrame
    jsr.w RunLightFrame
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.l CGWSEL
    sta.w wColorWindow
    jmp.w AdvanceEventByte
SetEventColorWindowEnd:
.ENDS

; 4F48 increment the D016 counter.
.BANK 0 SLOT 0
.ORG $231A
.SECTION "IncrementEventMode" FORCE
IncrementEventMode:
    inc.w wEventModeCounter
    jmp.w AdvanceEventByte
IncrementEventModeEnd:
.ENDS

; 4F49 reset the same counter.
.BANK 0 SLOT 0
.ORG $2320
.SECTION "ClearEventMode" FORCE
ClearEventMode:
    stz.w wEventModeCounter
    jmp.w AdvanceEventByte
ClearEventModeEnd:
.ENDS

; 4F37 seed all three components from D00E after applying color masks.
; Rise in steps of eight. Six falling steps use the next byte as a floor
; unless subtraction borrows. Restore the shadow registers.
.BANK 0 SLOT 0
.ORG $2326
.SECTION "FlashEventScreen" FORCE
FlashEventScreen:
    stz.w wFlashBlue
    stz.w wFlashGreen
    stz.w wFlashRed
    jsr.w RunSpriteFrame
    jsr.w RunLightFrame
    lda.b #$00
    sta.l CGWSEL
    lda.b #$3F
    sta.l CGADSUB
    lda.w wFixedColor
    bit.b #$80
    beq CheckFlashGreen
    tsb.w wFlashBlue
CheckFlashGreen:
    bit.b #$40
    beq CheckFlashRed
    tsb.w wFlashGreen
CheckFlashRed:
    bit.b #$20
    beq MaskFlashChannels
    tsb.w wFlashRed
MaskFlashChannels:
    lda.b #$E0
    trb.w wFlashBlue
    trb.w wFlashGreen
    trb.w wFlashRed
    lda.w wFlashBlue
    sta.w wFlashGreen
    lda.w wFlashGreen
    sta.w wFlashRed
    lda.w wFlashRed
    sta.w wFlashFloor
RaiseFlash:
    jsr.w RunFrameWithoutVm
    lda.w wFlashBlue
    clc
    adc.b #$08
    cmp.b #$1F
    bcc StoreBrightBlue
    lda.b #$1F
StoreBrightBlue:
    sta.w wFlashBlue
    ora.b #$80
    sta.l COLDATA
    lda.w wFlashGreen
    clc
    adc.b #$08
    cmp.b #$1F
    bcc StoreBrightGreen
    lda.b #$1F
StoreBrightGreen:
    sta.w wFlashGreen
    ora.b #$40
    sta.l COLDATA
    lda.w wFlashRed
    clc
    adc.b #$08
    cmp.b #$1F
    bcc StoreBrightRed
    lda.b #$1F
StoreBrightRed:
    sta.w wFlashRed
    ora.b #$20
    sta.l COLDATA
    and.w wFlashGreen
    and.w wFlashBlue
    and.b #$1F
    cmp.b #$1F
    beq BeginFlashDecay
    bra RaiseFlash
BeginFlashDecay:
    lda.b #$06
LowerFlash:
    pha
    jsr.w RunFrameWithoutVm
    lda.w wFlashBlue
    sec
    sbc.b #$06
    bcc ZeroFlashBlue
    cmp.w wFlashGreen
    bcs StoreFadingBlue
    lda.w wFlashGreen
    bra StoreFadingBlue
ZeroFlashBlue:
    lda.b #$00
StoreFadingBlue:
    sta.w wFlashBlue
    ora.b #$80
    sta.l COLDATA
    lda.w wFlashGreen
    sec
    sbc.b #$06
    bcc ZeroFlashGreen
    cmp.w wFlashRed
    bcs StoreFadingGreen
    lda.w wFlashRed
    bra StoreFadingGreen
ZeroFlashGreen:
    lda.b #$00
StoreFadingGreen:
    sta.w wFlashGreen
    ora.b #$40
    sta.l COLDATA
    lda.w wFlashRed
    sec
    sbc.b #$06
    bcc ZeroFlashRed
    cmp.w wFlashFloor
    bcs StoreFadingRed
    lda.w wFlashFloor
    bra StoreFadingRed
ZeroFlashRed:
    lda.b #$00
StoreFadingRed:
    sta.w wFlashRed
    ora.b #$20
    sta.l COLDATA
    pla
    dec a
    bne LowerFlash
    lda.w wColorWindow
    sta.l CGWSEL
    lda.w wColorMath
    sta.l CGADSUB
    lda.w wFixedColor
    sta.l COLDATA
    jsr.w RunLightFrame
    jmp.w AdvanceEventByte
FlashEventScreenEnd:
.ENDS

; 4F0C re-enable layers and step display brightness up to fifteen.
.BANK 0 SLOT 0
.ORG $2442
.SECTION "FadeEventIn" FORCE
FadeEventIn:
    inc.w wEventFadeBusy
    jsr.w RunLightFrame
    jsr.w RunFrameAfterObjects
    lda.b #$01
    sta.l INIDISP
    jsr.w RestoreLayersAndBackdrop
    lda.b #$00
    sta.b dpDisplayControl
    lda.b #$01
    sta.w wFading
    lda.b #$00
NextFadeInLevel:
    cmp.b #$0F
    beq EndEventFadeIn
    pha
    jsr.w RunFrameWithoutVm
    pla
    inc a
    sta.l INIDISP
    sta.b dpDisplayControl
    bra NextFadeInLevel
EndEventFadeIn:
    stz.w wFading
    stz.w wFadeRequest
    stz.w wEventFadeBusy
    jmp.w AdvanceEventByte
FadeEventInEnd:
.ENDS

; 4F0D reduce brightness once per frame, then show a black backdrop.
.BANK 0 SLOT 0
.ORG $247D
.SECTION "FadeEventOut" FORCE
FadeEventOut:
    inc.w wEventFadeBusy
    lda.b #$10
    sta.w wFading
NextFadeOutLevel:
    cmp.b #$00
    beq EndEventFadeOut
    pha
    jsr.w RunFrameWithoutVm
    pla
    dec a
    sta.b dpDisplayControl
    beq EndEventFadeOut
    sta.l INIDISP
    bra NextFadeOutLevel
EndEventFadeOut:
    jsr.w ShowBlackBackdrop
    stz.w wFading
    stz.w wEventFadeBusy
    jmp.w AdvanceEventByte
FadeEventOutEnd:
.ENDS

; 4F5D use three frames per step and share the final cleanup.
.BANK 0 SLOT 0
.ORG $24A5
.SECTION "FadeEventOutSlow" FORCE
FadeEventOutSlow:
    inc.w wEventFadeBusy
    lda.b #$10
    sta.w wFading
NextSlowFadeLevel:
    cmp.b #$00
    beq EndEventFadeOut
    pha
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    pla
    dec a
    sta.b dpDisplayControl
    beq EndEventFadeOut
    sta.l INIDISP
    bra NextSlowFadeLevel
FadeEventOutSlowEnd:
.ENDS

; 4F4A request fixed-color fade-in.
.BANK 0 SLOT 0
.ORG $24C7
.SECTION "RequestColorFadeIn" FORCE
RequestColorFadeIn:
    inc.w wEventFadeBusy
    inc.w wFadeRequest
    jsr.w FadeInFixedColor
    stz.w wEventFadeBusy
    jmp.w AdvanceEventByte
RequestColorFadeInEnd:
.ENDS

; 4F4B request fixed-color fade-out.
.BANK 0 SLOT 0
.ORG $24D6
.SECTION "RequestColorFadeOut" FORCE
RequestColorFadeOut:
    inc.w wEventFadeBusy
    inc.w wFadeRequest
    jsr.w BeginFixedColorFade
    stz.w wEventFadeBusy
    jmp.w AdvanceEventByte
RequestColorFadeOutEnd:
.ENDS

; 2B consume both bytes first. Count pairs of VM-free frames.
; Zero wraps to 256 iterations. Check the end without advancing again.
.BANK 0 SLOT 0
.ORG $24E5
.SECTION "DelayEvent" FORCE
DelayEvent:
    rep #$20
    inc.b dpEventCursor
    sep #$20
    jsr.w RunSpriteFrame
    lda [dpEventCursor]
    rep #$20
    inc.b dpEventCursor
    sep #$20
WaitEventFramePair:
    pha
    jsr.w RunFrameWithoutVm
    jsr.w RunFrameWithoutVm
    pla
    dec a
    bne WaitEventFramePair
    jsr.w RunLightFrame
    jmp.w CheckAdvancedEvent
DelayEventEnd:
.ENDS

; 4F0B disable NMI and jump to C0:0000 with command F0 pending.
.BANK 0 SLOT 0
.ORG $250E
.SECTION "RestartFromEvent" FORCE
RestartFromEvent:
    stz.b dpPadHeld
    sep #$20
    lda.b #$F0
    sta.w wSoundCommand
    lda.b #$00
    sta.l NMITIMEN
    jmp.w InitializeWorkRam
RestartFromEventEnd:
.ENDS

; Six special commands send two argument bytes via the CPU ports,
; then wait for the command echo. The command is saved on the stack.
.BANK 0 SLOT 0
.ORG $2520
.SECTION "SendEventPorts" FORCE
SendEventPorts:
    pha
AwaitPortIdle:
    lda.w wSoundCommand
    bne AwaitPortIdle
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.l APUIO1
    inc.b dpEventCursor
    sep #$20
    pla
    sta.l APUIO0
AwaitEventEcho:
    cmp.l APUIO0
    bne AwaitEventEcho
    lda.b #$00
    sta.l APUIO0
    jmp.w AdvanceEventByte
SendEventPortsEnd:
.ENDS

; 4F0A dispatch a three-byte command by direct port or mailbox.
; Mailbox command 10 also issues the follow-up request.
.BANK 0 SLOT 0
.ORG $2548
.SECTION "SendEventCommand" FORCE
SendEventCommand:
    rep #$20
    inc.b dpEventCursor
    sep #$20
AwaitCommandIdle:
    lda.w wSoundCommand
    bne AwaitCommandIdle
    lda [dpEventCursor]
    cmp.b #$80
    beq SendEventPorts
    cmp.b #$81
    beq SendEventPorts
    cmp.b #$18
    beq SendEventPorts
    cmp.b #$19
    beq SendEventPorts
    cmp.b #$1A
    beq SendEventPorts
    cmp.b #$1B
    beq SendEventPorts
    sta.w wSoundCommand
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wSoundArgument
    inc.b dpEventCursor
    sep #$20
    lda.w wSoundCommand
    cmp.b #$10
    bne SubmitWithoutFollowup
    stz.w wSoundParam10
    jsl.l SubmitEventMailbox
    jsr.w SendEventFollowup
    jsr.w SyncEventDisplay
    jmp.w AdvanceEventByte
SubmitWithoutFollowup:
    stz.w wSoundParam10
    jsl.l SubmitEventMailbox
    jsr.w SyncEventDisplay
    jmp.w AdvanceEventByte
SendEventCommandEnd:
.ENDS

; Wait until idle and submit the fixed 82 request with argument FF00.
.BANK 0 SLOT 0
.ORG $25A1
.SECTION "SendEventFollowup" FORCE
SendEventFollowup:
    lda.w wSoundCommand
    bne SendEventFollowup
    lda.b #$82
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    lda.b #$FF
    sta.w wSoundArgument+1
    jsl.l SubmitEventMailbox
    rts
SendEventFollowupEnd:
.ENDS

; Field VBlank handshake around mailbox changes.
.BANK 0 SLOT 0
.ORG $25D3
.SECTION "SyncEventDisplay" FORCE
SyncEventDisplay:
    jsr.w PrepareFieldVBlank
    jsl.l WaitForVBlank
    jsr.w FinishFieldFrame
    rts
SyncEventDisplayEnd:
.ENDS

; 4F54 read the command and first argument from scratch.
.BANK 0 SLOT 0
.ORG $25DE
.SECTION "SendScratchCommand" FORCE
SendScratchCommand:
    jsr.w SyncEventDisplay
AwaitScratchIdle:
    lda.w wSoundCommand
    bne AwaitScratchIdle
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    and.w #$00FF
    tax
    lda.w wEventScratch,x
    sta.w wSoundCommand
    sep #$20
    stz.w wSoundParam10
    jsl.l SubmitEventMailbox
    jsr.w SyncEventDisplay
    jmp.w AdvanceEventByte
SendScratchCommandEnd:
.ENDS

; 4F09 take the command and first argument from the stream.
.BANK 0 SLOT 0
.ORG $2605
.SECTION "SendEventWord" FORCE
SendEventWord:
    jsr.w SyncEventDisplay
AwaitEventWordIdle:
    lda.w wSoundCommand
    bne AwaitEventWordIdle
    rep #$20
    inc.b dpEventCursor
    lda [dpEventCursor]
    sta.w wSoundCommand
    inc.b dpEventCursor
    sep #$20
    stz.w wSoundParam10
    jsl.l SubmitEventMailbox
    jsr.w SyncEventDisplay
    jmp.w AdvanceEventByte
SendEventWordEnd:
.ENDS

; 4F08 only update the command byte.
.BANK 0 SLOT 0
.ORG $2627
.SECTION "SendEventByte" FORCE
SendEventByte:
    jsr.w SyncEventDisplay
AwaitEventByteIdle:
    lda.w wSoundCommand
    bne AwaitEventByteIdle
    rep #$20
    inc.b dpEventCursor
    sep #$20
    lda [dpEventCursor]
    sta.w wSoundCommand
    jsl.l SubmitEventMailbox
    jsr.w SyncEventDisplay
    jmp.w AdvanceEventByte
SendEventByteEnd:
.ENDS

; 4F3A issue command 80, wait for port 3 and the mailbox to clear,
; submit 11 with the saved ID and finish with two more requests.
.BANK 0 SLOT 0
.ORG $2644
.SECTION "RestoreEventSound" FORCE
RestoreEventSound:
    jsr.w SyncEventDisplay
AwaitRestoreIdle:
    lda.w wSoundCommand
    bne AwaitRestoreIdle
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$10
    sta.w wSoundArgument
    lda.b #$00
    sta.w wSoundArgument+1
    jsl.l SubmitEventMailbox
WaitForPortThree:
    lda.l APUIO3
    bne WaitForPortThree
WaitForRestoreCommand:
    lda.w wSoundCommand
    bne WaitForRestoreCommand
    lda.b #$11
    sta.w wSoundCommand
    lda.w wSavedSoundID
    sta.w wActiveSoundID
    sta.w wSoundArgument
    lda.b #$00
    sta.w wSoundArgument+1
    stz.w wSoundParam10
    jsl.l SubmitEventMailbox
WaitForSavedID:
    lda.w wSoundCommand
    bne WaitForSavedID
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$10
    sta.w wSoundArgument
    lda.b #$FF
    sta.w wSoundArgument+1
    jsl.l SubmitEventMailbox
    jsr.w SendEventFollowup
    jsr.w SyncEventDisplay
    jmp.w AdvanceEventByte
RestoreEventSoundEnd:
.ENDS

; 4F07 wait for any repeated pad bit.
.BANK 0 SLOT 0
.ORG $26A5
.SECTION "EventWaitForButton" FORCE
EventWaitForButton:
    jsr.w WaitForButton
    jmp.w AdvanceEventByte
EventWaitForButtonEnd:
.ENDS

; Clear prior repeat state and keep the rest of the field running.
.BANK 0 SLOT 0
.ORG $26AB
.SECTION "WaitForButton" FORCE
WaitForButton:
    jsr.w RunSpriteFrame
    lda.b #$64
    sta.w wPadRepeatDelay
    rep #$20
    stz.w wPadRepeat
    sep #$20
PollAllButtons:
    jsr.w RunFrameWithoutVm
    lda.w wPadRepeat+1
    ora.w wPadRepeat
    beq PollAllButtons
    jsr.w RunLightFrame
    rts
WaitForButtonEnd:
.ENDS

; 2C wait for an accepted button before advancing.
.BANK 0 SLOT 0
.ORG $26C9
.SECTION "EventPause" FORCE
EventPause:
    jsr.w WaitForDialogue
    jmp.w AdvanceEventByte
EventPauseEnd:
.ENDS

; Poll two twenty-frame intervals. Alternate prompt tiles 207F and
; 2002 in VRAM. The accepted mask is D0 on high and F0 on low.
.BANK 0 SLOT 0
.ORG $26CF
.SECTION "WaitForDialogue" FORCE
WaitForDialogue:
    jsr.w RunSpriteFrame
    lda.b #$64
    sta.w wPadRepeatDelay
    rep #$20
    stz.w wPadRepeat
    sep #$20
StartDialogueBlink:
    lda.b #$14
PollFirstInterval:
    pha
    jsr.w RunFrameWithoutVm
    lda.w wPadRepeat+1
    and.b #$D0
    ora.w wPadRepeat
    and.b #$F0
    bne DiscardBlinkCount
    pla
    dec a
    bne PollFirstInterval
    lda.b #$80
    sta.l VMAIN
    ldy.w wTextSlotOffset
    rep #$20
    lda.w wSlotPromptVram,y
    sta.l VMADDL
    lda.w #$207F
    sta.l VMDATAL
    sep #$20
    lda.b #$14
PollSecondInterval:
    pha
    jsr.w RunFrameWithoutVm
    lda.w wPadRepeat+1
    and.b #$D0
    ora.w wPadRepeat
    and.b #$F0
    bne DiscardBlinkCount
    pla
    dec a
    bne PollSecondInterval
    bra RestoreDialogueTile
DiscardBlinkCount:
    pla
RestoreDialogueTile:
    lda.b #$80
    sta.l VMAIN
    ldy.w wTextSlotOffset
    rep #$20
    lda.w wSlotPromptVram,y
    sta.l VMADDL
    lda.w #$2002
    sta.l VMDATAL
    sep #$20
    lda.w wPadRepeat+1
    and.b #$D0
    ora.w wPadRepeat
    and.b #$F0
    beq RepeatDialogueBlink
    jsr.w RunLightFrame
    rts
RepeatDialogueBlink:
    jmp.w StartDialogueBlink
WaitForDialogueEnd:
.ENDS

; 2D toggle the slot's palette between one and two.
.BANK 0 SLOT 0
.ORG $2756
.SECTION "ToggleTextPalette" FORCE
ToggleTextPalette:
    rep #$20
    ldy.w wTextSlotOffset
    lda.w wSlotTileWord,y
    bit.w #$0800
    bne UseTextPaletteOne
    and.w #$E3FF
    ora.w #$0800
    bra StoreTextPalette
UseTextPaletteOne:
    and.w #$E3FF
    ora.w #$0400
StoreTextPalette:
    sta.w wSlotTileWord,y
    sep #$20
    jmp.w AdvanceEventByte
ToggleTextPaletteEnd:
.ENDS

; Disable interrupts and transfers around the filtered command service.
; Restore NMI and automatic joypad reads before resuming.
.BANK 63 SLOT 0
.ORG $0024
.SECTION "SubmitEventMailbox" FORCE
SubmitEventMailbox:
    stz.b dpPendingHdma
    jsl.l RunTransferFrame
    lda.b #$00
    sta.l NMITIMEN
    stz.b dpPendingHdma
    stz.b dpPendingDma
    sta.l MDMAEN
    sta.l HDMAEN
    lda.b #$FF
    sta.l WH0
    sta.l WH2
    lda.b #$00
    sta.l WH1
    sta.l WH3
    jsl.l SubmitSoundCommand
    lda.l RDNMI
    lda.b #$81
    sta.l NMITIMEN
    jsl.l RunTransferFrame
    rtl
SubmitEventMailboxEnd:
.ENDS
