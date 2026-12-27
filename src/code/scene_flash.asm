; Choose between three map streams. Advance the active
; flash, enqueue its effect, then restart the delay counter.
.BANK 42 SLOT 0
.ORG $8903
.SECTION "TickSceneFlash" FORCE
TickSceneFlash:
    phx
    lda.w wEaSubstep
    bne TickSceneFlashAt09
    brl TickSceneFlashAt91
TickSceneFlashAt09:
    dec a
    pha
    ldx.w #$1E00
    lda.w wEaFlashKind
    beq TickSceneFlashAt1D
    ldx.w #$2020
    cmp.b #$01
    beq TickSceneFlashAt1D
    ldx.w #$2270
TickSceneFlashAt1D:
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    ldx.w #$7800
    pla
    jsr.w ApplySceneMapPatch
    lda.w wEaSubstep
    cmp.b #$02
    bne TickSceneFlashAt38
    lda.b #$07
    jsr.w FlashSceneFour
    bra TickSceneFlashAt81
TickSceneFlashAt38:
    cmp.b #$04
    bne TickSceneFlashAt6D
    lda.w wEaFlashIndex
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    lda.l $EA88EB,x
    cmp.b #$FF
    beq TickSceneFlashAt6D
    and.b #$01
    clc
    adc.b #$AF
    sta.b $38
    lda.w wEaFlashKind
    rep #$20
    and.w #$000F
    tax
    sep #$20
    lda.l $EA88FF,x
    xba
    lda.b $38
    jsr.w RequestSceneEffect
    bra TickSceneFlashAt81
TickSceneFlashAt6D:
    cmp.b #$05
    bcc TickSceneFlashAt81
    sec
    sbc.b #$05
    asl a
    sta.b $38
    lda.b #$0C
    sec
    sbc.b $38
    bcc TickSceneFlashAt81
    jsr.w FlashSceneLayers
TickSceneFlashAt81:
    lda.w wEaSubstep
    inc a
    sta.w wEaSubstep
    cmp.b #$14
    bne TickSceneFlashAtC9
    stz.w wEaSubstep
    bra TickSceneFlashAtC9
TickSceneFlashAt91:
    lda.w wEaStage
    inc a
    sta.w wEaStage
    cmp.b #$32
    bcc TickSceneFlashAtC9
    lda.w wEaFlashIndex
    rep #$20
    and.w #$00FF
    asl a
    tax
    sep #$20
    lda.l $EA88C7,x
    and.b #$03
    cmp.b #$03
    bne TickSceneFlashAtB4
    lda.b #$00
TickSceneFlashAtB4:
    sta.w wEaFlashKind
    lda.l $EA88C8,x
    sta.w wEaStage
    lda.b #$07
    jsr.w FlashScenePair
    inc.w wEaSubstep
    inc.w wEaFlashIndex
TickSceneFlashAtC9:
    plx
    rts
TickSceneFlashEnd:
.ENDS

; Lighten two palette ranges by A.
.BANK 42 SLOT 0
.ORG $89CE
.SECTION "FlashSceneLayers" FORCE
FlashSceneLayers:
    pha
    pha
    lda.b #$40
    sta.b $06
    lda.b #$40
    sta.b $07
    ldx.w #$1080
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    pla
    jsr.w LightenScenePalette
    lda.b #$C0
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$1180
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    pla
    jsr.w LightenScenePalette
    rts
FlashSceneLayersEnd:
.ENDS

; Lighten two colors at 7C.
.BANK 42 SLOT 0
.ORG $89FB
.SECTION "FlashScenePair" FORCE
FlashScenePair:
    pha
    lda.b #$7C
    sta.b $06
    lda.b #$02
    sta.b $07
    ldx.w #$10F8
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    pla
    jsr.w LightenScenePalette
    rts
FlashScenePairEnd:
.ENDS

; Lighten four colors at 48.
.BANK 42 SLOT 0
.ORG $8A12
.SECTION "FlashSceneFour" FORCE
FlashSceneFour:
    pha
    lda.b #$48
    sta.b $06
    lda.b #$04
    sta.b $07
    ldx.w #$1090
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    pla
    jsr.w LightenScenePalette
    rts
FlashSceneFourEnd:
.ENDS

; Dim the saved object colors at index 10.
.BANK 42 SLOT 0
.ORG $8A29
.SECTION "DimFirstSceneObjects" FORCE
DimFirstSceneObjects:
    pha
    lda.b #$10
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$4B1C
    stx.b eaStream
    lda.b #$7E
    sta.b eaStreamBank
    pla
    jsr.w DimScenePalette
    rts
DimFirstSceneObjectsEnd:
.ENDS

; Repeat a sixteen-element waveform. Advance one sample
; every four calls.
.BANK 42 SLOT 0
.ORG $8A50
.SECTION "ScrollSceneWave" FORCE
ScrollSceneWave:
    lda.w wEaWavePhase
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    tax
    sep #$20
    ldy.w #$0000
ScrollSceneWaveLoop10:
    lda.l $EA8A40,x
    sec
    sbc.b $0E
    sta.w wEaWave,y
    iny
    lda.b #$00
    sta.w wEaWave,y
    iny
    inx
    cpx.w #$0010
    bne ScrollSceneWaveAt2A
    ldx.w #$0000
ScrollSceneWaveAt2A:
    cpy.w #$0020
    bne ScrollSceneWaveLoop10
    lda.w wEaWavePhase
    inc a
    and.b #$3F
    sta.w wEaWavePhase
    rts
ScrollSceneWaveEnd:
.ENDS

; Fill the active vertical lines backwards with offsets
; from EB:E900 minus the supplied base.
.BANK 42 SLOT 0
.ORG $8A89
.SECTION "StretchSceneRaster" FORCE
StretchSceneRaster:
    lda.w wEaScanlines
    dec a
    rep #$20
    and.w #$00FF
    asl a
    tay
    sep #$20
    ldx.w #$0000
StretchSceneRasterLoop10:
    lda.l $EBE900,x
    sec
    sbc.b $0E
    sta.w wEaRaster,y
    lda.b #$00
    sta.w $35E2,y
    dey
    dey
    inx
    cpy.w #$FFFE
    bne StretchSceneRasterLoop10
    rts
StretchSceneRasterEnd:
.ENDS

; Select one of eight 64-byte rows, four ticks per row.
.BANK 42 SLOT 0
.ORG $8AB1
.SECTION "CycleSceneStrip" FORCE
CycleSceneStrip:
    lda.w wEaSpawnGroup
    lsr a
    lsr a
    cmp.b #$08
    bcc CycleSceneStripAt0A
    rts
CycleSceneStripAt0A:
    rep #$20
    and.w #$00FF
    asl a
    asl a
    asl a
    asl a
    asl a
    asl a
    tax
    sep #$20
    ldy.w #$0000
CycleSceneStripLoop1B:
    lda.l $D8EE00,x
    sta.w $40B9,y
    inx
    iny
    cpy.w #$0040
    bne CycleSceneStripLoop1B
    rts
CycleSceneStripEnd:
.ENDS

; Apply one patch at 7800, then rotate color pairs.
.BANK 42 SLOT 0
.ORG $8ADB
.SECTION "PatchSceneStrip" FORCE
PatchSceneStrip:
    pha
    ldx.w #$24A0
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    ldx.w #$7800
    pla
    jsr.w ApplySceneMapPatch
    jsr.w RotateSceneColors
    rts
PatchSceneStripEnd:
.ENDS

; Rotate three pairs within each of two palette ranges.
.BANK 42 SLOT 0
.ORG $8AF0
.SECTION "RotateSceneColors" FORCE
RotateSceneColors:
    lda.w wEaSubstep
    lsr a
    rep #$20
    and.w #$000F
    asl a
    tax
    sep #$20
    lda.b #$03
    sta.b $38
    ldy.w #$0000
RotateSceneColorsLoop14:
    lda.l $EA101A,x
    sta.w $4033,y
    lda.l $EA1012,x
    sta.w $402B,y
    inx
    iny
    lda.l $EA101A,x
    sta.w $4033,y
    lda.l $EA1012,x
    sta.w $402B,y
    inx
    iny
    cpx.w #$0006
    bne RotateSceneColorsAt3C
    ldx.w #$0000
RotateSceneColorsAt3C:
    dec.b $38
    bne RotateSceneColorsLoop14
    lda.w wEaSubstep
    inc a
    cmp.b #$06
    bcc RotateSceneColorsAt4A
    lda.b #$00
RotateSceneColorsAt4A:
    sta.w wEaSubstep
    rts
RotateSceneColorsEnd:
.ENDS

; Center an aperture on 127 for 224 lines.
.BANK 42 SLOT 0
.ORG $8B3E
.SECTION "FillSceneBand" FORCE
FillSceneBand:
    ldx.w #$0000
    sta.b $3A
    lda.b #$7F
    clc
    adc.b $3A
    sta.b $39
    lda.b #$7F
    sec
    sbc.b $3A
    sta.b $38
FillSceneBandLoop13:
    lda.b $38
    sta.w wEaEdges1,x
    inx
    lda.b $39
    sta.w wEaEdges1,x
    inx
    cpx.w #$01C0
    bne FillSceneBandLoop13
    rts
FillSceneBandEnd:
.ENDS

; Initialize forty points at staggered negative heights.
; The low bit of X is always zero.
.BANK 42 SLOT 0
.ORG $8B63
.SECTION "StartSceneFall" FORCE
StartSceneFall:
    sep #$20
    stz.b eaSpritesLeft
    ldy.w #$0000
StartSceneFallLoop07:
    lda.b eaSpritesLeft
    clc
    adc.b #$05
    sta.b eaSpritesLeft
    rep #$20
    and.w #$00FF
    eor.w #$FFFF
    inc a
    sta.w wEaPointA,y
    sep #$20
    jsr.w RollSceneRandom
    and.b #$FE
    sta.w wEaPointB,y
    iny
    iny
    cpy.w #$0050
    bne StartSceneFallLoop07
    rts
StartSceneFallEnd:
.ENDS

; Vary falling speed and tile with the index. Wrap to -8
; after crossing 251 from a nonnegative position.
.BANK 42 SLOT 0
.ORG $8B8F
.SECTION "TickSceneFall" FORCE
TickSceneFall:
    lda.b #$28
    sta.b eaSpritesLeft
    ldx.w #$0000
TickSceneFallLoop07:
    lda.w wEaPointB,x
    sta.b $06
    stz.b $07
    lda.w wEaPointA,x
    sta.b $08
    lda.w $4F44,x
    sta.b $09
    lda.b #$1A
    sta.b $0A
    lda.b eaSpritesLeft
    and.b #$01
    clc
    adc.b #$12
    sta.b $0B
    stz.b $0C
    lda.b eaSpritesLeft
    clc
    adc.b #$02
    jsr.w SetSceneObject
    lda.b eaSpritesLeft
    and.b #$03
    clc
    adc.b #$06
    adc.w wEaPointA,x
    sta.w wEaPointA,x
    lda.w $4F44,x
    adc.b #$00
    sta.w $4F44,x
    lda.w wEaPointA,x
    cmp.b #$FC
    bcc TickSceneFallAt5C
    lda.w $4F44,x
    and.b #$80
    bne TickSceneFallAt5C
    lda.b #$F8
    sta.w wEaPointA,x
    lda.b #$FF
    sta.w $4F44,x
TickSceneFallAt5C:
    inx
    inx
    dec.b eaSpritesLeft
    bne TickSceneFallLoop07
    rts
TickSceneFallEnd:
.ENDS

; Fade in over thirty frames, then drive the flash and
; alternate the layer offset on consecutive frames.
.BANK 42 SLOT 0
.ORG $8BF2
.SECTION "BeginFirstSequence" FORCE
BeginFirstSequence:
    jsr.w ClearSceneMotion
    stz.w wEaStage
BeginFirstSequenceLoop06:
    jsr.w WaitSceneFrame
    stz.w wEaSpawnGroup
    jsr.w DrawSceneActors
    inc.w wEaStage
    lda.w wEaStage
    lsr a
    sta.b eaBrightness
    lda.b eaBrightness
    cmp.b #$0F
    bne BeginFirstSequenceLoop06
    lda.b #$2B
    sta.w wEaStage
    stz.w wEaSubstep
    stz.w wEaFlashKind
    stz.w wEaFlashIndex
    ldx.w #$005A
BeginFirstSequenceLoop2F:
    phx
    jsr.w WaitSceneFrame
    stz.w wEaSpawnGroup
    jsr.w DrawSceneActors
    jsr.w WaitSceneFrame
    stz.w wEaSpawnGroup
    jsr.w DrawSceneActors
    jsr.w TickSceneFlash
    plx
    dex
    bne BeginFirstSequenceLoop2F
    stz.w wEaStage
    stz.w wEaSubstep
    stz.w wEaFlashKind
    stz.w wEaFlashIndex
    stz.w wEaWavePhase
    ldx.w #$00F0
BeginFirstSequenceLoop5B:
    phx
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    stz.w wEaSpawnGroup
    jsr.w DrawSceneActors
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    stz.w wEaSpawnGroup
    jsr.w DrawSceneActors
    jsr.w TickSceneFlash
    plx
    dex
    bne BeginFirstSequenceLoop5B
    lda.b #$F0
    sta.b $12
BeginFirstSequenceEnd:
.ENDS

; Reduce the window radius and transition color math
; halfway through the countdown.
.BANK 42 SLOT 0
.ORG $8C71
.SECTION "CloseFirstAperture" FORCE
CloseFirstAperture:
    jsr.w WaitSceneFrame
    lda.b $12
    cmp.b #$EE
    bcs CloseFirstApertureAt11
    sec
    sbc.b #$CE
    bcc CloseFirstApertureAt11
    jsr.w FlashSceneLayers
CloseFirstApertureAt11:
    jsr.w ToggleSceneOffset
    stz.w wEaSpawnGroup
    jsr.w DrawSceneActors
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    stz.w wEaSpawnGroup
    jsr.w DrawSceneActors
    ldx.w #$29FB
    lda.b $12
    sta.b eaPacket
    lda.b $12
    lsr a
    sta.b $07
    lda.b #$80
    sta.b eaPacketBank
    lda.b #$78
    sta.b $09
    jsr.w DrawSceneWindow
    dec.b $12
    jsr.w TickSceneFlash
    lda.b #$F0
    sec
    sbc.b $12
    lsr a
    lsr a
    cmp.b #$20
    bcs CloseFirstApertureAt53
    ora.b #$E0
    sta.b eaFixedColor
    bra CloseFirstApertureAt8B
CloseFirstApertureAt53:
    lda.b #$E0
    sta.b eaFixedColor
    lda.b #$02
    sta.b eaBlend
    lda.b #$01
    sta.b eaMath
    lda.b #$E0
    sta.b eaFixedColor
    lda.b #$17
    sta.b eaMain
    lda.b #$16
    sta.b eaSub
    lda.b #$20
    sta.b eaLayers12
    lda.b #$02
    sta.b eaObjWindow
    lda.b #$20
    sta.b $0E
    jsr.w SetSceneVertical
    lda.b #$38
    sta.b $0E
    jsr.w ScrollSceneWave
    lda.b $12
    sec
    sbc.b #$51
    bcc CloseFirstApertureAt8B
    jsr.w DimFirstSceneObjects
CloseFirstApertureAt8B:
    lda.b $12
    beq ScatterFirstSceneActors
    brl CloseFirstAperture
CloseFirstApertureEnd:
.ENDS

; Convert intact objects into motion slots. Distort
; the raster and contract a rotating 64-object grid.
.BANK 42 SLOT 0
.ORG $8D03
.SECTION "ScatterFirstSceneActors" FORCE
ScatterFirstSceneActors:
    lda.b #$00
    sta.b eaObjWindow
    stz.w wEaSpawnGroup
    stz.w wEaSpawnWait
ScatterFirstSceneActorsLoop0A:
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    jsr.w DrawSceneActors
    jsr.w UpdateSceneMotion
    jsr.w SpawnSceneParticles
    lda.b #$38
    sta.b $0E
    jsr.w ScrollSceneWave
    lda.w wEaSpawnGroup
    cmp.b #$28
    bne ScatterFirstSceneActorsLoop0A
    lda.b #$01
    sta.w wEaScanlines
ScatterFirstSceneActorsLoop2C:
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    jsr.w DrawSceneActors
    jsr.w UpdateSceneMotion
    jsr.w TickSceneFlash
    lda.b #$38
    sta.b $0E
    jsr.w ScrollSceneWave
    lda.b #$28
    sta.b $0E
    jsr.w StretchSceneRaster
    inc.w wEaScanlines
    lda.w wEaScanlines
    cmp.b #$B4
    bne ScatterFirstSceneActorsLoop2C
    lda.b #$08
    sta.b $44
    stz.b $45
    lda.b #$08
    sta.b $46
    stz.b $47
    lda.b #$40
    sta.b $68
ScatterFirstSceneActorsLoop63:
    stz.b $07
    lda.b $45
    sta.b eaPacket
    clc
    adc.b #$20
    sta.b $45
    stz.b $09
    lda.b $47
    sta.b eaPacketBank
    lda.b #$0A
    sta.b $0A
    lda.b #$08
    sta.b $0B
    lda.b #$01
    sta.b $0C
    lda.b $68
    jsr.w SetSceneObject
    inc.b $68
    dec.b $44
    bne ScatterFirstSceneActorsLoop63
    lda.b #$08
    sta.b $44
    stz.b $45
    lda.b $47
    clc
    adc.b #$20
    sta.b $47
    dec.b $46
    bne ScatterFirstSceneActorsLoop63
    stz.w wEaSpin
    stz.w $5292
    lda.b #$FA
    sta.w wEaRadius
    stz.b $12
ScatterFirstSceneActorsLoopA9:
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    jsr.w UpdateSceneMotion
    lda.w wEaRadius
    beq ScatterFirstSceneActorsAtEB
    lda.b #$80
    sta.b eaPacket
    lda.b #$86
    sta.b $07
    lda.w wEaRadius
    sta.b $0A
    lda.b #$03
    sta.b $0B
    lda.b #$FF
    sta.b $0C
    rep #$20
    lda.w wEaSpin
    jsr.w DrawSceneDiamond
    lda.w wEaSpin
    clc
    adc.w #$000A
    sta.w wEaSpin
    sep #$20
    lda.w wEaRadius
    sec
    sbc.b #$05
    sta.w wEaRadius
    bra ScatterFirstSceneActorsAtF4
ScatterFirstSceneActorsAtEB:
    stz.b eaLayers12
    stz.b eaLayers34
    stz.b eaMainWindow
    jsr.w HideSceneObjects
ScatterFirstSceneActorsAtF4:
    lda.b #$38
    sta.b $0E
    jsr.w ScrollSceneWave
    lda.b #$28
    sta.b $0E
    jsr.w StretchSceneRaster
    lda.b $12
    jsr.w DimFirstSceneObjects
    inc.w wEaScanlines
    inc.b $12
    lda.b $12
    cmp.b #$34
    bne ScatterFirstSceneActorsLoopA9
    lda.b #$16
    sta.b eaMain
    lda.b #$12
    sta.b eaSub
    lda.b #$04
    sta.b eaMath
    lda.b #$00
    sta.b eaLayers12
    lda.b #$03
    sta.b eaLayers34
    lda.b #$04
    sta.b eaMainWindow
    stz.w wEaStage
    stz.w wEaSubstep
    stz.w wEaSpawnGroup
ScatterFirstSceneActorsEnd:
.ENDS

; Open a band, cycle patches and shake the layers.
; Scroll the falling field, fade and disable NMI.
.BANK 42 SLOT 0
.ORG $8E36
.SECTION "FinishFirstSequence" FORCE
FinishFirstSequence:
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    jsr.w CycleSceneStrip
    lda.b #$00
    jsr.w PatchSceneStrip
    lda.w wEaStage
    sec
    sbc.b #$14
    bcs FinishFirstSequenceAt18
    lda.b #$00
FinishFirstSequenceAt18:
    lsr a
    jsr.w FillSceneBand
    inc.w wEaSpawnGroup
    inc.w wEaStage
    lda.w wEaStage
    cmp.b #$51
    bne FinishFirstSequence
    lda.b #$00
    sta.b eaLayers34
    lda.b #$00
    sta.b eaMainWindow
    stz.w wEaSubstep
    stz.w wEaStage
FinishFirstSequenceLoop37:
    jsr.w WaitSceneFrame
    jsr.w ToggleSceneOffset
    lda.w wEaStage
    inc a
    jsr.w PatchSceneStrip
    lda.w wEaSubstep
    inc a
    cmp.b #$06
    bcc FinishFirstSequenceAt51
    inc.w wEaStage
    lda.b #$00
FinishFirstSequenceAt51:
    sta.w wEaSubstep
    lda.w wEaStage
    cmp.b #$0C
    bne FinishFirstSequenceLoop37
    jsr.w StartSceneFall
    stz.b eaY2
    ldx.w #$0000
FinishFirstSequenceLoop63:
    jsr.w WaitSceneFrame
    phx
    lda.b #$0C
    jsr.w PatchSceneStrip
    plx
    lda.b #$FF
    sta.b eaY2High
    sta.b eaY3High
    lda.l $EA8F4E,x
    sta.b eaY2
    sta.b eaY3
    inx
    cpx.w #$0009
    bne FinishFirstSequenceLoop63
    lda.b #$1C
    sta.w wEaStage
FinishFirstSequenceLoop86:
    jsr.w WaitSceneFrame
    jsr.w TickSceneFall
    lda.b #$0C
    jsr.w RotateSceneColors
    rep #$20
    lda.b eaY2
    sec
    sbc.w #$0008
    sta.b eaY2
    sta.b eaY3
    sep #$20
    dec.w wEaStage
    bne FinishFirstSequenceLoop86
    jsr.w WaitSceneFrame
    ldx.w #$0000
    lda.b #$00
FinishFirstSequenceLoopAC:
    sta.w wEaMapBuffer,x
    inx
    sta.w wEaMapBuffer,x
    inx
    cpx.w #$0800
    bne FinishFirstSequenceLoopAC
    ldx.w #$7000
    stx.w wEaVramWord
    lda.b #$20
    sta.w wEaStage
FinishFirstSequenceLoopC4:
    jsr.w WaitSceneFrame
    jsr.w TickSceneFall
    lda.b #$0C
    jsr.w RotateSceneColors
    rep #$20
    lda.b eaY2
    sec
    sbc.w #$0008
    sta.b eaY2
    sep #$20
    dec.w wEaStage
    bne FinishFirstSequenceLoopC4
    lda.b #$78
    sta.w wEaStage
FinishFirstSequenceLoopE5:
    jsr.w WaitSceneFrame
    jsr.w TickSceneFall
    lda.b #$0C
    jsr.w RotateSceneColors
    lda.w wEaStage
    lsr a
    lsr a
    lsr a
    sta.b eaBrightness
    dec.w wEaStage
    lda.w wEaStage
    cmp.b #$03
    bne FinishFirstSequenceLoopE5
    jsr.w WaitSceneFrame
    stz.w wEaHdma
    jsr.w WaitSceneFrame
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    rts
FinishFirstSequenceEnd:
.ENDS
