; While enabled, subtract the speaker position and a 12
; pixel bias from the saved origin to obtain BG3 scroll.
.BANK 0 SLOT 0
.ORG $DB93
.SECTION "FollowDialogueActor" FORCE
FollowDialogueActor:
    lda.w wResetScrollAfterEvent
    beq FollowDialogueActorAt2F
    lda.w wEventActor
    rep #$20
    and.w #$00FF
    xba
    lsr a
    lsr a
    tax
    lda.w wTextOriginX
    sec
    sbc.w wObjectX,x
    clc
    adc.w #$FFF4
    sta.w wScrollThirdX
    lda.w wTextOriginY
    sec
    sbc.w wObjectY,x
    clc
    adc.w #$FFF4
    sta.w wScrollThirdY
    sep #$20
FollowDialogueActorAt2F:
    rts
FollowDialogueActorEnd:
.ENDS

; Decrement the enabled word counter. Queue the stored
; action at zero with implicit actor and rearm.
.BANK 0 SLOT 0
.ORG $DBC3
.SECTION "TickTimedMapAction" FORCE
TickTimedMapAction:
    lda.w wTimedTriggerEnabled
    beq TickTimedMapActionAt1E
    ldx.w wTimedTriggerCount
    dex
    stx.w wTimedTriggerCount
    bne TickTimedMapActionAt1E
    rep #$20
    lda.w wTimedTriggerAction
    ldy.w #$FFFF
    jsr.w EnqueueFieldAction
    sep #$20
    jsr.w ResetTimedMapAction
TickTimedMapActionAt1E:
    rts
TickTimedMapActionEnd:
.ENDS

; Choose the base or sample with the configured upper
; offset. Compute the reload as 60 times A plus eight.
.BANK 0 SLOT 0
.ORG $DBE2
.SECTION "ResetTimedMapAction" FORCE
ResetTimedMapAction:
    lda.w wTimedTriggerRandom
    bne ResetTimedMapActionAt0A
    lda.w wTimedTriggerBase
    bra ResetTimedMapActionAt18
ResetTimedMapActionAt0A:
    lda.w wTimedTriggerBase
    sta.b dpRangeLow
    clc
    adc.w wTimedTriggerSpan
    sta.b dpRangeHigh
    jsr.w RandomRange
ResetTimedMapActionAt18:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    sta.b $8D
    asl a
    asl a
    asl a
    asl a
    sec
    sbc.b $8D
    clc
    adc.w #$0008
    sta.w wTimedTriggerCount
    sep #$20
    rts
ResetTimedMapActionEnd:
.ENDS

; Use the short waveform then suppress the first Y offset.
.BANK 0 SLOT 0
.ORG $DC14
.SECTION "VerticalScrollModeB" FORCE
VerticalScrollModeB:
    lda.w wMapScrollMode
    jsr.w AdvanceVerticalScroll
    rep #$20
    stz.w wFieldOffsetY
    sep #$20
    rts
VerticalScrollModeBEnd:
.ENDS

; Use the short waveform directly.
.BANK 0 SLOT 0
.ORG $DC22
.SECTION "VerticalScrollModeA" FORCE
VerticalScrollModeA:
    lda.w wMapScrollMode
VerticalScrollModeALoop03:
    jmp.w AdvanceVerticalScroll
VerticalScrollModeAEnd:
.ENDS

; Dispatch by map mode. Stop for mode 5 or index zero.
; Read XY pairs at FF:6E2A and wrap at 8000 preserving
; the high bit. High bit set writes just the first pair.
.BANK 0 SLOT 0
.ORG $DC28
.SECTION "AdvanceMapScroll" FORCE
AdvanceMapScroll:
    lda.w wMapMode
    cmp.b #$0A
    beq VerticalScrollModeA
    cmp.b #$0B
    beq VerticalScrollModeB
    cmp.b #$05
    beq AdvanceMapScrollAt7C
    lda.w wMapScrollMode
    beq AdvanceMapScrollAt7C
    bit.b #$60
    bne VerticalScrollModeALoop03
    and.b #$7F
    dec a
    rep #$20
    and.w #$00FF
    asl a
    asl a
    tax
    lda.l $FF6E2A,x
    cmp.w #$8000
    bne AdvanceMapScrollAt39
    sep #$20
    lda.w wMapScrollMode
    and.b #$80
    inc a
    sta.w wMapScrollMode
    bra AdvanceMapScroll
AdvanceMapScrollAt39:
    lda.w wMapScrollMode
    and.w #$0080
    bne AdvanceMapScrollAt62
    lda.w wMapMode
    and.w #$00FF
    cmp.w #$0004
    beq AdvanceFourStepScroll
    lda.l $FF6E2A,x
    sta.w wFieldOffsetX
    sta.w wFieldOffset2X
    lda.l $FF6E2C,x
    sta.w wFieldOffsetY
    sta.w wFieldOffset2Y
    bra AdvanceMapScrollAt70
AdvanceMapScrollAt62:
    lda.l $FF6E2A,x
    sta.w wFieldOffsetX
    lda.l $FF6E2C,x
    sta.w wFieldOffsetY
AdvanceMapScrollAt70:
    sep #$20
    lda.w wMapScrollMode
    inc a
    bne AdvanceMapScrollAt79
    inc a
AdvanceMapScrollAt79:
    sta.w wMapScrollMode
AdvanceMapScrollAt7C:
    rts
AdvanceMapScrollEnd:
.ENDS

; Mode 4 distributes offsets among three slots and
; wraps the index from five back to one.
.BANK 0 SLOT 0
.ORG $DCA5
.SECTION "AdvanceFourStepScroll" FORCE
AdvanceFourStepScroll:
    lda.l $FF6E2A,x
    sta.w wFieldOffset3X
    sta.w wFieldOffset2X
    sta.w wFieldOffset4X
    lda.l $FF6E2C,x
    sta.w wFieldOffset3Y
    sta.w wFieldOffset2Y
    sta.w wFieldOffset4Y
    sep #$20
    inc.w wMapScrollMode
    lda.w wMapScrollMode
    cmp.b #$05
    bne AdvanceFourStepScrollAt2B
    lda.b #$01
    sta.w wMapScrollMode
AdvanceFourStepScrollAt2B:
    rts
AdvanceFourStepScrollEnd:
.ENDS

; Index FF:6DC2 by the low five bits, restarting at 8000.
; Advance the counter only on every eighth VBlank.
.BANK 0 SLOT 0
.ORG $DCD1
.SECTION "AdvanceVerticalScroll" FORCE
AdvanceVerticalScroll:
    and.b #$1F
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l $FF6DC2,x
    cmp.w #$8000
    bne AdvanceVerticalScrollAt1E
    sep #$20
    lda.w wMapScrollMode
    and.b #$60
    sta.w wMapScrollMode
    bra AdvanceVerticalScroll
AdvanceVerticalScrollAt1E:
    lda.l $FF6DC2,x
    sta.w wFieldOffsetY
    sta.w wFieldOffset2Y
    sep #$20
    lda.b dpVBlankCounter
    and.b #$07
    bne AdvanceVerticalScrollAt3A
    lda.w wMapScrollMode
    inc a
    bne AdvanceVerticalScrollAt37
    inc a
AdvanceVerticalScrollAt37:
    sta.w wMapScrollMode
AdvanceVerticalScrollAt3A:
    rts
AdvanceVerticalScrollEnd:
.ENDS

; Reset the tables and lower a stacked value in steps of
; three. Use its high nibble as brightness.
.BANK 0 SLOT 0
.ORG $DD0C
.SECTION "FadeFieldLines" FORCE
FadeFieldLines:
    jsr.w InitializeLineTables
    lda.b #$FF
FadeFieldLinesLoop05:
    sta.b $8D
    pha
    lda.b #$00
    sec
    sbc.b $8D
    lsr a
    beq FadeFieldLinesAt15
    sta.b $8D
    jsr.w SetFieldDistortion
FadeFieldLinesAt15:
    jsl.l WaitForVBlank
    pla
    pha
    lsr a
    lsr a
    lsr a
    lsr a
    sta.b dpDisplayControl
    beq FadeFieldLinesAt2F
    sta.l INIDISP
    pla
    sec
    sbc.b #$03
    bcs FadeFieldLinesLoop05
    bra FadeFieldLinesAt30
FadeFieldLinesAt2F:
    pla
FadeFieldLinesAt30:
    jsr.w ShowBlackBackdrop
    rts
FadeFieldLinesEnd:
.ENDS

; Populate both channels before enabling HDMA.
.BANK 0 SLOT 0
.ORG $DD40
.SECTION "SetFieldDistortion" FORCE
SetFieldDistortion:
    jsr.w ComputeFieldDistortion
    jsr.w EnableWaveA
    jsr.w EnableWaveB
    rts
SetFieldDistortionEnd:
.ENDS

; Every sixth tick advance the phase, splitting the first
; and last 16-line runs. Scale FF:71D8 using the signed
; matrix multiplier and shift right three with sign fill.
.BANK 0 SLOT 0
.ORG $DD4A
.SECTION "ComputeFieldDistortion" FORCE
ComputeFieldDistortion:
    lda.w wLineDelay
    beq ComputeFieldDistortionAt0F
    dec.w wLineDelay
    lda.w wLinePhase
    ora.b #$80
    bra ComputeFieldDistortionAt21
ComputeFieldDistortionAt0F:
    lda.b #$05
    sta.w wLineDelay
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq ComputeFieldDistortionAt21
    ora.b #$80
ComputeFieldDistortionAt21:
    sta.w wLineEndA
    sta.w wLineEndB
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsA
    sta.w wLineRunsB
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    pha
    clc
    adc.w #$D813
    sta.w wLineStartA
    pla
    clc
    adc.w #$D853
    sta.w wLineStartB
    ldx.w #$0000
    ldy.w #$0000
ComputeFieldDistortionLoop55:
    sep #$20
    lda.l $FF71D8,x
    sta.l M7A
    lda.l $FF71D9,x
    sta.l M7A
    lda.b $8D
    sta.l M7B
    sta.l M7B
    rep #$20
    lda.l MPYL
    bpl ComputeFieldDistortionAt81
    sec
    ror a
    sec
    ror a
    sec
    ror a
    bra ComputeFieldDistortionAt84
ComputeFieldDistortionAt81:
    lsr a
    lsr a
    lsr a
ComputeFieldDistortionAt84:
    pha
    clc
    adc.w wScrollPositions
    clc
    adc.w #$000C
    sta.w wLineValuesB,y
    pla
    clc
    adc.w wScrollLowerX
    clc
    adc.w #$000C
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    clc
    adc.l $FF71D8,x
    sta.w wLineValuesB,y
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    clc
    adc.l $FF71D8,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    cpx.w #$0040
    bne ComputeFieldDistortionLoop55
    sep #$20
    rts
ComputeFieldDistortionEnd:
.ENDS

; Restore byte accumulator even on an early exit.
.BANK 0 SLOT 0
.ORG $DE14
.SECTION "ReturnFromColorBands" FORCE
ReturnFromColorBands:
    sep #$20
    rts
ReturnFromColorBandsEnd:
.ENDS

; Compute the current scanline from the split row and fine
; scroll. Skip completed bands and shorten the first visible
; one. Channel 7 applies fixed colors through COLDATA.
.BANK 0 SLOT 0
.ORG $DE17
.SECTION "UpdateColorBands" FORCE
UpdateColorBands:
    lda.w wMapBandCount
    beq ReturnFromColorBands
    sep #$20
    lda.w wSplitTop
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w wScrollPlaneY
    clc
    adc.w #$0004
    sta.b $93
    cmp.w wMapBandHeight
    bcs ReturnFromColorBands
    lda.w wMapBandCount
    and.w #$00FF
    sta.b $96
    ldx.w #$0000
    ldy.w #$0000
UpdateColorBandsLoop2F:
    lda.b $96
    beq ReturnFromColorBands
    lda.b $93
    cmp.w wMapBandEnds,x
    bcs UpdateColorBandsAt72
    lda.w wMapBandEnds,x
    sec
    sbc.b $93
    sep #$20
    sta.w wLineRunsB
    rep #$20
    txa
    lsr a
    tax
    sep #$20
    lda.w wMapBandColors,x
    sta.w wLineStartB
    ldy.w #$0002
    inx
UpdateColorBandsLoop56:
    lda.w wMapBandLines,x
    sta.w wLineRunsB,y
    lda.w wMapBandColors,x
    sta.w wLineStartB,y
    iny
    iny
    inx
    dec.b $96
    bmi UpdateColorBandsAt6B
    bne UpdateColorBandsLoop56
UpdateColorBandsAt6B:
    lda.b #$00
    sta.w wLineRunsB,y
    bra UpdateColorBandsAt7A
UpdateColorBandsAt72:
    inx
    inx
    iny
    dec.b $96
    jmp.w UpdateColorBandsLoop2F
UpdateColorBandsAt7A:
    sep #$20
    lda.b #$80
    trb.b dpPendingHdma
    lda.b #$00
    sta.l DMAP7
    lda.b #$32
    sta.l BBAD7
    rep #$20
    lda.w #$D7B1
    sta.l A1TL7
    sep #$20
    lda.b #$7E
    sta.l A1B7
    sta.l DASB7
    lda.b #$80
    tsb.b dpPendingHdma
    rts
UpdateColorBandsEnd:
.ENDS

; Local jump stubs keep distant variants in branch range.
.BANK 0 SLOT 0
.ORG $DEBD
.SECTION "DispatchFieldLines" FORCE
DispatchFieldLines:
    jsr.w TickColorLines
    rts
DispatchFieldLinesLoop04:
    jmp.w RunSharedWaves
DispatchFieldLinesLoop07:
    jmp.w RunThirdWave
DispatchFieldLinesLoop0A:
    jmp.w RunVerticalLines
DispatchFieldLinesLoop0D:
    jmp.w RunPrimaryWave
DispatchFieldLinesLoop10:
    jmp.w RunSecondaryWave
DispatchFieldLinesLoop13:
    jmp.w RunTwoAxisLines
DispatchFieldLinesLoop16:
    jmp.w RunBandsA
DispatchFieldLinesLoop19:
    jmp.w RunFiveBands
DispatchFieldLinesLoop1C:
    jmp.w RunBandsB
DispatchFieldLinesLoop1F:
    jmp.w RunWaveD
DispatchFieldLinesLoop22:
    jmp.w RunWaveE
DispatchFieldLinesLoop25:
    jmp.w RunReverseWave
DispatchFieldLinesLoop28:
    jmp.w RunMixedWaves
DispatchFieldLinesLoop2B:
    jmp.w PulseWindowLines
DispatchFieldLinesLoop2E:
    rts
DispatchFieldLinesEnd:
.ENDS

; Mask the high bit and select by mode. Zero is inactive.
; Default runs phase A and B with channel 3 for BG2 and
; 4 for BG1. Bit 7 suppresses the default postprocess.
.BANK 0 SLOT 0
.ORG $DEEC
.SECTION "TickFieldLines" FORCE
TickFieldLines:
    lda.w wFieldLineMode
    and.b #$7F
    beq DispatchFieldLinesLoop2E
    cmp.b #$02
    beq DispatchFieldLinesLoop04
    cmp.b #$03
    beq DispatchFieldLinesLoop07
    cmp.b #$04
    beq DispatchFieldLinesLoop0A
    cmp.b #$06
    beq DispatchFieldLines
    cmp.b #$07
    beq DispatchFieldLinesLoop0D
    cmp.b #$08
    beq DispatchFieldLinesLoop10
    cmp.b #$09
    beq DispatchFieldLinesLoop13
    cmp.b #$0A
    beq DispatchFieldLinesLoop16
    cmp.b #$0B
    beq DispatchFieldLinesLoop19
    cmp.b #$0C
    beq DispatchFieldLinesLoop1C
    cmp.b #$0D
    beq DispatchFieldLinesLoop1F
    cmp.b #$0E
    beq DispatchFieldLinesLoop22
    cmp.b #$0F
    beq DispatchFieldLinesLoop25
    cmp.b #$10
    beq DispatchFieldLinesLoop28
    cmp.b #$11
    beq DispatchFieldLinesLoop2B
    jsr.w AdvanceLinePhaseA
    jsr.w AdvanceLinePhaseB
    jsr.w EnableWaveA
    jsr.w EnableWaveB
    lda.w wFieldLineMode
    and.b #$80
    bne TickFieldLinesAt59
    jsr.w RotateWarpColors
TickFieldLinesAt59:
    rts
TickFieldLinesEnd:
.ENDS

; Three sets of sixteen 90 records and a zero terminator.
; Each set initially repeats its 16 pairs of scroll words.
.BANK 0 SLOT 0
.ORG $DF46
.SECTION "InitializeLineTables" FORCE
InitializeLineTables:
    stz.w wFieldLineMode
    stz.w wLinePhase
    stz.w wLineDelay
    stz.w wLinePhaseB
    stz.w wLineDelayB
    lda.b #$10
    sta.b $96
    ldx.w #$0000
InitializeLineTablesLoop16:
    lda.b #$90
    sta.w wLineRunsA,x
    sta.w wLineRunsB,x
    sta.w wLineRunsC,x
    inx
    rep #$20
    lda.w #$D813
    sta.w wLineRunsA,x
    lda.w #$D853
    sta.w wLineRunsB,x
    lda.w #$D893
    sta.w wLineRunsC,x
    sep #$20
    inx
    inx
    dec.b $96
    bne InitializeLineTablesLoop16
    lda.b #$00
    sta.w wLineRunsA,x
    sta.w wLineRunsB,x
    sta.w wLineRunsC,x
    rts
InitializeLineTablesEnd:
.ENDS

; Split the repeating run at the current phase. Advance
; every fourth invocation and derive BG2 pairs from FF:6FD8.
.BANK 0 SLOT 0
.ORG $DF90
.SECTION "AdvanceLinePhaseA" FORCE
AdvanceLinePhaseA:
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    and.b #$03
    beq AdvanceLinePhaseAAt12
    lda.w wLinePhase
    ora.b #$80
    bra AdvanceLinePhaseAAt1F
AdvanceLinePhaseAAt12:
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq AdvanceLinePhaseAAt1F
    ora.b #$80
AdvanceLinePhaseAAt1F:
    sta.w wLineEndA
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsA
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    clc
    adc.w #$D813
    sta.w wLineStartA
    lda.w wScrollPlaneY
    and.w #$000F
    asl a
    asl a
    tax
    ldy.w #$0000
AdvanceLinePhaseALoop4A:
    lda.w wScrollLowerX
    clc
    adc.w #$000C
    clc
    adc.l $FF6FD8,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    clc
    adc.l $FF6FD8,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    cpy.w #$0040
    bne AdvanceLinePhaseALoop4A
    sep #$20
    rts
AdvanceLinePhaseAEnd:
.ENDS

; Independent BG1 clock. Read FF:7158 from the low four
; scroll bits. E027 also accepts the slow phase update.
.BANK 0 SLOT 0
.ORG $E008
.SECTION "AdvanceLinePhaseB" FORCE
AdvanceLinePhaseB:
    lda.w wLineDelayB
    inc a
    sta.w wLineDelayB
    and.b #$03
    beq AdvanceLinePhaseBAt12
    lda.w wLinePhaseB
    ora.b #$80
    bra FillLinePhaseB
AdvanceLinePhaseBAt12:
    lda.w wLinePhaseB
    inc a
    and.b #$0F
    sta.w wLinePhaseB
    beq FillLinePhaseB
    ora.b #$80
FillLinePhaseB:
    sta.w wLineEndB
    lda.b #$10
    sec
    sbc.w wLinePhaseB
    ora.b #$80
    sta.w wLineRunsB
    lda.w wLinePhaseB
    rep #$20
    and.w #$000F
    asl a
    asl a
    clc
    adc.w #$D853
    sta.w wLineStartB
    sep #$20
    rep #$20
    lda.w wScrollPrimaryY
    and.w #$000F
    asl a
    asl a
    tax
    ldy.w #$0000
AdvanceLinePhaseBLoop4E:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    clc
    adc.l romLinePhaseB,x
    sta.w wLineValuesB,y
    iny
    iny
    inx
    inx
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    clc
    adc.l romLinePhaseB,x
    sta.w wLineValuesB,y
    iny
    iny
    inx
    inx
    cpy.w #$0040
    bne AdvanceLinePhaseBLoop4E
    sep #$20
    rts
AdvanceLinePhaseBEnd:
.ENDS

; Mode 2 updates both channels with one phase.
.BANK 0 SLOT 0
.ORG $E084
.SECTION "RunSharedWaves" FORCE
RunSharedWaves:
    jsr.w AdvanceSharedWaves
    jsr.w EnableWaveA
    jsr.w EnableWaveB
    rts
RunSharedWavesEnd:
.ENDS

; Reload delay 0A. Both planes use the same FF:7158
; displacements with their own origin words.
.BANK 0 SLOT 0
.ORG $E08E
.SECTION "AdvanceSharedWaves" FORCE
AdvanceSharedWaves:
    lda.w wLineDelay
    beq AdvanceSharedWavesAt0F
    dec.w wLineDelay
    lda.w wLinePhase
    ora.b #$80
    bra AdvanceSharedWavesAt21
AdvanceSharedWavesAt0F:
    lda.b #$0A
    sta.w wLineDelay
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq AdvanceSharedWavesAt21
    ora.b #$80
AdvanceSharedWavesAt21:
    sta.w wLineEndA
    sta.w wLineEndB
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsA
    sta.w wLineRunsB
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    pha
    clc
    adc.w #$D813
    sta.w wLineStartA
    pla
    clc
    adc.w #$D853
    sta.w wLineStartB
    lda.w wScrollPrimaryY
    and.w #$000F
    asl a
    asl a
    tax
    ldy.w #$0000
AdvanceSharedWavesLoop5B:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    clc
    adc.l romLinePhaseB,x
    sta.w wLineValuesB,y
    lda.w wScrollLowerX
    clc
    adc.w #$000C
    clc
    adc.l romLinePhaseB,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    clc
    adc.l romLinePhaseB,x
    sta.w wLineValuesB,y
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    clc
    adc.l romLinePhaseB,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    cpy.w #$0040
    bne AdvanceSharedWavesLoop5B
    sep #$20
    rts
AdvanceSharedWavesEnd:
.ENDS

; Mode 3 sets up indirect channel 4 at BG3HOFS.
.BANK 0 SLOT 0
.ORG $E135
.SECTION "RunThirdWave" FORCE
RunThirdWave:
    jsr.w AdvanceThirdWave
    lda.b #$10
    trb.b dpPendingHdma
    lda.b #$43
    sta.l DMAP4
    lda.b #$11
    sta.l BBAD4
    rep #$20
    lda.w #$D7E2
    sta.l A1TL4
    sep #$20
    lda.b #$7E
    sta.l A1B4
    sta.l DASB4
    lda.b #$10
    tsb.b dpPendingHdma
    rts
RunThirdWaveEnd:
.ENDS

; Every fourth tick rotate C and rebuild the 16 pairs.
; E181 also accepts the mode 0B phase.
.BANK 0 SLOT 0
.ORG $E162
.SECTION "AdvanceThirdWave" FORCE
AdvanceThirdWave:
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    and.b #$03
    beq AdvanceThirdWaveAt12
    lda.w wLinePhase
    ora.b #$80
    bra FillThirdWave
AdvanceThirdWaveAt12:
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq FillThirdWave
    ora.b #$80
FillThirdWave:
    sta.w wLineEndC
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsC
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    clc
    adc.w #$D893
    sta.w wLineStartC
    sep #$20
    lda.w wScrollThirdY
    rep #$20
    and.w #$000F
    asl a
    tax
    ldy.w #$0000
    lda.w #$0010
AdvanceThirdWaveLoop50:
    pha
    lda.w wScrollThirdX
    clc
    adc.w #$000C
    clc
    adc.l romThirdWave,x
    sta.w wLineValuesC,y
    iny
    iny
    lda.w wScrollThirdY
    clc
    adc.w #$000C
    sta.w wLineValuesC,y
    iny
    iny
    inx
    inx
    pla
    dec a
    bne AdvanceThirdWaveLoop50
    sep #$20
    rts
AdvanceThirdWaveEnd:
.ENDS

; Mode 7 drives BG1 via channel 3 and table A.
.BANK 0 SLOT 0
.ORG $E1D9
.SECTION "RunPrimaryWave" FORCE
RunPrimaryWave:
    jsr.w AdvancePrimaryWave
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$43
    sta.l DMAP3
    lda.b #$0D
    sta.l BBAD3
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    lda.b #$08
    tsb.b dpPendingHdma
    rts
RunPrimaryWaveEnd:
.ENDS

; Base the rotating pointer on D853. Store the unmodified
; scroll there and also write displaced X to D813.
.BANK 0 SLOT 0
.ORG $E206
.SECTION "AdvancePrimaryWave" FORCE
AdvancePrimaryWave:
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    and.b #$03
    beq AdvancePrimaryWaveAt12
    lda.w wLinePhase
    ora.b #$80
    bra AdvancePrimaryWaveAt1F
AdvancePrimaryWaveAt12:
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq AdvancePrimaryWaveAt1F
    ora.b #$80
AdvancePrimaryWaveAt1F:
    sta.w wLineEndA
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsA
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    clc
    adc.w #$D853
    sta.w wLineStartA
    sep #$20
    lda.w wScrollPrimaryY
    rep #$20
    and.w #$000F
    asl a
    tax
    ldy.w #$0000
    lda.w #$0010
AdvancePrimaryWaveLoop50:
    pha
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sta.w wLineValuesB,y
    clc
    adc.l romThirdWave,x
    sta.w wLineValuesA,y
    iny
    iny
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sta.w wLineValuesB,y
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    pla
    dec a
    bne AdvancePrimaryWaveLoop50
    sep #$20
    rts
AdvancePrimaryWaveEnd:
.ENDS

; Set twelve clocks from FF:6E72 and clear offsets. Mode
; 0B also needs its five-band initialization.
.BANK 0 SLOT 0
.ORG $E283
.SECTION "ResetBandClocks" FORCE
ResetBandClocks:
    rep #$20
    lda.w #$000C
    sta.b $93
    ldx.w #$0000
ResetBandClocksLoop0A:
    lda.l $FF6E72,x
    sta.w wLineClocks,x
    lda.w #$0000
    sta.w wLineOffsets,x
    inx
    inx
    dec.b $93
    bne ResetBandClocksLoop0A
    sep #$20
    lda.w wFieldLineMode
    cmp.b #$0B
    bne ResetBandClocksAt2C
    lda.w wLinePreset
    jsr.w ResetFiveBands
ResetBandClocksAt2C:
    rtl
ResetBandClocksEnd:
.ENDS

; Exit when vertically out of range or no band remains.
.BANK 0 SLOT 0
.ORG $E2B0
.SECTION "ReturnFromBandsA" FORCE
ReturnFromBandsA:
    sep #$20
    rts
ReturnFromBandsAEnd:
.ENDS

; Mode 0A rotates twelve masks. Add the FF:6E88 step on
; carry. Skip previous bands and shorten the first visible
; one. Channel 3 writes BG2HOFS.
.BANK 0 SLOT 0
.ORG $E2B3
.SECTION "RunBandsA" FORCE
RunBandsA:
    rep #$20
    ldx.w #$0000
    lda.w #$000C
    sta.b $90
RunBandsALoop0A:
    lda.w wLineClocks,x
    lsr a
    sta.w wLineClocks,x
    bcc RunBandsAAt24
    ora.w #$8000
    sta.w wLineClocks,x
    lda.w wLineOffsets,x
    clc
    adc.l $FF6E88,x
    sta.w wLineOffsets,x
RunBandsAAt24:
    inx
    inx
    dec.b $90
    bne RunBandsALoop0A
    sep #$20
    lda.w wSplitTop
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w wScrollPlaneY
    clc
    adc.w #$0004
    sta.b $93
    cmp.w #$0130
    bcs ReturnFromBandsA
    lda.b $93
    ldx.w #$0000
RunBandsALoop4B:
    cpx.w #$0016
    beq ReturnFromBandsA
    cmp.l $FF6E58,x
    bcs RunBandsAAtA5
    lda.l $FF6E58,x
    sec
    sbc.b $93
    sep #$20
    sta.w wLineRunsA
    rep #$20
    lda.w wLineOffsets,x
    sta.w wLineStartA
    sep #$20
    ldy.w #$0003
    inx
    inx
RunBandsALoop71:
    lda.l $FF6E3E,x
    sta.w wLineRunsA,y
    rep #$20
    lda.w wLineOffsets,x
    sta.w wLineStartA,y
    tya
    clc
    adc.w #$0003
    tay
    sep #$20
    inx
    inx
    cpx.w #$0016
    bcc RunBandsALoop71
    lda.b #$01
    sta.w wLineRunsA,y
    lda.b #$00
    sta.w $D783,y
    rep #$20
    lda.w #$0008
    sta.w wLineStartA,y
    sep #$20
    bra RunBandsAAtAA
RunBandsAAtA5:
    inx
    inx
    jmp.w RunBandsALoop4B
RunBandsAAtAA:
    sep #$20
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$02
    sta.l DMAP3
    lda.b #$0F
    sta.l BBAD3
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    lda.b #$08
    tsb.b dpPendingHdma
    rts
RunBandsAEnd:
.ENDS

; Mode 0C equivalent early exit.
.BANK 0 SLOT 0
.ORG $E389
.SECTION "ReturnFromBandsB" FORCE
ReturnFromBandsB:
    sep #$20
    rts
ReturnFromBandsBEnd:
.ENDS

; Use the FF:6EE8 rates and FF:6EB8 boundaries. Add
; eight to each emitted offset before the channel setup.
.BANK 0 SLOT 0
.ORG $E38C
.SECTION "RunBandsB" FORCE
RunBandsB:
    rep #$20
    ldx.w #$0000
    lda.w #$000C
    sta.b $90
RunBandsBLoop0A:
    lda.w wLineClocks,x
    lsr a
    sta.w wLineClocks,x
    bcc RunBandsBAt24
    ora.w #$8000
    sta.w wLineClocks,x
    lda.w wLineOffsets,x
    clc
    adc.l $FF6EE8,x
    sta.w wLineOffsets,x
RunBandsBAt24:
    inx
    inx
    dec.b $90
    bne RunBandsBLoop0A
    sep #$20
    lda.w wSplitTop
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w wScrollPlaneY
    clc
    adc.w #$0004
    sta.b $93
    cmp.w #$0130
    bcs ReturnFromBandsB
    lda.b $93
    ldx.w #$0000
RunBandsBLoop4B:
    cpx.w #$0016
    beq ReturnFromBandsB
    cmp.l $FF6EB8,x
    bcs RunBandsBAtAD
    lda.l $FF6EB8,x
    sec
    sbc.b $93
    sep #$20
    sta.w wLineRunsA
    rep #$20
    lda.w wLineOffsets,x
    clc
    adc.w #$0008
    sta.w wLineStartA
    sep #$20
    ldy.w #$0003
    inx
    inx
RunBandsBLoop75:
    lda.l $FF6E9E,x
    sta.w wLineRunsA,y
    rep #$20
    lda.w wLineOffsets,x
    clc
    adc.w #$0008
    sta.w wLineStartA,y
    tya
    clc
    adc.w #$0003
    tay
    sep #$20
    inx
    inx
    cpx.w #$0016
    bcc RunBandsBLoop75
    lda.b #$01
    sta.w wLineRunsA,y
    lda.b #$00
    sta.w $D783,y
    rep #$20
    lda.w #$0008
    sta.w wLineStartA,y
    sep #$20
    bra RunBandsBAtB2
RunBandsBAtAD:
    inx
    inx
    jmp.w RunBandsBLoop4B
RunBandsBAtB2:
    sep #$20
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$02
    sta.l DMAP3
    lda.b #$0F
    sta.l BBAD3
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    lda.b #$08
    tsb.b dpPendingHdma
    rts
RunBandsBEnd:
.ENDS

; Cross-bank wrapper for choosing a preset.
.BANK 0 SLOT 0
.ORG $E46A
.SECTION "ResetFiveBandsLong" FORCE
ResetFiveBandsLong:
    jsr.w ResetFiveBands
    rtl
ResetFiveBandsLongEnd:
.ENDS

; Choose one of three 3E-byte sets. Initialize five byte
; timers with reloads, waveform indices and base X positions.
.BANK 0 SLOT 0
.ORG $E46E
.SECTION "ResetFiveBands" FORCE
ResetFiveBands:
    sta.w wLinePreset
    cmp.b #$00
    beq ResetFiveBandsAt10
    cmp.b #$01
    beq ResetFiveBandsAt15
    ldx.w #$007C
    bra ResetFiveBandsAt18
ResetFiveBandsAt10:
    ldx.w #$0000
    bra ResetFiveBandsAt18
ResetFiveBandsAt15:
    ldx.w #$003E
ResetFiveBandsAt18:
    lda.b #$05
    sta.b $96
    ldy.w #$0000
ResetFiveBandsLoop1F:
    lda.l $FF6F1C,x
    sta.w wLineClocks,y
    sta.w wLineReload,y
    lda.b #$00
    sta.w $C859,y
    lda.l $FF6F12,x
    sta.w wLineOffsets,y
    rep #$20
    and.w #$00FF
    phx
    tax
    lda.w wScrollPositions
    clc
    adc.w #$000C
    clc
    adc.l $FF6F26,x
    plx
    sta.w wLineOrigins,y
    sep #$20
    inx
    inx
    iny
    iny
    dec.b $96
    bne ResetFiveBandsLoop1F
    rts
ResetFiveBandsEnd:
.ENDS

; Advance every eighth tick then reuse the C table setup.
.BANK 0 SLOT 0
.ORG $E4C5
.SECTION "SlowThirdWave" FORCE
SlowThirdWave:
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    and.b #$07
    beq SlowThirdWaveAt13
    lda.w wLinePhase
    ora.b #$80
    jmp.w FillThirdWave
SlowThirdWaveAt13:
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq SlowThirdWaveAt20
    ora.b #$80
SlowThirdWaveAt20:
    jmp.w FillThirdWave
SlowThirdWaveEnd:
.ENDS

; Mode 0B drives BG3 on channel 7 and five horizontal
; bands on channels 3 and 4. Restart individual waveforms
; at 8000 and clip the table to the vertical scroll.
.BANK 0 SLOT 0
.ORG $E4E8
.SECTION "RunFiveBands" FORCE
RunFiveBands:
    jsr.w SlowThirdWave
    lda.b #$80
    trb.b dpPendingHdma
    lda.b #$43
    sta.l DMAP7
    lda.b #$11
    sta.l BBAD7
    rep #$20
    lda.w #$D7E2
    sta.l A1TL7
    sep #$20
    lda.b #$7E
    sta.l A1B7
    sta.l DASB7
    lda.b #$80
    tsb.b dpPendingHdma
    rep #$20
    ldx.w #$0000
    lda.w #$0005
    sta.b $90
RunFiveBandsLoop36:
    sep #$20
    lda.w wLineClocks,x
    dec a
    sta.w wLineClocks,x
    bne RunFiveBandsAt4F
    lda.w wLineReload,x
    sta.w wLineClocks,x
    rep #$20
    inc.w wLineOffsets,x
    inc.w wLineOffsets,x
RunFiveBandsAt4F:
    rep #$20
    lda.w wLineOffsets,x
    phx
    tax
    lda.l $FF6F26,x
    cmp.w #$8000
    bne RunFiveBandsAt67
    plx
    stz.w wLineOffsets,x
    phx
    ldx.w #$0000
RunFiveBandsAt67:
    lda.w wScrollPositions
    clc
    adc.w #$000C
    clc
    adc.l $FF6F26,x
    plx
    sta.w wLineOrigins,x
    inx
    inx
    dec.b $90
    bne RunFiveBandsLoop36
    sep #$20
    lda.w wLinePreset
    cmp.b #$00
    beq RunFiveBandsAt8F
    cmp.b #$01
    beq RunFiveBandsAt94
    ldx.w #$007C
    bra RunFiveBandsAt97
RunFiveBandsAt8F:
    ldx.w #$0000
    bra RunFiveBandsAt97
RunFiveBandsAt94:
    ldx.w #$003E
RunFiveBandsAt97:
    lda.w wSplitTop
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    clc
    adc.w wScrollPlaneY
    clc
    adc.w #$0004
    sta.b $93
    lda.w #$0005
    sta.b $96
    lda.w #$C868
    sta.b $99
RunFiveBandsLoopB6:
    lda.b $96
    beq RunFiveBandsAt10D
    lda.b $93
    cmp.l $FF6F08,x
    bcs RunFiveBandsAt124
    lda.l $FF6F08,x
    sec
    sbc.b $93
    sep #$20
    sta.w wLineRunsA
    rep #$20
    lda ($99)
    sta.w wLineStartA
    inc.b $99
    inc.b $99
    sep #$20
    ldy.w #$0003
    dec.b $96
    beq RunFiveBandsAt106
    inx
    inx
RunFiveBandsLoopE4:
    lda.l $FF6EFE,x
    sta.w wLineRunsA,y
    rep #$20
    lda ($99)
    sta.w wLineStartA,y
    inc.b $99
    inc.b $99
    tya
    clc
    adc.w #$0003
    tay
    sep #$20
    inx
    inx
    dec.b $96
    bmi RunFiveBandsAt106
    bne RunFiveBandsLoopE4
RunFiveBandsAt106:
    lda.b #$00
    sta.w wLineRunsA,y
    bra ApplyFiveBands
RunFiveBandsAt10D:
    dec.b $99
    dec.b $99
    lda ($99)
    sta.w wLineStartA
    sep #$20
    lda.b #$01
    sta.w wLineRunsA
    lda.b #$00
    sta.w $D783
    bra ApplyFiveBands
RunFiveBandsAt124:
    dec.b $96
    inc.b $99
    inc.b $99
    inx
    inx
    jmp.w RunFiveBandsLoopB6
RunFiveBandsEnd:
.ENDS

; Point both direct mode 2 channels at the same 7E list.
.BANK 0 SLOT 0
.ORG $E617
.SECTION "ApplyFiveBands" FORCE
ApplyFiveBands:
    sep #$20
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$02
    sta.l DMAP3
    lda.b #$0D
    sta.l BBAD3
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    lda.b #$08
    tsb.b dpPendingHdma
    lda.b #$10
    trb.b dpPendingHdma
    lda.b #$02
    sta.l DMAP4
    lda.b #$0F
    sta.l BBAD4
    rep #$20
    lda.w #$D780
    sta.l A1TL4
    sep #$20
    lda.b #$7E
    sta.l A1B4
    sta.l DASB4
    lda.b #$10
    tsb.b dpPendingHdma
    rts
ApplyFiveBandsEnd:
.ENDS

; Mode 9. Index by horizontal scroll and VBlank count.
; Form 32 X and Y words with flag 2000.
.BANK 0 SLOT 0
.ORG $E66C
.SECTION "RunTwoAxisLines" FORCE
RunTwoAxisLines:
    lda.w wScrollPositions
    lsr a
    lsr a
    and.b #$1E
    clc
    adc.b dpVBlankCounter
    rep #$20
    and.w #$001E
    tax
    lda.l romThirdWave,x
    sta.w wFieldOffsetY
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sta.b $8D
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sta.b $90
    ldy.w #$0000
RunTwoAxisLinesLoop2C:
    lda.b $8D
    clc
    adc.l $FF7258,x
    and.w #$03FF
    ora.w #$2000
    sta.w wLineX,y
    lda.b $90
    clc
    adc.l romThirdWave,x
    and.w #$03FF
    ora.w #$2000
    sta.w wLineY,y
    inx
    inx
    cpx.w #$0020
    bne RunTwoAxisLinesAt56
    ldx.w #$0000
RunTwoAxisLinesAt56:
    iny
    iny
    cpy.w #$0040
    bne RunTwoAxisLinesLoop2C
    sep #$20
    jsr.w UploadLineOffsets
    rts
RunTwoAxisLinesEnd:
.ENDS

; Mode 4. Keep X fixed and apply FF:7218 to Y with
; flag 6000. Use the same HDMA service.
.BANK 0 SLOT 0
.ORG $E6CF
.SECTION "RunVerticalLines" FORCE
RunVerticalLines:
    lda.w wScrollPositions
    lsr a
    lsr a
    and.b #$1E
    clc
    adc.b dpVBlankCounter
    rep #$20
    and.w #$001E
    tax
    lda.l romThirdWave,x
    sta.w wFieldOffsetY
    lda.w wScrollPositions
    clc
    adc.w #$000C
    sta.b $8D
    lda.w wScrollPrimaryY
    clc
    adc.w #$000C
    sta.b $90
    ldy.w #$0000
RunVerticalLinesLoop2C:
    lda.b $8D
    and.w #$03FF
    ora.w #$6000
    sta.w wLineX,y
    lda.b $90
    clc
    adc.l romThirdWave,x
    and.w #$03FF
    ora.w #$6000
    sta.w wLineY,y
    inx
    inx
    cpx.w #$0020
    bne RunVerticalLinesAt51
    ldx.w #$0000
RunVerticalLinesAt51:
    iny
    iny
    cpy.w #$0040
    bne RunVerticalLinesLoop2C
    sep #$20
    jsr.w UploadLineOffsets
    rts
RunVerticalLinesEnd:
.ENDS

; Mode 8 only needs the A channel.
.BANK 0 SLOT 0
.ORG $E72D
.SECTION "RunSecondaryWave" FORCE
RunSecondaryWave:
    jsr.w AdvanceLinePhaseA
    jsr.w EnableWaveA
    rts
RunSecondaryWaveEnd:
.ENDS

; Mode 0F reverses the phase direction.
.BANK 0 SLOT 0
.ORG $E734
.SECTION "RunReverseWave" FORCE
RunReverseWave:
    jsr.w ReverseLinePhase
    jsr.w EnableWaveA
    rts
RunReverseWaveEnd:
.ENDS

; Mode 11 updates every seventh tick. Move the left and
; right edges in opposite directions, preserving FF entries.
.BANK 0 SLOT 0
.ORG $E73B
.SECTION "PulseWindowLines" FORCE
PulseWindowLines:
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    cmp.b #$07
    bcc PulseWindowLinesAt52
    stz.w wLineDelay
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    ldy.w #$0000
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    tax
    sep #$20
    ldy.w #$001E
PulseWindowLinesLoop28:
    lda.w wWordScanlines,y
    cmp.b #$FF
    beq PulseWindowLinesAt42
    clc
    adc.l $FF7318,x
    sta.w wWordScanlines,y
    lda.w $C426,y
    sec
    sbc.l $FF7318,x
    sta.w $C426,y
PulseWindowLinesAt42:
    inx
    cpx.w #$0010
    bne PulseWindowLinesAt4B
    ldx.w #$0000
PulseWindowLinesAt4B:
    iny
    iny
    cpy.w #$01A2
    bne PulseWindowLinesLoop28
PulseWindowLinesAt52:
    jsr.w EnableFieldWindow
    rts
PulseWindowLinesEnd:
.ENDS

; Mode 10 combines the slower B timer and standard A.
.BANK 0 SLOT 0
.ORG $E791
.SECTION "RunMixedWaves" FORCE
RunMixedWaves:
    lda.w wLineDelayB
    dec a
    sta.w wLineDelayB
    cmp.b #$0B
    bcs RunMixedWavesAt12
    lda.w wLinePhaseB
    ora.b #$80
    bra RunMixedWavesAt24
RunMixedWavesAt12:
    lda.b #$0A
    sta.w wLineDelayB
    lda.w wLinePhaseB
    inc a
    and.b #$0F
    sta.w wLinePhaseB
    beq RunMixedWavesAt24
    ora.b #$80
RunMixedWavesAt24:
    jsr.w FillLinePhaseB
    jsr.w AdvanceLinePhaseA
    jsr.w EnableWaveB
    jsr.w EnableWaveA
    rts
RunMixedWavesEnd:
.ENDS

; Toggle the first bit of D6F3 and decrement the rotating
; phase every four ticks using FF:7058.
.BANK 0 SLOT 0
.ORG $E7C2
.SECTION "ReverseLinePhase" FORCE
ReverseLinePhase:
    lda.w wFieldOffset3X
    eor.b #$01
    sta.w wFieldOffset3X
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    and.b #$03
    beq ReverseLinePhaseAt1A
    lda.w wLinePhase
    ora.b #$80
    bra ReverseLinePhaseAt27
ReverseLinePhaseAt1A:
    lda.w wLinePhase
    dec a
    and.b #$0F
    sta.w wLinePhase
    beq ReverseLinePhaseAt27
    ora.b #$80
ReverseLinePhaseAt27:
    sta.w wLineEndA
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsA
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    clc
    adc.w #$D813
    sta.w wLineStartA
    lda.w wScrollPlaneY
    and.w #$000F
    asl a
    asl a
    tax
    ldy.w #$0000
ReverseLinePhaseLoop52:
    lda.w wScrollLowerX
    clc
    adc.w #$000C
    clc
    adc.l $FF7058,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    clc
    adc.l $FF7058,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    cpy.w #$0040
    bne ReverseLinePhaseLoop52
    sep #$20
    rts
ReverseLinePhaseEnd:
.ENDS

; Set channel 4 indirect mode 3 for the BG1 scroll pair.
.BANK 0 SLOT 0
.ORG $E842
.SECTION "EnableWaveB" FORCE
EnableWaveB:
    lda.b #$10
    trb.b dpPendingHdma
    lda.b #$43
    sta.l DMAP4
    lda.b #$0D
    sta.l BBAD4
    rep #$20
    lda.w #$D7B1
    sta.l A1TL4
    sep #$20
    lda.b #$7E
    sta.l A1B4
    sta.l DASB4
    lda.b #$10
    tsb.b dpPendingHdma
    rts
EnableWaveBEnd:
.ENDS

; Set channel 3 indirect mode 3 for the BG2 scroll pair.
.BANK 0 SLOT 0
.ORG $E86C
.SECTION "EnableWaveA" FORCE
EnableWaveA:
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$43
    sta.l DMAP3
    lda.b #$0F
    sta.l BBAD3
    rep #$20
    lda.w #$D780
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l A1B3
    sta.l DASB3
    lda.b #$08
    tsb.b dpPendingHdma
    rts
EnableWaveAEnd:
.ENDS

; Mode 0D uses a dedicated displacement set.
.BANK 0 SLOT 0
.ORG $E896
.SECTION "RunWaveD" FORCE
RunWaveD:
    jsr.w AdvanceWaveD
    jsr.w EnableWaveA
    rts
RunWaveDEnd:
.ENDS

; Four-tick phase and sixteen pairs from FF:70D8.
.BANK 0 SLOT 0
.ORG $E89D
.SECTION "AdvanceWaveD" FORCE
AdvanceWaveD:
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    and.b #$03
    beq AdvanceWaveDAt12
    lda.w wLinePhase
    ora.b #$80
    bra AdvanceWaveDAt1F
AdvanceWaveDAt12:
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq AdvanceWaveDAt1F
    ora.b #$80
AdvanceWaveDAt1F:
    sta.w wLineEndA
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsA
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    clc
    adc.w #$D813
    sta.w wLineStartA
    lda.w wScrollPlaneY
    and.w #$000F
    asl a
    asl a
    tax
    ldy.w #$0000
AdvanceWaveDLoop4A:
    lda.w wScrollLowerX
    clc
    adc.w #$000C
    clc
    adc.l $FF70D8,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    clc
    adc.l $FF70D8,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    cpy.w #$0040
    bne AdvanceWaveDLoop4A
    sep #$20
    rts
AdvanceWaveDEnd:
.ENDS

; Mode 0E selects the last displacement set.
.BANK 0 SLOT 0
.ORG $E915
.SECTION "RunWaveE" FORCE
RunWaveE:
    jsr.w AdvanceWaveE
    jsr.w EnableWaveA
    rts
RunWaveEEnd:
.ENDS

; Four-tick phase and sixteen pairs from FF:7298.
.BANK 0 SLOT 0
.ORG $E91C
.SECTION "AdvanceWaveE" FORCE
AdvanceWaveE:
    lda.w wLineDelay
    inc a
    sta.w wLineDelay
    and.b #$03
    beq AdvanceWaveEAt12
    lda.w wLinePhase
    ora.b #$80
    bra AdvanceWaveEAt1F
AdvanceWaveEAt12:
    lda.w wLinePhase
    inc a
    and.b #$0F
    sta.w wLinePhase
    beq AdvanceWaveEAt1F
    ora.b #$80
AdvanceWaveEAt1F:
    sta.w wLineEndA
    lda.b #$10
    sec
    sbc.w wLinePhase
    ora.b #$80
    sta.w wLineRunsA
    lda.w wLinePhase
    rep #$20
    and.w #$000F
    asl a
    asl a
    clc
    adc.w #$D813
    sta.w wLineStartA
    lda.w wScrollPlaneY
    and.w #$000F
    asl a
    asl a
    tax
    ldy.w #$0000
AdvanceWaveELoop4A:
    lda.w wScrollLowerX
    clc
    adc.w #$000C
    clc
    adc.l $FF7298,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    lda.w wScrollPlaneY
    clc
    adc.w #$000C
    clc
    adc.l $FF7298,x
    sta.w wLineValuesA,y
    iny
    iny
    inx
    inx
    cpy.w #$0040
    bne AdvanceWaveELoop4A
    sep #$20
    rts
AdvanceWaveEEnd:
.ENDS
