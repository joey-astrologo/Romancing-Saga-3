; Coast wait completed without input. Start sound, fade,
; set up background and load the first text panel (805).
.BANK 63 SLOT 0
.ORG $3433
.SECTION "PlayLegend" FORCE
PlayLegend:
    lda.w wSoundCommand
    bne PlayLegend
    lda.b #$10
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundParam10
    lda.b #$48
    sta.w wSoundArgument
    jsl.l SubmitSoundCommand
WaitLegendStart:
    lda.w wSoundCommand
    bne WaitLegendStart
    lda.b #$80
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    lda.b #$FF
    sta.w wTitleSoundLevel
    jsl.l SubmitSoundCommand
WaitLegendVolume:
    lda.w wSoundCommand
    bne WaitLegendVolume
    lda.b #$8F
    sta.w wSoundCommand
    lda.b #$01
    sta.w wSoundArgument
    jsl.l SubmitSoundCommand
    jsr.w RaiseLegendFixedColor
    jsr.w LoadLegendBackdrop
    jsr.w InitializeLegendSpread
    jsr.w DrawLegendSpread
    jsr.w RunLegendSpread
    rep #$20
    lda.w #$0805
    sta.b dpEventArgument
    sep #$20
    jsr.w LoadLegendText
    jsr.w FadeFirstLegendPanel
    lda.b #$1E
    jsr.w WaitPresentationFrames
PlayLegendEnd:
.ENDS

; Enable scanline motion, change layers, draw 806 and
; cycle four sprite groups in two positions.
.BANK 63 SLOT 0
.ORG $3499
.SECTION "ShowSecondLegendPanel" FORCE
ShowSecondLegendPanel:
    lda.w wSoundCommand
    bne ShowSecondLegendPanel
    lda.b #$8F
    sta.w wSoundCommand
    lda.b #$00
    sta.w wSoundArgument
    jsl.l SubmitSoundCommand
    stz.w wLegendWavePhase
    jsr.w SetupLegendPan
    jsr.w ResetLegendWave
    jsr.w DarkenLegendFixed
    lda.b #$1E
    jsr.w WaitLegendWaves
    jsr.w BrightenSkyEntry
    jsr.w PanLegendSky
    lda.b #$3C
    jsr.w WaitLegendWaves
    stz.w wLegendColorPhase
    jsr.w BrightenLegendLayer
    jsr.w ShowLegendBurst
    lda.b #$3C
    jsr.w HoldLegendPanel
    rep #$20
    lda.w #$0806
    sta.b dpEventArgument
    sep #$20
    jsr.w LoadLegendText
    jsr.w ChangeLegendBackdrop
    jsr.w BrightenLegendBackdrop
    lda.b #$78
    jsr.w HoldLegendPanel
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    lda.b #$07
    sta.l TM
    jsr.w ApplyLegendWave
    jsr.w BrightenLegendEntry
    lda.b #$F0
    jsr.w HoldLegendPanel
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    lda.b #$17
    sta.l TM
    lda.b #$10
    sta.l TS
    lda.b #$03
    sta.l CGADSUB
    jsr.w ApplyLegendWave
    jsr.w ShowFirstLegendGroup
    jsr.w FadeInLegendGroup
    lda.b #$3C
    jsr.w HoldLegendPanel
    jsr.w ShowSecondLegendGroup
    jsr.w FadeInLegendGroup
    lda.b #$3C
    jsr.w HoldLegendPanel
    lda.b #$00
    sta.b $9C
    jsr.w FadeOutLegendGroup
    jsr.w ShowThirdLegendGroup
    jsr.w FadeInLegendGroup
    lda.b #$3C
    jsr.w HoldLegendPanel
    lda.b #$02
    sta.b $9C
    jsr.w FadeOutLegendGroup
    jsr.w ShowFourthLegendGroup
    jsr.w FadeInLegendGroup
    lda.b #$3C
    jsr.w HoldLegendPanel
    lda.b #$00
    sta.b $9C
    jsr.w FadeOutLegendGroup
    lda.b #$02
    sta.b $9C
    jsr.w FadeOutLegendGroup
    jsr.w RestoreLegendTiles
    jsr.w DarkenLegendBackdrop
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    lda.b #$02
    sta.l TM
    lda.b #$04
    sta.l TS
    lda.b #$22
    sta.l CGADSUB
    jsr.w ApplyLegendWave
    jsr.w DimLegendEntry
    jsr.w CycleLegendPalette
    jsr.w PollPresentationFrame
    lda.b #$02
    sta.l TM
ShowSecondLegendPanelEnd:
.ENDS

; Disable palette cycling and waves for 807. Restore
; waves for 808. Clear the advance flag for attract mode.
.BANK 63 SLOT 0
.ORG $3597
.SECTION "ShowLastLegendPanels" FORCE
ShowLastLegendPanels:
    lda.b #$00
    sta.l TS
    jsr.w ApplyLegendWave
    lda.b #$64
    jsr.w HoldLegendPanel
    jsr.w RampLegendOverlay
    lda.b #$FF
    sta.w wLegendColorPhase
    lda.b #$FF
    sta.w wLegendWavePhase
    jsr.w LoadOrbitBackdrop
    rep #$20
    lda.w #$0807
    sta.b dpEventArgument
    sep #$20
    jsr.w LoadLegendText
    jsr.w LightLegendEntry
    lda.b #$78
    jsr.w HoldLegendPanel
    jsr.w BrightenOrbitBackdrop
    lda.b #$78
    jsr.w HoldLegendPanel
    jsr.w InitializeOrbit
    jsr.w StartLegendOrbit
    lda.b #$A0
    jsr.w WaitLegendEffect
    jsr.w DimOrbitEntry
    lda.b #$1E
    jsr.w WaitLegendEffect
    jsr.w FadeOrbitBrightness
    stz.w wLegendWavePhase
    jsr.w SetupLegendReturn
    jsr.w ResetLegendWave
    rep #$20
    lda.w #$0808
    sta.b dpEventArgument
    sep #$20
    jsr.w LoadLegendText
    jsr.w BrightenSkyEntry
    lda.b #$3C
    jsr.w WaitLegendWaves
    jsr.w BrightenLegendLayer
    jsr.w ShowOffsetBurst
    lda.b #$5A
    jsr.w WaitLegendWaves
    jsr.w ReturnLegendSky
    jsl.l WaitForVBlank
    stz.b dpPendingHdma
    lda.b #$80
    sta.l INIDISP
    sta.b dpDisplayControl
    lda.b #$00
    sta.l HDMAEN
    sta.l TM
    sta.l TS
    sta.l CGWSEL
    sta.l CGADSUB
    lda.b #$00
    sta.l NMITIMEN
    stz.w wOpeningAdvance
    rtl
ShowLastLegendPanelsEnd:
.ENDS

; Layout A uses width, height and row-major tile words.
; Clip X and Y, honor FFFF skips and pack size bits.
.BANK 63 SLOT 0
.ORG $3640
.SECTION "BuildLegendObjects" FORCE
BuildLegendObjects:
    rep #$20
    and.w #$00FF
    asl a
    tax
    lda.l LegendObjectLayouts,x
    sta.b dpLegendObjectTable
    sep #$20
    lda.b #$FF
    sta.b dpLegendObjectBank
    ldy.w #$0000
    lda [dpLegendObjectTable],y
    sta.b dpLegendObjectWidth
    iny
    lda [dpLegendObjectTable],y
    sta.b dpLegendObjectRows
    iny
    rep #$20
    stz.b dpLegendDeltaY
    sep #$20
    ldx.b dpLegendObjectCursor
BeginLegendObjectRow:
    lda.b dpLegendObjectWidth
    sta.b dpLegendCellsLeft
    rep #$20
    stz.b dpLegendDeltaX
    sep #$20
BeginLegendObjectCell:
    rep #$20
    lda.b dpLegendObjectX
    clc
    adc.b dpLegendDeltaX
    cmp.w #$0100
    bcs AdvanceLegendObject
    sep #$20
    sta.w wOamShadow,x
    rep #$20
    lda [dpLegendObjectTable],y
    inc a
    beq AdvanceLegendObject
    lda.b dpLegendObjectY
    clc
    adc.b dpLegendDeltaY
    cmp.w #$FFF0
    bcc CheckLegendObjectY
    clc
    adc.w #$0100
CheckLegendObjectY:
    cmp.w #$0100
    bcs AdvanceLegendObject
    sep #$20
    sta.w $AD01,x
    rep #$20
    lda [dpLegendObjectTable],y
    and.w #$FDFF
    ora.b dpLegendObjectFlags
    sta.w wTitleCursorAttribute,x
    inx
    inx
    inx
    inx
    lda [dpLegendObjectTable],y
    xba
    sep #$20
    bit.b #$02
    beq NextLegendSizeBit
    lda.b $99
    ora ($9C)
    sta ($9C)
NextLegendSizeBit:
    asl.b $99
    asl.b $99
    lda.b $99
    bne AdvanceLegendObject
    lda.b #$02
    sta.b $99
    rep #$20
    inc.b $9C
AdvanceLegendObject:
    rep #$20
    lda.b dpLegendDeltaX
    clc
    adc.w #$0008
    sta.b dpLegendDeltaX
    sep #$20
    iny
    iny
    dec.b dpLegendCellsLeft
    bne BeginLegendObjectCell
    rep #$20
    lda.b dpLegendDeltaY
    clc
    adc.w #$0008
    sta.b dpLegendDeltaY
    sep #$20
    dec.b dpLegendObjectRows
    beq FinishLegendObjects
    jmp.w BeginLegendObjectRow
FinishLegendObjects:
    stx.b dpLegendObjectCursor
    rts
BuildLegendObjectsEnd:
.ENDS

; Decode EB:9B7B and queue 1000 bytes to VRAM 5000.
.BANK 63 SLOT 0
.ORG $4355
.SECTION "LoadLegendBackdrop" FORCE
LoadLegendBackdrop:
    jsr.w PollPresentationFrame
    lda.b #$52
    sta.l BG1SC
    lda.b #$01
    sta.l TM
    lda.b #$10
    sta.l TS
    lda.b #$02
    sta.l CGWSEL
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$FF
    sta.l COLDATA
    rep #$20
    lda.w #$9B7B
    sta.b dpPlaneStream
    sep #$20
    lda.b #$EB
    sta.b $98
    phy
    jsr.w UnpackFourPlanes
    ply
    ldx.b dpQueue0100Cursor
    lda.b #$80
    sta.b $00,x
    stz.b $08,x
    lda.b #$7F
    sta.b $05,x
    rep #$20
    lda.w #$5000
    sta.b $01,x
    lda.w #$0000
    sta.b $03,x
    lda.w #$1000
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    lda.w #$00F4
    sta.w wTitleBG1Y
    sep #$20
    jsr.w PollPresentationFrame
    lda.b #$01
    sta.l CGADSUB
    rts
LoadLegendBackdropEnd:
.ENDS

; Raise all three fixed channels one step per two frames.
.BANK 63 SLOT 0
.ORG $43C4
.SECTION "RaiseLegendFixedColor" FORCE
RaiseLegendFixedColor:
    jsr.w PollPresentationFrame
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$E0
RampLegendFixed:
    pha
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    pla
    inc a
    beq FinishLegendFixed
    sta.l COLDATA
    bra RampLegendFixed
FinishLegendFixed:
    rts
RaiseLegendFixedColorEnd:
.ENDS

; Repeat the fixed-color ramp with a palette step.
.BANK 63 SLOT 0
.ORG $43E7
.SECTION "FadeFirstLegendPanel" FORCE
FadeFirstLegendPanel:
    jsr.w LoadSpreadColors
    jsr.w PollPresentationFrame
    lda.b #$3F
    sta.l CGADSUB
    lda.b #$E0
    sta.l COLDATA
    lda.b #$E0
RampLegendFade:
    pha
    jsl.l RaiseObjectPalettes
    jsr.w PollPresentationFrame
    jsr.w PollPresentationFrame
    pla
    inc a
    beq FinishLegendFade
    sta.l COLDATA
    bra RampLegendFade
FinishLegendFade:
    jsr.w ClearLegendObjects
    jsr.w PollPresentationFrame
    rts
FadeFirstLegendPanelEnd:
.ENDS

; Return when cycling is disabled.
.BANK 63 SLOT 0
.ORG $4417
.SECTION "SkipLegendPalette" FORCE
SkipLegendPalette:
    rts
SkipLegendPaletteEnd:
.ENDS

; A 48-frame cycle, six palettes of sixteen colors each.
.BANK 63 SLOT 0
.ORG $4418
.SECTION "CycleLegendPalette" FORCE
CycleLegendPalette:
    lda.w wLegendColorPhase
    cmp.b #$FF
    beq SkipLegendPalette
    ldx.b dpQueue0100Cursor
    lda.w wLegendColorPhase
    inc a
    cmp.b #$30
    bcc SetLegendPhase
    lda.b #$00
SetLegendPhase:
    sta.w wLegendColorPhase
    rep #$20
    and.w #$00FF
    lsr a
    lsr a
    lsr a
    asl a
    asl a
    asl a
    asl a
    asl a
    clc
    adc.w #$0200
    sta.b $03,x
    sep #$20
    lda.b #$40
    sta.b $00,x
    stz.b $08,x
    lda.b #$EB
    sta.b $05,x
    rep #$20
    lda.w #$0060
    sta.b $01,x
    lda.w #$0020
    sta.b $06,x
    txa
    clc
    adc.w #$0008
    sta.b dpQueue0100Cursor
    sep #$20
    rts
CycleLegendPaletteEnd:
.ENDS

; Return when the wave phase is FF.
.BANK 63 SLOT 0
.ORG $476A
.SECTION "SkipLegendWave" FORCE
SkipLegendWave:
    rts
SkipLegendWaveEnd:
.ENDS

; Indirect channel 3 updates BG2 vertical scroll.
.BANK 63 SLOT 0
.ORG $476B
.SECTION "ApplyLegendWave" FORCE
ApplyLegendWave:
    lda.w wLegendWavePhase
    cmp.b #$FF
    beq SkipLegendWave
    jsr.w UpdateLegendWave
    lda.b #$08
    trb.b dpPendingHdma
    lda.b #$42
    sta.l DMAP3
    lda.b #$10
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
ApplyLegendWaveEnd:
.ENDS

; Shift the split one scanline per four frames.
; Build 32 scroll words from the lower four scroll bits.
.BANK 63 SLOT 0
.ORG $479F
.SECTION "UpdateLegendWave" FORCE
UpdateLegendWave:
    lda.w wLegendWaveTick
    inc a
    sta.w wLegendWaveTick
    and.b #$03
    beq AdvanceLegendWave
    lda.w wLegendWavePhase
    ora.b #$80
    bra SetLegendWaveTail
AdvanceLegendWave:
    lda.w wLegendWavePhase
    inc a
    and.b #$0F
    sta.w wLegendWavePhase
    beq SetLegendWaveTail
    ora.b #$80
SetLegendWaveTail:
    sta.w wLegendWaveTail
    lda.b #$10
    sec
    sbc.w wLegendWavePhase
    ora.b #$80
    sta.w wLegendHdma
    lda.w wLegendWavePhase
    rep #$20
    and.w #$000F
    asl a
    clc
    adc.w #$D813
    sta.w wLegendWavePointer
    lda.w wTitleBG3Y
    and.w #$000F
    asl a
    tax
    ldy.w #$0000
NextLegendScanline:
    lda.w wTitleBG3Y
    clc
    adc.w #$000C
    clc
    adc.l LegendWaveY,x
    sta.w wLegendWaveValues,y
    iny
    iny
    inx
    inx
    cpy.w #$0040
    bne NextLegendScanline
    sep #$20
    rts
UpdateLegendWaveEnd:
.ENDS

; Initialize sixteen segments and the zero terminator.
.BANK 63 SLOT 0
.ORG $4802
.SECTION "ResetLegendWave" FORCE
ResetLegendWave:
    stz.w wLegendWavePhase
    stz.w wLegendWaveTick
    lda.b #$10
    sta.b dpPlaneStream
    ldx.w #$0000
InitLegendSegment:
    lda.b #$90
    sta.w wLegendHdma,x
    inx
    rep #$20
    lda.w #$D813
    sta.w wLegendHdma,x
    sep #$20
    inx
    inx
    dec.b dpPlaneStream
    bne InitLegendSegment
    lda.b #$00
    sta.w wLegendHdma,x
    rts
ResetLegendWaveEnd:
.ENDS

; Count A frames polling input and maintaining channel 3.
.BANK 63 SLOT 0
.ORG $5372
.SECTION "WaitLegendWaves" FORCE
WaitLegendWaves:
    pha
    jsr.w PollPresentationFrame
    jsr.w ApplyLegendWave
    pla
    dec a
    bne WaitLegendWaves
    rts
WaitLegendWavesEnd:
.ENDS

; Count A effect steps, allowing skip at each frame.
.BANK 63 SLOT 0
.ORG $5387
.SECTION "WaitLegendEffect" FORCE
WaitLegendEffect:
    pha
    jsr.w RotateOrbitObjects
    jsr.w PollPresentationFrame
    pla
    dec a
    bne WaitLegendEffect
    rts
WaitLegendEffectEnd:
.ENDS
