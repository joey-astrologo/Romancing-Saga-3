; Contract two apertures at different radii around the
; same center while animating the orbit points.
.BANK 42 SLOT 0
.ORG $97D1
.SECTION "CloseOrbitWindows" FORCE
CloseOrbitWindows:
    jsr.w SeedOrbitPoints
    jsr.w WaitSceneFrame
    lda.b #$DF
    sta.b eaFixedColor
    stz.w wMovieStep
    lda.b #$E0
    sta.w wMovieSize
ShrinkOrbitRing:
    jsr.w WaitSceneFrame
    lda.b #$00
    jsr.w SelectSceneWindow
    lda.w wMovieSize
    sta.b $06
    lda.w wMovieSize
    sta.b $07
    lda.w wMovieCenterX
    sta.b $08
    lda.w wMovieCenterY
    sta.b $09
    jsr.w DrawSceneWindow
    lda.w wMovieSize
    sta.l WRMPYA
    lda.b #$F0
    sta.l WRMPYB
    nop
    nop
    nop
    nop
    lda.l $004217
    sta.b $1A
    lda.b #$01
    jsr.w SelectSceneWindow
    lda.b $1A
    sta.b $06
    lda.b $1A
    sta.b $07
    lda.w wMovieCenterX
    sta.b $08
    lda.w wMovieCenterY
    sta.b $09
    jsr.w DrawSceneWindow
    lda.w wMovieStep
    cmp.b #$1A
    bcs CloseOrbitWindowsAt6C
    jsr.w DrawOrbitPoints
CloseOrbitWindowsAt6C:
    lda.w wMovieSize
    sec
    sbc.b #$08
    sta.w wMovieSize
    inc.w wMovieStep
    lda.w wMovieStep
    cmp.b #$1D
    bne ShrinkOrbitRing
CloseOrbitWindowsEnd:
.ENDS

; Switch to Mode 2 with alternating map rows. Increase
; the size and angle of the rotating window.
.BANK 42 SLOT 0
.ORG $9850
.SECTION "ExpandMovieDiamond" FORCE
ExpandMovieDiamond:
    jsr.w WaitSceneFrame
    lda.w wEaHdma
    eor.b #$08
    sta.w wEaHdma
    lda.b #$10
    sta.b eaBlend
    lda.b #$33
    sta.b eaMath
    lda.b #$7F
    sta.b eaFixedColor
    lda.b #$00
    sta.b eaLayers12
    lda.b #$00
    sta.b eaLayers34
    lda.b #$A0
    sta.b eaObjWindow
    lda.b #$00
    sta.b eaWindowLogic
    lda.b #$00
    sta.b eaObjLogic
    lda.b #$00
    sta.b eaMainWindow
    lda.b #$13
    sta.b eaSubWindow
    lda.b #$02
    sta.b eaMode
    lda.b #$10
    sta.b eaMain
    ldx.w #$6800
    stx.w wEaVramWord
    lda.b #$10
    sta.b $38
    lda.b #$10
    sta.b $39
    ldx.w #$0000
ExpandMovieDiamondLoop4C:
    lda.b #$3C
    sta.w wEaMapBuffer,x
    inx
    lda.b #$34
    sta.w wEaMapBuffer,x
    sta.w $421D,x
    inx
    lda.b #$3D
    sta.w wEaMapBuffer,x
    inx
    inx
    dec.b $38
    bne ExpandMovieDiamondLoop4C
    lda.b #$10
    sta.b $38
ExpandMovieDiamondLoop6A:
    lda.b #$3E
    sta.w wEaMapBuffer,x
    inx
    lda.b #$34
    sta.w wEaMapBuffer,x
    sta.w $421D,x
    inx
    lda.b #$3F
    sta.w wEaMapBuffer,x
    inx
    inx
    dec.b $38
    bne ExpandMovieDiamondLoop6A
    lda.b #$10
    sta.b $38
    dec.b $39
    bne ExpandMovieDiamondLoop4C
    jsr.w DrawOrbitPoints
    stz.w wMovieStep
    lda.b #$0A
    sta.w wMovieSize
    lda.b #$10
    sta.w wMovieSpeed
    lda.b #$04
    sta.w wMovieAngle
GrowMovieMask:
    jsr.w WaitSceneFrame
    jsr.w DrawOrbitPoints
    lda.b #$01
    jsr.w SelectSceneWindow
    lda.w wMovieSize
    sta.b $06
    lda.w wMovieSize
    lsr a
    sta.b $07
    lda.w wMovieCenterX
    sta.b $08
    lda.w wMovieCenterY
    sta.b $09
    jsr.w DrawSceneWindow
    lda.w wMovieCenterX
    sta.b $06
    lda.w wMovieCenterY
    sta.b $07
    lda.w wMovieSpeed
    sta.b $0A
    lda.w wMovieAngle
    sta.b $0B
    lda.b #$FF
    sta.b $0C
    lda.b #$00
    jsr.w DrawSceneDiamond
    lda.w wMovieSpeed
    clc
    adc.b #$0E
    sta.w wMovieSpeed
    bcc ExpandMovieDiamondAtF4
    lda.b #$FF
    sta.w wMovieSpeed
    inc.w wMovieAngle
ExpandMovieDiamondAtF4:
    jsr.w PulseMoviePalette
    lda.w wMovieSize
    clc
    adc.b #$02
    sta.w wMovieSize
    inc.w wMovieStep
    lda.w wMovieStep
    ora.b #$80
    sta.b eaFixedColor
    lda.w wMovieStep
    cmp.b #$1E
    bne GrowMovieMask
    ldx.w #$0140
    lda.b #$14
    sta.b eaSpritesLeft
ExpandMovieDiamondLoop118:
    lda.b #$E0
    sta.w wEaObjectY,x
    inx
    inx
    inx
    inx
    dec.b eaSpritesLeft
    bne ExpandMovieDiamondLoop118
    lda.b #$FF
    sta.b eaFixedColor
    stz.w wMovieStep
    lda.b #$22
    sta.w wMovieSize
    asl.w wMovieAngle
    lda.b #$08
    sta.w $5294
    stz.w wMovieActivation
ExpandMovieDiamondEnd:
.ENDS

; Alternate windows. Stop adding the outer ring on
; radius overflow. Scroll the transfer block each cycle.
.BANK 42 SLOT 0
.ORG $998C
.SECTION "WidenMovieRing" FORCE
WidenMovieRing:
    jsr.w WaitSceneFrame
    lda.b #$10
    sta.b eaBlend
    lda.b #$33
    sta.b eaMath
    lda.b #$00
    sta.b eaLayers12
    lda.b #$A0
    sta.b eaObjWindow
    lda.b #$00
    sta.b eaWindowLogic
    lda.b #$00
    sta.b eaObjLogic
    lda.b #$10
    sta.b eaMain
    lda.b #$01
    jsr.w SelectSceneWindow
    lda.w wMovieSize
    sta.b $06
    lda.w wMovieSize
    sta.b $07
    lda.w wMovieCenterX
    sta.b $08
    lda.w wMovieCenterY
    sta.b $09
    jsr.w DrawSceneWindow
    lda.w wMovieSpeed
    cmp.b #$90
    bcc WidenMovieRingAt73
    lda.w wMovieCenterX
    sta.b $06
    lda.w wMovieCenterY
    sta.b $07
    lda.w wMovieSpeed
    sta.b $0A
    lda.w wMovieAngle
    lsr a
    sta.b $0B
    lda.b #$FF
    sta.b $0C
    lda.b #$00
    jsr.w DrawSceneDiamond
    lda.w wMovieAngle
    cmp.b #$03
    beq WidenMovieRingAt73
    dec.w wMovieAngle
    lda.w wMovieSpeed
    sec
    sbc.b #$06
    sta.w wMovieSpeed
WidenMovieRingAt73:
    lda.w wMovieSize
    clc
    adc.b #$02
    sta.w wMovieSize
    jsr.w ScrollMovieTiles
    jsr.w WaitSceneFrame
    lda.b #$10
    sta.b eaBlend
    lda.b #$02
    sta.b eaMath
    lda.b #$C0
    sta.b eaLayers12
    lda.b #$20
    sta.b eaObjWindow
    lda.b #$00
    sta.b eaWindowLogic
    lda.b #$00
    sta.b eaObjLogic
    lda.b #$12
    sta.b eaMain
    lda.b #$02
    sta.b eaMainWindow
    lda.b #$00
    jsr.w SelectSceneWindow
    lda.w wMovieSize
    sta.b $06
    lda.w wMovieSize
    sta.b $07
    lda.w wMovieCenterX
    sta.b $08
    lda.w wMovieCenterY
    sta.b $09
    jsr.w DrawSceneWindow
    lda.w wMovieActivation
    bne WidenMovieRingAtFB
    lda.w wMovieSize
    clc
    adc.w $5294
    bcc WidenMovieRingAtD1
    inc.w wMovieActivation
    bra WidenMovieRingAtFB
WidenMovieRingAtD1:
    lda.b #$01
    jsr.w SelectSceneWindow
    lda.w wMovieSize
    clc
    adc.w $5294
    sta.b $06
    lda.w wMovieSize
    clc
    adc.w $5294
    sta.b $07
    lda.w wMovieCenterX
    sta.b $08
    lda.w wMovieCenterY
    sta.b $09
    jsr.w DrawSceneWindow
    inc.w $5294
    inc.w $5294
WidenMovieRingAtFB:
    lda.w wMovieSize
    clc
    adc.b #$02
    sta.w wMovieSize
    lda.w wMovieSize
    cmp.b #$E6
    bcs FlashSecondScene
    brl WidenMovieRing
WidenMovieRingEnd:
.ENDS

; Raise two palette ranges in turn, with a 60-frame pause.
.BANK 42 SLOT 0
.ORG $9A9A
.SECTION "FlashSecondScene" FORCE
FlashSecondScene:
    stz.b eaBlend
    stz.w wMovieTime
FlashSecondSceneLoop05:
    jsr.w WaitSceneFrame
    lda.b #$A0
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$5140
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    lda.w wMovieTime
    lsr a
    cmp.b #$10
    bcc FlashSecondSceneAt27
    bit.b #$01
    beq FlashSecondSceneAt27
    lda.b #$20
FlashSecondSceneAt27:
    jsr.w LightenScenePalette
    inc.w wMovieTime
    lda.w wMovieTime
    cmp.b #$40
    bne FlashSecondSceneLoop05
    ldx.w #$003C
    jsr.w WaitSceneFrames
    stz.w wMovieTime
FlashSecondSceneLoop3D:
    jsr.w WaitSceneFrame
    lda.b #$B0
    sta.b $06
    lda.b #$10
    sta.b $07
    ldx.w #$5160
    stx.b eaStream
    lda.b #$EA
    sta.b eaStreamBank
    lda.w wMovieTime
    lsr a
    lsr a
    jsr.w LightenScenePalette
    inc.w wMovieTime
    lda.w wMovieTime
    cmp.b #$80
    bne FlashSecondSceneLoop3D
    brl LoadMovieWipe
FlashSecondSceneEnd:
.ENDS

; Upload the next map change every fourth call.
.BANK 42 SLOT 0
.ORG $9B00
.SECTION "PatchMovieWipe" FORCE
PatchMovieWipe:
    phx
    lda.w wMovieTick
    inc a
    sta.w wMovieTick
    cmp.b #$04
    bcc PatchMovieWipeAt24
    stz.w wMovieTick
    ldx.w #$9800
    stx.b eaStream
    lda.b #$D8
    sta.b eaStreamBank
    ldx.w #$7000
    lda.w wMovieTime
    jsr.w ApplySceneMapPatch
    inc.w wMovieTime
PatchMovieWipeAt24:
    plx
    rts
PatchMovieWipeEnd:
.ENDS

; Toggle bit zero of the first two vertical offsets.
.BANK 42 SLOT 0
.ORG $9B26
.SECTION "ShakeMovieBackdrop" FORCE
ShakeMovieBackdrop:
    sep #$20
    lda.b eaY1
    and.b #$FE
    sta.b $38
    lda.b eaY1
    inc a
    and.b #$01
    ora.b $38
    sta.b eaY1
    sta.b eaY2
    rts
ShakeMovieBackdropEnd:
.ENDS

; Fill 224 pairs. Accumulate a varying step and switch
; edge handling when the byte position wraps.
.BANK 42 SLOT 0
.ORG $9B3A
.SECTION "DrawSlopedWindow" FORCE
DrawSlopedWindow:
    php
    sep #$20
    jsr.w SelectSceneWindow
    lda.w wMovieCounter
    asl a
    sta.b $38
    stz.b $3D
    lda.w wMovieCounter
    and.b #$80
    beq DrawSlopedWindowAt17
    inc.b $3D
DrawSlopedWindowAt17:
    stz.b $39
    stz.b $3A
    stz.b $3C
    lda.b #$E0
    sta.b $3B
DrawSlopedWindowLoop21:
    lda.b $3D
    beq DrawSlopedWindowAt49
    stz.w $0000,x
    lda.b #$FF
    sta.w $0001,x
    lda.b $3B
    and.b #$01
    clc
    adc.b $3C
    sta.b $3C
    lda.b $3A
    clc
    adc.b $3C
    sta.b $3A
    bcc DrawSlopedWindowAt7B
    stz.b $3A
    inc.b $38
    bne DrawSlopedWindowAt7B
    stz.b $3D
    bra DrawSlopedWindowAt7B
DrawSlopedWindowAt49:
    lda.b $39
    beq DrawSlopedWindowAt57
    stz.w $0001,x
    lda.b #$FF
    sta.w $0000,x
    bra DrawSlopedWindowAt7B
DrawSlopedWindowAt57:
    lda.b $38
    sta.w $0000,x
    lda.b #$FF
    sta.w $0001,x
    lda.b $3B
    and.b #$01
    clc
    adc.b $3C
    sta.b $3C
    lda.b $3A
    clc
    adc.b $3C
    sta.b $3A
    bcc DrawSlopedWindowAt7B
    stz.b $3A
    inc.b $38
    bne DrawSlopedWindowAt7B
    inc.b $39
DrawSlopedWindowAt7B:
    inx
    inx
    dec.b $3B
    bne DrawSlopedWindowLoop21
    plp
    rts
DrawSlopedWindowEnd:
.ENDS

; Fade the saved range as five selected colors brighten,
; then fill the interior with a rising gray.
.BANK 42 SLOT 0
.ORG $9BBD
.SECTION "WashMovieColors" FORCE
WashMovieColors:
    lda.w wMovieLevel
    cmp.b #$1F
    bcs WashMovieColorsAt4C
    lda.b #$20
    sta.b $06
    lda.b #$C0
    sta.b $07
    ldx.w #$4B5C
    stx.b eaStream
    lda.b #$7E
    sta.b eaStreamBank
    inc.w wMovieLevel
    lda.w wMovieLevel
    jsr.w DimScenePalette
    rep #$20
    lda.w wMovieTint
    clc
    adc.w #$0421
    sta.w wMovieTint
    sta.w wEaPalette
    sta.w $401F
    sta.w $4027
    sta.w $402F
    sta.w $4037
    sep #$20
    jsr.w ShakeMovieBackdrop
    cmp.b #$1F
    bne WashMovieColorsAt4B
    ldy.w #$0000
    sty.w wMovieTint
WashMovieColorsAt4B:
    rts
WashMovieColorsAt4C:
    inc.w wMovieLevel
    lda.w wMovieLevel
    sec
    sbc.b #$1F
    rep #$20
    and.w #$00FF
    sta.b $38
    xba
    pha
    lsr a
    lsr a
    lsr a
    ora.b $38
    sta.b $38
    pla
    asl a
    asl a
    ora.b $38
    ldx.w #$0002
WashMovieColorsLoop6D:
    sta.w wEaPalette,x
    inx
    inx
    cpx.w #$01C0
    bne WashMovieColorsLoop6D
    lda.w #$FFFF
    sta.w wEaPalette
    sta.w $401F
    sta.w $4027
    sta.w $402F
    sta.w $4037
    sep #$20
    rts
WashMovieColorsEnd:
.ENDS

; Blank the palette. Stream sixteen blocks from D8 and
; a map from F9. Decode two more blocks and clear VRAM 7000.
.BANK 42 SLOT 0
.ORG $9C49
.SECTION "LoadMovieWipe" FORCE
LoadMovieWipe:
    jsr.w WaitSceneFrame
    lda.b #$0F
    sta.b eaBrightness
    lda.b #$06
    sta.w wEaHdma
    ldx.w #$0000
    lda.b #$00
LoadMovieWipeLoop11:
    sta.w $4A1C,x
    inx
    sta.w $4A1C,x
    inx
    cpx.w #$0040
    bne LoadMovieWipeLoop11
    lda.b #$01
    sta.w wEaBlockReady
    jsr.w WaitSceneFrame
    ldx.w #$0000
    lda.b #$FF
LoadMovieWipeLoop2B:
    sta.w wEaPalette,x
    inx
    sta.w wEaPalette,x
    inx
    cpx.w #$0200
    bne LoadMovieWipeLoop2B
    ldx.w #$0000
LoadMovieWipeLoop3B:
    lda.l $D88C00,x
    sta.w wMovieSavedColors,x
    inx
    cpx.w #$0040
    bne LoadMovieWipeLoop3B
LoadMovieWipeLoop48:
    lda.l $D9C000,x
    sta.w wMovieSavedColors,x
    inx
    cpx.w #$01C0
    bne LoadMovieWipeLoop48
    ldx.w #$0000
LoadMovieWipeLoop58:
    lda.l $D88C40,x
    sta.w $4CDC,x
    inx
    cpx.w #$0040
    bne LoadMovieWipeLoop58
    jsr.w WaitSceneFrame
    ldx.w #$0000
    stx.w wMovieTime
    ldx.w #$0000
    stx.b eaMapSource
    lda.b #$D8
    sta.b eaMapSourceBank
    lda.b #$10
    sta.w wMovieCounter
LoadMovieWipeLoop7C:
    ldx.w wMovieTime
    stx.w wEaVramWord
    ldy.w #$0000
LoadMovieWipeLoop85:
    lda [eaMapSource],y
    sta.w wEaMapBuffer,y
    iny
    lda [eaMapSource],y
    sta.w wEaMapBuffer,y
    iny
    cpy.w #$0800
    bne LoadMovieWipeLoop85
    rep #$20
    lda.w wMovieTime
    clc
    adc.w #$0400
    sta.w wMovieTime
    lda.b eaMapSource
    clc
    adc.w #$0800
    sta.b eaMapSource
    sep #$20
    jsr.w WaitSceneFrame
    dec.w wMovieCounter
    bne LoadMovieWipeLoop7C
    ldx.w #$6800
    stx.w wEaVramWord
    ldx.w #$0000
LoadMovieWipeLoopBD:
    lda.l $F9F000,x
    sta.w wEaMapBuffer,x
    inx
    cpx.w #$0800
    bne LoadMovieWipeLoopBD
    jsr.w WaitSceneFrame
    ldy.w #$52B6
    ldx.w #$8C80
    lda.b #$7E
    xba
    lda.b #$D8
    jsl.l TradeServiceTwo
    jsr.w WaitSceneFrame
    jsr.w WaitSceneFrame
    ldx.w #$5000
    stx.w wMovieTime
    lda.b #$02
    sta.w wMovieCounter
    ldx.w #$0000
LoadMovieWipeLoopF0:
    ldy.w wMovieTime
    sty.w wEaVramWord
    ldy.w #$0000
LoadMovieWipeLoopF9:
    lda.w wEaScratch,x
    inx
    sta.w wEaMapBuffer,y
    iny
    lda.w wEaScratch,x
    inx
    sta.w wEaMapBuffer,y
    iny
    cpy.w #$0800
    bne LoadMovieWipeLoopF9
    rep #$20
    lda.w wMovieTime
    clc
    adc.w #$0400
    sta.w wMovieTime
    sep #$20
    jsr.w WaitSceneFrame
    dec.w wMovieCounter
    bne LoadMovieWipeLoopF0
    ldx.w #$7000
    stx.w wEaVramWord
    ldx.w #$0000
    lda.b #$00
LoadMovieWipeLoop12F:
    sta.w wEaMapBuffer,x
    inx
    cpx.w #$0800
    bne LoadMovieWipeLoop12F
LoadMovieWipeEnd:
.ENDS

; Select Mode 4 and scroll both layers together. Apply
; three flashes on ticks 30, 90 and 110.
.BANK 42 SLOT 0
.ORG $9D81
.SECTION "RevealMovieWipe" FORCE
RevealMovieWipe:
    jsr.w WaitSceneFrame
    lda.b #$04
    sta.b eaMode
    lda.b #$10
    sta.b eaBlend
    lda.b #$33
    sta.b eaMath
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
    lda.b #$68
    sta.b eaMap1
    lda.b #$70
    sta.b eaMap2
    lda.b #$50
    sta.l BG12NBA
    rep #$20
    lda.w #$FFF8
    sta.b eaX1
    sta.b eaX2
    lda.w #$FFCE
    sta.b eaY1
    sta.b eaY2
    stz.b eaX3
    stz.b eaY3
    sep #$20
    jsr.w HideSceneObjects
    lda.b #$13
    sta.b eaMain
    lda.b #$20
    sta.w wMovieTime
RevealMovieWipeLoop53:
    jsr.w WaitSceneFrame
    lda.b #$00
    sta.b $06
    lda.b #$E0
    sta.b $07
    ldx.w #$4B1C
    stx.b eaStream
    lda.b #$7E
    sta.b eaStreamBank
    dec.w wMovieTime
    lda.w wMovieTime
    jsr.w LightenScenePalette
    jsr.w ShakeMovieBackdrop
    lda.w wMovieTime
    bne RevealMovieWipeLoop53
    stz.w wMovieTime
    stz.w wMovieTick
FlashMovieWipe:
    jsr.w WaitSceneFrame
    jsr.w ShakeMovieBackdrop
    lda.w wMovieTime
    cmp.b #$1E
    beq RevealMovieWipeAt93
    cmp.b #$5A
    beq RevealMovieWipeAt93
    cmp.b #$6E
    bne RevealMovieWipeAt96
RevealMovieWipeAt93:
    inc.w wMovieTick
RevealMovieWipeAt96:
    lda.w wMovieTick
    beq RevealMovieWipeAtC0
    asl a
    cmp.b #$10
    bcc RevealMovieWipeAtA7
    sta.b $38
    lda.b #$20
    sec
    sbc.b $38
RevealMovieWipeAtA7:
    sta.w wMovieLevel
    sta.w wMovieTint
    stz.w wMovieStep
    jsr.w WashMovieColors
    inc.w wMovieTick
    lda.w wMovieTick
    cmp.b #$10
    bne RevealMovieWipeAtC0
    stz.w wMovieTick
RevealMovieWipeAtC0:
    inc.w wMovieTime
    lda.w wMovieTime
    cmp.b #$8C
    bne FlashMovieWipe
RevealMovieWipeEnd:
.ENDS

; Drive paired slopes, reset the windows, then alternate
; fixed colors and advance the patch sequence.
.BANK 42 SLOT 0
.ORG $9E4B
.SECTION "SweepMovieWindows" FORCE
SweepMovieWindows:
    lda.b #$1E
    sta.w wMovieTime
    lda.b #$77
    sta.w wMovieCounter
SweepMovieWindowsLoop0A:
    jsr.w WaitSceneFrame
    jsr.w ShakeMovieBackdrop
    lda.b #$00
    jsr.w DrawSlopedWindow
    lda.w wMovieCounter
    clc
    adc.b #$08
    sta.w wMovieCounter
    lda.b #$01
    jsr.w DrawSlopedWindow
    lda.w wMovieCounter
    sec
    sbc.b #$0E
    sta.w wMovieCounter
    dec.w wMovieTime
    bne SweepMovieWindowsLoop0A
    jsr.w WaitSceneFrame
    jsr.w ResetSceneWindows
    lda.b #$20
    sta.b eaBlend
    lda.b #$30
    sta.b eaObjWindow
    ldx.w #$0050
SweepMovieWindowsLoop42:
    jsr.w WaitSceneFrame
    jsr.w ShakeMovieBackdrop
    dex
    bne SweepMovieWindowsLoop42
    stz.w wMovieTime
    stz.w wMovieTick
    lda.b #$7F
    sta.w wMovieCounter
    ldy.w #$0000
    sty.w wMovieTint
    stz.w wMovieLevel
MoveMovieSlope:
    jsr.w WaitSceneFrame
    lda.b #$E7
    sta.b eaFixedColor
    jsr.w ShakeMovieBackdrop
    lda.w wMovieCounter
    cmp.b #$87
    bcs SweepMovieWindowsAt74
    cmp.b #$64
    bcs SweepMovieWindowsAt77
SweepMovieWindowsAt74:
    jsr.w PatchMovieWipe
SweepMovieWindowsAt77:
    jsr.w WaitSceneFrame
    lda.b #$F4
    sta.b eaFixedColor
    jsr.w ShakeMovieBackdrop
    dec.w wMovieCounter
    lda.b #$00
    jsr.w DrawSlopedWindow
    lda.w wMovieCounter
    cmp.b #$87
    bcs SweepMovieWindowsAt94
    cmp.b #$18
    bcs SweepMovieWindowsAt98
SweepMovieWindowsAt94:
    lsr a
    jsr.w WashMovieColors
SweepMovieWindowsAt98:
    lda.w wMovieCounter
    cmp.b #$02
    bne SweepMovieWindowsAtA1
    stz.b eaBlend
SweepMovieWindowsAtA1:
    lda.w wMovieCounter
    cmp.b #$E2
    bne MoveMovieSlope
SweepMovieWindowsEnd:
.ENDS

; Start at white and subtract 0421 per level. Disable
; HDMA then force blank before returning.
.BANK 42 SLOT 0
.ORG $9EF3
.SECTION "FadeToSceneBlack" FORCE
FadeToSceneBlack:
    ldx.w #$7FFF
    stx.w wMovieTime
    lda.b #$14
    sta.w wMovieCounter
SetFlatSceneColor:
    jsr.w WaitSceneFrame
    stz.b eaMath
    rep #$20
    ldx.w #$0000
    lda.w wMovieTime
FadeToSceneBlackLoop18:
    sta.w wEaPalette,x
    inx
    inx
    cpx.w #$0200
    bne FadeToSceneBlackLoop18
    sep #$20
    lda.w wMovieCounter
    inc a
    cmp.b #$09
    bne FadeToSceneBlackAt3C
    rep #$20
    lda.w wMovieTime
    sec
    sbc.w #$0421
    sta.w wMovieTime
    sep #$20
    lda.b #$00
FadeToSceneBlackAt3C:
    sta.w wMovieCounter
    ldx.w wMovieTime
    bne SetFlatSceneColor
    lda.b #$01
    sta.b eaBrightness
    jsr.w WaitSceneFrame
    stz.w wEaHdma
    jsr.w WaitSceneFrame
    lda.b #$80
    sta.l INIDISP
    lda.b #$00
    sta.l NMITIMEN
    rts
FadeToSceneBlackEnd:
.ENDS
