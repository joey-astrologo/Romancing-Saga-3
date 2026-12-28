.ORG $1B64
SelectInstrument:
    mov !$F201+x,a
    asl a
    mov y,a
    mov a,!$2100+y
    mov !$F380+x,a
    mov a,!$2101+y
    mov !$F381+x,a
    mov a,!$2180+y
    mov !$F500+x,a
    mov a,!$2181+y
    mov !$F501+x,a
    ret
WriteVoiceSampleNumber:
    mov a,!$F201+x
    mov y,a
    mov a,x
    xcn a
    lsr a
    or a,#$04
    mov DspAddress,a
    mov DspData,y
    bra CheckEnvelopeBank
SetAttack:
    and a,#$0F
    mov VoiceByte,a
    mov a,!$F500+x
    and a,#$70
    or a,VoiceByte
    or a,#$80
    mov !$F500+x,a
CheckEnvelopeBank:
    cmp x,#$10
    bcs At1BAC
    mov a,EffectMask
    and a,VoiceBit
    beq At1BAC
    ret
At1BAC:
    mov a,x
    xcn a
    lsr a
    or a,#$05
    mov y,a
    mov a,!$F500+x
    call !WriteDsp
    inc y
    mov a,!$F501+x
    jmp !WriteDsp
SetDecay:
    and a,#$07
    xcn a
    mov VoiceByte,a
    mov a,!$F500+x
    and a,#$0F
    or a,VoiceByte
    or a,#$80
    mov !$F500+x,a
    bra CheckEnvelopeBank
SetSustainLevel:
    and a,#$07
    xcn a
    asl a
    mov VoiceByte,a
    mov a,!$F501+x
    and a,#$1F
    or a,VoiceByte
    mov !$F501+x,a
    bra CheckEnvelopeBank
SetSustainRate:
    and a,#$1F
    mov VoiceByte,a
    mov a,!$F501+x
    and a,#$E0
    or a,VoiceByte
    mov !$F501+x,a
    bra CheckEnvelopeBank
ReloadEnvelope:
    mov a,!$F201+x
    asl a
    mov y,a
    mov a,!$2180+y
    mov !$F500+x,a
    mov a,!$2181+y
    mov !$F501+x,a
    bra CheckEnvelopeBank
DriverOp28:
    mov a,VoiceBit
    cmp x,#$10
    bcs At1C14
    tset1 !$005C
    tclr1 !$005E
    ret
At1C14:
    tset1 !$005D
    tclr1 !$005F
    ret
ScanOp18:
    mov a,VoiceBit
    cmp x,#$10
    bcs At1C28
    tclr1 !$005C
    tclr1 !$0060
    ret
At1C28:
    tclr1 !$005D
    tclr1 !$0061
    ret
DriverOp2A:
    mov a,VoiceBit
    cmp x,#$10
    bcs At1C39
    tset1 !$0060
    ret
At1C39:
    tset1 !$0061
    ret
RedirectVoice:
    mov y,#$00
    bra At1C43
RedirectAlternate:
    mov y,#$02
At1C43:
    call !ReadTransferEntryWord
    mov VoiceCursor+x,a
    mov VoiceCursorHi+x,y
    mov a,y
    bne KeepVoiceActive
    jmp !EndVoice
KeepVoiceActive:
    ret
; A selects a four-byte row at 3100 and Y selects its word offset.
; Return the little-endian pair in YA through the pointer at 96.
ReadTransferEntryWord:
    mov $97,#$00
    asl a
    rol $97
    asl a
    rol $97
    mov $96,a
    mov a,y
    mov y,#$31
    addw ya,$96
    movw $96,ya
    mov y,#$00
    mov a,[$96]+y
    push a
    inc y
    mov a,[$96]+y
    mov y,a
    pop a
    ret
ScanOp25:
    mov a,[ScanPtr]+y
    bra At1C76
ScanOp26:
    mov a,[ScanPtr]+y
    mov y,#$02
At1C76:
    call !ReadTransferEntryWord
    movw ScanPtr,ya
    mov a,y
    bne At1C82
    pop a
    pop a
    mov a,#$EB
At1C82:
    ret
At1C83:
    mov y,a
    call !FetchVoiceByte
    mov a,y
    mov y,VoiceByte
    addw ya,$00
    mov VoiceCursor+x,a
    mov VoiceCursorHi+x,y
    ret
At1C91:
    mov a,[ScanPtr]+y
    push a
    inc y
    mov a,[ScanPtr]+y
    mov y,a
    pop a
    addw ya,$00
    movw ScanPtr,ya
    ret
DriverOp39:
    mov $9E,a
    call !FetchVoiceByte
    mov WorkIndex,a
    call !FetchVoiceByte
    mov $9D,a
    mov y,RepeatIndex+x
    mov a,!$F520+y
    cbne $9E,At1CCD
    mov a,!$F540+y
    dec a
    bne At1CC5
    mov a,x
    asl a
    dec a
    dec RepeatIndex+x
    cbne RepeatIndex+x,At1CC5
    clrc
    adc a,#$04
    mov RepeatIndex+x,a
At1CC5:
    movw ya,WorkIndex
    addw ya,$00
    mov VoiceCursor+x,a
    mov VoiceCursorHi+x,y
At1CCD:
    ret
ScanOp31:
    mov y,$BB
    mov a,!$F520+y
    mov y,#$00
    cmp a,[ScanPtr]+y
    bne At1CF2
    mov y,$BB
    mov a,!$F540+y
    dec a
    bne At1CED
    mov a,x
    asl a
    dec a
    dec $BB
    cbne $BB,At1CED
    clrc
    adc $BB,#$04
At1CED:
    mov y,#$01
    jmp !At1C91
At1CF2:
    incw ScanPtr
    incw ScanPtr
    incw ScanPtr
    ret
PushRepeat:
    mov a,x
    asl a
    clrc
    adc a,#$04
    inc RepeatIndex+x
    cbne RepeatIndex+x,At1D08
    setc
    sbc a,#$04
    mov RepeatIndex+x,a
At1D08:
    mov y,RepeatIndex+x
    mov a,VoiceByte
    beq At1D0F
    inc a
At1D0F:
    mov !$F540+y,a
    cmp x,#$10
    bcs At1D1B
    mov a,#$01
    mov !$F520+y,a
At1D1B:
    mov a,y
    asl a
    mov y,a
    mov a,VoiceCursor+x
    mov !$F580+y,a
    mov a,VoiceCursorHi+x
    mov !$F581+y,a
    ret
NextRepeat:
    mov y,RepeatIndex+x
    cmp x,#$10
    bcs At1D36
    mov a,!$F520+y
    inc a
    mov !$F520+y,a
At1D36:
    mov a,!$F540+y
    beq At1D50
    dec a
    bne At1D4D
    mov a,x
    asl a
    dec a
    dec RepeatIndex+x
    cbne RepeatIndex+x,At1D5D
    clrc
    adc a,#$04
    mov RepeatIndex+x,a
    bra At1D5D
At1D4D:
    mov !$F540+y,a
At1D50:
    mov a,y
    asl a
    mov y,a
    mov a,!$F580+y
    mov VoiceCursor+x,a
    mov a,!$F581+y
    mov VoiceCursorHi+x,a
At1D5D:
    ret
ScanOp1F:
    mov y,$BB
    mov a,!$F540+y
    beq At1D76
    dec a
    bne At1D76
    mov a,x
    asl a
    dec a
    dec $BB
    cbne $BB,At1D83
    clrc
    adc $BB,#$04
    bra At1D83
At1D76:
    mov a,y
    asl a
    mov y,a
    mov a,!$F580+y
    mov ScanPtr,a
    mov a,!$F581+y
    mov $95,a
At1D83:
    ret
SetVoiceTicks:
    mov VoiceTicks+x,a
    ret
DriverOp1F:
    mov !$F3A0+x,a
    ret
DriverOp3D:
    and a,#$0F
    mov $7B,a
    ret
DriverOp3E:
    and a,#$0F
    mov VoiceByte,a
    cmp a,$D4
    bcc At1D9A
    mov $D4,a
At1D9A:
    mov a,$D3
    cmp a,VoiceByte
    bcs At1DAD
    inc VoiceCursor+x
    bne At1DA6
    inc VoiceCursorHi+x
At1DA6:
    inc VoiceCursor+x
    bne At1DAC
    inc VoiceCursorHi+x
At1DAC:
    ret
At1DAD:
    call !FetchVoiceByte
    jmp !At1C83
ScanOp36:
    mov a,[ScanPtr]+y
    mov VoiceByte,a
    mov a,$D3
    cmp a,VoiceByte
    bcs At1DC4
    incw ScanPtr
    incw ScanPtr
    incw ScanPtr
    ret
At1DC4:
    inc y
    jmp !At1C91

; Save X and the voice bit. Push the continuation at 1DE3 before jumping by voice pair.
DispatchVoiceRoute:
    bbs MixerFlags.2,At1E09
    mov RequestArg,a
    mov a,!$F281+x
    mov RequestWord,a
    push x
    mov a,VoiceBit
    push a
    mov a,x
    and a,#$0E
    mov x,a
    mov a,#$1D
    push a
    mov a,#$E3
    push a
    jmp [!RouteOps+x]
FinishVoiceRoute:
    pop a
    mov VoiceBit,a
    pop a
    mov x,a
    clrc
    adc a,#$10
    and a,#$1C
    mov y,a
    mov a,!$F2A1+x
    mov !$F2A1+y,a
    mov !$F2A3+y,a
    mov a,!$F2A0+x
    mov !$F2A0+y,a
    mov !$F2A2+y,a
    mov a,!$F2C1+x
    mov !$F2C1+y,a
    mov !$F2C3+y,a
At1E09:
    ret
.ORG $1E1A
EndVoice:
    pop a
    pop a
; Direct callers arrive here with the normal return intact. EndVoice
; also discards the inner sequencer return before joining this tail.
RetireVoice:
    set1 DriverFlags.3
    mov a,VoiceBit
    cmp x,#$10
    bcs ClearEffectSlot
    tclr1 !BaseMask
    bra DropVoiceDspFlags
ClearEffectSlot:
    tclr1 !EffectMask
    tclr1 !$005E
DropVoiceDspFlags:
    call !DisableNoise
    call !DisablePitchMod
    jmp !DisableVoiceEcho
.ORG $1EE8
SetSpecialVoices:
    mov a,#$30
    mov y,#$64
    call !WriteDsp
    mov y,#$74
    call !WriteDsp
    mov a,!$2160
    mov !$F380+x,a
    mov a,!$2161
    mov !$F381+x,a
    mov a,#$00
    mov !$F3A0+x,a
    mov a,!$F1F1
    setc
    sbc a,#$0A
    call !ComputePitch
    mov a,$B4
    mov y,#$62
    call !WriteDsp
    mov y,#$72
    call !WriteDsp
    mov a,$B5
    mov y,#$63
    call !WriteDsp
    mov y,#$73
    call !WriteDsp
    mov a,!$21E0
    mov y,#$65
    call !WriteDsp
    mov y,#$75
    call !WriteDsp
    mov a,!$21E1
    mov y,#$66
    call !WriteDsp
    mov y,#$76
    call !WriteDsp
    mov a,!$F1F3
    mov y,!$F1F4
    movw WorkIndex,ya
    mul ya
    mov a,y
    lsr a
    mov y,#$61
    call !WriteDsp
    mov y,#$71
    call !WriteDsp
    mov a,$9D
    eor a,#$FF
    mov y,WorkIndex
    mul ya
    mov a,y
    lsr a
    mov y,#$60
    call !WriteDsp
    mov y,#$70
    call !WriteDsp
    mov a,#$C0
    tclr1 !$008A
    tclr1 !$008B
    tclr1 !$008C
    mov a,!$F1F5
    tset1 !$0055
    tset1 !$008A
    mov a,#$C0
    tset1 !SpecialMask
    tclr1 !EffectMask
    mov y,#$4C
    call !WriteDsp
    pop a
    pop a
    set1 DriverFlags.3
    ret
SetRoutingFlag:
    mov a,RequestArg
    bne Overlap1F94+1
    clr1 MixerFlags.2
Overlap1F94:
    mov y,!$8842    ; Branch to +1 executes set1 MixerFlags.2
    ret
UpdateMixRamp:
    bbs MixerFlags.0,At1FEF
    bbc MixerFlags.1,At1FEF
    movw ya,$E2
    addw ya,$E4
    cmp y,$E3
    movw $E2,ya
    beq At1FE0
    mov a,y
    mov WorkIndex,a
    mov y,#$40
    mul ya
    mov a,y
    asl a
    mov $9D,a
    clrc
    adc a,#$20
    mov $DF,a
    mov a,#$60
    setc
    sbc a,$9D
    eor a,#$FF
    inc a
    mov $DE,a
    mov a,$4F
    mov $9D,a
    lsr $9D
    asl a
    mov y,WorkIndex
    mul ya
    mov a,y
    mov $9E,a
    clrc
    adc a,$9D
    mov $E0,a
    mov a,$4F
    clrc
    adc a,$9D
    setc
    sbc a,$9E
    eor a,#$FF
    inc a
    mov $E1,a
At1FE0:
    dec $E6
    bne At1FEF
    mov $E6,#$A0
    eor $E4,#$FF
    eor $E5,#$FF
    incw $E4
At1FEF:
    ret
