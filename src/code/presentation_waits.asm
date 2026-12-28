; Static, no known caller for these three entries. M8, DBR=7E.
; Bit zero allows the display shadow to reach INIDISP.
.BANK 1 SLOT 0
.ORG $C45E
.SECTION "RestoreOptionalBrightness" FORCE
RestoreOptionalBrightness:
    lda.w wC1DisplayOptions
    bit.b #$01
    bne SendOptionalBrightness
    rts
SendOptionalBrightness:
    lda.w wC1VideoShadow
    sta.l INIDISP
    rts
RestoreOptionalBrightnessEnd:
.ENDS

; Use brightness eight with the same gate.
.BANK 1 SLOT 0
.ORG $C46E
.SECTION "DimOptionalBrightness" FORCE
DimOptionalBrightness:
    lda.w wC1DisplayOptions
    bit.b #$01
    bne SetHalfBrightness
    rts
SetHalfBrightness:
    lda.b #$08
    sta.l INIDISP
    rts
DimOptionalBrightnessEnd:
.ENDS

; Bit one waits for B to disable the gate or A to request two frames.
; Busy-wait on the interrupt latch and preserve the countdown on stack.
.BANK 1 SLOT 0
.ORG $C47D
.SECTION "WaitOptionalFrames" FORCE
WaitOptionalFrames:
    lda.w wC1DisplayOptions
    bit.b #$02
    bne PollOptionalButtons
    rts
PollOptionalButtons:
    lda.w wC1Pad+1
    bit.b #$80
    bne CancelOptionalWait
    lda.w wC1Pad
    bit.b #$80
    beq PollOptionalButtons
    lda.b #$02
RequestOptionalFrame:
    pha
    lda.b #$01
    tsb.w wC1FramePending
AwaitOptionalFrame:
    lda.w wC1FramePending
    cmp.b #$00
    bne AwaitOptionalFrame
    pla
    dec a
    bne RequestOptionalFrame
    rts
CancelOptionalWait:
    lda.b #$02
    trb.w wC1DisplayOptions
    rts
WaitOptionalFramesEnd:
.ENDS
