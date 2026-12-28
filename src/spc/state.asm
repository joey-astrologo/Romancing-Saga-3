.ORG $1421
NullHandler:
    ret
AddClamped:
    mov $B4,y
    clrc
    mov y,a
    bmi ClampNegativeAdjustment
    adc a,$B4
    bcc KeepAdjustedByte
    mov a,#$FF
    ret
ClampNegativeAdjustment:
    adc a,$B4
    bcs KeepAdjustedByte
    mov a,#$00
KeepAdjustedByte:
    ret
; X selects the delay byte. Keep polling while timer 1 is silent.
; Count a nonzero timer observation as one tick, even if several elapsed.
WaitEchoTicks:
    mov $D8,#$00
    mov a,(x)
    beq FinishEchoWait
    mov a,EchoElapsed
    bra CompareEchoDelay
ServiceWhileWaitingEcho:
    mov y,Timer1Count
    bne CountEchoTick
    push a
    call !PollDuringMix
    pop a
    bra ServiceWhileWaitingEcho
CountEchoTick:
    inc a
CompareEchoDelay:
    cmp a,(x)
    bcc ServiceWhileWaitingEcho
    call !DrainPendingCommands
FinishEchoWait:
    ret
PrepareEchoTransfer:
    call !ProgramEchoDelay
    mov EchoElapsed,#$00
    mov a,PreviousDelay
    beq EnableZeroDelayEcho
    ret
EnableZeroDelayEcho:
    clr1 DriverFlags.1
    jmp !EnableEchoWrites
AccumulateEchoTime:
    mov a,Timer1Count
    clrc
    adc a,EchoElapsed
    mov EchoElapsed,a
    ret
SetEchoDelay:
    mov a,RequestArg
    and a,#$0F
    cmp a,RequestedDelay
    beq EchoDelayReady
    mov EchoElapsed,#$00
    mov RequestedDelay,a
    call !ProgramEchoDelay
    mov x,#$82
    call !WaitEchoTicks
    call !EnableEchoWrites
    mov x,#$81
    call !WaitEchoTicks
    mov a,BaseMask
    bne EchoDelayReady
    mov $4F,a
EchoDelayReady:
    ret
; Disable DSP echo writes, silence both channels and save the old EDL.
; Echo area starts at page F1 minus eight pages per delay unit.
ProgramEchoDelay:
    mov DspAddress,#$6C
    mov a,DspData
    or a,#$20
    mov DspData,a
    mov a,#$00
    mov y,#$4D
    call !WriteDsp
    mov y,#$0D
    call !WriteDsp
    mov y,#$2C
    call !WriteDsp
    mov y,#$3C
    call !WriteDsp
    mov y,#$7D
    mov DspAddress,y
    mov a,DspData
    and a,#$0F
    mov PreviousDelay,a
    mov a,RequestedDelay
    call !WriteDsp
    asl a
    asl a
    asl a
    eor a,#$FF
    inc a
    clrc
    adc a,#$F1
    mov y,#$6D
    call !WriteDsp
    mov ApuControl,#$01
    mov y,Timer1Count
    mov ApuControl,#$03
    ret
EnableEchoWrites:
    mov ApuControl,#$01
    mov y,Timer1Count
    mov ApuControl,#$03
    mov DspAddress,#$6C
    mov a,DspData
    and a,#$DF
    mov DspData,a
    ret
SaveVoiceState:
    mov $BC,$BD
    mov a,#$00
    mov ScanPtr,a
    mov a,#$F2
    mov $95,a
    mov a,#$00
    mov $96,a
    mov a,#$F8
    mov $97,a
    mov y,#$00
At14FB:
    mov a,[ScanPtr]+y
    mov [$96]+y,a
    inc y
    bne At14FB
    inc $95
    inc $97
    cmp $95,#$F8
    bne At14FB
    decw $96
    mov y,#$80
At150F:
    mov a,!$FFFF+y
    mov [$96]+y,a
    dbnz y,At150F
    inc $97
    mov y,#$90
At151A:
    mov a,!$00FF+y
    mov [$96]+y,a
    dbnz y,At151A
    ret
RestoreVoiceState:
    mov $BC,#$FF
    mov a,#$00
    mov ScanPtr,a
    mov a,#$F2
    mov $95,a
    mov a,#$00
    mov $96,a
    mov a,#$F8
    mov $97,a
    mov y,#$00
At1537:
    mov a,[$96]+y
    mov [ScanPtr]+y,a
    inc y
    bne At1537
    inc $95
    inc $97
    cmp $95,#$F8
    bne At1537
    decw $96
    mov y,#$80
At154B:
    mov a,[$96]+y
    mov !$FFFF+y,a
    dbnz y,At154B
    inc $97
    mov y,#$90
At1556:
    mov a,[$96]+y
    mov !$00FF+y,a
    dbnz y,At1556
    ret
SendExtendedStatus:
    mov a,#$9C
    mov $A1,a
    mov a,#$BF
    mov $A5,#$00
    clrc
    mov VoiceBit,#$09
    bbs DriverFlags.4,At1570
    bra At1576
At1570:
    adc a,#$08
    set1 VoiceBit.6
    set1 $A5.7
At1576:
    mov $A2,a
    adc a,#$08
    mov PendingVoices,a
    mov x,$A2
At157E:
    mov y,VoiceBit
    mov DspAddress,y
    mov y,DspData
    mov $A3,y
    mov a,(x)+
    asl a
    mul ya
    mov a,y
    and a,#$70
    mov $A0,a
    mov y,$A3
    mov a,(x)+
    asl a
    mul ya
    mov a,y
    mov $A2,x
    mov x,$A1
    xcn a
    and a,#$07
    or a,$A0
    or a,$A5
    mov (x)+,a
    mov $A1,x
    clrc
    adc VoiceBit,#$10
    mov x,$A2
    cmp x,PendingVoices
    bne At157E
    movw ya,WorkIndex
    movw HostToken,ya
    movw ya,$9E
    movw HostArg2,ya
    not1 $0089.4
    ret
TickMasterRamps:
    mov a,!$F164
    beq At15EE
    dec a
    mov !$F164,a
    mov x,a
    mov a,!$F160
    clrc
    adc a,!$F168
    mov !$F160,a
    mov a,!$F161
    adc a,!$F169
    cmp a,!$F161
    mov !$F161,a
    beq At15DD
    or DirtyLevels,BaseMask
At15DD:
    mov y,a
    bne At15EE
    mov a,x
    bne At15EE
    movw ya,$BC
    push a
    push y
    call !ReleaseBaseVoices
    pop y
    pop a
    movw $BC,ya
At15EE:
    mov a,!$F166
    beq At1625
    dec a
    mov !$F166,a
    mov x,a
    mov a,!$F162
    clrc
    adc a,!$F16A
    mov !$F162,a
    mov a,!$F163
    adc a,!$F16B
    cmp a,!$F163
    mov !$F163,a
    beq At1613
    or DirtyLevels,EffectMask
At1613:
    mov y,a
    bne At1625
    mov a,x
    bne At1625
    call !StopEffectsSixSeven
    call !StopEffectsFourFive
    call !StopEffectsTwoThree
    call !StopEffectsZeroOne
At1625:
    mov a,$AE
    beq At1631
    dec $AE
    movw ya,$AC
    addw ya,$AA
    movw $AA,ya
At1631:
    mov a,$B3
    beq At1644
    dec $B3
    movw ya,$B1
    addw ya,$AF
    cmp y,$B0
    movw $AF,ya
    beq At1644
    or $D2,BaseMask
At1644:
    ret
