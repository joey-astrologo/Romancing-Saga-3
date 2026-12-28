.ORG $1827
SetTickRate:
    mov $47,a
    mov a,#$00
    mov $46,a
At182D:
    mov $4A,a
    ret
RampTickRate:
    mov $4A,a
    mov RequestArg,a
    call !FetchVoiceByte
    mov y,RequestArg
    beq SetTickRate
    setc
    sbc a,$47
    beq At182D
    call !DivideRampStep
    mov x,VoiceOffset
    movw $4B,ya
    ret
SetVoiceScale:
    asl a
    mov !$F220+x,a
    or DirtyLevels,VoiceBit
    ret
SetVoiceLevel:
    and a,#$7F
    mov !$F241+x,a
    mov a,#$00
    mov !$F240+x,a
    or DirtyLevels,VoiceBit
At185D:
    mov !$F2C0+x,a
    ret
RampVoiceLevel:
    mov !$F2C0+x,a
    mov RequestArg,a
    call !FetchVoiceByte
    and a,#$7F
    mov y,RequestArg
    beq SetVoiceLevel
    setc
    sbc a,!$F241+x
    beq At185D
    call !DivideRampStep
    mov x,VoiceOffset
    mov !$F260+x,a
    mov a,y
    mov !$F261+x,a
    ret
SetSecondaryLevel:
    and a,#$7F
    mov $4F,a
    mov a,#$00
    mov $4E,a
    mov $52,a
    ret
SkipAdditionalByte:
    jmp !FetchVoiceByte
SetVoicePan:
    asl a
    mov !$F281+x,a
    mov a,#$00
    mov !$F280+x,a
    or DirtyLevels,VoiceBit
At189C:
    mov !$F2C1+x,a
    ret
RampVoicePan:
    mov !$F2C1+x,a
    mov RequestArg,a
    call !FetchVoiceByte
    mov y,RequestArg
    beq SetVoicePan
    asl a
    setc
    sbc a,!$F281+x
    beq At189C
    call !DivideRampStep
    mov x,VoiceOffset
    mov !$F2A0+x,a
    mov a,y
    mov !$F2A1+x,a
    ret
DriverOp0C:
    inc a
    mov !$F360+x,a
    call !FetchVoiceByte
    mov !$0150+x,a
    ret
AddVoiceTranspose:
    clrc
    adc a,!$F361+x
SetVoiceTranspose:
    mov !$F361+x,a
    ret
DriverOp3B:
    bbs DriverFlags.7,Overlap18D8+1
    mov a,#$30
Overlap18D8:
    mov y,!$00E8    ; Branch to +1 executes mov a,#$00
    mov $78,a
    mov RequestArg,a
    mov a,VoiceByte
    mov y,$78
    beq At18F8
    eor a,#$80
    not1 $0076.7
    setc
    sbc a,$76
    not1 $0076.7
    call !DivideRampStep
    mov x,VoiceOffset
    movw $79,ya
    ret
At18F8:
    mov $76,a
    ret
DriverOp3C:
    bbs DriverFlags.7,Overlap1900+1
    mov a,#$30
Overlap1900:
    mov y,!$00E8    ; Branch to +1 executes mov a,#$00
    mov $77,a
    mov RequestArg,a
    mov a,VoiceByte
    and a,#$03
    inc a
    asl a
    asl a
    asl a
    mov y,a
    mov x,#$10
    mov a,$77
    beq At193D
At1916:
    mov a,#$00
    mov $63+x,a
    mov a,$64+x
    eor a,#$80
    mov WorkIndex,a
    mov a,!$1E5D+y
    eor a,#$80
    setc
    sbc a,WorkIndex
    push y
    push x
    call !DivideRampStep
    pop x
    mov !Timer1Count+x,a
    mov a,y
    mov !$00FF+x,a
    pop y
    dec y
    dec x
    dec x
    bne At1916
    bra At1947
At193D:
    mov a,!$1E5D+y
    mov $64+x,a
    dec y
    dec x
    dec x
    bne At193D
At1947:
    mov x,VoiceOffset
    ret
DriverOp0D:
    cmp x,#$10
    bcc At1956
    mov y,#$00
    mov x,#$0C
    div ya,x
    mov x,VoiceOffset
    mov a,y
At1956:
    mov !$0110+x,a
    call !FetchVoiceByte
    mov !$F2E0+x,a
    call !FetchVoiceByte
    mov !$0151+x,a
    and a,#$3F
    setc
    rol a
    cmp VoiceByte,#$C0
    bcs At1975
    cmp VoiceByte,#$80
    bcc At1975
    eor a,#$FF
At1975:
    mov !$F400+x,a
    cmp x,#$10
    bcs Overlap197E+1
    mov a,BaseUpdateMask
Overlap197E:
    mov y,!$25E4    ; Branch to +1 executes mov a,EffectUpdateMask
    and a,VoiceBit
    beq ApplyVoiceLevelCurve
    mov a,!$F4E0+x
    mov $B4,a
    mov a,!$F4E1+x
    mov $B5,a
ApplyVoiceLevelCurve:
    cmp x,#$10
    bcs ReadEffectLevelIndex
    mov y,#$00
    bra LookupVoiceLevel
ReadEffectLevelIndex:
    mov a,!$0110+x
    mov y,a
LookupVoiceLevel:
    mov a,!LevelCurve+y
    mov y,a
    bne ScaleByCurve
    movw ya,$B4
    bra At19B6
ScaleByCurve:
    mov $9E,y
    mov a,$B5
    mul ya
    movw WorkIndex,ya
    mov a,$B4
    mov y,$9E
    mul ya
    mov a,y
    mov y,#$00
    addw ya,WorkIndex
At19B6:
    mov !$F300+x,a
    mov a,y
    mov !$F301+x,a
    mov a,!$F221+x
    and a,#$70
    mov VoiceByte,a
    cmp x,#$10
    bcc At19CC
    mov a,#$00
    bra At19CF
At19CC:
    mov a,!$0110+x
At19CF:
    mov !$0111+x,a
    beq At19D6
    mov a,#$07
At19D6:
    or a,VoiceByte
    mov !$F221+x,a
    mov a,#$01
    mov !$F2E1+x,a
    ret
DriverOp0E:
    mov !$0151+x,a
    mov !$F4C0+x,a
    mov !$F4C1+x,a
    ret
DriverOp0F:
    mov !$0130+x,a
    call !FetchVoiceByte
    mov !$F320+x,a
    call !FetchVoiceByte
    mov !$0170+x,a
    and a,#$3F
    setc
    rol a
    cmp VoiceByte,#$C0
    bcs At1A0A
    cmp VoiceByte,#$80
    bcc At1A0A
    eor a,#$FF
At1A0A:
    mov !$F440+x,a
ResetVoiceModulationFlags:
    mov a,#$01
    mov !$F321+x,a
    mov a,!$F221+x
    and a,#$07
    mov VoiceByte,a
    mov a,!$0130+x
    mov !$0131+x,a
    beq MergeVoiceModeBits
    mov a,#$70
MergeVoiceModeBits:
    or a,VoiceByte
    mov !$F221+x,a
    ret
DriverOp10:
    mov !$0170+x,a
    mov !$F460+x,a
    ret
DriverOp11:
    clrc
    inc a
    beq At1A3C
    and a,#$FE
    bne At1A3D
    mov a,#$02
    bra At1A3D
At1A3C:
    setc
At1A3D:
    mov !$F340+x,a
    ror a
    mov !$F341+x,a
    mov y,a
    call !FetchVoiceByte
    asl a
    mov a,VoiceByte
    and a,#$7F
    bcc At1A51
    eor a,#$7F
At1A51:
    mov WorkIndex,a
    mov a,y
    bpl At1A5B
    mov $9D,#$00
    bra At1A6E
At1A5B:
    mov x,a
    mov y,#$00
    mov a,WorkIndex
    div ya,x
    mov $9D,a
    mov a,#$00
    div ya,x
    mov WorkIndex,a
    movw ya,WorkIndex
    bne At1A6E
    inc WorkIndex
At1A6E:
    bcc At1A78
    eor WorkIndex,#$FF
    eor $9D,#$FF
    incw WorkIndex
At1A78:
    mov x,VoiceOffset
    mov a,WorkIndex
    mov !$F3E0+x,a
    mov a,$9D
    mov !$F3E1+x,a
    mov a,VoiceByte
DriverOp12:
    mov !$0171+x,a
    mov a,#$00
    mov !$F480+x,a
    mov !$F481+x,a
    ret
RaiseOctave:
    mov a,!$F200+x
    clrc
    adc a,#$0C
    mov !$F200+x,a
    ret
LowerOctave:
    mov a,!$F200+x
    setc
    sbc a,#$0C
    mov !$F200+x,a
    ret
SetVoiceOctave:
    mov y,#$0C
    mul ya
    mov !$F200+x,a
    ret
EnableVoiceEcho:
    cmp x,#$10
    bcs At1AB6
    or BaseEcho,VoiceBit
    bra At1AB9
At1AB6:
    or EffectEcho,VoiceBit
At1AB9:
    movw ya,BaseEcho
    call !MergeVoiceMasks
    mov EchoMask,a
    ret
DisableVoiceEcho:
    mov a,VoiceBit
    cmp x,#$10
    bcs At1ACC
    tclr1 !$0054
    bra At1AB9
At1ACC:
    tclr1 !$0055
    bra At1AB9
EnableNoise:
    cmp x,#$10
    bcs At1ADA
    or BaseNoise,VoiceBit
    bra At1ADD
At1ADA:
    or EffectNoise,VoiceBit
At1ADD:
    mov a,DspFlags
    and a,#$E0
    push a
    mov a,EffectMask
    and a,EffectNoise
    pop a
    bne At1AED
    or a,$62
    bra At1AEF
At1AED:
    or a,$63
At1AEF:
    mov DspFlags,a
    movw ya,BaseNoise
    call !MergeVoiceMasks
    mov NoiseMask,a
    ret
DisableNoise:
    mov a,VoiceBit
    cmp x,#$10
    bcs At1B04
    tclr1 !$0056
    bra At1ADD
At1B04:
    tclr1 !$0057
    bra At1ADD
SetNoiseClock:
    and a,#$1F
    cmp x,#$10
    bcs At1B1C
    cmp a,VoiceByte
    beq At1B18
    clrc
    adc a,$62
    and a,#$1F
At1B18:
    mov $62,a
    bra At1ADD
At1B1C:
    cmp a,VoiceByte
    beq At1B25
    clrc
    adc a,$63
    and a,#$1F
At1B25:
    mov $63,a
    bra At1ADD
EnablePitchMod:
    cmp x,#$10
    bcs At1B32
    or BasePitchMod,VoiceBit
    bra At1B42
At1B32:
    mov a,VoiceBit
    and a,#$55
    bne At1B42
    mov a,VoiceBit
    lsr a
    and a,EffectMask
    beq At1B42
    or EffectPitchMod,VoiceBit
At1B42:
    movw ya,BasePitchMod
    call !MergeVoiceMasks
    mov PitchModMask,a
    ret
DisablePitchMod:
    mov a,VoiceBit
    cmp x,#$10
    bcs At1B55
    tclr1 !$0058
    bra At1B42
At1B55:
    tclr1 !$0059
    bra At1B42
DriverOp3F:
    or $7C,VoiceBit
    ret
DriverOp40:
    mov a,VoiceBit
    tclr1 !$007C
    ret
