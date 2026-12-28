; AA 32.0. Align the target center to 16 pixels, offset by height and stamp a map.
.BANK 1 SLOT 0
.ORG $82C3
.SECTION "FxStampAboveTarget" FORCE
FxStampAboveTarget:
    lda.w wC1TrackTarget,y
    jsr.w MeasureActorCenter
    rep #$20
    lda.w $0D64
    and.w #$00F0
    sec
    sbc.w #$0020
    lsr a
    lsr a
    lsr a
    sta.w $0D64
    lda.w $0D66
    and.w #$00F0
    sec
    sbc.w $0D68
    sec
    sbc.w #$0030
    asl a
    asl a
    clc
    adc.w $0D64
    sta.w wC1Param1
    sep #$20
    jsr.w StampEffectPattern
    jmp.w WaitPresentationFrame
FxStampAboveTargetEnd:
.ENDS

; AA 33.0. Clear party status bit 0800.
.BANK 1 SLOT 0
.ORG $82FC
.SECTION "FxClearActorStatus" FORCE
FxClearActorStatus:
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    lda.w $1140,x
    and.b #$F7
    sta.w $1140,x
    rts
FxClearActorStatusEnd:
.ENDS

; AA 34.0. Clear target flags on either side.
.BANK 1 SLOT 0
.ORG $8310
.SECTION "FxRetireTarget" FORCE
FxRetireTarget:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxRetireTargetAt11
    jsr.w LocatePartyImage
    ldx.w $0D64
    stz.w wC1PartyFlags,x
    rts
FxRetireTargetAt11:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    stz.w wC1EnemyFlags,x
    rts
FxRetireTargetEnd:
.ENDS

; AA 35.0. Clear vertical scroll.
.BANK 1 SLOT 0
.ORG $8333
.SECTION "FxSelectBg2PageZero" FORCE
FxSelectBg2PageZero:
    rep #$20
    lda.w #$0000
    sta.w wC1Bg2Y
    sep #$20
    rts
FxSelectBg2PageZeroEnd:
.ENDS

; AA 35.1. Set vertical scroll to 256.
.BANK 1 SLOT 0
.ORG $833E
.SECTION "FxSelectBg2PageOne" FORCE
FxSelectBg2PageOne:
    rep #$20
    lda.w #$0100
    sta.w wC1Bg2Y
    sep #$20
    rts
FxSelectBg2PageOneEnd:
.ENDS

; AA 35.2. Set vertical scroll to 512.
.BANK 1 SLOT 0
.ORG $8349
.SECTION "FxSelectBg2PageTwo" FORCE
FxSelectBg2PageTwo:
    rep #$20
    lda.w #$0200
    sta.w wC1Bg2Y
    sep #$20
    rts
FxSelectBg2PageTwoEnd:
.ENDS

; AA 35.3. Clear the map at 1C00.
.BANK 1 SLOT 0
.ORG $8354
.SECTION "FxClearSecondaryPage" FORCE
FxClearSecondaryPage:
    ldx.w #$1C00
    jmp.w ClearBattleMap
FxClearSecondaryPageEnd:
.ENDS

; AA 36.0. Subtract sixteen modulo 1024 from the angle and four from radius.
.BANK 1 SLOT 0
.ORG $835C
.SECTION "FxContractOrbit" FORCE
FxContractOrbit:
    rep #$20
    lda.w wC1TrackSigns,y
    clc
    adc.w #$FFF0
    and.w #$03FF
    sta.w wC1TrackSigns,y
    sep #$20
    lda.w wC1TrackAmplitude,y
    clc
    adc.b #$FC
    sta.w wC1TrackAmplitude,y
    rts
FxContractOrbitEnd:
.ENDS

; AA 37.0. Increase the number of four-line groups up to 64 and reduce values toward E0.
.BANK 1 SLOT 0
.ORG $8379
.SECTION "FxDimLines" FORCE
FxDimLines:
    lda.w wC1EffectScratch
    cmp.b #$40
    beq FxDimLinesAt0B
    inc a
    sta.w wC1EffectScratch
FxDimLinesAt0B:
    sta.w $0D6F
    ldx.w #$0100
FxDimLinesLoop11:
    lda.b #$04
    sta.w $0D70
FxDimLinesLoop16:
    lda.w $AB11,x
    cmp.b #$E0
    beq FxDimLinesAt20
    dec.w $AB11,x
FxDimLinesAt20:
    dex
    dec.w $0D70
    bne FxDimLinesLoop16
    dec.w $0D6F
    bne FxDimLinesLoop11
    rts
FxDimLinesEnd:
.ENDS

; AA 38.0. Select palette 8 plus actor index.
.BANK 1 SLOT 0
.ORG $83A9
.SECTION "FxBlendActor" FORCE
FxBlendActor:
    lda.w wC1TrackActor,y
    clc
    adc.b #$08
    jmp.w ApproachPalette
FxBlendActorEnd:
.ENDS

; AA 38.1. Copy the original actor colors from EC into the blend target.
.BANK 1 SLOT 0
.ORG $83B2
.SECTION "FxLoadActorBlendTarget" FORCE
FxLoadActorBlendTarget:
    phy
    lda.w wC1TrackActor,y
    jsr.w LocatePartyImage
    ldx.w $0D64
    rep #$20
    lda.w wC1PartyImage,x
    asl a
    asl a
    tax
    lda.l romFieldActors+$3,x
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    lda.b #$20
    sta.w $0D6F
    ldy.w #$0000
FxLoadActorBlendTargetLoop29:
    lda.l $EC8000,x
    sta.w wC1BlendTarget,y
    inx
    iny
    dec.w $0D6F
    bne FxLoadActorBlendTargetLoop29
    ply
    rts
FxLoadActorBlendTargetEnd:
.ENDS

; AA 39.0. Reset six work words and select Mode 7.
.BANK 1 SLOT 0
.ORG $83F1
.SECTION "FxStartMode7Sequence" FORCE
FxStartMode7Sequence:
    lda.b #$07
    sta.w wC1BgMode
    lda.b #$80
    sta.w wC1Mode7Select
    rep #$20
    stz.w wC1EffectScratch
    stz.w $0D82
    stz.w $0D84
    stz.w $0D86
    stz.w $0D88
    stz.w $0D8A
    sep #$20
    rts
FxStartMode7SequenceEnd:
.ENDS

; AA 39.1. Advance ten bytes after loading center, phase, radius and angular step.
.BANK 1 SLOT 0
.ORG $8412
.SECTION "FxLoadMode7Step" FORCE
FxLoadMode7Step:
    ldx.w wC1EffectScratch
    rep #$20
    stz.w $0D82
    lda.w #$0300
    sta.w wC1Mode7A
    sta.w wC1Mode7D
    lda.l PerspectiveSequence,x
    sta.w wC1Mode7X
    lda.l PerspectiveSequence+$2,x
    sta.w wC1Mode7Y
    lda.l PerspectiveSequence+$4,x
    sta.w $0D84
    stz.w $0D86
    lda.l PerspectiveSequence+$8,x
    sta.w $0D88
    sep #$20
    lda.l PerspectiveSequence+$6,x
    sta.w $0D8A
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    stx.w wC1EffectScratch
    rts
FxLoadMode7StepEnd:
.ENDS

; AA 39.2. Scale the diagonal coefficients from an E6 sample, orbit around (128,112)
; and offset BG1 by the resulting displacement.
.BANK 1 SLOT 0
.ORG $8459
.SECTION "FxOrbitMode7Center" FORCE
FxOrbitMode7Center:
    ldx.w $0D82
    lda.l romArcA,x
    sta.w wC1MathRight
    rep #$20
    lda.w #$0300
    sta.w wC1MathLeft
    sep #$20
    jsr.w MultiplyBattleWord
    rep #$20
    lda.w #$0300
    sec
    sbc.w $1056
    sta.w wC1Mode7A
    sta.w wC1Mode7D
    sep #$20
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    inx
    stx.w $0D82
    rep #$20
    lda.w #$0080
    sta.w wC1OrbitX
    lda.w #$0070
    sta.w wC1OrbitY
    lda.w $0D84
    sta.w wC1OrbitPhase
    lda.w $0D86
    sta.w $0D64
    sep #$20
    lda.w $0D8A
    sta.w $0D66
    lda.b #$F1
    sta.w $0D6C
    jsr.w RotateEllipse
    rep #$20
    lda.w #$0000
    sec
    sbc.w $0D68
    clc
    adc.w wC1Mode7X
    sta.w wC1Bg1X
    lda.w #$0000
    sec
    sbc.w $0D6A
    clc
    adc.w wC1Mode7Y
    sta.w wC1Bg1Y
    lda.w $0D86
    clc
    adc.w $0D88
    sta.w $0D86
    sep #$20
    rts
FxOrbitMode7CenterEnd:
.ENDS

; AA 3A.0. Initialize center, phase and radius on fourteen following tracks.
.BANK 1 SLOT 0
.ORG $854B
.SECTION "FxInitializeChildOrbits" FORCE
FxInitializeChildOrbits:
    phy
    ldx.w #$0000
FxInitializeChildOrbitsLoop04:
    lda.l OrbitChildren,x
    sta.w $ADCF,y
    rep #$20
    lda.w #$0080
    sta.w $ADC9,y
    lda.w #$0070
    sta.w $ADCB,y
    lda.l OrbitChildren+$1,x
    sta.w $ADCD,y
    tya
    clc
    adc.w #$001F
    tay
    sep #$20
    inx
    inx
    inx
    inx
    cpx.w #$0038
    bne FxInitializeChildOrbitsLoop04
    ply
    rts
FxInitializeChildOrbitsEnd:
.ENDS

; AA 3A.1. Add the fourth table byte to each child radius using carry.
.BANK 1 SLOT 0
.ORG $857E
.SECTION "FxAddChildRadii" FORCE
FxAddChildRadii:
    phy
    ldx.w #$0000
FxAddChildRadiiLoop04:
    lda.w $ADCF,y
    adc.l OrbitChildren+$3,x
    sta.w $ADCF,y
    rep #$20
    tya
    clc
    adc.w #$001F
    tay
    sep #$20
    inx
    inx
    inx
    inx
    cpx.w #$0038
    bne FxAddChildRadiiLoop04
    ply
    rts
FxAddChildRadiiEnd:
.ENDS

; AA 3A.2. Advance each child angle by its initial phase, preserving incoming carry.
.BANK 1 SLOT 0
.ORG $85A1
.SECTION "FxAddChildPhases" FORCE
FxAddChildPhases:
    phy
    ldx.w #$0000
    rep #$20
FxAddChildPhasesLoop06:
    lda.w $ADCD,y
    adc.l OrbitChildren+$1,x
    sta.w $ADCD,y
    tya
    clc
    adc.w #$001F
    tay
    inx
    inx
    inx
    inx
    cpx.w #$0038
    bne FxAddChildPhasesLoop06
    sep #$20
    ply
    rts
FxAddChildPhasesEnd:
.ENDS

; AA 3B.0. Subtract 232 steps with carry. Add BG2 X to each integer byte.
.BANK 1 SLOT 0
.ORG $85FE
.SECTION "FxStepHorizontalLines" FORCE
FxStepHorizontalLines:
    phy
    ldx.w #$0000
    ldy.w #$0000
    rep #$20
FxStepHorizontalLinesLoop09:
    lda.w wC1ScrollValue,x
    sbc.w wC1ScrollStep,x
    sta.w wC1ScrollValue,x
    xba
    and.w #$00FF
    clc
    adc.w wC1Bg2X
    sta.w wC1ScrollLines,y
    inx
    inx
    inx
    inx
    iny
    iny
    cpx.w #$03A0
    bne FxStepHorizontalLinesLoop09
    sep #$20
    ply
    rts
FxStepHorizontalLinesEnd:
.ENDS

; AA 3C.0. Decode image 013B to 8200, then prepare three palettes and an overlay.
.BANK 1 SLOT 0
.ORG $8632
.SECTION "FxPreparePicture13B" FORCE
FxPreparePicture13B:
    phy
    rep #$20
    lda.w #$013B
    sta.w wC1PortraitId
    lda.w #$8200
    sta.w wC1PortraitDest
    sep #$20
    jsr.w DecodePreparedPicture
    jsr.w PrimeThreePictureColors
    jsr.w BuildPictureOverlay
    rep #$20
    stz.w wC1EffectScratch
    stz.w $0D82
    sep #$20
    ply
    rts
FxPreparePicture13BEnd:
.ENDS

; AA 3C.1. Select 3E00 to 4400 and rewind the byte offset.
.BANK 1 SLOT 0
.ORG $8658
.SECTION "FxResetPictureBatch" FORCE
FxResetPictureBatch:
    lda.b #$7E
    sta.w wC1DmaBank
    rep #$20
    lda.w #$3E00
    sta.w wC1DmaSource
    lda.w #$4400
    sta.w wC1DmaVram
    stz.w $0D82
    sep #$20
    rts
FxResetPictureBatchEnd:
.ENDS

; AA 3C.2. Increment BG3 Y by four and blend 32 tiles at the saved offset.
.BANK 1 SLOT 0
.ORG $8671
.SECTION "FxScrollPictureBatch" FORCE
FxScrollPictureBatch:
    phy
    lda.w wC1Bg3Y
    clc
    adc.b #$04
    sta.w wC1Bg3Y
    ldx.w wC1EffectScratch
    ldy.w $0D82
    lda.b #$20
    jsr.w BlendPictureBatch
    sty.w $0D82
    ply
    rts
FxScrollPictureBatchEnd:
.ENDS

; AA 3C.3. Advance the mask by eight bytes and blend three palettes.
.BANK 1 SLOT 0
.ORG $868B
.SECTION "FxNextThreeColorMask" FORCE
FxNextThreeColorMask:
    rep #$20
    lda.w wC1EffectScratch
    clc
    adc.w #$0008
    sta.w wC1EffectScratch
    sep #$20
    jmp.w BlendThreePictureColors
FxNextThreeColorMaskEnd:
.ENDS

; AA 3D.0. Decode image 0136 to 8200 and prepare one palette.
.BANK 1 SLOT 0
.ORG $86A4
.SECTION "FxPreparePicture136" FORCE
FxPreparePicture136:
    phy
    rep #$20
    lda.w #$0136
    sta.w wC1PortraitId
    lda.w #$8200
    sta.w wC1PortraitDest
    sep #$20
    jsr.w DecodePreparedPicture
    jsr.w PrimePictureColor
    rep #$20
    stz.w wC1EffectScratch
    stz.w $0D82
    sep #$20
    ply
    rts
FxPreparePicture136End:
.ENDS

; AA 3D.1. Tail-enter overlay fill.
.BANK 1 SLOT 0
.ORG $86C7
.SECTION "FxDropPictureOverlay" FORCE
FxDropPictureOverlay:
    jmp.w FillPictureOverlay
FxDropPictureOverlayEnd:
.ENDS

; AA 3D.2. Transfer the complete picture.
.BANK 1 SLOT 0
.ORG $86CA
.SECTION "FxFinishPicture" FORCE
FxFinishPicture:
    jmp.w UploadFinishedPicture
FxFinishPictureEnd:
.ENDS

; AA 3D.3. Advance the mask by eight bytes and blend to a common target.
.BANK 1 SLOT 0
.ORG $86CD
.SECTION "FxNextOneColorMask" FORCE
FxNextOneColorMask:
    rep #$20
    lda.w wC1EffectScratch
    clc
    adc.w #$0008
    sta.w wC1EffectScratch
    sep #$20
    jmp.w BlendOnePictureColor
FxNextOneColorMaskEnd:
.ENDS

; AB 00.0. Write the second parameter to the low byte of pivot Y.
.BANK 1 SLOT 0
.ORG $86E2
.SECTION "FxSetPivotLow" FORCE
FxSetPivotLow:
    lda.w wC1Param2
    sta.w wC1TrackPivotY,y
    rts
FxSetPivotLowEnd:
.ENDS

; AB 00.1. Write its high byte instead.
.BANK 1 SLOT 0
.ORG $86E9
.SECTION "FxSetPivotHigh" FORCE
FxSetPivotHigh:
    lda.w wC1Param2
    sta.w $ADAD,y
    rts
FxSetPivotHighEnd:
.ENDS

; AB 01.0. Configure channel 6 for BG1 Y with two 112-line tables.
.BANK 1 SLOT 0
.ORG $86F6
.SECTION "FxPrepareSplitScroll" FORCE
FxPrepareSplitScroll:
    rep #$20
    stz.w wC1EffectScratch
    ldx.w #$0000
FxPrepareSplitScrollLoop08:
    stz.w wC1Hdma5Values,x
    inx
    inx
    cpx.w #$01C0
    bne FxPrepareSplitScrollLoop08
    sep #$20
    lda.b #$0E
    sta.l BBAD6
    lda.b #$42
    sta.l DMAP6
    lda.b #$7E
    sta.l A1B6
    sta.l DASB6
    rep #$20
    lda.w #$0C6F
    sta.l A1TL6
    sep #$20
    lda.b #$F0
    sta.w $0C6F
    sta.w $0C72
    ldx.w #$A806
    stx.w $0C70
    ldx.w #$A8E6
    stx.w $0C73
    stz.w $0C75
    lda.b #$40
    tsb.w wC1HdmaMask
    rts
FxPrepareSplitScrollEnd:
.ENDS

; AB 01.1. Accumulate opposite slopes in mirrored 56-line bands.
.BANK 1 SLOT 0
.ORG $8748
.SECTION "FxShapeSplitBands" FORCE
FxShapeSplitBands:
    phy
    rep #$20
    lda.w wC1TrackSigns,y
    and.w #$01FF
    tax
    lda.l romArcA,x
    and.w #$00FF
    asl a
    asl a
    sta.w $0D64
    stz.w $0D66
    stz.w $0D68
    stz.w $0D6A
    stz.w $0D6C
    ldx.w #$0070
    ldy.w #$0000
FxShapeSplitBandsLoop28:
    lda.w $0D66
    clc
    adc.w $0D64
    sta.w $0D66
    lda.w $0D68
    adc.w #$0000
    sta.w $0D68
    lda.w $0D67
    sta.w $A876,x
    sta.w $A956,x
    lda.w $0D6A
    sec
    sbc.w $0D64
    sta.w $0D6A
    lda.w $0D6C
    sbc.w #$0000
    sta.w $0D6C
    lda.w $0D6B
    sta.w wC1Hdma5Values,y
    sta.w $A8E6,y
    iny
    iny
    dex
    dex
    bne FxShapeSplitBandsLoop28
    sep #$20
    ply
    rts
FxShapeSplitBandsEnd:
.ENDS

; AB 01.2. Grow the center spans filled with FF1F by two per pass.
.BANK 1 SLOT 0
.ORG $87B2
.SECTION "FxCoverSplitBands" FORCE
FxCoverSplitBands:
    phy
    rep #$20
    ldx.w #$0070
    ldy.w #$0000
FxCoverSplitBandsLoop09:
    lda.w wC1EffectScratch
    sta.w $A26E,x
    sta.w $A34E,x
    eor.w #$FFFF
    inc a
    sta.w wC1ScrollLines,y
    sta.w $A2E0,y
    iny
    iny
    dex
    dex
    bne FxCoverSplitBandsLoop09
    inc.w wC1EffectScratch
    inc.w wC1EffectScratch
    lda.w wC1EffectScratch
    sta.w $0D6F
    ldx.w #$0070
    ldy.w #$0000
FxCoverSplitBandsLoop34:
    lda.w #$FF1F
    sta.w $A26E,x
    sta.w $A34E,x
    sta.w wC1ScrollLines,y
    sta.w $A2E0,y
    iny
    iny
    dex
    dex
    dec.w $0D6F
    bne FxCoverSplitBandsLoop34
    sep #$20
    ply
    rts
FxCoverSplitBandsEnd:
.ENDS

; AB 02.0. Sign extend parameter two and add to five actors on each side.
; Shift the fixed color rows with direction-dependent overlap handling.
.BANK 1 SLOT 0
.ORG $8804
.SECTION "FxShiftSceneY" FORCE
FxShiftSceneY:
    rep #$20
    lda.w wC1Param2
    and.w #$00FF
    bit.w #$0080
    beq FxShiftSceneYAt10
    ora.w #$FF00
FxShiftSceneYAt10:
    sta.w $0D64
    ldx.w #$0000
FxShiftSceneYLoop16:
    lda.w wC1EnemyY,x
    clc
    adc.w $0D64
    sta.w wC1EnemyY,x
    txa
    clc
    adc.w #$0024
    tax
    cpx.w #$00B4
    bne FxShiftSceneYLoop16
    ldx.w #$0000
FxShiftSceneYLoop2E:
    lda.w wC1PartyY,x
    clc
    adc.w $0D64
    sta.w wC1PartyY,x
    txa
    clc
    adc.w #$0013
    tax
    cpx.w #$005F
    bne FxShiftSceneYLoop2E
    sep #$20
    phy
    lda.w wC1Param2
    bit.b #$80
    bne FxShiftSceneYAt75
    rep #$20
    and.w #$00FF
    clc
    adc.w #$0100
    tax
    sep #$20
    phx
    ldy.w #$0100
FxShiftSceneYLoop5D:
    lda.w $AB11,y
    sta.w $AB11,x
    dex
    dey
    bne FxShiftSceneYLoop5D
    txy
    plx
FxShiftSceneYLoop69:
    lda.w $AB11,x
    sta.w $AB11,y
    dex
    dey
    bne FxShiftSceneYLoop69
    ply
    rts
FxShiftSceneYAt75:
    lda.b #$08
    clc
    adc.w wC1Param2
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    phx
    ldy.w #$0008
FxShiftSceneYLoop87:
    lda.w $AB0A,y
    sta.w $AB0A,x
    inx
    iny
    cpy.w #$0108
    bne FxShiftSceneYLoop87
    txy
    plx
FxShiftSceneYLoop96:
    lda.w $AB0A,x
    sta.w $AB0A,y
    inx
    iny
    cpy.w #$0110
    bne FxShiftSceneYLoop96
    ply
    rts
FxShiftSceneYEnd:
.ENDS

; AB 03.0. Clear upper HDMA flags and mode before loading a direct backdrop index.
.BANK 1 SLOT 0
.ORG $88AB
.SECTION "FxSwitchBackdrop" FORCE
FxSwitchBackdrop:
    phy
    lda.b #$FC
    trb.w wC1HdmaMask
    lda.b #$7F
    trb.w wC1BackdropMode
    lda.w wC1Param2
    sta.w wC1BackdropId
    jsr.w LoadSelectedBackdrop
    ply
    rts
FxSwitchBackdropEnd:
.ENDS

; AB 04.0. Use parameter two unless entry bit 3 forces 71.
.BANK 1 SLOT 0
.ORG $88C5
.SECTION "FxOverrideBg2Map" FORCE
FxOverrideBg2Map:
    lda.w wC1Param2
    sta.w wC1Bg2Map
    lda.w wC1EntryFlags
    bit.b #$08
    bne FxOverrideBg2MapAt0E
    rts
FxOverrideBg2MapAt0E:
    lda.b #$71
    sta.w wC1Bg2Map
    rts
FxOverrideBg2MapEnd:
.ENDS

; AB 04.1. Apply the same override to BG1.
.BANK 1 SLOT 0
.ORG $88D9
.SECTION "FxOverrideBg1Map" FORCE
FxOverrideBg1Map:
    lda.w wC1Param2
    sta.w wC1Bg1Map
    lda.w wC1EntryFlags
    bit.b #$08
    bne FxOverrideBg1MapAt0E
    rts
FxOverrideBg1MapAt0E:
    lda.b #$71
    sta.w wC1Bg1Map
    rts
FxOverrideBg1MapEnd:
.ENDS

; AB 05.0. Copy a 32-byte palette from E6:B000 into 0A40.
.BANK 1 SLOT 0
.ORG $88EF
.SECTION "FxLoadE6BlendTarget" FORCE
FxLoadE6BlendTarget:
    phy
    lda.w wC1Param2
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    ldy.w #$0000
FxLoadE6BlendTargetLoop12:
    lda.l $E6B000,x
    sta.w wC1BlendTarget,y
    inx
    inx
    iny
    iny
    cpy.w #$0020
    bne FxLoadE6BlendTargetLoop12
    sep #$20
    ply
    rts
FxLoadE6BlendTargetEnd:
.ENDS

; AB 06.0. Save the HDMA mask and temporarily clear channel 2.
.BANK 1 SLOT 0
.ORG $8919
.SECTION "FxSuspendBackdropHdma" FORCE
FxSuspendBackdropHdma:
    lda.w wC1HdmaMask
    sta.w $1059
    lda.b #$04
    trb.w wC1HdmaMask
    rts
FxSuspendBackdropHdmaEnd:
.ENDS

; AB 06.1. Restore the saved enable bit.
.BANK 1 SLOT 0
.ORG $8925
.SECTION "FxRestoreBackdropHdma" FORCE
FxRestoreBackdropHdma:
    lda.w $1059
    and.b #$04
    tsb.w wC1HdmaMask
    rts
FxRestoreBackdropHdmaEnd:
.ENDS

; AB 07.0. Use control mode 3 in quadrants one and two, otherwise mode 2.
.BANK 1 SLOT 0
.ORG $8930
.SECTION "FxSelectQuadrantMode" FORCE
FxSelectQuadrantMode:
    lda.w wC1TrackControl,y
    and.b #$FC
    ora.b #$02
    sta.w wC1TrackControl,y
    lda.w $ADAF,y
    and.b #$03
    cmp.b #$03
    bne FxSelectQuadrantModeAt14
    rts
FxSelectQuadrantModeAt14:
    cmp.b #$00
    bne FxSelectQuadrantModeAt19
    rts
FxSelectQuadrantModeAt19:
    lda.w wC1TrackControl,y
    ora.b #$03
    sta.w wC1TrackControl,y
    rts
FxSelectQuadrantModeEnd:
.ENDS

; AB 08.0. Copy parameter two to the actor ID.
.BANK 1 SLOT 0
.ORG $8956
.SECTION "FxReplaceActor" FORCE
FxReplaceActor:
    lda.w wC1Param2
    sta.w wC1TrackActor,y
    rts
FxReplaceActorEnd:
.ENDS

; AB 08.1. Copy direction and both step words to the next three tracks.
.BANK 1 SLOT 0
.ORG $895D
.SECTION "FxShareVelocity" FORCE
FxShareVelocity:
    rep #$20
    lda.w wC1TrackSigns,y
    sta.w $ADCD,y
    sta.w $ADEC,y
    sta.w $AE0B,y
    lda.w wC1TrackStepX,y
    sta.w $ADD0,y
    sta.w $ADEF,y
    sta.w $AE0E,y
    lda.w wC1TrackStepY,y
    sta.w $ADD2,y
    sta.w $ADF1,y
    sta.w $AE10,y
    sep #$20
    rts
FxShareVelocityEnd:
.ENDS

; AB 09.0. Replace bits 4 and 5 of enemy target flags.
.BANK 1 SLOT 0
.ORG $8988
.SECTION "FxSetEnemyDisplayMode" FORCE
FxSetEnemyDisplayMode:
    lda.w wC1TrackTarget,y
    bit.b #$80
    bne FxSetEnemyDisplayModeAt08
    rts
FxSetEnemyDisplayModeAt08:
    jsr.w LocateEnemyImage
    ldx.w $0D64
    lda.w wC1EnemyFlags,x
    and.b #$CF
    ora.w wC1Param2
    sta.w wC1EnemyFlags,x
    rts
FxSetEnemyDisplayModeEnd:
.ENDS

; AB 0A.0. Set first window to FF00 for 160 rows then FF80 for 64 rows in both copies.
.BANK 1 SLOT 0
.ORG $89A4
.SECTION "FxSplitWindowRows" FORCE
FxSplitWindowRows:
    rep #$20
    lda.w #$FF00
    ldx.w #$0000
FxSplitWindowRowsLoop08:
    sta.w wC1WindowRowsA,x
    sta.w wC1WindowRowsB,x
    inx
    inx
    inx
    inx
    cpx.w #$0280
    bne FxSplitWindowRowsLoop08
    lda.w #$FF80
FxSplitWindowRowsLoop1A:
    sta.w wC1WindowRowsA,x
    sta.w wC1WindowRowsB,x
    inx
    inx
    inx
    inx
    cpx.w #$0380
    bne FxSplitWindowRowsLoop1A
    sep #$20
    rts
FxSplitWindowRowsEnd:
.ENDS

; AB 0B.0. Start at 112.
.BANK 1 SLOT 0
.ORG $89D4
.SECTION "FxResetScrollDivisor" FORCE
FxResetScrollDivisor:
    lda.b #$70
    sta.w wC1EffectScratch
    rts
FxResetScrollDivisorEnd:
.ENDS

; AB 0B.1. Integrate 7000/divisor minus 0100, writing opposing rows until the high limit.
.BANK 1 SLOT 0
.ORG $89DA
.SECTION "FxStretchVerticalScroll" FORCE
FxStretchVerticalScroll:
    phy
    lda.b #$00
    sta.l WRDIVL
    lda.b #$70
    sta.l WRDIVH
    lda.w wC1EffectScratch
    clc
    adc.w wC1Param2
    sta.w wC1EffectScratch
    sta.l WRDIVB
    jsr.w WaitBattleMultiply
    jsr.w WaitBattleMultiply
    rep #$20
    lda.l RDDIVL
    sec
    sbc.w #$0100
    sta.w $0D64
    stz.w $0D66
    stz.w $0D68
    ldx.w #$00E2
    ldy.w #$00E0
FxStretchVerticalScrollLoop3A:
    lda.w $0D67
    bit.w #$0100
    bne FxStretchVerticalScrollAt64
    sta.w wC1ScrollLines,x
    eor.w #$FFFF
    sta.w wC1ScrollLines,y
    lda.w $0D66
    clc
    adc.w $0D64
    sta.w $0D66
    lda.w $0D68
    adc.w #$0000
    sta.w $0D68
    inx
    inx
    dey
    dey
    bne FxStretchVerticalScrollLoop3A
FxStretchVerticalScrollAt64:
    sep #$20
    ply
    rts
FxStretchVerticalScrollEnd:
.ENDS

; AB 0C.0. Clear the symmetric sweep count.
.BANK 1 SLOT 0
.ORG $8A46
.SECTION "FxResetColorSweep" FORCE
FxResetColorSweep:
    stz.w wC1EffectScratch
    rts
FxResetColorSweepEnd:
.ENDS

; AB 0C.1. Expand from the center by four rows, raising both sides toward FF.
.BANK 1 SLOT 0
.ORG $8A4A
.SECTION "FxBrightenCenter" FORCE
FxBrightenCenter:
    phy
    inc.w wC1EffectScratch
    inc.w wC1EffectScratch
    inc.w wC1EffectScratch
    inc.w wC1EffectScratch
    lda.w wC1EffectScratch
    sta.w $0D6F
    ldx.w #$0070
    ldy.w #$0071
FxBrightenCenterLoop19:
    lda.w wC1LineColor,x
    cmp.b #$FF
    beq FxBrightenCenterAt27
    inc a
    sta.w wC1LineColor,x
    sta.w wC1LineColor,y
FxBrightenCenterAt27:
    dex
    iny
    dec.w $0D6F
    beq FxBrightenCenterAt33
    cpx.w #$0000
    bne FxBrightenCenterLoop19
FxBrightenCenterAt33:
    ply
    rts
FxBrightenCenterEnd:
.ENDS
