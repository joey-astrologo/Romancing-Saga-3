.ORG $0EDB

; High-bit requests use the low five bits after rejecting 90..EF.
DispatchControl:
    cmp x,#$F0
    bcs At0EE3
    cmp x,#$90
    bcs At0EF0
At0EE3:
    mov a,x
    and a,#$1F
    asl a
    mov y,a
    mov a,!$17C2+y
    push a
    mov a,!ControlOps+y
    push a
At0EF0:
    ret
RampBothGroups:
    call !RampBase
    jmp !RampEffects
RampBase:
    mov a,EffectMask
    eor a,#$FF
    and a,BaseMask
    tset1 !$00D1
    mov x,#$00
    jmp !At0F0A
RampEffects:
    or DirtyLevels,EffectMask
    mov x,#$02
At0F0A:
    mov y,RequestWord
    mov a,RequestArg
    mov !$F164+x,a
    bne At0F21
    mov !$F160+x,a
    mov !$F168+x,a
    mov !$F169+x,a
    mov a,y
    mov !$F161+x,a
    ret
At0F21:
    mov a,y
    setc
    sbc a,!$F161+x
    push x
    call !DivideRampStep
    pop x
    mov !$F168+x,a
    mov a,y
    mov !$F169+x,a
    mov a,#$00
    mov !$F160+x,a
    ret
DivideRampStep:
    push psw
    bcs At0F3E
    eor a,#$FF
    inc a
At0F3E:
    mov x,RequestArg
    mov y,#$00
    div ya,x
    mov $B5,a
    mov a,#$00
    div ya,x
    mov $B4,a
    pop psw
    bcs At0F55
    eor $B4,#$FF
    eor $B5,#$FF
    incw $B4
At0F55:
    movw ya,$B4
    ret
SetBothRamps:
    call !SetPitchRamp
Control06:
    mov y,RequestWord
    mov a,RequestArg
At0F5F:
    mov $AE,a
    bne At0F6C
    mov $AB,y
    mov $AA,a
    mov $AD,a
    mov $AC,a
    ret
At0F6C:
    mov VoiceByte,$AB
    eor VoiceByte,#$80
    mov a,y
    eor a,#$80
    setc
    sbc a,VoiceByte
    beq At0F5F
    call !DivideRampStep
    movw $AC,ya
    mov $AA,#$00
    ret
SetPitchRamp:
    mov y,RequestWord
    mov a,RequestArg
At0F87:
    mov $B3,a
    bne At0F95
    mov $B0,y
    mov $AF,a
    mov $B2,a
    mov $B1,a
    bra At0FAB
At0F95:
    mov VoiceByte,$B0
    eor VoiceByte,#$80
    mov a,y
    eor a,#$80
    setc
    sbc a,VoiceByte
    beq At0F87
    call !DivideRampStep
    movw $B1,ya
    mov $AF,#$00
At0FAB:
    mov a,EffectMask
    eor a,#$FF
    and a,BaseMask
    tset1 !$00D2
    ret
Control13:
    mov a,RequestArg
    bne At0FBD
    clr1 MixerFlags.0
    bra At0FC5
At0FBD:
    set1 MixerFlags.0
    mov a,#$40
    mov $DE,a
    mov $DF,a
At0FC5:
    mov DirtyLevels,#$FF
    ret
Control10:
    call !ReleaseBaseVoices
    call !StopEffectsSixSeven
    call !StopEffectsFourFive
    call !StopEffectsTwoThree
    jmp !StopEffectsZeroOne
ReleaseBaseVoices:
    mov a,EffectMask
    eor a,#$FF
    tset1 !KeyOffMask
    tclr1 !KeyOnMask
    tclr1 !$008A
    tclr1 !$008C
    tclr1 !$008B
    mov a,#$00
    mov BaseMask,a
    mov BaseEcho,a
    mov BasePitchMod,a
    mov BaseNoise,a
    dec a
    mov $BC,a
    mov $BD,a
    ret
StopSelectedEffects:
    bbc RequestArg.4,TestEffectsSixSeven
    call !KeyOffSpecialPair
TestEffectsSixSeven:
    bbc RequestArg.0,TestEffectsFourFive
    call !StopEffectsSixSeven
TestEffectsFourFive:
    bbc RequestArg.1,TestEffectsTwoThree
    call !StopEffectsFourFive
TestEffectsTwoThree:
    bbc RequestArg.2,TestEffectsZeroOne
    call !StopEffectsTwoThree
TestEffectsZeroOne:
    bbc RequestArg.3,DoneStoppingEffects
    jmp !StopEffectsZeroOne
DoneStoppingEffects:
    ret
KeyOffSpecialPair:
    mov a,#$C0
    and a,SpecialMask
    tset1 !KeyOffMask
    ret
StopEffectsSixSeven:
    mov a,EffectMask
    and a,#$C0
    bne ReleaseEffectMask
    ret
StopEffectsFourFive:
    mov a,EffectMask
    and a,#$30
    bne ReleaseEffectMask
    ret
StopEffectsTwoThree:
    mov a,EffectMask
    and a,#$0C
    bne ReleaseEffectMask
    ret
StopEffectsZeroOne:
    mov a,EffectMask
    and a,#$03
    bne ReleaseEffectMask
    ret
ReleaseEffectMask:
    tset1 !KeyOffMask
    tclr1 !KeyOnMask
    tclr1 !EffectUpdateMask
    tclr1 !$00D1
    tclr1 !$00D2
    mov $A5,a
    mov x,#$1E
    bra At1061
At1053:
    mov a,#$8C
    mov VoiceCursor+x,a
    mov a,#$1E
    mov VoiceCursorHi+x,a
    mov a,#$02
    mov VoiceTicks+x,a
At105F:
    dec x
    dec x
At1061:
    asl $A5
    bcs At1053
    bne At105F
    ret
Control0F:
    bbs MixerFlags.0,At1076
    bbs RequestArg.0,At1077
    mov a,#$40
    mov $DE,a
    mov $DF,a
    clr1 MixerFlags.1
At1076:
    ret
At1077:
    mov a,#$50
    mov $E6,a
    mov y,#$00
    mov a,#$7F
    mov x,#$A0
    div ya,x
    mov $E5,a
    mov a,#$00
    div ya,x
    mov $E4,a
    mov y,#$40
    mov a,#$00
    movw $E2,ya
    set1 MixerFlags.1
    jmp !UpdateMixRamp
ReplaceMuteMask:
    mov MuteMask,RequestArg
    mov DirtyLevels,#$FF
    ret
ClearMuteBits:
    mov a,RequestArg
    tclr1 !$00A8
    tset1 !$00D1
    ret
SetMuteBits:
    mov a,RequestArg
    tset1 !$00A8
    tset1 !$00D1
    ret
Control15:
    mov a,RequestArg
    beq At10E6
    mov y,#$05
At10B3:
    mov DspAddress,y
    mov a,DspData
    and a,#$7F
    mov DspData,a
    mov a,y
    clrc
    adc a,#$10
    mov y,a
    bpl At10B3
    mov x,#$00
    mov y,#$00
At10C6:
    mov DspAddress,y
    mov DspData,x
    inc y
    mov DspAddress,y
    mov DspData,x
    mov a,y
    clrc
    adc a,#$0F
    mov y,a
    bpl At10C6
    set1 MixerFlags.4
    mov a,#$00
    mov DirtyLevels,a
    mov KeyOnMask,a
    mov y,#$10
At10E0:
    mov !RampDivider+y,a
    dbnz y,At10E0
    ret
At10E6:
    mov y,#$05
At10E8:
    mov DspAddress,y
    mov a,DspData
    or a,#$80
    mov DspData,a
    mov a,y
    clrc
    adc a,#$10
    mov y,a
    bpl At10E8
    clr1 MixerFlags.4
    mov DirtyLevels,#$FF
    ret
