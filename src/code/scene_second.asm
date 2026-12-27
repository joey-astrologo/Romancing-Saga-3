; Split low and high VRAM data for Mode 7. Set the first
; two map addresses, copy the palette and start Y at 80.
.BANK 42 SLOT 0
.ORG $8F57
.SECTION "LoadSecondScene" FORCE
LoadSecondScene:
    sep #$20
    lda.b #$01
    sta.b eaMode
    lda.b #$62
    sta.l OBSEL
    lda.b #$00
    sta.b eaBlend
    lda.b #$00
    sta.b eaMath
    lda.b #$60
    sta.b eaMap1
    lda.b #$68
    sta.b eaMap2
    lda.b #$32
    sta.l BG12NBA
    lda.b #$00
    sta.l BG34NBA
    lda.b #$10
    sta.b eaBlend
    lda.b #$33
    sta.b eaMath
    lda.b #$FF
    sta.b eaFixedColor
    lda.b #$00
    sta.b eaLayers12
    lda.b #$00
    sta.b eaLayers34
    lda.b #$F0
    sta.b eaObjWindow
    lda.b #$00
    sta.b eaWindowLogic
    lda.b #$08
    sta.b eaObjLogic
    lda.b #$00
    sta.b eaMainWindow
    lda.b #$13
    sta.b eaSubWindow
    jsr.w ResetSceneWindows
    jsr.w EnableSceneWindows
    ldy.w #$52B6
    ldx.w #$7B80
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$0000
    ldy.w #$1000
    jsr.w SendSceneLowBytes
    ldx.w #$1000
    ldy.w #$1000
    jsr.w ClearSceneLow
    ldy.w #$52B6
    ldx.w #$7300
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$0000
    ldy.w #$1400
    jsr.w SendSceneHighBytes
    ldy.w #$52B6
    ldx.w #$5C00
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$2000
    ldy.w #$2000
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$5400
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$3000
    ldy.w #$2000
    jsr.w SendSceneScratch
    ldy.w #$52B6
    ldx.w #$8000
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$4000
    ldy.w #$2000
    jsr.w SendSceneScratch
    ldy.w #$421B
    ldx.w #$F000
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    ldx.w #$6000
    stx.w wEaVramWord
    ldx.w #$6000
    ldy.w #$0800
    jsr.w FillSceneWords
    ldy.w #$52B6
    ldx.w #$5200
    lda.b #$7E
    xba
    lda.b #$EA
    jsl.l TradeServiceTwo
    ldx.w #$6800
    ldy.w #$0800
    jsr.w SendSceneScratch
    ldx.w #$5000
    stx.b $06
    lda.b #$EA
    sta.b $08
    lda.b #$00
    xba
    lda.b #$FF
    jsr.w LoadSceneColors
    ldx.w #$0000
LoadSecondSceneLoop121:
    lda.l $EA5000,x
    sta.w wEaPalette,x
    inx
    cpx.w #$0200
    bne LoadSecondSceneLoop121
    rep #$20
    lda.w #$0050
    stz.b eaX1
    sta.b eaY1
    stz.b eaX2
    sta.b eaY2
    sep #$20
LoadSecondSceneEnd:
.ENDS

; Use channel three for main layers and four for BG3 Y.
; Wait 150 frames with main layers disabled.
.BANK 42 SLOT 0
.ORG $9094
.SECTION "PrepareSecondScene" FORCE
PrepareSecondScene:
    lda.b #$64
    sta.w wEaHDMA4
    lda.b #$13
    sta.w $35B0
    lda.b #$2E
    sta.w $35B1
    lda.b #$13
    sta.w $35B2
    lda.b #$01
    sta.w $35B3
    lda.b #$12
    sta.w $35B4
    stz.w $35B5
    lda.b #$00
    sta.l DMAP3
    lda.b #$2C
    sta.l BBAD3
    rep #$20
    lda.w #$35AF
    sta.l A1TL3
    sep #$20
    lda.b #$7E
    sta.l DASB3
    sta.l A1B3
    stz.w wEaBlockReady
    stz.b eaX3
    lda.b #$78
    sta.l BG3SC
    lda.b #$53
    sta.w $35B9
    lda.b #$00
    sta.w $35BA
    sta.w $35BB
    lda.b #$02
    sta.w $35BC
    lda.b #$10
    sta.w $35BD
    stz.w $35BE
    stz.w $35BF
    lda.b #$02
    sta.l $004340
    lda.b #$12
    sta.l $004341
    rep #$20
    lda.w #$35B9
    sta.l $004342
    sep #$20
    lda.b #$7E
    sta.l $004347
    sta.l $004344
    lda.w wEaHdma
    ora.b #$18
    sta.w wEaHdma
    jsr.w HideSceneObjects
    lda.b #$00
    sta.b eaSub
    sta.b eaMain
    sta.w $35B0
    sta.w $35B2
    lda.b #$01
    sta.b eaBrightness
    lda.b #$81
    sta.l NMITIMEN
    jsr.w WaitSceneFrame
    ldx.w #$0096
    jsr.w WaitSceneFrames
    lda.b #$13
    sta.b eaSub
    sta.b eaMain
    sta.w $35B0
    sta.w $35B2
    jmp.w RaiseSecondScene
PrepareSecondSceneEnd:
.ENDS

; Twenty-three angle, radius and speed entries.
.BANK 42 SLOT 0
.ORG $9158
.SECTION "SeedOrbitPoints" FORCE
SeedOrbitPoints:
    sep #$20
    stz.b eaSpritesLeft
    ldy.w #$0000
SeedOrbitPointsLoop07:
    lda.b eaSpritesLeft
    clc
    adc.b #$0B
    sta.b eaSpritesLeft
    sta.w wEaPointA,y
    jsr.w RollSceneRandom
    and.b #$7F
    sta.w $4F44,y
    jsr.w RollSceneRandom
    and.b #$03
    inc a
    sta.w wEaPointB,y
    iny
    iny
    cpy.w #$002E
    bne SeedOrbitPointsLoop07
    rts
SeedOrbitPointsEnd:
.ENDS

; Increase each angle and contract the radius at its own
; speed. Underflow wraps to 127.
.BANK 42 SLOT 0
.ORG $9182
.SECTION "DrawOrbitPoints" FORCE
DrawOrbitPoints:
    rep #$20
    lda.w wMovieCenterX
    and.w #$00FF
    sta.b $66
    lda.w wMovieCenterY
    and.w #$00FF
    sta.b $68
    sep #$20
    lda.b #$17
    sta.b eaSpritesLeft
    ldx.w #$0000
DrawOrbitPointsLoop1B:
    inc.w wEaPointA,x
    rep #$20
    lda.w wEaPointA,x
    and.w #$00FF
    asl a
    sta.b $06
    lda.w $4F44,x
    jsr.w ScaleSceneVector
    lda.b $66
    clc
    adc.b $06
    sta.b $06
    lda.b $68
    clc
    adc.b $0A
    sta.b $08
    sep #$20
    lda.b #$28
    sta.b $0A
    lda.w $4F44,x
    lsr a
    lsr a
    lsr a
    lsr a
    cmp.b #$04
    bcs DrawOrbitPointsAt50
    lda.b #$04
DrawOrbitPointsAt50:
    clc
    adc.b #$2C
    sta.b $0B
    stz.b $0C
    lda.b eaSpritesLeft
    clc
    adc.b #$50
    jsr.w SetSceneObject
    lda.w $4F44,x
    sec
    sbc.w wEaPointB,x
    sta.w $4F44,x
    bcs DrawOrbitPointsAt70
    lda.b #$7F
    sta.w $4F44,x
DrawOrbitPointsAt70:
    inx
    inx
    dec.b eaSpritesLeft
    bne DrawOrbitPointsLoop1B
    rts
DrawOrbitPointsEnd:
.ENDS

; Advance one row and reverse another, mark the 0100-byte
; 7800 upload ready.
.BANK 42 SLOT 0
.ORG $9219
.SECTION "ScrollMovieTiles" FORCE
ScrollMovieTiles:
    inc.w $52A9
    dec.w $52AA
    lda.b #$20
    sta.b $38
    ldx.w #$0000
    ldy.w #$0000
ScrollMovieTilesLoop10:
    lda.l $EA91F9,x
    sta.b $39
    inx
    lda.w $4A5C,y
    clc
    adc.b $39
    sta.w $4A5C,y
    lda.w $4ADC,y
    sec
    sbc.b $39
    sta.w $4ADC,y
    iny
    lda.b #$60
    sta.w $4A5C,y
    sta.w $4ADC,y
    lda.b #$00
    sta.w $4A1C,y
    sta.w $4A9C,y
    iny
    dec.b $38
    bne ScrollMovieTilesLoop10
    inc.w wEaBlockReady
    rts
ScrollMovieTilesEnd:
.ENDS

; Choose a map patch every eight ticks.
.BANK 42 SLOT 0
.ORG $925C
.SECTION "PatchSecondScene" FORCE
PatchSecondScene:
    phx
    ldx.w #$6E00
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    ldx.w #$6000
    lda.w wMovieTime
    lsr a
    lsr a
    lsr a
    jsr.w ApplySceneMapPatch
    plx
    rts
PatchSecondSceneEnd:
.ENDS

; Triangular red adjustment over 32 frames, two colors.
.BANK 42 SLOT 0
.ORG $9274
.SECTION "PulseMovieRed" FORCE
PulseMovieRed:
    rep #$20
    lda.l $EA503A
    sta.b $06
    sep #$20
    lda.w wZoomPulse
    inc a
    and.b #$1F
    sta.w wZoomPulse
    sta.b $38
    cmp.b #$10
    bcc PulseMovieRedAt20
    lda.b #$20
    sec
    sbc.b $38
    sta.b $38
PulseMovieRedAt20:
    ldx.w #$0000
    stx.b $39
    jsr.w AddSceneColor
    rep #$20
    sta.w $4053
    sta.w $406D
    sep #$20
    rts
PulseMovieRedEnd:
.ENDS

; Triangular 64-frame adjustment at CGRAM B0.
.BANK 42 SLOT 0
.ORG $92A7
.SECTION "PulseMoviePalette" FORCE
PulseMoviePalette:
    lda.w $52A2
    inc a
    and.b #$3F
    sta.w $52A2
    sta.b $38
    cmp.b #$20
    bcc PulseMoviePaletteAt16
    lda.b #$40
    sec
    sbc.b $38
    sta.b $38
PulseMoviePaletteAt16:
    ldx.w #$5160
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    lda.b #$B0
    sta.b $06
    lda.b #$10
    sta.b $07
    lda.b $38
    lsr a
    lsr a
    jsr.w LightenScenePalette
    rts
PulseMoviePaletteEnd:
.ENDS

; Rotate three color words once every four calls.
.BANK 42 SLOT 0
.ORG $92D6
.SECTION "RotateMovieTriplet" FORCE
RotateMovieTriplet:
    lda.w wMovieCounter
    inc a
    and.b #$03
    sta.w wMovieCounter
    bne RotateMovieTripletAt1F
    ldx.w $404F
    phx
    ldx.w $404D
    stx.w $404F
    ldx.w $404B
    stx.w $404D
    plx
    stx.w $404B
RotateMovieTripletAt1F:
    rts
RotateMovieTripletEnd:
.ENDS

; Shift twelve words up one slot every eighth call.
.BANK 42 SLOT 0
.ORG $92F6
.SECTION "ShiftMovieColors" FORCE
ShiftMovieColors:
    lda.w wMovieCounter
    inc a
    sta.w wMovieCounter
    and.b #$07
    bne ShiftMovieColorsAt21
    ldx.w #$0018
ShiftMovieColorsLoop0E:
    dex
    lda.w $4037,x
    sta.w $4039,x
    dex
    lda.w $4037,x
    sta.w $4039,x
    cpx.w #$0000
    bne ShiftMovieColorsLoop0E
ShiftMovieColorsAt21:
    rts
ShiftMovieColorsEnd:
.ENDS

; Cycle among four pairs of six-byte ray records.
.BANK 42 SLOT 0
.ORG $9348
.SECTION "SelectMovieRays" FORCE
SelectMovieRays:
    sep #$20
    lda.w wMoviePair
    inc a
    cmp.b #$04
    bcc SelectMovieRaysAt0C
    lda.b #$00
SelectMovieRaysAt0C:
    sta.w wMoviePair
    rep #$20
    and.w #$00FF
    sta.b $38
    asl a
    clc
    adc.b $38
    asl a
    asl a
    sta.b $48
    tax
    sep #$20
    stz.w wMovieSide
    jsr.w DrawMovieRay
    inx
    inx
    inx
    inx
    inx
    inx
    inc.w wMovieSide
    jsr.w DrawMovieRay
    rts
SelectMovieRaysEnd:
.ENDS

; Hide before the start tick, otherwise scale signed offsets
; about the center and draw a growing triangular window.
.BANK 42 SLOT 0
.ORG $937C
.SECTION "DrawMovieRay" FORCE
DrawMovieRay:
    rep #$20
    lda.l $EA9318,x
    cmp.w wMovieClock
    bcc DrawMovieRayAt19
    sep #$20
    phx
    lda.w wMovieSide
    jsr.w SelectSceneWindow
    jsr.w CloseSceneWindow
    plx
    rts
DrawMovieRayAt19:
    lda.w wMovieClock
    sec
    sbc.l $EA9318,x
    lsr a
    lsr a
    lsr a
    inc a
    sep #$20
    cmp.l $EA931D,x
    bcc DrawMovieRayAt31
    lda.l $EA931D,x
DrawMovieRayAt31:
    sta.b $4C
    rep #$20
    stz.b $3E
    lda.l $EA931A,x
    sta.b $3C
    sep #$20
    lda.b $3C
    bit.b #$80
    beq DrawMovieRayAt4A
    eor.b #$FF
    inc a
    inc.b $3E
DrawMovieRayAt4A:
    sta.b $3C
    lda.w wMovieZoom
    sta.l WRMPYA
    lda.b $3C
    sta.l WRMPYB
    lda.b $3D
    bit.b #$80
    beq DrawMovieRayAt64
    eor.b #$FF
    inc a
    inc.b $3F
DrawMovieRayAt64:
    sta.b $3D
    lda.l $004217
    sta.b $3C
    lda.b $3D
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $3D
    lda.b $3E
    beq DrawMovieRayAt87
    lda.b $3C
    eor.b #$FF
    inc a
    sta.b $3C
DrawMovieRayAt87:
    lda.b $3C
    clc
    adc.w wMovieCenterX
    sta.b $06
    lda.b $3F
    beq DrawMovieRayAt9A
    lda.b $3D
    eor.b #$FF
    inc a
    sta.b $3D
DrawMovieRayAt9A:
    lda.b $3D
    clc
    adc.w wMovieCenterY
    sta.b $07
    lda.b #$DC
    sta.b $0A
    lda.b $4C
    sta.b $0B
    lda.w wMovieSide
    sta.b $0C
    lda.l $EA931C,x
    phx
    jsr.w DrawSceneTriangle
    plx
    sep #$20
    rts
DrawMovieRayEnd:
.ENDS

; Place large sprites on an eight-pixel grid until FF.
.BANK 42 SLOT 0
.ORG $945C
.SECTION "DrawMovieGroup" FORCE
DrawMovieGroup:
    sep #$20
    lda.b #$01
    sta.b $0C
    lda.b #$32
    sta.b $44
    ldx.w #$0000
DrawMovieGroupLoop0D:
    lda.l $EA9437,x
    inx
    sta.b $0A
    lda.l $EA9437,x
    inx
    sta.b $0B
    lda.l $EA9437,x
    inx
    rep #$20
    and.w #$003F
    asl a
    asl a
    asl a
    clc
    adc.b $1A
    sta.b $06
    lda.l $EA9437,x
    inx
    and.w #$003F
    asl a
    asl a
    asl a
    clc
    adc.b $1C
    sta.b $08
    sep #$20
    phx
    lda.b $44
    jsr.w SetSceneObject
    plx
    inc.b $44
    lda.l $EA9437,x
    cmp.b #$FF
    bne DrawMovieGroupLoop0D
    rts
DrawMovieGroupEnd:
.ENDS

; Scroll the background with the object group. Increase
; brightness every eight ticks and continue color rotation.
.BANK 42 SLOT 0
.ORG $94BD
.SECTION "RaiseSecondScene" FORCE
RaiseSecondScene:
    ldx.w #$0000
    stx.b $1A
    ldx.w #$FFEC
    stx.b $1C
    lda.b #$A0
    sta.b $1E
    stz.b $22
RaiseSecondSceneLoop10:
    jsr.w WaitSceneFrame
    jsr.w DrawMovieGroup
    lda.b $22
    lsr a
    lsr a
    lsr a
    sta.b eaBrightness
    dec.b $1E
    lda.b $1E
    lsr a
    sta.b eaY1
    sta.b eaY2
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    eor.w #$FFFF
    inc a
    sta.b $1C
    sep #$20
    inc.b $22
    lda.b $22
    cmp.b #$7A
    bne RaiseSecondSceneLoop10
    stz.w wMovieCounter
    ldx.w #$0104
RaiseSecondSceneLoop43:
    jsr.w WaitSceneFrame
    phx
    jsr.w RotateMovieTriplet
    jsr.w DrawMovieGroup
    lda.b $1E
    beq RaiseSecondSceneAt68
    dec a
    sta.b $1E
    lsr a
    sta.b eaY1
    sta.b eaY2
    lsr a
    lsr a
    rep #$20
    and.w #$00FF
    eor.w #$FFFF
    inc a
    sta.b $1C
    sep #$20
RaiseSecondSceneAt68:
    plx
    dex
    bne RaiseSecondSceneLoop43
RaiseSecondSceneEnd:
.ENDS

; Shift colors then open horizontal bands. Pulse red and
; advance paired rays over the 192-step patch sequence.
.BANK 42 SLOT 0
.ORG $9529
.SECTION "OpenMovieWindows" FORCE
OpenMovieWindows:
    stz.w wMovieCounter
    stz.b $1E
OpenMovieWindowsLoop05:
    jsr.w WaitSceneFrame
    jsr.w ShiftMovieColors
    ldx.w #$503C
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    lda.b #$1E
    sta.b $06
    lda.b #$01
    sta.b $07
    lda.b $1E
    lsr a
    lsr a
    jsr.w LightenScenePalette
    lda.b $1E
    cmp.b #$50
    bcc OpenMovieWindowsAt5C
    sec
    sbc.b #$50
    asl a
    asl a
    asl a
    asl a
    sta.b $1F
    lda.b #$00
    jsr.w SelectSceneWindow
    jsr.w CloseSceneWindow
    rep #$20
    txa
    clc
    adc.w #$00D0
    tax
    sep #$20
    lda.b #$80
    sec
    sbc.b $1F
    bcs OpenMovieWindowsAt4D
    lda.b #$00
OpenMovieWindowsAt4D:
    sta.w $0000,x
    lda.b #$80
    clc
    adc.b $1F
    bcc OpenMovieWindowsAt59
    lda.b #$FF
OpenMovieWindowsAt59:
    sta.w $0001,x
OpenMovieWindowsAt5C:
    inc.b $1E
    lda.b $1E
    cmp.b #$60
    bne OpenMovieWindowsLoop05
    ldx.w #$0000
    stx.w wMovieClock
    stz.w wMoviePair
    lda.b #$80
    sta.w wMovieCenterX
    lda.b #$68
    sta.w wMovieCenterY
    lda.b #$FF
    sta.w wMovieZoom
    stz.w wMovieTime
    lda.b #$20
    sta.w wMovieCounter
PulseSecondScene:
    jsr.w WaitSceneFrame
    jsr.w PatchSecondScene
    jsr.w PulseMovieRed
    lda.w wMovieCounter
    beq OpenMovieWindowsAtA2
    lda.w wMovieCounter
    sec
    sbc.b #$02
    sta.w wMovieCounter
    lda.w wMovieCounter
    ora.b #$E0
    sta.b eaFixedColor
OpenMovieWindowsAtA2:
    ldx.w #$FFFF
    stx.w $4055
    jsr.w WaitSceneFrame
    ldx.w #$5294
    lda.w wMovieTime
    cmp.b #$48
    bcc OpenMovieWindowsAtB8
    ldx.w #$001F
OpenMovieWindowsAtB8:
    stx.w $4055
    lda.w wMovieCounter
    bne OpenMovieWindowsAtCE
    lda.b #$DF
    sta.b eaFixedColor
    jsr.w SelectMovieRays
    rep #$20
    inc.w wMovieClock
    sep #$20
OpenMovieWindowsAtCE:
    inc.w wMovieTime
    lda.w wMovieTime
    cmp.b #$C0
    bne PulseSecondScene
OpenMovieWindowsEnd:
.ENDS

; Mode 7 around (128,104). Derive the diagonal scale by
; dividing FFFF by zoom. Drift the center and draw two groups.
.BANK 42 SLOT 0
.ORG $9601
.SECTION "ZoomSecondScene" FORCE
ZoomSecondScene:
    lda.b #$07
    sta.b eaMode
    rep #$20
    lda.w #$0080
    sta.b eaCenterX
    lda.w #$0068
    sta.b eaCenterY
    sep #$20
    stz.w wMovieStep
    ldx.w #$0300
    stx.w wZoomVelocity
    ldx.w #$FF00
    stx.w wZoomFactor
    stz.w wZoomDividerX
    stz.w wZoomDividerY
    ldx.w #$FF6A
    stx.w $5297
    ldx.w #$FFEB
    stx.w $5299
    stz.w $529B
    ldx.w #$00DC
    stx.w $529D
    stz.w $529F
TickSecondZoom:
    jsr.w WaitSceneFrame
    ldx.w #$FFFF
    lda.w wMovieClock
    and.b #$01
    bne ZoomSecondSceneAt4F
    ldx.w #$001F
ZoomSecondSceneAt4F:
    stx.w $4055
    jsr.w PulseMovieRed
    jsr.w SelectMovieRays
    rep #$20
    inc.w wMovieClock
    lda.w wZoomFactor
    sec
    sbc.w wZoomVelocity
    sta.w wZoomFactor
    lda.w wZoomVelocity
    sec
    sbc.w #$000C
    sta.w wZoomVelocity
    cmp.w #$0100
    bcs ZoomSecondSceneAt7C
    lda.w #$0100
    sta.w wZoomVelocity
ZoomSecondSceneAt7C:
    sep #$20
    lda.w $5294
    sta.w wMovieZoom
    ldx.w #$FFFF
    stx.b $06
    lda.w wMovieZoom
    sta.b $0A
    stz.b $0B
    jsr.w DivideSceneWords
    ldx.b $06
    stx.b eaScaleX
    stx.b eaScaleY
    lda.w wZoomDividerX
    inc a
    and.b #$03
    sta.w wZoomDividerX
    bne ZoomSecondSceneAtAD
    lda.b #$FF
    sta.b eaX1High
    dec.b eaX1
    inc.w wMovieCenterX
ZoomSecondSceneAtAD:
    lda.w wZoomDividerY
    inc a
    and.b #$07
    sta.w wZoomDividerY
    bne ZoomSecondSceneAtBD
    inc.b eaY1
    dec.w wMovieCenterY
ZoomSecondSceneAtBD:
    ldx.w $5297
    stx.b $06
    ldx.w $5299
    stx.b $08
    lda.b #$24
    sta.b $0A
    stz.b $0B
    lda.b #$01
    sta.b $0C
    lda.b #$0A
    jsr.w SetSceneObject
    rep #$20
    lda.b $06
    pha
    clc
    adc.w #$0020
    sta.b $06
    sep #$20
    lda.b #$01
    sta.b $0B
    lda.b #$0B
    jsr.w SetSceneObject
    rep #$20
    lda.b $08
    clc
    adc.w #$0020
    sta.b $08
    sep #$20
    lda.b #$03
    sta.b $0B
    lda.b #$0C
    jsr.w SetSceneObject
    rep #$20
    pla
    sta.b $06
    sep #$20
    lda.b #$02
    sta.b $0B
    lda.b #$0D
    jsr.w SetSceneObject
    rep #$20
    inc.w $5297
    sep #$20
    lda.w $529B
    inc a
    sta.w $529B
    cmp.b #$05
    bcc ZoomSecondSceneAt12D
    rep #$20
    inc.w $5299
    sep #$20
    stz.w $529B
ZoomSecondSceneAt12D:
    jsr.w PulseMoviePalette
    ldx.w $529D
    stx.b $08
    lda.b #$01
    sta.b $0C
    ldx.w #$003C
    stx.b $06
    lda.b #$0E
    sta.b $44
    lda.b #$04
    sta.b $45
    lda.b #$02
    sta.b $46
    ldx.w #$0000
ZoomSecondSceneLoop14D:
    lda.l $EA94AD,x
    inx
    sta.b $0A
    lda.l $EA94AD,x
    inx
    sta.b $0B
    phx
    lda.b $44
    jsr.w SetSceneObject
    rep #$20
    lda.b $06
    clc
    adc.w #$0020
    sta.b $06
    sep #$20
    plx
    inc.b $44
    dec.b $45
    bne ZoomSecondSceneLoop14D
    rep #$20
    lda.b $08
    clc
    adc.w #$0020
    sta.b $08
    sep #$20
    ldy.w #$003C
    sty.b $06
    lda.b #$04
    sta.b $45
    dec.b $46
    bne ZoomSecondSceneLoop14D
    lda.w $529F
    inc a
    sta.w $529F
    cmp.b #$03
    bcc ZoomSecondSceneAt1A2
    stz.w $529F
    rep #$20
    dec.w $529D
    sep #$20
ZoomSecondSceneAt1A2:
    lda.w wMovieStep
    cmp.b #$8A
    bcc ZoomSecondSceneAt1C3
    ldx.w #$4B5C
    stx.b eaStream
    lda.b #$7E
    sta.b eaStreamBank
    lda.b #$20
    sta.b $06
    lda.b #$10
    sta.b $07
    lda.w wMovieStep
    sec
    sbc.b #$8A
    jsr.w LightenScenePalette
ZoomSecondSceneAt1C3:
    inc.w wMovieStep
    lda.w wMovieStep
    cmp.b #$AA
    beq CloseOrbitWindows
    brl TickSecondZoom
ZoomSecondSceneEnd:
.ENDS
