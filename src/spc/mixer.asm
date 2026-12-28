.ORG $089C
PollDuringMix:
    mov a,HostToken
    beq At08DC
    cmp a,HostToken
    bne PollDuringMix
    cmp a,#$FE
    beq At08DC
    cmp a,#$10
    bcc At08B0
    cmp a,#$18
    bcc At08DC
At08B0:
    push x
    mov x,$D8
    mov !$F16C+x,a
    mov y,a
    mov a,HostArg1
    mov !$F16D+x,a
    mov HostArg1,a
    mov a,HostArg2
    mov !$F16E+x,a
    mov HostArg2,a
    mov a,HostArg3
    mov !$F16F+x,a
    mov HostArg3,a
    mov a,x
    clrc
    adc a,#$04
    cmp a,#$40
    bcs At08D6
    mov $D8,a
At08D6:
    pop x
    call !RestartTimers
    mov HostToken,y
At08DC:
    ret
DrainPendingCommands:
    mov x,#$00
At08DF:
    mov a,!$F16C+x
    beq At0902
    mov RequestId,a
    mov a,!$F16D+x
    mov RequestArg,a
    mov a,!$F16E+x
    mov RequestWord,a
    mov a,!$F16F+x
    mov $91,a
    push x
    call !DispatchMailbox
    pop a
    clrc
    adc a,#$04
    mov x,a
    cmp x,#$40
    bne At08DF
At0902:
    mov a,x
    beq At0910
    mov a,#$00
At0907:
    mov !$F168+x,a
    dec x
    dec x
    dec x
    dec x
    bne At0907
At0910:
    mov $D8,a
    ret
UpdateVoice:
    mov a,!$0151+x
    beq At097B
    mov VoiceByte,a
    cmp x,#$10
    bcs At0923
    mov a,!$0111+x
    bne At097B
At0923:
    mov a,!$F2E1+x
    dec a
    bne At0978
    mov a,!$F400+x
    mov $B4,a
    mov a,!$F420+x
    mov $B5,a
    mov a,!$F221+x
    and a,#$07
    mov ShapeStep,a
    call !SelectWaveShape
    mov x,VoiceOffset
    mov !$F420+x,a
    mov $B4,a
    mov a,!$F221+x
    and a,#$70
    or a,ShapeStep
    mov !$F221+x,a
    mov a,!$F301+x
    mov y,a
    mov a,!$F300+x
    movw WorkIndex,ya
    mov a,$B4
    mul ya
    movw $9E,ya
    mov y,WorkIndex
    mov a,$B4
    mul ya
    mov a,y
    mov y,#$00
    addw ya,$9E
    bbc $B4.7,At096B
    subw ya,WorkIndex
At096B:
    mov !$F4C0+x,a
    mov a,y
    mov !$F4C1+x,a
    or $D2,VoiceBit
    mov a,!$F2E0+x
At0978:
    mov !$F2E1+x,a
At097B:
    mov a,!$0170+x
    beq At09BE
    mov VoiceByte,a
    mov a,!$0131+x
    bne At09BE
    mov a,!$F321+x
    dec a
    bne At09BB
    mov a,!$F440+x
    mov $B4,a
    mov a,!$F460+x
    mov $B5,a
    mov a,!$F221+x
    and a,#$70
    xcn a
    mov ShapeStep,a
    call !SelectWaveShape
    mov x,VoiceOffset
    mov !$F460+x,a
    mov $B4,a
    mov a,!$F221+x
    and a,#$07
    xcn a
    or a,ShapeStep
    xcn a
    mov !$F221+x,a
    or DirtyLevels,VoiceBit
    mov a,!$F320+x
At09BB:
    mov !$F321+x,a
At09BE:
    movw ya,DirtyLevels
    bne At09C3
    ret
At09C3:
    mov a,x
    and a,#$0F
    mov WorkIndex,a
    xcn a
    lsr a
    mov $9D,a
    mov a,VoiceBit
    and a,DirtyLevels
    beq At0A38
    clr1 MixerFlags.5
    mov $9E,#$80
    bbs MixerFlags.0,At09E8
    mov a,!$F281+x
    mov y,a
    mov a,!$F481+x
    call !AddClamped
    eor a,#$FF
    mov $9E,a
At09E8:
    mov a,!$F241+x
    mov y,a
    mov $9F,a
    mov a,!$F460+x
    beq At09FF
    asl a
    mul ya
    bcs At09FF
    mov a,y
    adc a,$9F
    bpl At09FE
    mov a,#$7F
At09FE:
    mov y,a
At09FF:
    mov a,$A9
    mul ya
    cmp x,#$10
    bcs At0A17
    mov a,VoiceBit
    and a,MuteMask
    beq At0A10
    mov y,#$00
    bra At0A17
At0A10:
    mov a,!$F220+x
    mul ya
    mov a,$4D
    mul ya
At0A17:
    mov $9F,y
    mov a,$9E
At0A1B:
    mul ya
    mov a,y
    mov y,WorkIndex
    mov !$00BF+y,a
    mov y,$9D
    mov DspAddress,y
    mov DspData,a
    not1 $009C.0
    inc $9D
    bbs $9D.1,At0A38
    mov a,$9E
    eor a,#$FF
    mov y,$9F
    bra At0A1B
At0A38:
    mov a,VoiceBit
    and a,$D2
    beq At0A84
    set1 $9D.1
ScalePitch:
    mov a,!$F4E0+x
    clrc
    adc a,!$F4C0+x
    mov $9E,a
    mov a,!$F4E1+x
    adc a,!$F4C1+x
    mov $9F,a
    cmp x,#$10
    bcc At0A59
    movw ya,$9E
    bra At0A75
At0A59:
    mov y,$B0
    mul ya
    movw $A0,ya
    mov y,$B0
    mov a,$9E
    mul ya
    mov a,y
    mov y,#$00
    addw ya,$A0
    bbs $B0.7,At0A75
    asl a
    mov $A2,a
    mov a,y
    rol a
    mov y,a
    mov a,$A2
    addw ya,$9E
At0A75:
    mov WorkIndex,x
    mov x,$9D
    mov DspAddress,x
    mov DspData,a
    inc x
    mov DspAddress,x
    mov DspData,y
    mov x,WorkIndex
At0A84:
    ret

; Three tables of eight local jumps, selected by the upper two bits of A6.
SelectWaveShape:
    mov a,ShapeStep
    beq At0A8B
    dec ShapeStep
At0A8B:
    asl a
    mov x,a
    cmp VoiceByte,#$C0
    bcs At0A9D
    cmp VoiceByte,#$80
    bcs At0A9A
    jmp [!ShapeLow+x]
At0A9A:
    jmp [!ShapeMiddle+x]
At0A9D:
    jmp [!ShapeHigh+x]
