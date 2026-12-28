.ORG $0521

; Dispatch control bytes before continuing the active voice. 14 duration slots per octave group.
ReadVoiceEvent:
    call !FetchVoiceByte
    cmp a,#$C4
    bcc At052D
    call !DispatchVoiceOp
    bra ReadVoiceEvent
At052D:
    mov y,VoiceTicks+x
    bne At053B
    mov x,#$0E
    div ya,x
    mov x,VoiceOffset
    mov a,!Durations+y
    mov VoiceTicks+x,a
At053B:
    mov a,VoiceByte
    cmp a,#$A8
    bcc At0549
    cmp a,#$B6
    bcc At0546
    ret
At0546:
    jmp !At05F3
At0549:
    mov y,#$00
    mov x,#$0E
    div ya,x
    mov VoiceByte,a
    mov x,VoiceOffset
    cmp x,#$10
    bcs At0561
    mov a,VoiceBit
    and a,$7C
    beq At0561
    call !ApplyVoiceTriple
    bra At0567
At0561:
    mov a,!$F200+x
    clrc
    adc a,VoiceByte
At0567:
    clrc
    adc a,!$F361+x
    setc
    sbc a,#$0A
    mov !$F3A1+x,a
    call !ComputePitch
    mov a,$B4
    mov !$F4E0+x,a
    mov a,$B5
    mov !$F4E1+x,a
    cmp x,#$10
    bcs At0587
    or BaseUpdateMask,VoiceBit
    bra At058A
At0587:
    or EffectUpdateMask,VoiceBit
At058A:
    mov a,!$0151+x
    beq At0594
    call !ApplyVoiceLevelCurve
    mov a,#$00
At0594:
    mov !$F4C0+x,a
    mov !$F4C1+x,a
    mov !$F420+x,a
    mov a,!$0170+x
    beq At05A7
    call !ResetVoiceModulationFlags
    mov a,#$00
At05A7:
    mov !$F460+x,a
    mov !$F3C0+x,a
    mov !$F3C1+x,a
    mov !$F4A0+x,a
    cmp x,#$10
    bcs At05D4
    mov a,EffectMask
    or a,SpecialMask
    and a,VoiceBit
    bne At05F3
    mov a,VoiceBit
    and a,$60
    bne At05E7
    mov a,VoiceBit
    and a,$5C
    beq At05E7
    and a,$5E
    bne At05EA
    or $5E,VoiceBit
    bra At05E7
At05D4:
    mov a,VoiceBit
    and a,$61
    bne At05E7
    mov a,VoiceBit
    and a,$5D
    beq At05E7
    and a,$5F
    bne At05EA
    or $5F,VoiceBit
At05E7:
    or KeyOnMask,VoiceBit
At05EA:
    or DirtyLevels,VoiceBit
    or $D2,VoiceBit
    call !WriteVoiceSampleNumber
At05F3:
    call !ScanVoiceStream
    mov y,a
    mov a,VoiceBit
    cmp x,#$10
    bcs At061E
    cmp y,#$B6
    bcs At060A
    cmp y,#$A8
    bcc At0610
    tset1 !$005A
    bra At063D
At060A:
    tclr1 !$005C
    tclr1 !$0060
At0610:
    tclr1 !$005A
    mov a,$5C
    or a,$60
    and a,VoiceBit
    tset1 !$005A
    bra At063D
At061E:
    cmp y,#$B6
    bcs At062B
    cmp y,#$A8
    bcc At0631
    tset1 !$005B
    bra At063D
At062B:
    tclr1 !$005D
    tclr1 !$0061
At0631:
    tclr1 !$005B
    mov a,$5D
    or a,$61
    and a,VoiceBit
    tset1 !$005B
At063D:
    mov a,!$0150+x
    beq At06AE
    clrc
    adc a,!$F3A1+x
    mov !$F3A1+x,a
    call !ComputePitch
    mov a,!$F4E1+x
    mov y,a
    mov a,!$F4E0+x
    movw WorkIndex,ya
    movw ya,$B4
    setc
    subw ya,WorkIndex
    movw WorkIndex,ya
    push psw
    bcs At0667
    eor WorkIndex,#$FF
    eor $9D,#$FF
    incw WorkIndex
At0667:
    mov a,!$F360+x
    bne At0671
    mov $9E,#$00
    bra At0683
At0671:
    mov x,a
    mov a,$9D
    mov y,#$00
    div ya,x
    mov $9E,a
    mov a,WorkIndex
    div ya,x
    mov $9D,a
    mov a,#$00
    div ya,x
    mov WorkIndex,a
At0683:
    pop psw
    bcs At0695
    eor WorkIndex,#$FF
    eor $9D,#$FF
    eor $9E,#$FF
    incw WorkIndex
    bne At0695
    inc $9E
At0695:
    mov x,VoiceOffset
    mov a,WorkIndex
    mov !$F4A0+x,a
    mov a,$9D
    mov !$F3C0+x,a
    mov a,$9E
    mov !$F3C1+x,a
    mov a,#$00
    mov !$0150+x,a
    mov !$F4A1+x,a
At06AE:
    ret
ComputePitch:
    mov x,#$0C
    mov y,#$00
    div ya,x
    mov x,VoiceOffset
    mov $A5,a
    mov a,y
    asl a
    mov y,a
    mov a,!PitchFactors+y
    mov ShapeStep,a
    mov a,!$1E39+y
    mov $B7,a
    mov y,a
    mov a,!$F380+x
    clrc
    adc a,!$F3A0+x
    mov WorkIndex,a
    mul ya
    movw $B4,ya
    mov y,ShapeStep
    mov a,WorkIndex
    mul ya
    mov a,y
    mov y,#$00
    addw ya,$B4
    movw $B4,ya
    mov a,!$F381+x
    beq At06EB
    mul ya
    mov a,y
    mov y,#$00
    addw ya,$B4
    bra At06ED
At06EB:
    mov a,$B4
At06ED:
    bbs WorkIndex.7,At06F2
    addw ya,ShapeStep
At06F2:
    movw $B4,ya
    mov a,#$04
    mov y,$A5
    bmi At0709
    beq At0709
    cmp a,$A5
    bcs At070E
At0700:
    asl $B4
    rol $B5
    inc a
    cbne $A5,At0700
    ret
At0709:
    lsr $B5
    ror $B4
    dec a
At070E:
    cbne $A5,At0709
    ret
ApplyVoiceTriple:
    mov a,VoiceByte
    mov y,#$03
    mul ya
    mov y,a
    mov a,!$F2C0+x
    bne At0723
    mov a,!$F122+y
    mov !$F241+x,a
At0723:
    mov a,!$F121+y
    mov VoiceByte,a
    mov a,!$F120+y
    call !SelectInstrument
    mov a,VoiceByte
    ret

; C4..FF use the same word array as the eight transfer handlers. Push high then low, RET dispatches.
DispatchVoiceOp:
    sbc a,#$C4
    mov VoiceByte,a
    asl a
    mov y,a
    mov a,!$1656+y
    push a
    mov a,!VoiceOps+y
    push a
    mov y,VoiceByte
    mov a,!VoiceWidths+y
    bne FetchVoiceByte
    ret
FetchVoiceByte:
    mov a,[VoiceCursor+x]
    mov VoiceByte,a
    inc VoiceCursor+x
    bne At0751
    inc VoiceCursorHi+x
At0751:
    ret

; Use a temporary cursor to scan without advancing the live voice cursor.
ScanVoiceStream:
    mov a,VoiceCursor+x
    mov y,VoiceCursorHi+x
    movw ScanPtr,ya
    mov a,RepeatIndex+x
    mov $BB,a
At075C:
    mov y,#$00
At075E:
    mov a,[ScanPtr]+y
    cmp a,#$C4
    bcc At0796
    incw ScanPtr
    cmp a,#$EB
    beq At0796
    setc
    sbc a,#$C4
    mov $93,a
    asl a
    mov y,a
    mov a,!$170A+y
    beq At0788
    mov WorkIndex,a
    mov a,#$07
    push a
    mov a,#$5C
    push a
    mov a,WorkIndex
    push a
    mov a,!ScanOps+y
    push a
    mov y,#$00
    ret
At0788:
    mov y,$93
    mov a,!VoiceWidths+y
    beq At075C
    mov y,a
At0790:
    incw ScanPtr
    dbnz y,At0790
    bra At075E
At0796:
    ret
WriteDsp:
    mov DspAddress,y
    mov DspData,a
    ret
MergeVoiceMasks:
    movw $B8,ya
    mov a,EffectMask
    or a,SpecialMask
    push a
    and a,$B9
    mov $B9,a
    pop a
    eor a,#$FF
    and a,BaseMask
    and a,$B8
    or a,$B9
    ret
RestartTimers:
    mov ApuControl,#$33
    mov ApuControl,#$03
    ret

; SETp redirects the two counters to page one until CLRp at 07C5.
StepVoiceCounters:
    setp
    mov a,$11+x
    beq At07BF
    dec $11+x
At07BF:
    mov a,$31+x
    beq At07C5
    dec $31+x
At07C5:
    clrp
    mov a,!$F2C0+x
    beq At07EA
    dec a
    mov !$F2C0+x,a
    mov a,!$F240+x
    clrc
    adc a,!$F260+x
    mov !$F240+x,a
    mov a,!$F241+x
    adc a,!$F261+x
    cmp a,!$F241+x
    mov !$F241+x,a
    beq At07EA
    or DirtyLevels,VoiceBit
At07EA:
    mov a,!$F2C1+x
    beq At080E
    dec a
    mov !$F2C1+x,a
    mov a,!$F280+x
    clrc
    adc a,!$F2A0+x
    mov !$F280+x,a
    mov a,!$F281+x
    adc a,!$F2A1+x
    cmp a,!$F281+x
    mov !$F281+x,a
    beq At080E
    or DirtyLevels,VoiceBit
At080E:
    mov a,!$F4A0+x
    mov WorkIndex,a
    mov a,!$F3C0+x
    mov $9D,a
    mov a,!$F3C1+x
    mov $9E,a
    movw ya,WorkIndex
    bne At0825
    mov a,$9E
    beq At0853
At0825:
    mov a,!$F360+x
    dec a
    bne At0834
    mov !$F3C0+x,a
    mov !$F3C1+x,a
    mov !$F4A0+x,a
At0834:
    mov !$F360+x,a
    clrc
    mov a,!$F4E0+x
    mov y,a
    mov a,!$F4A1+x
    addw ya,WorkIndex
    mov !$F4A1+x,a
    mov a,y
    mov !$F4E0+x,a
    mov a,$9E
    adc a,!$F4E1+x
    mov !$F4E1+x,a
    or $D2,VoiceBit
At0853:
    mov a,!$0171+x
    bne At0859
    ret
At0859:
    mov a,!$F3E0+x
    mov WorkIndex,a
    mov a,!$F3E1+x
    mov $9D,a
    mov a,!$F481+x
    mov y,a
    mov $9E,a
    mov a,!$F480+x
    addw ya,WorkIndex
    mov !$F480+x,a
    mov a,y
    cmp a,!$F481+x
    mov !$F481+x,a
    beq At087D
    or DirtyLevels,VoiceBit
At087D:
    mov a,!$F341+x
    dec a
    bne At0898
    eor WorkIndex,#$FF
    eor $9D,#$FF
    incw WorkIndex
    mov a,WorkIndex
    mov !$F3E0+x,a
    mov a,$9D
    mov !$F3E1+x,a
    mov a,!$F340+x
At0898:
    mov !$F341+x,a
    ret
