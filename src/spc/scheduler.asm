.ORG $0200

; IPL jumps here with the DSP muted. Clear page zero below the I/O registers.
StartDriver:
    clrp
    di
    mov x,#$FF
    mov sp,x
    mov a,#$00
    mov x,a
ClearDirectPage:
    mov (x)+,a
    cmp x,#$F0
    bne ClearDirectPage
    dec $80
    decw $BC
    mov y,#$2C
    call !WriteDsp
    mov y,#$3C
    call !WriteDsp
    mov x,#$40
At021D:
    mov !$F168+x,a
    dec x
    dec x
    dec x
    dec x
    bne At021D

; Set DSP DIR to 20, the page holding four-byte start and loop pairs.
    mov a,#$20
    mov y,#$5D
    call !WriteDsp
    mov y,#$07
    mov x,#$A0
InitializeGains:
    mov DspAddress,y
    mov DspData,x
    mov a,y
    clrc
    adc a,#$10
    mov y,a
    bpl InitializeGains
    mov ApuControl,#$30
    mov Timer0Target,#$27
    mov Timer1Target,#$80
    mov ApuControl,#$03
    mov RequestArg,#$05
    call !SetEchoDelay
    dec KeyOffMask
    mov RampDivider,#$07
    mov x,#$04
At0255:
    mov a,#$FF
    mov !$F15F+x,a
    inc a
    mov !$F162+x,a
    dec x
    dec x
    bne At0255
    mov a,#$8E
    mov !$2040,a
    mov a,#$1E
    mov !$2041,a
    mov a,#$97
    mov !$2042,a
    mov a,#$1E
    mov !$2043,a
    mov a,#$BB
    mov !$2044,a
    mov a,#$1E
    mov !$2045,a
    mov a,#$C4
    mov !$2046,a
    mov a,#$1E
    mov !$2047,a
    mov a,#$FF
    mov !$21A0,a
    mov !$21A2,a
    mov a,#$E0
    mov !$21A1,a
    mov !$21A3,a
    mov a,#$E1
    mov !$2120,a
    mov !$2122,a
    mov a,#$00
    mov !$2121,a
    mov !$2123,a
    mov a,#$40
    mov $DE,a
    mov $DF,a
    mov a,#$00
    mov !$F1F0,a
    mov a,#$02
    mov $D9,a
    mov $DB,a
    lsr a
    mov $DD,a
    mov a,#$20
    mov $4F,a
    mov a,#$40
    mov $76,a
    mov x,#$10
    mov y,#$08
At02CA:
    mov a,!$1E5D+y
    mov $64+x,a
    dec x
    dec x
    dbnz y,At02CA

; Service commands while waiting for timer 0. The paired shadow tables are one-based.
PollUntilTick:
    call !PollMailbox
    mov y,Timer0Count
    beq PollUntilTick
    bbc MixerFlags.0,CopyMasterLevelPair
    bbs MixerFlags.1,BeginShadowWrite
CopyMasterLevelPair:
    mov a,$4F
    mov $E0,a
    mov $E1,a
BeginShadowWrite:
    mov y,#$13
FlushDspShadows:
    mov a,!$1800+y
    mov DspAddress,a
    mov a,!$1813+y
    mov x,a
    mov a,(x)
    mov DspData,a
    dbnz y,FlushDspShadows
    mov KeyOffMask,y
    mov KeyOnMask,y
    bbs DriverFlags.7,UseExtendedStatus
    mov y,BaseMask
    beq SendBasicStatus
    mov y,$80
SendBasicStatus:
    mov a,EffectMask
    movw HostArg2,ya
    mov a,$D4
    xcn a
    or a,$7B
    mov y,a
    mov a,#$00
    movw HostToken,ya
    bra CheckPause
UseExtendedStatus:
    call !SendExtendedStatus
CheckPause:
    bbs MixerFlags.4,PollUntilTick
    dec RampDivider
    bne UpdateActiveVoices
    mov RampDivider,#$07
    call !TickMasterRamps
UpdateActiveVoices:
    call !ReleaseSpecialVoices
    call !TickSequencers
    call !DrainPendingCommands
    bbs MixerFlags.4,PollUntilTick
UpdateBaseVoices:
    mov x,#$00
    mov VoiceBit,#$01
    mov a,EffectMask
    or a,SpecialMask
    eor a,#$FF
    and a,BaseMask
    and a,BaseUpdateMask
    mov PendingVoices,a
    mov a,!$F161
    mov $A9,a
    bra At0353
At0347:
    mov VoiceOffset,x
    call !UpdateVoice
    call !PollDuringMix
At034F:
    inc x
    inc x
    asl VoiceBit
At0353:
    lsr PendingVoices
    bcs At0347
    bne At034F
UpdateEffectVoices:
    mov x,#$10
    mov VoiceBit,#$01
    mov a,SpecialMask
    eor a,#$FF
    and a,EffectMask
    and a,EffectUpdateMask
    mov PendingVoices,a
    mov a,!$F163
    mov $A9,a
    bra At037B
At036F:
    mov VoiceOffset,x
    call !UpdateVoice
    call !PollDuringMix
At0377:
    inc x
    inc x
    asl VoiceBit
At037B:
    lsr PendingVoices
    bcs At036F
    bne At0377
    mov a,#$00
    mov y,a
    movw DirtyLevels,ya
    call !DrainPendingCommands
    call !UpdateMixRamp
    call !UpdateNoiseBlocks
    jmp !PollUntilTick

; The word inside the MOV at 0394 is also read as an address during transfers.
TickSequencers:
    clr1 DriverFlags.2
MixerPatchAddress:
    mov y,!MixerPoll
    bbs DriverFlags.5,At03B9
    mov a,$47
    mov y,$AB
    beq At03B2
    mul ya
    mov a,y
    bbs $AB.7,At03AF
    asl a
    clrc
    adc a,$47
    bcc At03B2
    mov a,#$FF
    bra At03B2
At03AF:
    bne At03B2
    inc a
At03B2:
    clrc
    adc a,$48
    mov $48,a
    bcc At0415
At03B9:
    mov x,#$00
    mov VoiceBit,#$01
    mov PendingVoices,BaseMask
    bra At0409
At03C3:
    mov VoiceOffset,x
    dec VoiceTicks+x
    bne At03D3
    clr1 DriverFlags.3
    call !ReadVoiceEvent
    bbc DriverFlags.3,At03FF
    bra At0405
At03D3:
    mov y,#$00
    cmp x,#$10
    bcs Overlap03D9+1
Overlap03D9:
    mov a,#$FC    ; Branch to +1 executes inc y
    mov a,#$02
    cbne VoiceTicks+x,At03FF
    mov a,!$005A+y
    and a,VoiceBit
    bne At03FF
    mov a,VoiceBit
    eor a,#$FF
    and a,!BaseUpdateMask+y
    mov !BaseUpdateMask+y,a
    mov a,y
    bne At03FC
    mov a,EffectMask
    or a,SpecialMask
    and a,VoiceBit
    bne At03FF
At03FC:
    or KeyOffMask,VoiceBit
At03FF:
    call !StepVoiceCounters
MixerPoll:
    call !PollDuringMix
At0405:
    inc x
    inc x
    asl VoiceBit
At0409:
    lsr PendingVoices
    bcs At03C3
    bne At0405
    bbs DriverFlags.2,At042E
    call !UpdateMasterSteps
At0415:
    set1 DriverFlags.2
    bbs DriverFlags.5,At0423
    mov a,#$81
    clrc
    adc a,$49
    mov $49,a
    bcc At042E
At0423:
    mov x,#$10
    mov VoiceBit,#$01
    mov a,EffectMask
    mov PendingVoices,a
    bne At0409
At042E:
    ret

; The transfer path has its own copy of the DSP flush and per-voice sweep.
ServiceDuringTransfer:
    bbc MixerFlags.4,At0433
    ret
At0433:
    bbc MixerFlags.0,At0439
    bbs MixerFlags.1,At043F
At0439:
    mov a,$4F
    mov $E0,a
    mov $E1,a
At043F:
    mov y,#$13
At0441:
    mov a,!$1800+y
    mov DspAddress,a
    mov a,!$1813+y
    mov x,a
    mov a,(x)
    mov DspData,a
    dbnz y,At0441
    mov KeyOffMask,y
    mov KeyOnMask,y
    dec RampDivider
    bne At045D
    mov RampDivider,#$07
    call !TickMasterRamps
At045D:
    call !ReleaseSpecialVoices
    call !TickSequencers
    mov x,#$00
    mov VoiceBit,#$01
    mov a,EffectMask
    or a,SpecialMask
    eor a,#$FF
    and a,BaseMask
    and a,BaseUpdateMask
    mov PendingVoices,a
    mov a,!$F161
    mov $A9,a
    bra At0484
At047B:
    mov VoiceOffset,x
    call !UpdateVoice
At0480:
    inc x
    inc x
    asl VoiceBit
At0484:
    lsr PendingVoices
    bcs At047B
    bne At0480
    mov x,#$10
    mov VoiceBit,#$01
    mov a,SpecialMask
    eor a,#$FF
    and a,EffectMask
    and a,EffectUpdateMask
    mov PendingVoices,a
    mov a,!$F163
    mov $A9,a
    bra At04A9
At04A0:
    mov VoiceOffset,x
    call !UpdateVoice
At04A5:
    inc x
    inc x
    asl VoiceBit
At04A9:
    lsr PendingVoices
    bcs At04A0
    bne At04A5
    mov a,#$00
    mov y,a
    movw DirtyLevels,ya
    call !UpdateMixRamp
    call !UpdateNoiseBlocks
    ret
ReleaseSpecialVoices:
    mov a,SpecialMask
    beq At04E0
    mov a,#$78
    mov DspAddress,a
    mov a,DspData
    bne At04E0
    mov a,#$8C
    mov y,#$1E
    movw $1E,ya
    movw $20,ya
    mov a,#$02
    mov $42,a
    mov $44,a
    mov a,#$C0
    tclr1 !SpecialMask
    tset1 !KeyOffMask
    tset1 !EffectMask
At04E0:
    ret
UpdateMasterSteps:
    mov a,$4A
    beq At04ED
    dec $4A
    movw ya,$4B
    addw ya,$46
    movw $46,ya
At04ED:
    mov a,$52
    beq At04F9
    dec $52
    movw ya,$50
    addw ya,$4E
    movw $4E,ya
At04F9:
    mov a,$78
    beq At0505
    dec $78
    movw ya,$79
    addw ya,$75
    movw $75,ya
At0505:
    mov a,$77
    beq At0520
    dec $77
    mov x,#$10
At050D:
    mov a,$63+x
    clrc
    adc a,!Timer1Count+x
    mov $63+x,a
    mov a,$64+x
    adc a,!$00FF+x
    mov $64+x,a
    dec x
    dec x
    bne At050D
At0520:
    ret
