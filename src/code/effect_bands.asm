; AA 14.0. Reset two independent byte offsets and reload both result counts.
.BANK 1 SLOT 0
.ORG $728B
.SECTION "FxResetResultCursors" FORCE
FxResetResultCursors:
    rep #$20
    stz.w wC1EffectScratch
    stz.w $0D82
    sep #$20
    lda.w wC1Results
    sta.w $0D84
    sta.w $0D85
    rts
FxResetResultCursorsEnd:
.ENDS

; AA 14.1. Hold the current PC for another frame if the transfer is busy. Otherwise
; map the next ordinary enemy and advance the first cursor cyclically.
.BANK 1 SLOT 0
.ORG $729F
.SECTION "FxMapNextResult" FORCE
FxMapNextResult:
    lda.w wC1Transfer
    and.b #$80
    beq FxMapNextResultAt10
    stz.w wC1CommandLength
    lda.b #$80
    sta.w wC1CommandFlags
    rts
FxMapNextResultAt10:
    phy
    ldx.w wC1EffectScratch
    lda.w wC1ResultTarget,x
    bit.b #$80
    beq FxMapNextResultAt4C
    jsr.w LocateEnemyImage
    ldy.w $0D64
    lda.w wC1EnemyLayout,y
    bit.b #$30
    bne FxMapNextResultAt4C
    lda.b #$24
    sta.w $0D67
    jsr.w MapEnemyBlocks
    ldx.w #$3A00
    stx.w wC1DmaSource
    ldx.w #$7C00
    stx.w wC1DmaVram
    ldx.w #$0400
    stx.w wC1DmaBytes
    lda.b #$7E
    sta.w wC1DmaBank
    lda.b #$80
    tsb.w wC1Transfer
FxMapNextResultAt4C:
    ply
    rep #$20
    lda.w wC1EffectScratch
    clc
    adc.w #$000E
    sta.w wC1EffectScratch
    sep #$20
    dec.w $0D84
    beq FxMapNextResultAt61
    rts
FxMapNextResultAt61:
    rep #$20
    stz.w wC1EffectScratch
    sep #$20
    lda.w wC1Results
    sta.w $0D84
    rts
FxMapNextResultEnd:
.ENDS

; AA 14.2. Use the second cursor to visit target right edges plus twelve pixels.
.BANK 1 SLOT 0
.ORG $730E
.SECTION "FxPositionNextResult" FORCE
FxPositionNextResult:
    ldx.w $0D82
    lda.w wC1ResultTarget,x
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    clc
    adc.w $0D6A
    clc
    adc.w #$000C
    sta.w wC1TrackX,y
    lda.w $0D66
    sta.w wC1TrackY,y
    lda.w $0D82
    clc
    adc.w #$000E
    sta.w $0D82
    sep #$20
    dec.w $0D85
    beq FxPositionNextResultAt31
    rts
FxPositionNextResultAt31:
    rep #$20
    stz.w $0D82
    sep #$20
    lda.w wC1Results
    sta.w $0D85
    rts
FxPositionNextResultEnd:
.ENDS

; AA 15.0. Save left and right anchors. Shift the upper half by one and lower by minus one.
.BANK 1 SLOT 0
.ORG $7351
.SECTION "FxSplitTargetRows" FORCE
FxSplitTargetRows:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w $0D6A
    sec
    sbc.w #$0010
    sta.w wC1SpanStartX
    lda.w $0D64
    clc
    adc.w $0D6A
    clc
    adc.w #$0010
    sta.w wC1SpanEndX
    lda.w $0D66
    sta.w wC1SpanStartY
    sta.w wC1SpanEndY
    lda.w $0D66
    sec
    sbc.w $0D68
    asl a
    tax
    lda.w #$0001
    sta.w $0D64
    sep #$20
    jsr.w ShiftHalfTarget
    rep #$20
    lda.w #$FFFF
    sta.w $0D64
    sep #$20
    bra ShiftHalfTarget
FxSplitTargetRowsEnd:
.ENDS

; AA 15.1. Reverse both shifts.
.BANK 1 SLOT 0
.ORG $739E
.SECTION "FxUnsplitTargetRows" FORCE
FxUnsplitTargetRows:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    sec
    sbc.w $0D68
    asl a
    tax
    lda.w #$FFFF
    sta.w $0D64
    sep #$20
    jsr.w ShiftHalfTarget
    rep #$20
    lda.w #$0001
    sta.w $0D64
FxUnsplitTargetRowsEnd:
.ENDS

; Add a word displacement to half the rows, leaving X on the next row.
.BANK 1 SLOT 0
.ORG $73C2
.SECTION "ShiftHalfTarget" FORCE
ShiftHalfTarget:
    rep #$20
    lda.w $0D68
    sta.w $0D6F
ShiftHalfTargetLoop08:
    lda.w wC1ScrollLines,x
    clc
    adc.w $0D64
    sta.w wC1ScrollLines,x
    inx
    inx
    dec.w $0D6F
    bne ShiftHalfTargetLoop08
    sep #$20
    rts
ShiftHalfTargetEnd:
.ENDS

; AA 16.0. Offset BG1 and BG2 vertically from positions half a turn apart.
.BANK 1 SLOT 0
.ORG $73E2
.SECTION "FxOrbitTwoLayers" FORCE
FxOrbitTwoLayers:
    rep #$20
    lda.w wC1TrackPivotX,y
    sta.w wC1OrbitX
    lda.w wC1TrackPivotY,y
    sta.w wC1OrbitY
    lda.w wC1TrackSigns,y
    sta.w $0D64
    sep #$20
    lda.w wC1TrackAmplitude,y
    sta.w $0D66
    jsr.w CalculateOrbit
    rep #$20
    lda.w #$0000
    sec
    sbc.w $0D6A
    clc
    adc.w #$0020
    sta.w wC1Bg1Y
    lda.w wC1TrackSigns,y
    clc
    adc.w #$0200
    sta.w $0D64
    sep #$20
    jsr.w CalculateOrbit
    rep #$20
    lda.w #$0000
    sec
    sbc.w $0D6A
    clc
    adc.w #$0020
    sta.w wC1Bg2Y
    sep #$20
    rts
FxOrbitTwoLayersEnd:
.ENDS

; AA 16.1. Zero horizontal scroll for both backgrounds.
.BANK 1 SLOT 0
.ORG $7433
.SECTION "FxClearHorizontalOrbit" FORCE
FxClearHorizontalOrbit:
    rep #$20
    stz.w wC1Bg1X
    stz.w wC1Bg2X
    sep #$20
    rts
FxClearHorizontalOrbitEnd:
.ENDS

; AA 17.0. Select E6:C282 and divisor nine.
.BANK 1 SLOT 0
.ORG $7446
.SECTION "FxSetNineStepBand" FORCE
FxSetNineStepBand:
    ldx.w #$C282
    lda.b #$09
    bra BuildTargetBand
FxSetNineStepBandEnd:
.ENDS

; AA 17.1. Select E6:C2A4 and divisor eight.
.BANK 1 SLOT 0
.ORG $744D
.SECTION "FxSetEightStepBand" FORCE
FxSetEightStepBand:
    ldx.w #$C2A4
    lda.b #$08
FxSetEightStepBandEnd:
.ENDS

; Center 32 fractional steps around target Y in a cleared array.
.BANK 1 SLOT 0
.ORG $7452
.SECTION "BuildTargetBand" FORCE
BuildTargetBand:
    sta.w wC1EffectScratch
    phy
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D66
    sec
    sbc.w #$0010
    asl a
    asl a
    tay
    phx
    lda.w #$0000
    ldx.w #$0000
BuildTargetBandLoop1D:
    sta.w wC1ScrollValue,x
    inx
    inx
    cpx.w #$0400
    bne BuildTargetBandLoop1D
    plx
    sep #$20
    lda.b #$20
    sta.w $0D6F
BuildTargetBandLoop2F:
    lda.l $E60002,x
    sta.l WRDIVH
    lda.b #$00
    sta.l WRDIVL
    lda.w wC1EffectScratch
    sta.l WRDIVB
    rep #$20
    lda.w #$0000
    sta.w wC1ScrollValue,y
    lda.l $004214
    sta.w wC1ScrollStep,y
    sep #$20
    inx
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne BuildTargetBandLoop2F
    ply
    rts
BuildTargetBandEnd:
.ENDS

; AA 17.2. Advance 256 values and output their high bytes as scroll words.
.BANK 1 SLOT 0
.ORG $74B3
.SECTION "FxAddBandSteps" FORCE
FxAddBandSteps:
    phy
    ldx.w #$0000
    ldy.w #$0000
    rep #$20
FxAddBandStepsLoop09:
    lda.w wC1ScrollValue,x
    clc
    adc.w wC1ScrollStep,x
    sta.w wC1ScrollValue,x
    xba
    and.w #$00FF
    sta.w wC1ScrollLines,y
    inx
    inx
    inx
    inx
    iny
    iny
    cpx.w #$0400
    bne FxAddBandStepsLoop09
    sep #$20
    ply
    rts
FxAddBandStepsEnd:
.ENDS

; AA 17.3. Reverse the integration and extract the same high bytes.
.BANK 1 SLOT 0
.ORG $74DC
.SECTION "FxRemoveBandSteps" FORCE
FxRemoveBandSteps:
    phy
    ldx.w #$0000
    ldy.w #$0000
    rep #$20
FxRemoveBandStepsLoop09:
    lda.w wC1ScrollValue,x
    sec
    sbc.w wC1ScrollStep,x
    sta.w wC1ScrollValue,x
    xba
    and.w #$00FF
    sta.w wC1ScrollLines,y
    inx
    inx
    inx
    inx
    iny
    iny
    cpx.w #$0400
    bne FxRemoveBandStepsLoop09
    sep #$20
    ply
    rts
FxRemoveBandStepsEnd:
.ENDS

; AA 18.0. Copy the target enemy palette to palette one.
.BANK 1 SLOT 0
.ORG $7509
.SECTION "FxCopyEnemyColors" FORCE
FxCopyEnemyColors:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxCopyEnemyColorsAt08
    rts
FxCopyEnemyColorsAt08:
    phy
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyPalette,x
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
FxCopyEnemyColorsLoop20:
    lda.w wC1Palette,x
    sta.w $CA20,y
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne FxCopyEnemyColorsLoop20
    sep #$20
    ply
    rts
FxCopyEnemyColorsEnd:
.ENDS

; AA 18.1. Complement the word at CA22.
.BANK 1 SLOT 0
.ORG $753C
.SECTION "FxInvertAccent" FORCE
FxInvertAccent:
    rep #$20
    lda.w $CA22
    eor.w #$FFFF
    sta.w $CA22
    sep #$20
    rts
FxInvertAccentEnd:
.ENDS

; AA 19.0. Save the actor center displaced by (-12,8) and set both endpoints there.
.BANK 1 SLOT 0
.ORG $7552
.SECTION "FxMarkActorOrigin" FORCE
FxMarkActorOrigin:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$000C
    sta.w wC1EffectScratch
    sta.w wC1SpanStartX
    sta.w wC1SpanEndX
    lda.w $0D66
    clc
    adc.w #$0008
    sta.w $0D82
    sta.w wC1SpanStartY
    sta.w wC1SpanEndY
    sep #$20
    rts
FxMarkActorOriginEnd:
.ENDS

; AA 19.1. Use the saved origin and current actor displacement.
.BANK 1 SLOT 0
.ORG $757D
.SECTION "FxSpanToActor" FORCE
FxSpanToActor:
    lda.w wC1TrackActor,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    sec
    sbc.w #$000C
    sta.w wC1SpanEndX
    lda.w $0D66
    clc
    adc.w #$0008
    sta.w wC1SpanEndY
    lda.w wC1EffectScratch
    sta.w wC1SpanStartX
    lda.w $0D82
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanToActorEnd:
.ENDS

; AA 19.2. Use the saved origin and track position.
.BANK 1 SLOT 0
.ORG $75A8
.SECTION "FxSpanToTrack" FORCE
FxSpanToTrack:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1SpanEndX
    lda.w wC1TrackY,y
    sta.w wC1SpanEndY
    lda.w wC1EffectScratch
    sta.w wC1SpanStartX
    lda.w $0D82
    sta.w wC1SpanStartY
    sep #$20
    rts
FxSpanToTrackEnd:
.ENDS

; AA 19.3. Save the track coordinates as a future origin.
.BANK 1 SLOT 0
.ORG $75C5
.SECTION "FxMarkTrackOrigin" FORCE
FxMarkTrackOrigin:
    rep #$20
    lda.w wC1TrackX,y
    sta.w wC1EffectScratch
    lda.w wC1TrackY,y
    sta.w $0D82
    sep #$20
    rts
FxMarkTrackOriginEnd:
.ENDS

; AA 1A.0. Move the target with both direction bits interpreted in reverse.
.BANK 1 SLOT 0
.ORG $75DA
.SECTION "FxReverseTargetStep" FORCE
FxReverseTargetStep:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxReverseTargetStepAt0A
    jmp.w FxReverseTargetStepAt2B
FxReverseTargetStepAt0A:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1TrackSigns,y
    pha
    bit.b #$01
    bne FxReverseTargetStepAt1D
    jsr.w RetreatEnemyX
    bra FxReverseTargetStepAt20
FxReverseTargetStepAt1D:
    jsr.w AdvanceEnemyX
FxReverseTargetStepAt20:
    pla
    bit.b #$02
    bne FxReverseTargetStepAt28
    jmp.w RetreatEnemyY
FxReverseTargetStepAt28:
    jmp.w AdvanceEnemyY
FxReverseTargetStepAt2B:
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w wC1TrackSigns,y
    pha
    bit.b #$01
    bne FxReverseTargetStepAt3E
    jsr.w RetreatPartyX
    bra FxReverseTargetStepAt41
FxReverseTargetStepAt3E:
    jsr.w AdvancePartyX
FxReverseTargetStepAt41:
    pla
    bit.b #$02
    bne FxReverseTargetStepAt49
    jmp.w RetreatPartyY
FxReverseTargetStepAt49:
    jmp.w AdvancePartyY
FxReverseTargetStepEnd:
.ENDS

; AA 1A.1. Reverse both track motion components.
.BANK 1 SLOT 0
.ORG $7626
.SECTION "FxReverseTrackStep" FORCE
FxReverseTrackStep:
    lda.w wC1TrackSigns,y
    pha
    bit.b #$01
    bne FxReverseTrackStepAt0D
    jsr.w RetreatTrackX
    bra FxReverseTrackStepAt10
FxReverseTrackStepAt0D:
    jsr.w AdvanceTrackX
FxReverseTrackStepAt10:
    pla
    bit.b #$02
    bne FxReverseTrackStepAt18
    jmp.w RetreatTrackY
FxReverseTrackStepAt18:
    jmp.w AdvanceTrackY
FxReverseTrackStepEnd:
.ENDS

; AA 1B.0. Increment both axes for BG2 and BG3, and advance the phase by eight modulo 1024.
.BANK 1 SLOT 0
.ORG $7643
.SECTION "FxDriftTwoLayers" FORCE
FxDriftTwoLayers:
    rep #$20
    inc.w wC1Bg2X
    inc.w wC1Bg2Y
    inc.w wC1Bg3X
    inc.w wC1Bg3Y
    lda.w $0D84
    clc
    adc.w #$0008
    sta.w $0D84
    cmp.w #$0400
    bne FxDriftTwoLayersAt20
    stz.w $0D84
FxDriftTwoLayersAt20:
    sep #$20
    rts
FxDriftTwoLayersEnd:
.ENDS

; AA 1C.0. Set Mode 7 with center (128,72). Build reciprocal scale rows in both copies
; and feed M7A/B and M7D/X through HDMA channels 1 and 3.
.BANK 1 SLOT 0
.ORG $7668
.SECTION "FxSetPerspectiveBands" FORCE
FxSetPerspectiveBands:
    phy
    stz.w wC1Mode7Select
    rep #$20
    lda.w #$0080
    sta.w wC1Mode7X
    lda.w #$0048
    sta.w wC1Mode7Y
    lda.w #$0100
    sta.w wC1Mode7A
    sta.w wC1Mode7D
    stz.w wC1Mode7C
    lda.w #$0080
    sta.w wC1EffectScratch
    sta.w $0D82
    ldx.w #$0000
FxSetPerspectiveBandsLoop2A:
    lda.w #$0000
    sta.w $8202,x
    sta.w $8A02,x
    lda.w #$0100
    sta.w wC1WindowRowsA,x
    sta.w wC1WindowRowsB,x
    lda.w #$0080
    sta.w $8602,x
    sta.w $8E02,x
    inx
    inx
    inx
    inx
    cpx.w #$0400
    bne FxSetPerspectiveBandsLoop2A
    lda.w #$0100
    ldy.w #$0000
FxSetPerspectiveBandsLoop54:
    sta.w $8300,y
    sta.w $8702,y
    sta.w $8B00,y
    sta.w $8F02,y
    iny
    iny
    iny
    iny
    cpy.w #$0040
    bne FxSetPerspectiveBandsLoop54
    rep #$20
    lda.w #$0014
    sta.w $0D64
    lda.w #$0100
    sta.w $0D66
    sep #$20
    ldy.w #$0100
FxSetPerspectiveBandsLoop7C:
    rep #$20
    lda.w #$FFFF
    sta.w wC1MathLeft
    lda.w $0D66
    clc
    adc.w $0D64
    sta.w $0D66
    sta.w wC1MathRight
    sep #$20
    jsr.w DividePresentationWords
    rep #$20
    lda.w wC1MathResult
    sta.w $8200,y
    sta.w $8A00,y
    sep #$20
    dey
    dey
    dey
    dey
    bne FxSetPerspectiveBandsLoop7C
    rep #$20
    lda.w #$0100
    sta.w $0D66
    sep #$20
    ldy.w #$0000
FxSetPerspectiveBandsLoopB6:
    rep #$20
    lda.w #$FFFF
    sta.w wC1MathLeft
    lda.w $0D66
    clc
    adc.w $0D64
    sta.w $0D66
    sta.w wC1MathRight
    sep #$20
    jsr.w DividePresentationWords
    rep #$20
    lda.w wC1MathResult
    sta.w $8340,y
    sta.w $8B40,y
    sep #$20
    iny
    iny
    iny
    iny
    cpy.w #$0240
    bne FxSetPerspectiveBandsLoopB6
    lda.b #$F2
    sta.w $0CA2
    sta.w $0CA5
    sta.w $0CA9
    sta.w $0CAC
    ldx.w #$8200
    stx.w $0CA3
    ldx.w #$83C8
    stx.w $0CA6
    stz.w $0CA8
    ldx.w #$8600
    stx.w $0CAA
    ldx.w #$87C8
    stx.w $0CAD
    stz.w $0CAF
    lda.b #$1B
    sta.l $004311
    lda.b #$1E
    sta.l BBAD3
    lda.b #$43
    sta.l $004310
    sta.l DMAP3
    lda.b #$7E
    sta.l $004314
    sta.l $004317
    sta.l A1B3
    sta.l DASB3
    rep #$20
    lda.w #$0CA2
    sta.l $004312
    lda.w #$0CA9
    sta.l A1TL3
    stz.w $0D60
    stz.w $0D5C
    stz.w $0D62
    sep #$20
    lda.b #$0A
    tsb.w wC1HdmaMask
    lda.b #$07
    sta.w wC1BgMode
    ply
    rts
FxSetPerspectiveBandsEnd:
.ENDS

; AA 1D.0. Feed BG3 horizontal scroll through fourteen 16-line indirect entries.
.BANK 1 SLOT 0
.ORG $77CD
.SECTION "FxSetFourteenBands" FORCE
FxSetFourteenBands:
    phy
    ldx.w #$A806
    stx.w $0D64
    ldx.w #$0000
    ldy.w #$0000
FxSetFourteenBandsLoop0D:
    lda.b #$10
    sta.w $0C6F,x
    rep #$20
    lda.w $0D64
    sta.w $0C70,x
    inc a
    inc a
    sta.w $0D64
    lda.w #$0000
    sta.w wC1Hdma5Values,y
    sep #$20
    iny
    iny
    inx
    inx
    inx
    cpx.w #$002A
    bne FxSetFourteenBandsLoop0D
    stz.w $0C6F,x
    ply
    lda.b #$11
    sta.l BBAD5
    lda.b #$42
    sta.l DMAP5
    lda.b #$7E
    sta.l A1B5
    sta.l DASB5
    rep #$20
    lda.w #$0C6F
    sta.l A1TL5
    sep #$20
    lda.b #$20
    tsb.w wC1HdmaMask
    rts
FxSetFourteenBandsEnd:
.ENDS

; AA 1D.1. Add the C1:7843 word increments to the fourteen offsets.
.BANK 1 SLOT 0
.ORG $7829
.SECTION "FxAdvanceFourteenBands" FORCE
FxAdvanceFourteenBands:
    rep #$20
    ldx.w #$0000
FxAdvanceFourteenBandsLoop05:
    lda.l BandIncrements,x
    clc
    adc.w wC1Hdma5Values,x
    sta.w wC1Hdma5Values,x
    inx
    inx
    cpx.w #$001C
    bne FxAdvanceFourteenBandsLoop05
    sep #$20
    rts
FxAdvanceFourteenBandsEnd:
.ENDS

; AA 1E.0. Zero the scale used by the mirrored window update.
.BANK 1 SLOT 0
.ORG $7867
.SECTION "FxResetWindowDistortion" FORCE
FxResetWindowDistortion:
    stz.w wC1EffectScratch
    rts
FxResetWindowDistortionEnd:
.ENDS

; AA 1E.1. Sample E6:BE40 in steps of four and apply opposing saturated offsets.
.BANK 1 SLOT 0
.ORG $786B
.SECTION "FxDistortWindowRows" FORCE
FxDistortWindowRows:
    phy
    inc.w wC1SwapA
    ldx.w #$0000
    jsr.w LocateWindowSlice
    stx.w $0D64
    rep #$20
    lda.w wC1WindowAY
    asl a
    asl a
    clc
    adc.w $0D64
    tax
    inc a
    inc a
    inc a
    inc a
    tay
    stz.w $0D64
    sep #$20
    lda.w wC1WindowARadius
    inc a
    sta.w $0D6F
    lda.w wC1EffectScratch
    sta.l WRMPYA
FxDistortWindowRowsLoop31:
    phx
    ldx.w $0D64
    lda.l $E6BE40,x
    sta.l WRMPYB
    inx
    inx
    inx
    inx
    stx.w $0D64
    plx
    lda.w $0000,x
    sec
    sbc.l $004217
    bcs FxDistortWindowRowsAt51
    lda.b #$00
FxDistortWindowRowsAt51:
    sta.w $0000,x
    lda.w $0001,x
    sec
    sbc.l $004217
    bcs FxDistortWindowRowsAt60
    lda.b #$00
FxDistortWindowRowsAt60:
    sta.w $0001,x
    lda.w $0000,y
    clc
    adc.l $004217
    bcc FxDistortWindowRowsAt6F
    lda.b #$FF
FxDistortWindowRowsAt6F:
    sta.w $0000,y
    lda.w $0001,y
    clc
    adc.l $004217
    bcc FxDistortWindowRowsAt7E
    lda.b #$FF
FxDistortWindowRowsAt7E:
    sta.w $0001,y
    dex
    dex
    dex
    dex
    iny
    iny
    iny
    iny
    dec.w $0D6F
    bne FxDistortWindowRowsLoop31
    inc.w wC1EffectScratch
    ply
    rts
FxDistortWindowRowsEnd:
.ENDS

; AA 1E.2. Fill mirrored reciprocal rows and enable channels 4 and 6
; for BG1 scroll and Mode 7 center coordinates.
.BANK 1 SLOT 0
.ORG $78FE
.SECTION "FxSetSplitPerspective" FORCE
FxSetSplitPerspective:
    phy
    stz.w wC1Mode7Select
    rep #$20
    lda.w #$0080
    sta.w wC1Mode7X
    lda.w #$0200
    sta.w wC1Mode7Y
    lda.w #$0100
    sta.w wC1Mode7A
    sta.w wC1Mode7D
    stz.w wC1Mode7C
    ldx.w #$0000
FxSetSplitPerspectiveLoop21:
    lda.w #$0080
    sta.w $9200,x
    lda.w #$0070
    sta.w $9202,x
    stz.w wC1ScrollLines,x
    stz.w $A202,x
    inx
    inx
    inx
    inx
    cpx.w #$0400
    bne FxSetSplitPerspectiveLoop21
    lda.w #$000A
    sta.w $0D64
    lda.w #$0100
    sta.w $0D66
    sep #$20
    ldy.w #$01D0
    ldx.w #$01D4
FxSetSplitPerspectiveLoop50:
    rep #$20
    lda.w #$FFFF
    sta.w wC1MathLeft
    lda.w $0D66
    clc
    adc.w $0D64
    sta.w $0D66
    sta.w wC1MathRight
    sep #$20
    jsr.w DividePresentationWords
    rep #$20
    lda.w wC1MathResult
    sta.w $8204,y
    sta.w $8A04,y
    sta.w $8200,x
    sta.w $8A00,x
    sta.w $8606,y
    sta.w $8E06,y
    sta.w $8602,x
    sta.w $8E02,x
    sep #$20
    inx
    inx
    inx
    inx
    dey
    dey
    dey
    dey
    bne FxSetSplitPerspectiveLoop50
    lda.b #$F8
    sta.w $0C68
    sta.w $0C6B
    stz.w $0C6E
    rep #$20
    lda.w #$A200
    sta.w $0C69
    lda.w #$A3E0
    sta.w $0C6C
    sep #$20
    lda.b #$0D
    sta.l $004341
    lda.b #$43
    sta.l $004340
    lda.b #$7E
    sta.l $004344
    sta.l $004347
    rep #$20
    lda.w #$0C68
    sta.l $004342
    sep #$20
    lda.b #$F8
    sta.w $0C61
    sta.w $0C64
    stz.w $0C67
    rep #$20
    lda.w #$9200
    sta.w $0C62
    lda.w #$93E0
    sta.w $0C65
    sep #$20
    lda.b #$1F
    sta.l BBAD6
    lda.b #$43
    sta.l DMAP6
    lda.b #$7E
    sta.l A1B6
    sta.l DASB6
    rep #$20
    lda.w #$0C61
    sta.l A1TL6
    sep #$20
    lda.b #$50
    tsb.w wC1HdmaMask
    lda.b #$07
    sta.w wC1BgMode
    ply
    rts
FxSetSplitPerspectiveEnd:
.ENDS

; AA 1E.3. At line 116 switch from (+4,+1) to (-4,-1) on both buffers.
.BANK 1 SLOT 0
.ORG $7A15
.SECTION "FxMovePerspectiveHalves" FORCE
FxMovePerspectiveHalves:
    rep #$20
    ldx.w #$0000
FxMovePerspectiveHalvesLoop05:
    lda.w $9200,x
    clc
    adc.w #$0004
    sta.w $9200,x
    inc.w $9202,x
    lda.w wC1ScrollLines,x
    clc
    adc.w #$0004
    sta.w wC1ScrollLines,x
    inc.w $A202,x
    inx
    inx
    inx
    inx
    cpx.w #$01D0
    bne FxMovePerspectiveHalvesLoop05
FxMovePerspectiveHalvesLoop28:
    lda.w $9200,x
    sec
    sbc.w #$0004
    sta.w $9200,x
    dec.w $9202,x
    lda.w wC1ScrollLines,x
    sec
    sbc.w #$0004
    sta.w wC1ScrollLines,x
    dec.w $A202,x
    inx
    inx
    inx
    inx
    cpx.w #$0400
    bne FxMovePerspectiveHalvesLoop28
    sep #$20
    rts
FxMovePerspectiveHalvesEnd:
.ENDS

; AA 1F.0. Update enemy palettes and all five party palettes except the selected target.
.BANK 1 SLOT 0
.ORG $7A6B
.SECTION "FxBlendExceptTarget" FORCE
FxBlendExceptTarget:
    lda.b #$05
    jsr.w ApproachPalette
    lda.b #$06
    jsr.w ApproachPalette
    lda.b #$07
    jsr.w ApproachPalette
    lda.b #$05
FxBlendExceptTargetLoop11:
    pha
    dec a
    cmp.w wC1TrackTarget,y
    beq FxBlendExceptTargetAt1E
    clc
    adc.b #$08
    jsr.w ApproachPalette
FxBlendExceptTargetAt1E:
    pla
    dec a
    bne FxBlendExceptTargetLoop11
    rts
FxBlendExceptTargetEnd:
.ENDS

; AA 1F.1. Use saved palettes 2 through 15 as successive blend targets.
.BANK 1 SLOT 0
.ORG $7A8E
.SECTION "FxBlendSavedColors" FORCE
FxBlendSavedColors:
    lda.b #$02
FxBlendSavedColorsLoop02:
    pha
    pha
    sta.w wC1Param2
    lda.b #$10
    sta.w wC1Param1
    jsr.w FxCopySavedPalette
    pla
    jsr.w ApproachPalette
    pla
    inc a
    cmp.b #$10
    bne FxBlendSavedColorsLoop02
    rts
FxBlendSavedColorsEnd:
.ENDS

; AA 1F.2. Clear display bit 4 on the other four party records.
.BANK 1 SLOT 0
.ORG $7AA8
.SECTION "FxIsolatePartyTarget" FORCE
FxIsolatePartyTarget:
    ldx.w #$0000
    stz.w $0D6F
FxIsolatePartyTargetLoop06:
    lda.w wC1TrackTarget,y
    cmp.w $0D6F
    beq FxIsolatePartyTargetAt16
    lda.w wC1PartyFlags,x
    and.b #$EF
    sta.w wC1PartyFlags,x
FxIsolatePartyTargetAt16:
    inc.w $0D6F
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    cpx.w #$005F
    bne FxIsolatePartyTargetLoop06
    rts
FxIsolatePartyTargetEnd:
.ENDS

; AA 1F.3. Set bit 4 for the first five records on each side.
.BANK 1 SLOT 0
.ORG $7AD1
.SECTION "FxShowBothSides" FORCE
FxShowBothSides:
    ldx.w #$0000
FxShowBothSidesLoop03:
    lda.w wC1PartyFlags,x
    ora.b #$10
    sta.w wC1PartyFlags,x
    rep #$20
    txa
    clc
    adc.w #$0013
    tax
    sep #$20
    cpx.w #$005F
    bne FxShowBothSidesLoop03
    ldx.w #$0000
FxShowBothSidesLoop1D:
    lda.w wC1EnemyFlags,x
    ora.b #$10
    sta.w wC1EnemyFlags,x
    rep #$20
    txa
    clc
    adc.w #$0024
    tax
    sep #$20
    cpx.w #$00B4
    bne FxShowBothSidesLoop1D
    rts
FxShowBothSidesEnd:
.ENDS
