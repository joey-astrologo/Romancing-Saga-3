.ORG $0AD0
Shape07:
    mov a,$B4
    lsr a
    lsr a
    ret
Shape05:
    mov a,$B4
    lsr a
    ret
Shape03:
    mov a,$B4
    lsr a
    mov $B7,a
    lsr a
    clrc
    adc a,$B7
    ret
Shape0F:
    mov a,$B4
    lsr a
    lsr a
    or a,#$C0
    ret
Shape0D:
    mov a,$B4
    setc
    ror a
    ret
Shape0B:
    mov a,$B4
    setc
    ror a
    mov $B7,a
    setc
    ror a
    clrc
    adc a,$B7
    ret
Shape17:
    mov a,$B4
    lsr a
    lsr a
    ret
Shape15:
    mov a,$B4
    lsr a
    ret
Shape13:
    mov a,$B4
    lsr a
    mov $B7,a
    lsr a
    clrc
    adc a,$B7
    ret
Shape10:
    mov a,x
    beq At0B15
    mov a,$B5
    bra At0B1A
At0B15:
    mov a,$B4
    bbs $B5.7,At0B1C
At0B1A:
    eor a,#$FF
At0B1C:
    ret
At0B1D:
    mov a,#$00
    ret
At0B20:
    mov a,$B4
    ret
Shape00:
    mov a,$B5
    beq At0B20
    bra At0B1D

; The two mutable blocks at 1E97 and 1EC4 are private sample storage.
UpdateNoiseBlocks:
    mov a,$D9
    cmp a,#$23
    bne At0B39
    mov a,#$70
    eor a,!$1E98
    mov !$1E98,a
    mov a,$D9
At0B39:
    lsr a
    mov y,a
    mov a,#$70
    bcc At0B40
    xcn a
At0B40:
    eor a,!$1E97+y
    mov !$1E97+y,a
    mov a,$D9
    inc a
    cmp a,#$24
    beq Overlap0B5A+1
    push a
    lsr a
    mov y,#$00
    mov x,#$09
    div ya,x
    mov a,y
    pop a
    bne At0B5D
    inc a
    inc a
Overlap0B5A:
    mov y,!$03E8    ; Branch to +1 executes mov a,#$03
At0B5D:
    mov $D9,a
    asl $DD
    mov a,$DD
    and a,#$48
    beq At0B9F
    set1 $DD.0
    mov a,$DB
    cmp a,#$23
    bne At0B79
    mov a,#$70
    eor a,!$1EC5
    mov !$1EC5,a
    mov a,$DB
At0B79:
    lsr a
    mov y,a
    mov a,#$70
    bcc At0B80
    xcn a
At0B80:
    eor a,!$1EC4+y
    mov !$1EC4+y,a
    mov a,$DB
    inc a
    cmp a,#$24
    beq Overlap0B9A+1
    push a
    lsr a
    mov y,#$00
    mov x,#$09
    div ya,x
    mov a,y
    pop a
    bne At0B9D
    inc a
    inc a
Overlap0B9A:
    mov y,!$03E8    ; Branch to +1 executes mov a,#$03
At0B9D:
    mov $DB,a
At0B9F:
    ret

; Require matching token reads before latching the other ports.
PollMailbox:
    mov x,HostToken
    bne At0BA7
    ret
At0BA5:
    mov x,HostToken
At0BA7:
    cmp x,HostToken
    bne At0BA5
    movw ya,HostArg2
    movw RequestWord,ya
    movw ya,HostToken
    movw RequestId,ya
    call !RestartTimers
DispatchMailbox:
    mov x,RequestId
    mov a,x
    bpl At0BC6
    movw ya,RequestWord
    movw HostArg2,ya
    movw ya,RequestId
    movw HostToken,ya
    jmp !DispatchControl
At0BC6:
    and a,#$0F
    asl a
    mov y,a
    cmp x,#$10
    bcc At0BEF
    cmp x,#$18
    bcs At0BE3

; Requests 10..17 stack two destinations. Run the preparatory routine before the primary one.
    mov a,!$1782+y
    push a
    mov a,!RequestOps+y
    push a
    mov a,!$17A2+y
    push a
    mov a,!PrepareOps+y
    push a
    ret
At0BE3:
    cmp x,#$20
    bcs At0BEF
    mov a,!$1782+y
    push a
    mov a,!RequestOps+y
    push a
At0BEF:
    movw ya,RequestWord
    movw HostArg2,ya
    movw ya,RequestId
    movw HostToken,ya
    ret
SaveThenLoadBase:
    call !SaveVoiceState
Request00:
    mov $BA,#$10
    bra At0C06
SaveThenLoadExtended:
    call !SaveVoiceState
LoadExtendedSet:
    mov $BA,#$20
At0C06:
    mov a,#$FF
    mov y,#$5C
    call !WriteDsp
    mov $BD,RequestArg
    mov a,RequestWord
    mov $4D,a
    mov a,$91
    and a,#$0F
    cmp a,RequestedDelay
    beq At0C24
    mov RequestedDelay,a
    or DriverFlags,#$03
    call !PrepareEchoTransfer
At0C24:
    mov y,!$F164
    beq At0C4D
    push y
    mov a,!$F168
    mul ya
    movw WorkIndex,ya
    pop y
    mov a,!$F169
    mul ya
    mov y,a
    mov a,#$00
    addw ya,WorkIndex
    movw WorkIndex,ya
    mov a,!$F160
    mov y,!$F161
    addw ya,WorkIndex
    mov a,y
    bne At0C4D
    mov !$F164,a
    mov !$F161,a
At0C4D:
    mov a,#$00
    mov y,a
    movw EffectMask,ya
    mov EffectUpdateMask,a
    mov !$F1F0,a
    mov !$20C1,a
    movw $D3,ya
    mov $D2,a
    call !ReceiveTransfer
    clr1 DriverFlags.5
    clr1 MixerFlags.2
    cmp $BC,$BD
    bne At0CAA
    call !RestoreVoiceState
    mov a,BaseMask
    beq At0CAA
    and DspFlags,#$E0
    or DspFlags,$62
    mov x,#$00
    mov VoiceBit,#$01
At0C7C:
    inc VoiceTicks+x
    mov VoiceOffset,x
    call !WriteVoiceSampleNumber
    mov a,x
    xcn a
    lsr a
    mov y,a
    mov a,#$00
    call !WriteDsp
    inc y
    call !WriteDsp
    inc y
    mov $9D,y
    call !ScalePitch
    inc x
    inc x
    asl VoiceBit
    bne At0C7C
    mov a,#$00
    mov KeyOnMask,BaseUpdateMask
    mov KeyOffMask,a
    mov EffectUpdateMask,a
    mov DirtyLevels,BaseMask
    bra At0CAD
At0CAA:
    call !ClearVoiceState
At0CAD:
    bbc DriverFlags.0,At0CC5
    bbc DriverFlags.1,At0CBE
    mov x,#$82
    call !WaitEchoTicks
    mov EchoElapsed,#$00
    call !EnableEchoWrites
At0CBE:
    mov x,#$81
    call !WaitEchoTicks
    clr1 DriverFlags.0
At0CC5:
    mov EchoMask,BaseEcho
    mov NoiseMask,BaseNoise
    mov PitchModMask,BasePitchMod
    mov x,#$FF
    mov sp,x
    mov a,Timer0Count
    jmp !PollUntilTick
ResetVoice:
    mov a,x
    asl a
    mov RepeatIndex+x,a
    mov a,#$00
    mov !$F2C0+x,a
    mov !$F2C1+x,a
    mov !$0150+x,a
    mov !$0151+x,a
    mov !$0170+x,a
    mov !$0171+x,a
    mov !$F480+x,a
    mov !$F481+x,a
    mov !$F3A0+x,a
    mov !$F361+x,a
    mov !$F300+x,a
    inc a
    mov VoiceTicks+x,a
    mov a,#$10
    mov !$F301+x,a
    ret
PrepareRequest:
    mov a,RequestArg
    cmp a,$80
    mov $80,a
    beq At0D13
    mov HostArg1,a
    mov HostToken,x
    ret
At0D13:
    pop a
    pop a
    mov a,#$FF
    mov HostArg1,a
    mov HostToken,x
At0D1B:
    mov a,HostToken
    beq At0D1B
    mov a,BaseMask
    beq At0D26
    jmp !RestartTimers
At0D26:
    call !RestartTimers
SilenceAll:
    call !ClearVoiceState
    mov KeyOffMask,#$FF
    clr1 MixerFlags.2
    ret
ClearVoiceState:
    mov a,#$00
    mov y,a
    mov BaseMask,a
    movw EffectMask,ya
    mov BaseEcho,a
    mov BaseNoise,a
    mov BasePitchMod,a
    mov KeyOnMask,a
    mov KeyOffMask,a
    mov BaseUpdateMask,a
    mov $5A,a
    mov $5C,a
    mov $60,a
    mov $7C,a
    mov $7B,a
    mov DirtyLevels,a
    mov $47,#$01
    mov $48,#$FF
    mov y,$BA
    mov x,#$10
At0D5B:
    mov a,!$2203+y
    mov $01+x,a
    dec y
    dec x
    bne At0D5B
    mov a,!$2200
    mov $00,a
    mov a,!$2201
    mov $01,a
    mov a,#$24
    mov y,#$22
    subw ya,$00
    movw $00,ya
    mov x,#$0E
    mov VoiceBit,#$80
    mov a,!$2202
    mov y,!$2203
    movw WorkIndex,ya
At0D83:
    mov a,VoiceCursor+x
    mov y,VoiceCursorHi+x
    cmpw ya,WorkIndex
    beq At0D9C
    or BaseMask,VoiceBit
    addw ya,$00
    mov VoiceCursor+x,a
    mov VoiceCursorHi+x,y
    call !ResetVoice
    mov a,#$FF
    mov !$F220+x,a
At0D9C:
    dec x
    dec x
    lsr VoiceBit
    bne At0D83
    ret
RouteVoices67:
    mov x,#$1E
    mov a,#$80
    mov y,#$C0
    bra At0DC1
RouteVoices45:
    mov x,#$1A
    mov a,#$20
    mov y,#$30
    bra At0DC1
RouteVoices23:
    mov x,#$16
    mov a,#$08
    mov y,#$0C
    bra At0DC1
RouteVoices01:
    mov x,#$12
    mov a,#$02
    mov y,#$03
At0DC1:
    bbc MixerFlags.4,At0DC5
    ret
At0DC5:
    mov VoiceBit,a
    mov $91,y
    mov ScanPtr,RequestArg
    mov $95,#$00
    asl ScanPtr
    rol $95
    asl ScanPtr
    rol $95
    mov a,#$00
    mov y,#$31
    addw ya,ScanPtr
    movw ScanPtr,ya
    mov y,#$03
    mov $A5,#$00
At0DE4:
    mov a,[ScanPtr]+y
    beq Overlap0E19+1
    mov VoiceCursorHi+x,a
    dec y
    mov a,[ScanPtr]+y
    mov VoiceCursor+x,a
    or $A5,VoiceBit
    call !ResetVoice
    inc VoiceTicks+x
    mov a,#$46
    mov !$F241+x,a
    mov a,RequestWord
    mov !$F281+x,a
    mov a,#$48
    mov !$F200+x,a
    mov a,#$00
    mov !$F2C0+x,a
    mov !$F2C1+x,a
    push y
    mov a,#$02
    call !SelectInstrument
    pop y
    dec x
    dec x
    lsr VoiceBit
Overlap0E19:
    mov a,#$DC    ; Branch to +1 executes dec y
    dec y
    bpl At0DE4
    mov a,$91
    tclr1 !SpecialMask
    and a,EffectMask
    or a,$A5
    tclr1 !KeyOnMask
    tclr1 !$005B
    tclr1 !$005D
    tclr1 !$0061
    tclr1 !$00D1
    tclr1 !$00D2
    tset1 !KeyOffMask
    tclr1 !EffectUpdateMask
    mov VoiceByte,a
    mov x,#$1E
    mov VoiceBit,#$80
    bra At0E4F
At0E48:
    call !RetireVoice
At0E4B:
    dec x
    dec x
    lsr VoiceBit
At0E4F:
    asl VoiceByte
    bcs At0E48
    bne At0E4B
    mov a,$A5
    tset1 !EffectMask
    tclr1 !$008A
    tclr1 !$008C
    tclr1 !$008B
    tclr1 !BaseUpdateMask
    ret
Request0C:
    mov a,#$00
    bra At0E6D
Request0D:
    mov a,#$C0
At0E6D:
    mov !$F1F5,a
    mov a,!$F1F0
    beq At0EBC
    mov VoiceBit,#$40
    mov x,#$1C
    mov VoiceOffset,x
    call !RetireVoice
    asl VoiceBit
    mov x,#$1E
    mov VoiceOffset,x
    call !RetireVoice
    mov a,#$C0
    tset1 !EffectMask
    tclr1 !SpecialMask
    tclr1 !$008A
    tclr1 !$008C
    tclr1 !$008B
    tset1 !KeyOffMask
    tclr1 !KeyOnMask
    tclr1 !BaseUpdateMask
    tclr1 !EffectUpdateMask
    mov a,RequestArg
    mov !$F1F4,a
    mov a,#$8D
    mov y,#$1E
    movw $1E,ya
    mov a,#$8C
    mov y,#$1E
    movw $20,ya
    mov a,#$02
    mov $42,a
    mov $44,a
At0EBC:
    ret
